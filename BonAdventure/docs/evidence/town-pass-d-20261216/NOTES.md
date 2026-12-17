# Town pass d: the outdoor town (base unit), 16 Dec 2026

Unit: `base` (`scripts/buildings/base.gd`, `scenes/town/base.scn`): streets, sidewalks, the park
and swan-boat lake, the zoo, plazas, parking lots, street furniture and benches. Started from
commit 5f6ac62d. Nothing committed. Building facades, vehicles and the swan-boat rails were left
alone (rails: user decision, left for now).

## What was looked at

- Ten aerial survey views (zoo, lake, park east/west, statue, north, south, east, west; scratch
  only) and 25 eye-height views (BonBon eye 1.7 m) of every bench, the bus stop, gazebo, boat
  landing, bridge, zoo gate and plaza, food booth, farm gate, statue, the four edge roads and two
  parking lots (`capture.gd`, `VT_FOCUS=all`). The kept ones are the `before-*.jpg` files here.
- `inventory.gd` (headless, `VT_FOCUS=base`): every registered seat, every seat-like candidate
  that is not registered, and every word root of the base world (88 words, 1086 roots) with its
  pick count, visibility and eight click rays from around it.
- `data/journal_places.json` chapters for the outdoor places (central_park, zoo, gazebo,
  town_road, coast, playground) against the base word roots.

## Fixes (new steps at the end of `base.gd` STEPS, rebaked with `tools/bake_unit.gd -- base`)

| Step | Problem | Fix | Images |
|---|---|---|---|
| `flower_bed_off_walk` | Flower bed4 and blossoms 16-20 (park, x -38, z 84) sat under the Charles walk and the rolling ground: the bed was buried and the blossoms poked out of the path. | Moved 1.4 m south (z 82.6) and set on the rolling ground's height (read from its collision faces); asserts it is clear of the walk. | `before-blossom.jpg`, `after-blossom.jpg` |
| `garden_bench3_off_walk` | Garden bench3 (x -44, z 168): one leg stood on the Lagoon walk's edge. | Seat, back and both legs moved 0.8 m east (x -44.8). | `before-seat3.jpg`, `after-seat3.jpg` |
| `gazebo_roof_word` | The gazebo's faceted roof cap (`Map facades/GAZEBO/Faceted roof cap/RoofSolid`) had a collider but no word, and it is what a click from outside hits first: the roof could not be clicked from outside. | Its body names the gazebo roof (`RelocatedSites/Gazebo/Gazebo roof`) as its word root (`vocabulary_root_path`). | `before-gazebo.jpg` (no visual change) |
| `garden_bench_backs_word` | The five public-garden benches carry "bench" on the seat plank only; the back board has a collider but no word, so a click on the back (or from behind) gave nothing. Found by `verify.gd`'s back test. | Each back's body names its seat as the word root. | none (no visual change) |

`tools/compare_scenes.gd` against the pre-pass scene: 13142 vs 13142 nodes, 17 differences, all
from these steps (the steps list, Flower bed4 and blossoms 16-20, bench3 seat/back/legs, five
bench-back bodies, the gazebo RoofSolid).

## Seats (`verify.gd`, `VT_FOCUS=base`)

BonBon walks up 1.1 m in front of each seat, the seat must be the focused target, he sits
(interaction), and his pose and facing are compared with `seating_controller.seat_pose`; a ray
from just above the seat towards the rear must meet a "bench" part (the back is behind him).

| # | Seat | Town position | Faces | Result |
|---|---|---|---|---|
| 1 | Bus stop bench | (37.4, 190.0) | +Z (road) | ok |
| 2 | Park bench5 | (15.0, 101.0) | -Z | ok |
| 3 | Park bench17 | (72.0, 111.0) | -Z, turned 29° (farm) | ok |
| 4 | Park bench21 (picnic) | (45.0, 99.0) | -Z | ok |
| 5 | Park bench25 (picnic) | (30.0, 99.0) | -Z | ok |
| 6 | Gazebo bench | (-95.0, 152.8) | -Z | ok |
| 7-11 | Garden bench seat, seat3, seat4, seat5, seat6 | (7.75, 106.3), (-44.8, 168), (-52.8, 120), (34, 137.25), (34, 140.95) | various | ok (back test failed before `garden_bench_backs_word`) |
| 12-22 | OutdoorDressing Park bench, 5, 9, 13, 17, 21, 25, 29, 33, 37, 41 (sidewalk benches) | edges of the town | toward the street | ok |

All 22 pass: pose error 0.00 m, facing error 0°. The 12 swan-boat seats (two boats, five benches
and a pilot saddle each) are listed but left to the `seats_swan_boats` check (rails unchanged).

Not sittable, left as they are:
- Zoo forest log (0.64 m) and stump: inside the bear/forest enclosure, which BonBon cannot enter.
  Could be made sittable (`sit_enabled`) if the enclosures ever become walkable.
- Motorcycle seat (vehicle) and the Washington statue's saddle (statue): not seats.

No new seats were needed: every bench in the outdoor town is already registered.

## Words and the journal

- 88 base words. 78 have a visible root that the inventory's click rays reach. The other ten
  (statue, roof, sidewalk, sand, palm tree, seat, cherry tree, birch, water, curb) are limits of
  the probe, which aims at the bounding-box centre: that lands inside hollow or huge objects (the
  statue, tree canopies, the town-wide sidewalk/curb/sand/water meshes) and the rays end on
  nothing or on the object's own trunk. They were judged by eye in the views, not by clicks;
  roof is now covered by `verify.gd`, and "seat" is only the motorcycle seat (a vehicle). The
  "water" root (`Surrounding water`, the 2000 m sea sheet) was not click-tested. Other roots
  that click rays cannot reach are deliberate or harmless: fish under the lake water (`fish_under_water`), food in the booth
  only blocked from the back, tyres under vehicle bodies, fruit inside its tree's canopy (picked
  through the picking system, `picks 1`), a garden cypress hidden in shrubs (other cypresses are
  open).
- The zookeeper's word is "sheep" on purpose (Nico the sheep keeper, `zoo_feeding_session.gd`).
- Hidden clothing and warehouse drives still carry "road" colliders under their pads (minor;
  the road word is found elsewhere).

Journal chapters that cannot be completed from base words (for the coordinator):
- `central_park` lists "flag": no base object carries it; it comes from another unit's object
  inside the park zone. Check that unit's flag is inside the zone polygon.
- `coast` lists bathtub, computer, curtain, desk, dryer, globe, shampoo, wall, wardrobe, washing
  machine, window: indoor words of a unit (likely a home) whose interior falls inside the coast
  zone. A zone/unit question, not a base fix.
- `playground` words belong to the playground unit. `zoo`, `gazebo` and `town_road`: every word
  has a base root.

No new words proposed.

## Design questions and notes (not changed)

- The farm gate's habitat sign (Habitat sign2, z 109.29) has its label on the park side only;
  from inside the farm it is a blank green board. Proposal: a two-sided label.
- The zoo and farm gates are closed panels (GateSolid); BonBon cannot walk through them.
- Park bench17 stands outside the farm fence facing the farm across the 1.3 m fence: looks
  intended.
- Picnic tables have one bench each (table top 0.29 m above the seat): fine.
- Vehicles (not base): the ambulance stands on the hospital crosswalk, the fire truck in the
  road, the bus at the roadside.
- `before-bridge.jpg`: a white blob above a bridge pier lamp, most likely a cloud; not confirmed.
- Blossoms 16-20 keep their original x spacing, so the two outer ones sit just beyond the ends of
  the bed (as before the move).

## Files

- `scripts/buildings/base.gd`: four new steps and two helpers (`_faces_in_town`, `_height_at`).
- `scenes/town/base.scn`: rebaked.
- Here: `NOTES.md`, `verify.gd`, `inventory.gd`, `capture.gd` (eye-height views from a list,
  `views=<file>`), 20 jpgs.

## Checks

- `verify.gd` (headless, `VT_FOCUS=base`, `VT_SPAWN=none`, isolated HOME), after all fixes:
  - `PASS: outdoor base seats: 22 of 22 sat on from the front, on the seat, facing away from the back`
    (before `garden_bench_backs_word`: `FAIL: ... 17 of 22 ...`, the five garden benches)
  - `PASS: a click from (-95.0, 1.6, 144.0) towards (-95.0, 4.1, 148.5) gives "roof"`
  - `PASS: a click from (-95.0, 1.6, 151.0) towards (-95.0, 4.5, 151.0) gives "roof"`
  - `TOWN PASS D VERIFY: 3 checks, 0 failures`
- `tools/run_checks.py --only runtime_resources,building_access,seats_swan_boats` (full town,
  `VT_FOCUS=all`): runtime_resources PASS
  (0 failures), building_access PASS (0), seats_swan_boats PASS (0); the last two crashed on
  exit after their summary line (the known "recursive_mutex" abort, judged by the summary).
  Totals: PASS 3.
