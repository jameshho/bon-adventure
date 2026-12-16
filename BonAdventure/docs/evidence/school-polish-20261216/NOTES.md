# School polish: cost of the 16 Dec additions, reading seats — 16 December 2026

Two new steps at the end of `scripts/buildings/school.gd` STEPS (baked with
`tools/bake_unit.gd -- school`; both `scenes/town/school.scn` and `scenes/town/outside/school.scn`
re-saved). **Not yet reviewed by the user.**

| Step | What | Bake output |
| --- | --- | --- |
| `reading_seats` | `sit_enabled` on the two story-corner poufs on the library carpet (`RelocatedSites/Library/Story seat cushion`, `…cushion2`) and the reading room's four floor cushions (`RelocatedSites/Library/CosyRoom/Floor cushion 1–4`); all keep their word `cushion`. No new pieces. | sit_enabled on 6 nodes; stools with no seat top: Stool, Stool2, Stool3 (one mesh each, 0.76 × 0.69 × 0.76) |
| `bus_stop_merge` | The bus stop's 9 plain opaque boxes (roof, 2 posts, sign, pole, back rail, fascia, timetable, timetable header) become one vertex-coloured mesh, `Bus stop merged boxes`, under the `bus stop` word root. Part nodes and their collision stay; glass panes and the bench (word `bench`, a seat) are untouched. | 9 boxes, 108 triangles in one mesh |

## (9) What the 16 Dec additions cost

How each addition is drawn at HEAD 06673133 (`inspect.gd` on the saved scene; `views.gd` at runtime):

| Addition (step) | Drawn as | Cost |
| --- | --- | --- |
| Library carpet + border (`library_turn`) | merged into the Baked room / pieces meshes by the bake | 0 extra draws, 2 boxes of triangles |
| Classroom glass band: mullions ×3, sill, head, jambs ×2; doorway trim ×3 (`family_board_glass`) | merged (the nodes are left with no mesh) | 0 extra draws, 9 boxes |
| Classroom glass pane (word `window`, see-through) | its own draw (transparent, must stay) | 1 draw where it is in view |
| Bus stop (`bus_stop_seat`) | the whole bus stop is a word object (`bus stop`), so the shell bake leaves it all as it is. At runtime the roof, back glass, rail and fascia drew on their own (4 draws) and 12 meshes went into runtime MultiMesh batches | rail + fascia: +2 own draws; bench (4 meshes), side glass, timetable: in shared batches |

So the additions were cheap: about +3 own draws (two glass panes that must stay, plus rail and
fascia) out of 400–1,700 per view. The only plain pieces drawing on their own were the bus
stop's, so only those were merged (`bus_stop_merge`). The floor-plan pieces were already in the
building's shared meshes.

Draws per view, `views.gd`, laptop window 960 × 600, MSAA 4×, `VT_FOCUS=school`. Not phone
settings. Shadow-pass counters read 0 in this viewport, so they are left out. Head = before
`bus_stop_merge`; same machine, one run each:

| View | Draws head → after | Primitives head → after |
| --- | --- | --- |
| bus_stop | 446 → 443 | 221,379 → 221,379 |
| bus_stop_side | 956 → 949 | 300,401 → 300,333 |
| front_outside_wide | 750 → 743 | 262,929 → 262,885 |
| hall_from_front_door | 518 → 514 | 201,079 → 201,043 |
| library_from_entrance | 550 → 548 | 251,805 → 252,741 |
| library_carpet_corner | 797 → 790 | 300,637 → 302,173 |
| reading_room_back | 1,741 → 1,730 | 1,194,864 → 1,196,086 |
| classroom_glass_from_classroom | 689 → 685 | 382,148 → 382,066 |

Runtime bus stop: 4 own draws + 12 batched → 2 own draws (merged boxes, back glass) + 6 batched
(bench ×4, side glass ×2). The indoor views also changed by 2–11 draws. The bus stop can't be
seen from there, so that is probably run-to-run variation, and other helpers were changing other
units between the two runs. Take only the bus-stop views as the effect. Glass was not merged
(`glass_windows.gd` panes), and no word objects were merged.

## (12) Library seats

The seat audit is in `views.gd` `_audit_seats()`: every seat point of `seating_controller.gd`
in the library and computer lab (school-local x > 2, z < 24.5), and every seat-like node that
is not a seat.

- Already seats (word `chair`): the 4 reading-table chairs on the carpet
  (`RelocatedSites/Library/Library chair cushion…`) and the 4 reading-room chairs
  (`Campus/Wing B/Room 1/Library chair5–8`). The merged chair legs, posts and backs are not
  seats, which is correct.
- New seats: the 2 poufs on the carpet (seat top y 0.58) and the 4 floor cushions on the reading
  room's round rug (top y 0.35). 14 → 20 seat points. Seen working: BonBon sat on both
  (`after_sit_story_pouf.jpg`, `after_sit_floor_cushion.jpg`; `sit_on()` true).
- The carpet already has 6 places to sit (4 chairs and 2 poufs), so no cushions or bench were
  added and the library routes are unchanged (library_shelves PASS).
- **Not done:** the computer lab's 3 stools (word `stool`, at x 18.4–22.6, z 3.8) are one 0.69 m
  mesh each. `seating_controller.gd add_seats()` only takes a mesh at most 0.55 high as a seat
  top, so `sit_enabled` alone does nothing for them. Making them seats needs a change in
  `seating_controller.gd` (e.g. honour `sit_position` without a flat mesh) or a new stool
  prefab with a separate top. Neither is in this work.

## Views

Made with `HOME=<scratch>/home VT_FOCUS=school VT_SPAWN=none VT_VIEWS_TAG=after godot --path .
--audio-driver Dummy --script res://docs/evidence/school-polish-20261216/views.gd`, laptop size:
`after_hall_from_front_door`, `after_library_from_entrance`, `after_library_from_above`,
`after_library_carpet_corner`, `after_computer_lab`, `after_reading_room`,
`after_reading_room_back`, `after_classroom_glass_from_hall`,
`after_classroom_glass_from_classroom`, `after_front_outside_wide`, `after_bus_stop`,
`after_bus_stop_side`, `after_sit_story_pouf`, `after_sit_floor_cushion`. The bus stop looks
the same as in `../school-library-turn-20261216/after_bus_stop.jpg`: same colours and pieces.

## Checks

`HOME=<scratch>/home python3 tools/run_checks.py --only
runtime_resources,library_shelves,library_sorting,seats_swan_boats,building_access,grammar_class`
(`dev_focus.txt` = `all`): **PASS 6**: runtime_resources, library_shelves, library_sorting,
seats_swan_boats, building_access, grammar_class. Five of them crashed on exit (-6) after the
summary and were judged by the summary. No NEW labels. Not run on a phone, and no full suite.
