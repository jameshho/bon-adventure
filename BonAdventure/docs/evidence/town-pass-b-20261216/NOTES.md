# Town pass, group b (16 Dec 2026)

Units: supermarket, restaurants (Alta Cocina), burger, taqueria, bakery, sports, clothing,
electronics and furniture. Start commit 5f6ac62d. Other helpers worked on other units at the same
time; `scripts/player/seating_controller.gd` was being extended by another helper (high stools),
so seat numbers below include that change.

All runs used `VT_FOCUS=<units>` and `VT_SPAWN=none` with an isolated HOME. None of them is a
full-town run except the checks at the end (`VT_FOCUS=all`, set by `tools/run_checks.py`).

## What I looked at

- Views from about BonBon's eye height (1.1 to 1.8 m), outside and inside each unit, 31 shots
  (`verify.gd views`). Contact sheets: `before-sheet-*.jpg` (super1/super2 = supermarket,
  alta, burg, bak = bakery + sports front, sp, cl, fu). No floating, sunken, z-fighting or
  door-frame bug stood out in these. The supermarket queue rope was left alone (user decision).
- Seats: every seat-like node in my units (word chair/bench/armchair/sofa/stool/ottoman, or
  `sit_enabled`, or a name with seat/stool/bench/booth/cushion). For each real seat BonBon is put
  next to it, sits and is measured: seated, the distance from the seat point, and the facing
  (`verify.gd survey`; output in `survey_*.txt`, lines `SEAT`, `NOT A SEAT`, `SIT OK/BAD`).
- Words: for every word target in my units, whether a standing spot within 6 m has a clear
  click line to it (lines `WORD HARD`), and for each chapter, which words are missing or have
  no reachable target (lines `CHAPTER`).

Survey files:
- `survey_before.txt`: before any change.
- `survey_after.txt`: after the first fixes.
- `survey_after2.txt`: final.

The before file's reach lists are not reliable: that version of the test stood on roofs. The
after files use the corrected test. In `survey_after.txt` it still looked down only 5 m, so the
high menu boards failed. That was fixed for after2.

## Fixes (new steps, all baked with `tools/bake_unit.gd -- <unit>`)

| Unit | Step | What |
|---|---|---|
| restaurants | `dining_chair_seats` | 33 Alta Cocina dining and terrace chairs were `sit_enabled` but had no seat mesh left after the shell bake merged them, so only one chair per table could be sat on. Each now has `sit_position` at the seat top of its kept twin. |
| restaurants | `customer_chair` | Takes `sit_position` off the one chair at the restaurant game's `RestaurantCustomerSeat2` marker. BonBon was not seated there (off 1.75 m) and the game's customer sits in it. |
| taqueria | `chair_seats` | Same problem as Alta Cocina: 18 meshless chairs now get `sit_position`. |
| bakery | `chair_seats` | Same, 18 chairs. |
| bakery | `counter_collision` | The front counter's collision box was 1.2 tall, 0.38 above the counter top. The cookies, cupcake, cash register, napkin holder and snack on the counter were inside it, so no click reached them. The box now ends at the counter top. |
| bakery | `counter_collision_2` | The same box was 4 cm deeper than the counter's own word pick box and hid it ("counter"). It now sits 2 cm inside it. |
| sports | `bench_seats` | The bench and the weight bench are now `sit_enabled`. See the trade-off below. |
| furniture | `showroom_seats` + `showroom_seat_words` | The first step made the ottomans and stool sittable. That removed their words from the chapter, because an interactable is never a word (`area_vocabulary.gd _drop_interactables`). The second step undoes it, and they are words again. |
| furniture | `sofa_pick_box` | The sofa's main pick box was 1.5 tall around the whole sofa. The two throw cushions (the chapter's only "cushion") were inside it, so every click went to the sofa. The box now ends at the seat cushions' top. The back and arm boxes still pick and seat the sofa. |
| supermarket | `market_plaque`, `market_plaque_2`, `market_plaque_3` | Net change: none. I moved the MERCADO plate onto the panel above the sliding leaves. Seen from BonBon's height, the storefront colour band, mullion and header hide almost all of that panel (`tried-plaque-on-panel.jpg`), and the plate's lettering is a separate Label3D (`MARKET upgrade sign`). Step 3 puts the plate and lettering back exactly where they were. This is a design question (below). |

Pictures:
- `after-bakery_counter.jpg`, `after-bakery_baguette.jpg` and `after-furn_sofa.jpg`: the
  collision changes are invisible, and these show that the props are unchanged.
- `sit-taqueria.jpg`, `sit-alta-terrace.jpg`: BonBon on newly sittable chairs.
- `design-plaque_side.jpg`: the plaque as it is (restored).

Two sit pictures (bakery, Alta dining) came out empty because the picture tool's camera was badly
placed. The survey's sit test for those same seats passed.

## Seats

| Unit | Seat points before | After | Sit test after |
|---|---|---|---|
| supermarket | 0 | 0 | no seat-like nodes found |
| restaurants (Alta Cocina) | 10 | 47 | all OK (includes high bar stools at 0.86 m from the other helper's seating change) |
| burger | 52 | 52 | all OK |
| taqueria | 6 | 24 | all OK |
| bakery | 6 | 24 | all OK (booths sit on their cushions) |
| sports | 0 | 2 | OK |
| clothing | 3 | 3 | OK |
| electronics | 0 | 0 | no seats; the TV soundbar bench is furniture, not a seat |
| furniture | 22 | 22 | 21 OK, **Bed BAD** |
| **total** | 99 (98 OK, 1 bad) | 174 | **173 OK, 1 bad** |

Failures and seat-like things left unsittable:
- **Furniture Bed:** BonBon lies down, but 1.12 m from the expected point (`SIT BAD ... off=1.12`
  in `survey_after2.txt`). This is in the seating controller's bed placement, which another helper
  owns. Not changed.
- **Furniture ottomans (2) and stool:** sittable only if they lose their word (see above). The
  stool is 0.99 m high, so it needs the new high-seat support.
- **Sports bench and weight bench:** now sittable, but they no longer give "bench" on click.
  "Bench" is not a sports chapter word and is taught in 12 other places, so the chapter is
  unaffected. Revert with a new step if the word click matters more.
- Not seats (correct): the throw cushions on the sofa, burger booth group nodes (the booths sit
  via their cushions), booth shells, tables and stool posts, the customer seat markers.

## Words

Chapters, final (`CHAPTER` lines, `survey_after2.txt`):

| Chapter | Words | Missing here | Only hard to reach |
|---|---|---|---|
| supermarket | 82 | none | none |
| fine_dining | 75 | none | none (the high menu and taste-poster words were a test artefact; clicks reach 12 m) |
| burger | 6 | none | none |
| taqueria | 26 | none | none |
| bakery | 27 | none | **baguette** |
| sports | 30 | none | none |
| clothing | 26 | none | none |
| electronics | 25 | none | none |
| furniture | 18 | none | none |

Fixed in this pass:
- bakery: cookie, snack, cupcake, cash register, napkin, counter.
- furniture: cushion, plus ottoman and stool kept.

Still unreachable, with other targets of the same word reachable (58 `WORD HARD` lines; the main
groups follow):
- **bakery baguette** (`Buildings/BakeryCafe/Baguette`, town 147.6, 1.8, 162.3, on the PAN rack
  by the back wall). It is the chapter's only baguette, so the chapter cannot be completed.
  Probable cause: the rack's collision encloses it, like the counter did. Not verified; next fix.
- **bakery tables (5):** each table's collision box encloses its table-top pick box (the same
  pattern as the counter). "Table" is reachable elsewhere.
- **Alta Cocina:** food and drinks on the two restaurant-game customer tables are behind the
  customer's StudyArea (an interactable) or the side wall; the pasta jar is inside the pasta-jar
  pick box. These are game props, and the words are reachable elsewhere.
- **burger:** the four booth napkins are inside the tray pick boxes; the patio planters are behind
  the shrub and hedge pick boxes.
- **supermarket:**
  - the two storefront windows sit behind the front piers;
  - the entrance mat and walkway are under the promenade connection's Area3D;
  - the ceiling lights are high (test artefact).
- **furniture:** the two dining rugs are under the dining table pick boxes.
- **outside:** parking drives (`road`) are under the parking bodies; oranges in the bakery tree
  are inside its StudyArea.

Visible objects with no word: none stood out in the views; I made no systematic list.

## Proposals (shared files, not edited)

1. **`sit_keeps_word` meta** in `scripts/learning/area_vocabulary.gd _drop_interactables()`,
   like `talk_keeps_word` for NPCs, with `seating_controller.gd` adding it for word seats. Then:
   - the furniture ottomans and stool can be sittable and stay words;
   - the sports benches get "bench" back.
2. **Bed lying spot** (seating_controller owner): Bed off by 1.12 m.
3. No new words proposed.

## Design questions

- **MERCADO plaque** (supermarket, word `market`):
  - Where it is: it stands in the entrance portal, on the old facade line, 1.1 m in front of the
    sliding doors, at 2.15 to 2.65 m, with nothing behind it (`design-plaque_side.jpg`).
  - Why it was not moved: there is no free flat spot. The panel above the leaves is hidden behind
    the colour band and header, and the piers are too narrow for a 1.5 m plate.
  - Options: hang it from the awning on two short rods, or put it on the storefront glass beside
    the door.
- **Supermarket mullion:** `Market storefront mullion2` is a 1.1 to 3.1 m mullion at z 124.3,
  inside the 5.6 m door opening. It was not visible in the renders, and I did not check it
  further. Low priority.
- **Supermarket back storage room** is mostly empty.
- **Sports benches:** keep them sittable, or keep the word click (until proposal 1)?

## Checks

`python3 tools/run_checks.py --only runtime_resources,building_access,seats_swan_boats`, run once
at the end with an isolated HOME. The runner sets `VT_FOCUS=all`, so this is the full town, but it
includes other helpers' uncommitted work.

- `runtime_resources` PASS: "Runtime resources: 612 checked; 0 failures"
- `building_access` PASS: "BUILDING ACCESS: 501 checks, 0 failures" (Godot crashed on exit after
  the summary, exit 134; judged by the summary)
- `seats_swan_boats` PASS: "SEATS AND SWAN BOATS: 0 failures", including "airport seats sat on
  intended seat: 41/41" (the known 40/41 failure did not occur in this run). Same exit crash.

Not run: the full suite, part2, map_facades and world_signs.

Limitations:
- Headless surveys judge collisions, not looks.
- Views were rendered once, before the fixes; after views only for the changed spots.
- `verify.gd` ends with a harmless libc++abi `recursive_mutex` crash after "TOWN PASS B … done".
