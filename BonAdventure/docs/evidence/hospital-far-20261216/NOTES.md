# Hospital side windows seen from afar (16 Dec 2026)

Item 18 of the user's 16 Dec list: check the side windows framed and the grey sill bars removed
earlier that day (step `side_windows`, [cleanup-pizza-hospital-20261216](../cleanup-pizza-hospital-20261216/NOTES.md#item-9-hospital-side-windows-and-grey-bars-hospital-step-side_windows))
from a distance, as the pizza place's far view was checked. Looked for: windows that flicker
against the wall, vanish or pop at a draw distance, differ in colour near and far, and a far
stand-in still showing the old uneven windows or grey bars.

**Result: no fix needed. `hospital.gd` and both hospital scenes are unchanged** (HEAD 06673133),
so there was no re-bake and no checks were run. Two shared, pre-existing far-view limits are
listed under [Outside this unit](#outside-this-unit-not-changed).

## How

`capture.gd` (adapted from the pizza/hospital one): full town (`VT_FOCUS=all`, `dev_focus.txt`
left at `all`), 14:00, the game's own camera far plane. Each image is a pair: left the view,
right the same view with the camera 4 cm to the side, so z-fighting would show as speckles that
change between the two. It prints the draw calls and whether the hospital's far stand-in or the
near unit is drawn. `inspect.gd` prints the stand-in mesh (box, wall and roof colours).

Distances in file names are town metres from the window face along the view line (world = town ×
1.3; `render_culling.gd` ranges are world units: shell 120, swap to the stand-in at 145 from its
centre on desktop; 75 and 100 on a phone; camera far 130 desktop, 80 phone).

| set | camera | distances (town m) | files |
|---|---|---|---|
| desktop | `front`: from the front road, east face at a grazing angle | 15, 30, 45, 60, 90, 130, 160 | `desk-front-*` |
| desktop | `west`: from the back road past the annex, west face and back | same | `desk-west-*` |
| desktop | `east`: square on to the east face | 15 (from 30 m on the camera is inside the school, which stands there; those views were dropped) | `desk-east-15` |
| phone (`VT_PHONE=1`) | front, west, across the swap (77 town m from the centre) | 40, 60, 70, 80, 95 | `phone-*` |
| stand-in alone (`standin=1`, fog off) | front, west, east | 30, 60 | `standin-*` |

Panes found (all 15 side panes, 5.2 × 2.5, x = 56 east and 74 west, three floors): visibility
range 0..120 (world), no own `visibility_parent`, as other glass.

## Findings

- **No flicker.** At 15 to 60 m every frame bar and rail is identical in both frames of each pair
  (`desk-front-15/30/60`, `desk-west-15/30`, `desk-east-15`). The frame stands 0.03 to 0.09 out of
  the glass and is not coplanar with the wall or the mullions inside the glass.
- **Even windows, same colour near and far.** All 15 side windows read alike on all three floors at
  every distance where they are visible; their teal frame matches the front and back windows
  (`desk-west-15`: back and west faces side by side). From 60 m on they fade into the fog together
  with the rest of the building.
- **No grey bars.** The sill patches under the windows measure (203, 200, 187) against the wall's
  (204, 201, 188) in `desk-east-15` (pixel means), so the merged-shell sills and the 3 sills with
  their own mesh match the wall; no bar shows at any distance.
- **No pop of the windows before the swap that matters.** The glass hides at 120 (world) from
  itself, the shell only at the stand-in swap, so between about 92 and 111 town m the frames show
  without glass. At that distance the building is in heavy fog (`desk-front-90`): no visible
  change. The frames are in the merged shell, so they leave with the shell, not earlier.
- **Far stand-in: no old windows or bars.** The stand-in is rebuilt from the shell at every bake
  and has no windows at all: one averaged colour per 2 m column (`standin-*`). It shows no sill
  bars. Its side columns that contain windows are a little darker (frames and window reveals
  averaged in), and its wall colours (b4bfbf to dfdfdf) are greyer than the real wall (edf0e8).
  This is how every stand-in works (`tools/shell_bake.gd`), not from the 16 Dec step.

## Outside this unit (not changed)

Seen while checking; both are shared code, recorded here for whoever owns `render_culling.gd` /
`tools/shell_bake.gd`. Low priority: neither is visible from the hospital's roads in practice.

1. **The stand-in swap lies beyond the far plane.** Desktop: swap at 145 (world) from the
   stand-in's centre, camera far 130, so at the swap the hospital is already beyond the view
   (`desk-front-130`, `desk-west-130`: nothing drawn there). Phone: swap at 100, far 80, so after
   the swap only the clipped near corner of the block shows, as a narrow pale sliver in the fog
   (`phone-front-60`, `phone-west-60`, against the whole fogged building at `phone-front-40`).
   Applies to every unit with a stand-in.
2. **Stand-in colours.** Averaging per 2 m column gives vertical stripes and a greyer tone than
   the real walls; the hospital's front entrance canopy (3.6 m) becomes a dark grey slab
   (949faa) across the front (`standin-front-30`). Hidden by fog and the far plane today (point 1);
   matters only if the swap is ever moved nearer.

## Checks

None run: nothing changed (the task's rule: checks only after a change). No bake.
