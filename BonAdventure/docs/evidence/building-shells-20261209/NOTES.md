# Merged building shells, merged pieces and far stand-ins — 9 December 2026

User request (9 Dec 2026): on the phone the clothing store (and probably sports and others) showed
as a bare frame of posts and beams from the road, because each piece hid at its own size-based
distance. Asked for: whole-shell visibility, the shell merged when a building is saved, static
interior pieces merged per room when saved, and a far stand-in so the skyline has no holes.
How it works: [Merged shells and pieces](../../guides/MODULAR_TOWN.md#merged-shells-and-pieces--9-december-2026).

## What was built

- `tools/shell_bake.gd`, run by `tools/bake_unit.gd` for every unit (`VT_SHELL_BAKE=0` skips it,
  `VT_SHELL_WHY=1` prints why a mesh was left out). Every building was re-baked from the
  committed scenes and `data/shader_catalog.res` was rebuilt (111 variants, 106 saved).
- **Shell**: the outside of a building is merged into a few meshes grouped by material, then by
  lights touching them (`_bucket()`: a group grows while at most 8 lights reach it, the
  Compatibility renderer's limit). It shows to `SHELL_RANGE` 120 m (75 m on phones), where the
  view fog hides about 90%. At 60 m the swap was visible on the street.
- **Pieces**: static interior pieces are merged per runtime cell (room or area), so they still hide
  with the room. Doors, word props, interactables and anything that moves are left as they are.
- **Far stand-in**: a block in the building's colours, shown beyond `shell_range()` plus half the
  building's width. Everything else in the unit is linked to it with `visibility_parent` (HLOD),
  so the whole building swaps at once, and non-shell pieces are capped at `shell_range()`.
  `Main.remove_unit()` calls `render_culling.unlink_unit()` first, so no link is left pointing at
  a freed node.

| unit | pieces merged | meshes after (before) |
|---|---|---|
| clothing | 439 | 28 (106) |
| hospital | 1563 | 75 (321) |
| restaurants | 2001 | 54 (213) |
| school | 286 | 32 |
| sports | 108 | 9 |
| airport | 772 | 52 |
| bakery | 477 | 15 |
| bank | 225 | 14 |
| barn | 312 | 9 |
| chapel | 136 | 7 |
| electronics | 72 | 4 |
| furniture | 64 | 11 |
| home | 551 | 46 |
| library | 312 | 12 |
| mystery | 252 | 11 |
| playground | 52 | 3 |
| police | 245 | 24 |
| supermarket | 319 | 28 |
| warehouse | 377 | 20 |

## Views and draws

`views.gd`, phone settings (`VT_PHONE=1 VT_NEARBY=1`, 1560×720, 2 pm). Logs: `views_before.log`,
`views_final.log`. The pictures are `before_after_<view>.jpg` (before left, after right).

| view | before | after |
|---|---|---|
| clothing road 35 m | 396 | 311 |
| clothing road 55 m | 384 | 270 |
| sports road 35 m | 656 | 489 |
| sports road 55 m | 765 | 407 |
| clothing close | 304 | 322 |
| sports close | 348 | 368 |
| airport | 776 | 667 |
| bakery | 227 | 205 |
| bank | 303 | 302 |
| barn | 488 | 489 |
| chapel | 434 | 369 |
| electronics | 248 | 238 |
| furniture | 185 | 184 |
| home | 699 | 712 |
| hospital | 592 | 635 |
| library | 304 | 282 |
| mystery | 292 | 284 |
| playground | 423 | 385 |
| police | 288 | 310 |
| restaurants | 533 | 520 |
| school | 1120 | 766 |
| supermarket | 350 | 332 |
| warehouse | 662 | 495 |

- The road views fall 21–47%; school −32%, warehouse −25%.
- Some close-ups rise by 2–7% (hospital, police, clothing, sports, home): those merged groups
  are split by light, and a close view now draws whole merged pieces that were partly culled before.
- Close-ups look the same before and after.
- **The bare frame was never reproduced natively.** Desktop Godot in phone mode showed whole
  buildings before and after, so the bug is probably WebGL- or phone-only. The phone test on
  /test-ground/ round 13 is the real check.
- The high view over the town was dropped: at phone settings it is all fog.

## Arrival (`far-unit-freeing-20261126/time_arrival.gd`, this Mac, one run each)

add_unit total / worst frame, before → after. Logs: `arrival_before.log`, `arrival_final.log`.

| unit | round 1 | round 2 (it returns) |
|---|---|---|
| hospital | 532/230 → 761/396 ms | 356/142 → 386/135 ms |
| restaurants | 481/152 → 432/139 ms | 323/111 → 312/62 ms |
| school | 364/165 → 336/145 ms | 276/115 → 263/98 ms |
| clothing | 132/62 → 145/58 ms | 129/39 → 109/29 ms |
| sports | 156/59 → 163/61 ms | 163/73 → 138/54 ms |

- Small gains, except the hospital's first arrival, which got worse (its first frame, the scene
  hook-up). Runtime merging was not the main arrival cost.
- One run with `--prepare` after the change (`arrival_final_prep.log`) had a good first round
  (clothing worst frame 27 ms, restaurants 84 ms) but a very slow second round (restaurants
  5,595 ms, worst frame 2,048 ms). It was not re-run (one run per check) and has no "before" to
  compare with. **Open, high priority:** check returning units with `--prepare` on the phone build.

## Scene load (`load_times.gd`, headless, best of three)

Logs: `load_before.log`, `load_final.log`. Total load 64 → 64 ms, instance 73 → 61 ms.
Mesh counts fall (clothing 660 → 308, restaurants 3,114 → 1,230, airport 1,954 → 1,244); the
hospital's rise (3,493 → 3,555) because originals kept without a mesh still count.

**Download cost:** the unit scenes grow from 14.8 to 26.1 MB (with the base, 34.7 → 46.0 MB),
because the merged meshes are stored in the scenes (restaurants 1.17 → 4.73 MB, hospital 0.38 →
2.21 MB). On the web this is more to download and parse.

## Open

1. Phone check of the bare frame on /test-ground/ round 13 (high).
2. Returning units with `--prepare` (above, high).
3. Scene size: drop the kept originals' data or compress merged meshes (medium).

## Round 13 black screen and fix (9 Dec, round 14)

Round 13 (46582996) went black on the phone after the loading screen. Reproduced in desktop
Chrome with `?phone=1` on a new profile: the console filled with
`rpi->atlas_index < 0` (`reflection_probe_instance_get_texture`); `?skip=catalog` avoided it.
Cause: bc923bd8's catalogue warm-up (`unit_warmup.gd` `_indoors()`) adds a third
ReflectionProbe while the player spawns inside the home, where day_night.gd's two fill probes
are shown, and `reflection_count` was 2. The warm-up probe took a fill probe's atlas slot, that
`UPDATE_ONCE` probe was never drawn again, and the room drew black. Fix: `project.godot`
`reflection_count=3` (one more 16 px slot). Checked once on a local web build (`?phone=1`, new
profile): the tutorial opens in the lit home and the console logs no `atlas_index` errors.
Published as round 14 (gh-pages 9710c803). Not checked on a real phone by me.

## Main site builds (9–11 Dec)

The user asked for test builds to go straight to the site root (boomingpodcast.com) instead of
/test-ground/. Round 14 went there first without vertex shading (gh-pages 08ccac29); the user
found it "still a lil laggy" on the phone, so the same commit (9352968b) was rebuilt with
`project.godot`'s `force_vertex_shading.web_ios`/`.web_android` left on and published as
gh-pages 55b2b521 (11 Dec). Checked once in the built-in browser emulating an Android phone
(740×360): the start screen, character and language picks, loading, and the tutorial in the lit
home all worked; the console showed only the known `stream_peer_gzip` error and a service worker
registration error that the emulated tab raised although the worker file is served (200,
`application/javascript`). The effect of vertex shading on the lag is not measured yet.
