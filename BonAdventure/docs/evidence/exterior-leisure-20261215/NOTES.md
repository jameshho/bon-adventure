# Exterior pass, leisure group (15 Dec 2026)

Alta Cocina (`restaurants`), Pizza and Burger (`burger`), Mystery House (`mystery`), home and
playground. Shared rules and numbers: [blueprint, Exterior pass](../../guides/BUILDING_DESIGN_BLUEPRINT.md#exterior-pass-15-december-2026).
Shared helper: `scripts/buildings/exterior_trim.gd` (plinth, coping, edits inside the merged
Baked shell meshes).

## What changed

| Unit | Step | Removed / unified |
| --- | --- | --- |
| restaurants (Alta Cocina) | `exterior_base` | Dark iron (33454d) base band and pilaster feet across the front → Palette.STONE, tops raised to 0.62. Side, rear and kitchen walls (bare to the ground) get the same stone plinth, added straight into the Baked shell (see limitation 1). Hip roof keeps its eave (no coping). |
| burger (Pizza and Burger) | `exterior_base` (new `scripts/buildings/burger.gd`) | Red kick band (crossed the door) and the green sill rail under the windows removed; window frames stand on the plinth. Stone plinth on every wall, open at the front and back doors. Flat red roof had no edge at all → Palette.TRIM coping 0.18 high round the L-shaped roof. |
| mystery | none | Already has the stone plinth to 0.61 and its house roof; nothing odd found. |
| home | none | House character (pitched roof, wood baseboard) kept; nothing odd found. The small white dot on the rear roof in the before views is not a building mesh, coin or label (runtime marker; left). |
| playground | none | No building; word items (sandbox, play tent, ball) untouched. |

Doors, door metadata, footprints, positions, interiors, word keys, minigame bindings, the closed
entrance, the record player and the home TV are untouched.

## Triangles (`triangles.gd`, before → after)

| Scene | Triangles | Mesh nodes |
| --- | --- | --- |
| restaurants.scn | 1,030,875 → 1,031,591 (+716) | 553 → 553 |
| outside/restaurants.scn | 28,000 → 28,685 (+685) | 6 → 6 |
| burger.scn | 98,812 → 99,332 (+520) | 341 → 359 (the new pieces' emptied nodes; merged into the existing shell meshes, no new draws) |
| mystery, outside/mystery, home, playground | unchanged (3,419,086; 59,920; 268,476; 20,228) | unchanged |

## Pictures

`ext_before_*` / `ext_after_*`: eye level (1), 3/4 front (2), 3/4 rear (3), 14:00, by
`capture.gd` (`VT_TAG`, `VT_UNITS`). Unchanged units have before views only.

## Checks

Run once each, full town (`dev_focus.txt` = all), after the bakes:

- `docs/evidence/closed-buildings-20261214/verify.gd` (VT_NEARBY=1 VT_PHONE=1): 197 checks, 0 failed
  (exit 137 after the summary, as usual for that script).
- `tools/run_checks.py --only runtime_resources,building_lookup,map_facades,mystery_house,player_place`:
  PASS runtime_resources, building_lookup, mystery_house. map_facades: known HOSPITAL facade pick plus
  NEW "street ray picks new facade LIBRARY"; player_place: NEW "respawn outside library". Both new
  labels are about the library, which became a room of the school in c7dc053c (not these units);
  they need the check's expectations updated by the school work. Godot crashed on exit after the
  summary in three checks (judged by the summary).

## Limitations

1. Plinth pieces under deep eaves: the shell merge's sight test (`tools/shell_bake.gd`
   `_seen_from_outside()`) filed separate plinth pieces on Alta Cocina's sides as interior, and a
   closed building's outside only draws the shell, so they vanished outside. `plinth_in_shell()`
   writes them into the shell mesh instead.
2. Alta Cocina's front plinth is mostly behind the planters at eye level.
