# School library turned and opened to the hall — 16 December 2026

Request, decisions and the readings chosen while the user was away:
[design record](../../guides/TOWN_DESIGN_BRIEF.md#school-library-turned-and-opened-to-the-hall--16-december-2026).
**Not yet reviewed by the user.**

## What changed

| Piece | Where | Bake output |
| --- | --- | --- |
| Library turned 90°, carpet, Rosa facing the front door | `school.gd` step `library_turn` | 5 rug and cushion nodes freed, 6 merged meshes cut; 18 hall pieces to the reading room, 3 bookcases slid, 181 library pieces to the hall; Rosa at town (34.88, 0.022, 229.165) facing (−0.95, −0.31); 2 framed prints raised |
| Family poster into the library, glass band into the classroom, 5.8 m opening from the hall | `school.gd` step `family_board_glass` | 6 meshes cut; freed Notice board3, Boat picture2, Hills picture2; poster moved with 1274 merged triangles, *el* / *las* posters with 381; continent chart and geography plaque above the opening; 1 see-through pane, 3 mullions |
| Bus stop bench to sit on, glass back and sides | `school.gd` step `bus_stop_seat` | bench at town (−10, 0.46, 206.5), `sit_enabled`, faces the road |
| Closed-building box, library zone, librarian | `data/buildings.json`, `data/zones.json`, `data/npcs.json` | — |

The word objects kept from the old science and art rooms (`RetainedLearningObjects`: easel,
palette, scissors, magnet, globe, world map and the rest) stay on their display tables in the
front of the library hall, as the open plan put them on 15 Dec; they are the first thing seen
through the new opening. No word key moved or changed.

## Views

`views.gd` (run with `VT_FOCUS=school VT_SPAWN=none VT_VIEWS_TAG=after`) writes the 15
`after_*.jpg` views here plus `after_plan_top.jpg`. Laptop size only, not tried on a phone. The
first run after the final bake stopped drawing after two views (the window stopped presenting
frames); it was stopped and run again, and all 15 views were saved.

- `after_hall_from_front_door.jpg`: the opening from the entrance hall, BIBLIOTECA sign above.
- `after_library_desk_and_rosa.jpg`, `after_library_from_above.jpg`: shelves along the left wall,
  Rosa at the desk, carpet.
- `after_family_board_in_library.jpg`: the family poster on the hall wall's library face,
  GEOGRAFÍA and the continent chart above the opening to its right.
- `after_classroom_glass_from_hall.jpg`, `after_classroom_glass_from_classroom.jpg`: the glass band.
- `after_computer_lab.jpg`, `after_reading_room*.jpg`: the room behind.
- `after_bus_stop*.jpg`: bench, glass, timetable.

## Checks

See [CHECKS.md](CHECKS.md) (full town, `dev_focus.txt` = `all`): PASS 8 after the two library fixtures were turned with the library; the two remaining NEW labels are not from this work.
