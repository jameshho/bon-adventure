# Keeping it light: where the weight is, and the budget (22 Dec 2026)

Read-only audit. Godot was not started, nothing was deployed, no phone was used.
**[M]** = measured today from files. **[D date]** = copied from a project document of that date.
**[E]** = estimate. MB = 1,000,000 bytes.

Builds looked at:
- **Live build:** local copy of `origin/gh-pages`, commit `03ff7bf1`, published 15 Dec 2026 from `ae49efb3`.
- **Project now:** `main` at `fdd6f252`, 22 Dec. It is newer than the live build (school refresh, new sheep,
  storybook colours, planting) and has not been exported, so its exact download size is unknown.

## 1. Where the weight is

### Download, live build [M]

| Part | Raw | gzip -6 | Notes |
| --- | ---: | ---: | --- |
| `index.pck` (game content) | 55.67 | 50.09 | barely shrinks further |
| `index.wasm` (Godot engine) | 39.51 | 10.11 | byte-identical in the 1 Dec and 15 Dec builds |
| Voice pack, Spanish | 7.51 | not measured | en 6.96, zh 6.86; only the learned language downloads |
| `index.js`, page, icons | about 0.6 | | |
| **First visit** | **about 103** | **about 68** | 68 assumes the host gzips the pck. README says so; not checked today |

Pack history: 91.4 [D 24 Nov] → 51.4 (1 Dec build [M]) → 53.6 [D 14 Dec] → 55.7 (15 Dec [M]).
It grew 4.3 MB in the two weeks to 15 Dec.

### Inside the live pack: 3,839 files, 55.3 MB [M]

| Group | MB | Share |
| --- | ---: | ---: |
| Town scenes (`base` alone is 6.0) | 15.5 | 28% |
| Walking zoo animals (`clay_meshes/*_rig`) | 13.9 | 25% |
| Music, 8 tracks | 6.05 | 11% |
| Unrigged hen, chick, rooster, monkey | 5.3 | 10% |
| Scripts | 3.3 | 6% |
| Loading-screen pictures, 4 | 2.1 | 4% |
| Old sheep | 1.85 | 3% (the new sheep is 0.42; next build saves about 1.4) |
| Other images | 1.7 | 3% |
| Fonts / other sounds / everything else | 0.8 / 0.7 / 4.2 | 10% |

**Animals are 21 MB, 38% of the pack.**

Next build [E]: about 55-56 MB. The town scenes grew about 8% under the same compression since 15 Dec,
and the sheep shrank by about the same amount.

### Shapes [M, counted from the mesh files, all parts of the model]

| Model | Triangles | File MB |
| --- | ---: | ---: |
| **Chick** (0.4 town units tall) | **141,684** | 1.52 |
| **Rooster** | **137,632** | 1.51 |
| **Hen** | **116,476** | 1.28 |
| **Monkey** | **91,897** | 1.00 |
| Golden retriever (walking) | 72,002 | 1.40 |
| Other walking animals | 21,790 to 55,419 | 0.38 to 1.01 |
| New sheep (21 Dec) | 15,736 | 0.25 |

- None of these animal files has a simpler far version ("lods"). The plush characters do.
- The farm lawn holds a hen, a chick and a rooster; the hen house beside it holds 3 hens and 2 chicks
  (`smaller-flock-20261215/verify.gd`). Together: 4 hens + 3 chicks + 1 rooster = **about 1.03 million
  triangles**. How many are in view at once was not measured. A typical phone view draws 0.18 million
  [D 15 Dec].
- **The phone speed test never visits the farm** (street, bedroom, mahjong yard, zoo, flight), so this
  spot has no reading at all.
- Characters: Sam 79,504, Sunny 94,480, Poppy 66,624 triangles [D 22 Dec].

Buildings, inside scene [M]: base town 385,510 triangles / 14.8 MB raw; school 168,289 / 4.5; restaurants
137,733 / 2.7; supermarket 107,982 / 2.7; every other building is under 75,000 / 1.8.

### Pictures and sound [M]

- The game has almost no textures: 21 imported images, largest 1530 x 724.
- **15 of the 21 are packed as lossless copies larger than their source files: 3.24 MB packed against
  0.38 MB on disk.** The four loading pictures alone are 2.11 against 0.21. Cause: `compress/mode=0`.
- Music: 339 s, mono 44.1 kHz, 6.05 MB packed.
- `docs/` is 1.2 GB on disk. It is excluded from the export, so players never download it.

### Unused files

- The export filter leaves out docs, tools, screenshots, voice and the unrigged copies of 20 animals.
- One gap: `clay_meshes/sheep/` (0.17 MB) is still packed although the town now uses `sheep_rig`.
- The live branch still carries `test-flight/` and `test-ground/`, two whole old builds of about 113 and
  115 MB. Players do not download them, but every deploy carries them.

### Memory, speed, drawing: documents only

| What | Value | Source |
| --- | --- | --- |
| Page memory, town at home | 412 MB (never shrinks) | desktop Chrome [D 1 Dec] |
| Page memory, phone | 495 MB on foot; up to 594 after flying | iPhone [D 6 Dec] |
| Graphics memory, phone | 301 MB on foot, finished; page died at 310-335 while buildings arrived | iPhone [D 6 Dec] |
| Frame time, phone, cool | 17-19 ms on foot (60 fps) | iPhone round 9 [D 6 Dec] |
| Frame time, phone, warm | about 25 ms after a minute | iPhone [D 6 Dec] |
| Draw calls, phone settings | mean 377; worst 716 on foot (home street), 757 in the air | Mac [D 15 Dec] |
| Triangles, phone settings | mean 179,000; worst 341,000 (home street) | Mac [D 15 Dec] |
| Building arrival, worst frame | 58-396 ms, hospital worst | Mac [D 9 Dec] |
| First open to playable, phone | 59.5 s baseline; 9 s in a later round (probably cached) | iPhone [D 5 Dec] |

**No phone numbers exist after 6 Dec.** Everything since then is unmeasured on a phone: the 30 fps cap,
80 m view, no lamps, merged buildings, baked light, closed doors, outdoor dressing and new characters.
The only later evidence is the owner's words: "still a lil laggy" (between 9 and 11 Dec), then "this feels
better" for the first closed-door buildings (14 Dec).

## 2. Offline, updates and saves

From reading the live build's own page and worker files. **Not tried on a device.**

1. **The first visit does not make the game playable offline.** The offline worker is registered only
   after the game has started (`index.js` `start` → `installServiceWorker`). Its install step stores seven
   small files. The two big ones are stored only when they pass through it, which is on the *second*
   online opening. That opening may download the game again if the browser has not kept it.
2. **An update can remove offline play.** When a new worker takes over it deletes the old store, while
   its own holds only the small files. After "Not now", a next launch without internet should show the
   offline page although the old game was complete the day before.
3. **Opening the plain site address offline fails** even when everything is stored: the worker keeps
   `index.html`, not `/`. The installed icon starts at `./index.html`, so it is not affected.
4. **Every update downloads everything again**, about 60 MB compressed, including the unchanged engine
   (10 MB compressed).
5. Already recorded, still open (README, P2, 14 Dec): the worker failed to register on the live site in
   the app's built-in browser. Cause unknown. Check this first in Safari and normal Chrome.

Saves:
- Each save is written at once through a temporary file, a damaged file is copied aside, and the browser is
  asked to keep the storage (`save_store.gd`, `app.gd`).
- Profiles survived reloads in a desktop browser [D 12 Nov]. An installed phone app was never checked.
- Saves are separate from the game store, so updates do not touch them.
- **There is no way to copy a save out.** Clearing the site's data, or changing phone, loses all progress.

## 3. Already tried: do not propose again

| Idea | Outcome |
| --- | --- |
| Shorter view distances for everything | More draw calls near the player (5 Dec) |
| Rounding view ranges, larger batch cells | No gain on the phone, flight worse (5 Dec) |
| Drawing each material once ahead, natively | Dropped 26 Nov; replaced by warm-up and shader catalogue |
| All detail levels on characters | +39 MB graphics memory and a phone crash; one level kept (6 Dec) |
| Sharper textures at an angle | Pointless: the town is plain colours |
| Low/High graphics choice | Removed 23 Nov; one setting for all, phones get lighter values |
| Interactive or extra static grass | Removed 28 Oct |
| Limiting the character cache | Skipped: building arrivals become about 3x slower |
| Shrinking town meshes to cut the download | Vertices fell by two thirds, download did not (14 Dec) |

Done and working: shared materials, merged buildings, vehicles and doors, freeing far buildings, at most 4
buildings on phones (8 elsewhere), closed doors, baked room light, direct drawing, half-resolution 3D,
sleeping scripts, one voice pack per language, unused animal copies left out.

## 4. Budget for new art and features

Set from what the phone survived and what the town already does.

| Item | Limit | Today |
| --- | --- | --- |
| Game pack | **56 MB hard, 48 MB goal** | 55.7 |
| Growth per commit | 0.5 MB unless something else shrinks | |
| First visit, compressed | 68 MB hard, 60 goal | about 68 |
| Voice pack per language | 8 MB | 7.5 |
| Graphics memory, phone | 300 MB peak | 301 [6 Dec] |
| Page memory, phone | 500 MB after 15 minutes | 495-594 [6 Dec] |
| Frame time, phone | 95% of frames within 33 ms (30 fps); none over 100 ms while walking | unknown since 6 Dec |
| Draw calls, phone settings | 400 average, 750 in any view | 377 / 757 |
| Triangles per view, phone settings | 200,000 average, 350,000 in any view | 179,000 / 341,000; farm unknown |
| One animal, all parts | 40,000; under knee height 15,000 | up to 141,684 |
| One character, all parts | 80,000, with one simpler far version | 66,624-94,480 |
| One small prop | 2,000 | not counted |
| One building's inside | 110,000 triangles, 2.7 MB raw | school and restaurants over |
| Texture size | 512 px; 1024 for one full-screen picture; no new full-colour surface textures | |
| New material kinds | reuse a shared finish; rebuild the shader catalogue if one is added | |

Existing items over a limit go on a named exception list. They may shrink, never grow.

## 5. Checking it automatically

**Before each commit, no Godot, a few seconds.** A new `tools/weight_check.py`:

- Triangles, vertices and bytes per animal and per building, read straight from the saved files. A
  prototype read every town scene and animal mesh in **1.4 s** [M]: `mesh.py` in this folder. It needs the
  `zstd` command for compressed files; missing `zstd` must be a clear failure, not a pass.
- Any image over the size limit, or imported lossless and larger than its source.
- Files the export would pack that no scene or script names (catches the leftover sheep).
- Estimated pack size and the change against the last recorded value.
- The existing pre-commit hook already guards `dev_focus.txt` and can call this too. Start as a warning,
  then block once the exception list is agreed.

**At deploy.** `deploy_web.py` already prints sizes and refuses files over 100 MB. Add: fail over the pack
budget, and print the pack by group (`pck.py` in this folder does this).

**Before a release, with Godot, minutes.** Draw calls and triangles over the fixed set of 24 views from
`outdoor-dressing-20261215`, with phone settings, plus the farm. Compare with the limits above.

**By hand, on the phone.** `?perf=tour` gives frame time and memory. Files cannot tell these. Add the farm
as a stop, and run it once per release.

## 6. Improvements, in order

| # | Change | Expected gain | Size | Risk |
| ---: | --- | --- | --- | --- |
| 1 | Weight check before commits | stops growth; names every heavy model | small | none for the game |
| 2 | Lighter hen, chick, rooster, monkey with the same shape, using the simplifying step the walking animals already had | 2.5-3.7 MB [E]; farm about 1.03 M → 0.25 M triangles [E] | small-medium | look must be compared close up |
| 3 | Import the 15 lossless pictures as compressed ones | up to 2.8 MB, 5% of the pack [E from source sizes] | small | check logo and avatar edges |
| 4 | Offline store that finishes on the first visit, keeps the old game until the new one is complete, answers the plain address, and reuses the unchanged engine | real offline play; about 10 MB less per update | medium | a faulty worker can hold players on an old build: test on a separate address |
| 5 | One phone speed run on the current build, with the farm added | the first phone numbers since 6 Dec | small, needs the owner | none |
| 6 | Copy a save out and back in | progress survives a cleared browser or a new phone | small-medium | must never overwrite without asking |
| 7 | Music in a tighter format (about 64-80 kbit/s) | 2.7-3.3 MB [E] | small | loops need a listen; decoding cost on phones unknown |
| 8 | One simpler far version for each walking animal | fewer triangles at the zoo; a little more memory | medium | all levels at once crashed the phone, so one only |
| 9 | Split the pack: rarely changing art and music apart from town and scripts | updates about 60 → 25-30 MB [E] | large | loading order; do after 4 |
| 10 | Remove the two old test builds from the site branch | about 228 MB less per deploy; nothing for players | small | owner's yes needed |

Items 2, 3 and 7 with the sheep saving bring the pack from 55.7 to about 45-48 MB [E].

## 7. Not checked

- Any phone, browser or running game. Frame time, memory and draw calls are all from documents.
- The true size of the next build (needs an export).
- Whether the live site sends the pack compressed (network was off limits).
- The offline findings in practice, and saves on an installed phone app.
