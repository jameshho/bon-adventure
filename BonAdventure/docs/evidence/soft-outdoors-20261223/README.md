# Outdoors: joined paths, playground, piers, runway, zoo ground, gazebo (24 Dec 2026)

Not yet reviewed by the user. Before is left, after is right.

- [Playground](playground.jpg): paler sand, softer reds, blues and greens, tiled tower roofs, a planked bridge and one-piece climbing arches.
- [Beach and piers](beach-and-piers.jpg): calm pale sand, planked piers with blue-capped posts, parasols.
- [Airstrip](airstrip.jpg): lighter tarmac, white edge lines, small runway lamps, a windsock.
- [Zoo](zoo.jpg): textured ground in each pen, ponds with a sandy rim.
- [Gazebo](gazebo.jpg): tiled roof, round posts with blue feet, planked floor.
- [Paths](paths.jpg), seen from above: walks from the street to the home, the three piers, the airport, the barn and the hen house. The furniture lot joins the sports lot instead of cutting across the lawn. The zoo paths that ended at a fence are gone.
- [Forecourts](forecourts.jpg): Pizza and Burger's paving no longer covers its parking bays, and the loose strips beside the supermarket and the bank are gone. These come with the later steps `light_outdoors` (base) and `joined_paths` (bank, supermarket).
- [East gate and burger forecourt](east-gate.jpg): the crossing that ended at the zoo fence now joins the park's east gate, with a walk on to the supermarket's door. The birch in the way moved 2 m. The wedge of grass across the ring road near the bakery is closed.

Code: `scripts/buildings/soft_outdoors.gd`, `joined_paths.gd`, `light_outdoors.gd`, `town_roofs.gd` (the two shops' strips).

## Phone mode (VT_PHONE=1)
Start of the round to the lighter base step, measured before the park rebuild. The animals and traffic move, so counts shift by a few between runs.

| View | Draws | Triangles |
|---|---|---|
| b-airstrip-eye | 163 → 160 | 92011 → 86791 (-5.7%) |
| b-airstrip | 145 → 142 | 61957 → 56747 (-8.4%) |
| b-bridge | 286 → 286 | 336612 → 329068 (-2.2%) |
| b-car-park | 179 → 174 | 91410 → 80913 (-11.5%) |
| b-coast-eye | 32 → 33 | 31237 → 25183 (-19.4%) |
| b-coast | 91 → 92 | 86410 → 80866 (-6.4%) |
| b-corner | 182 → 175 | 91322 → 84134 (-7.9%) |
| b-farm-eye | 412 → 414 | 727058 → 720219 (-0.9%) |
| b-farm | 422 → 423 | 723312 → 715774 (-1.0%) |
| b-fountains | 253 → 222 | 615224 → 611260 (-0.6%) |
| b-gazebo | 326 → 320 | 174761 → 170071 (-2.7%) |
| b-lake-shore | 335 → 327 | 392404 → 378283 (-3.6%) |
| b-lake | 322 → 322 | 382096 → 374552 (-2.0%) |
| b-lawn | 262 → 262 | 607252 → 599708 (-1.2%) |
| b-park | 269 → 269 | 584528 → 576984 (-1.3%) |
| b-pier | 24 → 24 | 23765 → 17933 (-24.5%) |
| b-playground-eye | 437 → 414 | 165435 → 154769 (-6.4%) |
| b-playground | 452 → 414 | 154453 → 145585 (-5.7%) |
| b-plaza | 264 → 258 | 656870 → 648830 (-1.2%) |
| b-street-west | 253 → 247 | 664946 → 657738 (-1.1%) |
| b-street | 463 → 461 | 362279 → 354827 (-2.1%) |
| b-zoo-in | 450 → 447 | 483720 → 486804 (+0.6%) |
| b-zoo | 474 → 472 | 670183 → 664091 (-0.9%) |
| r-east | 358 → 357 | 153177 → 147071 (-4.0%) |
| r-home | 591 → 594 | 230488 → 224720 (-2.5%) |
| r-north-east | 349 → 346 | 187872 → 180358 (-4.0%) |
| r-north-west | 340 → 328 | 162364 → 151844 (-6.5%) |
| r-school | 397 → 396 | 194069 → 186713 (-3.8%) |
| r-south-west | 307 → 301 | 183305 → 176129 (-3.9%) |
| r-south | 310 → 308 | 142178 → 136452 (-4.0%) |
| r-west | 257 → 251 | 168432 → 162366 (-3.6%) |

base.scn 15,091,943 → 15,397,896 bytes; playground.scn 167,025 → 446,628 bytes.

## Checks
`verify.gd` compares words, click areas and bodies with older scenes (pass a folder that holds them). Base: 1240 of 1240 words, 621 of 621 click areas; one crosswalk stripe and two hedges moved, later nine crosswalk stripes and one birch. Playground: all the same. Seats are counted with the game's own rules: 43 of 43 in the base.

The lighter step on the finished park (24 Dec, 39 views): triangles 1 to 34% lower in all but one view (inside the zoo +3.3%, moving animals); draws equal or lower except zoo inside +6 and plaza +2. base.scn 12,309,632 → 12,255,757 bytes.
