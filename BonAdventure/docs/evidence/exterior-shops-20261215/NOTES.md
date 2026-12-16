# Exterior pass: shops (15 Dec 2026)

One base, one roof edge and one sign style on the outsides of the supermarket, electronics,
sports, clothing, furniture and bakery units. The shared rules and numbers are in
[the blueprint](../../guides/BUILDING_DESIGN_BLUEPRINT.md#exterior-pass-shops-15-december-2026).
Each unit got one new step, `exterior_pass`, at the end of `scripts/buildings/<unit>.gd`. The
steps use the shared helper `scripts/buildings/exterior_trim.gd`, and each unit was rebaked with
`tools/bake_unit.gd -- <unit>`. Footprints, positions, doors and door metadata, interiors, word
keys, minigame bindings and the closed-door entrances were not touched.

Pictures: `before-*` / `after-*` for each unit at eye level (`-eye`) and from three-quarters
above (`-34`); compare [before-sheet.jpg](before-sheet.jpg) with [after-sheet.jpg](after-sheet.jpg).
Made with [capture.gd](capture.gd) (the command is in its header).

## What changed

| Unit | Base (plinth) | Roof edge | Sign / odd parts |
| --- | --- | --- | --- |
| Supermarket | Wood-brown front and rear base strips (`b97e4a`) recoloured to stone; stone plinth added on the two side walls | Cream coping round the flat roof at 6.01 | — |
| Electronics | Stone plinth on the side and rear walls | Cream coping round the roof at 5.50; the front run stops at the raised sign panel | — |
| Sports | Stone plinth on the side and rear walls | Cream coping at 4.79; the two short front pieces reach down to the facade top, where the slab stops behind the facade | — |
| Clothing | Stone plinth on the side and rear walls | Cream coping round the roof at 5.45 | — |
| Furniture | Stone plinth on the side and rear walls | Cream coping round the roof at 5.45. The one-off light parapet on the right side is painted the fascia's deep teal, like the other three sides | The small hanging plaque (border and board) below the fascia is removed. So are its four orange logo slivers merged into the shell (48 triangles). The MUEBLES lettering moved onto the fascia as a world sign (cream on deep teal) |
| Bakery | The facade's stone base raised from 0.60 to 0.62 (48 triangles moved); stone plinth on the rear wall | Cream coping on the sides and rear at 4.79; short front pieces at the gable shoulders | Cream sign board with red-on-cream lettering → deep red board (`b8463a`) with cream lettering, like the other shops' boards |

The shop-row storefront bases (the stone strips under the shop windows, 0.64 high) already
match the plinth's colour and were left as they are. Moving them to 0.62 would only open a
0.02 gap. Pitched roofs (clothing and bakery gables) keep their eaves.

## Triangles

`total` = every mesh in the unit scene; `outside` = the closed-door unit's
`scenes/town/outside/<unit>.scn` (furniture has no closed door).

| Unit | total before | total after | outside before | outside after |
| --- | ---: | ---: | ---: | ---: |
| Supermarket | 1,040,562 | 1,040,642 | 12,770 | 12,890 |
| Electronics | 392,170 | 392,310 | 4,280 | 4,378 |
| Sports | 568,501 | 568,841 | 7,721 | 8,009 |
| Clothing | 417,885 | 419,393 | 3,861 | 3,947 |
| Furniture | 605,752 | 607,084 | — | — |
| Bakery | 634,127 | 634,217 | 9,049 | 9,125 |

The trim pieces are plain boxes merged into each shell, so they add about 80 to 340
triangles per unit and no extra draw calls. Clothing and furniture rose more, for another
reason. They were last baked on 14 Dec (`b2eae0b6`), before the closed-door baker changes.
The rebake with today's baker re-split their room-light meshes; for example, the clothing
shop floor went from 12 to 939 triangles. Any rebake of those units gives the same result.

## Checks

Run once each on 15 Dec with `dev_focus.txt` = `all` and an isolated HOME:

- `docs/evidence/closed-buildings-20261214/verify.gd` (windowed, `VT_NEARBY=1 VT_PHONE=1`):
  **197 checks, 0 failed**. All ten outsides and their doors pass, and so does going in and out
  of the supermarket, sports, clothing, electronics and bakery. Godot exited with 137 after the
  summary, as it always does.
- `tools/run_checks.py --only runtime_resources,building_lookup,map_facades`:
  `runtime_resources` PASS; `building_lookup` PASS; `map_facades` **NEW**, 2 failures (1 known):
  - known: `street ray picks new facade HOSPITAL`.
  - new: `street ray picks new facade LIBRARY`. The ray hits `Buildings/School/Floor plan`. This
    comes from the school rebuild on main (`c7dc053c`, the library is now a room of the
    school), not from this pass; none of the six shop fronts fail.

  `building_lookup` and `map_facades` crashed on exit after their summaries (`exit -6`) and were
  judged by the summary.
- Outside scenes, by script: every new stone base and cream roof edge is in each
  `scenes/town/outside/<unit>.scn`. The shell merge can file a base under deep eaves as an
  inside piece, which the closed outside then leaves out; `exterior_trim.plinth_in_shell()`
  exists for that case. It was not needed here: the sports base runs along both sides from
  z 230 to 254.15 in the outside scene, the same as in the unit.

## Follow-ups (not done here)

- Flower boxes are the heaviest outside parts, about 4,200 triangles each. Furniture has
  31 of them (130,944 triangles); sports 64,152, bakery 54,912, electronics 46,464 and
  clothing 42,240. A lighter shared flower box would save far more than this pass added.
- The furniture shop's big front windows are its own glass and frames, not the shared
  window component (`glass_windows.gd`). Moving them means editing the shared PANES list.
- The supermarket's other wood-brown pieces at the rear are crates, not base, and stay.
