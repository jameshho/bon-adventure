# The four places to eat, redrawn (23-24 Dec 2026)

Alta Cocina's dining room, Pizza and Burger, the Taquería and the Bakery/Café, inside and at the front door, brought up to
the new Alta Cocina kitchen. Built, not yet reviewed. In every picture: before left, after right.

| Place | Pictures | What changed |
| --- | --- | --- |
| Alta Cocina | [inside](alta.jpg), [front and door](alta-front.jpg) | Sea-green bar with arched shelves instead of the near-black one, calm stone floor, boarded lower walls, light beams, arched window frames, painted plates and sea pictures; striped awning, name board and round trees at the door |
| Pizza and Burger | [counter and kitchen](burger.jpg), [tables](burger-tables.jpg), [front](burger-front.jpg) | Rounded coral counter, white brick-mouthed pizza oven, sea-green fridges and cupboards, menu boards whose pictures no longer cover the words, quiet tiles instead of the yellow checkerboard, coral and mint chairs, awning and flower tubs |
| Taquería | [bar](taqueria.jpg), [papel picado and door](taqueria-party.jpg), [front](taqueria-front.jpg) | Butter-cream walls and clay floor instead of orange on orange, white bar with arches and a tiled band, star piñata, drooping papel picado, woven lamps, scalloped tablecloths, drinks jars, cacti, blanket, guitar; rounded awnings |
| Bakery/Café | [counter and room](cafe.jpg), [booths and workbench](cafe-corners.jpg), [front](cafe-front.jpg) | Rose counter with arched panels, sea-green coffee machine and cupboards, wooden floor instead of the orange checkerboard, boarded walls, lamps over the tables, pictures of a cup and a cake; rounded awnings and flower boxes |

- **Kept:** every word object, seat, area and collider (`verify.gd`: 2,974 checks, 0 failures), all doors, the animal friends and
  their chairs, building sizes, roofs.
- **Old geometry is gone:** cut out of the baked meshes by colour and place, not hidden. A word's own node stays and gets a new mesh.
- **How:** one step per building (`dining_room_soft`, `soft_diner`, `soft_taqueria`, `soft_cafe`), drawn by
  `scripts/buildings/alta_dining.gd`, `burger_room.gd`, `taqueria_room.gd` and `cafe_room.gd` on the shared `eat_rooms.gd`.
- **Less drawn through walls:** indoor pieces have a 60 m range (36 m in Alta Cocina, a 30 m room with shut windows) and are grouped in parts of the room, and the far copy of
  the diner's tables went from 14,720 to 3,060 triangles.

## Cost, phone mode (`VT_PHONE=1`, 1280x720), draws / triangles

| View | Before | After | Draws | Triangles |
| --- | --- | --- | --- | --- |
| a1_door | 326 / 355,511 | 299 / 333,474 | -27 | -6.2 % |
| a2_west | 472 / 394,563 | 431 / 354,708 | -41 | -10.1 % |
| a3_east | 648 / 462,156 | 621 / 429,986 | -27 | -7.0 % |
| a4_bar | 290 / 264,992 | 277 / 255,049 | -13 | -3.8 % |
| a5_front | 563 / 592,584 | 532 / 580,031 | -31 | -2.1 % |
| a6_window | 407 / 366,705 | 391 / 411,574 | -16 | +12.2 % |
| a7_table | 321 / 285,483 | 310 / 263,155 | -11 | -7.8 % |
| a8_host | 510 / 503,091 | 488 / 515,736 | -22 | +2.5 % |
| b1_door | 225 / 219,874 | 221 / 215,170 | -4 | -2.1 % |
| b2_west | 293 / 253,697 | 288 / 257,888 | -5 | +1.7 % |
| b3_east | 692 / 376,311 | 675 / 385,298 | -17 | +2.4 % |
| b4_counter | 149 / 182,436 | 146 / 185,487 | -3 | +1.7 % |
| b5_front | 286 / 180,694 | 282 / 186,723 | -4 | +3.3 % |
| b6_kitchen | 106 / 133,099 | 105 / 137,066 | -1 | +3.0 % |
| b7_table | 320 / 236,131 | 313 / 238,820 | -7 | +1.1 % |
| t1_door | 327 / 283,398 | 311 / 262,571 | -16 | -7.3 % |
| t2_west | 257 / 259,741 | 253 / 254,751 | -4 | -1.9 % |
| t3_east | 567 / 450,234 | 545 / 425,731 | -22 | -5.4 % |
| t4_counter | 178 / 193,489 | 171 / 187,372 | -7 | -3.2 % |
| t5_front | 564 / 482,903 | 549 / 449,823 | -15 | -6.9 % |
| t6_table | 192 / 191,401 | 191 / 182,697 | -1 | -4.5 % |
| c1_door | 187 / 167,115 | 181 / 169,304 | -6 | +1.3 % |
| c2_a | 170 / 154,167 | 166 / 158,354 | -4 | +2.7 % |
| c3_b | 192 / 195,727 | 185 / 197,592 | -7 | +1.0 % |
| c4_counter | 153 / 145,762 | 147 / 152,066 | -6 | +4.3 % |
| c5_front | 625 / 472,235 | 615 / 456,228 | -10 | -3.4 % |
| c6_bench | 374 / 509,626 | 368 / 527,369 | -6 | +3.5 % |
| c7_booth | 348 / 306,149 | 348 / 321,477 | +0 | +5.0 % |
| c8_case | 109 / 173,517 | 101 / 177,639 | -8 | +2.4 % |
| o1_alta | 459 / 399,390 | 426 / 367,040 | -33 | -8.1 % |
| o2_burger | 261 / 179,531 | 256 / 171,508 | -5 | -4.5 % |
| o3_taq | 413 / 295,591 | 398 / 265,777 | -15 | -10.1 % |
| o4_cafe | 255 / 232,628 | 253 / 231,807 | -2 | -0.4 % |

`a6_window` is over the +5 % limit because of a random restaurant customer, a different animal in each run (26,624 triangles before, 43,520
after). Counted by node in that view, Alta Cocina without customers went from 74,068 to 62,871 triangles.

| Scene | Before, bytes | After, bytes | Change |
| --- | --- | --- | --- |
| restaurants.scn | 3,417,690 | 3,214,797 | -6 % |
| burger.scn | 1,045,503 | 1,063,973 | +2 % |
| taqueria.scn | 625,109 | 894,873 | +43 % |
| bakery.scn | 1,075,128 | 1,255,916 | +17 % |

All four together: 6,163,430 before, 6,429,559 after (+4 %). The taquería, café and diner grew, Alta Cocina shrank.
