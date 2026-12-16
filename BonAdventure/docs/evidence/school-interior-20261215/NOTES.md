# School interior finish — 15 December 2026

**Status: built and rendered; not yet reviewed by the user.** Design record:
[School interior finish](../../guides/TOWN_DESIGN_BRIEF.md#school-interior-finish--15-december-2026).

The rebuilt school looked unfinished inside: one bleached floor, blank cream walls, sparse rooms
and a sign that read mirrored. Step `interior_finish` of `scripts/buildings/school.gd` (built by
`scripts/buildings/school_interior.gd`) finishes every room. Decoration only: the floor plan,
doors, word objects and keys, NPCs, Library Helper and Desk Dash are unchanged.

## Before and after (same cameras)

| Room | Before | After |
| --- | --- | --- |
| Entrance hall | [before](before_hall_from_front_door.jpg) | [after](after_hall_from_front_door.jpg) |
| Library hall | [before](before_library_from_east.jpg) | [after](after_library_from_east.jpg) |
| Library from the hall door | [before](before_library_from_hall_door.jpg) | [after](after_library_from_hall_door.jpg) |
| STORY CORNER sign | [before](before_library_story_corner_sign.jpg) | [after](after_library_story_corner_sign.jpg) |
| Reading room | [before](before_library_reading_room.jpg) | [after](after_library_reading_room.jpg) |
| Reading room, looking back | [before](before_library_reading_room_back.jpg) | [after](after_library_reading_room_back.jpg) |
| Classroom from the hall door | [before](before_classroom_from_hall_door.jpg) | [after](after_classroom_from_hall_door.jpg) |
| Classroom from the board | [before](before_classroom_from_board.jpg) | [after](after_classroom_from_board.jpg) |
| Craft corner | [before](before_craft_corner.jpg) | [after](after_craft_corner.jpg) |
| Classroom sign from the craft corner | [before](before_classroom_sign_from_craft_corner.jpg) | [after](after_classroom_sign_from_craft_corner.jpg) |
| Corridor | [before](before_corridor.jpg) | [after](after_corridor.jpg) |
| Music room | [before](before_music_room.jpg) | [after](after_music_room.jpg) |
| Courtyard toward the nurse | [before](before_courtyard_to_nurse.jpg) | [after](after_courtyard_to_nurse.jpg) |
| Nurse | [before](before_nurse.jpg) | [after](after_nurse.jpg) |
| Restrooms | [before](before_restrooms.jpg) | [after](after_restrooms.jpg) |
| Canteen | [before](before_canteen.jpg) | [after](after_canteen.jpg) |
| Canteen from the playground | [before](before_canteen_from_playground.jpg) | [after](after_canteen_from_playground.jpg) |
| Sports hall | [before](before_sports_hall.jpg) | [after](after_sports_hall.jpg) |
| Pool hall | [before](before_pool_hall.jpg) | [after](after_pool_hall.jpg) |
| Pool hall toward the canteen | [before](before_pool_hall_to_canteen.jpg) | [after](after_pool_hall_to_canteen.jpg) |
| Floor map (camera 3.4 m up, walls cut away) | [before](before_plan_top.jpg) | [after](after_plan_top.jpg) |

Capture (windowed, isolated HOME, `VT_FOCUS=school`; `dev_focus.txt` stayed `all`):

    HOME=<scratch>/home VT_FOCUS=school VT_SPAWN=none VT_VIEWS_TAG=after godot --path . --audio-driver Dummy --script res://docs/evidence/school-interior-20261215/views.gd

## What changed

- **Floors.** Oak (library hall, classroom, craft corner, music room, reading room) with board
  joints; tiles in the hall and corridor, a runner and two teal lines; checkerboards in the canteen
  (cream and coral) and restrooms (sky); mint nurse's room; maple sports hall with three mats; sand
  under the pool deck. `Floor plan/School floor` keeps its collision and has no mesh; the two
  "floor" word roots (`ApprovedShell/Floor`, `Library oak floor`) keep their size and collision and
  take the oak by `material_override`.
- **Walls.** A colour band 1.04 m high (to the window sills) per room, a cream rail on walls
  without windows, gaps at the doors.
- **Signs.** Boards behind Classroom, Library, Music, Nurse, Restrooms, Cafeteria; new WELCOME,
  SPORTS (two doors), ART, COMPUTERS (texts that `data/sign_translations.json` already has);
  lettering through `world_sign.gd` (read 9 m), single-sided. STORY CORNER moved from the opening
  where it hung mirrored to the reading room's east wall, on a board. The hall's Classroom word
  plaque is recoloured and its lettering enlarged. Audit of the rest: every other school sign has a
  solid wall or board behind it.
- **Furnishing** (no word keys): 23 potted plants, 4 floor lamps, 23 drawn ceiling lamps (no
  lights), 6 bunting strings, 18 notice boards and pictures, 12 rugs, 14 pennants, a trophy
  cabinet, two benches, two low shelves, three beanbags, a painting line, two clocks, wall bars, a
  scoreboard, two life rings, a height chart. Standing props stop the player only (figure layer).

## Two things found while rendering

- Floors baked as separate boxes came out in triangles in the canteen and at the hall doorways:
  the light bake decides room / not room per piece, and those areas are half open. The six floor
  meshes are therefore in group `school_floor_finish`, which the shell bake skips; they are lit
  like the two word floors.
- The first red hall runner rendered far more saturated than its colour; it is now coral mixed
  with stone.

## Bake

`tools/bake_unit.gd -- school` (final run): 243 candidates, 239 merged into 46 meshes; room
triangles 27,669 before, 57,506 after; nodes 6,303 to 6,799; `school.scn` 2.6 MB to 3.7 MB; 9 new
`materials/palette/*.tres`. 59 meshes shared by the pieces; 6 extra draws for the floors.

## Checks (15 Dec 2026, `dev_focus.txt` = `all`)

`python3 tools/run_checks.py --only runtime_resources,signs,world_signs,grammar_class,library_shelves,library_sorting,building_access,npc_registry`

| Check | Result |
| --- | --- |
| runtime_resources, signs, grammar_class, library_shelves, library_sorting, npc_registry | PASS (first run before the last small re-bake; run again on the final scene, with the [ser / estar poster](../ser-estar-poster-20261215/NOTES.md): PASS) |
| building_access | First run NEW: `walk path clear: school -x link` (a new low shelf stood in the tested line). Shelf moved to the west wall, re-baked: PASS |
| world_signs | First run 12 NEW: 11 school signs wider than their recorded fit (the fit was written in school units, not world metres) and the main hall plaque. Fixed (main hall plaque left as it was), re-baked: 1 failure left, `supermarket sign labels: 36 (37 since 18 Nov 2026)`, which is about the supermarket and is not in `data/expected_check_failures.json`; not caused by this work as far as can be told (no supermarket file changed), not investigated |

Godot aborted on exit after the summary in most checks (the known "judged by the summary" case).

## Not done / limits

- Not reviewed by the user; not tried on a phone or in the web build.
- The shader catalogue (`tools/shader_catalog.gd`, `data/shader_catalog.res`) was not rebuilt after
  the bake: it is a shared file and other work was in progress on other buildings. Rebuild it once
  the parallel work is merged.
- Colours are mixes of named palette colours and skip the palette snap (the oak snaps to stone).
- Unchanged, noticed: wing-room furniture stands about 6 cm above the floor; the Main Hall plaque
  over the front door still has small dark lettering; the pool and sports halls' upper walls are
  still plain.
