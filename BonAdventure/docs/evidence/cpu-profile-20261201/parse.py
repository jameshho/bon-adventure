"""Turn profile.gd's log into per-view tables of GDScript CPU time (1 Dec 2026).

Usage: python3 parse.py <log> [top_n]
For each view: the frames line, then the top functions by self time (ms per frame and % of the
mean frame), then self time summed per script file. The probe's own file and functions that
await (their time includes suspension) are left out of the totals.
"""
import re
import sys
from collections import defaultdict

FRAMES = 300
log = open(sys.argv[1], encoding="utf-8", errors="replace").read().splitlines()
top_n = int(sys.argv[2]) if len(sys.argv) > 2 else 25
SKIP_FILES = ("cpu-profile-20261201/profile.gd",)

views = []  # (label, frames_line, {signature: (total, self, calls)})
label = None
i = 0
while i < len(log):
    line = log[i]
    m = re.match(r"CPU view (\S+)", line)
    if m:
        label = m.group(1)
    if line.startswith("ACCUMULATED") and label:
        funcs = {}
        i += 1
        while i + 1 < len(log) and re.match(r"\d+:", log[i]):
            sig = log[i].split(":", 1)[1]
            nums = re.findall(r"total: ([\d.e-]+)/.*self: ([\d.e-]+)/.*tcalls: (\d+)", log[i + 1])
            if nums:
                t, s, c = nums[0]
                funcs[sig] = (float(t), float(s), int(c))
            i += 2
        frames_line = next((l for l in log[i:] if l.startswith("CPU frames %s:" % label)), "")
        views.append((label, frames_line, funcs))
        label = None
        continue
    i += 1

for label, frames_line, funcs in views:
    wall = float(re.search(r"in ([\d.]+) s", frames_line).group(1)) if frames_line else 0
    frame_ms = wall * 1000 / FRAMES if wall else 0
    kept = {k: v for k, v in funcs.items() if not any(s in k for s in SKIP_FILES) and v[2] > 0}
    total_self = sum(v[1] for v in kept.values()) * 1000 / FRAMES
    print("\n## %s\n\n%s" % (label, frames_line))
    print("Mean frame %.2f ms; GDScript self time %.3f ms/frame (%.0f%%)\n" % (
        frame_ms, total_self, 100 * total_self / frame_ms if frame_ms else 0))
    per_file = defaultdict(lambda: [0.0, 0])
    for sig, (t, s, c) in kept.items():
        f = sig.split("::")[0]
        per_file[f][0] += s
        per_file[f][1] += c
    print("| Script | self ms/frame | % of frame | calls/frame |\n| --- | --- | --- | --- |")
    for f, (s, c) in sorted(per_file.items(), key=lambda kv: -kv[1][0])[:top_n]:
        print("| %s | %.3f | %.1f | %.0f |" % (f.replace("res://", ""), s * 1000 / FRAMES,
            100 * s * 1000 / FRAMES / frame_ms if frame_ms else 0, c / FRAMES))
    print("\n| Function | self ms/frame | total ms/frame | calls/frame |\n| --- | --- | --- | --- |")
    for sig, (t, s, c) in sorted(kept.items(), key=lambda kv: -kv[1][1])[:top_n]:
        print("| %s | %.3f | %.3f | %.1f |" % (sig.replace("res://", ""), s * 1000 / FRAMES,
            t * 1000 / FRAMES, c / FRAMES))
