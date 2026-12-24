# Home, school, chapel, Mystery House and barn redrawn inside (23 Dec 2026)

The user asked for looks as far as they go, old ugly code gone, all interiors "for consistency and better looks", and no lag.
Built, **not yet reviewed**. Every picture: before left, after right.

| Place | What changed | Pictures |
| --- | --- | --- |
| Home | Kitchen (blue cupboards, plaster hood, tiles, panelled island with round stools, lamps), bathrooms (soft tiles, panelled tubs, washstands), bedrooms and study (rounded beds, boards, curtains, lamps), garage (shelves, tool wall, painted floor) | `home-kitchen`, `home-bathroom`, `home-bedrooms`, `home-garage` |
| School (rooms redone since: [second round](../school-rooms-20261224/README.md)) | Plain bordered rugs instead of loud stripes, work tables with legs and drawers, filled bookcases, children's drawings behind the bookcases, rounded lockers, nurse's beds and cabinet, calm canteen with a panelled counter | `school-library`, `school-classrooms`, `school-corridor`, `school-canteen`, `school-nurse` |
| Chapel | Rounded pews with cushions, sunrise stained glass, altar, organ with brass pipes, soft runner | `chapel-nave`, `chapel-windows` |
| Mystery House | Hall (boards, star runner, velvet curtains, moon mirrors, paper stars), star room (boards, curtains, telescope, potion shelves), Madame Luna's draped table | `mystery-hall`, `mystery-room`, `mystery-corner` |
| Barn, hen house | Honey boards instead of red, rounded bales, shelf of supplies; whitewashed coop, sage nest boxes, straw beds | `barn-inside`, `barn-loft`, `hen-house` |

- **How:** one step `soft_rooms` at the end of each unit's script, drawn by `scripts/buildings/<unit>_rooms.gd` with
  `scripts/buildings/homes_kit.gd`. The replaced furniture is cut out of the baked meshes, not covered.
- **Kept:** every word, click area, seat, door, light, sign and old collider (`verify.gd`). The living room's plain floor is untouched.
- **New:** nine blockers where new furniture stands (four at home, five in the Mystery House).
- **Rule learned:** the game measures a bed's lying spot from its separate meshes and takes anything over 0.6 m (in the world, home is
  x 1.3) for a headboard. Keep a mattress or blanket thinner than that and the headboard a mesh of its own. `seats.gd` shows it.

## Checks (24 Dec)

- `verify.gd -- <old scenes>`: 3,624 things in eight scenes, 0 failures. `seats.gd`: the same 424 seats, none moved more than 3 cm.
- In a clean clone with only these files added: no missing file (`missing_deps`), and runtime_resources, building_access,
  seats_swan_boats, tutorial (184), tutorial_parts_home (54), grammar_class, library_shelves, mystery_house, app_flow pass.
- In the working copy, before the last bed and stool fixes: building_lookup, interaction, npc_registry, vocabulary_categories, unstuck, library_sorting, mystery_door_reach pass.
- **hen_house: 77 of 78.** The flicker test wants more than 150 separate boxes; the coop is now one mesh (99 to 129 fewer draws). Baked
  unmerged (136 boxes) it finds 0 flickering pairs. The test needs a new threshold.
- `tools/weight_check.py` lists school.scn as over its recorded size (175,189 triangles, recorded 168,289; 4.67 MB, recorded 4.55 MB).
- Not checked: a real phone, night light, the mirrored "endless" rooms while playing (only rendered), sitting on each seat by hand.

## Cost, phone mode (`VT_PHONE=1`), draws / triangles

| View | Before | After | Change |
| --- | --- | --- | --- |
| chapel_in | 237 / 186,300 | 199 / 183,500 | -38 / -1.5% |
| chapel_back | 389 / 338,520 | 361 / 337,095 | -28 / -0.4% |
| chapel_front | 491 / 322,008 | 465 / 322,121 | -26 / +0.0% |
| mystery_hall | 248 / 178,884 | 247 / 185,758 | -1 / +3.8% |
| mystery_mid | 296 / 193,533 | 295 / 171,179 | -1 / -11.6% |
| mystery_rear | 434 / 376,427 | 416 / 380,660 | -18 / +1.1% |
| mystery_front | 289 / 181,241 | 287 / 186,195 | -2 / +2.7% |
| barn_in | 244 / 257,253 | 235 / 257,261 | -9 / +0.0% |
| barn_front * | 537 / 498,401 | 369 / 503,319 | -168 / +1.0% |
| hen_in | 505 / 280,629 | 406 / 273,793 | -99 / -2.4% |
| hen_door | 305 / 228,914 | 176 / 221,154 | -129 / -3.4% |
| myst_room | 546 / 447,769 | 545 / 423,383 | -1 / -5.4% |
| barn_loft | 440 / 280,131 | 440 / 281,529 | +0 / +0.5% |
| hall_back | 452 / 344,297 | 451 / 352,405 | -1 / +2.4% |
| chapel_side | 343 / 288,033 | 314 / 286,361 | -29 / -0.6% |
| home_kitchen | 623 / 352,533 | 612 / 368,227 | -11 / +4.5% |
| home_kitchen2 | 381 / 196,983 | 368 / 199,263 | -13 / +1.2% |
| home_kitchen3 | 201 / 158,717 | 184 / 164,085 | -17 / +3.4% |
| home_dining | 384 / 196,029 | 372 / 198,622 | -12 / +1.3% |
| home_living | 452 / 220,678 | 434 / 218,816 | -18 / -0.8% |
| home_bath | 438 / 293,409 | 428 / 293,388 | -10 / -0.0% |
| home_bath2 | 714 / 411,277 | 691 / 421,047 | -23 / +2.4% |
| home_bed | 480 / 451,126 | 467 / 458,340 | -13 / +1.6% |
| home_guest | 292 / 174,785 | 283 / 164,041 | -9 / -6.1% |
| home_east | 370 / 181,958 | 342 / 183,323 | -28 / +0.8% |
| home_garage | 387 / 216,344 | 366 / 226,440 | -21 / +4.7% |
| home_garage2 | 660 / 336,849 | 632 / 346,485 | -28 / +2.9% |
| home_front | 715 / 321,391 | 690 / 328,699 | -25 / +2.3% |
| school_front | 558 / 180,592 | 549 / 181,588 | -9 / +0.6% |
| school_hall | 464 / 186,467 | 453 / 184,549 | -11 / -1.0% |
| school_library | 234 / 140,624 | 231 / 143,776 | -3 / +2.2% |
| school_library2 | 1022 / 497,701 | 1006 / 507,224 | -16 / +1.9% |
| school_class | 691 / 424,535 | 682 / 428,054 | -9 / +0.8% |
| school_class2 | 520 / 282,883 | 509 / 282,013 | -11 / -0.3% |
| school_science | 545 / 282,597 | 538 / 284,009 | -7 / +0.5% |
| school_computers | 646 / 421,224 | 642 / 432,294 | -4 / +2.6% |
| school_music | 1402 / 961,860 | 1397 / 965,482 | -5 / +0.4% |
| school_art | 190 / 118,901 | 185 / 119,898 | -5 / +0.8% |
| school_corridor | 820 / 364,529 | 809 / 361,687 | -11 / -0.8% |
| school_canteen | 292 / 147,814 | 288 / 145,326 | -4 / -1.7% |
| school_canteen2 | 737 / 369,563 | 720 / 378,705 | -17 / +2.5% |
| school_nurse | 238 / 133,550 | 231 / 132,726 | -7 / -0.6% |

\* Animals walk through this view, so both were measured again in one session.

Scene files grew: home 1.84 to 2.42 MB, school 4.46 to 4.67, chapel 0.44 to 0.53, Mystery House 1.51 to 1.76, barn 0.41 to 0.62.
