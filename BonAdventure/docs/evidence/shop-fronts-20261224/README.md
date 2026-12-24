# The five big shops from the outside (24 Dec 2026)

Supermarket, electronics, sports, furniture and clothing: walls, windows, door surrounds, awnings, sign boards,
planters and the walls a player walks past. One family (whitewash posts with a coloured foot, scalloped awnings, round
columns at the door, flower troughs, white window frames with flower boxes), each shop in its own colour. Roofs,
pavements and car parks are not touched. Each shop has one step, `calm_front`, drawn by `scripts/buildings/shop_fronts.gd`.
The closed doors are drawn by `scripts/world/shop_door.gd` (`"look": "shop"` in `data/buildings.json`).

- `capture.gd`: the views below, with draws and triangles. Inside views: `../shops-20261223/capture.gd`.
- `verify.gd`: old scenes against new ones. The only differences are four sign letterings that moved by up to 80 cm onto their
  new boards (same words) and the click boxes of the four shop hedges, 8 mm taller or less.
- `doors.gd`: the four closed doors open and shut exactly.
- `*.jpg`: before (left) and after (right), phone quality.

## Outside (phone quality, 1280 x 720)

| View | Draws | Triangles |
| --- | --- | --- |
| su1_front | 304 → 305 | 137554 → 144021 (+4.7%) |
| su2_left | 442 → 442 | 274777 → 276861 (+0.8%) |
| su3_right | 512 → 512 | 207788 → 214945 (+3.4%) |
| su4_door | 610 → 609 | 469654 → 471714 (+0.4%) |
| su5_back | 1275 → 1276 | 1112126 → 1115802 (+0.3%) |
| el1_front | 261 → 261 | 165460 → 157278 (-4.9%) |
| el2_left | 383 → 383 | 204735 → 196425 (-4.1%) |
| el3_right | 327 → 327 | 238533 → 230351 (-3.4%) |
| el4_door | 266 → 266 | 191863 → 183681 (-4.3%) |
| el5_back | 1493 → 1494 | 1016808 → 1020878 (+0.4%) |
| sp1_front | 350 → 350 | 238202 → 230242 (-3.3%) |
| sp2_left | 1091 → 1090 | 449221 → 435775 (-3.0%) |
| sp3_right | 275 → 273 | 176364 → 168224 (-4.6%) |
| sp4_door | 466 → 465 | 286927 → 273597 (-4.6%) |
| sp5_back | 1877 → 1877 | 1107646 → 1118934 (+1.0%) |
| fu1_front | 204 → 202 | 119026 → 92820 (-22.0%) |
| fu2_left | 979 → 978 | 487599 → 471340 (-3.3%) |
| fu3_right | 158 → 155 | 86586 → 64308 (-25.7%) |
| fu4_door | 339 → 340 | 198199 → 181875 (-8.2%) |
| fu5_back | 1633 → 1635 | 1012320 → 1023014 (+1.1%) |
| cl1_front | 301 → 300 | 130664 → 129551 (-0.9%) |
| cl2_left | 468 → 467 | 158775 → 157788 (-0.6%) |
| cl3_right | 282 → 280 | 127838 → 122943 (-3.8%) |
| cl4_door | 347 → 346 | 168489 → 167256 (-0.7%) |
| cl5_back | 1625 → 1629 | 1196873 → 1205740 (+0.7%) |

## Inside

| View | Draws | Triangles |
| --- | --- | --- |
| su1_door | 390 → 391 | 342231 → 345547 (+1.0%) |
| su2_se | 440 → 441 | 395429 → 398721 (+0.8%) |
| su3_ne | 514 → 515 | 478379 → 481695 (+0.7%) |
| su4_nw | 729 → 730 | 628619 → 632191 (+0.6%) |
| su5_sw | 662 → 663 | 467282 → 470402 (+0.7%) |
| su6_mid | 89 → 90 | 81699 → 85263 (+4.4%) |
| su7_high | 543 → 544 | 469085 → 472669 (+0.8%) |
| su9_front | 400 → 399 | 314725 → 315967 (+0.4%) |
| sp1_door | 209 → 213 | 248259 → 259755 (+4.6%) |
| sp2_a | 216 → 219 | 246336 → 257762 (+4.6%) |
| sp3_b | 280 → 282 | 259605 → 265649 (+2.3%) |
| sp4_c | 506 → 505 | 494629 → 505381 (+2.2%) |
| sp5_d | 986 → 986 | 557566 → 563120 (+1.0%) |
| sp6_mid | 162 → 164 | 134980 → 141046 (+4.5%) |
| sp7_high | 222 → 225 | 258372 → 269119 (+4.2%) |
| sp9_front | 344 → 344 | 253061 → 245101 (-3.1%) |
| el1_door | 195 → 197 | 157669 → 162155 (+2.8%) |
| el2_a | 273 → 275 | 195399 → 199775 (+2.2%) |
| el3_b | 272 → 274 | 168924 → 173410 (+2.7%) |
| el4_c | 528 → 528 | 443791 → 435173 (-1.9%) |
| el5_d | 542 → 542 | 450701 → 442511 (-1.8%) |
| el7_high | 258 → 259 | 190198 → 194380 (+2.2%) |
| el9_front | 264 → 264 | 166708 → 158526 (-4.9%) |
| fu1_door | 179 → 182 | 122775 → 134597 (+9.6%) |
| fu2_a | 167 → 168 | 105398 → 110756 (+5.1%) |
| fu3_b | 367 → 371 | 149273 → 160801 (+7.7%) |
| fu4_c | 258 → 257 | 184891 → 190045 (+2.8%) |
| fu5_d | 665 → 667 | 360167 → 371483 (+3.1%) |
| fu6_mid | 74 → 76 | 38453 → 43851 (+14.0%) |
| fu7_high | 175 → 175 | 106402 → 111670 (+5.0%) |
| fu9_front | 207 → 205 | 119570 → 93364 (-21.9%) |
| cl1_door | 188 → 190 | 163633 → 168882 (+3.2%) |
| cl2_a | 177 → 179 | 146437 → 151734 (+3.6%) |
| cl3_b | 311 → 312 | 192859 → 198074 (+2.7%) |
| cl4_c | 459 → 457 | 334274 → 328927 (-1.6%) |
| cl5_d | 612 → 610 | 451255 → 445904 (-1.2%) |
| cl7_high | 325 → 325 | 194241 → 198772 (+2.3%) |
| cl9_front | 302 → 301 | 132300 → 131187 (-0.8%) |

Over the limit of +5% triangles: furniture inside (fu1, fu2, fu3, fu6), because its open glass front is drawn from inside;
these are light views. Some views have 1 to 4 draws more.

| Scene file | Bytes before → after |
| --- | --- |
| supermarket | 2,760,218 → 2,828,777 (+2%) |
| electronics | 1,319,342 → 1,360,212 (+3%) |
| sports | 897,396 → 966,839 (+8%) |
| furniture | 761,917 → 840,745 (+10%) |
| clothing | 541,322 → 603,566 (+11%) |
| outside/supermarket | 347,719 → 369,821 (+6%) |
| outside/electronics | 126,067 → 158,630 (+26%) |
| outside/sports | 196,208 → 214,692 (+9%) |
| outside/clothing | 135,982 → 190,894 (+40%) |

The files grew: the drawings are new shapes, and hardly any furniture meshes were left to share.
