# Soft furniture in every room (23 Dec 2026)

The user approved soft, rounded chairs in the cafés and added that all interiors need an upgrade for consistency and
better looks, calmly (patterned living room tiles were declined). Built, not yet reviewed. Pictures: before left, after right.

| Picture | Change |
| --- | --- |
| `cafes.jpg` | Café, taquería, burger place, airport café and gate seats: round cushions, one color family a table or room |
| `alta.jpg` | Alta Cocina: terracotta cushions on chairs, wall benches and bar stools instead of near-black ones |
| `offices.jpg` | Bank, police and warehouse chairs; bank sofas; office chairs in the control tower and furniture store |
| `school.jpg` | Canteen: 8 tables and 16 benches with round edges and wooden legs; the library's chairs |
| `home.jpg` | 6 dining chairs and 4 mahjong chairs |
| `clothing.jpg` | Cream ceiling panel under the roof (the ceiling was crimson; the roof stays pink outside), pink rear wall, counters in the town's wood |
| `home_floor.jpg` | Lighter plain wood floor at home (approved the same evening); the skirting stays |

What broke consistency: about ten kinds of thin, boxy seats, six loud chair colors in the taquería, navy beside sky blue,
black office chairs, block benches with black ends in the canteen, one crimson ceiling, several wood browns.

Code: `scripts/buildings/soft_seats.gd`, used once by a step in each of 12 building scripts. Room layouts, seat nodes, words,
click areas and colliders stay. Eight chairs (bank 2, library 2, airport café 4) used to seat the player backwards or
sideways; they now face away from their back.

## Cost, phone mode (`VT_PHONE=1`), draws / triangles

| bakery_in | 180 / 159,423 | 186 / 166,443 | +6 / +7,020 |
| bakery_back | 606 / 529,389 | 612 / 537,887 | +6 / +8,498 |
| bakery_side | 223 / 196,315 | 228 / 203,361 | +5 / +7,046 |
| taqueria_in | 294 / 229,317 | 299 / 242,663 | +5 / +13,346 |
| taqueria_back | 420 / 377,122 | 418 / 385,858 | -2 / +8,736 |
| burger_in | 157 / 71,893 | 151 / 74,573 | -6 / +2,680 |
| burger_back | 704 / 407,961 | 698 / 414,416 | -6 / +6,455 |
| burger_counter | 720 / 453,820 | 720 / 461,186 | +0 / +7,366 |
| alta_in | 317 / 331,676 | 317 / 338,923 | +0 / +7,247 |
| alta_corner | 461 / 343,037 | 466 / 350,629 | +5 / +7,592 |
| alta_kitchen | 717 / 523,486 | 722 / 533,934 | +5 / +10,448 |
| airport_waiting | 898 / 457,572 | 899 / 466,828 | +1 / +9,256 |
| airport_gate | 173 / 58,342 | 171 / 64,298 | -2 / +5,956 |
| airport_cafe | 112 / 52,018 | 113 / 53,290 | +1 / +1,272 |
| airport_hall | 139 / 65,663 | 142 / 74,747 | +3 / +9,084 |
| tower_cabin | 597 / 441,818 | 562 / 438,126 | -35 / -3,692 |
| bank_lobby | 206 / 110,529 | 211 / 113,973 | +5 / +3,444 |
| bank_sofas | 330 / 279,927 | 336 / 280,427 | +6 / +500 |
| bank_back | 480 / 419,503 | 487 / 422,771 | +7 / +3,268 |
| police_lobby | 133 / 149,685 | 133 / 149,685 | +0 / +0 |
| police_waiting | 332 / 315,636 | 329 / 316,789 | -3 / +1,153 |
| police_rear | 112 / 72,414 | 108 / 72,326 | -4 / -88 |
| police_cell | 88 / 36,203 | 88 / 36,203 | +0 / +0 |
| furniture_in | 211 / 124,253 | 193 / 121,877 | -18 / -2,376 |
| furniture_back | 759 / 418,892 | 743 / 417,968 | -16 / -924 |
| furniture_west | 267 / 128,959 | 260 / 128,215 | -7 / -744 |
| clothing_in | 178 / 176,779 | 178 / 176,779 | +0 / +0 |
| clothing_back | 451 / 351,726 | 451 / 351,726 | +0 / +0 |
| warehouse_reception | 63 / 28,135 | 62 / 27,655 | -1 / -480 |
| school_hall | 464 / 180,594 | 464 / 186,467 | +0 / +5,873 |
| school_library | 946 / 327,799 | 947 / 328,949 | +1 / +1,150 |
| school_computers | 741 / 258,779 | 742 / 259,860 | +1 / +1,081 |
| school_class | 689 / 422,303 | 691 / 424,515 | +2 / +2,212 |
| school_craft | 644 / 418,857 | 646 / 421,204 | +2 / +2,347 |
| school_reading | 213 / 129,441 | 211 / 134,955 | -2 / +5,514 |
| school_music | 184 / 114,854 | 184 / 114,945 | +0 / +91 |
| school_canteen | 220 / 134,174 | 218 / 139,951 | -2 / +5,777 |
| school_nurse | 238 / 133,681 | 238 / 133,550 | +0 / -131 |
| home_living | 465 / 203,941 | 467 / 208,119 | +2 / +4,178 |
| home_living2 | 745 / 450,884 | 746 / 453,932 | +1 / +3,048 |
| home_kitchen | 621 / 348,733 | 622 / 350,357 | +1 / +1,624 |
| home_dining | 378 / 189,288 | 382 / 194,086 | +4 / +4,798 |
| home_study | 136 / 137,799 | 136 / 137,655 | +0 / -144 |
| home_bed | 479 / 445,023 | 480 / 449,110 | +1 / +4,087 |
| home_bed2 | 290 / 151,532 | 289 / 152,954 | -1 / +1,422 |
| home_east | 364 / 179,020 | 367 / 182,019 | +3 / +2,999 |
| **All 46 views** | 18,145 / 11,538,195 | 18,113 / 11,696,184 | -32 / +157,989 |

Counts repeat exactly for most views, but a camera jump can catch a building before its walls are shown (then the picture
lacks walls, with the old scenes too: `police_lobby` and `warehouse_reception` above). Frame rate was not measured.

## Checks

- `verify.gd -- against=<seats recorded before>`: 424 seats, 424 checks, 0 failures (place, word, seat height, direction except the eight).
- `run_checks.py`, 18 affected checks: 17 passed; `police_interior` failed 6 labels because it measured chair legs from the
  mesh's own origin. It now measures from the seat node and passes.
- Drawn surface per cubic metre against the committed scenes, 18 scene files: no difference of 0.25 m² or more above 2 m.
  Street fronts of all 12 buildings photographed old and new: no visible difference except the home's mahjong chairs outside.
- Clothing store and home, baked again later that evening: from above, from two corners, from the street and from far away
  they match the committed scenes, except the home's mahjong chairs. All 12 baked buildings were compared this way, colors included.
- The table above is from before the floor and the ceiling panel. With them the home's 8 views and the clothing store's 2
  views change by at most 3 draws, and by +266 triangles in the clothing store.
- Not checked: sitting on the new chairs in play, a real phone, night light, whether the shader catalogue needs new variants.
- Left as it was: the black office chair in the warehouse reception.

## For the next bake of these buildings

- **Lost meshes (fixed 24 Dec 2026).** The bake tools added merged pieces with automatic names, which can equal a saved piece's
  name; one of the two was then missing from the saved scene. It took the home's flowers and blue band once.
  `tools/bake_names.gd` now gives free names and stops the bake if a piece is lost. Replayed in scratch copies: old tools
  2,831 nodes in `home.scn`, new tools 2,843 and every piece of the committed scene; with the naming switched off the
  bake stopped and saved nothing. All 20 buildings and the base also baked again there without a false alarm.
- **Distance models.** `shell_bake.gd` averages inside colors into a building's "Far stand-in". After baking the clothing store
  or the home, `keep_far.gd` puts the earlier ones back.
