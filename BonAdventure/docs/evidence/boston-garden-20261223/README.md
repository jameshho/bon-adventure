# The park as Boston's Public Garden (23 and 24 December 2026)

The user: "the whole park should feel like boston public garden. and adjust the trails and fountains to fit it",
"and the willow", "make sure all paths are connected and no weird or extra path". Built by the base steps
`boston_garden` and `washington_new` ([public_garden.gd](../../../scripts/buildings/public_garden.gd)); not yet reviewed.

**Plan** ([overhead picture](plan.jpg)): gate, statue, bridge and east gate on one straight axis; curved arms round two
small fountains enclose two flower beds; a ring round the statue; straight cross walks; winding walks everywhere else;
the lagoon walk kept. Sources: the Friends of the Public Garden, the Boston Landmarks Commission study (section 2.2)
and the user's pictures in the [garden guide](../../guides/public-garden/README.md). Nothing was copied or downloaded.

| Part | Now | Picture (before left) |
| --- | --- | --- |
| Walks | One joined network, one height, round corners, granite edging; every end meets a road, gate, door, bridge or dock | [walks](walks.jpg) |
| Beds and axis | Tulips in bands with a white edge, clipped striped lawns, yews in pairs, chains, benches, lamps, iron fence and gate posts | [beds](beds.jpg) |
| Fountains | Basin 4.7 across (was 9), shell bowl, a bronze swan and a bronze fish, in line with the beds | [fountains](fountains.jpg) |
| Willows | Six (were three), one shared mesh, leaning over the water by the bridge, dock and shore | [willows](willows.jpg) |
| Statue | One line in `scenes/landmarks/washington.tscn` picks it, no bake needed; elegant is in place | [elegant](statue-elegant.jpg), [soft](statue-soft.jpg) |

**Moved:** 14 trees and three willows with their crown platforms, 28 yews, five benches; the festival winter tree in the
ring stands 1.6 units further in, off the walk. No word object is gone.

## Checks

`verify.gd` lists what every walk end meets, and fails on a loose end, a part not joined to the rest, walks side by side
with under 3 m of lawn between them, slivers, sharp corners, a statue that cannot be clicked or is not solid, and
places where the player's own controller stops on any walk, both ways (3 km). With `-- words=<file>` it also compares the
word objects with an earlier base. The chapel door, farm gate and zoo gate are closed until opened, so walks are
checked up to them. `capture.gd` makes the pictures.

## Numbers

Phone mode, 1400 x 800, before (commit b9b4ca96) and after, with the elegant statue. `base.scn`: 15447117 bytes
before, 12309632 after.

| View | Draws before | Triangles before | Draws after | Triangles after |
| --- | --- | --- | --- | --- |
| gate | 217 | 614374 | 139 | 317734 |
| gate-high | 202 | 611583 | 130 | 346195 |
| beds | 243 | 661990 | 127 | 341029 |
| fountain-n | 197 | 368138 | 190 | 259555 |
| fountain-s | 256 | 782625 | 189 | 461040 |
| plaza | 240 | 814228 | 187 | 533780 |
| tutorial | 319 | 637056 | 271 | 491570 |
| picnic | 257 | 615880 | 199 | 491876 |
| axis-east | 228 | 499264 | 194 | 353627 |
| axis-west | 222 | 696865 | 152 | 353741 |
| cross-n | 211 | 724526 | 152 | 436520 |
| cross-s | 225 | 849914 | 147 | 484099 |
| walk-nw | 318 | 531878 | 270 | 343787 |
| walk-sw | 244 | 532279 | 203 | 371125 |
| lagoon-w | 273 | 539198 | 219 | 346974 |
| lagoon-s | 346 | 465739 | 324 | 424268 |
| lagoon-e | 312 | 559612 | 279 | 306936 |
| dock | 322 | 381540 | 308 | 348627 |
| bridge | 230 | 485416 | 193 | 379527 |
| north-gate | 307 | 540324 | 250 | 288316 |
| south-gate | 273 | 538722 | 257 | 321727 |
| sw-gate | 254 | 721908 | 217 | 286395 |
| east-lawn | 158 | 197752 | 157 | 142775 |
| east-gate | 267 | 375857 | 254 | 305753 |
| aerial | 135 | 459797 | 119 | 236830 |
| willow-bridge | 494 | 446775 | 442 | 430362 |
| willow-dock | 339 | 549982 | 324 | 335586 |
| willow-water | 237 | 497810 | 205 | 293605 |
| fountain-near | 303 | 682414 | 256 | 327020 |
| statue-front-right | 254 | 616691 | 211 | 478524 |
| statue-side | - | - | 190 | 565571 |
| statue-bench | - | - | 220 | 530458 |
| flowers | - | - | 187 | 261121 |
