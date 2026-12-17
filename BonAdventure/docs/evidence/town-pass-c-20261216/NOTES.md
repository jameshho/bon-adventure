# Town pass, group c: bank, police, airport, warehouse, mystery, barn (16 Dec 2026)

Starting commit 5f6ac62d. Every Godot run in this folder used `VT_FOCUS=bank,police,airport,warehouse,mystery,barn`
(plus `VT_SPAWN=none`): these are **not full-town runs**. The exception is the final `tools/run_checks.py` trio,
which sets `VT_FOCUS=all` itself (see Checks).

- `verify.gd` renders 33 views (960x600, 11:00), then sits on every seat of the six units. It also walks the
  airport gate row seat by seat. Usage is in its header.
- `audit.gd` is a headless audit of word roots, seats and picks for the six units.
- Images: `before_*` are from the start commit; `after_*` are from the end state. 23 images are kept here.

## What I looked at

| Unit | Views (after_*) | Verdict |
|---|---|---|
| bank | front, far, lobby, lobby back, sofas | OK after the fixes below. |
| police | front, far, lobby, waiting chairs, cell, rear rooms, lockers | Fixed: chairs, cell bench, pillow, mirrored sign, mat pick. |
| airport | front, far, hall, airside, gate, cafe, claim, tower cabin | Fixed: gate desk and belt picks. Two design questions. |
| warehouse | front, far, reception, hall | OK. The "hall" eye actually shows the outside loading dock. |
| mystery | front, far, hall, rear | OK. |
| barn | front, far, inside, loft, hen house | OK. |

## Fixes (each a new step plus `tools/bake_unit.gd -- <unit>`)

| Unit | Step | What | Images |
|---|---|---|---|
| airport | `gate_desk_clear` | Gate desk, its monitor and boarding pass moved 0.6 m toward the wall (terminal z 7.43..8.18; the wall is at 8.88). The desk body was 1.8 m in front of the gate seat at world (-109.72, 0.75, 326.07) and pushed BonBon onto the neighbouring seat. | `before/after_airport_gate.jpg` |
| airport | `claim_belt_picks` | The bodies "Carousel collision" and "Bag belt collision" moved to the figure layer (FIGURE_LAYER 256: they still stop the player, but picking rays pass). "baggage claim" and "conveyor belt" can now be clicked. | none |
| police | `station_seats` | Six station chairs (STATION_CHAIRS) were one mesh, 1.26 tall, so seating found no seat top. Each now has a separate "Seat cushion" mesh, with the existing mesh kept as the frame; they look unchanged. The cell bench was a 0.90-high block and is now 0.40 (blanket lowered with it), with `sit_forward` away from the wall. | `before/after_police_waiting_chairs.jpg`, `before/after_police_cell.jpg` |
| police | `cell_pillow_drop` | The bench's pillow had already been merged into the light-baked room mesh, so it floated 0.5 above the lowered bench. Its 8 vertices are lowered 0.5. | `after_police_cell.jpg` |
| police | `offices_sign_back` | The "OFICINAS" Label3D above the rear rooms was double-sided and showed mirrored in the lobby (`before_police_lobby.jpg`, left). It is now one-sided. | `before/after_police_lobby.jpg` |
| police, bank | `entrance_mat_pick` | The entrance mat's pick box was as high as the front path's (0.02..0.07), so "entrance" could not be clicked. The mat box is now 0.04 higher. | none |
| bank | `sofa_facing` | Both lobby sofas had `sit_forward` (0,0,1), along the sofa. Each now faces away from its back: town (1,0,0) and (-1,0,0). | `after_bank_sofas.jpg` |
| bank | `sofa_collision_root`, `sofa_collision_root_2` | Each sofa's StaticBody was a sibling under Interior, so the seat's sight line hit the sofa itself and neither sofa could be sat on. Each body is now under its sofa word root, in the same place. The first bake of `sofa_collision_root` matched nothing and was recorded as applied, so `_2` reruns the corrected code. Both are idempotent. | `after_bank_sofas.jpg` |

## Seats (verify.gd, focus units)

| | Before | After |
|---|---|---|
| `SIT SUMMARY` | `58/60 seats sat right` (bank Sofa and @Node3D@15041 failed) | `67/67 seats sat right` |
| `GATE ROW` | `1/9 sat on the intended seat` | `9/9 sat on the intended seat` (all pushes 0.0) |

The seven new seats are the six police station chairs (Chair9-12, Chair14, Chair15) and the police Cell bench.

These are not seats, and I left them alone:

- The warehouse "Receptionist chair" (office chair) is occupied by the Receptionist NPC. This is a design question below.
- The airport "Terminal finish/Wall bench" has no mesh of its own, so it is drawn by the baked room. It has no `sit_position`; making it sittable needs a position chosen by design.
- The seats in the delivery truck cabin belong to a vehicle.

High bar/counter stools for the `seating_controller.gd` helper: none in these six units.

## Words

| Word | Unit | Status |
|---|---|---|
| baggage claim, conveyor belt | airport | Fixed (`claim_belt_picks`). The bag belt is still partly hidden by RearWall from some angles. |
| entrance | bank, police | Fixed (`entrance_mat_pick`). |
| sofa | bank | Now sittable. It was already clickable. |
| apple | police | Inside the closed lockers. Clickable once a locker is opened (by design). |
| radar (Radar desk) | control tower | Blocked by the console body from the cabin eye. The other desks can be clicked. |
| office chair | warehouse | Cannot be clicked: the Receptionist's StudyArea covers it. |
| bank/police fascia, sign, capital, window | bank, police | Blocked by the shared Map facades `ExteriorPick` areas (proposal 4). |
| road | all | A base item, not mine. |

The audit found 184 meshes with no word, mostly barn coop, nest and egg pieces, warehouse hall parts and mystery doors and stars. The proposals below cover only things a learner would point at.

## Proposals (not done: shared files or a word decision)

1. Tag with existing keys (a unit-step change once approved):
   - airport baggage trolleys ×5 → `luggage cart`
   - airport display table → `table`
   - airport potted plants → `plant`
   - barn coop hay bale → `hay`
   - barn egg crate → `crate`
2. New words for `data/words.json`:
   - `lantern` (el farol): the barn lantern and the mystery lanterns
   - `sack` (el saco): the barn feed sack
   - `egg` (el huevo): there is no `egg` key, and the hen house is full of eggs
   - `deposit slip` (la ficha de depósito), only if wanted: the bank deposit table
3. `seating_controller.gd` (owned by another helper): the seat sight line ignores only bodies under the seat's word root. Other furniture built with a sibling body will fail like the bank sofas did. Consider also ignoring bodies whose shapes lie inside the seat's mesh bounds.
4. Shared Map facades: the `ExteriorPick` areas on the bank and police shells cover the fascia, sign, capital and window words in front of them. These words should win, or the pick areas should be cut around them.
5. Fonts (shared): the airport "BAÑOS" sign's Ñ renders poorly at a distance (reads like "B4ÑOS").

## Design questions

- Airport front: the left front windows are teal and the right ones are grey-blue (`after_airport_front.jpg`). Is that intended?
- Police: the "OFICINAS" sign is now visible only from the rear rooms. Should a lobby-facing offices sign go above the doorway?
- Warehouse: should the Receptionist stand, so the office chair can be sat on and clicked, or stay seated?
- Airport Wall bench: should it get a `sit_position` and be sittable?
- Warehouse "hall" view: the warehouse interior has no hall visible from that eye. Is the loading dock the intended public space?

## Checks

`HOME=<scratch>/home-c python3 tools/run_checks.py --only runtime_resources,building_access,seats_swan_boats` (VT_FOCUS=all, set by the runner):

| check | result | summary line |
|---|---|---|
| runtime_resources | PASS | `Runtime resources: 612 checked; 0 failures` |
| building_access | PASS | `BUILDING ACCESS: 501 checks, 0 failures` (Godot aborted on exit after the summary, exit 134; judged by the summary) |
| seats_swan_boats | PASS | `SEATS AND SWAN BOATS: 0 failures`; `ok   airport seats sat on intended seat: 41/41` (same exit-134 note) |

`modular_town: loaded 20 of 20 units (all)`. The flaky expected label `airport seats sat on intended seat: 40/41` in
`data/expected_check_failures.json` no longer fails and can be removed (not edited here: shared file). Other helpers
were changing other units at the same time, so this run shows the combined working tree. Only these three checks ran,
not the full suite.

Other runs: each bake printed `BAKE: kept runtime-built Airport/ControlTower/Interior/Elevator/Car: it holds saved nodes`. This was already happening and is not from these steps.
