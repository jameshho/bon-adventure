#!/usr/bin/env python3
"""Retires finished building steps (docs/guides/MODULAR_TOWN.md, "Retiring finished steps").

A step in scripts/buildings/<unit>.gd changes the building's scene once; the scene is the source of
truth, so the step's code is only history afterwards. This removes it, and everything only it used:

    python3 tools/retire_steps.py            show what would go
    python3 tools/retire_steps.py --write    do it, and list the steps in tools/retired_steps.json

A step goes only when its saved scene lists it in `applied_steps`. Whatever the game, a tool, a check
or a step still waiting uses stays, and so do the shared helpers in KEEP. bake_unit.gd reads
retired_steps.json: it refuses an older scene that misses one, and a new step with an old name.
Commit the scenes before the code goes, so git holds both. Needs Godot (GODOT=<path> to choose it).
"""
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FOLDER = "scripts/buildings/"
RECORD = ROOT / "tools/retired_steps.json"
GODOT = os.environ.get("GODOT", "/Applications/Godot.app/Contents/MacOS/Godot")
# The shared helpers the guide offers for new steps stay, with what they use themselves: a whole
# script ("*") or the functions named here.
KEEP = {
    "coplanar_gaps": "*", "facade_cleanup": "*", "furniture_props": "*", "palette_snap": "*",
    "roof_solids": "*", "room_finish": "*", "shared_doors": "*", "sports_props": "*", "supermarket_products": "*",
    "glass_windows": ["replace", "real_window"],
    "seaside": ["paint_merged", "paint_pieces"],
    "soft_seats": ["_init", "fresh_names", "chair", "cushion", "office", "gate_seat", "clear", "put", "turned",
                   "chairs", "done", "seats", "same_height", "soften"],
}

# A check outside tools/run_checks.py that stays usable: the park's walks, tulip beds and fountains.
CHECKS = ["docs/evidence/boston-garden-20261223/verify.gd"]
# Name building scripts only as text (a list of exceptions), so they use nothing of them.
NOT_USERS = ["tools/run_checks.py", "tools/language_check.gd"]

DUMP = '''extends SceneTree
func _initialize() -> void:
	var found := {}
	for file in DirAccess.get_files_at("res://scenes/town"):
		if file.get_extension() != "scn": continue
		var state: SceneState = (load("res://scenes/town/" + file) as PackedScene).get_state()
		for i in state.get_node_property_count(0):
			if state.get_node_property_name(0, i) == "metadata/applied_steps":
				found[file.get_basename()] = Array(state.get_node_property_value(0, i))
	print("STEPS " + JSON.stringify(found))
	quit()
'''


def applied_steps() -> dict:
    with tempfile.TemporaryDirectory() as folder:
        script = Path(folder) / "dump_steps.gd"
        script.write_text(DUMP)
        out = subprocess.run([GODOT, "--headless", "--path", str(ROOT), "--script", str(script)],
                             capture_output=True, text=True, timeout=300).stdout
    line = next((l for l in out.splitlines() if l.startswith("STEPS ")), None)
    if line is None:
        sys.exit("Could not read applied_steps from the scenes")
    return json.loads(line[6:])


def strip_comment(line: str) -> str:
    quote = ""
    i = 0
    while i < len(line):
        c = line[i]
        if quote:
            if c == "\\":
                i += 1
            elif c == quote:
                quote = ""
        elif c in "\"'":
            quote = c
        elif c == "#":
            return line[:i].rstrip()
        i += 1
    return line


MEMBER = re.compile(r"^(?:@\w+(?:\([^)]*\))?\s+)*(?:static\s+)?(func|const|var|class|enum|signal)\s+(\w+)")


class Script:
    """A script cut into top-level blocks: (kind, name, text), comments with the block below them."""

    def __init__(self, path: str):
        self.path = path
        self.text = (ROOT / path).read_text()
        self.blocks = []   # [kind, name, lines]
        pending, current, depth, triple = [], None, 0, False
        for line in self.text.split("\n"):
            code = strip_comment(line)
            inside = depth > 0 or triple
            if not inside and line and not line[0].isspace() and line[0] not in "])}":
                if line.startswith("#") and len(self.blocks) == 1 and self.blocks[0][2][0].startswith("extends") and not pending:
                    self.blocks[0][2].append(line)      # the script's own description
                    continue
                if line.startswith("#"):
                    pending.append(line)
                    current = None
                    continue
                found = MEMBER.match(line)
                kind, name = found.groups() if found else ("other", "")
                current = [kind, name, pending + [line]]
                pending = []
                self.blocks.append(current)
            elif current is not None and (line.strip() or inside):
                current[2] += pending + [line]
                pending = []
            else:
                pending.append(line)   # blank lines go with what follows
            if code.count('"""') % 2:
                triple = not triple
            if not triple:
                bare = re.sub(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'', "", code)
                depth += sum(bare.count(c) for c in "([{") - sum(bare.count(c) for c in ")]}")
        self.tail = pending
        self.members = {b[1]: b for b in self.blocks if b[1]}
        parent = re.search(r'^extends "res://([^"]+)"', self.text, re.M)
        self.parent = parent.group(1) if parent else None
        self.code = {id(b): "\n".join(strip_comment(l) for l in b[2]) for b in self.blocks}


def paths_in(code: str) -> set:
    return {FOLDER + name for name in re.findall(r"scripts/buildings/(\w+\.gd)", code)}


def analyse(applied: dict, users: list) -> tuple:
    units = ["base"] + list(json.loads((ROOT / "data/buildings.json").read_text())["units"])
    scripts = {FOLDER + p.name: Script(FOLDER + p.name) for p in sorted((ROOT / FOLDER).glob("*.gd"))}
    live, queue = set(), []
    made = set()          # building scripts that live code names, so an object of them can exist

    def add(path, name):
        script = scripts.get(path)
        while script is not None:
            if name in script.members:
                if (script.path, name) not in live:
                    live.add((script.path, name))
                    queue.append((script.path, script.members[name]))
                return True
            script = scripts.get(script.parent)
        return False

    def family(path):
        found, script = [], scripts.get(path)
        while script is not None:
            found.append(script)
            script = scripts.get(script.parent)
        return found

    def look(code, near, own=None):
        """Marks what `code` uses: near = building scripts it can reach, own = its own script."""
        made.update(near)
        dotted = set(re.findall(r"\.\s*(\w+)", code))
        quoted = set(re.findall(r'"(\w+)"', code))
        bare = set(re.findall(r"(?<![\w.])([A-Za-z_]\w*)", code))
        for path in near:
            for script in family(path):
                for name in (dotted | quoted) & set(script.members):
                    add(script.path, name)
        if own is not None:
            for script in family(own):
                for name in (bare | quoted | dotted) & set(script.members):
                    add(script.path, name)
        for start in re.findall(r'\bcall\(\s*"(\w*)"\s*\+', code):
            for path in near | ({own} if own else set()):
                for script in family(path) + [s for s in scripts.values() if s.parent == path and s.path in made]:
                    for name in [n for n in script.members if n.startswith(start)]:
                        add(script.path, name)

    outside = {}
    for path in users:
        text = (ROOT / path).read_text(errors="ignore")
        code = "\n".join(strip_comment(l) for l in text.split("\n")) if path.endswith((".gd", ".py")) else text
        outside[path] = code
    # A script that extends a building script counts as code of that script.
    reach = {path: paths_in(code) for path, code in outside.items()}
    changed = True
    while changed:      # preload chains: soft_kit.gd -> supermarket_products.gd
        changed = False
        for path, code in outside.items():
            for other in re.findall(r"res://((?:scripts|tools)/[\w/]+\.gd)", code):
                more = reach.get(other, set()) - reach[path]
                if more:
                    reach[path] |= more
                    changed = True
    for path, code in outside.items():
        if not reach[path]:
            continue
        look(code, reach[path])
        parent = re.search(r'^extends "res://(scripts/buildings/[^"]+)"', code, re.M)
        if parent:
            look(code, set(), parent.group(1))
    waiting = {}
    for path, script in scripts.items():
        unit = Path(path).stem
        for name in script.members if KEEP.get(unit) == "*" else KEEP.get(unit, []):
            add(path, name)
        steps = script.members.get("STEPS")
        if steps:
            names = re.findall(r'"(\w+)"', script.code[id(steps)])
            # A script without a unit (library.gd, moved into the school) can never be baked again.
            waiting[unit] = [s for s in names if s not in applied.get(unit, [])] if unit in units else []
            for name in waiting[unit]:
                add(path, name)
    seen_made = -1
    while queue or len(made) != seen_made:
        if not queue:      # a script came into use: look again at what was read before it did
            seen_made = len(made)
            queue = [(p, scripts[p].members[n]) for p, n in live]
            if not queue:
                break
        path, block = queue.pop()
        script = scripts[path]
        if block[1] == "STEPS":
            continue
        code = script.code[id(block)]
        near = paths_in(code)
        for s in family(path):
            for b in s.blocks:       # aliases the block names: const X := preload("...")
                if b[0] == "const" and re.search(r"\b%s\b" % b[1], code):
                    near |= paths_in(s.code[id(b)])
        for alias in re.findall(r"\bpreload\(\"res://((?:scripts|tools)/[\w/]+\.gd)\"\)", code):
            near |= reach.get(alias, set())
        # An object made elsewhere is passed around: follow names of everything this file can reach.
        for s in family(path):
            near |= {p for b in s.blocks if (s.path, b[1]) in live or b[0] == "var" for p in paths_in(s.code[id(b)])}
        look(code, near, path)
    return scripts, live, waiting


def users() -> list:
    found = []
    for top in ["scripts", "tools", "data", "scenes", "addons"]:
        for path in sorted((ROOT / top).rglob("*")):
            rel = str(path.relative_to(ROOT))
            if path.suffix in (".gd", ".py", ".json", ".tscn", ".tres") and not rel.startswith((FOLDER, "tools/retire")) and rel not in NOT_USERS:
                if path.suffix in (".gd", ".py") or "scripts/buildings" in path.read_text(errors="ignore"):
                    found.append(rel)
    runner = (ROOT / "tools/run_checks.py").read_text()
    found += sorted(set(re.findall(r'script="(?:res://)?(docs/[^"]+)"', runner))) + CHECKS
    return [p for p in dict.fromkeys(found) if (ROOT / p).exists() and not p.endswith(".json")]


def rewrite(script: Script, live: set, waiting) -> str:
    out = []
    for block in script.blocks:
        kind, name, lines = block
        if kind == "other":
            keep = True
        elif name == "STEPS":
            head = [l for l in lines if l.startswith("#")]
            out += [l for l in lines[:lines.index(next(x for x in lines if x.startswith("const")))]]
            out += ["const STEPS := [%s]" % ", ".join('"%s"' % s for s in waiting), ""]
            continue
        else:
            keep = (script.path, name) in live
        if keep:
            out += lines
    text = "\n".join(out).strip("\n") + "\n"
    text = re.sub(r"^## Never rename or remove a baked step.*$", "## Finished steps are taken out by tools/retire_steps.py; git history has their code.", text, flags=re.M)
    return re.sub(r"\n{3,}", "\n\n", text)


def main() -> None:
    write = "--write" in sys.argv
    applied = applied_steps()
    scripts, live, waiting = analyse(applied, users())
    record = json.loads(RECORD.read_text()) if RECORD.exists() else {}
    before = after = gone = 0
    for path, script in scripts.items():
        unit = Path(path).stem
        kept = [b for b in script.blocks if b[1] and b[1] != "STEPS" and (path, b[1]) in live]
        lines = script.text.count("\n")
        before += lines
        steps = waiting.get(unit)
        if not kept and not steps:
            gone += 1
            print("%5d ->    0  %s" % (lines, unit))
            if write:
                (ROOT / path).unlink()
                (ROOT / (path + ".uid")).unlink(missing_ok=True)
        else:
            text = rewrite(script, live, steps or [])
            after += text.count("\n")
            print("%5d -> %4d  %s%s" % (lines, text.count("\n"), unit, "  waiting: " + ", ".join(steps) if steps else ""))
            if write and text != script.text:
                (ROOT / path).write_text(text)
        if unit in waiting:
            done = [s for s in applied.get(unit, []) if s not in waiting[unit]]
            record[unit] = record.get(unit, []) + [s for s in done if s not in record.get(unit, [])]
    print("lines %d -> %d, %d files gone" % (before, after, gone))
    if write:
        RECORD.write_text(json.dumps(record, indent=1, sort_keys=True) + "\n")


if __name__ == "__main__":
    main()
