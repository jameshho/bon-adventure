# Alta Cocina's kitchen redrawn (23 Dec 2026)

The user approved "A softer kitchen in Alta Cocina" in Judgment and added: "not only the floor, this kitchen needs a major
upgrade aesthetically". Built, not yet reviewed. Pictures, before left, after right: `kitchen.jpg` (from the dining-room door,
at the chef, oven corner, island) and `more.jpg` (through the pass, sink, pantry, from the oven).

- **New look:** sea-green cupboards with brass knobs, rounded wooden worktops, cobalt cooker under a plaster hood, white glazed
  tiles, farm sink, crockery shelves, window with a short curtain, white pizza oven with a brick mouth and flames, cupboards
  and copper lamps at the pass, pantry, plate dresser, copper pans, ceiling beams, three island lamps, plain terracotta tiles.
- **Kept:** every word object, click area and old collider (`verify.gd`: 825 checks, 0 failures), the chef, the doors, the outside.
- **New:** five blockers that stop only the player, where new cupboards stand along the walls.
- **How:** `scripts/buildings/chef_kitchen.gd`, one step (`chef_kitchen`) of `restaurants.gd`. The old merged furniture is cut out of
  the baked meshes; word objects get a new mesh of the same size; the rest merges into the lit room. Two extra lamps exist
  only for the light bake.
- **Not done:** the kitchen window shows frosted glass, not the real view; it looks the same at night.

## Cost, phone mode (`VT_PHONE=1`), draws / triangles

| View | Before | After | Change |
| --- | --- | --- | --- |
| k1_door | 437 / 330,086 | 448 / 349,707 | +11 / +19,621 |
| k2_long | 624 / 497,021 | 633 / 516,403 | +9 / +19,382 |
| k3_range | 100 / 140,739 | 114 / 159,338 | +14 / +18,599 |
| k4_oven | 125 / 129,036 | 131 / 148,877 | +6 / +19,841 |
| k5_back | 400 / 314,843 | 416 / 338,154 | +16 / +23,311 |
| k6_pass | 789 / 628,300 | 798 / 646,281 | +9 / +17,981 |
| k7_dining | 159 / 192,016 | 170 / 211,947 | +11 / +19,931 |
| k8_high | 499 / 379,992 | 511 / 400,158 | +12 / +20,166 |
| k81_sink | 55 / 84,365 | 60 / 101,124 | +5 / +16,759 |
| k82_pantry | 279 / 246,487 | 288 / 260,651 | +9 / +14,164 |
| k83_north | 630 / 494,904 | 635 / 510,886 | +5 / +15,982 |
| k84_dresser | 654 / 493,863 | 658 / 508,719 | +4 / +14,856 |
| k85_island | 351 / 301,400 | 363 / 320,842 | +12 / +19,442 |
| k9_alta_in | 310 / 333,063 | 321 / 353,850 | +11 / +20,787 |

`restaurants.scn` grew from 2.93 MB to 3.42 MB. The extra draws are the redrawn word objects, which used to share plain boxes.

## Checks (full town, isolated saves)

`verify.gd` 825 / 0 failures; runtime_resources 628 / 0; building_access 501 / 0; rooftops 285 / 0; npc_registry 29 / 0;
vocabulary_categories 18,196 / 0; vocabulary_report 6,276 / 0; seats_swan_boats 0 failures. On an almost identical earlier bake:
unstuck 20 / 0, building_lookup 71 / 0, interaction pass. `restaurant-retry-20261124/verify.gd` (On the Menu, restaurants only)
23 / 0. Not checked: a phone or web build, frame rate, walking through the kitchen by hand.
