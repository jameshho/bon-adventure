# Art standard: the look, the checklist, and what to fix first (22 Dec 2026)

Audit of commit fdd6f252. Steps 1 to 3 of section 5 were built the same day ([pictures](../evidence/soft-furniture-20261222/README.md)):
chairs, desks, street benches and the journal's fruit. Their scores and rankings below are from before.

**How it was judged.** About 200 existing pictures (20 contact sheets), mostly from 9 Nov to 22 Dec, plus a
few new ones from a temporary worktree (removed). Scores are one reader's visual judgement. Not every room
was seen: the hospital's upper floors, the police back rooms and the Mystery House rooms were barely
covered, and older pictures (marked "old") may not match today's game. Nothing was checked on a phone.

Picture paths are relative to `~/Documents/Projects/apps/bon-adventure/BonAdventure/docs/evidence/`.
A bare file name is in the same folder as the picture before it.
Paths starting `proto/` were trial pictures and scripts, not kept; what they led to is in the shared kit.
Triangle and object counts come from loading every file in `scenes/town/` headless; they are stored
counts, before the game's runtime trimming (`render_culling.gd` lowers round shapes and hides far things).

## 1. The look, and a standard to check against

**The look in one paragraph.** A sunny picture-book toy town. Characters and animals are soft clay plush:
round from every side, few features, warm pastel colour, one gentle light from above. Buildings are simple
cream boxes with one strong accent colour each and a big readable Spanish sign. Ground is soft mottled
green, slate road, pale paving. No outlines in 3D (BonBon keeps hers), no photo textures, no shine.
**The gap:** the characters live in a clay world, the furniture, vehicles and small goods around them are
sharp cardboard boxes. That mismatch, more than any single model, is what reads as "behind".

**Colours in use** (`scripts/core/game_palette.gd`; ground from `shaders/*.tres`)

| Role | Hex |
| --- | --- |
| Walls / trim / base band | `f2e6cf` / `fbf5ea` / `c9b79c` |
| Wood / dark wood / iron / flat roof | `b97f4a` / `7a4a22` / `33454d` / `5b6670` |
| Street lamps, bins, bench feet (23 Dec 2026) | `2c62b0` |
| Coral (light, main, deep) | `ffc2b5` `e0614f` `b8463a` |
| Rose | `f9c6cf` `e07a96` `b44a6a` |
| Sky | `a9d8f5` `3d93d6` `2a6aa8` |
| Meadow | `bfe6a3` `52b046` `2f8a3a` |
| Teal | `b2ecdf` `3a8f9e` `16536a` |
| Grass (base, lush, dry) | `8cbf6a` `74ad57` `b5cc78` |
| Road / paving / sand | `586b6e` / `d2cbb7` / `e3c993` |
| UI card / ink / cream | `dff3f4` / `16536a` / `fdf4e3` |

Reality check: `materials/palette/` holds 2,501 material files with 2,254 different plain colours. The
palette is a good rule that most props do not follow yet.

**The checklist** (pass or fail for each object)

| # | Rule | Check |
| --- | --- | --- |
| 1 | **Colour:** from the palette; at most 3 colours plus one small accent per object. Food keeps its real colour | nearest palette colour within 0.06 OKLab (`palette_snap.gd`'s limit), except food, flags, animals |
| 2 | **No knife edges** on anything the player can touch, hold, sit on or click. Edge radius: 15-20 % of the thinnest side for wood and metal, 35-45 % for cushions and toys. Walls, floors, kerbs may stay sharp | look at the silhouette corner at 2 m |
| 3 | **Smooth shading:** no visible flat facets on round things (fruit, lamps, domes, rocks) | no hard triangles at 2 m |
| 4 | **Chunky proportions:** legs taper, nothing thinner than 0.04 m, parts slightly fatter than real | side view |
| 5 | **Roughness** 0.82 default, 0.6-0.75 for painted wood and plastic, 0.35-0.5 only for metal and glazed ceramic. Metallic 0 except real metal parts | already true for 1,645 of 2,501 materials |
| 6 | **No outline** in 3D (BonBon excepted) | - |
| 7 | **Light:** no sun shadows; soft contact shadow under movable things; warm shade, never grey or black | black is `33454d` at darkest for large areas |
| 8 | **Texture:** none on objects. Ground, paving and road use their procedural shaders. Pattern = geometry or vertex colour | no new image files |
| 9 | **Scale:** seats 0.55-0.65 m, tables 0.85-1.06 m, doors as the shared door scene; hand-held goods 1.5-2x real size so a word can be read by its shape | compare with a chair |
| 10 | **Detail by distance:** within 3 m silhouette + 2-4 secondary parts + 1 small touch; 3-15 m silhouette + main parts; beyond 15 m silhouette and colour only | step back and check nothing flickers |
| 11 | **One mesh, one or two materials per object** (colours in the vertices) so the game can batch copies | `MeshInstance3D` count |

**Triangle budgets** (stored)

| Class | Target | Hard limit |
| --- | --- | --- |
| Small goods (fruit, cup, book) | 80-300 | 600 |
| Seats, tables, lamps, bins | 200-500 | 800 |
| Large furniture, appliances | 300-900 | 1,500 |
| Feature prop (one of a kind) | 1,000-2,500 | 4,000 |
| Road vehicle | 2,500-4,000, at most 5 materials + wheels | 6,000 |
| Tree / shrub | 300-900 / 100-300 | 1,200 |
| Plush character | as now (9 = 66,624 together) | no increase |
| Clay animal | 10,000-15,000 (the new sheep is about 15,700) | 16,000 |

**Detail is upside down today.** A dining chair is 72 triangles; an olive, a meatball or an ice-cream scoop
is stored at 4,224, an office chair at 16,112. Runtime trimming hides part of this cost, but the effort
went into things nobody looks at. There is room in the budget to round the big things.

## 2. Scores by area and object family

5 = meets the standard, 3 = acceptable but plain, 1 = clearly behind.
Effort: S = one script or prefab, one bake; M = several; L = a series of steps.

### Characters, animals, plants

| Family | Score | What is off | Evidence | Fix | Cost | Effort |
| --- | --- | --- | --- | --- | --- | --- |
| Nine plush characters | 5 | Nothing to do; waiting for the owner's review of the last five | `storybook-characters-20261222/all-nine-before-after.png` | None (decision stands) | 0 | - |
| Clay zoo and farm animals | 5 | Best art in the game. Heavy: 46 MB on disk, the largest part of the download | `zoo-zones-20261112/plains.png`, `sheep-in-game-20261221/farm.jpg` | Lighter copies, same shapes | saves download | M |
| Crab, older animals | 2 | Faceted, stick legs, bulging eyes | `coast-20261029/crab.png` (old) | Round body, tapered legs | +300 tris, 0 materials | S |
| Trees, shrubs, hedges | 4 | Good round lobes; a few lobes look like stuck-on discs; birch very thin | `road-lines-20261216/after-walk-east-shops.jpg`, `town-pass-d-20261216/before-bridge.jpg` | Nudge birch lobes only | 0 | S |
| Indoor pot plants | 3 | Three styles (round topiary, faceted leaves, tall cactus-like) | `school-refresh-20261221/after_classroom.jpg`, `home-expansion-20261112/inside-study.png` | Two shared plants | about 0 | S |
| Rocks | 2 | Sharp low-poly gems on the beach, smooth ones in the zoo | `coast-20261029/boulders.png` (old), `zoo-zones-20261112/savanna.png` | Use the zoo rock everywhere | saves tris | S |

### Outdoors

| Family | Score | What is off | Evidence | Fix | Cost | Effort |
| --- | --- | --- | --- | --- | --- | --- |
| Roads, paving, grass | 4 | Clean. Large empty lawns behind shops | `road-lines-20261216/after-air-bakery.jpg` | Leave | 0 | - |
| Park benches (16) | 1 | Four plain planks, one brown, back is one slab | `road-lines-20261216/after-walk-east-shops.jpg`, `town-pass-d-20261216/before-seat3.jpg` | Slats and iron feet (built and tested, section 4) | measured +5 draws, +1,440 tris in a street view, +15 KB | S |
| Picnic tables, log, farm gate, gazebo deck | 2 | Raw boxes; the farm gate sign is a blank green slab from behind | `town-pass-d-20261216/before-picnic2.jpg`, `before-farmgate.jpg`, `before-log.jpg` | Rounded kit planks | +2,000 tris in all | S |
| Street lamps, bins, bollards, fences | 3 | Readable, lamp head is a black box | `outdoor-dressing-20261215/after-air-bakery.jpg` | Rounded lamp head | +100 tris each | S |
| Bridge, statue, swan boats, zoo gate | 4 | Attractive. Statue finer than its surroundings (owner's choice) | `town-pass-d-20261216/before-bridge.jpg`, `before-statue.jpg` | Leave | 0 | - |
| Playground | 3 | Good colour; thin tubes, flat platforms | `town-pass-a-20261216/walkthrough-playground-00.jpg` | Thicker tubes, rounded seats | +1,500 tris | M |
| Coast and island | 3 | Flat plank pier, bare | `coast-20261029/shoreline_wide.png` (old) | Rounded planks, posts | +600 tris | S |

### Vehicles

| Family | Score | What is off | Evidence | Fix | Cost | Effort |
| --- | --- | --- | --- | --- | --- | --- |
| Cars, police car, taxi | 2 | Folded-paper bodies, realistic grilles; no clay softness | `home-expansion-20261112/inside-garage.png`, `cleanup-shops-2-20261216/after-bakery-front.jpg` | One rounded toy body shared by car, taxi, police | 3,000 tris, fewer parts (a car is 65 pieces) | L |
| Fire truck, bus, ambulance, truck | 2 | Detailed boxes, 147-296 pieces each | `road-lines-20261216/after-walk-north-street.jpg` | Same method, after the car | fewer draws | L |
| Scooter | 4 | The only vehicle in the game's style: the model to follow | `scooter-20261109/preview-parked-three-quarter.png` | Round the foot plate | +32 tris | S |
| Plane, helicopter | 3 | Fine at distance | `small-plane-20261123/cockpit.png` | Leave | 0 | - |

### Building outsides

| Building | Score | What is off | Evidence | Fix | Cost | Effort |
| --- | --- | --- | --- | --- | --- | --- |
| Shop row (bakery, clothing, electronics, sports) | 4 | Consistent and cheerful; flat sign faces | `cleanup-shops-2-20261216/after-bakery-front.jpg`, `cleanup-shops-20261216/after-electronics.jpg` | Rounded sign boards | +44 tris each | S |
| Mystery House | 5 | Strongest silhouette in town | `town-pass-c-20261216/after_mystery_front.jpg` | Leave | 0 | - |
| Chapel | 4 | Good | `shared-doors-20261215/chapel_outside_three_quarter.jpg` | Leave | 0 | - |
| Taqueria, Alta Cocina, Pizza and Burger | 4 | Good; burger front is long and thin | `closed-buildings-20261214/restaurants_2_front.jpg`, `exterior-leisure-20261215/ext_after_burger_1_eye.jpg` | Leave | 0 | - |
| Barn, hen house | 4 | Good; hen house is a plain red box | `town-pass-c-20261216/after_hen_house.jpg` | Trim boards | +100 tris | S |
| Supermarket, furniture store | 3 | Long and low; tiny MUEBLES sign | `exterior-shops-20261215/after-furniture-eye.jpg` | Larger sign, awning | +200 tris | S |
| School, police | 3 | Clean; long blank walls | `school-refresh-20261221/after_front.jpg`, `road-lines-20261216/after-walk-police.jpg` | Leave for now | 0 | - |
| Bank | 2 | Beige on beige, grey sign: no accent family | `cleanup-shops-20261216/after-bank.jpg` | Accent colour, awning | +300 tris | S |
| Airport, control tower | 2 | Flat beige slab, thin sign, empty front | `closed-buildings-20261214/airport_2_front.jpg`, `tower-deck-20261112/far_south.png` | Sky accent, canopy, columns, planters | +800 tris | M |
| Hospital | 2 | Grey-beige block, small sign, faint red cross | `closed-buildings-20261214/hospital_2_front.jpg` | Accent bands, big cross, canopy | +500 tris | M |
| Warehouse | 3 | Grey on purpose; fits | `warehouse-20261114/front-wide.png` | Leave | 0 | - |
| **Home** | 2 | The first building a player sees is a blank cream wall with a broken orange skirting | `road-lines-20261216/after-walk-home-street.jpg`, `ui-views-20261215/hud-town-1280x800.jpg` | Shutters, window boxes, porch posts, one clean base band | +1,500 tris, 0 materials | M |
| Backs and sides | 3 | Plain but finished | `exterior-sides-20261215/after-*.jpg` | Leave | 0 | - |

### Building insides

| Room set | Score | What is off | Evidence | Fix | Cost | Effort |
| --- | --- | --- | --- | --- | --- | --- |
| Electronics | 5 | Rounded pastel goods, clear zones: **the target for every shop** | `electronics-makeover-20261118/after-overview.png`, `shops-polish-20261123/after-electronics-appliances.png` | Leave | 0 | - |
| Supermarket | 4 | Rich and rounded goods; box counters | `supermarket-layout-20261118/1-entrance.png` | Later: counter edges | small | S |
| School library | 4 | Warm, colourful | `library-signs-20261117/after-doorway.png` | Chairs | in the first step | S |
| Rest of the school | 3 | Good colour; box chairs, bare floors | `school-refresh-20261221/after_reading_room.jpg` | Chairs and desks | in the first step | S |
| Bakery, taqueria, burger | 3 | Cheerful; square chairs (55, their own models) | `shops-polish-20261123/after-cafe-left-tables.png`, `interiors-restaurants-barn-airport-20261215/after_taqueria_from_door.jpg` | Kit chair in three colours | +350 tris each | M |
| Alta Cocina | 3 | Good bar and floor; kitchen is blank blocks | same folder, `after_alta_bar.jpg`, `after_alta_kitchen_b.jpg` | Kitchen fronts, knobs, handles | +1,500 tris | M |
| Barn, chapel, Mystery hall | 4 | Good timber and glass | same folder, `after_barn_from_east_corner.jpg`; `shared-doors-20261215/chapel_nave_to_altar.jpg` | Leave | 0 | - |
| Airport, police | 3 | Flat blue slab seats; empty cell | `town-pass-c-20261216/after_airport_gate.jpg`, `after_police_cell.jpg` | Rounded gate seat (35 seats) | +100 tris each | S |
| Bank | 3 | Blocky sofas | `town-pass-c-20261216/after_bank_sofas.jpg` | Store sofa | about 0 | S |
| Furniture store | 3 | The better sofa and bed models are still sharp slabs | `interiors-polish-20261109/after-furniture-close-sofa.png` | Rounded cushions | +60 % on those models | S |
| Hospital | 3 | Fresh colours; bare | `interiors-polish-20261109/after-hospital-entrance.png` (old) | After the chairs | - | M |
| **Home** | 2 | Huge bare walls, sharp blocks for armchairs, stools, island | `home-expansion-20261112/inside-living.png`, `inside-dining.png`, `home-plants-20261114/after-terrace.png` | Rounded seats, pictures, shelves, rugs | +4,000 tris | M |
| **Clothing store** | 1 | Dresses are pink pyramids, shoes and hats are lumps, the handbag is a crate; you cannot learn a word from its shape | `town-pass-b-20261216/before-sheet-cl.jpg`, `clothing-clerk-20261101/checkout.png`, `interiors-polish-20261109/after-clothing-close-sneakers.png` | Redraw about 12 garments | +5,000 tris | M |

### Props, signs, UI

| Family | Score | What is off | Evidence | Fix | Cost | Effort |
| --- | --- | --- | --- | --- | --- | --- |
| Chairs (146 seats in 12 buildings) | 1 | Six boxes, 72 triangles; 9 or more different versions | `school-refresh-20261221/after_reading_room.jpg`, `proto/before_reading.png` | Kit chair | +404 tris each | S, then M |
| Desks, bookshelves | 2 | Boxes | `proto/before_class_close.png` | Kit | +240 tris each | S |
| Computers, keyboards, office chairs | 2 | Black boxes; keyboard is 27 separate pieces; office chair stored at 16,112 tris | `town-pass-c-20261216/after_tower_cabin.jpg` | One mesh each | **saves** | M |
| Food (supermarket) | 4 | Rounded and clear | `supermarket-products-20261118/after-bakery-home.png` | Leave | 0 | - |
| Word pictures of old fruit | 2 | "la manzana" in the journal is a faceted lump while the shop's apple is smooth | `ui-views-20261215/journal-word-page-1280x800.jpg` | Use the shop model in the word prefab | about 0 | S |
| Sports goods | 4 | Good; sneakers angular | `interiors-polish-20261109/pass2-sports-close-balls.png` | Sneakers with the clothing | small | S |
| World signs | 4 | Large and readable; two styles (rounded icons in the library, plain slabs elsewhere) | `library-signs-20261117/after-doorway.png`, `town-pass-b-20261216/after-bakery_counter.jpg` | Round the slabs | +32 tris each | S |
| 2D screens | 5 | One clear style | `ui-views-20261215/results-1280x800.jpg` | Leave | 0 | - |
| Driving labels and buttons | 2 | Square red and yellow buttons, loose white text over the view | `vehicle-lights-20261121/town-police-car.png` (old) | `BonStyle` pills | 0 | S |

## 3. The ten weakest, in the order worth fixing

1. **Chairs and desks.** Most repeated sharp object, always beside a plush. `school-refresh-20261221/after_reading_room.jpg`
2. **Park benches.** On every walk. `road-lines-20261216/after-walk-east-shops.jpg`
3. **Clothing store goods.** The words cannot be recognised. `town-pass-b-20261216/before-sheet-cl.jpg`
4. **Home outside.** The first impression. `road-lines-20261216/after-walk-home-street.jpg`
5. **Home inside.** `home-expansion-20261112/inside-living.png`
6. **Old fruit in the journal.** Shown large while learning. `ui-views-20261215/journal-word-page-1280x800.jpg`
7. **Cars.** `home-expansion-20261112/inside-garage.png`
8. **Hospital, airport and bank fronts.** `closed-buildings-20261214/hospital_2_front.jpg`, `closed-buildings-20261214/airport_2_front.jpg`, `cleanup-shops-20261216/after-bank.jpg`
9. **Gate seats, sofas, computers, office chairs.** `town-pass-c-20261216/after_airport_gate.jpg`
10. **Restaurant kitchens and small outdoor wood** (picnic table, farm gate, log). `interiors-restaurants-barn-airport-20261215/after_alta_kitchen_b.jpg`

## 4. A repeatable way to model better props

**What exists**

- Blender 5.3.0 (build 2026-11-10) runs headless:
  `/Applications/Blender.app/Contents/MacOS/Blender -b -P script.py -- args`. Tested here for rendering.
- The sheep of 25-30 Nov (`sheep-blender-20261125/build_sheep.py`) was built from one block of numbers and
  compared with the reference each round. The approved sheep of 21 Dec (`sheep-sdf-20261221/`) was sculpted in
  Python, rendered in Blender, exported by `export_glb.py ... game`, and turned into scenes by
  `tools/build_sheep_clay.gd`. The lesson from both: numbers in code, a fixed render, side-by-side review.
- The game already has a mesh kit: `scripts/buildings/supermarket_products.gd` (`soft_box` 44 tris, `lathe`,
  `cyl`, `ball`, `dome`, `ring`, `rod`), used by `furniture_props.gd` and written into prefabs by
  `tools/build_furniture_props.gd`. The electronics goods look right because they use the soft parts. The
  chair and desk were simply never added to its list.

**Which tool when:** furniture, goods, signs and outdoor wood in the game's own kit (no import, no texture,
tiny files). Blender for free-form bodies (car, garments with folds) and for preview renders of everything.

**Proposed shared kit: `scripts/world/soft_kit.gd`,** eight parts, extending the existing one

| Part | Use | Triangles |
| --- | --- | --- |
| `soft_box` (exists) | planks, frames, drawers | 44 |
| `puff_box` (new, written and tested) | cushions, table tops, bags, appliances | 108 |
| `leg` tapered round | all furniture | 32 |
| `lathe` (exists) | lamps, pots, cups, bottles | 60-200 |
| `tube` along points | handles, rails, chair arms | 40-120 |
| `slats` | benches, crates, fences, picnic tables | 44 each |
| `cloth` (soft tapered shell) | dresses, shirts, towels, curtains | 150-300 |
| `sign_board` | world signs | 108 |

**The loop for one prop**

1. Write down the old outer size, origin, word root, click area and seat point.
2. Draw it in the kit with 3-8 parts, palette colours, inside the budget.
3. Export a GLB headless and render old and new side by side in Blender (`proto/render.py`).
   Colours look paler there than in the game; judge shape only.
4. Write it into the prefab with new child names ("Model", "Seat").
5. Look at it in the game in two rooms at eye height; read draw calls and triangles for the same view.
6. Run the check that owns its behaviour (seats: `seats_swan_boats`).

**What the test showed** (worktree at fdd6f252, desktop, 960 x 600)

| View | Draws before → after | Triangles before → after | Pictures |
| --- | --- | --- | --- |
| Classroom | 1,126 → 1,133 | 923,453 → 928,125 | `proto/before_class.png`, `after2_class.png` |
| Reading room | 204 → 208 | 106,083 → 109,959 | `proto/before_reading.png`, `after2_reading.png` |
| Nurse room | 117 → 120 | 91,601 → 93,957 | `proto/before_nurse.png`, `after2_nurse.png` |
| Street with one bench | 182 → 187 | 91,469 → 92,909 | `proto/before_street.png`, `after_street.png` |

- `proto/chairs_before_after.png` shows the three rooms side by side.
- **Trap 1:** a building step that swaps the parts of an *instanced* chair fails: on save the old parts come
  back beside the new ones (`proto/first_try_and_bench_row4.png`, rows 1-3). **Change the prefab instead.** All
  46 chairs and 12 desks then update, with no building file touched.
- **Trap 2:** the buildings still hold settings for the old chair parts, so loading prints "has vanished"
  warnings (161 with only the school loaded). They are harmless in the views taken. A later re-save of the
  five buildings should clear them; that re-save was not tested with the new prefab.
- Benches are not instances, so a step in `base.gd` works. Bake of base and school together: 15 s.
- `seats_swan_boats` passes with the new chair and desk (0 failures, 31 s).

## 5. Build order: each step ships alone

| # | Step | Files | Check |
| --- | --- | --- | --- |
| 1 | **Rounded chairs and desks**: built 22 Dec | new `scripts/world/soft_kit.gd`, `furniture_props.gd`, `tools/build_furniture_props.gd`, prefabs `chair`, `desk` | `seats_swan_boats`; `quick` suite; views of school, hospital, furniture store, bank, home study |
| 2 | Park benches: built 22 Dec | step in `base.gd`; `natural_town_layout.gd` `bench()` | seats check; street and park views; sit on one |
| 3 | Journal fruit: built 22 Dec, 15 fruits | word prefabs | journal page picture; word list unchanged |
| 4 | Clothing store goods | `clothing.gd` + kit `cloth` | each garment recognisable without its label; fitting-room check |
| 5 | Other seats: home, café, taqueria, burger, gate, library | one step per building | seats check; mahjong seats untouched |
| 6 | Home inside, then outside | `home.gd` | tutorial walk; door and doorway clearances |
| 7 | Bank, hospital, airport fronts | their own scripts | same camera before and after; signs in every language |
| 8 | Computers, keyboard, office chair as single meshes | word prefabs | draw calls must fall |
| 9 | One toy car body, then taxi and police | Blender + vehicle scenes | boarding, doors, road physics; draws |
| 10 | Lighter animals, same shapes | `tools/clay_save.gd` | difference pictures as in `clay-sizes-20261116` |

Steps 1-3, 5 and 8 need no owner decision. For each: same cameras before and after, draws and triangles in the
notes, web export size before and after, one look on the owner's phone.

### First step in detail

1. Move `puff_box` and `leg` from `proto/soft_kit.gd` into the shared kit; keep `soft_box` where it is.
2. Add `chair` (`Model`, `Seat`) and `desk` (`Model`) to `PARTS` in `furniture_props.gd`, using the shapes in
   `proto/soft_kit.gd`. Outer sizes and seat height match the old ones.
3. **Do not run `build_furniture_props.gd` as it is:** it rewrites all ten other prefabs and refits click areas.
   Add a name filter, and keep the chair's and desk's own `Interaction` and `Footprint`
   (`proto/mk_prefab.gd` does exactly this).
4. Weight: chair 72 → 476 triangles, desk 84 → 324; the two prefab files grow from 6 KB to 33 KB as text.
   No texture; vertex colours use the two materials the shop goods already share.
5. Seen in the test: school, furniture store (chair, desk), hospital desk, home study chair. Not seen clearly:
   the bank chair and hospital chairs (camera behind a wall). No web export or phone test was made.

## 6. For the owner to decide

- **Cars:** should they become rounded toys like the scooter? The current ones are detailed but in another style.
- **Home:** may the outside get shutters, flower boxes and a porch, and which accent colour?
- **Hospital, airport, bank:** which accent colour each? (Sky, teal and meadow are free of clashes nearby.)
- **Clothes:** cute and simplified, or closer to real clothes?
- The last five recoloured characters still wait for review.

## Not verified

- Thin timber frames stand over the lawns in several pictures (`cleanup-shops-20261216/after-taqueria.jpg`,
  `proto/before_street.png`). They are absent from full-town pictures, so they probably come from views taken with
  some buildings switched off. Worth one look.
- In the hospital's third-floor office a red book seems to float beside the desk
  (`proto/other_Buildings_Hospital_Floor3_Room4_Desk.png`); it may rest on something hidden.
