# Outdoor clean-up, 16 Dec 2026 (user list items 2, 6, 7, 12, 13)

Views: `capture.gd` renders the views in `views.txt` (town coordinates, 1280×800, 14:00) as
`before-<view>.jpg` / `after-<view>.jpg` in this folder. Before = units as of the morning of
16 Dec; after = with the steps below baked (other helpers were changing other units at the same time).

## Changes

| Item | Unit / step | What |
| --- | --- | --- |
| 2 airport kerb | `airport.gd` `remove_travel_hub` | Freed `RelocatedSites/Travel/TravelLearningHub` (37 nodes): the "BOLETO" and "TREN - ESTACIÓN" boards on posts and the blue toy train. Words `ticket`, `station` had no other object in town; `train` stays on the library's "Book Trains". Views: `*-airport.jpg` |
| 6 park signs | `base.gd` `outdoor_cleanup`, `park_sign_label` | Freed `Park sign post`, `Park sign post2`, `Central Park sign` (word `sign`, the only one) and its unnamed "PARQUE CENTRAL" Label3D; the cream `Park plaque` (word `park`, the only one) and its `PARK upgrade sign` label, which seen from the path floats over the lake. The older unbaked function `remove_park_signs` is still not in STEPS. Views: `*-park-signs.jpg`, `*-park-plaque.jpg`, `before-park-lake.jpg` |
| 7 beside the home | `base.gd` `outdoor_cleanup` | Freed `Crosswalk3/4/5` (stripes on grass; other crosswalks stay), `Street` (grey slab, word `street`, the only one), `Street Sign` (word `street sign`, the only one) with `MAIN STREET upgrade sign` and `Street sign pole`, and the bare traffic light `Signal pole` + `Signal lens/2/3` (no word; the hospital's `Traffic light` keeps the word). Views: `*-alley.jpg`, `*-alley-up.jpg` |
| 12 bus stop bench | `base.gd` `outdoor_cleanup` | Freed `Park bench13`–`16` (seat, back, two legs) left of the school bus shelter. The shelter itself is the school unit's (`school.gd` `_front_lot`, "Bus stop"); see below. View: `*-busstop.jpg` |
| 13 grey surface | `base.gd` `outdoor_cleanup` | `Warehouse parking` and `Clothing parking` (BoxMesh pads, top y 0.10) ran 2.4 m into the loop road (top 0.06), leaving a 4 cm raised edge across the lanes (the dark line in `before-warehouse-road.jpg` / `before-clothing-road.jpg`). Pads now end at the road edge: warehouse z 205.4–215 (was 203–215), clothing x −127 to −117.4 (was −127 to −115); mesh and collision box both trimmed. Their drive ribbons (`Warehouse/Clothing parking drive`, y 0.085) would then show as a strip in the road at a third height, so they are hidden; their collision and road metas stay. Views: `*-warehouse-*.jpg`, `*-clothing-*.jpg` |

## Left as is / open

- The pads now meet the road with a 4 cm lip at the kerb line inside each drive gap (like a dropped
  kerb). Lowering the pads would also mean moving the bay stripes (0.105), entrance connections
  (0.095), the warehouse loading apron and the clothing forecourt paving; not done.
- Other car parks (`blueprint_parking`: School, Airport, Hospital, …) were not inspected for the same
  road overlap.
- `ParkZoo/Fish` sits under the lake surface (step `fish_under_water`) and shows as a pale blob in
  `before-park-lake.jpg`; not removed (it is the word "fish", deliberately placed).
- Words that lost their only town object: `park`, `street`, `street sign`, `station`, `ticket`
  (`sign` stays on the mystery house, electronics and clothing; `train` is now only the library book;
  `roof` and `crosswalk` lose one place each). Rerun `tools/vocabulary_report.gd -- --write` (updates `docs/game/words.md` and
  `data/journal_places.json`).
- Bus shelter improvement and sitting: in the school unit (not changed here).

## Checks (16 Dec 2026, `tools/run_checks.py --only`, VT_FOCUS=all, other helpers' unit changes present)

PASS runtime_resources, signs, vocabulary_report, park_terrain, seats_swan_boats.
NEW (not in `data/expected_check_failures.json`, none in a place this work touched):
part2 `fourteen marked front parking areas` (13 counted, same as the older
`docs/evidence/part2/compact-validation.txt`; no parking node was removed here);
warehouse `warehouse at its site (-43.0, 0.0, 220.8)`, `warehouse/tower gap over 10`,
`Paty's seat point moved with her` (warehouse unit not changed here);
world_signs `supermarket sign labels: 36 (37 since 18 Nov 2026)` (supermarket not changed here).
Not checked against a clean HEAD run. The vocabulary_report check rewrote `data/journal_places.json`
and `docs/guides/vocabulary-report/` to match the removals.
