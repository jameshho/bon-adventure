# Shared doors pass — 15 December 2026

Moves the town's remaining doors onto the shared door components
([Doors guide](../../guides/DOORS.md)), gives the hospital's glass front its word, and adds the
first chapel screenshots to the game guide. School, the outdoor base scene and minigame scripts
were not touched.

## What changed

| Unit | Doors now on a shared component | Left as they were |
| --- | --- | --- |
| police | Lineup room door (hinged), Interview room and Holding cell (sliding) | street entrance (open doorway, no leaf), lockers |
| airport | Women's and Men's restroom doors (hinged, figures), Boarding door (fixed), tower Deck door (glazed slider) | both entrances are loading entrances; tower lift |
| hospital | PharmacyDoor (double, glazed), RoofDoor (hinged) | entrance is a loading entrance; lift |
| warehouse | Warehouse entrance door (glazed pocket slider), Warehouse hall door (hinged, glazed) | roll-up doors, cabinet; the Stack & Pack copy built by `scripts/world/warehouse.gd` |
| home | all 11 hinged doors | garage door |
| restaurants, burger | (Pizza and Burger entrance since 23 Nov) | Back door, Kitchen back door, Arched back door, Entrance door leaf: fixed slabs merged into the shells |
| bank | (done 18 Nov) | — |

Units with no door leaf of their own (loading entrances or open doorways only): supermarket,
taquería, sports, clothing, electronics, furniture, bakery, mystery, chapel, playground, barn
(barn and coop doors are out of scope by user choice).

Police, airport, hospital, warehouse and home were baked from their scenes of before the shell
merge (`git checkout 33b31ff0^ -- scenes/town/<unit>.scn`), so the old frames could be removed;
the later steps ran again in the same bake. `data/shader_catalog.res` was rebuilt afterwards.

## Checks (dev_focus.txt = `all`, isolated HOME)

| Check | Result |
| --- | --- |
| `verify.gd` here (each door: component, old nodes gone, registered, word, sound, shut blocks, open lets the player through, shut again, no second door in the opening) | police 3 doors / 75 checks, airport 4 / 84, hospital 2 / 68, warehouse 2 / 60, home 11 / 166: 0 failed |
| `run_checks.py --only runtime_resources,building_lookup,building_access,police_interior,police_detective` | pass |
| `map_facades` | HOSPITAL reported FIXED (entry removed from `data/expected_check_failures.json`); LIBRARY still fails (school rebuild, not this work) |
| `bath_fixtures` | 4 failures at the home toilet seat ("E at the bowl sits on the toilet…" and the three after it); the same 4 with the committed `home.scn`, so not from the doors. The restroom door checks in it pass |
| `hospital_remodel` | 114 "Walk blocked" labels: the walk starts outside the shut entrance (closed building since 14 Dec; 113 recorded before this pass) |
| `warehouse` | 3 labels about the site moved on 15 Dec (`moved_east`), none about doors |
| `warehouse_game` | 2 labels about the moved site; the same 2 with the committed `warehouse.scn` |
| `sfx` | 1: "restaurants: Pizza and Burger entrance found" (the door is in the `burger` unit since the split; the check still looks in `restaurants`) |
| `tower-deck-20261112/verify.gd` | 17 checks, 0 failures |
| `closed-buildings-20261214/verify.gd` (windowed, phone settings) | 231 checks, 0 failed. Its log repeats a script error at `interaction_controller.gd:234` (`active_claim` calls a claim whose owner was freed); not a door matter |

Not run: the full suite, the tutorial check, baseline comparisons of the other failing checks.

## Views

- Per unit, each door from both sides, shut then open: `police.jpg`, `airport.jpg`,
  `hospital.jpg`, `warehouse.jpg`, `home.jpg` (`capture.gd -- <unit>`).
- All 28 doors of the 13 Nov list: `../doors-20261113/after.png` against `before.png`
  (`views.json` there now holds the present places).
- Chapel: `chapel_*.jpg` (`capture_chapel.gd`).

Seen in the views: no gap at any migrated door, no old door left beside a new one, none floating
or sunk; restroom figures and the BAÑOS / A1 signs readable. Some cells of `after.png` are blank
because the fixed camera distance puts the camera inside a wall or cupboard (study, bathroom and
restroom back views, the deck door from inside, Boarding door from inside, Alta Cocina doors).

## Open points

- The police doors keep their "• E" labels above them; the bank removed its own under the
  "no floating labels" rule (12 Nov).
- The pharmacy door became two leaves (0.9 each) where there was one 1.8 wide leaf.
- The home leaves are the uniform two-panel design in the old oak colour; the old four-panel
  leaves with letter slot and deadbolt are gone.
