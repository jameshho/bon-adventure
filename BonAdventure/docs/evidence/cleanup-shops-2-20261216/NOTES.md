# Shop front clean-up, second round — 16 December 2026

Follow-up to [cleanup-shops-20261216](../cleanup-shops-20261216/NOTES.md) (clothing store, taquería,
electronics store, bank). The other shop fronts were checked for the same problems:
(a) an open strip above a closed building's loading door, into the shop or the sky;
(b) two different window colours on one front: one window is the shared window component
(scenes/props/window.tscn, opaque glass), the other only a coloured quad merged into the facade's
Baked shell; and (c) signs or letters floating in front of a door, as at the bank.

Units checked: supermarket, restaurants (Alta Cocina), burger, sports, furniture, bakery, police,
chapel, mystery house. Only two needed a change, the sports store and the bakery.

## Survey and result

| Unit | (a) above the door | (b) window colours | (c) floating signs | Change |
|---|---|---|---|---|
| supermarket | Glass strip up to the ENTRADA band: no hole. | Shop windows all components; the only teal is in the interior's Baked room. | `RelocatedSites/Supermarket/Market plaque` (word `market`) with its label "MERCADO" stands about 1.1 m in front of the facade, at the closed sliding entrance. Renders (`before-supermarket-plaque*.jpg`) show it as a small door sign, not floating. It is the only carrier of the word `market` (`data/journal_places.json`, the tutorial), and world_signs counts the supermarket's labels. | None. |
| restaurants | No hole. | One window style. | The round dots over the arch are on the wall (decoration). | None. |
| burger | Open glass front. | Fine. | None. | None. |
| sports | Entrance frame top at y 3.45, green canopy 3.36–3.74 in front: no hole. | **Wrong.** West window was a teal (3a8f9e) quad in `Map facades/SPORTS/Baked shell` (x 98.70–102.15, y 1.10–3.20, z 229.60–229.66); east window is the component `Shop window glazing/Glass` (91.575, 2.15, 229.63), 3.45 × 2.10. | None. | `facade_cleanup` step. |
| furniture | The door opening is intentional (open glass front). | Fine. | None. | None. |
| bakery | Pink frame and the CAFETERÍA plaque fill up to the header. | **Wrong.** South display window was a grey-teal (779fa2: teal moved by palette_snap) quad in `Map facades/BAKERY _ CAFE/Baked shell` (x 125.65–125.75, y 0.74–2.94, z 159.73–163.48); north one is the component `Cafe display glazing/Glass` (125.7, 1.84, 170.4), 3.75 × 2.20. | None. | `facade_cleanup` step. |
| police | Open entrance. | Fine. | None. | None. |
| chapel | No hole. | Fine. | None. | None. |
| mystery | A lilac transom panel fills the space above the door. | Fine. | None. | None. |

## What changed

- `scripts/buildings/facade_cleanup.gd`: `match_glazing()` has a new optional `colour` (default teal
  3a8f9e, so the clothing, taquería and electronics steps behave as before) for a quad that
  palette_snap had already moved off teal.
- `scripts/buildings/sports.gd`: new last step `facade_cleanup`:
  `match_glazing(town, "Map facades/SPORTS", "Shop window glazing/Glass")`.
- `scripts/buildings/bakery.gd`: new last step `facade_cleanup`:
  `match_glazing(town, "Map facades/BAKERY _ CAFE", "Cafe display glazing/Glass", Color("779fa2"))`.
- Baked with `tools/bake_unit.gd -- sports bakery`, starting from the committed scenes. This rewrote
  `scenes/town/{sports,bakery}.scn` and the closed outsides `scenes/town/outside/{sports,bakery}.scn`.
  Bake log:
  - `sports facade_cleanup: Map facades/SPORTS: 12 teal triangles removed, Shop window glazing_Glass 2 added at (100.4249, 2.149977, 229.63)`
  - `bakery facade_cleanup: Map facades/BAKERY _ CAFE: 12 teal triangles removed, Cafe display glazing_Glass 2 added at (125.6997, 1.839933, 161.6001)`

  The bakery line says "teal" because the message text was kept unchanged; the bakery triangles were
  779fa2.

Doors, interiors, word keys and building positions were not touched.

## Checking the result

- **Loaded town** (`survey.gd`, headless, VT_FOCUS=sports,bakery): no teal or 779fa2 triangles are
  left on either front. Each front now has two matching window components (same size,
  `see_through=false`, same tint). Only triangles are counted: `Trim.edit_shell` "remove" drops the
  triangles but leaves their vertices in the arrays, and an earlier version of `survey.gd` counted
  those leftover vertices.
- **Closed outside copies** (`outside_probe.gd`): both windows on each front are now drawn with the
  same `Window glass (opaque)` material (728ea0). No teal or 779fa2 is left.

### Pictures

Rendered with `capture.gd` (a copy of cleanup-shops-20261216/capture.gd with restaurants and burger
added), VT_SPAWN=none, isolated HOME, 960×640:

- `before-<unit>.jpg` (six-view sheet) and `before-<unit>-door.jpg` for all nine units
  (VT_FOCUS = the nine units).
- `before-supermarket-plaque.jpg` and `before-supermarket-plaque-side.jpg`.
- `after-sports.jpg`, `after-bakery.jpg` (sheets) and `after-{sports,bakery}-{door,front,angle}.jpg`
  (VT_FOCUS=sports,bakery). In the before sheets the bottom-right "front" view shows the old
  mismatch; for the after state see `after-*-front.jpg`. Neighbouring buildings differ between the
  before and after sheets only because different units were loaded.

Views used (town coordinates, `view=name:eye:target`):

    view=supermarket-door:-125,3.5,126:-133.1,4.2,126 view=restaurants-door:-37,3,50:-37,3.4,42
    view=sports-door:96,3,222:96,3.6,230 view=bakery-door:118,3,166:126,3.6,166
    view=chapel-door:-79,2.5,162:-79,2.6,169.2 view=mystery-door:108,3.5,82:116.2,4,82
    view=burger-door:-89,2.8,50:-89,3,42 view=police-door:-131,3,80:-138.5,3,80
    view=furniture-door:126,3,219:126,3,227.4
    view=supermarket-plaque:-127,2.4,117:-132,2.4,124 view=supermarket-plaque-side:-131,2.2,131:-132.5,2.4,124
    view=sports-front:96,2.4,218:96,2.4,230 view=sports-angle:104,2.4,221:100.4,2.1,229.6
    view=bakery-front:116,2.4,166:126,2.4,166 view=bakery-angle:118,2.4,154:125.7,1.9,162

The first after run stalled on the last sheet tile. The view images were already written; the Godot
process was stopped and the sheets were rendered once more with `--disable-vsync`.

### Checks

Run once after the bake, with the whole town (`dev_focus.txt` = `all`, no VT_FOCUS; the logs say
"loaded 20 of 20 units (all)"), isolated HOME:
`python3 tools/run_checks.py --only runtime_resources,map_facades,building_access,world_signs`.
No check in `tools/run_checks.py` is specific to the sports store or the bakery.

| check | result | label |
|---|---|---|
| runtime_resources | PASS | |
| map_facades | NEW 1 | "street ray picks new facade LIBRARY": known, not related to this work |
| building_access | PASS | |
| world_signs | NEW 1 | "supermarket sign labels: 36 (37 since 18 Nov 2026)": known, not related to this work (no sign was changed) |

Godot crashed on exit (-6) after each summary, as usual; `run_checks.py` judged each check by its
summary line. This is not the full suite.

## Limits and open items

- The closed outside copies were not rendered. A first attempt (swapping the unit for its outside
  copy inside capture.gd) drew only blocky stand-in geometry, not the real front, so the method was
  dropped and those images were deleted. The outside copies were checked headless instead (above).
- Possible follow-up (low priority): the supermarket's MERCADO word plaque stands about 1.1 m out from
  the wall at the sliding entrance. It could be moved flush to the wall, but it is the only `market`
  word and the change is not clearly needed.
- Not in this round: the units owned by other work (school, hospital, base, warehouse, airport, home,
  barn, playground) and those cleaned on 16 Dec in round one.
