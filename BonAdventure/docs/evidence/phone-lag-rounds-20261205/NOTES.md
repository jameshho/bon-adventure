# Phone lag rounds, 5 Dec 2026

The user's top priority is no lag on the phone (iPhone, landscape, the web build). Method: a TEST
build on boomingpodcast.com with a red banner forces the phone speed test (`?perf=tour`,
`scripts/ui/perf_tour.gd`), mutes all sound and shows the results with a Copy button
(`test_banner.html`, injected after `<head>`, with `window.TEST_ROUND` / `window.TEST_KNOBS` set
in a script before it). The user ran each round on the phone and pasted the results.

Paused by the user on 5 Dec 2026 after round 2; the live site is back to the real build of
`430ddfaa` (gh-pages `3b9fdbb8`). Nothing here is committed to the game yet.

## Results (iPhone, 2085x1179, 3D x0.61; p50 ms, draws)

| view | baseline (430ddfaa) | round 1 | round 2 |
|---|---|---|---|
| street | 22, 765 | 19, 960 | 19, 941 |
| bedroom | 21, 781 | 17, 592 | 17, 574 |
| mahjong yard | 26, 1091 | 22, 1079 | 20, 1060 |
| zoo | 21, 773 | 17, 341 | 17, 346 |
| flight 40 m | 17, 213 (7 slow) | 17, 581 (13 slow) | 18, 730 (29 slow) |
| flight 100 m | 17, 301 | 17, 310 (5 slow) | 17, 462 (6 slow) |
| page open to playable | 59.5 s | 290 s | 188 s |

GPU memory at the end: 358 MB, 367 MB, 371 MB. 17 ms is the phone's 60 fps cap.

- Round 1 (`view=75 small=35 mid=45 size=40 object=60 plush=30`): view 75 m instead of 130 m,
  small/mid props, plush characters and size-based ranges shorter.
- Round 2: round 1 plus `snap=1 cell=0.4` (ranges rounded up to shared steps before static
  batching; batch cells 0.4 of a range instead of 0.2).

## Findings

- Walking frame time follows draw calls (about 12 us each). The zoo and bedroom reached 60 fps;
  the street (~940 draws) and the mahjong yard (~1060) did not.
- Shorter ranges RAISED draws near the player in the street and in flight: static batches
  (`render_culling.gd _collect()`) only share pieces with the exact same `visibility_range_end`,
  and a ranged group's cell is `min(BATCH_CELL, range * 0.2)`, so shorter, varied ranges split
  batches. Rounding the ranges (round 2) merged more on the Mac (base town 17,420 meshes in 3,804
  batches vs 16,368 in 3,866) but barely changed phone draws, and flight got worse (29 slow
  frames at 40 m) — likely the larger cells or the shorter view making flight units/ranges churn.
- The street/mahjong draws are therefore not mainly distant props: the next step is to find what
  the ~900 draws near the street spot are (per-node draw breakdown at that spot, as
  `docs/evidence/flight-draws-20261201/breakdown.gd` did for flight) and merge those per unit.
## Round 3 (5 Dec 2026, at boomingpodcast.com/test/, root stays the real game)

No range knobs. `render_culling.gd` now merges each building unit's leftover pieces (singletons and
repeated pieces up to 600 vertices) into one mesh per part, cell, shadow mode and rounded range,
and the door leaves, vehicles and Home roof too. Plain materials that differ only in colour share
one material, with the colour baked into the vertex colours (`_tint()`). Native draws (Mac,
`docs/evidence/street-draws-20261205/breakdown.gd`): street 1023 → 767, mahjong 1114 → 832. The
mahjong view looks the same. Test build gets its own service-worker cache prefix
(`Bon Adventure-test-sw-cache-`) so it and the real game don't delete each other's cache.
gh-pages `0d8581e1`. Phone: street 17.0 ms / 724 draws, bedroom 17 / 505, mahjong yard 25 / 788,
zoo 23 / 682 (0.80 M tris), flight 40 m 17 (7 slow), 100 m 17 (2 slow); page open to playable 9 s.
Street and bedroom reached the cap; the mahjong yard and zoo did not and barely changed from the
baseline despite fewer draws, so draws no longer explain them.

## Round 4 (diagnostic, gh-pages `82781329`)

Round 3 plus `?diag=1` in the speed test (`perf_tour.gd` DIAG_VARIANTS): at the street, mahjong
yard and zoo it measures again with plush characters hidden, animals hidden, scripts paused,
shadows off and 3D at x0.4, to find the non-draw cost. The Mac can't show it (a hidden test window
stops drawing; `docs/evidence/street-draws-20261205/costs.gd` gave unusable numbers). Phone
results: mahjong yard 29 ms, zoo 33 ms (the phone heated up during the run, so later
measurements drifted slower). Plush characters ≈ 0.2 M of the ≈ 0.5 M triangles and about 70
draws; 3D at x0.4 took the zoo from 67 slow frames to 0; scripts ≈ 3 ms at the mahjong yard. So
pixels and triangles (GPU) matter, not only draws.

## Round 5 (gh-pages `e57e616c`, at /test/)

User (5 Dec 2026): build both changes, and make the test fairer.
- Plush characters get automatic detail levels (`scripts/characters/sculpt_cache.gd`
  `_add_lods()`, meshes of 2000+ triangles, `generate_lods`; cache FORMAT "4"). At 3 m they
  looked the same as full detail (`plush_lod.gd`; see round 5c below). Native triangles: street
  0.51 → 0.15 M, mahjong 0.52 → 0.16 M; zoo unchanged (clay animals). Draws unchanged.
- Phone 3D resolution x0.61 → x0.5 (`render_culling.gd` WEB_MIN_LINES 720 → 590).
- `?diag=1` now interleaves conditions: normal, full mesh detail, 3D x0.61, three rounds of
  120 frames each, so heat drift hits every condition equally. The banner asks the user to let
  the phone cool for 10 minutes first.
- Mac: page open to playable 13.9 s on the first run (cache rebuild plus LOD generation),
  6.0 s when cached.
- 6 Dec 2026: the user reported the test "in an endless loop" (the results never came). The
  same code finishes natively in about 1 minute (33 measurements), so it was most likely slow
  rather than stuck, with the repeated view names looking like a loop. Republished with
  "STEP n OF 33 · m:ss" in the red bar (`perf_tour.gd` `_say()`, banner `test-step`) and a
  "Tour took" row in the results. A Mac run whose window was hidden reported the mahjong
  yard's numbers for every later view (stale drawing), as noted for round 4.
- 6 Dec 2026, round 5c: the phone crashed (page restarted, twice) at step 33, the 100 m flight.
  All the simplifier's detail levels cost memory: native GPU 472 MB vs 433 MB with levels off
  (same code, fresh cache), sculpt cache 102 vs 74 MB (the web keeps it in memory), on top of
  building them on the first run. Now one level is kept (`LOD_SHARES`, the first with at most
  15 % of the triangles; FORMAT "5"): GPU 438 MB, cache 78 MB, street 0.51 -> 0.26 M triangles.
  The kept level is the same simplified mesh, used under the same screen-error limit, so it
  never looks coarser than the checked version; the 3 m close-ups were lost (a rerun with a
  hidden window overwrote them with stale frames, then deleted).

- The long "page open to playable" times were first loads of a new build (new service-worker
  version, full download); not yet measured separately.

## Files

- `speed-test-knobs.patch`: the uncommitted render_culling.gd change (`read_knobs()`: web URL
  `?view= ?small= ?mid= ?size= ?object= ?plush= ?heavy= ?msaa= ?snap= ?cell=`, natively
  `VT_KNOBS="view=75,small=35"`). Off unless a knob is given. Apply with `git apply`.
- `test_banner.html`: the TEST page script. Publish recipe: export with
  `tools/deploy_web.py --out <dir>`, insert the knobs script + this file after `<head>`, set the
  title to "TEST - Bon Adventure speed test", append `-speedtest-rN` to the service worker's
  CACHE_VERSION, then commit the folder as a parentless gh-pages commit (noreply author) and
  force-push; restore the real build afterwards.

## Round 6: split test (6 Dec 2026)

Round 5c still crashed at step 33. The user split the work so two agents iterate at once:
`perf_tour.gd` takes `?part=ground` (steps 1-31, no flight) or `?part=flight` (`VT_PERF_PART`
natively). This session keeps improving the views on foot at boomingpodcast.com/test-ground/
(gh-pages `5acbb1db`, round 5c code, own service-worker prefix `Bon Adventure-test-ground-sw-cache-`);
the flight crash went to its own session, which publishes /test-flight/ and keeps its notes in
`docs/evidence/flight-crash-20261206/` on its branch. /test/ is now a menu linking both. Both
sessions publish by replacing only their own folder in a commit on top of `origin/gh-pages`, pushed
without force. Native ground run: 31 steps in 0:43 (hidden window, so frame numbers are stale).

Phone ground results, round 6 (1836x1179, 3D x0.50; p50/p95/max ms): street 18/22/27 (659 draws),
bedroom 22/24/29, mahjong yard 27/29/30, zoo 24/31/35 (5 slow). Interleaved diagnostics: heat
swamps the conditions after the first round (all 25-31 ms); while cool, detail levels and x0.5 help
the street and zoo; the mahjong yard doesn't respond. No crash on the ground. GPU 301 MB at the end.

## Round 7: draw straight to the canvas (6 Dec 2026, /test-ground/, gh-pages `3e268738`)

Chrome CPU profiles of the web build (CDP, `tourprof.mjs` in the session scratchpad) showed about
30 % of the main thread in `gl.getParameter`, all from Emscripten's `blitOffscreenFramebuffer`:
Godot asks for explicit swap control, so Emscripten forces a hidden back buffer (with
preserveDrawingBuffer) and copies it to the canvas every frame. Removing that one line from
`index.js` (`tools/deploy_web.py` `draw_direct()`, applied to every export): street main thread
busy ~21 % instead of ~58 %, GPU 313 vs 340 MB, worst frames bedroom 63 -> 41 ms, mahjong 68 -> 39 ms;
the picture is unchanged. Round 7 = round 6 code + this patch. Told the flight-crash session.

## Round 8: compile shaders while loading (6 Dec 2026, /test-ground/, gh-pages `4ec3ea32`)

A Chrome trace that logs every shader program compile with the tour phase (`compiletrace.mjs` in
the session scratchpad, records streamed through `console.debug`) showed the merged build compiling
652 programs, 114 of them after loading: on arriving at the bedroom, mahjong yard and zoo (57 in one
burst), about half of them the "indoor" variants a material gets inside day_night's fill
ReflectionProbes or under an omni lamp. The warm-up drew each material only outdoors.
`unit_warmup.gd` now also draws every material inside a tiny probe + faint lamp kept 1 m ahead of
the camera, and `app.gd` runs `UnitWarmup.warm_loaded()` over every loaded building during loading
(the start units never emit `unit_added`). Result in Chrome: 812 programs, +160 during loading,
102 late (a second run with the diagnosis: 76 late, 32 at the bedroom, 24 mahjong yard, 20 zoo). What is still late comes from units added on teleport, SECOND_REFLECTION_PROBE and
tonemapping variants.

The mahjong yard's steady 27 ms on the phone is still unexplained, so round 8 also runs the
interleaved diagnosis (`?diag=1`, forced by the banner) with new variants: plush hidden,
scripts paused, animals hidden (3 rounds each at the street, mahjong yard and zoo).

Phone results, round 8 (2085x1179, 3D x0.50; p50 ms): street 20, bedroom 22, mahjong yard 27, zoo 21.
Mahjong yard interleaved means: normal 27.1, plush hidden 25.2, scripts paused 23.4, animals hidden
26.8; the street and zoo diagnoses were too noisy to read. So about 4 ms of the yard is scripts and
about 2 ms plush drawing. (A native per-script census using Performance.TIME_PROCESS drifted by more
than the differences and was dropped.)

## Round 9: which scripts (6 Dec 2026, /test-ground/, gh-pages `bd826cd6`)

Round 8 code + a diagnosis at the mahjong yard only (`DIAG_SPOTS`): normal, all scripts paused, and
each family of scripts paused in turn (`SCRIPT_GROUPS` in `perf_tour.gd`: people, animals,
vehicles, games, town, ui), interleaved over 3 rounds; 28 steps.

Phone results, round 9 (1836x1179, 3D x0.50; p50 ms): street 17, bedroom 17, mahjong yard 17, zoo
19 (cool phone: the first three at the 60 fps cap). Mahjong yard diagnosis, per round
(normal / all scripts / people / animals / vehicles / games / town / ui): round 1 18 / 17 / 18 / 19 /
20 / 24 / 25 / 23 (the phone heating up within the round), rounds 2-3 25 / 21 / 25 / 24-25 / 25 /
25 / 25 / 23. Pausing all scripts saves 3-4 ms once warm, no single family does; ui saves ~2 ms.
The cost is many small per-frame scripts on a hot phone, and heat (the same view going from 17 to
25 ms within a minute) is now the largest effect.

## Round 10: scripts sleep, steady 30 fps test (6 Dec 2026, /test-ground/, gh-pages `0dfe67f3`)

Changes (uncommitted):
- Scripts sleep when they have nothing to do. Park animals more than 45 m from the camera, or
  hidden, stop moving (checked every ~0.5 s; feeding still runs). Mystery doors run only while
  swinging. Cars stop their per-frame update (only helicopters spin rotors). Elevator call buttons
  poll 10×/s and library books 5×/s instead of every frame.
- The HUD no longer restyles every frame: `instruction_strip.gd` lays out only when its text, size or
  progress changes; `touch_controls.gd` sets font colours, focus styles and the label fit only when
  they change (each theme override restyles the control).
- `perf_tour.gd`: `?fps=30` / `VT_FPS=30` caps `Engine.max_fps` for the tour and adds a "Frame cap"
  row. `?heat=1` / `VT_PERF_HEAT=1` stays 3 minutes at the mahjong yard after its diagnosis, with one
  row per 20 s (fps, p50/p95, frames later than 1.5× the budget), to see how the phone holds up
  as it warms.

The banner asks for two runs, each after 10 minutes of cooling: run 1 /test-ground/ (normal), run 2
/test-ground/?fps=30. Checked in Chrome on the Mac: with `?fps=30` the web build holds 33.3 ms per
frame (street 33.4, bedroom 33.3), so the cap works on the web.

Checks (`tools/run_checks.py`): elevator_call_button, mystery_house, mystery_door_reach,
zoo_feeding and library_shelves pass (each with Godot's known crash on exit after the summary).
touch_controls has one failure, "full push walks at full speed (1.80 m/s)", which also fails
with `touch_controls.gd` from HEAD, so it is not from this change. A native tour with the cap and
heat rows ran with no script errors; its times are not usable (occluded window, another Godot
running).

## Round 11: drastic phone settings, fixed lighting looks (7 Dec 2026, /test-ground/, gh-pages `d0e4a5ba`)

User request (7 Dec): change the lighting only every 15 minutes of play, plus every suggested
measure except fewer animals and characters. Phones only (web on iOS/Android or with a touch
screen; `?phone=1`/`?phone=0` or `VT_PHONE=1` forces it). Desktop keeps the round 10 settings.
Changes (uncommitted):
- Lighting: `data/day_night.json` `looks` (7.5, 13.0, 18.2, 21.0 h; morning, afternoon, sunset,
  night). `day_night.gd` holds one look and, after `look_minutes` 15 of play, slides to the next
  over `look_blend_seconds` 4. It does not re-light between slides. The clock and saved time
  are unchanged. This applies on every device.
- `render_culling.gd` `_apply_phone()`:
  - 30 fps cap and physics at 30 Hz.
  - Linear tonemap with no colour adjustments (the fog stays).
  - Every local (omni/spot) light hidden as it enters the tree, before batching. Indoor fill is
    × 1.35 (`day_night.gd` `boost_indoor`) so rooms are not darker.
  - No MSAA. 3D at 0.6 of the CSS pixels, at least 450 lines.
  - View 80 m (`view_distance()`; fog starts at 40 % of it).
- `nearby_units.gd`: on phones the load radius is 100 m and at most 4 units are loaded.
- `project.godot`: `force_vertex_shading.web_ios` / `.web_android` (simpler shading; cannot be
  switched at runtime, so `?phone=0` on a phone still has it).

Checks: `day_night` ran once. The new look checks pass; one failure remains, "lamps share 5 glow
material(s)", the known one from the school work. Views: `docs/evidence/phone-lag-round11-20261207/`
`sheet-desktop.png` / `sheet-phone.png` (street, aerial, garden and supermarket × 4 looks). The
phone sheet was rendered natively with vertex shading simulated through a temporary `override.cfg`.
In the local web build (Chrome, `?phone=1`) the game loads into the front yard.
Known limits:
- From 30 m up, the 80 m view is mostly fog.
- These phone-only settings depart from the one-graphics-setting rule (23 Nov) for this test.

**Phone result (7 Dec, user): a dark screen after loading.** Open, priority 1. The same build in
desktop Chrome with `?phone=1` loads into the front yard and plays. That run had every phone
setting except vertex shading, which only an iOS/Android web build gets
(`project.godot` `force_vertex_shading.web_ios` / `.web_android`). So vertex shading is the first
suspect. Next test: the same build without those two lines at /test-ground/. If the screen is
still dark, try `?phone=0`, which turns off the runtime phone settings but not vertex shading.

**8 Dec: still dark without vertex shading.** Round 11b (gh-pages `a9048028`) is round 11
without the two `force_vertex_shading` lines, and the user says the phone is still dark after
loading. So vertex shading is not the (only) cause.

Round 11c (gh-pages `7b69b74b`, built without vertex shading) adds `?skip=` switches to find the
cause from the phone. The names are comma-separated: `fps`, `physics`, `tone`, `lights` (also the
indoor boost), `msaa`, `scale`, `view`, `units` and `looks` (`looks` keeps the old running clock,
on any device). Code: `render_culling.gd` `phone_uses()` (env `VT_PHONE_SKIP` natively), and
`nearby_units.gd` and `day_night.gd` `_load()` read the switches too. The test bar shows which
settings are off. Checked in desktop Chrome with `?phone=1&skip=lights,tone`: the game loads and
the ACES colours are back.
