# Flight crash on the phone (6 Dec 2026)

The user's iPhone (Safari, web build, landscape) reloads the page during the speed test's 100 m
flight (step 33 of round 5 and round 5c; the round history is in the phone-lag notes handed over
from the main session). Round 4 (no plush detail levels, 3D x0.61) finished the whole tour.
Suspects: plush detail-level (LOD) memory, memory piling up over the long tour, the 3D-scale
switching of the diagnostic steps, or the 100 m view loading many units.

## Test page

boomingpodcast.com/test-flight/ (gh-pages folder `test-flight/`; the root stays the real game).
The banner forces `?perf=tour&part=flight` (only the 40 m and 100 m flight). Version A: plush
detail levels on; version B: `?lod=0` (`sculpt_cache.gd lods_on()`, cache keys get "-nolod").
While the tour runs, `perf_tour.gd` prints a `PERF TOUR MEM` line each second (step, GPU MB,
page MB = WebAssembly memory, absent units, view distance, fps); the banner keeps them in
localStorage (`bonFlightTrail`) and, after a reload, shows "The last run stopped" with the trail
and a Copy button. The results card has a "Run version B/A next" button.

## Rounds

### Round 1 (gh-pages `9c963ae4`, 6 Dec 2026)

Code: round 5c (plush detail levels, one level; 3D x0.5 on the phone; unit-leftover merging) plus
the `?lod=0` switch and the memory trail. Native (Mac, whole town loaded from the start, so no
unit churn; hidden window, so frame numbers stale): flight-only tour, GPU 438 MB with detail
levels, 433 MB without; page (static) 654 MB both. So natively the levels cost only ~5 MB, and
memory does not grow in the flight. The phone differs: it starts with nearby units only and, at
100 m, the load reach grows to ~350 m (`vehicle_controls.gd` FLIGHT_VIEW_MAX 330 + VIEW_MARGIN
20), i.e. most of the town arrives during the flight. Main suspect: that arrival (the whole town
on the phone is what killed the page before far-unit freeing, 26 Nov). The trail's "absent
units" column will show it.

Phone, for reference: the /test-ground/ run (steps 1-31, no flight, same detail levels and x0.5) finished without a crash at GPU 301 MB, page 495 MB.

Phone, round 1 version A (iPhone 414x896 @3, opened 18:01:59 UTC): the page RESTARTED while
boarding the plane, before the flight started. Trail: 0:00 GPU 268 / page 412 / 14 units absent;
0:01 GPU 291 / 412 / 13; 0:02 GPU 311 / 412 / 12; then the reload. The teleport from the home to
the airport makes units arrive (+20 MB GPU a second) while the home-area units are still loaded:
`nearby_units.gd _process()` frees a far unit only when nothing is left to add, so after a jump
the old and the new sets are in memory together. The wasm heap did not grow (412 MB), so the
spike is outside it (GPU/WebGL buffers, JS). So the cause is not the 100 m view itself and not
the diagnostic 3D-scale switching (flight-only run has none).

Phone, round 1 version B (`?lod=0`, opened 18:09:00 UTC): RESTARTED too, a little later. Boarding:
GPU 268 → 318, page 412 → 495 (the wasm heap grew once, at 0:02), 14 → 11 absent; then "flight
40 m (settling)": GPU 318 (2 fps), 333 (10 absent, view 200 m), 325 (9 absent, view 214 m), reload.
So the detail levels are not the cause. The phone dies at about 9-10 loaded units / GPU 310-335 MB
while units keep arriving; the ground run peaked at GPU 301 MB with up to ~8 loaded (150 m reach).
Unit counts from `data/nearby_units.json` (town is ~410 x 315 m): over the map centre a 150 m reach
already holds 10 of the 19 units, 200 m holds all 19; the 40 m flight's reach is ~240 m and the
100 m flight's ~350 m, i.e. the whole town, which the phone cannot hold (26 Nov).

Fix for round 2 (`nearby_units.gd`, web only): at most `MAX_UNITS` (8; test override `?units=N`)
loaded units: when the cap is reached, the farthest loaded unit is freed for a nearer pending one
(farther by at least `SWAP_MARGIN`), else nothing more is added. Far units beyond the free reach are
freed *before* any addition, so after a jump (home → airport) the old set goes first. In flight,
distant buildings beyond the nearest 8 are absent (the flight view shows the terrain there).

### Round 2 (gh-pages `ff535762`, 6 Dec 2026)

Code: round 1 plus the unit cap above (8). The banner shows "at most N buildings"; `?units=N`
changes the cap for a test. Checked natively once, headless (no video numbers):
[`verify_cap.gd`](verify_cap.gd) 9 / 9 PASS: home (5 units) → map centre: peak 8, the nearest 8
(10 within 150 m); with the 100 m flight's view (camera far 330 m) still 8; jump to the airport:
peak 8, the airport, supermarket and clothing arrive, the far east units go. The 26 Nov
[far-unit-freeing check](../far-unit-freeing-20261126/verify.gd) headless: 41 / 42, the one
failure is its video-memory comparison, which reads 0 MB headless (not measured). Both exit 134
after quitting (a teardown mutex abort, after all results). The native flight-only speed test
does not run nearby loading (whole town loaded), so it says nothing about the cap.

Phone, round 2 version B (`?lod=0`, 10:19:59 local): FINISHED, no reload (round 1 B died at
0:07). Tour 0:46; flight 40 m 17.0 / 54.0 / 613 ms, 22 slow, 652 draws, GPU 277 MB; flight 100 m
17.0 / 28.0 / 330 ms, 10 slow, 486 draws, GPU 257 MB. Peak GPU 348 MB (0:26, units swapping as
the plane jumped to 100 m), end GPU 263 MB. 11-13 units absent throughout (6-8 loaded). The
wasm page memory grew 412 → 495 → 594 MB with the unit churn and never shrinks: a risk for long
sessions with much flying (each swap loads a scene again).

Phone, round 2 version A (detail levels on, the real setting; 10:21:51 local): FINISHED, no
reload. Tour 0:48; flight 40 m 17.0 / 28.0 / 446 ms, 9 slow, 290 draws, GPU 274 MB; flight 100 m
17.0 / 22.0 / 59 ms, 1 slow, 327 draws, GPU 257 MB. Peak GPU 357 MB, end 250 MB; page 412 → 495
MB. Seconds of 2 fps while the 40 m flight's units arrive (settling, not measured).

## Result

Cause: on the phone, flying puts the whole town (19 units) within the loading reach, and after
the boarding jump the old and new sets were loaded together; the page died at ~10 loaded units /
GPU 310-335 MB while more arrived. Neither the plush detail levels nor the diagnostic 3D-scale
switching caused it. Fix: the unit cap (8) with free-first in `nearby_units.gd`; both versions
finish the flight on the phone. Left open: buildings beyond the nearest 8 are absent from the
air; the wasm page memory still grows with unit churn (594 MB after version B's run); the arrival
seconds at 2 fps. The direct-draw export fix (main session, `tools/deploy_web.py`) was not part
of these rounds.
