# Grey ground survey 2, 16 Dec 2026 (user list item 17)

Follow-up to item 13 in [cleanup-outdoor-20261216](../cleanup-outdoor-20261216/NOTES.md). That fix
levelled the grey ground in front of the warehouse and the clothing store. This survey looks along
the other streets and building fronts for the same kinds of fault:

- grey slabs at mismatched heights
- z-fighting
- steps or tilted patches
- gaps that show the ground below

## How

- **Geometry survey.** `survey.gd` is headless: `-- <out-prefix>`, with `VT_FOCUS=all VT_SPAWN=none`.
  - It rasterises every visible upward-facing ground face (mesh normals, town y −0.2 to 0.45) into a
    0.25 m grid of town x −175 to 165 and z −15 to 315.
  - Image: `survey-before.png` / `survey-after.png`, 1360×1320 px. Column = (165 − x)·4 and
    row = (315 − z)·4, so west is left and north is up.
  - Colours: grey = height; red = a seam with a 3 mm to 12 cm step; magenta = a z-fight (two different
    meshes within 3 mm).
  - The full per-pair lists (seams grouped by mesh pair with heights and extents, and `#F` z-fight
    lines) were kept in scratch only: 1.6 MB each.
- **Rendered views.** `capture.gd` renders the views in `views.txt` (town coordinates, 1280×800)
  as `before-<view>.jpg` / `after-<view>.jpg`.
  - `burger-drive-top` and `police-drive-low` were added after the fix, so they exist only as after
    views.
  - In the before set, buildings are drawn as far stand-ins (blocky shapes). The ground is not
    affected.

## Found

Heights are tops in town y.

| # | Where (town x, z) | What | Owner | Status |
| --- | --- | --- | --- | --- |
| 1 | Airport lot, x −80.4…−73.4, z 213…219 | The lot drive ribbon (`Airport parking drive`, 0.085) ran 6 m across the parking pad (0.055) as a darker slab 3 cm proud. The T-shaped stem in `before-ap-lot-top.jpg`. | base | **fixed** |
| 2 | Police lot, x −125.4…−120.5, z 81.6…88.6 | Same: about 5 m stem across the pad. `before-police-drive-top.jpg` | base | **fixed** |
| 3 | East delivery lot (supermarket), x −125…−120, z 111.6…118.6 | Same: about 5 m stem | base | **fixed** |
| 4 | School lot, x 6.6…13.6, z 208…209 | Same: 1 m stem past the sidewalk. `before-school-drive-top.jpg` | base (drive) | **fixed** |
| 5 | Pizza and Burger lot, x −89.4…−82.4, z 51…56 | Same: 5 m stem. The drive is in base; the pad is in the burger unit. | base (drive) | **fixed** |
| 6 | Hospital lot | The drive ends inside the sidewalk (z 207); no stem. | base | no change |
| 7 | Every lot drive meets the road | A 2.5 cm lip (drive 0.085, road 0.06) at the road edge. Reads as a dropped kerb in every view. | base | left |
| 8 | Warehouse drive gap, x −38.6…−31.4, z 205.4 | The 4 cm lip left by item 13 (pad 0.10, road 0.06). Shows as a thin dark line in `before-wh-west-low.jpg`. | base | left (as item 13) |
| 9 | Warehouse `Loading apron` (0.09) | 1 cm below the pad (0.10) at z 215.1 and below the hall floor (0.15). It is a step to the door; nothing shows wrong in `*-wh-apron-top.jpg` / `*-wh-front-low.jpg`. | warehouse | left |
| 10 | Shop fronts with 0.10 pads (sports, furniture, bank, electronics, clothing, restaurant) | 1.5 cm step from pad to `OutdoorDressing` "Forecourt paving" (0.085). It reads as a kerb in `*-sports-front-top.jpg` and `*-furniture-front-top.jpg`. | base | left |
| 11 | `Furniture parking drive` start, x 101…105, z 195…200 | The drive (0.085) starts 2.5 cm above the curving road at the loop corner. Same lip as #7, along a slant. | base | left |
| 12 | Airport apron (0.040) and taxiway (0.036) | A 4 mm difference. Not visible in `*-ap-taxi-low.jpg` / `*-ap-apron-top.jpg`. | airport | left |
| 13 | Barn: `Barn plank floor` and `Barn/Baked room`, x 60…71, z 75.6…84.4 | Coplanar at 0.163 (812 cells). The top view `*-barn-floor-top.jpg` shows a clean plank floor with no flicker, so this is a same-look duplicate. | barn | left |
| 14 | Playground gate: `Washington outer garden walk` overlap, x 61…63, z 165…166 | Coplanar, same paving. Looks fine in `*-pg-gate-*.jpg`. | base | left |
| 15 | Home garage drive and front | Fine in `*-home-*.jpg`. The front path stops short of the sidewalk, but the gap is grass, not grey ground. The magenta in the survey is the Subaru's underbody (a car). | home | no change |
| 16 | Loop road: `Loop road sidewalks` and `Loop road curbs` coplanar at 0.05 (369 cells along x −117…108) | These are the dropped-kerb strips at crossings. No flicker in the five low road views (`*-road-*.jpg`). | base | left, unconfirmed up close |
| 17 | Park walks: `Lagoon walk`/`Garden Charles walk` (1252 cells), `Gazebo garden connection`/`East park entrance` at 0.431 (737), other `PublicGarden` walk crossings, `Zoo path`/`Zoo cross path` (256) | Coplanar paths where they cross. Park ground, not a street or building front. Not viewed. | base | not in scope; possible flicker |

No pad other than the warehouse and clothing pads (already trimmed) reaches into the road lanes.
The school, hospital and airport pads run under the road at 0.055, which is 5 mm below the road
top and hidden.

### In units this helper does not own (reported, not changed)

These are coplanar pairs (`#F`), all interior floors:

- **restaurants:** `Restaurants/Kitchen finish/Kitchen floor finish` and `Restaurants/@MeshInstance3D@2975`
  at 0.090, x −51.6…−36.1, z 18.4…25.9 (1008 cells).
  - `Restaurants/Pizza/KitchenFoundation` (0.080) also sits 1 cm under both.
- **hospital:** coplanar at y 0, x 67…81, z 229…238:
  - `Floor1/StairBase` with `StairFrontAccess`, `StairInnerLanding` and `GalleryLink`
  - `StairOuterLanding` with `AnnexGround`
  - Also `RoomSlab2` with `@MeshInstance3D@4328` at z 245.4.
- **clothing:** `Buildings/ClothingStore/Baked room` with `@MeshInstance3D@4330` at 0.102, x −141…−139.6,
  z 159…169. Also `@4330` with `@4335` at 0.105.
- **supermarket:** `RelocatedSites/Supermarket/@MeshInstance3D@3037` with `@3049` at 0.405,
  x −158.1…−157.6. Also `Buildings/MarketDisplays/Baked room` with `RelocatedSites/Supermarket/Baked room`
  at 0.100.
- **burger:** the pad `BurgerSite/Pizza and Burger parking` (0.055) and `BurgerSite/@MeshInstance3D@2722`
  (0.065) overlap with a 1 cm step, x −99.9…−71.9, z 49.9…54.4 (the patio under the forecourt).
  - Not viewed close up.
  - `burger-drive-top` shows a clean forecourt.

None of these was rendered close up here. Whether they flicker in play is unconfirmed.

## Changed

**`scripts/buildings/base.gd`: new last step `drive_stems`** (`DRIVE_STEMS`, `_clamp_stem`).

- Five drives now stop at the edge where their pad shows past the sidewalk:
  - Airport at z 213.0
  - School at z 208.0
  - Police at x −120.5
  - East delivery at x −120.0
  - Pizza and Burger at z 56.0 (the burger pad's north edge; that pad is in the burger unit)
- **How the stem is cut:**
  - Vertices past the edge move back onto it and drop to the pad's top (0.055).
  - The last stretch of each drive (one ribbon row, 0.2 to 0.8 m) therefore slopes 3 cm down onto
    the pad instead of ending in a step.
  - This is the same idea as item 13's trim, done on the ribbon's vertices (like
    `warehouse_entrance_walk`), because these drives are ArrayMesh ribbons and not boxes.
- **Collision:** the drive's `ConcavePolygonShape3D` faces are changed the same way, except on
  the Pizza and Burger drive.
  - The burger unit's pad has no collision of its own (only an Area3D) and no `blueprint_parking`
    meta.
  - That drive's collision is therefore the lot's floor, and it stays whole, 3 cm above the
    visible pad as before.
  - The first bake trimmed it too. Part2 then failed 15 times on
    `drive collision surface and picking root Pizza and Burger parking drive`, so it was restored and
    rebaked.
- **What stays:** road crossing, sidewalk gap, `reference_road_points`, metas, map colour, kerbs,
  bay stripes and pads.
- **Bake:** `tools/bake_unit.gd -- base` after restoring `scenes/town/base.scn` from git.
  - Log: 28 vertices moved on each drive (6 on the school's).
  - "meshes shrunk 5" (the degenerate vertices removed).
  - `base.scn OK (13161 nodes)`.
- **Survey after:** the five drive/pad seams are now single edge rows with a 1 to 2 cm step, where
  the ramp meets the pad. Before, they were stems 1 to 6 m long.

No other unit (warehouse, airport, barn, playground, home) needed a change.

## Views (after the bake)

These are the views to compare before and after:
- `after-ap-lot-top.jpg`, `after-police-drive-top.jpg`, `after-school-drive-top.jpg`: one even
  lot surface; the drive meets the lot at the sidewalk.
- `after-burger-drive-top.jpg`
- `after-ap-drive-low.jpg`, `after-police-drive-low.jpg`

All other after views match the before views, apart from the buildings, which are drawn in full in
the after set and as far stand-ins in the before set.

The capture process exited with 137 after writing all 25 images.

## Checks

The checks ran on 16 Dec 2026 with `tools/run_checks.py --only`, `VT_FOCUS=all` and
`dev_focus.txt` = `all`. Other helpers' unbaked or baked changes to school, sports and bakery were
present.

First run (first bake, all five collisions trimmed), `--only runtime_resources,building_access,park_terrain,seats_swan_boats,part2`:

- PASS: runtime_resources, building_access, park_terrain, seats_swan_boats.
- part2 NEW:
  - 15 × `drive collision surface and picking root Pizza and Burger parking drive` (caused by this
    work; fixed, see above)
  - 1 × `fourteen marked front parking areas`

After the second bake, `--only part2`:

- NEW, 1 failure: `fourteen marked front parking areas`. This is the known pre-existing label
  (13 counted). It is not in `data/expected_check_failures.json`.
- The 4 other checks were not rerun after the second bake. That bake differs from the first only in
  leaving the Pizza and Burger drive's collision untouched.
- The warehouse check was not run (warehouse unchanged).
- Godot exits with -6 after each summary (known); the results are judged by the summary labels.

## Limits

- The views and survey were made after the first bake. The second bake changed only the Pizza and
  Burger drive's collision (not visible), so the meshes in the views are the same.
- A car on the Pizza and Burger lot still rests on the drive's collision, 3 cm above the painted pad.
  The burger unit's pad needs a body (and the `blueprint_parking` meta) before that drive's
  collision can be trimmed too. This is for the burger owner.
- #7, #8, #10 and #11 (kerb-height lips of 1.5 to 4 cm) were judged deliberate-looking and left.
- The park-walk overlaps (#17) and the non-owned interior overlaps were not inspected close up.
