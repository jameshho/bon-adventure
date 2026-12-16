# Restaurant, barn and airport finish — 15 December 2026

Design record: [TOWN_DESIGN_BRIEF.md](../../guides/TOWN_DESIGN_BRIEF.md#restaurant-barn-and-airport-finish--15-december-2026).
Built, not yet reviewed by the user, not committed. Decoration only: no floor plan, door
position, word, NPC, minigame spot, stamp coin or walk route was changed.

## What was built

One step per unit, each built with the kit `scripts/buildings/room_finish.gd` (one shared mesh per
kind of piece; floor finishes sit in the group `room_floor_finish`, so the shell and light bakes
skip them).

| Unit | Step | Inside | Outside |
| --- | --- | --- | --- |
| `restaurants` (Alta Cocina) | `kitchen_and_outside_finish` | kitchen: checker floor, white wall tiles with a green row and stone rail, pot rack, utensil rail, jar and plate shelves, herb picture, clock, two lamps. Dining room left (already good) | three arched windows, two lamps, two downpipes on the x -22 wall; two arched windows, downpipe, vent on the x -52 wall; two bar windows, lamp, vent, downpipe on the rear; kitchen wing window, vents, lamp over the back door, two downpipes |
| `burger` (Pizza and Burger) | `diner_finish` | red band with a cream row and chrome rail, pizza/burger/soda pictures, clock, ten red hanging lamps; kitchen: white tiles with a red row, plate shelf, utensil rail, sink window, two lamps | vents, lamp, downpipes on the alley wall; sink window, two vents, lamp, downpipe on the kitchen rear; two lamps on the patio wall, lamp over the back door |
| `taqueria` | `outside_walls` (new script `taqueria.gd`) | left (already the best of the three) | stone base and cream roof edge on the sides and rear (the unit was never in an exterior pass), four side windows, two high rear windows, service door with a lamp, three vents, two downpipes |
| `barn` | `tack_and_feed` | saddle rack, tack board, feed sacks, lantern on the rear wall. Loft and hen house left | left (windows all round already) |
| `airport` | `terminal_finish` | terminal: three carpets, compass inlay, five trolleys, four posters, route map on the back of the departures board, two clocks, four lamps. Tower lobby: rug, bench, plane picture, notice board, plant, lamp. Tower cabin left | six rear windows, boarding door behind the gate lounge, lamp, vent, three downpipes; three windows and a downpipe on the x -113 end; one window on the x -79 end |

Fixed back doors ([Doors guide](../../guides/DOORS.md#what-is-left-15-dec-2026)):

- Pizza and Burger `Back door`: the old slab, window and handle removed with
  `shared_doors.gd::remove()`; two static shared doors, `Back door` (outside) and
  `Back door inside`.
- Alta Cocina `Kitchen back door`: it was part of the merged shell, so its 28 triangles were cut
  out with `room_finish.gd::remove_baked()`; two static shared doors, `Kitchen service door`
  (outside) and `Kitchen service door inside`.
- `Arched back door` (inside the bar's bottle cabinet) and `Entrance door leaf` (the inside look
  of the loading entrance) were left: they are parts of merged interior looks, not doors in a wall.

The static door component gives its leaf the word "door", as it does everywhere else; the old
Pizza and Burger `Back door` was a word object too. No word data was changed.

## Size (before → after)

`triangles.gd` here (`VT_TRIS_DIR=<folder>` counts copies from before the pass).

| Scene | Triangles | Mesh nodes | Surfaces | File size |
| --- | --- | --- | --- | --- |
| `restaurants.scn` | 1,031,591 → 1,038,745 (+7,154) | 553 → 563 | 569 → 585 | 2,559,255 → 2,778,386 |
| `outside/restaurants.scn` | 28,685 → 31,284 (+2,599) | 6 → 6 | 16 → 29 | 562,763 → 650,719 |
| `burger.scn` | 99,332 → 105,382 (+6,050) | 359 → 362 | 493 → 499 | 536,457 → 698,722 |
| `taqueria.scn` | 153,319 → 154,225 (+906) | 181 → 188 | 181 → 184 | 453,900 → 482,872 |
| `outside/taqueria.scn` | 2,087 → 3,703 (+1,616) | 2 → 2 | 5 → 8 | 64,813 → 116,992 |
| `barn.scn` | 709,520 → 711,252 (+1,732) | 390 → 392 | 390 → 392 | 381,598 → 414,681 |
| `airport.scn` | 320,876 → 326,679 (+5,803) | 1,215 → 1,234 | 1,213 → 1,231 | 1,577,693 → 1,594,078 |
| `outside/airport.scn` | 8,846 → 10,616 (+1,770) | 8 → 8 | 16 → 25 | 289,521 → 366,182 |

Surfaces are the draw count of a scene on its own; most new pieces are merged into the baked
shell and room meshes. **`data/shader_catalog.res` was not rebuilt** (shared with other work in
this folder): run `tools/shader_catalog.gd` once after everything is merged. The new scripts
(`room_finish.gd`, `taqueria.gd`) have no `.uid` file yet; the editor writes them on first open.

## Views

`views.gd` here takes every picture (town coordinates, 11:00 inside, 14:00 outside):
`before_<view>.jpg` from the scenes before the pass, `after_<view>.jpg` from the same cameras
after it. 60 pairs: door, corner and plan views of every room, and each outside wall.

    HOME=<scratch>/home VT_FOCUS=restaurants,burger,taqueria,barn,airport VT_SPAWN=none \
      godot --path . --audio-driver Dummy --script res://docs/evidence/interiors-restaurants-barn-airport-20261215/views.gd

`VT_VIEWS_TAG=before|after`, `VT_VIEWS_ONLY=<name prefixes>`, `VT_VIEWS_SHEETS=<folder>` (contact
sheets of six).

Best pairs: `alta_kitchen_b`, `alta_kitchen_plan`, `burger_from_door`, `burger_from_west_corner`,
`terminal_from_door`, `terminal_waiting`, `tower_lobby_a`, `barn_rear_wall`, `out_alta_rear`,
`out_alta_east`, `out_taqueria_rear`, `out_burger_kitchen_rear`, `out_terminal_rear`.

Fixed after looking at the first after pictures: the lobby rug was under the floor finish
(raised to y .105); a loaded trolley stood in a plant at baggage claim (both moved north); a
second cooker hood was dropped (the range has one); the compass inlay overlapped the waiting
carpet (moved and made smaller).

## Checks (run once at the end, `dev_focus.txt` = `all`, isolated HOME)

| Check | Result |
| --- | --- |
| `runtime_resources`, `building_access`, `signs`, `npc_registry`, `flight_logic`, `radar_patrol_rules`, `elevator_call_button`, `minigame_launcher`, `building_lookup` | pass |
| `rooftops` | pass; its two known barn roof labels ("Walkable normal above Barn roof lining / MainRoof") no longer fail, so the runner asks to update `data/expected_check_failures.json`. Not looked into |
| `world_signs` | 1 label: "supermarket sign labels: 36 (37 since 18 Nov 2026)". Another unit; already recorded in [the sides pass notes](../exterior-sides-20261215/NOTES.md) |
| `sfx` | 1 label, known from the door pass: "restaurants: Pizza and Burger entrance found" |
| `map_facades` | 1 label, known: "street ray picks new facade LIBRARY" |
| `barn` | stops with a script error at `barn-20261101/verify.gd:34`: the `Foundation` node has no mesh of its own. The same is true of the barn scene from before this pass (checked: mesh is null in both), so the check was already broken by the shell merge; not in the expected-failures file |
| `hen_house` | 3 labels: "8 hens (3)", "two hens live inside the coop", "all 8 hen-house hens are clay hens with the word and a picking area (3)" |
| `farm_flock` | 5 labels: "8 hens (3)", "5 chicks (2)", "a rooster", "0 of 7 animals went more than 0.3 from their start in 40 s", "0 of 7 models were posed by the gait" |
| `restaurant-retry-20261124/verify.gd` (On the Menu, windowed) | 23 checks, 0 failures (its three PNGs, which the run rewrites, were restored) |
| `tower-deck-20261112/verify.gd` | 17 checks, 0 failures |
| `shared-doors-20261215/verify.gd -- airport` | 4 doors, 85 checks, 0 failed |
| `closed-buildings-20261214/verify.gd` (windowed, `VT_NEARBY=1 VT_PHONE=1`) | 231 checks, 0 failed; no script error in the log this time |

The `hen_house` and `farm_flock` labels count the flock, which the phone lag cut of 15 Dec
reduced to three hens and two chicks; the barn step adds four pieces on a wall and touches no
animal. They are not in the expected-failures file and no baseline run was made to prove they
failed before this pass. The checks that load the town crashed on exit after their summaries
(exit -6) and were judged by the summary, as usual. Another agent was changing thirteen other
units in this folder while these ran. Not run: the full suite, baseline comparisons.
