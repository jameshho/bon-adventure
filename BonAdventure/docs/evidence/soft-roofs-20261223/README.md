# One family of roofs (24 Dec 2026)

Not yet reviewed by the user. Before is left, after is right: [school, shops, bakery](roofs-1.jpg), [mystery house, supermarket, restaurants](roofs-2.jpg), [airport, police, warehouse, bank](roofs-3.jpg), [hospital, barn, hen house, chapel](roofs-4.jpg), [the drawn town map](town-map.jpg) (a trial drawing; the taquería and warehouse changed colour after it).

The flat, loud slabs of 14 buildings now wear big soft tiles with hips and a ridge, in a gentle tone of each building's own colour. Nine have skylights and three have a chimney. Heights, outlines, collisions, words and signs stay. The home already fitted and is untouched. Barn, chapel, mystery house, Alta Cocina and the bank's peaked roof keep their shapes and changed colour only.

Colours and sizes: the table in `scripts/buildings/town_roofs.gd`; tiles, skylight and chimney: `soft_roofs.gd`. Each building has a step `soft_roof`. The tiles join the building's merged shell, so they cost no draw of their own.

## Phone mode (VT_PHONE=1), same base, old and new buildings
| View | Draws | Triangles |
|---|---|---|
| b-car-park | 174 → 174 | 80913 → 82875 (+2.4%); one run read 85443 with traffic in view |
| b-corner | 175 → 175 | 84134 → 84666 (+0.6%) |
| b-street-west | 247 → 247 | 657738 → 658578 (+0.1%) |
| b-street | 461 → 462 | 354827 → 358861 (+1.1%) |
| r-east | 357 → 356 | 147059 → 148185 (+0.8%) |
| r-home | 594 → 594 | 224720 → 224722 (+0.0%) |
| r-north-east | 346 → 346 | 180358 → 181170 (+0.5%) |
| r-north-west | 328 → 327 | 151844 → 153614 (+1.2%) |
| r-school | 396 → 397 | 186713 → 190742 (+2.2%) |
| r-south-west | 301 → 301 | 176129 → 176763 (+0.4%) |
| r-south | 308 → 308 | 135938 → 137718 (+1.3%) |
| r-west | 251 → 251 | 162366 → 163202 (+0.5%) |

The 30 building files together grow 2.7% (29.2 → 29.9 MB); the small outside-only files grow most (school 0.82 → 0.98 MB).

## Checks (trial copy, 24 Dec 2026)
Runtime resources 633, rooftops 261, building access 501, compact layout 575, map facades, aircraft 36, vehicle boarding 131, part 2 1165, road physics 253: 0 failures. `verify.gd` (pass a folder with the old scenes): every word, click area and body is the same, except that the bank's floor and the supermarket's walkway got shorter outside.

## Baked in the repository, group by group (24 Dec 2026)
- Alta Cocina, burger, taquería, bakery: committed with the lighter base step.
- Chapel, mystery house, barn, bank, police, hospital, warehouse, airport, on their redrawn insides: 28 views, draws the same in 26 (one +1 and one +3, most likely moving things), triangles up to +1.8% (one view without a changed building read +2.8%).
- Still to come: school, supermarket, electronics, sports, furniture, clothing.
