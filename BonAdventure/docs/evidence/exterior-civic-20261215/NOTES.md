# Civic exteriors made consistent — 15 December 2026

Hospital, police station, bank, warehouse and airport terminal, under the shared rules agreed with
the shop and leisure groups (one stone plinth, one trim roof edge on flat roofs, one sign height,
odd parts removed; [blueprint section](../../guides/BUILDING_DESIGN_BLUEPRINT.md#exterior-pass-civic-buildings--15-december-2026)).
Each unit has a new step `exterior_pass` (`scripts/buildings/<unit>.gd`), using the shared
`scripts/buildings/exterior_trim.gd` (copied byte-for-byte from the leisure branch, md5
`f4699e539cd667bd98875364ee0a9c6d`) and the civic helper `scripts/buildings/exterior_parts.gd`.

## How it was baked

The five unit scenes were restored from before the shell merge (`git checkout 33b31ff0^ --
scenes/town/{hospital,police,bank,warehouse,airport}.scn`) and baked once with
`tools/bake_unit.gd -- hospital police bank warehouse airport`. Removing named pieces is only
reliable before the merge, because the merge joins neighbouring pieces of the same colour.
The steps baked after that commit ran again in that bake: hospital `doctor_li_outside`,
`bed_meshes_once`, `moved_west`; warehouse `moved_east`; airport `driver_outside`,
`one_front_sign`. Then `exterior_pass` ran. Rectangles were measured before the two moves, and
the steps shift them by the move (`exterior_parts.moved`). The shader catalogue was rebuilt
(`tools/shader_catalog.gd`: 118 variants, 113 saved).

A control bake (the same restore and re-bake with no new step) shows what the re-bake alone
changes. The hospital saves 23 materials into its scene (HEAD: 0), and about 176 node names are
auto names that differ. `applied_steps` are the same.

## What changed

| Building | Removed (odd or doubled parts) | Unified |
|---|---|---|
| Police | striped awning under the canopy (top and 13 stripes), the cornice under the eave fascia, the grey storefront plinths (2) | stone plinth on all walls, stopping at the door; sign band and lettering 0.13 lower (board 0.4 above the canopy). The pitched roof keeps its eave fascia. |
| Bank | the second entrance canopy and its 2 braces (the facade's canopy stays), striped awning (top and 13 stripes), front cornices (three trims were stacked on the front eave), side cornices, the colour band across the door, 0.70 plinths and annex cornices (11) | stone plinth on all walls; trim coping on the annex's flat roof; sign frame, face and BANCO lettering 0.10 lower |
| Hospital | the terrace's 8 dark parapet copings; 5 eave strips hidden inside the parapets | trim coping on every parapet run (main block and annex); the 3 eaves showing at the stair opening in trim colour; stone plinth round the main block, the annex and the lift tower, stopping at the entrance; HOSPITAL board and lettering 0.12 higher (0.4 above the canopy) |
| Warehouse | dark plinths (9 pieces on three sides), the reception's dark coping (3) | stone plinth on all four sides, stopping at the loading doors and the entrance; the 52 cladding ribs reach down to it (bottom 0.70 → 0.62); trim coping on the hall parapet and the reception roof |
| Airport | the dark front cornice | trim coping round the terminal's flat roof; stone plinth on the terminal walls, stopping at the door and at the control tower |

The coplanar gap pass ran once more per unit after the new pieces: hospital pass 5 (11 faces
moved), police 6 (0), bank 7 (11), warehouse 8 (3), airport 9 (9).

**Kept on purpose.**
- These pieces carry vocabulary words, so `exterior_parts.remove` keeps them: the police
  `Police Station sign panel` and `Police badge emblem`, and the bank `Bank sign panel` and
  `Building plaque`. They now sit behind the sign boards or canopies. The police badge's gold
  corner still shows just above the canopy.
- Not touched: the control tower, the helipad, the elevator, doors and their metadata,
  interiors, footprints and positions.

**Sign exceptions.**
- Warehouse: the ALMACÉN sign sits on the hall wall, not over a door, so it stays.
- Airport: the doors are 5.6 m tall. A board 0.4 above the canopy would cover the door glass,
  so the AEROPUERTO sign stays on its header.

## Triangles (`audit.gd`, visible meshes)

| Scene | HEAD (tris / meshes) | control re-bake | after |
|---|---|---|---|
| hospital.scn | 412,170 / 3,462 | 383,769 / 3,469 | 384,399 / 3,478 |
| outside/hospital.scn | 23,039 / 5 | 21,641 | 22,202 / 5 |
| police.scn | 337,724 / 316 | 337,724 / 355 | 337,908 / 344 |
| bank.scn | 87,822 / 436 | 87,822 / 482 | 87,644 / 466 |
| warehouse.scn | 46,253 / 430 | 45,718 | 46,170 / 444 |
| airport.scn | 329,000 / 1,209 | 329,054 | 329,152 / 1,228 |
| outside/airport.scn | 8,682 / 8 | 8,746 | 8,846 / 8 |

Against the control re-bake, the exterior pass adds 0.1–1 % triangles (plinths and copings)
and removes a few hundred on the bank. Against HEAD, the hospital is 6.7 % lighter and its
outside 3.6 % lighter, from the re-bake. Mesh counts rise slightly: the new plinths and copings
are separate boxes the shell merge keeps. The bank and police counts are lower than in the
control re-bake.

## Pictures (2 pm, `views.gd`, windowed, `VT_FOCUS` = the five units)

- `<unit>_before_after.jpg`: before on the left and after on the right; eye level on top,
  3/4 view below.
- `police_front_close.jpg`, `bank_front_close.jpg`, `hospital_front_close.jpg`: the entrance,
  before (top) and after (bottom).

The before pictures are from HEAD (c7dc053c). The airport's before pictures were taken again
after `views.gd` was fixed to frame the terminal. The bank's front faces −X (its old "side3").

## Checks (run once, `dev_focus.txt` = `all`, isolated HOME)

- `docs/evidence/closed-buildings-20261214/verify.gd` (`VT_NEARBY=1 VT_PHONE=1`): **197 checks,
  0 failed**. It covers the hospital's and airport's outsides, loading, words and doors. Godot exits with 137 at quit (usual).
- `run_checks.py --only runtime_resources,building_lookup,map_facades,hospital_remodel,warehouse`:
  PASS 2, NEW 3. None of the NEW labels comes from this pass, but no HEAD baseline was run to
  confirm it:
  - `runtime_resources`, `building_lookup` PASS.
  - `map_facades` NEW: *street ray picks new facade HOSPITAL* is the known label
    (`data/expected_check_failures.json`). *street ray picks new facade LIBRARY* is new and
    comes from the school rebuilt with the library as a room (c7dc053c).
  - `warehouse` NEW (3): *warehouse at its site (-43.0, 0.0, 220.8)*, *warehouse/tower gap over
    10* and *Paty's seat point moved with her*. The check still expects the warehouse where it
    stood before `moved_east` (14 Dec, −8 m).
  - `hospital_remodel` NEW (113): every "Walk blocked" names the closed hospital's
    `Entrance_hospital_0/SlidingDoor/Leaf/Door body` or `Buildings/Hospital/Floor1/FacadeSill3`.
    The walks follow the old way in through an open door and coordinates from before
    `moved_west`. The new plinth and coping are not solid, and none of them is named.
  - All five checks report "Godot crashed on exit after the summary (exit -6)". They are
    judged by their summaries.

Follow-up (P3): update `check_warehouse` and `check_hospital_remodel` for the 14 Dec moves and
the closed hospital door, and `map_facades` for the library facade.
