#!/usr/bin/env python3
"""Lists models, pictures and sounds that are too heavy for the phone web app. Run before a commit.

Usage (from BonAdventure/; no Godot, a few seconds):
  python3 tools/weight_check.py                         # report; exit 0 even with warnings
  python3 tools/weight_check.py --strict                # exit 1 when there is a warning
  python3 tools/weight_check.py --all                   # also list everything on the exception list
  python3 tools/weight_check.py --accept                # record today's sizes; exceptions only go down
  python3 tools/weight_check.py --accept-heavier <path> # let this one item be as heavy as it is now
Exit 2: the check itself could not run (no `zstd` command, unreadable budget).

Limits, exceptions and the last recorded sizes are in data/weight_budget.json. Only files the Web
preset exports are read. The pack size is an estimate (within about 1% of the 15 Dec 2026 build): big scenes
are compressed the way addons/web_export does, scripts are judged by their code without comments,
pictures and sounds by Godot's imported copy in .godot/, else the recorded size, else a guess.
Not counted: shapes made by code (the plush characters) and Godot's built-in boxes and spheres.
"""
import argparse
import collections
import fnmatch
import hashlib
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import zlib
from concurrent.futures import ThreadPoolExecutor

MODELS = (".scn", ".tscn", ".res")
PICTURES = (".png", ".webp", ".jpg", ".jpeg", ".svg")
SOUNDS = (".wav", ".ogg", ".mp3")
PLAIN = MODELS + (".tres", ".gdshader", ".gdshaderinc")  # packed as they are; include_filter adds json, txt
BUDGET = "data/weight_budget.json"  # its own few KB are left out, so recording does not change the total
COMPRESS_FROM = 256 * 1024  # addons/web_export/compress_scenes.gd MIN_BYTES
SCRIPT_RATIO = 0.92  # packed script / code without comments, 15 Dec 2026 build
FILE_OVERHEAD = 96  # directory entry and padding per packed file
COUNTS = re.compile(rb'(?:(vertex)|index)_count(?:\x00+\x03\x00\x00\x00(.{4})|": (\d+))', re.S)
UNITS = {"triangles": " triangles", "bytes": " on disk", "packed_bytes": " in the game",
         "side": " pixels on the long side", "wasted_bytes": " more in the game than its own file"}


class CannotRun(Exception):
    pass


class Damaged(Exception):
    pass


def unpacked(data):
    """The contents of a Godot scene or resource file, decompressed if needed."""
    if data[:4] == b"RSCC":
        try:
            mode, block, total = struct.unpack("<3I", data[4:16])
            count = total // block + 1
            start = 16 + 4 * count
            size = sum(struct.unpack("<%dI" % count, data[16:start]))
        except (struct.error, ZeroDivisionError):
            raise Damaged("its header is cut short")
        if mode != 2:
            raise Damaged("it uses a compression this check cannot read")
        tool = shutil.which("zstd") or shutil.which("zstd", path="/opt/homebrew/bin:/usr/local/bin")
        if not tool:
            raise CannotRun("the `zstd` command is missing, so models cannot be measured (brew install zstd)")
        data = subprocess.run([tool, "-dcq"], input=data[start:start + size], capture_output=True).stdout
        if len(data) < total:
            raise Damaged("its contents are cut short")
        return data[:total]
    if data[:4] == b"RSRC" and data[-4:] == b"RSRC" or data.lstrip()[:4] == b"[gd_":
        return data
    raise Damaged("it is empty, cut short or not a Godot file")


def triangles(data):
    total = vertices = 0
    for vertex, binary, text in COUNTS.findall(unpacked(data)):
        number = struct.unpack("<I", binary)[0] if binary else int(text)
        if vertex:  # a surface without an index list draws every three vertices
            total += vertices // 3
            vertices = number
        else:
            total += number // 3
            vertices = 0
    return total + vertices // 3


def picture_side(data, options):
    """The long side in pixels, from the file's own header."""
    try:
        if data[:8] == b"\x89PNG\r\n\x1a\n" and b"IEND" in data[-12:]:
            size = struct.unpack(">2I", data[16:24])
        elif data[:4] == b"RIFF" and data[8:12] == b"WEBP" and len(data) >= struct.unpack("<I", data[4:8])[0] + 8:
            if data[12:16] == b"VP8X":
                size = [int.from_bytes(data[i:i + 3], "little") + 1 for i in (24, 27)]
            elif data[12:16] == b"VP8L":
                bits = struct.unpack("<I", data[21:25])[0]
                size = (bits & 0x3FFF) + 1, (bits >> 14 & 0x3FFF) + 1
            else:
                size = [v & 0x3FFF for v in struct.unpack("<2H", data[26:30])]
        elif data[:2] == b"\xff\xd8":
            at = 2
            while not (0xC0 <= data[at + 1] <= 0xCF and data[at + 1] not in (0xC4, 0xC8, 0xCC)):
                at += 2 + struct.unpack(">H", data[at + 2:at + 4])[0]
            size = struct.unpack(">2H", data[at + 5:at + 9])
        else:
            tag = re.search(rb"<svg[^>]*>", data).group()
            box = re.search(rb'viewBox="[\d.-]+[ ,]+[\d.-]+[ ,]+([\d.]+)[ ,]+([\d.]+)', tag)
            size = [re.search(rb'\s' + k + rb'="([\d.]+)(?:px)?"', tag) for k in (b"width", b"height")]
            size = [float(m.group(1)) for m in size] if all(size) else [float(v) for v in box.groups()]
            size = [v * float(options.get("svg/scale", 1)) for v in size]
    except (struct.error, IndexError, AttributeError):
        raise Damaged("it is cut short or not a picture")
    side = round(max(size))
    limit = int(options.get("process/size_limit", 0))
    return min(side, limit) if limit else side


def fingerprint(data, text):
    return hashlib.md5(data + text.encode()).hexdigest()[:12]


def imported_size(root, path, data, text, options, recorded):
    """(bytes in the game, True if it is only a guess) of a picture, sound or font."""
    for made in re.findall(r'^path(?:\.s3tc|\.bptc)?="res://([^"]+)"', text, re.M):
        try:
            with open(os.path.join(root, os.path.splitext(made)[0] + ".md5")) as f:
                if hashlib.md5(data).hexdigest() in f.read():
                    return os.path.getsize(os.path.join(root, made)), False
        except OSError:
            pass
    if path.endswith(".wav") and options.get("compress/mode", "2") == "2":
        channels, bits, at = 1, 16, 12
        while at + 8 <= len(data):
            name, size = data[at:at + 4], struct.unpack("<I", data[at + 4:at + 8])[0]
            if name == b"fmt ":
                channels, bits = struct.unpack("<H", data[at + 10:at + 12])[0], struct.unpack("<H", data[at + 22:at + 24])[0]
            elif name == b"data":
                samples = min(size, len(data) - at - 8) // max(bits // 8, 1)
                return samples * 2 // 5 + samples // 5120 * (8 + 16 * channels) // channels + 500, False
            at += 8 + size + size % 2
    if recorded and recorded[0] == fingerprint(data, text):  # a copy without .godot/
        return recorded[1], False
    if path.endswith(PICTURES) and not path.endswith(".png") and options.get("compress/mode", "0") == "0":
        return max(len(data), int(0.36 * picture_side(data, options) ** 2)), True  # lossless copy, widescreen
    return len(data), True


def exported(root):
    """Project files the Web preset packs."""
    try:
        with open(os.path.join(root, "export_presets.cfg"), encoding="utf-8") as f:
            preset = f.read().split('name="Web"', 1)[1]
        include, exclude = [[p.strip().lower() for p in re.search(r'^%s_filter="([^"]*)"' % k, preset, re.M).group(1).split(",") if p.strip()]
                            for k in ("include", "exclude")]
    except (OSError, IndexError, AttributeError):
        raise CannotRun("export_presets.cfg has no readable Web preset")
    for folder, folders, files in os.walk(root):
        if ".gdignore" in files:
            folders[:] = []
            continue
        inside = os.path.relpath(folder, root).replace(os.sep, "/") + "/"
        inside = "" if inside == "./" else inside
        folders[:] = sorted(d for d in folders if d[0] != "." and inside.lower() + d.lower() + "/*" not in exclude)
        for name in sorted(files):
            path = inside + name
            low = path.lower()
            if name[0] != "." and path != BUDGET and not any(fnmatch.fnmatchcase(low, p) for p in exclude) and (
                    low.endswith(PLAIN + PICTURES + SOUNDS + (".gd", ".ttf", ".otf")) or
                    any(fnmatch.fnmatchcase(low, p) for p in include)):
                yield path


def measure(root, path, recorded):
    """(part of the pack, bytes in the game, kind, item, {measure: value}, guessed, damage, fingerprint)"""
    low = path.lower()
    folder = path.split("/")
    try:
        with open(os.path.join(root, path), "rb") as f:
            data = f.read()
    except OSError as error:
        return "other", 0, None, path, {}, False, str(error), None
    size, part, kind, item, values, guessed, damage, mark = len(data), folder[0], None, path, {}, False, None, None
    try:
        if low.endswith(".gd"):
            lines = [line.strip() for line in data.split(b"\n")]
            size, part = int(SCRIPT_RATIO * sum(len(s) + 1 for s in lines if s and s[:1] != b"#")) + FILE_OVERHEAD, "scripts"
        elif low.endswith(MODELS):
            if low.endswith((".scn", ".tscn")) and size >= COMPRESS_FROM:
                size = sum(len(zlib.compress(data[i:i + 4096], 1)) + 4 for i in range(0, size, 4096))
            part = "other scenes"
            if path.startswith("scenes/town/"):
                part, kind = path, "building"
                values["bytes"] = len(data)
            elif path.startswith("scenes/animals/"):
                kind = "animal"
                if folder[2] == "clay_meshes" and len(folder) > 4:
                    part = item = "/".join(folder[:4])
            elif path.startswith("scenes/"):
                kind = "vehicle" if path.startswith("scenes/props/vehicles/") else "prop"
            if kind:
                values["triangles"] = triangles(data)
        elif low.endswith(PICTURES + SOUNDS + (".ttf", ".otf")):
            try:
                with open(os.path.join(root, path + ".import"), encoding="utf-8") as f:
                    text = f.read()
            except OSError:
                text = ""  # Godot has not seen it yet; it would import it with its defaults
            options = dict(re.findall(r"^([\w/]+)=(.*)$", text, re.M))
            if low.endswith(PICTURES):
                part, kind, values["side"] = "pictures", "picture", picture_side(data, options)
            elif low.endswith(SOUNDS):
                part, kind = (path, "music") if path.startswith("audio/music/") else ("sound effects", "sound")
                if data[:4] not in (b"RIFF", b"OggS") and data[:3] != b"ID3" and data[:1] != b"\xff":
                    raise Damaged("it is empty or not a sound")
            size, guessed = imported_size(root, low, data, text, options, recorded.get(path))
            mark = None if low.endswith(".wav") else [fingerprint(data, text), size]
            if kind == "picture":
                values["wasted_bytes"] = max(0, size - len(data)) if options.get("compress/mode", "0") == "0" else 0
            elif kind:
                values["packed_bytes"] = size
    except Damaged as error:
        damage = str(error)
    return part, size + FILE_OVERHEAD, kind, item, values, guessed, damage, mark


def weigh(root, budget):
    parts, items, damaged, guesses, marks = collections.Counter(), {}, [], [], {}
    recorded = budget["baseline"].get("imported", {})
    with ThreadPoolExecutor(8) as pool:
        for part, size, kind, item, values, guessed, damage, mark in pool.map(lambda p: measure(root, p, recorded), exported(root)):
            parts[part] += size
            if damage:
                damaged.append((item, damage))
                continue
            if mark:
                marks[item] = mark
            if guessed:
                guesses.append(item)
            if kind == "animal" and os.path.basename(item) in budget["small_animals"]:
                kind = "small_animal"
            if kind == "picture" and any(fnmatch.fnmatchcase(item, p) for p in budget["full_screen_pictures"]):
                kind = "full_screen_picture"
            if kind:
                total = items.setdefault(item, (kind, collections.Counter()))[1]
                total.update(values)
    return dict(parts), items, damaged, guesses, marks


def amount(name, value, unit=False):
    text = "{:,}".format(value) if "bytes" not in name else "%.2f MB" % (value / 1e6) if value >= 1e5 else "%.1f KB" % (value / 1e3)
    return text + (UNITS[name] if unit else "")


def compare(budget, items):
    """Splits what is over a limit into (new or grown, already known)."""
    new, known = [], []
    for item, (kind, values) in sorted(items.items()):
        for name, limit in budget["limits"][kind].items():
            value, allowed = values[name], budget["exceptions"].get(item, {}).get(name)
            if value <= limit:
                continue
            if allowed is not None and value <= allowed:
                known.append((value / max(limit, 1), item, name, value, limit))
            elif allowed is not None:
                new.append("%s grew: %s, was %s (limit %s)" % (
                    item, amount(name, value, True), amount(name, allowed), amount(name, limit)))
            elif limit:
                new.append("%s is too heavy: %s, limit %s (%s over)" % (
                    item, amount(name, value, True), amount(name, limit), amount(name, value - limit)))
            else:
                new.append("%s takes %s: import it as Lossy" % (item, amount(name, value, True)))
    return new, known


def accept(budget, parts, items, marks, everything, heavier):
    over = {}
    for item, (kind, values) in items.items():
        old = budget["exceptions"].get(item, {})
        for name, limit in budget["limits"][kind].items():
            value = values[name]
            if item not in heavier:
                value = min(value, old.get(name, limit)) if everything else old.get(name, limit)
            if value > limit:
                over.setdefault(item, {})[name] = value
    if not everything:  # keep exceptions of files that are not there now
        over.update({k: v for k, v in budget["exceptions"].items() if k not in items})
    budget["exceptions"] = dict(sorted(over.items()))
    if everything:
        budget["baseline"] = {"pack_bytes": sum(parts.values()), "parts": dict(sorted(parts.items())), "imported": marks}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--strict", action="store_true")
    parser.add_argument("--all", action="store_true")
    parser.add_argument("--accept", action="store_true")
    parser.add_argument("--accept-heavier", action="append", default=[], metavar="path")
    parser.add_argument("--project", default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))), help=argparse.SUPPRESS)
    args = parser.parse_args(argv)
    budget_path = os.path.join(args.project, BUDGET)
    try:
        with open(budget_path, encoding="utf-8") as f:
            budget = json.load(f)
        parts, items, damaged, guesses, marks = weigh(args.project, budget)
        heavier = [p.rstrip("/") for p in args.accept_heavier]
        if args.accept or heavier:
            unknown = [p for p in heavier if p not in items]
            if unknown:
                raise CannotRun("not a measured model, picture or sound: " + ", ".join(unknown))
            unsure = [i for i, _why in damaged] + [i for i in guesses if args.accept or i in heavier]
            if unsure:
                raise CannotRun("nothing recorded: open the project in Godot once (it imports new files) and repair "
                                "damaged ones first: " + ", ".join(unsure[:5]))
            accept(budget, parts, items, marks, args.accept, heavier)
            with open(budget_path, "w", encoding="utf-8") as f:
                f.write(json.dumps(budget, indent=1, ensure_ascii=False) + "\n")
            print("Recorded in %s." % BUDGET)
        new, known = compare(budget, items)
        pack, baseline = budget["pack"], budget["baseline"]
    except (CannotRun, OSError, ValueError, KeyError) as error:
        print("weight_check could not run: %s" % (error if not isinstance(error, KeyError) else "%s lacks %s" % (BUDGET, error)))
        return 2
    total = sum(parts.values())
    growth = total - baseline["pack_bytes"]
    warnings = ["%s could not be read: %s" % d for d in damaged] + new
    if growth > pack["growth_per_commit"]:
        warnings.append("the game grew %.2f MB since the last record; at most %.1f MB per commit" % (
            growth / 1e6, pack["growth_per_commit"] / 1e6))
    if total > pack["limit"] and growth > 0:
        warnings.append("the game is over its %.0f MB limit and still growing" % (pack["limit"] / 1e6))
    print("Game download, estimated: %.2f MB (%+.2f since the last record; limit %.0f, goal %.0f)" % (
        total / 1e6, growth / 1e6, pack["limit"] / 1e6, pack["goal"] / 1e6))
    changes = sorted(((parts.get(p, 0) - baseline["parts"].get(p, 0), p) for p in set(parts) | set(baseline["parts"])), reverse=True)
    for change, part in changes[:8]:
        if change >= 10000:
            print("  grew %.2f MB: %s" % (change / 1e6, part))
    print("Too heavy or damaged: %s" % (len(warnings) or "nothing new"))
    for line in warnings:
        print("  - " + line)
    if known:
        known.sort(reverse=True)
        print("Already over a limit and not worse: %d items%s" % (len({k[1] for k in known}), "" if args.all else " (--all lists them)"))
        for _ratio, item, name, value, limit in known if args.all else []:
            print("  %s: %s%s" % (item, amount(name, value, True), ", limit " + amount(name, limit) if limit else ""))
    if guesses:
        print("Guessed, because Godot has not imported them here: %d files" % len(guesses))
    return 1 if args.strict and warnings else 0


if __name__ == "__main__":
    sys.exit(main())
