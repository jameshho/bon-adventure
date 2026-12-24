# Garden performance and reference polish — 2026-10-19

> **Current sections (23 Nov 2026):** [one graphics setting and the flight view](#one-graphics-setting-and-the-flight-view--23-november-2026)
> and [flight draw calls](#flight-draw-calls--1-december-2026) (1 Dec 2026),
> [phone lag rounds](#phone-lag-rounds--5-6-december-2026) (5-6 Dec 2026),
> [GPU memory on the web](#gpu-memory-on-the-web--14-november-2026),
> [nearby buildings on phones](#built--17-november-2026) and
> [freeing far buildings and far plush meshes](#built--26-november-2026-freeing-far-buildings-and-far-plush-meshes),
> [page memory: what fills it](#page-memory-what-fills-it--1-december-2026) (1 Dec 2026),
> [indoor visibility](#indoor-visibility-hide-far-keep-near--14-november-2026),
> [low anti-aliasing and indoor batching](#low-anti-aliasing-and-indoor-batching--17-november-2026),
> [day-night cycle](#day-night-cycle--9-november-2026) and [lighting and sky](#lighting-and-sky).
> Sections dated before 6 Nov 2026 describe the old saved world (`town_public_garden.tscn`,
> startup passes), deleted when the [modular town](../MODULAR_TOWN.md) replaced it; their
> owners and counts are history. Newer sections are appended at the end.

The saved public garden scene now includes taller coursed stone towers, stepped pier capitals, cornices, and fine suspension hangers. At runtime the pond receives an opaque animated water shader with green depth tones, gentle ripples and a view-dependent sky tint. It does not render a second camera or use screen-space reflections.

Performance changes:
- 1,831 stationary garden primitive meshes render as 174 spatially grouped MultiMeshes. Original nodes remain available to map rebuilds and the source scene remains editable. Vocabulary areas and collision bodies are retained.
- Decorative garden spheres use 16 radial segments / 8 rings. This avoids spending thousands of triangles on each tiny flower.
- The minimap omits individual flower/rail decorations, skips offscreen drawing, stops redraws while the player is stationary, and does no processing while hidden. The full atlas uses the same checks.
- Door transforms stop updating once settled. Sliding doors only perform obstruction queries while moving; interaction still resumes animation normally.
- The scene baker explicitly skips runtime batching so it saves editable geometry.

## Measurement

Godot 4.7.2 Compatibility renderer, Apple M5, 1280×720, VSync disabled, fixed bridge camera, 40 warm-up frames and 120 measured frames. HUD enabled; player stationary. These are local observations, not guaranteed FPS across the town or other devices.

| Metric | Original | Updated |
| --- | ---: | ---: |
| Median frame time | 110.403 ms | 19.721 ms |
| 95th percentile frame time | 123.736 ms | 25.472 ms |
| Frame draw calls | 19,766 | 10,085 |
| Frame primitives | 6,173,030 | 2,178,603 |

Median frame time decreased about 82% (approximately 9 → 51 FPS for this stationary view). The updates reduce render work, not authored node count: source meshes remain hidden at runtime to preserve map rebuilding and editing.

Run `godot --path . --resolution 1280x720 --script res://docs/guides/performance/benchmark.gd` to repeat. `before.png` and `latest.png` capture the comparison. Clean previews are in `docs/guides/public-garden/`.

## Verification

- Active resource loading: 303 resources, zero failures.
- Public garden walking/collision suite: 2,004 path samples, bridge crossed in both directions, dock entry, landmark/vocabulary preservation; zero failures.
- Rendering regression checks: batch count/idempotence, map rebuilding after shader installation, and restarting settled door animation.
- Rendered bridge, overview, dock, statue, and district previews inspected; no shader errors.

Source backups from this change were removed on 27 October 2026 when the project moved to git; repository history starts after it. The preexisting reference-town source remains the basis of regeneration.

## Lighting and sky

Since 9 November 2026 `scripts/world/day_night.gd` (created by `Main.build_world()`) owns
the sun (`Soft daylight`, still a direct child of Main) and the `WorldEnvironment`, and
changes them through the day; no other runtime script changes them, except
`render_culling.gd`, which sets the sun's shadow distance and cascades. See
[Day-night cycle](#day-night-cycle--9-november-2026). Since 27 October 2026 the town
uses a `ProceduralSkyMaterial` gradient sky, depth fog whose color matches the sky
horizon (`c9e2ef` by day) so the sea fades into haze, and ACES tonemapping with light
saturation/contrast grading.

Tuning notes for the Compatibility renderer:
- Keep ambient light on a warm color source. Sky-sourced ambient, even at partial
  contribution, washed out every interior.
- Fog density 0.0016 whited out aerial views; 0.0005 gives haze only at a distance.
- Interiors are lit mostly by ambient fill, so sun changes affect outdoor views only.
  The Home is the exception: its roof lifts while the player is inside, so the sun
  lights its rooms by day; at night it is lamp-lit and darker (9 Nov 2026).

Fixed-camera evidence and the capture script are in `docs/evidence/lighting-sky-20261027/`;
checks and the measured frame-time cost are in the
[verification record](../FINAL_VERIFICATION.md#lighting-and-sky-pass--27-october-2026).

## Day-night cycle — 9 November 2026

User request: a 20-minute day (30 minutes since 9 Nov 2026 and 48 since 25 Nov 2026, user) with sunrise, midday, golden sunset and a cool blue night,
keeping the cute, colorful look. Performance comes first. The old daylight is the
baseline, made slightly softer (sun 0.62 → 0.56, ambient 0.50 → 0.54).

| Part | Where |
| --- | --- |
| Cycle length, sun path, keyframe colors, lamp glow, indoor values | `data/day_night.json` (edit this to tune the look) |
| Sun / moon, sky, fog, ambient, lamps, indoor probe and local indoor fill (floor-plan boxes since 30 Nov 2026), time API | `scripts/world/day_night.gd` (`Main.day_night`) |
| HUD clock and time panel | `scripts/ui/day_clock.gd` (`Main.day_clock`; phrases `hud.clock_*`; icons `sun`, `moon`, `pause`, `minus`, `plus`) |
| Check / views and frame times | `docs/evidence/day-night-20261109/verify.gd` (`run_checks.py --only day_night`), `capture.gd` |

**How it works.**
- Keyframes (by hour, wrapping at midnight) are blended linearly. 08:00–16:00 is the
  original daylight.
- The single `DirectionalLight3D` follows a sun arc: rising in the east, 53° high around
  noon at the old direction, setting at 18:30. From 19:00 to 05:30 it is a dim blue moon
  (energy 0.16) without shadows. The light is at zero energy at both switch times, so the
  jump in direction is never visible.
- The sun turns in steps of 5 game minutes (`SUN_STEP_MINUTES`). That is about 1°, a jump about
  every 10 s at the 48-minute day. Turning it a little at every refresh (4 times a second)
  re-rendered the shadows from a new angle each time, and shadow edges shimmered (user,
  9 Nov 2026: flicker in the background). Colours, sky and lamps still blend at every refresh.
- A game that holds the player in one view can ask for rarer steps that slide:
  `set_sun_steps(step_minutes, slide_seconds)`, and with no arguments back to normal. The
  mahjong table uses about every 30 s of real time with a 1 s slide (user, 9 Nov 2026), and
  time runs as usual. A clock jump, or the switch between sun and moon, still moves at once.
- The sun is not drawn in the sky (`SKY_MODE_LIGHT_ONLY`). A dim sun's halo darkened the
  sunset sky, and a sky that ignores the light is not re-rendered while the sun moves.
- **Sun disc, moon and clouds (user, 9 Nov 2026: their colours ignored the time and the
  disc did not match the light).** The baked "Sky sun" ball used to sit south-east of town
  while the noon light comes from the north-east. `bind_town()` now takes it out of the
  batched town and places it every frame 150 m from the camera in the light's direction
  (one transform write). By day it follows the sun's arc without the light's 4° floor, so
  it sinks below the horizon at dawn and dusk. At night it is a pale moon where the
  moonlight comes from, faded in and out by the `moon_size` keyframe value. Its colour is
  the `disc` keyframe value (orange at sunrise and sunset, yellow by day). **Soft sun (user,
  21 Nov 2026: the solid ball looked outdated and sat in front of fogged buildings on Low
  graphics).** The disc is now a soft core with a halo (`shaders/sky_disc.gdshader`, unshaded,
  no fog) on a quad turned toward the camera at 90% of the active camera's far limit
  (`DISC_FAR_SHARE`; the 150 m distance above is gone), so every drawn object covers it at any
  view distance. Near the horizon it blends toward the hour's fog colour and fades out between
  about −2° and +1° (`DISC_FADE_*`, `DISC_HAZE*`) instead of being cut by the nearby ground; the
  moon has a smaller halo (`MOON_GLOW`). Views: `docs/evidence/soft-sun-20261121/`. The 32 cloud
  puffs share one unshaded material tinted by the `clouds` value: peach at dawn, pink at
  dusk, blue-grey at night. Neither adds a light or a draw call. Put a node in the group
  `sky_clouds` before `bind_town()` to tint it with the clouds.
- **Storybook clouds and stars (23 Dec 2026).** `scripts/world/sky_decor.gd` adds 9 rounded clouds and, at night, 130
  twinkling stars (`shaders/sky_decor.gdshader`, no fog). The vertex shader keeps them round the camera inside its far
  limit, so phones have clouds too. One draw by day, two at night, no script per frame. `day_night.gd` passes the hour's
  `clouds` colour and the view distance.
- The 19 streetlight heads and the 8 bridge globe lamps get a shared emissive copy of
  their material before batching (2 materials). One write per material turns all of them
  on. `garden_rendering.gd` skips them (`night_glow` meta) so `render_culling.gd` batches
  them with that material. They stay visible to 140 m and cast no shadows. No `OmniLight3D`
  is added.
- **Adding a light:** put any node in the group `night_lights` before
  `DayNight.bind_town()` runs, and its meshes glow with the lamps.
- **Indoors** means a static roof within 30 m overhead and static walls within 40 m on at
  least 3 of 4 sides. It is probed with 5 rays every 0.25 s, so bridges, awnings and
  porches count as outdoors. Indoors, the warm `indoor` ambient fill blends in (in about
  1 s), and the shadowless moon fades so it does not shine through roofs. Since 25 Nov 2026
  (improvement plan GFX-03) the sun fades the same way, since no shadows stop it at the roof;
  half its strength moves into the outdoor ambient meanwhile (`LIGHT_FILL_SHARE`), and the
  `indoor` fill rose from 0.54 to 0.62 to make up for it
  ([renders](../../evidence/light-indoor-flight-20261125/indoor.png): café, home and supermarket
  door at 08:00, 12:00 and 18:30); since 14 Dec 2026 it is 0.84
  ([baked room light](#baked-room-light-and-smaller-meshes--14-december-2026)). The sun's direction and colour and the sky are never changed indoors. (Until the evening of 9 Nov 2026 the light also
  switched to noon indoors. The user saw the street outside the hospital door lit like noon
  under a night sky, so that was removed.) Shops lit by fill look the same at any hour. The
  Home was lit by the sun through its lifted roof by day until 25 Nov 2026; it now takes the
  fill like the shops (the probe still finds its walls and ceiling).
- **Indoor fill is local (10 Nov 2026).** Until then the fill was the global ambient, so the
  street seen through the hospital door at night was still lit warm and bright like day,
  while the same street looked like night from outside (user screenshots). Now the
  environment always keeps the outdoor ambient, and one `ReflectionProbe` ("Indoor fill",
  `DayNight.room_probe`) carries the warm fill. It uses an ambient colour only, captures
  nothing (cull mask 0), adds no reflection, and is hidden outdoors. Only pixels inside its
  box take the fill. When the player is indoors and outside the current box,
  `_fit_room()` fits the box to the building with rays. It is turned to the nearest wall.
  On each side it runs 0.3 m under the ceiling, so it hits the wall above a door, and
  passes through the inner walls while a roof covers the gap. It stops at the outer wall
  (the box ends 5 cm inside it). Vertically it reaches from the player's floor to the top
  roof. About 150 rays per fit, once per building entered. While the moon is faded, half its
  strength is added to the outdoor ambient, so the street seen from a door matches the street
  itself. Views: `docs/evidence/indoor-fill-20261110/capture.gd`. *(The fitting described in
  this bullet was replaced on 30 Nov 2026; see the next bullet.)*
- **Indoor fill follows the building's floor plan (30 Nov 2026).** User screenshots at 21:00
  and 23:00 showed interiors split into warm and night-blue parts: the hospital's first flight of
  stairs grey from halfway up, the chapel warm only along a strip of the aisle, the Pizza and
  Burger kitchen behind the counter in night light. Cause: the one box was fitted from wherever
  the player first stood indoors and kept until they left it, so its size depended on the spot
  and the door used. Measured with `docs/evidence/interior-light-20261130/probe.gd`: under the
  chapel's ridge beam the side rays met the roof slopes 0.5 m away (a box 1 m wide); from the
  hospital lobby the box ended at x 84.4, halfway along the stairs (x 77 to 92); entered from
  the east side, the pizzeria's box stopped at the counter wall. Pixels outside the box got the
  night ambient with the moon already faded, so the miss showed as grey-blue. **Now**
  (`day_night.gd` `_fit_room()`) the fill comes from the building's covered floor plan, the
  same from every spot inside it: 1 m cells on a grid turned to the nearest wall are flooded
  out from the player at head height, and a cell belongs to the plan when a static roof is
  overhead (walls do not stop it, open sky does). Up to two boxes (`FILL_PROBES`, two
  `ReflectionProbe`s, `room_probes`) cover every cell of the plan: one box, or two with one
  straight cut, whichever takes in the fewest open cells. Each outer face is pulled in to the
  outer wall by rays from just outside it (the wall is the outermost line that 30 % of the hits
  reach, so buttresses and planters outside do not count) and ends 0.3 m outside it: window
  surrounds stand proud of the wall (5 cm inside it left the chapel's front stained glass and
  fanlight dark in the first render), and outdoors the probes are hidden anyway. The street
  seen through a door keeps the time of day, apart from a 0.3 m strip at the threshold. The boxes reach 30 m above and below the head, so
  stairwells and other floors share the fill. The plan takes about 1,400 rays for the hospital
  (150 a frame, about 10 frames, 1 ms a frame on desktop). Each building's plan is kept for
  the session (at most 40), so a building is measured once. `project.godot` `reflection_count` is now 3
  (three 16 px slots: the two fill probes plus the loading screen's warm-up probe; see the 9 Dec
  note at the end). The Compatibility renderer blends at most two probes on a mesh, so two
  is the limit. Limits: roofed ground joined to the building (an entrance canopy, eaves, a
  covered porch) takes the fill like light from the doorway; a building that needs more than
  two boxes (the hospital's cross plan) keeps open corners between its wings inside a box;
  other buildings' interiors seen from the street are not filled. Checks and views:
  [interior-light-20261130](../../evidence/interior-light-20261130/sheet.png) (hospital
  stairs, chapel nave and door, pizzeria counter at 21:00, 23:00 and 12:00).
- **Cost:** while time runs, everything refreshes 4 times a second and writes only values
  that changed. A paused clock writes nothing except an indoor blend. Night has no sun
  shadows, so it is cheaper than day.
- **Clock:** the cycle starts at `game_clock.gd`'s launch "now", so the airport board and
  the HUD agree at launch. Since 25 Nov 2026 (user) the HUD pill ticks every half hour
  (`CLOCK_TICK_MINUTES`, `shown_minute()`; about once a real minute at the 48-minute day);
  the light and `clock_minute()` stay continuous. The board keeps that launch time; the HUD clock then runs on
  its own. The time is not saved.
- **Time panel:** − / + move exactly one hour (wrapping at midnight) and pause the cycle.
  Resume restarts it; Close and Esc keep the chosen time.
- **API:** `set_time(minutes)`, `step_hours(n)`, `pause()`, `resume()`,
  `set_cycle_minutes(m)`, `clock_minute()`, `shown_minute()`, `sample(hour)`, `is_night(hour)`, and the `time_changed(minute)`
  and `paused_changed(paused)` signals.

**Web build (9 Nov 2026):** `export_presets.cfg` has a single-threaded **Web** preset (export: `godot --headless --path . --export-release "Web" <folder>/index.html`; serve the folder with any static server). On an M5 in headless Chrome it ran at 58 FPS at noon and 72 at midnight at 2× pixel density, and 132 / 153 at 1×. Since the same day, web builds draw the 3D at the page's CSS pixel size (`render_culling.gd` `apply_web_3d_scale()`: scale = 1 / density, at least 0.5; the HUD stays sharp; desktop unchanged), which gives 125 / 148 FPS at 2× ([record](../FINAL_VERIFICATION.md#web-build-of-the-day-night-cycle--9-november-2026)). Since 12 Nov 2026 the preset is also an installable web app (PWA) and exports scenes as text (see the [README](../../../README.md#web-app-pwa)).

Window glass (12 Nov 2026): one shared, batched glass material, transparent only where a room is
behind, with an opaque fallback setting ([windows guide](../WINDOWS.md)).

Not done: stars (a sky cover texture would add them cheaply); glowing
windows; the cycle length in Settings. Results are in the
[verification record](../FINAL_VERIFICATION.md#day-night-cycle-and-hud-clock--9-november-2026).

## Vegetation audit and proposed phases — 27 October 2026

**Phase 0 only: implementation awaits user approval.** No vegetation, vocabulary,
world snapshot or gameplay changes were made. Preserve existing positions where
possible, all learning content and entrance/vehicle/lagoon clearance. Do not rebake.
The scope is visual variety and vocabulary reference, not new gameplay.

### Ownership audit

*Historical:* `town_public_garden.tscn` was deleted on 6 Nov 2026; its contents now live in `scenes/town/base.scn` and the unit scenes ([modular town](../MODULAR_TOWN.md)).
“Baked” below means present in `town_public_garden.tscn`, not reconstructed on normal
Main startup. Its `reference_layout_baked` and `home_refined` guards matter.

| Source | Creation/recoloring and current execution |
| --- | --- |
| `scripts/core/main.gd` | `build_tree_cluster`, `build_park_exterior`, `build_neighborhood_exterior`, `build_shrub_row`, `build_exterior_polish`: legacy primitive trees, park/neighborhood/front-yard grass, civic median, shrubs and park borders. These legacy exterior functions do not build the active saved world. `material_for`, `box`, `sphere`, `cylinder` are shared helpers still used by current passes. `build_world` selects the baked branch. |
| `scripts/world/town_builder.gd` | `decorate_home_yard` creates front lawn and hedge shrubs; `tree`, `shrub`, `hedge_strip` provide primitives; shop-front and detail loops add shrubs; `brookhaven_style_pass` adds trimmed storefront hedges; `polish_town_exteriors` adds four outdoor planter foliage clumps. Historical generator, skipped for current snapshot. Yard/street trees were already migrated to scene instances. |
| `scripts/world/town_polish.gd` | `garden_town_and_park` calls `park_tree` twice (trunk, round crown, three foliage lobes); its “shrubs and flowers” loop actually makes flowers, not bushes. `distant_scenery` makes green hills. Skipped for current snapshot; these two primitive park trees are not surviving active trees. |
| `scripts/world/natural_town_layout.gd` | `terrain` creates grassy island terrain and coastal tree candidates; `park` creates Central Park meadow and further trees; `tree` instances `tree.tscn` subject to exclusions. `surface/patch/oval` allocate colored ground materials, including soil/beach/path surfaces which must not all become grass. Historical generator, skipped at startup; helpers remain in use. |
| `scripts/world/home_refinement.gd` | Historical guarded pass deletes hedge shrubs and replaces generic prefab trees cyclically with apple/orange/maple while preserving transforms. Already baked, skipped on current Main branch. |
| `scripts/world/compact_home.gd` | Historical removal/replacement of old front lawn and hedge shrubs; creates `Compact front lawn`. Baked; current `reference_home.gd::build` clears the old Home children, removing this lawn and the old standalone shrub. No replacement lawn is currently built there. |
| `scripts/world/vocabulary_completion.gd` | Historical `outdoors` content creates the generic `Shrub`; maps `Compact front lawn` to `grass`. Baked content, not a new runtime planting pass. |
| `scripts/world/reference_world_layout.gd` | Rebuild functions recreate terrain/meadow and relocate trees and zoo lawns. Current startup uses `bind`; original scene geometry/placements are baked. Its landscape helpers are reused by subsequent runtime passes. |
| `scenes/world/park_zoo.tscn`, `civic_zoo_upgrade.gd` | Prefab owns wildlife/farm lawn meshes/materials. Upgrade instances this prefab when absent; current copy is baked into the saved world, with overrides. |
| `scripts/world/public_garden.gd` | Guarded `build` creates lagoon island ground, formal soil beds, clipped border shrubs, 13 specimen trees, deterministic grove trees and three assembled willows. Already baked, so `build` returns. `refresh_walks_and_boats` runs from refinements and shifts bed/border/flower geometry; `clear_trail_trees` relocates existing grove/specimen trees around refreshed paths. |
| `scenes/world/town_public_garden.tscn` | Active baked terrain/meadow, zoo lawns, old home lawn, 15 species instances, 30 generic `Garden grove/specimen tree` instances, 3 assembled willows, 108 clipped-border shrubs, 14 trimmed hedges, 1 standalone shrub. Includes saved instance material/mesh overrides; editing only a generator or prefab may not change these. |
| `scripts/world/world_refinements.gd` | Runtime `outdoor_materials` recolors terrain, meadow, zoo/farm lawns and path/shore surfaces; `tree_colors` assumes generic `Canopy/Visual` and `CanopyAccent/Visual` paths. `garden_planting` creates soil/ground beds, low shrubs, flowers and accent trees. `compact_coast` adjusts ground and coastal trees; `compact_greenery` relocates trees for compact-layout clearance. All under the existing once-only guard, before batching. |
| `scripts/world/building_exteriors.gd` | Runtime `decorate` → school/café facade routines create two school shrubs and two café shrubs in planters. Preserve facade coordinates and existing exterior-pick exclusions. |
| `scenes/props/nature/{tree,apple_tree,maple_tree,orange_tree}.tscn` | Four existing reusable scenes; colors live in local materials. Generic tree has trunk/canopy picking Areas, **no solid trunk body**. Fruit/maple trees have trunk bodies; fruit trees retain separately selectable apple/orange fruit. All currently teach generic `tree`, not species. |
| `scripts/world/library_market_interiors.gd` | `plant` helper creates planter foliage (six baked lobes in the library, two indoor potted plants); outside this outdoor scope. |
| `tools/build_home_assets.py` | Offline authoring source for apple/orange/maple geometry and colors. Does not run at startup; do not run the broad generator over unrelated assets. |
| `scripts/world/garden_rendering.gd` | Runtime batching hides original garden box/sphere visuals and renders spatial MultiMeshes; preserves word roots/colliders. Only handles `StandardMaterial3D` overrides and groups by cell, color and primitive type. It also installs lagoon water material. No plant recoloring of its own. |

Other consumers: minimap/atlas read geometry/material colors and need a grass-shader
fallback; vehicle physics recognizes ground names. Do not change those semantics.
Historical world snapshots are inputs, not additional vegetation in the live town.
Indoor potted plants, food/fruit displays and green building paint are outside scope.

### Counts: saved source versus current Main

Counts are whole trees/shrub clumps/hedge sections, not mesh lobes or picking Areas.
Baked instances were counted from scene headers and confirmed by instantiated scene
inspection; live counts were checked after Main's construction and batching.

| Source | Baked | Live |
| --- | ---: | ---: |
| Authored `Trees` group (home refinement species replacement) | 5 trees | 5 trees |
| Natural-layout `LandscapeTree` instances, subsequently replaced with species | 10 trees | 10 trees |
| Public garden specimen trees | 13 | 13 |
| Public garden grove trees | 17 | 17 |
| Public garden assembled willows (12 pieces each) | 3 | 3 |
| Runtime `Town planting` accent trees | 0 | 4 |
| **Total trees** | **48** | **52** |
| Public garden clipped borders: six beds × 18 clumps | 108 shrubs | 108 shrubs |
| Vocabulary-completion standalone shrub, removed with old Home | 1 | 0 |
| Runtime planting: seven beds × five clumps | 0 | 35 shrubs |
| Runtime school / café planters | 0 | 2 / 2 shrubs |
| Baked bank/police outdoor planter foliage | 4 clumps | 4 clumps |
| **Total outdoor shrubs/clumps excluding hedge sections** | **113** | **151** |
| Baked trimmed storefront hedge sections | 14 | 14 |

Species breakdown: 5 apple, 5 orange, 5 maple, 30 generic baked trees, 3 assembled
willows; runtime adds 4 generic trees. Thus 34 generic trees in the live world.
The 15 historical species instances comprise 5 under `Trees`, 8 at town root,
1 at Bakery and 1 at Library. Source generation attempts are not surviving counts. The four outdoor bank/police
planter clumps teach `plant` and are included as bush-like outdoor planting.
Some runtime siblings receive Godot-generated `@...` names: counting name prefixes
alone undercounts them. Seven live beds supersede the old handoff's six-bed claim
for this run; they also contain 84 flower lobes, excluded from shrub counts.

There are five current lawn/grass meshes: `Natural town terrain`, `Central Park
meadow`, the two ParkZoo lawns and `PublicGarden/Lagoon island`. The saved Home lawn
is a sixth baked mesh but is removed at runtime. Formal/perennial bed soil, beach,
shoreline, paths and playground surfacing should retain their distinct materials.

### Proposed implementation, awaiting approval

**Grass:** one shared opaque, rough grass ShaderMaterial, assigned once by an
explicit surface selection in the existing final refinement pass after layout
work and before batching. Use world-position XZ sampling of a small seamless noise
texture, with two gentle scales and restrained green variation. This avoids costly
per-fragment procedural octaves and works with GL Compatibility. No wind, grass
carpet geometry or new lighting changes. Start without optional grass clumps.
Keep map color fallback explicit. Do not globally replace every green material or
convert bed soil to lawn. Remove the competing runtime grass color assignments;
legacy generator defaults can remain because this final pass owns live appearance.

**Trees:** eight ornamental species plus the retained apple and orange trees
(ten recognizable types overall). Separate scenes under `scenes/props/nature/`:

| Canonical key | Spanish | Shape and suggested zone |
| --- | --- | --- |
| oak | el roble | Broad irregular rounded crown; park groups |
| pine | el pino | Soft tiered evergreen silhouette; exposed edges/shore backline |
| palm | la palmera | Curved trunk, distinct simple fronds; sparse warm shoreline accents |
| birch | el abedul | Pale trunk, light crown; park/path-side clusters |
| weeping willow | el sauce llorón | Drooping foliage; replace the three existing waterside assemblies |
| cherry tree | el cerezo | Restrained pink blossom crown; selected park/frontage focal points |
| cypress | el ciprés | Narrow rounded upright silhouette; formal planting/roadside pockets |
| maple | el arce | Upgrade existing maple, warm green/ochre variation; park/frontages |
| apple tree | el manzano | Retain existing five trees and selectable fruit |
| orange tree | el naranjo | Retain existing five trees and selectable fruit |

Use `cherry tree`, not `cherry blossom`, for the whole-tree word; blossom is a
separate concept. Keep generic `tree` discoverable on a retained generic specimen
or a deliberately separate trunk study target, without overlapping species picks.
Retain fruit `apple`/`orange` targets and generic trunk learning on fruit trees as
appropriate. Implement two or three deterministic profiles per species with
exported size/palette/lean controls, shared palette resources and bounded variation.
One solid trunk collider per tree, separate picking Area(s); transform geometry,
trunk collision and pick bounds together. New solid trunks must be tested because
the current generic garden prefab has only Areas.

Replace at final **runtime** positions after compact layout, in the existing
refinement lifecycle, before batching. Preserve root names and reference metadata;
replace old visual/pick/body children deliberately to avoid duplicate collision.
Do not assume new species contain the old canopy node paths: retire the generic
`tree_colors` override for replaced trees. Convert the assembled willow pieces as
three trees without leaving old foliage behind. Keep tree count near 52 initially.

Use low-segment sphere/box foliage with shared StandardMaterial3D palettes wherever
possible so the existing garden batcher continues to work. Cypress/pine silhouettes
can use tapered arrangements of rounded lobes; palm fronds need a small mesh budget.
Only make a narrow batcher extension if measured necessary; do not trade distinctive
species for hundreds of individually drawn parts or unlimited tint permutations.

**Bushes:** four scenes: `shrub` → **el arbusto**, `hedge` → **el cerco vivo / el seto**
(preserve existing accepted translation), `rose bush` → **el rosal**, `fern` →
**el helecho**. A fern should actually have fronds, not teach fern on a grass tuft.
Use varied rounded shrub lobes, tidy but softened hedge sections, small rose accents
and simple fern fronds. No movement collision; separate compact selection Areas
still make the new words learnable. Preserve generic `flower` access separately.

| Zone | Placement proposal |
| --- | --- |
| Park | Replace generic trees with loose oak/maple/birch groups and a few cherry focal points; irregular height/spacing within current anchors. Rework existing clipped borders and seven perennial beds before adding more objects. |
| Pond | Replace existing three willows in place; low fern/shrub groups behind walk edges. Keep lagoon polygon, bridge, landing and boat access open; no new trees in water. |
| Roadsides | Narrow cypress and lighter birch/maple at existing tree positions; low shrubs at corners only outside sightlines and vehicle envelopes. Preserve sidewalks and all entrances. |
| Shoreline | Sparse palm/pine accents at existing coastal anchors; low shrubs/ferns only in appropriate sheltered/moist pockets. Retain open beach and island silhouette. |
| Building foundations | Reuse 14 hedge sections and school/café planters, then add small asymmetric shrub/rose groups at blank facade ends. Keep doors, glazing, signs, parking and airport areas clear. No interior changes. |

Replace existing shrubs first; provisional additional planting cap is 24 small
clumps across foundations, path margins and sheltered shore pockets, reduced if
visual review or performance requires it. Avoid uniform rings around every tree.
Check canopy/lean envelopes, not just trunk centers; evaluate positions in final
+X-west/+Z-north town space with explicit 1.3-scale world conversions.

**Vocabulary procedure:** searches found no existing species/rose-bush/fern canonical
keys or aliases. Existing `tree`, `shrub`, `hedge`, `grass`, `flower`, `apple` and
`orange` must remain. Add the ten specific tree keys and two new bush keys with
Nature categories, matching relevant catalog records/sizes, root `word_key` and
consistent cached Spanish/English/category tags. Do not create redundant `bush`
or `lawn` synonyms. Existing aliases remain unchanged unless a real legacy synonym
needs normalization. Preserve saves and mission IDs. Verify actual cards/picking,
category and translation checks, and alias normalization; report existing failures
by label instead of editing away unrelated stale metadata.

**Phase gates:** grass → trees → bushes; each phase gets a fresh isolated copy,
resource/rendering/garden/Part 2 checks, vocabulary/picking checks when applicable,
fixed-camera before/after images inspected at walking and overview scales, and
repeat graphical benchmarks. Compare cumulative final cost with Phase 0, not +2 ms
per phase. Keep exact camera/resolution/renderer/warm-up/sample settings. Use paired
baseline/changed runs when host variability is large. No rebake, branch change or
commit without the user's explicit authorization; one reviewed commit per phase.

Evidence and current measurements are recorded in the dated
[verification entry](../FINAL_VERIFICATION.md#vegetation-phase-0--27-october-2026).
Fixed cameras: [capture script](../../evidence/vegetation-20261027/capture.gd).

## Shared grass material — Phase 1, 27 October 2026

`world_refinements.gd::grass_surfaces()` is now the sole final runtime owner of
lawn appearance. It runs after `compact_town()` and before UI/garden batching,
assigning the same `shaders/grass.tres` ShaderMaterial to island terrain, Central
Park meadow, both ParkZoo lawns and the lagoon island. The old four runtime green
color overrides were removed. Historical generator colors remain fallback source
values; saved scene overrides are superseded at runtime without rebaking.

`shaders/grass.gdshader` uses world XZ coordinates and two samples of one shared
256×256 seamless, mipmapped noise texture. FastNoiseLite generates that texture
once; it is not evaluated per fragment. The base color is `78965f`, with modest
broad/fine brightness modulation, full roughness and low specular response. There
is no animation, transparency, displacement, blade geometry or added collision.
The shader uses GL Compatibility-supported spatial shader features.

Each grass mesh carries `map_color` from the material's base color. The existing
minimap/atlas surface reader uses that fallback for shader surfaces, retaining the
water fallback otherwise. Garden batching still handles the same 1,986 decorative
meshes in 196 batches; these five grass surfaces draw individually as before.
The rendering check now verifies shared assignment, visibility after batching,
green map fallback and preservation of the beach material.

The Phase 0 source inventory/proposal above is historical planning context; this
section supersedes its grass implementation status only. Trees, bushes, vocabulary,
lighting, geometry and saved-world content are unchanged in Phase 1. Restart Main
to see the material; never clear the refinement guard on an already modified tree.
Phase 1 measurements and rendered evidence belong in the dated verification entry.

## Tree species — Phase 2, 27 October 2026

**24 December 2026:** oak, maple, birch, pine and hedge are one shared mesh each, trunk and crown together, with a lighter far
version (`scripts/objects/soft_plants.gd`, [numbers](../../evidence/soft-trees-20261224/README.md)); the lobes below now hold for cherry
tree, cypress, shrub, rose bush and fern only.

`world_refinements.gd::tree_species()` runs after `compact_town()` and before
`grass_surfaces()`/garden batching. It replaces, at their final positions and
keeping root names:

| Source | Becomes |
| --- | --- |
| 34 generic `tree.tscn` garden trees (specimen, grove, `Town planting` accent) | by zone: within 5 units of the lagoon → cherry tree; east edge (x > 60) → pine; south road edge (z > 185) → cypress; west (x < −45) → oak; otherwise birch/oak/maple in turn |
| 5 old `maple_tree.tscn` instances | coastal anchors (z < 35 or z > 280) → palm tree; others → new maple |
| 3 assembled willows (trunk, crown, ten hanging pieces each) | one weeping willow each |
| 5 apple / 5 orange trees | kept; root `word_key` set to `apple tree` / `orange tree` |

Live total stays at 52 trees: 10 oak, 7 maple, 5 birch, 5 pine, 5 cypress, 4 cherry
tree, 3 palm tree, 3 weeping willow, 5 apple tree, 5 orange tree. Heights follow the
replaced tree (with per-species factors) and yaw uses a golden-angle step.

Species scenes live in `scenes/props/nature/species/`; all share
`scripts/objects/tree_species.gd` (`@tool`, so the editor previews them). The
`profile` export (0–2) varies proportions, palette and lean. Geometry is built in
`_ready` and never saved. Foliage is unit `SphereMesh`/`BoxMesh` with cached shared
`StandardMaterial3D` overrides, so garden trees batch with the existing
`garden_rendering.gd`; trunks and branches are 8-sided cylinders drawn directly.
Each tree has one `Trunk` node (`word_key` `tree`) holding one solid
`StaticBody3D` cylinder, and a root `StudyArea` box at 85% of the crown bounds
teaching the species word. The old `maple_tree.tscn` and generic `tree.tscn` stay
because saved scenes and older generators still reference them; `tree_colors()`
was removed because every tree it recolored is now replaced.

To retune: species shapes and palettes are in `tree_species.gd`; zone rules and
height factors are in `tree_species()`. Preview with
`docs/evidence/vegetation-20261027/phase2/lineup.gd`; check with `phase2/verify.gd`.

## Bushes — Phase 3, 27 October 2026

`world_refinements.gd::bush_species()` runs right after `tree_species()`, before
garden batching. It refits existing clumps in place, then adds a capped number of
new groups:

| Source | Becomes |
| --- | --- |
| 108 `Garden clipped border` shrubs around the statue beds | tidy clipped shrub (profile 1), fitted to the old bounds so the separate flower lobes still sit on top |
| 35 `Town planting` bed clumps (`63894f` spheres, five per bed) | rose bush / shrub / fern, rotated per bed; 3 clumps that sat inside statue-border shrubs (one bed overlapped a border) are removed |
| 14 `Trimmed hedge` strips at shop/civic entrances | hedge sections of the same length and line, 0.8 tall; cached `english`/`spanish`/`category` tags are copied |
| School and café planter shrubs under `Map facades` | clipped shrub with its `StudyArea` removed: the facade's `exterior_word` would win the pick, and the facade code keeps that planting out of vocabulary |
| Additions (`PublicGarden/Garden bush groups`, cap `BUSH_ADDITIONS` = 16, plan cap 24) | ferns 4–5 units outside each willow; shrub/rose groups 3.6–4.4 units beside walks; all at least 3 units from any walk centerline, outside the lagoon and 2.2 units from trunks |

Live result: 132 shrubs, 17 rose bushes, 11 ferns, 14 hedges (174 bushes, 170
pickable). Bushes share `scripts/objects/bush_species.gd` (`@tool`, `profile`
0–2, hedge `length`) and scenes in `scenes/props/nature/species/`. They reuse
`tree_species.gd`'s cached `shared_material()` and `unit_sphere()`. Each has a
root `StudyArea` and no movement collision.

**Batch budget.** `garden_rendering.gd` makes one MultiMesh per color per 24-unit
cell, so every extra foliage tint adds batches across the park. Garden batches went
196 (grass phase) → 245 (trees) → 316 (bushes) after cutting the bush palette from
about 30 tints to 11 shared ones. Measured cost stayed small (benchmark below), so
the user approved raising `check_rendering.gd`'s bound from 250 to 400 rather than
changing how the batcher groups colors. Keep new plant tints inside the existing
shared greens; if the bound is reached again, the next step is per-instance colors
in the batcher, verified with before/after renders.

### Foundation planting — 27 October 2026

`FOUNDATION_PLANTING` in `world_refinements.gd` adds six single clumps (alternating
rose bush/shrub) under `Foundation planting` at the blank front-wall ends of the
school, hospital and supermarket. Spots were measured by probing from each
entrance-hedge pair to the main roof (height > 4.5, so entrance canopies are not
mistaken for walls), then keeping only grass 1.0 out from the wall and about 2.0 in
from the corner. Library, bank and police fronts are 12.5 wide with their hedges
already at the corners, so they get none. Together with the 16 garden additions
this uses 22 of the plan's 24 clumps. These six are outside `PublicGarden`, so they
are drawn unbatched (36 extra draw calls). Views:
`docs/evidence/vegetation-20261027/phase3/capture_foundations.gd`.

## Interactive grass trial — 27 October 2026

> **Removed 28 October 2026.** Historical record only; see
> [grass clumps removed](#grass-clumps-removed--28-october-2026).

The user authorized trying nearby opaque grass clumps with local player bending.
`Main._ready()` constructs `park_grass.gd` after the player and garden batches are
ready, and skips this pass for editing snapshots. The trial covers three circles
around town-local (22,115), (20,165), and (-58,151), not the entire town.

The deterministic placement creates 1,698 clumps in 25 eight-unit MultiMesh cells.
Each clump has five tapered blades / 15 triangles (25,470 authored triangles total).
Paths have at least 2.5 units of centerline clearance; pond/flat occupied pads and
nearby tree, bench and planting-bed centers are excluded. Roots use the current
park height function. No collision, vocabulary, save or movement changes.

`shaders/park_grass.gdshader` is opaque, double-sided and Compatibility-compatible.
There is no wind or grass shadow pass. Roots remain fixed; tips bend outward up to
0.22 world metres within a 1.1-metre player radius, with smooth spatial falloff and
a vertical separation gate (zero effect at a one-metre height difference).
Grass returns immediately according to distance; there is no persistent trail.

The shader shrinks randomized clumps through distance bands ending at 24–32 world
metres from the active camera, retaining the existing grass ground shader beyond.
Every 0.2 seconds the controller also hides distant cells to remove their actual
GPU work. Bounds include blade height and bend displacement. Shader shrinking
alone does not save vertex work on a visible cell. The MultiMeshes are already
batched and are not passed through the primitive garden batching helper.

Tuning lives on the runtime `PublicGarden/Park grass trial` node (Remote inspector)
and in the script's exported defaults: `grass_enabled`, `density`, `draw_distance`,
`bend_radius`, and `bending_enabled`. Setting `grass_enabled=false` hides all grass;
reducing density hides clumps in the shader but does not shrink the allocated
buffers. For lower GPU cost reduce draw distance or disable the trial.

Verification: `docs/check_park_grass.gd`. Repeat the graphical comparison in an
isolated project with `--script res://docs/guides/performance/grass_trial.gd --
--output=/absolute/output/folder`; it measures off/static/bending in two camera
views and saves screenshots (defaults to `user://grass-trial`). The benchmark is a
short local comparison, not a guaranteed hardware budget. See the dated entry in
`FINAL_VERIFICATION.md` for measurements and limitations.

## Lawn texture and park-wide static grass — 27 October 2026

> The static grass half of this entry was **removed on 28 October 2026**; the lawn
> texture stays. See [grass clumps removed](#grass-clumps-removed--28-october-2026).

The user wanted visible grass texture without motion and with modest cost. Two parts:

- **Lawn texture.** `shaders/grass.gdshader` (shared by every lawn mesh, including
  the rolling park ground) now mixes `lush_color` and `dry_color` in broad patches,
  adds mid-scale clumping and a fine blade grain built from two rotated, stretched
  samples of the same noise texture. The grain fades between `grain_fade_start` and
  `grain_fade_end` (6–38 m) so it does not shimmer at a distance. Still opaque, one
  texture, no animation.
- **Static park grass.** `park_grass.gd` now covers the whole park lawn (`PARK`
  rect, matching `park_terrain.gd`) instead of three trial circles: 28,480 short
  clumps (scale 0.5–0.85) on a jittered 0.5-unit grid in 254 eight-unit cells. It
  skips the lagoon, the five activity pads, the statue plaza, 2.5 units around
  walks and 1.5 around trees, benches, beds and shrubs; those are rasterised once
  into a mask, and terrain height is cached on a 1-unit grid, so placement stays
  fast. `bending_enabled` defaults to **false** (the bending code remains). The
  shader keeps full density within `full_density_distance` (10 m) and thins to
  `far_density` (35%) at `draw_distance`; cells beyond `draw_distance`+9 are hidden.
  The node is still named `Park grass trial`. Town lawns outside the park get the
  texture only.

Cost (Apple M5, 1280×720, two paired runs): standing in the park +0.6 ms median
(17.04/17.35 → 17.74/17.95 ms, +37k primitives, +16 draw calls); town benchmark view
+0.1 ms; Main load about +0.3 s. Views: `docs/evidence/grass-20261027/before` and `after`.

## Grass clumps removed — 28 October 2026

The user kept the lawn texture but asked to remove the standing grass clumps
(originally Codex's trial, later extended park-wide) to free up the park. Removed:
`scripts/world/park_grass.gd`, `shaders/park_grass.gdshader`, their `.uid` files,
the `Main._ready()` call, `docs/check_park_grass.gd` and the trial benchmark
`docs/guides/performance/grass_trial.gd`. The `PublicGarden/Park grass trial` node no longer
exists. Lawns, including the rolling park ground, keep `shaders/grass.tres`
(`grass.gdshader`) unchanged. This reverses the +37k primitives / +16 draw calls and
roughly 0.3 s of Main load measured for the park-wide clumps. The dated
`docs/evidence/grass-20261027` screenshots remain as history.

## Road and sidewalk textures — 28 October 2026

`shaders/road.gdshader` (road, driveways, parking pads) and `shaders/paving.gdshader`
(sidewalks, curbs, walks) are opaque, static and Compatibility-friendly: one 256²
noise texture each, three/two samples per fragment, grain faded with distance. They
replace StandardMaterial3D on a handful of large meshes, so draw calls are unchanged;
materials are shared per colour (`world_refinements.gd::surface_material`).

## Town-wide render trim — 29 October 2026

`scripts/world/render_culling.gd` runs once at the end of `Main._ready()`, after
garden batching; the scene files are not changed. It owns:

- Sun shadows: max distance 50, two cascades instead of the default four.
- Segment budgets for script-built `SphereMesh`/`CylinderMesh` (Godot's default is 64
  segments): 16 to 32 by world radius, never raised; shared meshes use their largest
  use. Vehicles, animals and characters keep their own.
- Visibility ranges: props under 1 m hide past 60 m (no sun shadow); 1 to 3 m props in
  Buildings, RelocatedSites, Restaurants and Airport past 70 m; other props under 10 m
  once below about 1/60 rad. Moving objects (vehicles, animals, characters, anything
  processing) are sized as a whole object: parts at least 30 % of its size stay to
  100× its size, smaller details hide at 40 % of that. Plush characters hide past 45 m.
- Static batching (`Apartment/StaticRenderBatches`): remaining visible static meshes
  become MultiMeshes per 24 m cell (smaller for ranged groups), material, mesh, shadow
  and range setting, and set of omni/spot lights reaching them. Boxes, spheres and
  straight cylinders share unit meshes. Doors, swivel seats, the Home roof,
  processing nodes and vehicle/animal/character scenes are never merged.
  Originals are hidden and tagged `render_batched`. The minimap still reads them, and
  `interaction_controller.highlight_object` shows a tagged original while it is
  highlighted, so hover outlines work on merged word objects. The same tag is now set
  by `garden_rendering.gd`, so garden flowers, whose meshes were already batched,
  should get hover outlines back. That was not tested on its own.

**Interior lights.** The Compatibility renderer draws at most 32 omni/spot lights per
frame by default (`rendering/limits/opengl/max_renderable_lights`), and the town has
124. Before this pass some interior lights were dropped: the school and supermarket
interiors rendered differently at 32 and 256. With merging, they render the same at
either cap, and match the unmerged town at 256, so the ceiling hotspots that appeared
are authored lights that were previously missing. On 31 October 2026 `project.godot`
raised the cap to 256 so views not yet compared cannot drop lights either. Five
exterior views and both interiors showed no measurable frame-time change (two
alternating runs per cap, in the verification record).

Measurements, checks and rendered comparisons are in the
[verification record](../FINAL_VERIFICATION.md#2026-10-29-render-trim-phase-2-segments-ranges-static-batching).

## Phone test settings and fixed lighting looks — 7 December 2026 (test round 11, not yet approved)

User request (7 Dec 2026), on test at /test-ground/ before any decision:
- **The lighting changes only every 15 minutes of play.** `data/day_night.json` `looks` lists
  four times (morning, afternoon, sunset, night). `day_night.gd` holds one look and slides to the
  next over 4 s. This applies on every device.
- **Phones get lighter settings** (`render_culling.gd` `is_phone()` / `_apply_phone()`):
  - 30 fps and 30 Hz physics.
  - Vertex shading (`project.godot` web_ios/web_android overrides).
  - No local lights (the indoor fill was × 1.35 instead until 14 Dec 2026; now the same fill as desktop).
  - No MSAA; 3D at 0.6 of the CSS pixels.
  - View 80 m.
  - At most 4 units loaded within 100 m.
  - No tonemap or colour adjustments.

This is an exception to the one-graphics-setting rule below until the user decides. Details and
results: [round 11 notes](../../evidence/phone-lag-rounds-20261205/NOTES.md#round-11-drastic-phone-settings-fixed-lighting-looks-7-dec-2026-test-ground-gh-pages-d0e4a5ba).

## One graphics setting and the flight view — 23 November 2026

User decision (23 Nov 2026): **one graphics setting, the one that works on a phone**, and
everything built only for High removed, to keep development focused. What was Low is now simply
the game, on every device; the Settings "Graphics quality" row, `GameSettings.graphics`, Low/High
and `graphics_changed` are gone (a saved `"graphics"` key is ignored and dropped at the next
save). `render_culling.gd` `apply_view()` sets it once at the end of `build()`:

- camera far `VIEW_DISTANCE` 130 m with depth fog from 40 % of it (`day_night.gd`
  `set_view_distance()`; 0 there means the old faint exponential haze, used only by the map bake
  and `tools/capture_app_art.gd`);
- **no sun shadows** (`day_night.gd` keeps them off; only the app-art shots turn them on);
- short visibility ranges × `RANGE_SHARE` 0.45 (never under `MIN_RANGE` 20 m), heavy meshes
  hidden beyond `HEAVY_RANGE` 40 m, longer ranges unchanged (applied directly; the `high_range`
  meta is gone);
- 2× MSAA, screen-space AA and TAA off; web 3D scale 0.8 of the CSS pixels, at least 720 lines.

`nearby_units.gd` is on for every web build (it was "web with Low"). The perf readout shows
"view N m" (the current far plane) where it showed the tier.

**Flight view** (user, 23 Nov 2026: the town vanished in fog when flying high; "height based
view, no cap, some fog at a certain height"): `vehicle_controls.gd` `update_flight_view()` grows
the far plane and its fog with the aircraft's height above the town, 130 m + 2.2 m per metre, at
most `FLIGHT_VIEW_MAX` 330 m (reached at 91 m), easing back on landing or leaving the aircraft.
There is no height limit; the chase view also tilts down with height (`FLIGHT_TILT_PER_METRE`
0.0025 rad, at most 0.45 from 180 m) so the town stays below the plane. Above about 250 m the
ground is beyond the view and the plane flies over a pale haze floor. Below the horizon the sky takes the fog
colour while a view distance is set (`day_night.gd`), so the fogged ground and sea run into it
with no seam (user, 23 Nov 2026: a hard line under the horizon flying at night, where the
keyframe's darker `ground_bottom` showed past the view; no frame-rate cost; [night view](../../evidence/flight-view-20261123/night-height-100-m.png)). Above the
horizon a hard line remained where the sky's blue met the fogged ground; since 25 Nov 2026
(GFX-04) the view distance past 130 m steps (in tenths, over 150 m) the sky's horizon colour to
the fog colour, `sky_curve` from 0.15 to 0.6 and `fog_sky_affect` to 0.3, so the haze runs into
the sky ([day 40 / 100 m, night 100 m, on foot](../../evidence/light-indoor-flight-20261125/flight.png)).
On foot (130 m) the sky is unchanged; a climb re-renders the 64 px sky radiance about ten times. On the web,
`nearby_units.gd` loads buildings out to the far plane + 20 m.

**Measured** (native Mac, 1560×720, full town, 2 pm, plane flying north over the town centre;
[capture and pictures](../../evidence/flight-view-20261123/)). Frame times are vsync-capped on
the Mac and say little about a phone; draw calls carry over.

| view | view distance | draws | triangles | frame |
| --- | ---: | ---: | ---: | ---: |
| on foot, south of the centre, looking north | 130 m | 773 | 1.01 M | 13.1 ms |
| flying at 40 m | 218 m | 4,749 | 1.05 M | 16.8 ms |
| flying at 100 m | 330 m | 4,227 | 0.70 M | 16.5 ms |
| flying at 200 m | 330 m | 3,713 | 0.54 M | 16.8 ms |
| flying at 300 m (haze floor) | 330 m | 1,277 | 0.47 M | 10.3 ms |

Triangles stay about the same (short ranges still hide small props), but **draw calls are about
5–6× the street view** while the whole town is in sight; this is the frame-rate risk on a phone.
Earlier (14 Nov, High) the zoo/park look-back measured 5,841 draws. **Not measured:** a phone or
the web build. If flying is slow there, lower `FLIGHT_VIEW_MAX` (one constant).
Since 1 Dec 2026 vehicles and covered interiors cost less in flight: see
[flight draw calls](#flight-draw-calls--1-december-2026).

## Graphics tiers: Low default, High kept — 14 November 2026

> **Superseded 23 Nov 2026** by [one graphics setting](#one-graphics-setting-and-the-flight-view--23-november-2026):
> High and the Settings row were removed; the Low values below are the game's only setting
> (constants renamed without the `LOW_` prefix). Kept as the record of the measurements.

User decision (14 Nov 2026, mobile playability): the game was very slow on an iPhone
(Safari / installed PWA). **Low is the default everywhere** (web and Mac); the look of before is
kept as **High**, picked in Settings ("Graphics quality": Low (faster) / High). The choice is
saved with the other settings (`GameSettings.graphics`, `"low"`/`"high"` in the profile's
`settings.json`) and applied at once, without a restart, by
`render_culling.gd` `apply_graphics()` (at the end of `build()`, again on
`GameSettings.graphics_changed`, and to each unit added later by `add_parts()`).

| | High (the look of before) | Low (default) |
| --- | --- | --- |
| Sun shadows | on by day (2 cascades, 50 m) | off (`day_night.gd` `sun_shadows`) |
| View distance | camera far 4,000 m, faint exponential haze | camera far `LOW_VIEW_DISTANCE` 130 m; depth fog from 40 % of it, opaque at it (fog colour follows the time of day); the sun/moon disc floats at most 80 % of it away |
| Short visibility ranges (High ≤ `LOW_SHORT_RANGE` 80 m: small props, details, plush characters) | as in the render trim above | × `LOW_RANGE_SHARE` 0.45, never under 20 m (props 60 → 27 m, plush 45 → 20 m) |
| Longer ranges (building parts sized by 60× their size) | as above | unchanged; the far plane and fog cut them (shortening them made a church tower vanish under its spire) |
| Heavy single meshes (≥ 30k triangles: the clay zoo animals, 60k–300k each) | no extra range | hidden beyond 40 m |
| MSAA / screen-space AA / TAA | project values (all off today) | since 17 Nov 2026 `LOW_MSAA` 2x MSAA (user report: broken edges on road lines, cars, buildings on an iPhone); screen-space AA and TAA off. See [Low anti-aliasing and indoor batching](#low-anti-aliasing-and-indoor-batching--17-november-2026) |
| Web 3D resolution | CSS pixel size, never under 0.5 of the screen | 0.8 of the CSS pixel size, never under 0.25, and since 17 Nov 2026 at least `LOW_WEB_MIN_LINES` 720 lines on the short side (an iPhone at 3× rendered 0.27 ≈ 310 lines: unreadable signs and broken edges, user report; now ≈ 0.62). A laptop on Low already drew about 720 lines. **Not measured on a phone**: read `?perf=1` |

Each range's High value is kept on the node as meta `high_range`, so switching back restores it
exactly. Omni-light reach was not changed (optional in the brief; interiors depend on it).

**Perf readout** (`scripts/ui/perf_readout.gd`): fps, average and slowest frame time, draw calls,
triangles, the tier and the 3D scale, top left. On with `?perf=1` in the page address (web), F3,
or the Settings checkbox "Show FPS" (the installed PWA has no address bar). Not saved.

**Measured** (native Mac M5, 1280×800, full town, noon, clock paused, player camera; same probe
for both tiers; frame times on a Mac say little about a phone, draw calls and triangles carry over).
Session B's indoor hiding (`indoor_visibility.gd`) was already in the checkout for both runs,
so indoor views are lower than the plan's baseline for both tiers.

| view | High draws / triangles | Low draws / triangles |
| --- | ---: | ---: |
| street outside the supermarket (spawn) | 1,392 / 1.81 M | **585 / 0.71 M** |
| same spot, looking back over the zoo and park | 5,841 / 3.31 M | 1,209 / 0.80 M |
| home guest suite, facing the window | 297 / 0.16 M | 123 / 0.07 M |
| home guest suite, facing the house | 5,169 / 3.61 M | 1,947 / 0.91 M |
| supermarket interior | 889 / 0.58 M | 570 / 0.43 M |

Before session B's hiding landed (same day, same probe, High): street 1,509, looking back 6,065,
park overview from the benchmark camera 4,290 draws; a first Low (160 m, every range × 0.6) gave
950, 1,375 and 1,764. A sweep of view distance (160/130/110 m) × range share (0.6/0.45/0.35) chose
130 m and 0.45: 0.35 hid props 21 m away. **Not measured:** an iPhone (the user can now read
`?perf=1`), and fill-rate effect of the lower web 3D scale. Rendered views were inspected in the
[verification record](../FINAL_VERIFICATION.md#graphics-tiers-low-default-high-kept--14-november-2026).

## GPU memory on the web — 14 November 2026

User report (14 Nov 2026): on a phone the browser stopped the game with "WebGL context lost,
please reload the page". The user chose **reduce + recover**: lower what fills GPU memory on the
web, and come back to the same spot when it happens anyway (README "Web app (PWA)",
`scripts/core/web_resume.gd`).

**Measured** natively (M5, compatibility renderer, the same GLES3 driver as WebGL 2), full town,
Low, 1280×800, with a scratch probe reading `RenderingServer.get_rendering_info()` and every
mesh surface's byte size (`RenderingServer.mesh_get_surface()`):

| what | MB |
| --- | ---: |
| video memory, empty scene → full town | 14 → **392** |
| textures | 102 (font glyph atlases 65, the 4 icon/tile SubViewports ≈ 9, material textures ≈ 7) |
| buffers | 290 (meshes 224: plush characters 116, clay zoo animals 50, buildings and the rest 54) |

Shadow atlas size and the 3D scale barely show in these numbers: Low has no sun shadows, no other
light casts shadows, and render targets are small (3D scale 0.5 saved 6 MB at 1280×800).
Texture compression does not matter: the only imported textures are 21 small UI images.

**Changed:** each font size + outline pair a Label3D uses gets its own glyph atlas (0.5–2 MB);
the town's 765 labels used 87 pairs. On the web, `render_culling.gd` `share_label_sizes()` moves
each label up to the next of 24/32/48/64/96/128 (pixel size scaled so the text keeps its size in
the world, outline rounded to 2) and frees the atlases no label uses any more:
**87 → 34 pairs, glyph atlases 65 → 43 MB, textures 102 → 84 MB, video memory 392 → 373 MB**
(the probe forced the web-only step natively). Desktop builds are unchanged. The readout
(`?perf=1`, F3) now shows "GPU … MB" so a phone can be read directly.

**Changed 17 Nov 2026: shared meshes.** Same probe kind, full town, Low, 1280×800, first launch
(empty sculpt cache), measured in a scratch copy with the committed `render_culling.gd` (another
session's uncommitted batching/MSAA work was in the shared checkout);
`evidence/gpu-mesh-sharing-20261117/measure.gd`:

| | before | after |
| --- | ---: | ---: |
| video memory | 375.2 MB | **323.6 MB** |
| buffers | 279.5 MB | 227.9 MB |
| mesh bytes (each mesh once) | 205.2 MB in 13,264 meshes | **153.6 MB** in 9,945 |
| plush characters | 116.7 MB in 1,284 | 84.5 MB in 781 (87.0 in 800 in an earlier run) |
| buildings and the rest | 61.3 MB | 41.9 MB |
| byte-identical copies | 76.3 MB (plush 46.7, rest 29.4) | 24.6 MB (plush 14.6, rest 10.0) |
| Main ready (first launch) | 10.25 s | 10.12 s (no change; noise) |

- **Plush characters and costumes** (`sculpt_cache.gd`, header): characters with the same sculpt
  key, and costumes with the same costume key, now get the same mesh and material resources (the
  first one built or loaded) instead of a fresh copy each. 40 plush characters use 15–16 torso
  meshes (five cats, five beagles, four lions, three bears ... share one each). Also on with
  `VT_SCULPT_CACHE=0` (checks); `VT_MESH_SHARE=0` turns it off. Checked before sharing: nothing
  edits a built character's meshes or materials in place (`plush_life.gd` blinks by node transform,
  costumes hide parts by `visible` and `_reshape()` into new meshes, BonBon's aura is a node
  overlay; color points are set during the build only); script arrays and dictionaries are copied
  per character. An entry is dropped once no character (costume) using it is left, so lineup
  suspects with random shirts and outfits tried on do not pile up.
- **Baked buildings** (`tools/mesh_share.gd`, called in `bake_unit.gd save()` after the material
  palette): exact copies inside one baked scene (same surface bytes or primitive sizes, same
  material objects) point at one mesh. Re-baked as a round trip (no steps;
  `compare_scenes.gd` 0 differences each): mystery, restaurants, furniture, police, bakery, airport,
  school, home (2,816 meshes merged; `mystery.scn` 8.7 → 1.9 MB on disk). Other units and the base
  share theirs at their next bake. Only `render_culling.gd` edits baked meshes at runtime (sphere and
  cylinder segments, already per shared mesh by its largest use); `warehouse.gd`, `ground_cut.gd`
  and `supermarket_products.gd` edit meshes before assigning them. Side effect: more same-mesh
  pieces per cell, so the static batches grew (16,935 → 17,239 pieces merged, 3,758 → 3,817 batches).

**Not changed, measured for later** (in order of size):
- Plush characters, 85 MB after sharing: 15 MB are still byte-identical copies under different
  keys (a shirt on a sheep teacher and a sheep salesperson whose other variables differ, seated
  mahjong players' torsos). A web-only lower sculpt resolution would cut the most.
- 10 MB of byte-identical static copies remain: the base world (garden fountains, map facades,
  vehicles, statue; about 3.5 MB) and the units not re-baked (each about 0.1–0.7 MB; library left
  alone while another session baked it). Copies across different scene files are not shared.
  **Re-baked 18 Nov 2026** (no steps pending; `compare_scenes.gd` 0 differences each): bank, barn,
  chapel, clothing, electronics, hospital, playground, sports, supermarket, warehouse; 648 meshes
  merged, scene files 5.57 → 4.65 MB (chapel 880 → 462 KB, sports 957 → 711 KB). Same probe, full
  town, Low, 1280×800, one run each: building and other static meshes 39.8 MB in 8,628 → **36.8 MB
  in 7,980**, their byte-identical copies 6.1 → 3.1 MB (hospital 0.6 MB is the largest left). Total
  video memory 339.1 → 339.6 MB: plush characters measured 84.5 → 88.2 MB in the second run
  (first-launch sharing varies between runs, see above), which hides the 3 MB saved. That bake also
  fixed `tools/bake_unit.gd` `keep_signs()`: it now drops `sign_pixel_base`/`sign_outline_base`
  (added at load since 17 Nov) and saves the authored pixel/outline size; `base.scn` still holds 26
  such metas from an earlier bake, harmless (rewritten at load), gone at its next bake.
- Clay zoo animals, 50 MB (60k–300k triangles each).
- The whole town is in memory at once; loading only nearby buildings on phones would be the big
  step. Measured and proposed 17 Nov 2026; the user chose the label fix, then option A (built
  17 Nov, not yet measured on the web or a phone):
  [proposal and what was built](#proposal-load-only-nearby-buildings-on-phones--17-november-2026).
- The sun's shadow map (4096², about 64 MB) exists only on High with shadows; a `.web` override of
  `rendering/lights_and_shadows/directional_shadow/size` would shrink it if phones pick High.

## Proposal: load only nearby buildings on phones — 17 November 2026

> **Decision (user, 17 Nov 2026): "Label fix, then A".** Stage 0 and option A are approved and
> built (stage 1 in part, stage 2 skipped); B and C stay unapproved options. What was built and
> checked: [Built — 17 November 2026](#built--17-november-2026) below; the rest of this section is
> the proposal as written. Measurements, probe and limits:
> [evidence/nearby-loading-20261117](../../evidence/nearby-loading-20261117/README.md). Native M5
> only (the web was not measured); four other sessions were editing batching, plush mesh sharing,
> clay animals and library signs while it ran, so per-unit numbers are ±30 %.

**What a unit costs.** With the whole town loaded at once the probe read 334 MB of video memory
(373 MB on 14 Nov; sibling work has trimmed it since). The 19 building units
(`data/buildings.json`) hold only **≈ 157 MB** of it (buffers 150 + restaurant posters 7); the base
world (terrain, roads, park, clay zoo animals, font atlases, the player) holds the rest and stays
whatever is done here. Restaurants alone is 51 MB (9 plush staff), then hospital 15, supermarket 12,
airport, warehouse, school, home, police, mystery and library 6–9 each, the other nine 0.4–4.5.
**Plush characters are ≈ 93 MB of the 157** (32 plushes; an upper bound, shared meshes counted
in full). Load time is small (`load()` 9–125 ms, `instantiate()` 1–23 ms); the freeze is the
`add_unit()` hook-up: 34–317 ms over 2–9 frames natively, **worst single frame 100–270 ms** for
any unit with a plush or many nodes.

**What a radius would hold** (`radius_table.txt`; a unit is near when any of its part boxes is):

| loading radius | units held (grid mean) | MB held: mean / 90th pct / max | at entrances |
| --- | ---: | --- | --- |
| 90 m | 3.6 | 34 / 65 / 77 | |
| 130 m (Low's view) | 6.0 | 53 / 82 / 120 | 24 (bank) – 84 (supermarket) |
| 160 m | 7.9 | 68 / 112 / 135 | 31 (mystery) – 104 (chapel) |
| all (today) | 19 | 157 | 157 |

A 150 m load radius (Low's 130 m plus 20 m to hide the arrival in fog) would hold about **60 MB
instead of 157 MB at a typical spot: ≈ 95 MB less, 334 → ≈ 240 MB**, but only ≈ 25–50 MB less on the
west side (supermarket, clothing, chapel, police are within 160 m of the restaurants). High's
longer view would need all of them, so this is a Low-on-web feature.

**Found on the way, bigger than this proposal (P1, verify on a phone first).** Each
`Main.add_unit()` calls `apply_world_language()`; `sign_language.gd apply()` sets every sign in the
town back to its own `sign_font_size`, undoing `share_label_sizes()`, which on the web is re-run
only for the new unit. In the probe (whole town re-shared after each unit) the default font ended
with 170 glyph caches and **303 MB of atlases** against 37.5 MB when the town loads at once.
Staged loading (every new profile's tutorial) and every language change in Settings take this
path. Also suspected, not seen: labels shared once keep their divided `pixel_size` after the reset,
so signs may draw smaller. Read the GPU line of `?perf=1` on a phone after the tutorial's buildings
load; any nearby loading would call `add_unit()` again and again, so this comes first whatever is
chosen.

### What assumes every building exists

Absent units already work at start (dev focus: `ModularTown.building()` returns null, the picker
shows "Building not loaded", `Main.when_unit_loaded()` delays minigame sessions); late units work
(staged loading). **Nothing can remove a unit** — there is no inverse of `add_unit()`, and the probe
showed freeing a unit's nodes and batches returns only 0.6–28 MB of its 6–51 MB (mesh holders below).

| system | today | loading late (A) | also freeing (B) |
| --- | --- | --- | --- |
| Minimap (`town_minimap.gd`) | `rebuild()` reads meshes and `ModularTown.building(…, 1)` once all units are in | needs every unit's footprint without the unit: save outlines/labels in `buildings.json` (or a baked map file) once | same; keep the stored outlines |
| Minigames, NPC hosts, Board | sessions find their NPC once via `when_unit_loaded()`; `Board.session()` null = absent | works; picker "Play" for an absent game must load the unit, then place the player | sessions must drop and re-find their host; never free a unit while its game runs (`Board.blocker()`) |
| Quests: tutorial, warehouse copy (built 300 m above the real warehouse), flight, mystery, detective, grammar | bind through `ModularTown.building()` / `when_unit_loaded()` | tutorial keeps `home` + `supermarket` first (as now) | pin their unit while running |
| Doors (`Main.doors`, interactables), seats, word areas, solid figures, lamps, sounds, vehicles list | rebuilt or appended per unit in `add_unit()` (several are whole-town rescans) | works; make the rescans per part to cut the hitch | each needs a remove path; area words keep their keys (counts per area must not drop) |
| Vehicles (Subi in the home garage, airport plane and tower helicopter, hospital helicopter) and road corridors | children of their unit | a vehicle appears with its unit | the driven vehicle must not be freed: pin its unit or move it to the base while driven; unloaded buildings have no collision, so the radius must stay ahead of top speed (cars up to 45 m/s) |
| Static batches | units loaded at start merge into the town-wide `StaticRenderBatches`; late ones get `Unit_<key>` | unchanged | every unit must be batched in its own `Unit_<key>` (no unit pieces in the town-wide batches) |
| Indoor visibility | links objects to batches; `unit_added` adds a unit | unchanged | needs `unit_removed`; its `_pieces` index keeps mesh references |
| Mesh holders | `sculpt_cache.gd` `_built` / `_shared`, render trim lists, `ResourceLoader` cache | — | must let go, or freeing saves little (measured) |
| Base links into units (`pending_node_refs`), cross-unit refs (posters' viewport textures) | resolved when a unit arrives | unchanged | must return to pending on removal |
| Saves (`player_place.gd`), web resume (`web_resume.gd`) | position + entrance; restore falls back to the supermarket when the entrance's unit is absent | load the units near the saved spot / resume note **before** `town_ready` (`initial_units`) | same |
| Warm-up (`app.gd _warm_up`) | compiles shaders for what is loaded | a unit arriving later compiles its new materials on first draw (a web stall); arrive in fog | same |

### Options

- **A. Load nearby, never free (grow only).** Start with the units near the player's spot (saved
  place, resume note, or the tutorial's two), then add others nearest first when they come within
  150 m (plus a speed look-ahead while driving or flying), at quiet moments. Reuses `add_unit()`,
  `initial_units` and `when_unit_loaded()`. Saves the ≈ 95 MB only until the player has walked the
  town; a long session ends where it is today. Also a faster first load. **Risk low; effort small**
  (scheduler, stored map outlines, picker "load then go", restore/resume order).
- **B. Full streaming (load within 150 m, free beyond 200 m).** A on top, plus `remove_unit()` and a
  remove path in every system above, per-unit batching for all units, releasing the mesh holders,
  pins (tutorial, running game, driven vehicle, the unit the player is in). Holds ≈ 60 MB of 157
  at a typical spot all session: **≈ 334 → 240 MB, ≈ 290 MB at the worst spots**. **Risk high**
  (stale references across ~15 systems, NPCs and doors resetting when a unit returns, a freeze each
  time a unit comes back); **effort large**.
- **C. Keep every building, free far plush meshes.** All nodes, collision, NPC hosts and sessions
  stay; a plush beyond ~60 m drops its sculpted meshes and gets them back from the sculpt cache
  when it nears (Low already hides plushes beyond 20 m). Targets the ≈ 93 MB that plushes are (more
  than half of the units' share) with no system changes. Coming back costs about one 100 ms native
  frame per plush (the single-plush units' worst frames), so it must happen well before 20 m.
  Its value depends on the mesh-sharing session, which may already shrink plush memory a lot.
  **Risk medium (hitches, costumes, sculpt cache); effort medium.**

**Recommendation:** stage 0 (the label fix) and a phone reading first, then **A**; then, only if
the phone still reads near its limit after the mesh-sharing and lighter-clay-animal work lands,
**C** before B. B gives the most on paper but freeing measured as nearly useless until a long tail
of holders is fixed, and every system would need an unload path.

### Staged order (whichever option)

0. Signs keep shared sizes after `apply_world_language()` (`sign_language.gd` reads the shared size,
   or `share_label_sizes()` updates `sign_font_size` / `sign_pixel_size`); measure the GPU line on a
   phone before and after the tutorial's buildings load.
1. Spread `add_unit()`: one step per frame (place, plushes as now, doors/seats/word areas per part
   instead of whole-town rescans, batching, language for the new unit only); target no native frame
   over ~50 ms.
2. Minimap outlines and labels stored per unit, so the map is whole with units absent.
3. A (behind a Low-and-web switch, desktop unchanged): spot-based `initial_units` for restore and
   web resume, the distance scheduler replacing `app.gd _load_rest()`, picker "load then go".
4. Measure on the phone (GPU line, slow frames walking and driving across town); decide on C or B.
5. C or B, if still needed.

**Questions for the user:** which option; whether a building may appear in the fog at 130–150 m
(or must already be there); whether doors, carts and NPC positions may reset when a building
comes back (B only). Answered 17 Nov: the label fix, then A (buildings arrive in the fog).

### Built — 17 November 2026

- **Stage 0, signs keep shared label sizes** (`scripts/world/sign_language.gd`). On the web
  (`share_sizes`), `apply()` snaps each translated sign's font size up to the next
  `render_culling.gd` `LABEL_SIZES` step and divides `pixel_size` (and the outline) to keep its size
  in the world, the way `share_label_sizes()` does; `translate_all()` records the label's authored
  pixel and outline sizes. Natively with that path forced and every unit added one by one
  (`results_signs_fixed.json`): **video memory 341 MB instead of 660 MB, font atlases 53 MB instead
  of 303 MB** (textures 117 instead of 430). Library book titles are sized by `library_book.gd`;
  since 18 Nov 2026 it fits them at the authored pixel size and, on the web, draws the fitted size
  at the next `LABEL_SIZES` step with a smaller pixel size (same world size), so the titles share
  the shared atlases too (sample: native 52/58/64, web all 64). Only books with a cover title
  process (to refit after a translation; plain books never do), and the check no longer formats a
  string per book per frame
  ([evidence](../../evidence/ui-perf-polish-20261118/verify.gd), 43/43, glyph memory not measured).
- **Stage 1, in part** (`scripts/core/main.gd` `add_unit()`): the hook-up after a unit is placed
  is spread over four frames (signs, reference layout and vehicles; word areas; seats, solid
  figures, interactables and lamps; batching). Timed before the split (`time_add_unit.gd`):
  placing and readying the unit 33–172 ms (still one frame), batching 9–46 ms, word areas up to
  41 ms, reference layout 20 ms. The per-part rescans and the ~50 ms target are not done, and the
  worst frame after the split was not measured. New `Main.ensure_unit(key)` waits for any unit
  being added, then adds `key` if it is pending.
- **Stage 2 skipped:** the minimap and full map are switched off (`Features.MINIMAP`,
  `Features.FULL_MAP`); store outlines before turning them back on with nearby loading.
- **Stage 3, option A:**
  - `scripts/world/nearby_units.gd`: on for the web (`VT_NEARBY=1` / `0` forces
    it; "with Low graphics" until 23 Nov 2026). Every 0.25 s it adds the nearest pending unit within 150 m (or the camera's far plane + 20 m when flying),
    and with a 3 s look-ahead above 9 m/s; at least 0.5 s between additions; never frees a unit
    (until 26 Nov 2026: [freeing far buildings](#built--26-november-2026-freeing-far-buildings-and-far-plush-meshes)).
  - `data/nearby_units.json`, written by `tools/nearby_units_data.gd` (run it again after a unit's
    footprint changes or a minigame moves): each unit's part boxes in town coordinates and the unit
    each minigame's session lives in.
  - `scripts/core/app.gd`: a profile that finished the tutorial starts with the units within 150 m
    of its web resume note, else its saved place (plus that entrance's unit), plus the dev spawn's
    unit; with neither, the supermarket's. Then the NearbyUnits node replaces `_load_rest()`.
    Replaying the tutorial first builds its units with `ensure_unit()`. New profiles are unchanged
    (the tutorial's staged loading).
  - `scripts/ui/game_launcher.gd`: a game whose building is pending can be played; Play closes the
    picker, builds the unit, then starts the game as before.
  - `scripts/learning/tutorial.gd`: a replay's title cutscene does not wait for far units.
- **Checked (native M5, 17 Nov, each once):**
  [`verify.gd`](../../evidence/nearby-loading-20261117/verify.gd) 19 of 19 (start set at the home
  is home, restaurants, library, barn and mystery; standing at the school adds it; police and
  supermarket stay pending; signs on shared steps with their world size kept after
  `apply_world_language()` and after more units; the picker builds the police station and takes the
  player there; `ensure_unit()` builds the airport); `run_checks.py --only
  tutorial,minigame_launcher,signs` all PASS. Other sessions were editing `render_culling.gd`,
  `sculpt_cache.gd` and `library.gd` at the time.
- **Not verified:** the web build and a phone (GPU line of `?perf=1`, slow frames walking and
  driving across town: stage 4), the full suite, how a building appearing in the fog looks, the
  first-draw shader stall of a late unit on the web. Next: stage 4, then decide on C or B.

### Built — 26 November 2026: freeing far buildings and far plush meshes

After a phone's browser kept killing the page for memory (25 Nov), the user asked for B ("now
free far buildings to fix the memory"), then also C, arrival spread and shader pre-warming.
Evidence and numbers: [far-unit-freeing-20261126](../../evidence/far-unit-freeing-20261126/README.md).

- **B, freeing far buildings** (`nearby_units.gd`, `Main.remove_unit()`, `Main.unit_pin()`,
  `ModularTown.remove_unit()`): with nothing to add, the farthest loaded unit beyond 220 m
  (`FREE_RADIUS`; further while flying) is freed, one per 0.5 s. Never while the tutorial or a
  minigame runs, nor the unit the player drives, sits in or holds something from, nor one whose
  vehicle is near. Remove paths: render batches are per unit on the web (`StaticRenderBatches/
  Unit_<key>`), indoor visibility, seats, word areas (the unit's words stay in the area's word
  list), doors, stamp coins, the reference layout's stand-in pivot, vehicles, the unit's minigame
  sessions (made again by `when_unit_loaded()` when it returns), links from the base into the
  unit (back to `__ref` paths), the sculpt cache's records and input claims of freed sessions.
  A returning unit is its saved scene again (doors closed, carts and NPCs at their places).
  Natively: every unit 370 MB video, none 210 MB, a full cycle 372 MB.
  **Changed 6 Dec 2026** (the phone reloaded the page in the speed test's flight, where the
  reach covers the whole town: [flight-crash-20261206](../../evidence/flight-crash-20261206/NOTES.md)):
  a unit beyond the free reach is freed *before* anything is added (so after a jump the old and
  the new set are not loaded together), and at most 8 units are loaded (`MAX_UNITS`; test
  override `?units=N`, natively `VT_MAX_UNITS`): at the cap a nearer pending unit is added only
  by freeing the farthest loaded one when that is 30 m farther (`SWAP_MARGIN`). Flying, the
  buildings beyond the nearest 8 are absent.
- **C, far plush meshes** (`far_plush_meshes.gd`, `SculptCache.strip()` / `unstrip()`): on the
  web a town plush beyond 80 m from the player and camera gives up its meshes (nodes, scripts,
  collision and costumes stay); within 60 m (plus 1.5 s of the current speed) it gets them back,
  before its 45 m draw range. One strip per 0.25 s, one restore per frame (natively ≤ 19 ms).
  Restaurants area: 20 plushes, 46 MB of video memory.
- **Arrival spread:** `nearby_units.gd prepare()` loads a unit's scene in one frame and instances
  it in the next while it is 150–190 m away; `add_unit()` takes the prepared instance; a frame now
  separates batching from the minigame sessions. Worst arrival frames natively, first arrival:
  restaurants 176 → 122 ms, hospital 349 → 245, home 110 → 69, police 61 → 38. The rest is
  `load()` (no threads on the web) and adding the nodes; the 16–30 ms aim is not reached.
- **Shader pre-warm, tried and dropped:** drawing each material once ahead compiled shaders
  (a second warm-up cost 11–14 ms) but did not shorten the arrival frames and added 150–160 ms
  frames of its own, natively. Not tried on the web.
- **Not verified:** a phone; how a building looks coming back in the fog. The web build's memory
  is in [FINAL_VERIFICATION](../FINAL_VERIFICATION.md#freeing-far-buildings-and-far-plush-meshes--26-november-2026).

## Indoor visibility: hide far, keep near — 14 November 2026

User decision (14 Nov 2026, mobile playability): inside a building, draw only that building, its
yard and the street right outside, so windows still show something real; other buildings and the
far town are hidden until the player steps out, with no visible change at the door.
`scripts/world/indoor_visibility.gd` (one node, created by `main.gd` right after the render trim)
owns it; its header lists the constants.

- **What it hides: whole objects.** An object is a building unit part (`data/buildings.json`;
  the moving `People/*` parts are skipped) or a base-world node of at most 60 m: a top-level
  child of the town, else a child or grandchild found by splitting a bigger one (up to three
  levels; deeper or bigger nodes are never hidden). Animals and vehicles are judged by their
  position (± 8 m), again every check. Static batches (`StaticRenderBatches` and its
  `Unit_<key>` containers, the garden's `RenderBatches`) hold pieces of many objects, so each
  merged original is matched to its batch instance (material, mesh, position) and links its
  object to that batch. Objects whose box reaches the keep box (the player's building plus
  `KEEP_MARGIN` 22 m, XZ) stay, and so does everything linked to them, transitively: a kept
  object never loses a batched piece (a tree its canopy, a bridge its towers, a building a
  wall) and a hidden one leaves none behind. Batches with a piece no object owns are never
  hidden. Only `visible` changes, only on nodes visible at setup (merged originals are never
  shown); collision, word areas, doors and the minimap are unchanged. About 3,400 objects, 50
  movers, 4,050 batches (250 never hidden); measuring them takes about 2.6 s of frames after
  loading (1.5 ms per frame), and nothing hides before that. The slowest single toggle (the
  whole home site) took 0.6 ms; changes are spread over frames (2 ms per frame hiding, 8 ms
  revealing).
- **Fixed the same day (graphics-tiers session's report):** the first version hid batches by
  their own box and covered only a few base roots, so from a free camera the park showed bare
  trunks (canopies hidden, trunks not) and bridges without towers; at the kept area's edge a
  building could likewise have lost a batched wall. The links above replace that.
- **When.** Four times a second: five rays (roof overhead, walls on 3 of 4 sides, as
  `day_night.gd`) and the smallest unit-part box around the player that rises above its head.
  Hiding waits for two indoor checks in a row (after entering). Everything is drawn again within
  4 m of a door that leads outside (doors in `Main.doors`, shower curtains skipped; "outside" =
  a spot beside the door with no roof, found once per door) or when an entrance is in reach:
  a clear ray at 0.6 m (under window sills; glass panes have no collision) that leaves the
  building's box within 8 m, or reaches a roofless spot within 2/4/6 m. Shop entrances are
  doorless openings under a canopy with its own roof collider, so the box exit is what finds
  them: the town comes back about 4–5 m inside the supermarket and library entrances. Driving,
  noclip and buildings outside the unit registry never hide anything.
- **Staged loading.** Part boxes are measured over the first frames (1.5 ms per frame), again
  for a unit added later (`Main.unit_added`), whose batch container is picked up then too.

**Measured** (native Mac M5, 1280×800, full town, player camera, component switched off and on
at the same spot in one run; other mobile sessions' uncommitted edits were in the tree):

| view | Low: off → on (draws / triangles) | High: off → on |
| --- | ---: | ---: |
| street at spawn (reference, not hidden) | 585 / 0.71 M | 1,350 / 1.81 M |
| home guest-suite bedroom (tutorial start), local [-4.4, 0, -9.6] | 2,045 / 1.00 M → **1,389 / 0.30 M** | 7,956 / 4.19 M → **3,696 / 1.39 M** |
| supermarket interior, local [-33, 0, 42] | 521 → 516 / 0.41 M | 796 → 791 / 0.56 M |
| library interior, local [-15, 0, 44] | 392 → 392 / 0.37 M | 1,029 → 957 / 0.93 M |
| *after the whole-object fix (Low only):* bedroom | 2,047 / 1.00 M → **1,465 / 0.43 M** | not measured |
| *after the fix:* supermarket / library | 521 → 504 / 392 → 390 | not measured |

The supermarket and library were already at or below the street figure: their walls face the
town and Low's 130 m view distance cuts the rest. The home bedroom is not (1,389 on Low): what is
left is the home itself, seen from above while the Home roof is lifted. In that view the
mahjong table alone gave about 350 unbatched surfaces and each door frame about 35 (unbatched:
doors); batching them is a follow-up, not part of this pass (done 17 Nov 2026: the "door frame"
surfaces were the moving leaves, see [Low anti-aliasing and indoor batching](#low-anti-aliasing-and-indoor-batching--17-november-2026)). Rendered views (supermarket door
from outside, inside looking out, doorway from inside, the street after stepping out, the bedroom
windows, the library looking out) are described in the
[verification record](../FINAL_VERIFICATION.md#indoor-visibility-hide-far-keep-near--14-november-2026).
**Not measured:** an iPhone; long-shadow loss on High (hidden buildings beyond 22 m stop casting
sun shadows into the yard while the player is inside).

## Low anti-aliasing and indoor batching — 17 November 2026

User report (17 Nov 2026): on an iPhone the 3D looked blocky — unreadable signs, broken edges on
road lines, cars and buildings. Besides the 3D-resolution floor (`LOW_WEB_MIN_LINES`, Graphics
tiers above), three changes were looked at, in `render_culling.gd` and `mahjong_view.gd`.

- **Anti-aliasing on Low:** `apply_graphics()` sets `viewport.msaa_3d = LOW_MSAA` (2x) on Low
  instead of off; screen-space AA and TAA stay off, High keeps the project values. One constant:
  set it to `Viewport.MSAA_DISABLED` if a phone struggles.
- **Anisotropic filtering: not enabled, on purpose.** A scan of every saved town scene
  (`docs/evidence/render-batching-20261117/texture_scan.gd`) found 33,968 of about 34,100 mesh
  surfaces plain-coloured StandardMaterial3D: road markings ("mark" 167, "stripe" 77, "line" 388),
  floor lines, arrows and sign boards are all geometry, and sign text is Label3D. The only
  textures are the ground shaders' 256² noise grain (grass, road, paving, sand, hospital floor),
  ±9 % brightness that the road shader already fades out beyond 8–45 m, and 25 small
  StandardMaterial3D textures. Anisotropic filtering would not change the smear the user saw
  (geometry edges, now handled by MSAA and the resolution floor) and adds texture fetches on the
  ground, which fills most of a phone's screen.
- **Door leaves:** the "about 35 per door frame" in the indoor-visibility view were the moving
  leaves (slab, panels, mouldings, hinge barrels, handles, under the node in `Main.doors`); the
  fixed frames were already in the static batches. `merge_door_leaves()` (after `_batch()` in
  `build()`, and for each unit in `add_parts()`) merges each door's own plain meshes into one
  mesh per material and vertex format, one "Merged leaf" child per shadow/range/layers setting,
  so it still swings or slides with the door. Originals are hidden and tagged `render_batched`
  (badge, minimap and interaction still read them). Curtains, doors that process, nested doors,
  anything processing, `keep_own_draw` or `word_key` below the door, vehicle/animal/character
  scenes, transparent or shader materials and skinned meshes stay as they are. Full town: 446
  leaf meshes became 52; the home's doors 398 → 11.
- **Mahjong tiles:** the 136 tiles were 3 MeshInstance3D each (about 350 surfaces in view), kept
  out of the batches (`keep_own_draw`: they move). `mahjong_view.gd` now draws all bodies, backs
  and faces with three MultiMeshes (faces: a small shader reading the atlas cell from
  `INSTANCE_CUSTOM`, same albedo/emission as the old per-kind materials); the 136 `Tile<n>` nodes
  still hold the poses and visibility, `_sync()` copies them after a layout and every frame while
  tiles slide (processing only then).

**Measured** natively (M5, Compatibility, full town, Low, noon, 1560×720 ≈ an iPhone's 3D size
with the 720-line floor; `docs/evidence/render-batching-20261117/probe.gd`, 30 frames per view).
Video memory is compared only within one run: other sessions changed meshes between runs
(buffers 280 → 231 MB) and the nearby-loading session's uncommitted edits were in the tree (they
change only the web start; this native probe loads the whole town).

| view | draws before → after | triangles |
| --- | ---: | ---: |
| street at spawn | 777 → 777 | 0.72 M |
| home guest-suite bedroom (tutorial start) | 615 → 587 | 0.23 M |
| same, facing the house | 1,008 → 941 | 0.36 M |
| front yard with the mahjong table | 2,004 → 1,566 | 1.02 M |
| mahjong table close-up (free camera) | 1,119 → 635 (re-taken from overhead: 105) | — |

| street, Low | video memory | of which textures |
| --- | ---: | ---: |
| MSAA off | 328.0 MB | 97.0 MB |
| **2x (now)** | **345.2 MB (+17.2)** | 114.1 MB |
| 4x | 362.3 MB (+34.3) | 131.3 MB |

MSAA adds no draw calls. Rendered views inspected: the street with MSAA off and 2x (the parking
line and car outline lose their stair steps), the bedroom both ways, a home door closed, swinging
and open (leaf, panels, hinges and handle move together), the mahjong table from above (walls,
standing hands and discards with the right faces).

**Found 17 Nov, fixed 18 Nov 2026: the indoor fill probe's reflection atlas (257 MB).** Walking
indoors anywhere raised texture memory by 257 MB and it stayed there for the rest of the session.
Confirmed cause: the one ReflectionProbe ("Indoor fill", `day_night.gd`, ambient colour only).
The first time a probe is shown the Compatibility renderer allocates the whole reflection atlas,
and Godot's defaults are 64 slots of 256 px cube maps (colour and radiance, with mipmaps), although
this probe captures nothing (cull mask 0, intensity 0). **Changed:** `project.godot`
`rendering/reflections/reflection_atlas/reflection_size=16` and `reflection_count=1` (all
platforms and tiers; the probe, its fitted box and its colours are untouched). A second
ReflectionProbe would need `reflection_count` raised; one that shows real reflections would need
a larger `reflection_size`. (30 Nov 2026: raised to 2 for the second indoor fill probe, two 16 px
slots; see "Indoor fill follows the building's floor plan".)

Measured natively (M5, Compatibility, full town, Low, noon, 1560×720, one run per column, the
probe held back and then released in the same run;
`docs/evidence/indoor-fill-memory-20261118/measure.gd`). Buffers were 229.3 MB throughout.

| view, Low | video memory before → after | textures before → after |
| --- | ---: | ---: |
| street at spawn | 343.5 → 343.5 MB | 114.1 → 114.1 MB |
| home bedroom, probe held back | 343.5 → 343.5 MB | 114.1 → 114.1 MB |
| home bedroom, probe on | 600.6 → **343.5 MB** | 371.3 → **114.2 MB** |
| street again, after being indoors | 600.6 → 343.5 MB | 371.3 → 114.2 MB |
| supermarket, 21:00 | 600.6 → 343.5 MB | 371.3 → 114.2 MB |

Rendered views at 21:00 before and after, in the same folder (`before-*.png`, `after-*.png`): the
home bedroom (the two files are byte-identical), the supermarket aisle and the supermarket door
looking out at the night street (same lighting; the files differ only by moving characters).
`day_night` check: 65 checks, 0 failures (headless, one run). Not measured on a phone or in a
browser: WebGL 2 uses the same GLES3 code path, so the saving should carry over, but the
`?perf=1` "GPU … MB" readout on the iPhone has not been read since.

**Not measured:** an iPhone (`?perf=1`); fill-rate cost of 2x MSAA on a phone GPU; the mahjong
table during a real game in a graphical run.


## Closed buildings draw their whole inside — 15 December 2026

User report (15 Dec 2026, Alta Cocina screenshot: the waiter vanished across the room): "since it
is an isolated space, we can afford to increase the drawing distance". A closed-door building
loads only while the player is inside it ([closed buildings](../MODULAR_TOWN.md#closed-door-buildings--14-december-2026)),
so `render_culling.gd` `_show_whole_inside()` gives its props, batches and characters no
size-based range when it loads (plush characters lose their 20 m too); `_hand_over()` still caps
them at `shell_range()` (75 m on a phone). Stand-ins, baked shells and pieces with a near range
keep theirs. Checked with [school-ground-up-20261215](../../evidence/school-ground-up-20261215/NOTES.md)
(view from Alta Cocina's far corner); not measured on a phone yet.

## Building shell kept at a distance — 25 November 2026

User report (25 Nov 2026, screenshot of the Home from the street: "the house looks broken when not
rendered properly, and it is a common issue across buildings"). Cause: the render trim's
mid-tier rule gave every 1–3 m piece under `Buildings`, `RelocatedSites`, `Restaurants` and
`Airport` `MID_PROP_RANGE` 70 m, cut to 31.5 m by `RANGE_SHARE`. That rule was meant for indoor
clutter, but it also caught the building's outside: the wall under each window ("Window sill
wall", 2.2 m), the glazing, mullions, deep sills and outside door slabs. Beyond 31.5 m the windows
looked like holes down to the floor.

Fix (`render_culling.gd` `_faces_outdoors()`): before giving a 1–3 m building piece the mid-tier
range, a level ray from its centre along each of the town's four axes looks for open sky (at
least 1.5 m clear, then no roof above where it stops, within 12 m). A piece that sees the outdoors
is building shell and keeps no range (the 130 m view and fog end it, as other building parts).
Rays ignore the body they start in, so a wall piece sees past its own wall; indoor props meet
walls, solid glazing or a ceiling and keep their range. Main waits one physics frame before
`build()` and `add_parts()` so the collision is in the space. Pieces under 1 m (the small rule)
are unchanged.

Full town (`VT_FOCUS=all`, Mac M5): 693 pieces kept, the rays cost 146 ms once at load (on the web
each unit pays its share as it loads). Yard props under building roots that see the sky (pool
loungers, planters by the door) are now kept too, as outdoor props of the base world are. Views (Home only
loaded, four sides at street distance, noon): `docs/evidence/building-ranges-20261125/`
(`capture.gd`; `before-home.png`, `after-home.png`): the walls under the windows are back. The
full-town run printed the counts above but stalled while taking views (the window stopped
drawing), so other buildings were not looked at. **Not measured:** draw calls and frame time;
a phone; a web build.

## Late buildings: sculpt cache and material warm-up — 25 November 2026

Improvement plan PERF-03 and PERF-06. Probe, every run and its conditions:
[evidence/web-start-20261125](../../evidence/web-start-20261125/README.md).

- **Sculpt cache on the web (PERF-03).** `sculpt_cache.gd` keys on the source of the
  character's scripts. Exported builds pack scripts without their source, so the web never
  cached: each launch and each late building sculpted every plush again.
  - Every export now writes the script hashes into the pack
    (`addons/web_export/sculpt_hashes.gd` → `res://sculpt_hashes.json`).
  - The entries go to IndexedDB through `user://` (only where `OS.is_userfs_persistent()`).
  - Web, warm browser, cache off → warm (worst frame in brackets): restaurants
    2,689 (682) → 921 (260) ms, police 916 (440) → 217 (63) ms, hospital 1,511 (359) → 532 (162) ms,
    school 643 (331) → 389 (159) ms.
  - Town with the home only: 4.5 → 3.9 s.
  - Cost: about 39 MB of browser storage for the home and 4 units, about 74 MB for the whole
    town.
- **Material warm-up (PERF-06).** `scripts/world/unit_warmup.gd`, connected in `app.gd`. A unit
  added after the town is ready has each new material and vertex-layout pairing drawn once, 4 per
  frame, with its own mesh shrunk below a pixel in front of the camera. Its first draw then
  compiles nothing new.
  - Since the merge with far-unit freeing (26 Nov 2026), `Main.unit_removed` calls `forget()`.
    A freed unit may take the last user of a shader with it, so a returning unit is warmed again.
    Since 9 Dec 2026, the warm-up keeps a texture-free copy of each warmed material (a "keeper").
    `forget()` now drops only signatures without a keeper, so a returning unit links no shaders
    again. The web warms 1 material per frame
    ([arrival without readbacks](#building-arrival-without-gpu-readbacks--9-december-2026)).
  - Native first-sight stall: restaurants 285 → 180 ms, hospital 270 → 165 ms (second sight
    5–17 ms).
  - Web: the warm-up frames took the compiling on a cold browser (restaurants up to 886 ms in
    one frame).
  - A cold-web before/after could not be repeated on this Mac: macOS keeps Chrome's Metal
    shader cache across profiles.
- **Still open (follow-up):** about 140–150 ms natively on the first arrival at a newly added
  building is not drawing. It stays with the whole unit hidden. It is CPU work not yet traced
  (word areas, interactables, room lookup and the HUD's first text are candidates).
  Not measured on a phone.

## Page memory: what fills it — 1 December 2026

Measured, then trims 1–3 built the same day (the user left the choice to the session). Details,
numbers and scripts: [page-memory-20261201](../../evidence/page-memory-20261201/README.md).

- **Web build, town at the home:** 412 MB of WebAssembly memory (the high-water mark; it never
  shrinks), 167–194 MB of JS heap (holds the in-memory file system: `index.pck` 49 MB and all of
  `user://`), 253 MB of WebGL. Desktop Chrome on an M5, not a phone.
- **Godot's own memory (native, 9 units, 47k nodes, 511 MB):** nodes ≈ 136 MB (MeshInstance3D
  ≈ 2.9 KB each; Area3D with its shape 14 KB each, 2,681 of them = 36 MB), font glyph caches
  63 MB (CPU images), collision ≈ 20 MB (the physics copy is 3.7 × the faces), script data ≈ 8 MB
  serialized. Meshes keep no CPU copy.

**Built (1 Dec 2026)**, measured before and after natively and on the web walk's first stops:

1. **Far plush mesh files no longer pile up** (`sculpt_cache.gd` `_drop_files()`): a file is
   deleted once its mesh is gone from memory and no stripped plush loads it back. Before, every
   unit freed and loaded again (and every rebuilt plush) saved new files and kept the old: 2,203
   files and 182 MB after one native walk. Now 400 files and 31 MB at the end, 269–681 on the
   way. On the web the files go to `/tmp/far_meshes/` (in memory, outside `user://`), so they are
   never copied to IndexedDB or restored into the page at the next start; the old
   `user://far_meshes/` is emptied at the first strip. Web: `user://` 29 → 38.6 MB at the first
   stop (68.5 before), far meshes 22.7 MB in `/tmp`.
2. **Web sounds that are not kept** (`sound.gd`, "Web memory"): Godot 4.7 never frees a Web Audio
   sample once played (nothing calls `unregister_stream_as_sample`), so dropping a stream frees
   nothing. Spoken words and the minigames' music now play as streams on the web (nothing
   decoded and kept), and only the last 8 voice clips stay loaded. The town, loading and record
   player tracks stay samples: they play while buildings load, and a long frame would make a
   stream stutter. Saves up to 42 MB of music (six game tracks) and ~70 KB per word said.
3. **Hidden static-batch originals freed on the web** (`indoor_visibility.gd` `_free_measured()`,
   `render_culling.gd` `freeable()`): once an object is measured, its batched originals that are
   childless and under no word are freed; their parent keeps the batch link, box and batch entry,
   so re-measuring and `show_batched()` still work. 4,021 freed at the home (≈ 10.6 MB static
   memory); kept: 2,823 door-leaf and garden originals, 2,460 under words (word pictures and
   poster close-ups copy them), 667 in no measured object. `VT_FREE_BATCHED=1` forces it natively.

Also fixed: the web build's start-up script error ("Failed to load script main.gd":
`palette_snap.gd` preloaded `res://tools/material_palette.gd`, which the Web preset leaves out; it
now loads it only when a bake runs).

**Open trims** (expected saving, ranked; [details](../../evidence/page-memory-20261201/README.md#ranked-trims)):
smaller glyph caches 20–40 MB; cap the web sculpt cache 30–70 (skipped for now: it costs PERF-03's
faster arrivals); fewer Area3Ds 20–30; a lower start peak ≈ 40; free the door-leaf and garden
originals too (≈ 8); then the pack, collision, script data and a custom export template (≈ 10–20
each). The ☾ on the school's labels is missing from the Chinese subset font
(`tools/build_cjk_font.py`): an empty box on the web.

## Flight draw calls — 1 December 2026

A breakdown of the flight views ([evidence](../../evidence/flight-draws-20261201/README.md)).
The plane was held at 40 m and 100 m, and each category was hidden in turn
(`RenderingServer.get_rendering_info`).

**Where the draws came from:**
- **Vehicles:** 44% at 40 m and 33% at 100 m. Vehicles are never batched, and a bus or truck is
  300+ meshes.
- **From 100 m:** word props and labels inside buildings drawn under the roofs (32%), and
  building shells (18%).
- **Other groups:** trees, mostly the public garden (16% at 40 m), and the base town (13%).
- **Local lights:** cost nothing.

Two cuts, both in `render_culling.gd`:

- **Vehicle part merge** (`merge_vehicle_parts()`, from `build()` and `add_parts()`):
  - **Merged:** each road vehicle's fixed parts become one mesh per material under the vehicle
    ("Merged body"), with the door-leaf code (`_merge_leaf()`, now with a skip test and a name).
    Each wheel (word_key "wheel", turned by `road_vehicle_physics.gd`) and each vehicle door
    (`vehicle_door.gd`) gets its own merged mesh under it.
  - **Kept as they were:**
    - headlamps (`vehicle_headlights.gd` `LAMP_NAME`, whose materials it swaps);
    - emissive parts (the beacons `emergency_lights.gd` flashes);
    - glass;
    - other word props;
    - meshes the door partition switched off;
    - aircraft and two-wheelers (rotors, propeller, control surfaces, lean, fork).
  - **Result:** 2,657 meshes became 183. Close-ups look the same, merged or not.
- **Covered interiors** (`tag_covered_interiors()`, 10 physics frames after batching):
  - **Tagged:** in each building unit, labels and word props with collision above them (an up ray)
    move from layer 1 to `FLIGHT_HIDDEN_LAYER` (layer 19; the fitting booth uses 20), and so does
    a static batch made only of such pieces.
  - **Not tested as a whole:** a word object over 10 m (a whole building) or an uncovered word
    room. The objects inside them are tested instead.
  - **When they are hidden:** `vehicle_controls.gd` `update_flight_view()` takes the layer out of
    the camera's cull mask while the aircraft is `INTERIOR_HIDE_HEIGHT` (60 m) or more above the
    town, and puts it back below `INTERIOR_SHOW_HEIGHT` (50 m) or out of the aircraft.
  - **Cameras copying the cull mask:** minigame cameras that copy the player camera's cull mask
    run on foot, when the layer is in.

**Measured** (desktop probe, M5, other Godot runs alongside):
- **Flight:** 40 m 4,687 → 3,650 draws (−22%), 100 m 4,279 → 2,702 (−37%).
- **Pinned breakdown views:** 2,919 → 2,109 and 5,104 → 3,277.
- **Video memory:** 380 MB, against 372 MB on 25 Nov; the vehicle share of that was not separated.
- **Not measured:** a phone or the web build.

**Still large in flight:**
- **Interior word props in static batches shared with untagged pieces:** the hospital alone is
  588 draws at 100 m. Giving them their own batches would add draws on foot.
- **Building shells:** about 850 at 100 m.
- **The public garden:** about 480 at 40 m.
- **The bus, school bus and truck:** still about 100 each (wheels and glass).

## Phone lag rounds — 5-6 December 2026

Measured on the user's iPhone with test builds of the speed test (red TEST banner, at
boomingpodcast.com/test/, /test-ground/ and /test-flight/; the root stayed the real game). Rounds,
numbers and method: [phone-lag-rounds-20261205](../../evidence/phone-lag-rounds-20261205/NOTES.md);
the flight crash: [flight-crash-20261206](../../evidence/flight-crash-20261206/NOTES.md).

- **Unit leftovers merged** (`render_culling.gd`): each building unit's leftover pieces
  (singletons and repeated pieces up to 600 vertices), door leaves, vehicles and the Home roof
  merge into one mesh per part, cell, shadow mode and rounded range; plain materials that differ
  only in colour share one material with the colour in the vertex colours (`_tint()`). Native
  draws: street 1023 -> 767, mahjong yard 1114 -> 832.
- **Plush detail levels** (`sculpt_cache.gd` `_add_lods()`, cache FORMAT "5"): plush meshes of
  2000+ triangles keep one simplified level (the first with at most 15 % of the triangles,
  `LOD_SHARES`); all levels cost +39 MB GPU, one costs ~5 MB. Street 0.51 -> 0.26 M triangles.
  `?lod=0` (natively `VT_MESH_LOD=0`) turns them off for tests.
- **Phone 3D resolution x0.5** (`render_culling.gd` `WEB_MIN_LINES` 720 -> 590).
- **Direct drawing** (`tools/deploy_web.py` `draw_direct()`): Emscripten drew every frame into a
  hidden framebuffer (with preserveDrawingBuffer) and copied it to the canvas, reading GL state
  back first; removing the line that forces it: Chrome main thread busy ~21 % instead of ~58 %,
  GPU -27 MB, worst frames roughly a third shorter.
- **At most 8 building units on phones** (flight crash fix; see the
  [nearby-units change](#built--26-november-2026-freeing-far-buildings-and-far-plush-meshes)).
- Speed test (`perf_tour.gd`): `?diag=1` interleaves normal / full mesh detail / 3D x0.61 at the
  street, mahjong yard and zoo; `?part=ground|flight` runs half the tour; a step counter and a
  memory trail (`PERF TOUR MEM`, peak GPU/page memory).

Phone, round 6 (before direct drawing), p50 ms: street 18, bedroom 22, mahjong yard 27, zoo 24;
flight 17 at 40 m and 100 m after the unit cap. Once the phone is warm every view drifts to
25-31 ms. Open: the mahjong yard's cost (not draws, triangles or resolution), page memory that
grows with unit swapping in flight, missing far buildings from the air.

## Building arrival without GPU readbacks — 9 December 2026

User request (9 Dec 2026): remove as much lag as possible. Before and after numbers, profiles and
views: [lag-fixes-20261209](../../evidence/lag-fixes-20261209/NOTES.md).

- **No GPU readbacks when a unit arrives.**
  - On the web, `surface_get_arrays` / `get_mesh_arrays` waits synchronously for the GPU
    (`glGetBufferSubData`).
  - `render_culling.gd` `surface_arrays()` caches the arrays:
    - primitive meshes are keyed by their settings;
    - other meshes are kept per mesh, held weakly.
  - `nearby_units.gd` `_prefetch()` reads the arrays of the meshes a prepared unit will merge
    (`meshes_to_prefetch()`). It spends at most 3 ms per frame, while the player is still
    40 m away.
  - The cache is emptied after the startup build and after each `add_parts`. Meshes another
    prepared unit still needs are kept.
  - `house_characters.gd` reads vertices through the same cache.
- **The leftover merge copies whole arrays** (`_collect_leaf`). Vertices go through
  `pose * array`, and normals through the rotation when there is no shear. The tint colour is
  filled in one step, and the indices are written into an array resized in advance. Mirrored
  poses still flip the winding.
- **Shaders survive unit freeing** (`unit_warmup.gd` `_keep()`):
  - Each warmed material keeps a copy with a shared 1×1 white texture; a ShaderMaterial keeps
    its Shader.
  - A returning unit therefore does not link its shaders again, and its pictures are still
    freed.
  - The web warms 1 material per frame instead of 4.

Results:

- Native arrival, worst frame: restaurants 204 → 139 ms, hospital 261 → 169 ms. When they return:
  169 → 95 ms and 195 → 118 ms.
- Desktop Chrome, speed tour ground half, three runs each:
  - worst frame 400–417 → 184–199 ms;
  - frames over 250 ms 2 → 0;
  - same memory, draws and views.

Not yet measured on a phone. Still open:

- the shader link on the first sight of a new view (up to ~150 ms on the web);
- the scene load in `prepare()`;
- a few readbacks in plush character code (candidates listed in the notes).


## Shared finishes and the shader catalogue — 9 December 2026

User request (9 Dec 2026): "do 2, 4" (prepare every shader on the loading screen; one shared
material for most of the town). Census, numbers and views:
[shader-prep-20261209](../../evidence/shader-prep-20261209/NOTES.md).

- **Shared finishes in static batches** (`render_culling.gd` `_batch_tint()`):
  - A piece whose material `_tint()` can share joins a batch of the finish material.
  - Its colour goes in the MultiMesh instance colour, so one mesh in many colours is one draw.
  - Meshes with their own vertex colours are left out unless their material read them as sRGB.
  - Off with `VT_TINT_BATCHES=0` / `?skip=tint`.
  - Desktop draws 10–14% fewer in every probe view (street 995 → 897, flight 40 m 3,686 →
    3,258), with the same views.
- **Shader catalogue** (`tools/shader_catalog.gd` → `data/shader_catalog.res`):
  - One stand-in per shader variant used anywhere in the whole town (106 of 111; ShaderMaterials
    with an embedded shader are left out).
  - `unit_warmup.gd` `warm_catalog()` draws the ones the start town lacks on the loading screen,
    8 per frame, and keeps them, after `warm_loaded()` (`app.gd` `_warm_up()`).
  - Off with `VT_WARM_CATALOG=0` / `?skip=catalog`.
  - **Make it again after baking a building or changing materials** (command in the tool's
    header). A variant missing from it is compiled on arrival, as before.
  - Cold desktop Chrome, ground tour: shader compiles in the street and zoo views 28 → 0 and
    6 → 0; tour p99 frame 33 → 18 ms; time in frames over 50 ms 683–932 → 601 ms. Loading takes
    about 0.2–1.5 s longer.

Not yet measured on a phone. Still open: 48 compiles in the bedroom and mahjong yard are
lighting variants (more omni lights than the warm-up's indoor room).


## Merged building shells and far stand-ins — 9 December 2026

User request (9 Dec 2026): on phones the clothing and sports stores showed as bare frames from the
road, because each piece hid at its own size-based distance. Design:
[Merged shells and pieces](../MODULAR_TOWN.md#merged-shells-and-pieces--9-december-2026).
Numbers and before/after views:
[building-shells-20261209](../../evidence/building-shells-20261209/NOTES.md).

- **Saved merge** (`tools/shell_bake.gd`, run by `bake_unit.gd`):
  - Each building's outside becomes a few meshes, grouped by material and by at most 8 lights.
  - Static interior pieces are merged per room.
  - Clothing goes from 106 to 28 meshes, hospital 321 → 75, restaurants 213 → 54.
- **One distance for the whole building**:
  - The shell shows to 120 m (75 m on phones).
  - Beyond that a far stand-in block shows, linked by `visibility_parent`.
  - Other pieces hide by `shell_range()`.
- **Results** (native, phone settings):
  - Road views draw 21–47% less (sports at 55 m: 765 → 407); school close-up 1,120 → 766.
  - A few close-ups draw 2–7% more.
  - Arrival changed little; the hospital's first arrival is slower (worst frame 230 → 396 ms).
  - Unit scenes grow 14.8 → 26.1 MB.
- **Bake again** after changing a building, then rebuild the shader catalogue.

Not yet measured on a phone; the bare frame never appeared natively.

**16 Dec 2026 (hospital far view, [notes](../../evidence/hospital-far-20261216/NOTES.md)):** from 15
to 160 m, desktop and phone settings, the hospital's windows neither flicker nor differ. Two shared
P3 findings, hidden by fog today: the stand-in swap (145 world units on desktop, 100 on phones) lies
beyond the camera's far plane (130 / 80), so a stand-in shows only as a thin sliver; and
`shell_bake.gd` `_far_stand_in` averages colour per 2 m column, which stripes and greys the walls
(the hospital canopy becomes a dark slab).

**16 Dec 2026 (school additions, [notes](../../evidence/school-polish-20261216/NOTES.md)):** the
turned library, glass and bus shelter cost about 3 draws per view; they were already in the shared
meshes except the glass (transparent) and the bus stop, a word object the shell bake leaves whole.
`school.gd` `bus_stop_merge` merges its 9 plain boxes into one mesh under the word root (4 own
draws + 12 batched → 2 + 6).

## Baked room light and smaller meshes — 14 December 2026

User request: "do 5,8" (shrink the building files, bake the lighting in). Views, numbers and checks:
[shrink-and-light-20261213](../../evidence/shrink-and-light-20261213/NOTES.md).

- **Baked rooms** (`tools/light_bake.gd`, run by `bake_unit.gd` after the shell bake;
  `VT_LIGHT_BAKE=0` skips it): indoor surfaces with plain finishes move into "Baked room" meshes
  (meta `baked_merge` = `"room"`) with one unshaded material, `materials/rooms/baked_room.tres`.
  Vertex colour = the surface's colour, alpha = the light there (lamps with shadows, darker
  corners). The GPU works out no lights for them. Ceilings above 6 m (`TALL_CEILING`, the
  school's sports hall, 15 Dec 2026) get no corner shade: in 3 m pieces it showed as jagged patches.
- **Time of day**: the shader global `room_light`, written by `day_night.gd` `_apply_fill()`, sets
  their brightness together with the indoor fill.
- **Lit as before**: outdoors, textured, metal, glowing and double-sided finishes, doors, word
  props, repeated heavy props and characters. The baked lamps are hidden (meta `baked_lamp`), so on
  desktop these no longer get lamp light; phones never had it.
- **Indoors** = a roof overhead (collision, or drawn pieces over 3 m wide) and walls on 7 of 8
  sides; pieces of one flat surface vote per 3 m patch.
- **Smaller meshes** (`tools/mesh_shrink.gd`, on every saved scene): equal vertices stored once,
  16-bit positions up to 40 m. Vertices 1.99 M → 0.66 M; the download stays about the same.
- **Colour**: in the Compatibility renderer ALBEDO is sRGB, so an unshaded shader that multiplies
  by light must convert back to sRGB.

Not yet measured on a phone.

## Outdoor dressing: one draw distance per kind — 15 December 2026

`render_culling.gd` batches only pieces with the same draw distance, and `_trim()` sets that from
each piece's size. Scattered pieces of varying size (kerb runs, tree limbs, crown lobes) therefore
never batch: the first build of the [outdoor dressing](../TOWN_DESIGN_BRIEF.md#outdoor-dressing-between-the-buildings--15-december-2026)
drew 620 of its pieces one by one (+56 draw calls per view at phone settings). A piece that
already has a range keeps it, so:

- a base step that scatters many pieces should give each kind one `visibility_range_end`
  (`outdoor_dressing.gd::_share_ranges()`: 120 m; up to 80 m the culling shortens a range to 45%
  and uses batch cells of a fifth of it, so short ranges also split batches);
- `tree_species.gd` and `bush_species.gd` take `draw_range` (default 0 = size rule, as every
  older plant). With it all parts of a plant share the range, a tree's limbs share one unit mesh
  per taper, and the plant disappears as a whole instead of crown first.

Result: 80 pieces drawn singly, +25 draw calls per view on average.
[Numbers](../../evidence/outdoor-dressing-20261215/NOTES.md#cost). Not done: `draw_range` on the
older garden and zoo trees (their limbs still draw one by one).

## Pizza and Burger far dining copy — 16 December 2026

The diner's tables and chairs were cut by their mid-prop range, so from the street the glass
front showed an empty room. Step `far_dining` of `burger.gd` bakes one vertex-coloured copy of
them (`BurgerSite/Burger/Far dining`, 110 pieces, 14,720 triangles): **+1 draw**, no shadow,
drawn from 31.5 m, where the real ones stop, out to the stand-in swap. The options weighed (opaque
windows, longer ranges for the real pieces) are in the
[notes](../../evidence/cleanup-pizza-hospital-20261216/NOTES.md). Not measured on a phone.

## Road lines in the road shader — 16 December 2026

The loop road's centre dashes were 58 separate boxes. The base step `road_lines` paints the
centre and edge lines in `road.gdshader` instead (`markings` on the road's own material copy; UVs
plus a one-pixel mask texture for the breaks): the boxes went, **4–6 fewer draw calls per view**,
triangles unchanged, one extra texture read per road pixel. The 22 planting beds' soil boxes
became ground-cover boxes of the same count and range (no change).
[Numbers](../../evidence/road-lines-20261216/NOTES.md#cost). Pattern for other painted lines
(car-park bays, runway): paint them in the surface's shader rather than adding boxes.

Sidewalk planting (same day, step `sidewalk_planting`): 19 shrub, yew and hedge groups in the
beds' two greens with the plant draw distance, so they join the existing plant batches: **+0.7
draw calls per view** (phone settings +0.5), at most +3.
[Numbers](../../evidence/sidewalk-planting-20261216/NOTES.md#cost).

## Doors, arriving buildings and the start — 24 December 2026

Script changes only; draw calls, triangles and pictures unchanged ([numbers](../../evidence/speed-20261223/README.md), phone settings on a
busy Mac, not a phone).

- **No frame limit behind a loading screen**: `app.gd` and `closed_buildings.gd` set `Engine.max_fps` to 0 while one is up and put the phone's 30 back.
- **Doors**: the fade runs during the door's swing (leaving 1.17 → 0.80 s). `loading_entrance.gd` `shut()` stops a swing still running.
- **A building arriving**: `render_culling.gd` `add_parts()` now takes three frames, so `await` it; longest frame 33–47 → 18–29 ms.
- **A building leaving while walking**: `Main.remove_unit(key, near, true)` takes it out of the town at once and frees its plain pieces 2 ms per frame
  (`_free_slowly()`; nodes with a script go at once). Without `true` everything is freed in the call, as before.
- Tried, not kept: a list of the words that have a sound (reading the folder costs 51 ms, a tap saves 4 ms).
- Next: far plush meshes one per frame (25–48 ms frames now), and the zoo and farm's triangles.

### Round 2: far plushes, far animals — 24 December 2026

[Numbers](../../evidence/speed-2-20261224/README.md), phone settings on the Mac.

- **Far plushes** save and load a few meshes per frame (`far_plush_meshes.gd` `BUDGET_USEC`): 21–65 ms → 4 ms at most.
- **Clay animals have one lighter far version** in their mesh files, made by `tools/animal_far.gd`. **Run it again after rebuilding or lightening an animal** (a rebuilt file has
  none). Farm 583k → 343k triangles, zoo 439k → 354k, download 0.45 MB smaller; the near animal is the same to the bit.
- **Lifting the frame limit** only through `scripts/core/frame_limit.gd`, which gives it back when the loading screen goes, however it goes.
- Next: the size of single building files (`nearby_units.gd prepare()`, 46–68 ms in one frame).
