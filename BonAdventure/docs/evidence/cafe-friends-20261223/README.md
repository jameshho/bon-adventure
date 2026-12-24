# Friends at the café tables (23 Dec 2026)

The user approved one or two animal friends at the tables of the café, the burger place and the taquería; say hello and they
tell you in one short sentence what they're eating. Built, not yet reviewed. `before-after.jpg`: before left, after right.

| Room | Friend | Eats |
| --- | --- | --- |
| Café | Lola (cat), Hugo (lion) | cheese and fruit; bread and eggs |
| Pizza and Burger | Nina (pig), Paco (bear), opposite each other near the window | hamburger and fries; pizza |
| Taquería | Tito (lion), Clara (pig), wall side | tacos; burrito |

- Existing plush shapes, seated. The food was on those tables already; nothing was added to them.
- A plush is deeper than the gap between a chair and its table, so each of the six chairs moves back 0.5 m at load
  (`pull` in `data/npcs.json`). No bake.
- The lightest shapes were chosen: pig, lion, bear and cat have 29,000 to 52,000 triangles, beagle and crocodile about 140,000.
- Three lines each in `data/phrases.json` (`eats_<food>_<n>`). Sentences aren't voiced, as with every other character.
- From the street they show only at Pizza and Burger. The café and taquería have shut doors and opaque windows.
  On the web their insides load on entering; on the Mac, where every building is loaded, the hidden friends are still drawn.

`verify.gd`: 61 checks (chair under the friend and taken, food in front, at most 0.2 m over the table's edge, no collider left
where the chair stood, talking, every line names the food, at most two a room). `capture.gd` takes the pictures and numbers.

## Cost, phone mode (`VT_PHONE=1`), draws / triangles

| View | Before | After | Change |
| --- | --- | --- | --- |
| bakery_in | 186 / 166,443 | 186 / 166,443 | +0 / +0 |
| bakery_back | 336 / 311,199 | 336 / 311,199 | +0 / +0 |
| bakery_tables | 210 / 209,394 | 248 / 258,466 | +38 / +49,072 |
| bakery_booths | 165 / 214,244 | 165 / 214,244 | +0 / +0 |
| bakery_near | 232 / 392,292 | 250 / 421,180 | +18 / +28,888 |
| bakery_near2 | 164 / 239,512 | 184 / 291,392 | +20 / +51,880 |
| burger_in | 151 / 74,573 | 151 / 74,573 | +0 / +0 |
| burger_back | 400 / 209,611 | 400 / 209,611 | +0 / +0 |
| burger_near | 305 / 434,004 | 344 / 483,628 | +39 / +49,624 |
| burger_tables | 468 / 348,960 | 508 / 381,044 | +40 / +32,084 |
| taqueria_in | 299 / 242,663 | 320 / 255,759 | +21 / +13,096 |
| taqueria_back | 273 / 345,400 | 316 / 377,648 | +43 / +32,248 |
| taqueria_near | 465 / 362,296 | 506 / 420,104 | +41 / +57,808 |
| street_burger | 353 / 169,027 | 394 / 201,491 | +41 / +32,464 |
| street_burger_far | 254 / 112,248 | 254 / 112,248 | +0 / +0 |
| street_bakery | 226 / 197,464 | 264 / 233,992 | +38 / +36,528 |
| street_taqueria | 324 / 163,778 | 346 / 182,170 | +22 / +18,392 |

These numbers have every building loaded (`VT_NEARBY=0`, as on the Mac). With the web's loading (`VT_NEARBY=1`) the street views of
the café and taquería and the far view of the burger place are unchanged: 98 / 57,300, 131 / 108,287 and 150 / 90,173.
The near burger view went from 307 / 170,423 to 195 / 184,215; the draw counts there are not comparable (the reason was not looked into).

Frame times on this Mac varied more between runs than between before and after, so they show no cost either way. Not measured on a phone.
