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
