# Shop front clean-up — 16 December 2026

User's clean-up list, items 3, 5 and 8 (clothing store, taquería, electronics store, bank). Each change is
a new step `facade_cleanup` at the end of the unit's `STEPS` (scripts/buildings/<unit>.gd), baked with
`tools/bake_unit.gd -- clothing taqueria electronics bank` (which also rewrote the closed outsides
`scenes/town/outside/{clothing,taqueria,electronics}.scn`). Shared code: `scripts/buildings/facade_cleanup.gd`.

## What was wrong and what changed

| Item | Found | Change |
|---|---|---|
| 3 Clothing: hole above the door | Loading door 3.17 high (`data/buildings.json`), wall opening up to `Buildings/ClothingStore/FrontHeader` at 4.14: an open strip under the ROPA band (into the shop; into the sky in the closed outside copy). | Wall in the header's colour (`Door transom wall`, merged into the Baked shell) and a rose SHOPFRONT transom (`Door transom`, scenes/props/window.tscn, opaque glass) fill z 162.2–165.8, y 3.17–4.14. |
| 5 Taquería: windows of two colours | `Map facades/TAQUERÍA`: the left window was the window component (`Blue glazing/Glass`, opaque glass 738fa1); the right one only a teal quad (3a8f9e) merged into the facade's Baked shell. | Teal triangles removed from the shell; a copy of the window component put in their place (`Blue glazing/Blue glazing_Glass 2`). |
| 5 Taquería: hole above the door | Door 2.9 high, `TaqueriaSite/Cafe/DoorHeader` from 3.6: open strip x −62.7…−59.3. | Wall in the header's sage colour and a cream (TRIM) SHOPFRONT transom, y 2.9–3.6. |
| 5 Electronics: same windows | `Map facades/ELECTRONICS`: as the taquería (teal quad at z 131.95–134.3). | Same fix (`Shop window glazing/Shop window glazing_Glass 2`). Its door fills the opening (4.19), so no transom. |
| 8 Bank: sign floating in the doorway | `RelocatedSites/Bank/Building` (word object `building`, panel + Area3D) with its label `BUILDING upgrade sign2` ("EDIFICIO"), hanging in the open front door at y 2.4–3.0. | Both removed. The word `building` stays on `RelocatedSites/Bank/Building plaque` above the door, so `data/journal_places.json` (`"building": ["bank"]`) still holds. |
| 8 Bank: "CAJEROS ADENTRO" | `Map facades/BANK/Facade lettering2` (source text "ATMs INSIDE", translated by data/sign_translations.json). | Removed. The translation entry is now unused (left in place). |

The clothing store's registry `repaint` (3a8f9e → 738fa1, outside copy only) hid its teal window outside;
it now finds nothing to repaint and can go.

## Pictures

`before-*.jpg` / `after-*.jpg`, rendered with `capture.gd` (a copy of
exterior-sides-20261215/capture.gd writing here) with the units loaded (VT_FOCUS=clothing,taqueria,electronics,bank,
VT_SPAWN=none, isolated HOME): `clothing`, `clothing-close`, `taqueria`, `taqueria-close`, `taqueria-angle`,
`electronics`, `electronics-angle`, `bank`, `bank-door`. Views (town coordinates) are in the command below.

    HOME=<scratch> VT_FOCUS=clothing,taqueria,electronics,bank VT_SPAWN=none godot --path . --audio-driver Dummy \
      --resolution 960x640 --script res://docs/evidence/cleanup-shops-20261216/capture.gd -- prefix=after \
      view=clothing:-117,3.2,164:-129.3,3.6,164 view=clothing-close:-123.5,3.6,164:-129.3,4.0,164 \
      view=taqueria:-61,2.6,55:-61,3.0,42 view=taqueria-close:-61,3.0,48:-61,3.4,42 view=taqueria-angle:-52,2.6,50:-61,3.0,42 \
      view=electronics:113,3,137:125.2,3.2,137 view=electronics-angle:115,3,128:125.2,3.2,137 \
      view=bank:113,3,108:126.2,3.2,108 view=bank-door:119,2.6,108:126.2,2.8,108

Not rendered: the closed outside copies themselves (what is drawn while the unit is not loaded). They
were checked headless instead: no teal left on the clothing and electronics outsides; the door gaps now
hold the transom glass and frame. The taquería outside (and probably its unit) still has a 1.56 × 0.07 m
horizontal teal sliver at sill height (y 1.075, x −66.5…−64.9), under the new window's sill: not
visible in the renders.

## Checks (16 Dec 2026, VT_FOCUS=all, isolated HOME; other helpers' uncommitted bakes were in the tree)

`python3 tools/run_checks.py --only runtime_resources,map_facades,building_access,world_signs,bank_rework`:
PASS runtime_resources, building_access, bank_rework. NEW map_facades ("street ray picks new facade
LIBRARY", the school's work) and NEW world_signs ("supermarket sign labels: 36 (37 since 18 Nov 2026)"):
neither is in these four buildings. Godot crashed on exit after each summary (exit 134, judged by summary).
