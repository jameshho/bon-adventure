# Road lines and planted beds — 16 December 2026

Record: [design brief](../../guides/TOWN_DESIGN_BRIEF.md#road-lines-and-planted-beds--16-december-2026).
User request (16 Dec): "make sure all the roads are lined", clean edges and some planting,
"without adding too much stuff so the game would be slow". Built by two base steps, baked into
`scenes/town/base.scn` with `tools/bake_unit.gd -- base`. Not yet reviewed by the user.

## What changed

| Step | Change |
| --- | --- |
| `road_lines` | The loop road gets painted lines from its own shader: an even dashed yellow centre line (2.4 dash on a 5.6 period, town units) and a white line 0.45 in from each edge. All lines stop at the 11 crossings; the edge line also stops at the 15 places where the sidewalk opens (drive mouths and the crossings' kerb ramps). The 58 separate yellow dash boxes ("Road center marking*") it replaces were removed |
| `planting_bed_cover` | The 22 wall planting beds of `outdoor_dressing` were brown soil slabs; from beyond about 27 m (where their shrubs are hidden) they read as bare dirt. Each slab is now a low clipped ground cover (0.3 high, the shrubs' green `4f7a40`), and its 125 shrubs and rose bushes stand on it |

How the lines are drawn (`scripts/buildings/road_markings.gd`): the step gives the road mesh UVs
(across 0–1, along = distance in town units) and the road its own copy of the road material with
`markings` on. A one-pixel-high mask texture (one texel per 0.25 along the road; red = first
edge, green = centre, blue = second edge) turns each line off where it must not be painted. The
mask comes from the geometry: crossings are the stripe boxes of `Reference crossing*` projected
onto the road (a lone stripe left from an old crossing near the north road is ignored), and
sidewalk gaps are where the topmost surface 1 unit outside the edge is not the sidewalk paving
(a drive or car park on top, or nothing). Drives and car parks share road.gdshader but keep
`markings` off.

Road edges: the gap list showed every break in the sidewalk is 5–8 units long, i.e. only drive
mouths and crossings, so no lot frontage was left open to the road and no kerb pieces were
added (the planned "clean road edges" item needed nothing).

Unchanged: road shape, collisions, crossings, drives, car parks, vehicles, sidewalks, kerbs,
words. The bed covers have no collision, as the soil had none. The minimap draws the road from its
own ribbon data; it no longer shows the yellow dashes (the map is hidden for now).

## Views

`capture.gd` renders the outdoor-dressing cameras (12 walking, 12 aerial) plus five road views
(`road-north-crossing`, `road-east-drives`, `road-air-east`, `road-clothing-edge`,
`road-air-south`) as `before-*` (the committed world) and `after-*`, 1400 × 800 at 2 pm:

```
HOME=<scratch home> VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy --always-on-top \
  --resolution 1400x800 --script res://docs/evidence/road-lines-20261216/capture.gd -- prefix=after
```

Clearest pairs: `road-clothing-edge`, `road-air-east`, `road-air-south`, `air-bakery` (beds),
`air-west-shops`, `air-clothing`. Run phone measurements with `--always-on-top` and one window at
a time: a window behind another stops redrawing and repeats its last numbers.

## Cost

Draw calls / triangles in each view, mean of 10 frames, native macOS build, same cameras.
"Phone" is the same run with `VT_PHONE=1` (the phone settings on desktop hardware); no
measurement was taken on a real phone or in the browser.

| View | Desktop before | Desktop after | Phone before | Phone after |
| --- | --- | --- | --- | --- |
| walk-shops-west | 518 / 354,272 | 511 / 354,528 | 230 / 209,862 | 225 / 209,842 |
| walk-bakery-lot | 435 / 304,343 | 428 / 304,315 | 276 / 209,188 | 273 / 209,176 |
| walk-north-street | 948 / 244,992 | 938 / 244,952 | 645 / 198,707 | 640 / 198,687 |
| walk-school-front | 1312 / 305,684 | 1308 / 305,668 | 746 / 200,841 | 743 / 200,829 |
| walk-warehouse-airport | 860 / 282,973 | 851 / 282,937 | 457 / 240,366 | 452 / 240,346 |
| walk-furniture-sports | 271 / 95,170 | 271 / 95,170 | 250 / 90,144 | 250 / 90,144 |
| walk-east-shops | 625 / 309,861 | 625 / 309,861 | 398 / 206,377 | 398 / 206,377 |
| walk-clothing | 528 / 164,592 | 525 / 164,580 | 326 / 114,592 | 324 / 114,584 |
| walk-police | 351 / 184,793 | 351 / 184,793 | 347 / 183,593 | 347 / 183,593 |
| walk-restaurants | 587 / 269,994 | 577 / 269,954 | 382 / 221,265 | 377 / 221,245 |
| walk-home-street | 995 / 500,692 | 987 / 500,660 | 702 / 337,883 | 697 / 337,863 |
| walk-burger | 156 / 113,747 | 156 / 113,747 | 127 / 103,934 | 127 / 103,934 |
| air-west-shops | 397 / 273,584 | 390 / 273,556 | 235 / 169,513 | 228 / 169,485 |
| air-bakery | 396 / 284,496 | 388 / 284,464 | 252 / 158,916 | 245 / 158,888 |
| air-north-west | 313 / 111,230 | 313 / 111,230 | 247 / 97,776 | 247 / 97,776 |
| air-hospital-school | 1245 / 302,833 | 1241 / 302,817 | 881 / 240,516 | 877 / 240,500 |
| air-warehouse-airport | 812 / 275,560 | 806 / 275,536 | 445 / 234,191 | 439 / 234,167 |
| air-east-shops | 538 / 205,471 | 533 / 205,451 | 384 / 160,437 | 379 / 160,417 |
| air-clothing | 515 / 164,632 | 506 / 164,596 | 209 / 98,992 | 203 / 98,968 |
| air-police | 483 / 223,221 | 479 / 223,205 | 354 / 170,255 | 350 / 170,239 |
| air-restaurants | 507 / 237,695 | 503 / 237,679 | 366 / 172,016 | 362 / 172,000 |
| air-home | 796 / 310,732 | 784 / 310,684 | 475 / 229,510 | 468 / 229,482 |
| air-south-west-lawn | 256 / 224,684 | 252 / 225,121 | 252 / 224,829 | 247 / 224,809 |
| air-mystery-bank | 434 / 265,177 | 428 / 265,153 | 287 / 181,899 | 281 / 181,875 |
| road-north-crossing | 1066 / 662,650 | 1057 / 662,614 | 507 / 419,069 | 502 / 419,049 |
| road-east-drives | 693 / 824,027 | 682 / 824,551 | 219 / 313,611 | 214 / 313,591 |
| road-air-east | 517 / 353,462 | 508 / 353,710 | 194 / 158,819 | 186 / 158,787 |
| road-clothing-edge | 758 / 550,026 | 748 / 549,986 | 296 / 258,010 | 290 / 257,986 |
| road-air-south | 999 / 532,903 | 989 / 532,863 | 645 / 355,846 | 640 / 355,826 |

Mean over 29 views: desktop -6.1 draw calls, +0.01% triangles; phone -4.2 draw calls, -0.01% triangles.
