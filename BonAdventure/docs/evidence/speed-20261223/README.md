# Speed round: doors, arriving buildings, start (23–24 December 2026)

Script changes only: no scene, picture, model or sound changed. Not yet reviewed by the user, not published, **not measured on a phone or in the web build**.

## What changed

| What the player feels | Before | After | Where |
| --- | --- | --- | --- |
| Coming out of a closed-door building | 1.17 s (24 times, 1.16–1.22) | **0.80 s** (24 times, 0.75–0.84) | `closed_buildings.gd`, `loading_entrance.gd`: the screen darkens while the door swings, not after it |
| Going into one, first time | 1.75 s (12 times, 1.05–2.61) | **1.41 s** (12 times, 0.80–2.01) | `closed_buildings.gd`: no 30 pictures a second limit behind a loading screen |
| Going into one again | 1.41 s (12 times, 1.03–2.02) | **1.06 s** (12 times, 0.77–1.51) | same |
| A building arriving as you walk: longest frame | 33–47 ms (average of 6 buildings) | **18–29 ms** | `reference_world_layout.gd` (a set, not a list search), `render_culling.gd` `add_parts()` and `main.gd` `add_unit()` over more frames |
| A building leaving as you walk: that frame | 15–23 ms | **11–17 ms** | `main.gd` `_free_slowly()`, `modular_town.gd`, `indoor_visibility.gd`, `render_culling.gd` |
| Play to walking | 16.1 s (4 runs, 14.6–16.9) | 15.3 s (4 runs, 14.1–16.5) | `app.gd`: no limit behind the loading screen. The runs overlap: a small gain at best |

How: the phone's settings on the Mac (`VT_PHONE=1 VT_NEARBY=1`, 844 × 390), before and after in turn, because other programs kept the
Mac busy (load 10–12). Doors: 3 pairs of runs, 4 buildings, twice each. Buildings: [`time_units.gd`](time_units.gd), 4 pairs, the quickest of 3 rounds each;
the ranges are the averages of the quickest and the slowest run.

Walking two streets at 9 m/s, 3 pairs: frames over 40 ms 54, 54, 47 → 44, 48, 42; over 60 ms 33, 22, 30 → 23, 22, 19. Fewer, not gone: see below.

## Nothing looks different

Draw calls and triangles are the same in 12 views, phone and Mac (at most 2 draws and 60 triangles apart, moving animals).
24 pictures compared point by point: under 0.05 % changed, except at the spawn and the zoo (up to 0.73 %), where animals walk.
[same.jpg](same.jpg): before left, after right.

| View (phone settings) | Draws before / after | Triangles before / after |
| --- | --- | --- |
| Spawn | 627 / 627 | 327k / 327k |
| Zoo | 442 / 442 | 682k / 682k |
| Farm | 512 / 514 | 764k / 764k |
| Home street | 629 / 629 | 500k / 500k |

## Measured, not a problem

Title about 0.4 s after the engine is up. Saving 0.4–1.1 ms per file. Journal, map, settings and word card show within 2 frames. Scripts take 1.0–1.3 ms a frame.
Estimated download 49.5 MB (limit 56, `tools/weight_check.py`).

## Tried and taken out

Remembering which words have a sound (`sound.gd has_voice()`, 4 ms of each tapped word): reading the folder took 51 ms at the first word, worse than what it saved.

## Still slow, in order

1. Far plush characters giving up and getting back their meshes while you walk: 25–48 ms frames (`far_plush_meshes.gd`, `sculpt_cache.gd`): one mesh per frame instead of a whole character.
2. Loading the next building's file: 41–68 ms in one frame (`nearby_units.gd prepare()`): only smaller building files help.
3. Zoo and farm: 682k and 764k triangles on the phone, 1.2 million on the Mac at the farm (budget 350k).
4. Starting: about 6 s of it is the graphics driver preparing shaders.

## Checks

- [`verify.gd`](verify.gd): 32 checks, 0 failures, twice (buildings leave at once, are all freed and come back whole; doors; frame limit back).
- [Closed doors](../closed-buildings-20261214/verify.gd): 231 of 231 with the phone's settings, 53 of 53 on the Mac.
- [Freeing far buildings](../far-unit-freeing-20261126/verify.gd): 42 of 43. The one that fails compares video memory, which is 0 MB without a window (`--headless`).
- `run_checks.py`, 15 checks (start, saved place, tutorial, interaction, buildings, NPCs, saves, vehicles, launcher, day and night, exits, unstuck): all pass.
- Not checked: a phone, a browser, the full suite. The checks ran on a copy without the other agents' work of the same evening.
