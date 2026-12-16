# Outdoor dressing between the buildings — 15 December 2026

Record: [design brief](../../guides/TOWN_DESIGN_BRIEF.md#outdoor-dressing-between-the-buildings--15-december-2026).
Built by the base step `outdoor_dressing` (`scripts/buildings/outdoor_dressing.gd`), baked into
`scenes/town/base.scn` with `tools/bake_unit.gd -- base`. Not yet reviewed by the user.

## What was added

Everything is under the base node `OutdoorDressing`, outside the loop road. Totals from the bake
log: 70 trees, 49 kerb runs, 10 forecourts, 36 bollards, 21 hedges, 22 planting beds (107 shrubs,
18 rose bushes), 11 benches (9 with a litter bin), 15 post lamps.

| District | Added |
| --- | --- |
| West shop row (bank, electronics, bakery, Mystery House side) | Kerbs and side hedges on three lots, paved forecourts with bollards at the bank and electronics store, six wall beds, 13 trees, two benches, a lamp at each lot corner |
| North-west (furniture, sports) | Kerbs and hedges on two lots, forecourts (bollards at the furniture store), four side-wall beds with cypress and pine groups behind, 12 trees |
| North (hospital, school, warehouse, airport lot) | Kerbs on four lots, hospital and school forecourts with bollards, five beds, 12 trees on the lawns between the buildings, three street benches. The airfield, apron and the lawn east of the tower stay clear |
| East shop row (clothing, supermarket, police) | Kerbs and hedges on three lots, forecourts (bollards at the police station), four beds, 11 trees, four benches |
| South (restaurants, burger, home street, south lawns) | Kerbs and a hedge on the restaurant lot, a paved yard between the burger door and its drive, three beds, 22 trees (a street row south of the loop road and groups on the two corner lawns), two benches, three street lamps |

Left out by the keep-clear test (listed in the bake log; the data rows stay in the script): 18
pieces. Hedges at the bank lot (Mystery House), two at the warehouse lot and one at the delivery
lot (walked approaches); lamps at the airport apron, the restaurant building corner, the school
front (2) and the burger yard (2); two birches (hospital, warehouse); two cherry trees and a
bench in the burger's front yard (the `BurgerSite` unit's bounds cover it); benches on the
hospital walk and by the supermarket.

Kept clear: the loop road and everything inside it, drives, parking bays, entrance walks, the
airfield and apron, the helipad approach, the mahjong table and home spawn, Dr. Li, Ramon and the
taxi driver, stamp coins, other outdoor props. Trees keep the species scene's trunk cylinder;
benches and lamp posts are solid; kerbs, paving, soil, hedges, shrubs, bollards and bins have no
movement collision.

## Views

`capture.gd` renders the same 12 walking and 12 aerial cameras for `before-*` and `after-*`
(1400 × 800, 2 pm), and four top-down maps with coordinates (`*-plan-ne/nw/se/sw.jpg`):

```
HOME=<scratch home> VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy --always-on-top \
  --resolution 1400x800 --script res://docs/evidence/outdoor-dressing-20261215/capture.gd -- prefix=after
```

(`plan=1` for the maps, `pictures=0` for numbers only, `only=<view prefix>` for a subset.)
Clearest pairs: `air-west-shops`, `air-bakery`, `air-hospital-school`, `air-north-west`,
`air-east-shops`, `air-police`, `walk-shops-west`, `walk-school-front`, `walk-east-shops`,
`walk-furniture-sports`.

Found and fixed from the first after views: birch, pine and cypress crowns vanished at about
30 m while the trunk still showed (scaled below about 0.7 their lobes fall under
`render_culling.gd`'s small-prop size). The step now keeps those species at a minimum size and
gives every tree one draw distance (below).

## Cost

Draw calls / triangles in each view, mean of 10 frames, native macOS build, same cameras.
"Phone" is the same run with `VT_PHONE=1` (the phone settings on desktop hardware); no
measurement was taken on a real phone or in the browser.

| View | Desktop before | Desktop after | Phone before | Phone after |
| --- | --- | --- | --- | --- |
| walk-shops-west | 1630 / 321730 (first view, still loading) | 522 / 353504 | 204 / 197034 | 233 / 208806 |
| walk-bakery-lot | 397 / 287623 | 437 / 302179 | 236 / 193008 | 275 / 207516 |
| walk-north-street | 884 / 213209 | 942 / 241481 | 610 / 184905 | 642 / 197469 |
| walk-school-front | 1178 / 253801 | 1225 / 274341 | 573 / 151895 | 607 / 168107 |
| walk-warehouse-airport | 817 / 271584 | 829 / 277716 | 437 / 236208 | 445 / 239568 |
| walk-furniture-sports | 233 / 75310 | 270 / 93022 | 218 / 72468 | 249 / 87996 |
| walk-east-shops | 579 / 287021 | 613 / 305837 | 366 / 189568 | 394 / 204748 |
| walk-clothing | 483 / 141123 | 519 / 161475 | 296 / 95799 | 322 / 112671 |
| walk-police | 315 / 162713 | 339 / 182093 | 311 / 161513 | 335 / 180893 |
| walk-restaurants | 536 / 232865 | 553 / 242417 | 348 / 210318 | 352 / 210366 |
| walk-home-street | 963 / 485991 | 983 / 496461 | 708 / 339414 | 716 / 341286 |
| walk-burger | 134 / 82137 | 147 / 91677 | 107 / 74642 | 120 / 84182 |
| air-west-shops | 359 / 255532 | 399 / 271576 | 198 / 154243 | 234 / 167743 |
| air-bakery | 348 / 261476 | 398 / 282332 | 209 / 141570 | 251 / 157302 |
| air-north-west | 270 / 90132 | 312 / 108480 | 210 / 80495 | 246 / 95027 |
| air-hospital-school | 1137 / 257710 | 1177 / 276610 | 717 / 195900 | 757 / 214800 |
| air-warehouse-airport | 764 / 261769 | 775 / 265909 | 425 / 228962 | 436 / 233102 |
| air-east-shops | 487 / 178935 | 528 / 200919 | 351 / 139313 | 384 / 158633 |
| air-clothing | 473 / 143060 | 511 / 162764 | 181 / 87278 | 206 / 98354 |
| air-police | 444 / 203501 | 471 / 219197 | 320 / 150631 | 347 / 166327 |
| air-restaurants | 460 / 182393 | 472 / 187349 | 324 / 156065 | 336 / 161021 |
| air-home | 778 / 302328 | 794 / 308748 | 472 / 223641 | 486 / 230037 |
| air-south-west-lawn | 229 / 203274 | 256 / 223266 | 224 / 203012 | 251 / 222954 |
| air-mystery-bank | 392 / 243674 | 436 / 263018 | 264 / 172681 | 289 / 181405 |

Mean over the 23 views after the first: phone settings 352 → 377 draw calls (+25, +7%) and
167,000 → 179,000 triangles (+7%); the largest rise is +42 draw calls (`air-bakery`). Desktop
550 → 582 draw calls.

The first version cost more than twice that (phone mean +56 draw calls, up to +90):
`render_culling.gd` batches only pieces with the same draw distance, and its size rule gave
every kerb run, limb and crown lobe its own, so 620 of the new pieces drew one by one. Now:

- the step gives its own pieces one range (120 m; plants 60 m, which the culling shortens to 27 m
  like the town's other shrubs);
- `tree_species.gd` and `bush_species.gd` have a new `draw_range` export (0 = unchanged, the
  default for every older plant). With it a tree's parts share one range (150 m), its limbs share
  one unit mesh per taper, and the tree disappears as a whole.

Counted in the loaded town (headless, phone settings): the new pieces that draw one by one fell
from 620 to 80 (hedge bodies, lamp heads, forecourts, single kerb runs and soil strips remain);
the batches they are in went from 238 to 231.

## Gazebo roof

Base step `gazebo_roof`. `capture.gd -- prefix=<tag> gazebo=1` renders five views round the
gazebo (`*-gazebo-walk`, `-walk-north`, `-air`, `-eave`, `-under`). Before: a round 64-sided disc
(radius 3.9) under the eight-sided cap (radius 4.13, so 3.82 to its flat sides) showed as a
second round roof below and beside the cap, 0.1 above the cap's base. After: an eight-sided cream
eave board (radius 4.07) with its top at the cap's base. Clearest pair: `gazebo-eave`,
`gazebo-air`. Not changed: the roof's size and low pitch, the thin posts.

## Checks

Results and failing labels are in the
[design brief record](../../guides/TOWN_DESIGN_BRIEF.md#outdoor-dressing-between-the-buildings--15-december-2026).

## Open points

- Benches, lamps, bins and bollards are new street furniture. The storefront pass of 1 Nov 2026
  was limited to "facade and front details only (no new street lamps or benches)"; this task asked
  for them, so the user should confirm they stay.
- The paved forecourts and the burger yard are new ground surfaces (existing walk paving material).
- New trees have no "crown platform" body (the 52 older trees have one, from an old pass): a
  player cannot stand on a new crown.
- The home street has only the street-tree row opposite and benches; the home lawn itself was left
  alone (mahjong table, spawn, future home work).
- The town map picture was not rebaked (no building, entrance or minigame host moved).
