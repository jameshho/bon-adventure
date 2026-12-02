# Flight draw calls: where they come from, and two cuts (1 Dec 2026)

Desktop only (Apple M5, Godot 4.7.2, GL Compatibility, 1560×720, full town with
`dev_focus.txt` = `all`, isolated HOME). This is not a phone or the web build.

## Breakdown

[`breakdown.gd`](breakdown.gd) holds the plane still at 40 m and 100 m over the map centre, heading north, at 2 pm. It
reads `RenderingServer.get_rendering_info` (mean of 8 frames) and hides one category at a time.
Batches are counted under the category of their first source. The pinned view sees less than the
probe's moving flight, so totals are lower than the probe's; the shares are what matter.

Draws removed by hiding each category ([before](breakdown-before.txt), [after](breakdown-after.txt),
JSON [before](flight_draws_before.json) / [after](flight_draws_after.json)):

| Category | 40 m before | 40 m after | 100 m before | 100 m after |
| --- | ---: | ---: | ---: | ---: |
| **Total** | **2,919** | **2,109** | **5,104** | **3,277** |
| Vehicles | 1,288 | about 460 | 1,706 | 658 |
| Word props in buildings | 166 | 180 | 1,066 | 811 |
| Building shells | 270 | about 250 | 896 | about 845 |
| Labels | 100 | 106 | 593 | 68 |
| Trees and vegetation (mostly `PublicGarden`) | 479 | 481 | 384 | 383 |
| Base town (roads, zoo, swan boat, clouds) | 378 | 378 | 413 | 412 |
| Outdoor word props, animals, plush characters | about 160 | about 140 | about 120 | about 120 |

With everything classified hidden, 56 draws remain (sky, HUD-free leftovers). Local lights change
nothing (−14 to +2).

**Why vehicles cost so much:** they are never batched, because they drive. A parked vehicle is
60–340 meshes but only 6–25 materials, and its ranges, sized by the whole vehicle (×100), reach
past the view. The bus and the school bus were about 280 draws each.

**Why the interiors:** from 100 m, word props and labels inside buildings were drawn under the
roofs: the hospital alone accounted for 624 draws.

## The two changes (approved by the user on 1 Dec 2026)

1. **Vehicle part merge** (`render_culling.gd` `merge_vehicle_parts()`):
   - Each road vehicle's fixed parts become one mesh per material under the vehicle, called
     "Merged body". This reuses the door-leaf merge.
   - Each wheel and each vehicle door gets its own merged mesh under that wheel or door
     ("Merged wheel", "Merged door"), so wheels still turn and steer, and doors still open.
   - Left as they were:
     - headlamps (named like `vehicle_headlights.gd` `LAMP_NAME`) and glowing (emissive) parts;
     - glass;
     - other word props on the vehicle;
     - meshes switched off by the door partition;
     - aircraft and two-wheelers.
   - Result: 2,657 meshes became 183.
2. **Covered interiors hidden while flying high** (`render_culling.gd` `tag_covered_interiors()`,
   `vehicle_controls.gd` `update_flight_view()`):
   - **What is tagged:** in each building unit, every label and every word prop with a roof above
     it (an up ray hits collision) moves from layer 1 to `FLIGHT_HIDDEN_LAYER` (layer 19).
     A static batch whose pieces are all tagged moves too. In all, 10,314 pieces are tagged.
   - **Which objects are tested:** a word object larger than 10 m (the "hospital" building
     itself) is not tested as a whole. Nor is a word room with its own ceiling: the objects inside
     them are tested instead.
   - **When it runs:** the rays run 10 physics frames after batching, because the hospital's
     upper floors were not yet in the physics space at `build()`.
   - **What the camera does:** it drops the layer at 60 m above the town and adds it back below
     50 m and outside the aircraft.

## Results

- **Vehicles:** −830 draws at 40 m, −1,050 at 100 m.
- **Interiors:**
  - Labels: −525 draws at 100 m.
  - Word props: only about −255, because most interior prop draws are static batches shared with
    untagged pieces of the same mesh and material.
  - Splitting those batches by layer would add draws on foot, so it was not done. The hospital
    still has 588 batch draws.
- **Totals:**
  - Pinned 40 m: 2,919 → 2,109 (−28%). The interior cut does not apply at 40 m.
  - Pinned 100 m: 5,104 → 3,277 (−36%).
  - For the probe's moving flight, see [PERFORMANCE_BASELINE](../../guides/improvement-plan/PERFORMANCE_BASELINE.md).

## Checks

- **Flight screenshots:** before and after, the same pinned views ([40 m before](flight_40m_before.png) /
  [after](flight_40m_after.png), [100 m before](flight_100m_before.png) / [after](flight_100m_after.png)).
  Nothing pops or vanishes. The 40 m after has an achievement toast.
- **Vehicles** ([`vehicles.gd`](vehicles.gd), [output](vehicles.txt)):
  - Close-ups with the merged meshes against the original parts in the same frame: 0.00% of pixels
    differ for the bus, taxi and ambulance, 0.01% for a parked car
    ([bus merged](veh_Bus_merged.png) / [parts](veh_Bus_parts.png)).
  - All four taxi wheels carry their merged mesh.
  - The boarded taxi looks whole ([drive](veh_Taxi_drive.png)).
  - **Limitation:** the scripted throttle moved it only 0.2 m (frames, not seconds, at an uncapped
    frame rate), so a long drive and a helicopter or plane flight were not watched.
    Aircraft are not merged.
- **Run notes:**
  - A covered Godot window on macOS stops drawing: the first run hung on `frame_post_draw`, and the
    second read the same frozen 1,881 draws for every toggle.
  - `breakdown.gd` now keeps its window on top and waits while it cannot draw. Runs 3 and 6 are
    the ones recorded.
  - Runs 4 and 5 were fixes to the interior tagging (a building-sized word, word rooms).
