# Shader prep: one finish for most of the town, every shader on the loading screen (9 Dec 2026)

User request (9 Dec 2026, after round 12 worked on the phone): "do 2, 4" from the suggested drastic
options: 2 = prepare every shader on the loading screen, 4 = one shared material for most of the
town. Guide section:
[Shared finishes and the shader catalogue](../../guides/performance/README.md#shared-finishes-and-the-shader-catalogue--9-december-2026).

## Census (before)

- `census.gd` (headless, the unit scenes): 2,192 distinct materials, 33,819 StandardMaterial3D
  uses, 127 ShaderMaterial uses, only 28 shader signatures (settings that shape the shader).
  Most materials differ only in colour.
- `variants.gd` (the full running town): 108 variants of signature + vertex layout + plain or
  MultiMesh.

So the town already has few shaders; what costs is (a) draws, because static batches were split
per colour, and (b) variants first seen when a building arrives.

## 4: shared finishes in the static batches

`render_culling.gd` `_collect()` puts a piece whose material `_tint()` can share (the same
finish that the leftover merges already use) into a batch of the finish material, with its colour
as the MultiMesh instance colour (`_batch_tint()`). Batches of one mesh in several colours become
one draw. Off with `VT_TINT_BATCHES=0` or `?skip=tint`.

Desktop probe (`perf-baseline-20261125/probe.gd`, 1560×720, this Mac), tint off → on:

| view | draws | p50 |
|---|---|---|
| street | 995 → 897 | 4.82 → 3.99 ms |
| bedroom | 615 → 544 | 3.39 → 3.11 ms |
| mahjong yard | 1237 → 1086 | 7.66 → 7.14 ms |
| zoo | 898 → 847 | 5.10 → 4.52 ms |
| flight 40 m | 3686 → 3258 | 11.97 → 10.98 ms |
| flight 100 m | 2773 → 2382 | 9.56 → 10.31 ms |

Logs: `probe_tint_off.log`, `probe_tint_on.log`. The views are the same: the mean pixel
difference is 0.03 (bedroom) to 1.0 (street) of 255, from a plush that moved and, in the flight
view, the plane's position. `tint_off_vs_on_*.jpg` show off on the left, on on the right. Load time
unchanged (11.2 / 11.7 s to the first frame, within run noise).

## 2: the shader catalogue

`tools/shader_catalog.gd` loads the whole town, runs it 300 frames and saves one stand-in per
variant (a material copy with 1×1 white textures and a one-triangle mesh in the same vertex
layout) to `data/shader_catalog.res` (13 KB): 111 variants, 106 saved, 5 left out because their
ShaderMaterial has an embedded shader. `unit_warmup.gd` `warm_catalog()` draws the ones not yet
seen after `warm_loaded()` on the loading screen, 8 per frame, and keeps them (`_keep()`). Off with
`VT_WARM_CATALOG=0` or `?skip=catalog`.

`catalog_run.gd` (native): `warm_loaded` 1,306 ms and 65 variants, then the catalogue adds 45 new
variants in 111 ms.

Web, desktop Chrome on this Mac, ground speed tour, a fresh Chrome per run with
`--disable-gpu-shader-disk-cache` (a cold start like a phone's first visit). Builds: round 12
(`n16`) and this work (`n17`), both without the phone's vertex shading.

Shader compiles recorded by wrapping `compileShader` (`compiletrace.mjs`):

| phase | round 12 | new |
|---|---|---|
| loading + warm-up | 588 | 728 |
| street settling | 28 | 0 |
| bedroom | 30 | 26 |
| mahjong yard | 24 | 22 |
| zoo | 6 | 0 |

Frame gaps from the first tour step to the end (about 2,060 frames, two runs each):

| build | p99 | worst | frames > 50 ms | time in frames > 50 ms |
|---|---|---|---|---|
| round 12 | 33.3, 33.3 ms | 167, 150 ms | 10, 8 | 932, 683 ms |
| new | 17.7, 17.7 ms | 133, 167 ms | 7, 6 | 601, 601 ms |

The first tour step comes 0.2–1.5 s later (33.2 / 34.2 s → 34.7 / 34.5 s from opening the page,
with the same fixed clicks): the catalogue's compiles on the loading screen.

When the gaps were counted from "starting in 3 s" (warm-up included), the new build looked worse
(worst 218–267 ms against 184–201 ms), because the catalogue's compiles happen in that window
behind the loading screen.

## Limits and what is left

- Not measured on a phone. Desktop Chrome compiles faster; the phone gains more from each
  compile moved to the loading screen, and the loading screen also gets longer there.
- 48 compiles remain in the bedroom and mahjong yard: lighting variants (more omni lights than
  the warm-up's indoor room) of materials already drawn. Drawing the catalogue under more
  light setups would move them too.
- The catalogue must be made again (`tools/shader_catalog.gd`) after baking a building or
  changing materials; a new variant missing from it is only compiled on arrival, as before.
- `variants.gd` predates the instance-colour variant and counts it as plain MultiMesh.
- Native arrival (`time_arrival.gd`) was not re-run: macOS keeps compiled shaders, so it cannot
  show this change.
