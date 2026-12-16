# Checks — school library turn, family board, bus stop (16 Dec 2026)

`dev_focus.txt` = `all` (full town), isolated `HOME`, each run once, uncommitted work on top of HEAD
(the three other 16 Dec cleanups — [outdoor](../cleanup-outdoor-20261216/NOTES.md),
[shops](../cleanup-shops-20261216/NOTES.md), [pizza and hospital](../cleanup-pizza-hospital-20261216/NOTES.md) — were in the tree).

## Run 1

`python3 tools/run_checks.py --only runtime_resources,signs,world_signs,grammar_class,library_shelves,library_sorting,building_access,npc_registry,seats_swan_boats,map_facades`

| check | result | labels |
| --- | --- | --- |
| runtime_resources | PASS | |
| signs | PASS | |
| grammar_class | PASS | |
| building_access | PASS | |
| npc_registry | PASS | |
| seats_swan_boats | PASS | (the bus stop seat is a new seat; the existing seats still pass) |
| world_signs | NEW 1 | `supermarket sign labels: 36 (37 since 18 Nov 2026)`: supermarket, not this work |
| map_facades | NEW 1 | `street ray picks new facade LIBRARY`: since the 15 Dec school rebuild (c7dc053c; [exterior-civic-20261215](../exterior-civic-20261215/)), not this work. **P3** |
| library_shelves | NEW 3 | routes `entrance spine`, `east bookcase aisle`, `rear cross aisle` blocked by `Library chair*`: the fixture still tested the library's old place, which now holds the hall's reading tables |
| library_sorting | NEW 1 | `display at the rear wall, Rosa and the cart beside it`: same cause (old positions) |

## Fixture update and run 2

The two library fixtures now turn their old library-site positions with the same turn the bake
applied (`School.library_turn_in_site()` in `scripts/buildings/school.gd`, from `LT_ROOM`):
the routes in `library-shelves-20261111/verify.gd` and the display, Rosa and cart spots in
`library-polish-20261121/verify.gd`. Nothing else in them changed.

`python3 tools/run_checks.py --only library_shelves,library_sorting`: PASS 2
(LIBRARY SHELVES 135 checks, 0 failures; LIBRARY SORTING 134 checks, 0 failures).

Godot crashes on exit after the summary (exit −6) in every run; results are judged by the summary
labels, as `run_checks.py` does.

## Not covered

- Not the full suite; no baseline comparison against a clean HEAD.
- No phone/web export run; the views are laptop-window renders ([NOTES](NOTES.md#views)).
- The shader catalogue was not rebuilt for the new glass panes and palette materials.
- `docs/evidence/town-checks/check_transport_navigation_time.gd` still refers to the removed
  `TravelLearningHub`; it is not in `run_checks.py` (stale, **P3**).
