# The five big shops redrawn (23–24 Dec 2026)

Supermarket, electronics, sports, furniture and clothing: rooms and fittings only. Goods, words, garments, seats,
characters and doors kept. Each shop is one step at the end of its unit script; the drawings are in
`scripts/buildings/` `supermarket_market.gd`, `electronics_studio.gd`, `sports_showroom.gd`, `furniture_showroom.gd`
and `clothing_boutique.gd`, all on `shop_fitout.gd` (which extends the chef's kitchen kit).

- `capture.gd`: the views below, with draws and triangles.
- `verify.gd`: old scenes against new ones: word objects, click shapes, colliders, seats, lettering, characters.
- `<shop>-*.jpg`: before (left) and after (right), phone quality.

## Numbers (phone quality, 1280 x 720)

| View | Draws | Triangles |
| --- | --- | --- |
| su1_door | 416 → 388 | 352439 → 348315 (-1.2%) |
| su2_se | 481 → 438 | 403974 → 401919 (-0.5%) |
| su3_ne | 556 → 513 | 487105 → 485003 (-0.4%) |
| su4_nw | 784 → 743 | 691328 → 689110 (-0.3%) |
| su5_sw | 721 → 676 | 523615 → 520428 (-0.6%) |
| su6_mid | 96 → 88 | 96863 → 88251 (-8.9%) |
| su7_high | 586 → 543 | 477751 → 475649 (-0.4%) |
| su9_front | 442 → 403 | 319755 → 318979 (-0.2%) |
| sp1_door | 263 → 210 | 240158 → 246544 (+2.7%) |
| sp2_a | 280 → 216 | 246308 → 253870 (+3.1%) |
| sp3_b | 329 → 277 | 260579 → 261153 (+0.2%) |
| sp4_c | 584 → 524 | 488871 → 492563 (+0.8%) |
| sp5_d | 1070 → 1013 | 612218 → 611138 (-0.2%) |
| sp6_mid | 180 → 162 | 137663 → 142526 (+3.5%) |
| sp7_high | 286 → 221 | 247208 → 254715 (+3.0%) |
| sp9_front | 404 → 347 | 249655 → 255053 (+2.2%) |
| el1_door | 196 → 196 | 180966 → 169460 (-6.4%) |
| el2_a | 275 → 273 | 222325 → 210832 (-5.2%) |
| el3_b | 275 → 275 | 191343 → 179837 (-6.0%) |
| el4_c | 557 → 549 | 673776 → 662591 (-1.7%) |
| el5_d | 576 → 569 | 670683 → 659345 (-1.7%) |
| el7_high | 258 → 258 | 217183 → 205629 (-5.3%) |
| el9_front | 271 → 272 | 192661 → 181783 (-5.6%) |
| fu1_door | 200 → 179 | 124269 → 130309 (+4.9%) |
| fu2_a | 186 → 167 | 108539 → 112932 (+4.0%) |
| fu3_b | 412 → 366 | 154815 → 157787 (+1.9%) |
| fu4_c | 280 → 261 | 159783 → 155774 (-2.5%) |
| fu5_d | 746 → 694 | 426704 → 425830 (-0.2%) |
| fu6_mid | 83 → 74 | 50547 → 45987 (-9.0%) |
| fu7_high | 194 → 175 | 110003 → 113936 (+3.6%) |
| fu9_front | 252 → 209 | 120978 → 127120 (+5.1%) |
| cl1_door | 188 → 185 | 167527 → 168409 (+0.5%) |
| cl2_a | 181 → 173 | 157917 → 151081 (-4.3%) |
| cl3_b | 353 → 309 | 199577 → 199969 (+0.2%) |
| cl4_c | 473 → 468 | 382268 → 383501 (+0.3%) |
| cl5_d | 641 → 616 | 507358 → 496303 (-2.2%) |
| cl7_high | 366 → 323 | 208939 → 201351 (-3.6%) |
| cl9_front | 322 → 302 | 140487 → 135932 (-3.2%) |

Two views are a hair over the rule: `fu9_front` +5.1% triangles (with 43 fewer draws) and `el9_front` one draw more.

| Scene file | Bytes before → after |
| --- | --- |
| supermarket | 2,671,211 → 2,760,218 |
| electronics | 1,380,537 → 1,319,342 |
| sports | 882,232 → 897,396 |
| furniture | 458,489 → 761,917 |
| clothing | 411,022 → 541,322 |

## verify.gd

No word object, click shape, seat or character differs. Listed differences: 2 + 7 + 6 wall letterings moved up to 15 cm
onto their new boards (electronics, sports, clothing), and 3 new colliders for the furniture store's new library wall,
window seat and table. After the bake the far stand-ins were put back with
`docs/evidence/soft-interiors-20261223/keep_far.gd`.
