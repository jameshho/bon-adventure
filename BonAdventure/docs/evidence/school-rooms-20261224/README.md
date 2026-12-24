# The school's rooms, second round (24 Dec 2026)

The first round mostly changed colours ([notes](../homes-looks-20261223/README.md)); this one gives each room something to look at.
Built, **not yet reviewed**. Every picture: before (22 Dec) left, after right.

| Place | What changed | Picture |
| --- | --- | --- |
| Library, front | Reading nook: beanbags on a round rug under a cloth canopy with a lamp, low shelves behind; new office desk | `library-nook` |
| Library, reading room | Wall of three arched bookcases with cupboards and a ladder on a brass rail; softer chairs and flags | `library-reading-room` |
| Library, sorting side | Librarian's panelled desk with lamp and bell, oak posts and frames round the shelves, a sand carpet instead of coral so the six genre colours stand out | `library-desk` |
| Classroom | Shelf over the board, cubbies under it, rounded desks, a teacher's table, a reading tent, things the class has made | `class` |
| Craft corner | Long shelf of materials and models under the paintings, picture-book shelf by the beanbags | `craft-corner` |
| Corridor | Coats and bags on hooks over cubbies, two boards of children's drawings | `corridor` |
| Entrance | Oak frame round the door, a sun mat, a shelf, the trophies in an arched cabinet | `entrance` |
| Music room | Low oak stage with curtains, scalloped pelmet and painted backdrop; instruments on a wall board over drawers | `music` |

- **How:** the school step `soft_rooms` (`scripts/buildings/school_rooms.gd`) was reworked and baked again from the scene as it was
  before the first round, so nothing of that round is left underneath.
- **Kept:** every word, click area, seat, door, light, sign and old collider. Desk Dash's desks, chairs and board stand where they stood.
- **New:** 12 blockers where new furniture stands. The stage is 5 cm high and drawn only: you walk over it as before.
- **Lighter:** leaves of the two window boxes (11,000 triangles), hair-thin tops of wall rails, plant leaves; pieces now belong to
  their own room (at the town's origin, one mesh ran through the whole school and every room drew it).

## Checks (24 Dec)

- `../homes-looks-20261223/verify.gd -- <old scenes>`: 1,815 things in the two school scenes, 0 failures. `seats.gd`: the same 426 seats
  in town; only the nurse's two beds moved, by 2 cm. The stamp coin over the nurse's bed is free.
- In a clean clone with only these files added: no missing file, and runtime_resources, building_access, unstuck, seats_swan_boats,
  library_shelves, library_sorting, grammar_class and app_flow pass. On the bake just before (the craft shelf was then 19 cm deeper):
  building_lookup, interaction, npc_registry, vocabulary_categories and tutorial pass.
- building_access found that deeper shelf in the way beside the walk between classroom and craft corner: the shelf was made slim.
- Every one of the 40 views has fewer or equal draws, but `k_desk` (+1: the return cart holds other books each time).
- Not checked: a real phone, night light, Desk Dash and the sorting game played by hand.

## Cost

`school.scn` 4.52 MB (22 Dec: 4.46, first round 4.67), 162,353 triangles (169,561; 175,189). `outside/school.scn` 0.65 MB (0.82).
Phone mode (`VT_PHONE=1`), draws / triangles. `sc_` and `k_` views are extra ones: `capture.gd` of the first round with the `at=` lines below.

| View | Before | After | Change |
| --- | --- | --- | --- |
| school_front | 559 / 180,604 | 546 / 146,868 | -13 / -18.7% |
| school_hall | 464 / 186,467 | 453 / 173,592 | -11 / -6.9% |
| school_library | 234 / 140,624 | 227 / 131,475 | -7 / -6.5% |
| school_library2 | 992 / 451,203 | 973 / 423,710 | -19 / -6.1% |
| school_class | 670 / 418,255 | 664 / 390,869 | -6 / -6.5% |
| school_class2 | 520 / 282,873 | 507 / 261,048 | -13 / -7.7% |
| school_science | 546 / 284,146 | 540 / 278,193 | -6 / -2.1% |
| school_computers | 622 / 403,268 | 615 / 382,717 | -7 / -5.1% |
| school_music | 1317 / 750,392 | 1303 / 735,431 | -14 / -2.0% |
| school_art | 191 / 118,963 | 184 / 91,297 | -7 / -23.3% |
| school_corridor | 808 / 377,277 | 786 / 338,273 | -22 / -10.3% |
| school_canteen | 291 / 147,982 | 288 / 124,420 | -3 / -15.9% |
| school_canteen2 | 717 / 357,569 | 697 / 321,736 | -20 / -10.0% |
| school_nurse | 237 / 133,794 | 227 / 123,647 | -10 / -7.6% |
| sc_lobby | 424 / 265,296 | 415 / 246,697 | -9 / -7.0% |
| sc_entry | 1449 / 1,127,803 | 1433 / 1,106,023 | -16 / -1.9% |
| sc_lockers | 518 / 260,870 | 508 / 233,671 | -10 / -10.4% |
| sc_benches | 728 / 345,022 | 709 / 309,540 | -19 / -10.3% |
| sc_board | 376 / 228,154 | 360 / 208,986 | -16 / -8.4% |
| sc_craft | 676 / 418,699 | 665 / 392,816 | -11 / -6.2% |
| sc_stage | 176 / 117,987 | 168 / 102,882 | -8 / -12.8% |
| sc_instruments | 843 / 376,913 | 822 / 342,378 | -21 / -9.2% |
| sc_nook | 822 / 427,323 | 816 / 417,614 | -6 / -2.3% |
| sc_bookwall | 375 / 185,729 | 359 / 161,217 | -16 / -13.2% |
| sc_desk | 849 / 302,596 | 841 / 281,321 | -8 / -7.0% |
| sc_shelves | 592 / 327,124 | 589 / 314,112 | -3 / -4.0% |
| k_tent | 664 / 376,779 | 655 / 359,248 | -9 / -4.7% |
| k_nook | 609 / 404,524 | 605 / 400,277 | -4 / -1.0% |
| k_door | 578 / 363,945 | 577 / 362,798 | -1 / -0.3% |
| k_cloak | 751 / 494,390 | 741 / 482,908 | -10 / -2.3% |
| k_gallery | 296 / 164,709 | 288 / 153,430 | -8 / -6.8% |
| k_peg | 948 / 469,238 | 932 / 445,472 | -16 / -5.1% |
| k_stage | 151 / 98,284 | 144 / 88,626 | -7 / -9.8% |
| k_desk | 632 / 296,523 | 633 / 285,670 | +1 / -3.7% |
| k_teach | 368 / 155,187 | 353 / 139,746 | -15 / -9.9% |
| k_canopy | 621 / 394,455 | 617 / 382,430 | -4 / -3.0% |
| k_doorin | 1276 / 1,076,564 | 1274 / 1,078,898 | -2 / +0.2% |
| k_ladder | 330 / 182,868 | 312 / 161,709 | -18 / -11.6% |
| k_gallery2 | 259 / 131,736 | 253 / 131,955 | -6 / +0.2% |
| k_craft | 770 / 358,880 | 758 / 341,364 | -12 / -4.9% |

```
"at=sc_lobby;S;-1.2,1.7,-3;2.4,1.2,5.5"
"at=sc_entry;S;0,1.7,3;0,1.9,-9"
"at=sc_lockers;S;-5,1.75,9.3;-12.5,1.1,12.4"
"at=sc_benches;S;-26,1.75,9.6;-16,1.3,12"
"at=sc_board;S;-6.4,1.8,-1.5;-6.4,1.7,8.6"
"at=sc_craft;S;-13.2,1.8,4;-18.5,1.0,-8"
"at=sc_stage;S;-19.8,1.8,13;-20.8,1.3,25.6"
"at=sc_instruments;S;-24.5,1.8,20;-13.6,1.3,16.5"
"at=sc_nook;S;2.6,1.8,1;9.5,1.4,-7"
"at=sc_bookwall;S;25.5,1.8,14.5;15.7,1.7,21.5"
"at=sc_desk;S;18.5,1.8,-7.5;27,1.1,0.5"
"at=sc_shelves;S;15,1.8,-8;22,1.5,5.4"
"at=k_tent;S;-5.2,1.7,-1;-9.2,1.0,-4.5"
"at=k_nook;S;4,1.8,-1;7.6,1.6,-6.5"
"at=k_door;S;0.3,1.7,-3;0,1.8,-9"
"at=k_cloak;S;-3,1.7,8.0;-5,1.1,5.8"
"at=k_gallery;S;-20,1.7,6.4;-23.6,1.4,8.8"
"at=k_peg;S;-17.3,1.7,17.5;-16.7,1.3,12.3"
"at=k_stage;S;-17,1.8,15;-21.5,1.3,25.6"
"at=k_desk;S;22.2,1.7,-3;26,.9,-.3"
"at=k_teach;S;-7.5,1.7,.8;-10.4,.9,4"
"at=k_canopy;S;4.4,1.7,-4.5;8.5,1.7,-9"
"at=k_doorin;S;0,1.7,-6;0,1.6,-12"
"at=k_ladder;S;20.5,1.7,19;15.7,1.5,21.8"
"at=k_gallery2;S;-1,1.7,6.4;-3,1.3,8.8"
"at=k_craft;S;-21,1.8,-4;-13,.9,-9"
```
