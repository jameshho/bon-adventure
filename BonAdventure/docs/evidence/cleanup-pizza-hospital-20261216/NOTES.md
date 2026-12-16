# Pizza place seen from afar, hospital side windows (16 Dec 2026)

Clean-up items 4 and 9 of the user's 16 Dec list. Units `burger` and `hospital` only; both baked
with `tools/bake_unit.gd`. Views: `capture.gd` in this folder (a copy of the exterior-sides one),
`d-before-*` before the change and `d-after-*` after it, same cameras.

## Item 4: tables inside the pizza place from afar (`burger`, step `far_dining`)

Cause: the dining room's tables, chairs and booth benches are word props (word_key), so each mesh
is its own draw and is not batched. `render_culling.gd` gives them the mid-prop range
(MID_PROP_RANGE 70 × RANGE_SHARE 0.45 = 31.5 m; seats and food 27 m), so from the street the room
behind the glass front looked empty.

Options weighed:

- **Opaque windows.** No draw cost, but the glass front is this building's design: the room is
  meant to be seen from the patio and the street up close. Opaque glass everywhere hides it there
  too; a near/far swap of the glass adds a draw and a visible pop when it changes.
- **Keep the real tables and chairs drawn further.** 10 table sets and 4 booths, about 110
  table/chair/bench meshes (plus seats), each its own draw: 50+ more draws out to the shell range
  (120 m, 75 m on a phone). Too much for the phone budget.
- **Chosen: one far copy.** The step merges the shapes of every table, chair and bench (their
  `Model` and `Seat` meshes, 110 pieces, 14,720 triangles) into one vertex-coloured mesh,
  `BurgerSite/Burger/Far dining`: one draw, no shadow, drawn from 31.5 m (where the real ones
  hide) until the unit's far stand-in takes over. Each piece is 2 % smaller about its own middle,
  so where a real prop still shows (one kept because it faces outdoors) the real one covers the
  copy without flicker. Meta `keep_own_draw` keeps it out of the runtime batches; its range start
  keeps it out of the shell bake and the runtime trim. The room, words and game spots are
  unchanged. A later change to the furniture needs the step baked again (it rebuilds the copy).

## Item 9: hospital side windows and grey bars (`hospital`, step `side_windows`)

Cause: the ward windows on the west (x = 74) and east (x = 56) faces, all three floors, are 5.2 m
panes whose mullions sit inside the glass in near-white, so they read as bare openings, with a
pale grey sill bar (d6e2df, 7.7 m wide, floor to glass) under each. The front and back windows
have a teal frame (6c8989) outside the glass and wall colour below.

Change: the sill bars take the wall colour (edf0e8) in the merged shell (76 triangles; one sill
per floor that kept its own mesh gets the wall material), and each of the 15 side windows gets
the front's frame outside the glass, a rail top and bottom and a bar at each side and in the
middle, written into the Baked shell with `exterior_sides.gd` `piece()` (75 boxes, no new node or
draw).

## Checks

Bakes: `burger` ("110 pieces, 14720 triangles in one far mesh from 31.5 m"), `hospital` ("15
windows framed (75 boxes), 76 sill triangles and 3 own sills in wall colour"), both OK.

`run_checks.py --only runtime_resources,hospital_remodel,hospital_departments,map_facades,building_access`
(VT_FOCUS=all, with other helpers' uncommitted work in other units present):

| check | result | labels |
|---|---|---|
| runtime_resources | PASS | |
| hospital_remodel | NEW 114 | all "Walk blocked" at the shut entrance (Entrance_hospital_0 door leaves): the walk starts outside the closed building; 113 recorded in shared-doors-20261215 before this pass, not from this change |
| hospital_departments | PASS | |
| map_facades | NEW 1 | "street ray picks new facade LIBRARY" (ray hits Buildings/School/Floor plan): school unit, not this change; HOSPITAL ray passes |
| building_access | PASS | |

Views: `d-before-pizza-far/mid`, `d-after-pizza-far/mid` (tables and chairs now show behind the
glass from the street), `d-before-hosp-se`, `d-after-hosp-se`, `d-after-hosp-west-close`,
`d-after-hosp-east`, sheets `d-before-hospital.jpg` / `d-after-hospital.jpg`. Render draw counts
are printed per view by capture.gd (after: pizza-far 218, pizza-mid 122).
