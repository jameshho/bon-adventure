# What fills the page's memory — 1 December 2026

Task (from the performance work on the 25 Nov phone kills): find what fills memory in the web
build after loading the town and walking around, and rank trims by the megabytes they would
save. The user left the choice to the session: trims 1–3 and the start-up script error were
built the same day ([after](#after-trims-1-3--1-december-2026)); the rest stay open.

Guide section: [performance README, "Page memory"](../../guides/performance/README.md#page-memory-what-fills-it--1-december-2026).

## How it was measured

| script | what | where |
| --- | --- | --- |
| [`probe.gd`](probe.gd) | stages (engine, town at the home, 14 stops across town and back), static memory and its high-water mark, video memory, nodes; then nodes by class, resources by class with sizes, font glyph caches, script containers, the cost of 2,000 nodes of common classes, whether meshes and collision shapes keep a CPU copy | native, M5, GL Compatibility, 1280 × 800, full town, `VT_NEARBY=1` (nearby loading and far-unit freeing), far plush meshes on, shared sign sizes on, `--audio-driver Dummy` |
| [`scene_costs.gd`](scene_costs.gd) | each unit's scene: the parsed PackedScene, its instance, the instance in the tree, what stays after it is freed | native, same machine |
| [`web_walk.gd`](web_walk.gd) + [`walk_driver.mjs`](walk_driver.mjs) | the same start and walk in a scratch web export (never published) in headless Chrome: the page's WebAssembly memory (`window.bonWasmMemory`), JS heap, `user://` size, browser process sizes | Chrome 1560 × 720, muted, fresh profile |

Raw results: [`results_native.json`](results_native.json) (`probe.gd`), [`results_web.json`](results_web.json)
(the web walk); after trims 1–3: [`results_native_after.json`](results_native_after.json),
[`results_web_after.json`](results_web_after.json). Each script's header has its command line.

Native "static memory" is Godot's own allocation counter (`OS.get_static_memory_usage()`). On the
web the comparable figure is the WebAssembly memory, which also holds the C library's and
FreeType's allocations and **never shrinks**: it is the high-water mark of everything the page
ever held at once. The JS heap holds what Emscripten keeps outside it (the in-memory file system).
GPU memory (WebGL) is separate again.

## The page in one picture (town at the home, web build)

| part | MB | notes |
| --- | ---: | --- |
| WebAssembly memory | **412** | after the town at the home (5 units); 96 MB before the town |
| JS heap | 167–194 | holds the in-memory file system: `index.pck` (49 MB, copied in at start), `user://` |
| `user://` (in the JS heap) | 29 → 68 after one stop | sculpt cache, then far plush meshes (see trim 1) |
| WebGL (video) | 253 | textures and buffers, as natively (see the [GPU section](../../guides/performance/README.md#gpu-memory-on-the-web--14-november-2026)) |
| compiled `index.wasm` (39.5 MB file) | not separable | in the renderer process |
| Chrome renderer process | 1,186–1,329 resident | the whole tab on a desktop Mac, for scale; a phone's kill limit is far lower |

Web walk readings (`walk_driver.mjs`, one row per report; the WebAssembly memory is the
high-water mark):

| stage | seconds | units | nodes | WebAssembly | JS heap | `user://` | video | renderer resident | GPU process |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| engine | 1 | 0 | 4 | 96 | 108 | 0 | 16 | 787 | 126 |
| town at home | 14 | 5 | 40,435 | 412 | 194 | 29 | 253 | 1,329 | 311 |
| at restaurants | 22 | 6 | 41,051 | 412 | 226 | 68 | 244 | 1,186 | 333 |

**The web walk stops there.** Headless Chrome on this Mac quits by itself 20–30 s after every
launch (exit code 0, no crash report), **also on a plain "hello" page**, so it is the browser here,
not the game. Five launches, none got further; the rest of the walk is native only.

## Native stages (static memory, MB)

| stage | units | nodes | static | high-water | video (tex / buf) |
| --- | ---: | ---: | ---: | ---: | --- |
| engine | 0 | 2 | 39 | 71 | 14 (8 / 6) |
| town at home | 5 | 40,430 | 393 | 439 | 211 (56 / 155) |
| at restaurants | 6 | 41,048 | 413 | 444 | 198 (56 / 141) |
| at library | 6 | 42,283 | 417 | 471 | 201 (62 / 139) |
| at school | 11 | 57,765 | 528 | 549 | 258 (87 / 171) |
| at hospital | 12 | 50,903 | 519 | 575 | 249 (83 / 166) |
| at police | 17 | 68,881 | 610 | 619 | 270 (90 / 180) |
| at bank | 14 | 62,020 | 565 | 623 | 277 (90 / 188) |
| at supermarket | 19 | 75,763 | 636 | 652 | 297 (90 / 206) |
| at sports | 12 | 51,328 | 524 | 652 | 201 (80 / 122) |
| at airport | 8 | 43,358 | 494 | 652 | 194 (80 / 114) |
| at barn | 13 | 60,053 | 564 | 652 | 233 (90 / 142) |
| at chapel | 12 | 60,758 | 576 | 652 | 268 (90 / 178) |
| at playground | 15 | 66,781 | 604 | 652 | 231 (90 / 140) |
| at mystery | 13 | 59,945 | 569 | 652 | 238 (90 / 148) |
| back at home | 9 | 47,346 | 511 | 652 | 223 (90 / 133) |

- The town is compact: from the supermarket every unit is within the 220 m freeing radius, so all
  19 load at once there (76k nodes). Freeing works (19 → 8 units at the airport) but static memory
  falls far less than it rose: 9 units at the end hold 511 MB against 393 MB for 5 at the start.
- **Correction (later the same day):** `scene_costs.gd` loads unit scenes without the game's
  Chinese fallback (`cjk_font.gd`, installed by `app.gd` and `main.gd`), so there a Label3D with
  "形狀" made native Godot keep a macOS system font (+78 MB), "☀" +8 MB. With the fallback
  installed, as in the game and in `probe.gd`, "形狀" costs 3 MB and "☀" nothing: the native walk
  does **not** carry that cost, and Mystery's Chinese labels have their font on the web. Only "☾"
  (school) is missing from the subset font: +2.3 MB natively, an empty box on the web.
- Web against native at the home: 412 MB WebAssembly against 393 static: the start's high-water
  mark (439 natively, the base scene's parse and instance held at once, below) plus the
  non-Godot allocators.

## What the static memory is (native, end of the walk: 9 units, 47,345 nodes, 511 MB)

| part | MB | how it was found |
| --- | ---: | --- |
| engine before the town | 39 | stage "engine" |
| **nodes** | **≈ 136** | per-node cost × count (below) |
| **font glyph caches (CPU images)** | **63** | every FontFile's cache textures; 158 size caches. The web shares label sizes, so less there (the GPU copies were 43 MB in Nov) |
| collision (physics' own copy) | ≈ 20 | 5.3 MB of concave faces; a 12 MB concave shape in a body adds 44 MB (3.7×) |
| script containers | ≈ 8 serialized (≈ 25–40 live) | `indoor_visibility.gd` `_chunks` 3.9 MB and `_pieces` 1.6 MB, `plush_costume.gd` `_body`/`_crown` 1.3 MB, `baked_multimesh.gd` 0.4 MB; Variant dictionaries are several times their serialized size |
| data files parsed | 6.6 | all of `data/*.json` (0.6 MB of text) |
| meshes | **0** | a 16 MB ArrayMesh adds nothing: mesh data goes to the GPU only (also on WebGL, which reads back with `getBufferSubData`) |
| textures, audio in the tree | small | ViewportTexture 4.7, NoiseTexture2D 2.5, ImageTexture 2.3 MB (GPU sizes) |
| rest (resource objects, RenderingServer and physics bookkeeping, GDScript instances) | ≈ 220 | by difference (an earlier ≈ 120 MB "system font" line here was wrong, see the correction above) |

Nodes by class and the static memory of one (2,000 added to the tree, the average):

| class | count | bytes each | MB |
| --- | ---: | ---: | ---: |
| MeshInstance3D | 22,305 | 2,927 | 62 |
| Node3D | 11,811 | 1,347 | 15 |
| Area3D + its CollisionShape3D | 2,681 | 14,068 | **36** |
| StaticBody3D + its CollisionShape3D | 1,829 | 5,373 | 9 |
| MultiMeshInstance3D | 2,116 | ≈ 2,900 | 6 |
| Label3D | 314 | 16,376 | 5 |
| the rest (Controls, lights, …) | ≈ 1,800 | ≈ 1,000–3,000 | ≈ 3 |

With all 19 units loaded (76k nodes) the nodes take about 215 MB. Many MeshInstance3Ds are
static-batch originals that `render_culling.gd` only hides (kept for the minimap, now off, and for
`show_batched()`). The estimate here was ~17,000; counted later, the town at the home has about
10,000 (4,021 freeable by trim 2, see [after](#after-trims-1-3--1-december-2026)).

Each unit's scene (`scene_costs.gd`, native): parsing a unit's `.scn` takes 1–7 MB while it is
held, **the base scene 45 MB**, and its instance 52 MB more before the PackedScene is let go. The
web's WebAssembly memory keeps that start-up peak for the rest of the session.

## Outside Godot's allocator (web only)

- **`user://` lives in the page's memory.** Emscripten's file system keeps every file in the JS
  heap; at start Godot copies the persisted `user://` from IndexedDB back in, all of it.
  - **`user://far_meshes/` grows without limit** (`sculpt_cache.gd` `strip()` / `_file_of()`).
    After the native walk it held **2,203 files, 182 MB**. Cause: files were only deleted at the
    first strip of a session, while every unit freed and loaded again (and every rebuilt plush)
    brings new mesh objects that are saved as new files. (A first guess here, that `unstrip()`
    does not register what it loads, was wrong: `_mesh_from()` does.) Web
    walk: `user://` 29 → 68 MB in one stop. In a 15-minute walk across town this alone can reach
    the size of the whole town's memory.
  - **`user://sculpt_cache/`**: 29 MB for the 5 start units, 74 MB for the whole town; restored
    into memory at every start once it has been written.
  - `user://voice/<lang>.pck`: 7.5 MB (the learned language's voice pack), also restored at start.
- **`index.pck` is copied into memory whole**: 48.7 MB (clay zoo meshes 20.5, town scenes 10.9,
  music 6.4, textures 3.7 of which the loading screen's four shots 2.0, fonts 0.8).
- **Sounds become float32 Web Audio buffers.** Godot 4.7 plays sounds as Web Audio samples on the
  web: each stream played once is decoded whole into a float32 buffer, and `sound.gd` keeps every
  stream it has played (`_streams`, never emptied). The engine never frees a sample either:
  `AudioServer::unregister_stream_as_sample` exists but nothing calls it and scripts cannot, so
  only playing as a stream avoids the buffer. Music (mono, 44.1 kHz): the town track 9.0 MB,
  loading 5.8 MB, **all eight tracks 57 MB** (338 s). Voice clips (22 kHz, ~0.8 s): ~70 KB each, so
  every word said once adds up (799 Spanish clips ≈ 55 MB). Not measured directly in the browser
  (the walk ended before its music stage); computed from the files.
- The engine's own code: `index.wasm` is 39.5 MB.

## Ranked trims

Saving is for a phone after loading the town and walking around for a while (the kills came
after 5–15 minutes). "Effort" is a rough size of the change.

| # | trim | expected saving | effort | notes |
| ---: | --- | ---: | --- | --- |
| 1 | **Built.** **Stop `user://far_meshes/` from growing**: register a mesh loaded back by `unstrip()` so it is not saved again; delete a file once no stripped plush needs it; or keep stripped meshes as compressed bytes in a script dictionary instead of files | **100–180+ MB per long walk** (unbounded today) | small | the likeliest cause of kills that come after minutes of play; also check that IndexedDB never receives these files |
| 2 | **Built** (≈ 4,000 at the home, not 17k). **Free hidden static-batch originals on the web** (or replace them with a lightweight record) once the minimap is off; `show_batched()` would rebuild what it needs | 40–50 MB with the start set, ≈ 80 with the whole town | medium | 17k hidden MeshInstance3Ds × ~2.9 KB, plus their RenderingServer instances |
| 3 | **Built** (game tracks and voice only, see after). **Music as a stream, not a sample, on the web** (`AudioStreamPlayer.playback_type` = Stream for music) and **let `sound.gd` drop played voice clips** (keep the last few) | 10–57 MB music, up to ~50 MB voice over a long session | small | streaming QOA mixes in WebAssembly (some CPU); check the record player's track changes |
| 4 | **Smaller glyph caches**: cap `LABEL_SIZES` at 64 on the web, or draw Label3Ds with a multichannel signed distance field font (one atlas for every size) | 20–40 MB CPU, a similar amount of GPU | small–medium | MSDF changes how outlines look; check signs and book titles |
| 5 | Skipped for now (PERF-03). **Cap the sculpt cache on the web**: keep only the start units' entries in `user://`, or none (the cache saves time, not memory) | 30–70 MB | small | PERF-03's warm start (3× faster arrivals) is the trade-off; maybe keep it for the home only |
| 6 | **Fewer Area3Ds**: 2,681 cost 36 MB (14 KB each with their shape). One per tree and bush (`tree_species.gd`, `bush_species.gd`) and the word areas are the bulk; a shared lookup (one area per cell, or a point query) would replace most | 20–30 MB | medium | split by owner not measured yet |
| 7 | **Lower the start's high-water mark**: the base scene's parse (45 MB) and its instance (52 MB) are held at once; split `base.scn` into a few parts loaded in turn | up to ≈ 40 MB of WebAssembly memory | medium–large | WebAssembly memory never shrinks, so a start peak stays for the session |
| 8 | **Trim the pack**: leave the loading screen's four shots at a lower resolution, move rarely used clay animals into an on-demand pack like the voice packs | 2–20 MB | small (shots) to large (packs) | `index.pck` sits in memory whole |
| 9 | **Collision**: convex or box shapes where concave ones are not needed | ≈ 10–15 MB | small | 102 concave shapes, 5.3 MB of faces |
| 10 | **Script data**: `indoor_visibility.gd` `_chunks` / `_pieces` (5.5 MB serialized) as packed arrays | ≈ 10–20 MB | medium | |
| 11 | **A custom web export template** without modules the game does not use | ≈ 10–15 MB of compiled code | large | needs an Emscripten build |

Not trims: meshes keep no CPU copy; the data files are small.

## Also found (not memory)

- **Fixed the same day.** **The web build logs a script error at start** (also in the published build of `bb6e926c`):
  `scripts/buildings/palette_snap.gd` preloads `res://tools/material_palette.gd`, which the Web
  preset leaves out, so the building step scripts that preload it fail to compile, and "Failed to
  load script res://scripts/core/main.gd" follows. The town still loads and plays.
- Mystery's Chinese labels do have their font (see the correction above); "☾" on the school's
  labels is missing from `fonts/NotoSansTC-SemiBold-subset.ttf` (regenerate it with
  `tools/build_cjk_font.py`; not a one-line fix, left open).

## After trims 1–3 — 1 December 2026

What changed: [performance guide](../../guides/performance/README.md#page-memory-what-fills-it--1-december-2026)
("Built"). Same `probe.gd` walk with `VT_FREE_BATCHED=1` (frees the originals as the web does);
`probe.gd` now also prints `user://far_meshes/`. Stops do not load exactly the same units in the
two runs (timing), so compare stops with the same unit count.

| stage | before: units / nodes / static / far meshes | after: units / nodes / static / far meshes |
| --- | --- | --- |
| town at home | 5 / 40,430 / 393 / – | 5 / 36,424 / 383 / (2,236 old files, 180 MB) |
| at restaurants | 6 / 41,048 / 413 / – | 6 / 37,835 / 401 / 269 files, 22.7 MB |
| at school | 11 / 57,765 / 528 | 13 / 58,858 / 562 / 549, 43.3 MB |
| at supermarket | 19 / 75,763 / 636 | 11 / 52,711 / 557 / 594, 42.9 MB |
| back at home | 9 / 47,346 / 511 / **2,203 files, 182 MB** | 9 / 43,025 / 495 / **400 files, 31.3 MB** |
| high-water mark | 652 | 621 (fewer units at once) |

- Far meshes: the folder now goes down as well as up (681 at most) instead of only growing.
- Batch originals: 4,021 freed at the home (MeshInstance3D 22,305 → 17,970 at the end); static
  memory 10–16 MB lower at the same unit count. Why the rest stay, at the home: 2,823 door-leaf
  and garden originals (not static batches), 2,460 under a word (kept on purpose), 520 in no
  measured object (too deep or too big), 147 whose piece was not found, 71 with children.
- No script errors in the native walk log.

Web walk after (scratch export with the temporary hook, never published; headless Chrome again
quit by itself after ~30 s, so two stops):

| stage | units | nodes | WebAssembly | JS heap | `user://` | far meshes (`/tmp`) | plushes stripped |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| town at home | 5 | 36,423 (40,435 before) | 412 | 187 | 30.8 | – | 0 |
| at restaurants | 6 | 37,832 (41,051) | 412 | 213 | **38.6** (68.5 before) | 269 files, 22.7 MB | 8 |
| at library | 7 | 39,788 | 412 | 207 | 43.3 | 253 files, 20.8 MB | 4 |

- No "Failed to load script main.gd" any more (no script errors in the page's console).
- The WebAssembly high-water mark at the home is unchanged (412): it is set while the town
  loads, before the originals are freed; the freed memory is reused later instead of growing it.
  (One run showed a growth step to 594 MB at the library; the next stayed at 412.)
- `user://` still grows with new units: the sculpt cache (trim 5, skipped).
- Music and voice streaming on the web not heard or measured here (the walk never reaches its
  music stage); the native run uses the Dummy audio driver. The code path: `sound.gd`
  `_stream_on_web()`.

## Not verified

- A phone. Every web number is desktop Chrome on an M5.
- The web walk beyond its first stop (headless Chrome quits by itself here, see above); the
  music and voice buffers in the browser (computed, not measured). A longer web walk needs another
  browser (the app's browser pane cannot be muted, so it was not used).
- The split of Area3Ds by owner; what the ≈ 100 MB "rest" is in detail.
