# Fronts of hospital, airport with tower, bank, police, warehouse and school (24 Dec 2026)

Walls, windows, entrances, awnings, signs and flowers, in the same family as [the five big shops](../shop-fronts-20261224/README.md):
white posts and window frames, a porch at the door, flower troughs. Hospital mint and coral, airport pale sky and cobalt,
bank cream and blue, police lavender and navy, warehouse sand and teal, school peach and brick red.
Trees, hedges, pavements, car parks and the shared town scene are not touched. Each scene has one new step, `civic_front`; the drawing
script is not kept (the scenes are the source). Hospital, airport, tower and school use the glazed door of `scripts/world/shop_door.gd`
(`"look": "shop"` in `data/buildings.json`).

- `capture.gd`: the views below. `verify.gd`: old scenes against new ones; the only differences are the letterings AIRPORT, BANK and
  SCHOOL, moved onto their new boards. `doors.gd`: the four closed doors open and shut exactly.
- `*.jpg`: before (left) and after (right), phone quality.

Both sides are measured with the new trees, hedges and leafy squares in place. The outsides of hospital and school were baked again with
the new hedges. When the school was baked, the front window sills were kept out of the back corridor's room mesh (a one-time change of
`tools/light_bake.gd` in a copy); otherwise that mesh is drawn from the street, about 2400 triangles.

| View (phone quality, 1280 x 720) | Draws | Triangles |
| --- | --- | --- |
| ho1_front | 868 → 844 | 240127 → 248504 (+3.5%) |
| ho2_left | 1195 → 1165 | 345909 → 349697 (+1.1%) |
| ho3_right | 737 → 725 | 199558 → 202478 (+1.5%) |
| ho4_door | 827 → 804 | 394252 → 402641 (+2.1%) |
| ho5_back | 1851 → 1821 | 957491 → 961340 (+0.4%) |
| ho7_near | 926 → 899 | 339429 → 347350 (+2.3%) |
| ho6_in | 491 → 489 | 358143 → 361748 (+1.0%) |
| ai1_front | 416 → 399 | 66562 → 68627 (+3.1%) |
| ai2_left | 276 → 263 | 55374 → 57906 (+4.6%) |
| ai3_right | 938 → 920 | 339846 → 341881 (+0.6%) |
| ai4_door | 279 → 264 | 127341 → 129877 (+2.0%) |
| ai5_back | 1707 → 1690 | 934882 → 936905 (+0.2%) |
| ai6_tower | 392 → 375 | 127540 → 133052 (+4.3%) |
| ai7_towerdoor | 221 → 211 | 73800 → 76808 (+4.1%) |
| ai8_in | 520 → 504 | 468975 → 470552 (+0.3%) |
| ba1_front | 254 → 249 | 186643 → 187782 (+0.6%) |
| ba2_left | 316 → 311 | 164606 → 165745 (+0.7%) |
| ba3_right | 334 → 329 | 224540 → 225679 (+0.5%) |
| ba4_door | 314 → 309 | 233635 → 234774 (+0.5%) |
| ba5_back | 988 → 984 | 813320 → 816091 (+0.3%) |
| ba6_in | 451 → 447 | 428541 → 429936 (+0.3%) |
| po1_front | 346 → 336 | 235629 → 205815 (-12.7%) |
| po2_left | 319 → 310 | 198094 → 172838 (-12.7%) |
| po3_right | 600 → 591 | 264683 → 248163 (-6.2%) |
| po4_door | 335 → 324 | 204724 → 174900 (-14.6%) |
| po5_back | 1577 → 1570 | 941016 → 945236 (+0.4%) |
| po6_in | 464 → 446 | 320939 → 289899 (-9.7%) |
| wa1_front | 571 → 546 | 173845 → 181098 (+4.2%) |
| wa2_left | 560 → 540 | 231767 → 236249 (+1.9%) |
| wa3_right | 851 → 831 | 395977 → 398691 (+0.7%) |
| wa4_door | 692 → 673 | 291788 → 295591 (+1.3%) |
| wa5_back | 1214 → 1194 | 543150 → 548173 (+0.9%) |
| wa6_in | 430 → 426 | 386448 → 388170 (+0.4%) |
| sc1_front | 615 → 591 | 174345 → 183039 (+5.0%) |
| sc2_left | 804 → 787 | 299979 → 300356 (+0.1%) |
| sc3_right | 815 → 797 | 275558 → 275908 (+0.1%) |
| sc4_door | 516 → 495 | 194670 → 198316 (+1.9%) |
| sc5_wing | 827 → 809 | 272805 → 272835 (+0.0%) |
| sc6_wing2 | 587 → 569 | 159510 → 165693 (+3.9%) |
| sc8_near | 743 → 718 | 217294 → 221310 (+1.8%) |
| sc7_in | 1112 → 1107 | 829002 → 831207 (+0.3%) |

No view has more draws; no view is over +5% triangles.

| Scene file | Bytes before → after |
| --- | --- |
| hospital | 1,865,662 → 1,910,603 (+2%) |
| airport | 1,624,509 → 1,650,860 (+2%) |
| bank | 808,743 → 863,107 (+7%) |
| police | 804,767 → 883,475 (+10%) |
| warehouse | 629,942 → 698,958 (+11%) |
| school | 4,516,044 → 4,558,480 (+1%) |
| outside/hospital | 749,253 → 769,792 (+3%) |
| outside/airport | 384,890 → 426,399 (+11%) |
| outside/school | 748,847 → 750,582 (+0%) |
