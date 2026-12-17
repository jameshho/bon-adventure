# Hedges and shrubs along the sidewalks — 16 December 2026

Record: [design brief](../../guides/TOWN_DESIGN_BRIEF.md#road-lines-and-planted-beds--16-december-2026).
User request (16 Dec): "maybe some bushes", "make sure not to add too much stuff so that the game
would be slow"; approved after the road lines ("yes commit, then add the hedges and bushes").
Base step `sidewalk_planting` (`outdoor_dressing.gd::plant_sidewalks()`), baked into
`scenes/town/base.scn`. Not yet reviewed by the user.

## What was added

Low planting groups on the lawn just past the loop road's **outer** sidewalk (9.4 town units from
the road's centre line, 0.95 past the sidewalk's edge), at most one group per 16 units of road.
A scan in half-unit steps slides each group to the next spot where it passes the outdoor
dressing's keep-clear test (drives, car parks, entrance walks, doors, buildings, vehicles, minigame
spots, and the earlier dressing's trees, benches, lamps and hedges). It tries, in turn:

- a clipped hedge (4.2 long) between two domed shrubs (two of every three groups);
- a yew between two loose shrubs (every third);
- a pair of domed shrubs.

Bake log: **19 groups**: 2 hedges, 38 shrubs, 4 yews. Most of the outer edge is car parks and
drives that reach the sidewalk, or the earlier street trees, so most free stretches are short
and take a pair. The groups sit along the north road (hospital, school, warehouse), the west and
east roads between lots, and the south road (home to the restaurants).

Same as every hedge and shrub of the dressing: no movement collision; only the existing words
"hedge" and "shrub" (each plant has its StudyArea); the beds' two greens; plant draw distance
60 m (about 27 m after render_culling). Not placed inside the loop (the park side), as the rest of
the dressing.

## Views

`capture.gd` is the road-lines capture with this folder. `before` is the
[road-lines after set](../road-lines-20261216/) (commit 3b256660, the state this step starts
from); `after-*.jpg` here. Clearest: `walk-north-street` (hedge group by the hospital),
`walk-school-front`, `walk-home-street`, `walk-restaurants`. Aerial views are 30+ m away and
show none of it (plants are hidden there).

## Cost

Draw calls / triangles, mean of 10 frames, native macOS build, same cameras; "phone" is
`VT_PHONE=1` on desktop hardware. "Before" numbers are the road-lines after runs (same build).

| View | Desktop before | Desktop after | Phone before | Phone after |
| --- | --- | --- | --- | --- |
| walk-shops-west | 511 / 354,528 | 514 / 359,472 | 225 / 209,842 | 226 / 214,210 |
| walk-bakery-lot | 428 / 304,315 | 428 / 304,315 | 273 / 209,176 | 273 / 209,176 |
| walk-north-street | 938 / 244,952 | 941 / 247,988 | 640 / 198,687 | 643 / 201,723 |
| walk-school-front | 1308 / 305,668 | 1309 / 306,352 | 743 / 200,829 | 744 / 201,513 |
| walk-warehouse-airport | 851 / 282,937 | 852 / 282,949 | 452 / 240,346 | 452 / 240,346 |
| walk-furniture-sports | 271 / 95,170 | 272 / 97,186 | 250 / 90,144 | 251 / 92,160 |
| walk-east-shops | 625 / 309,861 | 627 / 310,533 | 398 / 206,377 | 400 / 207,049 |
| walk-clothing | 525 / 164,580 | 525 / 164,580 | 324 / 114,584 | 324 / 114,584 |
| walk-police | 351 / 184,793 | 351 / 184,793 | 347 / 183,593 | 347 / 183,593 |
| walk-restaurants | 577 / 269,954 | 578 / 272,306 | 377 / 221,245 | 378 / 223,597 |
| walk-home-street | 987 / 500,660 | 988 / 501,332 | 697 / 337,863 | 698 / 338,535 |
| walk-burger | 156 / 113,747 | 156 / 113,747 | 127 / 103,934 | 127 / 103,934 |
| air-west-shops | 390 / 273,556 | 390 / 273,556 | 228 / 169,485 | 228 / 169,485 |
| air-bakery | 388 / 284,464 | 388 / 284,464 | 245 / 158,888 | 245 / 158,888 |
| air-north-west | 313 / 111,230 | 313 / 111,230 | 247 / 97,776 | 247 / 97,776 |
| air-hospital-school | 1241 / 302,817 | 1242 / 302,829 | 877 / 240,500 | 878 / 240,512 |
| air-warehouse-airport | 806 / 275,536 | 806 / 275,536 | 439 / 234,167 | 439 / 234,167 |
| air-east-shops | 533 / 205,451 | 533 / 205,451 | 379 / 160,417 | 379 / 160,417 |
| air-clothing | 506 / 164,596 | 507 / 164,608 | 203 / 98,968 | 204 / 98,980 |
| air-police | 479 / 223,205 | 479 / 223,205 | 350 / 170,239 | 350 / 170,239 |
| air-restaurants | 503 / 237,679 | 503 / 237,679 | 362 / 172,000 | 362 / 172,000 |
| air-home | 784 / 310,684 | 784 / 310,684 | 468 / 229,482 | 468 / 229,482 |
| air-south-west-lawn | 252 / 225,121 | 253 / 225,222 | 247 / 224,809 | 247 / 224,809 |
| air-mystery-bank | 428 / 265,153 | 428 / 265,153 | 281 / 181,875 | 281 / 181,875 |
| road-north-crossing | 1057 / 662,614 | 1058 / 662,626 | 502 / 419,049 | 503 / 419,061 |
| road-east-drives | 682 / 824,551 | 683 / 824,839 | 214 / 313,591 | 214 / 313,591 |
| road-air-east | 508 / 353,710 | 510 / 354,286 | 186 / 158,787 | 186 / 158,787 |
| road-clothing-edge | 748 / 549,986 | 748 / 549,986 | 290 / 257,986 | 290 / 257,986 |
| road-air-south | 989 / 532,863 | 990 / 533,535 | 640 / 355,826 | 641 / 356,498 |

Mean over 29 views: desktop +0.7 draw calls, +554 triangles; phone +0.5 draw calls, +500 triangles. Largest: +3 draw calls and +4,944 triangles (walk-shops-west, desktop).
