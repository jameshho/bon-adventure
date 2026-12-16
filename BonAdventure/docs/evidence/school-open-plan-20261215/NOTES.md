# School open plan — 15 December 2026

Design record: [school open plan](../../guides/TOWN_DESIGN_BRIEF.md#school-open-plan--15-december-2026).
Steps `open_plan`, `open_plan_glass`, `open_plan_glass_2` in `scripts/buildings/school.gd`, baked
with `tools/bake_unit.gd -- school`. Not reviewed by the user yet; no phone or web build tested.

Bake prints: 4 old wall faces cut (the library's old north wall), 4 see-through panes (shared
`window.tscn` glass: library at the entrance hall, classroom on the corridor ×2 and at the hall),
192 books on 4 low bookcases. The second glass step exists because two panes had auto-generated
holder names, so the first step converted only two. School scene 2.58 MB → 2.64 MB; outside
scene 120 nodes.

## Pictures

[`plan.gd`](plan.gd) (roof hidden, room labels) and [`views.gd`](views.gd) (eye level), each run
once: `HOME=<scratch> VT_FOCUS=school VT_SPAWN=none godot --path . --audio-driver Dummy
--always-on-top --script res://docs/evidence/school-open-plan-20261215/<plan|views>.gd`.

| From above | Tilted |
| --- | --- |
| ![](plan_top.jpg) | ![](plan_tilt.jpg) |

| Library from the east (computers, rug, bookcases) | Library from its reading room | Library from the hall |
| --- | --- | --- |
| ![](library_from_east.jpg) | ![](library_from_reading_room.jpg) | ![](library_from_hall.jpg) |

| Classroom from the hall | Classroom from the corridor | Music (old art room) |
| --- | --- | --- |
| ![](classroom_from_hall.jpg) | ![](classroom_from_corridor.jpg) | ![](music_room.jpg) |

| Canteen from the playground | Pool openings |
| --- | --- |
| ![](cafeteria_from_playground.jpg) | ![](pool_openings.jpg) |

## Checks (full town, `dev_focus.txt` = `all`, each once)

- `run_checks.py --only library_shelves,library_sorting,signs,grammar_class,building_access,runtime_resources`:
  PASS 5, NEW 1. `building_access` NEW 4: "school 4.6 clear height", "school corridor into the
  +x wing", "cafe approach and interior", "market entrance spine" — all inside closed-door
  buildings (school, bakery, supermarket) whose insides the check never loads, and written for the
  26 Oct school; stale check (**P3**, update it for closed-door buildings). Not compared with HEAD.
- [closed-buildings `verify.gd`](../closed-buildings-20261214/verify.gd): 231 checks, 0 failed.

## Known gaps

- The library's science leftovers (lab table, microscope, paints) still stand in its middle; they
  carry words, so they were kept.
- The classroom-from-corridor camera stands close to the glass; the room is seen through it.
