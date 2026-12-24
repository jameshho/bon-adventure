# Outdoors round: blue street iron, horizon, lemon trees, wildflowers (23 December 2026)

Four ideas the user approved in Judgment. Before on the left, after on the right, in phone graphics. The result
is not yet reviewed by the user and not published. Design record:
[Seaside outdoors](../../guides/TOWN_DESIGN_BRIEF.md#seaside-outdoors--23-december-2026).

| Change | Picture | Where |
| --- | --- | --- |
| Lamp posts, bins and bench feet in the blue of the doors | [blue-iron.jpg](blue-iron.jpg) | base step `blue_street_iron` |
| Mountains across the sea, three sailing boats off the south beach | [horizon.jpg](horizon.jpg); 19:30, 23:00 and 06:30, from the beach and from high up: [horizon-hours.jpg](horizon-hours.jpg) | `scripts/world/sky_decor.gd`; base step `sailing_boats` |
| 26 lemon trees in blue pots at 12 car parks | [lemon-trees.jpg](lemon-trees.jpg) | base step `car_park_lemons` |
| 28 patches of wildflowers on the lawns | [wildflowers.jpg](wildflowers.jpg) | base step `wildflowers` |

The base steps are in `scripts/buildings/seaside_outdoors.gd`.

## Cost (draw calls / triangles, native build with `VT_PHONE=1`)

Made with [capture.gd](capture.gd) on a copy of the town with only this round's changes.

| View | Before | After | Draws | Triangles |
| --- | --- | --- | --- | --- |
| beach | 22 / 22,997 | 24 / 23,765 | +2 | +3.3 % |
| home-street | 543 / 349,976 | 544 / 350,336 | +1 | +0.1 % |
| bank-lot | 278 / 210,884 | 282 / 213,704 | +4 | +1.3 % |
| shops-west | 232 / 216,776 | 235 / 218,612 | +3 | +0.8 % |
| taqueria-lot | 342 / 177,134 | 344 / 178,478 | +2 | +0.8 % |
| police-lot | 351 / 184,747 | 354 / 186,583 | +3 | +1.0 % |
| sports-lot | 252 / 92,790 | 255 / 95,610 | +3 | +3.0 % |
| barn-lawn | 498 / 865,507 | 499 / 865,867 | +1 | +0.0 % |
| south-west-lawn | 36 / 52,165 | 39 / 56,965 | +3 | +9.2 % |
| zoo-gate | 291 / 513,569 | 293 / 514,421 | +2 | +0.2 % |
| north-street | 649 / 204,233 | 653 / 206,561 | +4 | +1.1 % |
| farm-lawn | 396 / 668,145 | 397 / 670,865 | +1 | +0.4 % |
| school-lot | 639 / 222,187 | 642 / 224,015 | +3 | +0.8 % |
| furniture-lot | 371 / 137,466 | 374 / 139,794 | +3 | +1.7 % |
| shop-gap | 166 / 174,383 | 169 / 177,407 | +3 | +1.7 % |
| south-east-lawn | 36 / 50,321 | 39 / 54,441 | +3 | +8.2 % |
| bank-front | 257 / 175,146 | 260 / 178,050 | +3 | +1.7 % |
| alta-cocina | 498 / 290,583 | 499 / 290,943 | +1 | +0.1 % |
| lemon-close | 306 / 215,673 | 308 / 217,017 | +2 | +0.6 % |
| high | 22 / 25,385 | 23 / 25,745 | +1 | +1.4 % |
| home-lawn | 49 / 69,469 | 52 / 71,957 | +3 | +3.6 % |

At most 4 draw calls more in any of these views. The largest shares are on nearly empty lawns; in the busiest views it is about
1 % or less. The mountains are one draw of at most 360 triangles, the boats one of 408, a lemon tree 492 triangles (trees
near each other share a draw), a flower patch one draw of about 1,900 triangles, shown within 27 m. No script per frame,
light, shadow or texture. Frame times were **not** measured on a phone or in the web build.

## Placement

Every tree and clump passes the outdoor dressing's keep-clear test (drives, lots, walks, doors, buildings, vehicles,
people, benches, lamps). Four trees at the school and the taquería are placed by eye, because the buildings' awnings hide the
free strip from the test. The warehouse yard has none: no free strip. Flowers have no collision; a pot is solid.

Heights (corrected the same evening, [ground.gd](ground.gd)): every pot and clump stands 0.005 into the highest ground drawn
under it. Before that the lawn pots and flowers hovered 0.035 above the grass, five pots sat 0.085 deep in the paving and the boats
rode too high. Left as it is: one flower clump at the edge of the sports store's plinth sits 0.075 deep. A pot casts no
shadow (like the other small street pieces), so close up it can still look lighter on the grass than it stands.

## Checks

`run_checks.py --only`, in the town with the new interiors: runtime_resources, building_access, vocabulary_report, app_flow,
minigame_launcher, passport_missions, public_garden, road_physics, vehicle_boarding, park_terrain, interaction pass.
map_facades failed twice on the way, each time because a lemon tree stood before a window it looks through (school and
taquería, then furniture); those trees moved, and it passes. Run once before the new interiors and the height correction, all pass:
language, compact_layout, part2, seats_swan_boats, day_night, player_place, barn, food_shopping_vocab, vocabulary_categories.
`soft-furniture-20261222/verify.gd` has 2 failures of 252 (chairs and desks share meshes), the same without this round.
The full suite was not run.
