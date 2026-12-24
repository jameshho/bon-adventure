# Rounder trees and hedges, 24 December 2026

Approved in Judgment (84a66c0da25c). Oak, maple, birch, pine and hedge are drawn by `scripts/objects/soft_plants.gd`, used by
`tree_species.gd` and `bush_species.gd`; no scene changed. A tree is one mesh with its trunk, so the trunk cannot vanish before
the crown. Crowns fill the old crown's box: words, click boxes, solids and landing places stay (`verify.gd`, old against new).
Willows, palms, cherry trees, cypresses, fruit trees and the shops' flower hedges are as they were.

| One plant | Triangles before | Now | Far version (about 30 to 50 m and on) | Drawings before | Now |
| --- | --- | --- | --- | --- | --- |
| Oak | 1488 | 1224 | 320 | 11 | 1 |
| Maple | 1320 | 1220 | 320 | 10 | 1 |
| Birch | 1440 to 1536 | 1214 to 1276 | 320 to 352 | 13 to 18 | 1 |
| Pine | 1056 | 762 | 179 | 7 | 1 |
| Hedge, 5.4 long | 2028 | 384 | same | 13 | 1 |

Phone mode, 1280 x 720, 14 views (`capture.gd`): draws never higher, up to 64 fewer (park 240 to 176); triangles 1 to 6% lower in 13
views, 1.3% higher in one (shops street, 230638 to 233568). `before-after.jpg`: before left, after right. `distances.jpg`: 12, 30
and 60 m, day and night, phone mode. Building all twelve trees at the start takes about 55 ms once.

Checks: `verify.gd` 0 failures; coast 3589, 0 failed; `runtime_resources`, `interaction`, `compact_layout`, `day_night`, `language`,
`public_garden` pass. Not checked: a real phone. The hedges baked into `scenes/town/outside/hospital.scn` and `school.scn` still have
the old drawing until those outsides are baked again.
