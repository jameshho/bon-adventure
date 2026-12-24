# Speed round 2: far plushes and far animals (24 December 2026)

Follows [round 1](../speed-20261223/README.md). Not yet reviewed by the user, not published, **not measured on a phone or in the web build**:
"phone" is the phone's settings on the Mac (`VT_PHONE=1 VT_NEARBY=1`, 844 × 390).

## Hitches while walking

Two streets at 9 m/s, before and after in turn, 3 pairs, with the script profiler on.

| | Before | After | Where |
| --- | --- | --- | --- |
| Plush characters giving up or getting back their meshes, in frames that hitched | 21–65 ms, 10 to 12 times per walk | **4 ms at most** | `far_plush_meshes.gd`, `sculpt_cache.gd` `save_next()`, `load_next()`: a few meshes per frame (2.5 ms) |
| Frames in which scripts took over 20 ms | 19, 26, 25 | **10, 11, 10** | |
| Frames over 40 ms | 17, 13, 15 | **5, 6, 9** | |

A plush coming back still appears whole, long before it is drawn (45 m); nearer than 50 m, after a jump across town, it comes back at once as before.
`area_vocabulary.gd remove()` now looks at each word place once; in these runs it took 3.1–4.2 ms before and 2.4–3.2 ms after per building leaving: a small gain.
**Not better:** the longest single frame of a walk (95, 60, 74 ms before; 132, 101, 94 ms after). Of the longest ones, some load the next building's file (45–58 ms, `nearby_units.gd prepare()`),
others hold almost no script time; what the engine does there (first drawings are likely) was not established. The third pair of runs shows both kinds before the change too.

## Zoo and farm animals: a lighter far version

`tools/animal_far.gd` adds a second, shorter list of triangles over the same points to each clay animal's mesh files; the engine takes it when its error is
under a third of a pixel. 25 animals: 921,567 triangles near (unchanged), 197,467 far.

| View | Triangles before / after, phone | Mac |
| --- | --- | --- |
| Farm | 582,830 / **343,274** | 773,022 / **532,890** |
| Zoo | 438,528 / **354,206** | 483,689 / 481,091 |
| Shops west | 345,183 / **233,445** | 555,648 / **403,084** |
| Restaurants street | 389,547 / **303,931** | 400,082 / **351,232** |
| Home street | 412,256 / **393,302** | 624,395 / **542,371** |

The seven other views are unchanged. Draw calls are equal or lower everywhere. **Download: 50.71 → 50.26 MB** (estimate): eyes were saved with three points per triangle and now store each point once.

Why nobody sees the swap:
- Near, nothing changed: every corner of every triangle has the same place, normal, colour and bones as before (compared for all 117 changed files).
- Where the far version comes in (3 to 46 m on a phone, about twice that on the Mac), it changes 4.4 % of the animal's points (worst 9.8 %) by over a tenth; moving the camera a third of a
  point changes 15.6 %. [`swap_pictures.gd`](swap_pictures.gd); [swap.jpg](swap.jpg): each animal at that spot, near version left, far version right, enlarged.
- [same.jpg](same.jpg): farm and zoo on the phone, farm and shops on the Mac, before left, after right. In 24 pictures at most 0.04 % changed, but for moving animals and water at the spawn and the lake.
- Pictures are of standing animals. Walking uses the same points and bones, but was not photographed.

Gorilla (almost nothing saved), deer, giraffe and panda keep more: their painted specks would have moved.

## The frame limit always comes back

`scripts/core/frame_limit.gd`: the limit is lifted for a loading screen and bound to it. It comes back when loading ends, is broken off or the town goes away, after the last of several screens;
a limit set meanwhile stays.

## Checks

- [`verify.gd`](verify.gd): 16 checks, 0 failures.
- [Far plushes](../far-unit-freeing-20261126/verify_plush.gd) 14 of 14 (walking back fast, none is bare in sight), [freeing buildings](../far-unit-freeing-20261126/verify.gd) 43 of 43,
  [closed doors](../closed-buildings-20261214/verify.gd) 231 of 231, [round 1](../speed-20261223/verify.gd) 32 of 32.
- `run_checks.py`, 17 checks (start, tutorial, clicking, words, zoo feeding, zoo vehicles, barn, hen house, farm flock, plushes, journal, NPCs...): all pass.
- Not checked: a phone, a browser, the full suite.
