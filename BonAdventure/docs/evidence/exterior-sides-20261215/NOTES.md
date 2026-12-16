# Building sides and backs — 15 December 2026

The side and rear walls of the buildings, which the three exterior passes of 15 Dec left as plain
cream rectangles, and the old "chapel sign obstruction" item. Design record:
[brief](../../guides/TOWN_DESIGN_BRIEF.md#building-sides-and-backs--15-december-2026). **Not yet
reviewed by the user.** Doors, door metadata, fronts, interiors, dimensions and word objects were
not touched. Restaurants, burger, taquería, barn, airport, school and playground belong to other
work and were not looked at here.

## What was looked at

`before-<unit>.jpg`: one sheet per unit (top: left side, back, right side; bottom: rear-left
corner, rear-right corner, front), 14:00, by [capture.gd](capture.gd). All thirteen units were
rendered first.

| Unit | Found | Done |
| --- | --- | --- |
| home, hospital, mystery, chapel | windows, trim and base on every side | nothing |
| supermarket, sports, furniture, bakery, police | both sides and the back blank | step `exterior_sides` |
| clothing, electronics | sides have two windows each; back blank | step `exterior_sides` (back only) |
| bank | sides blank, vault annex blank | step `exterior_sides` |
| warehouse | hall has cladding and high windows; reception back blank | step `exterior_sides` (reception back) |

## What was added

Shared helper `scripts/buildings/exterior_sides.gd`; each unit's step is at the end of
`scripts/buildings/<unit>.gd`. Colours come from `game_palette.gd`.

| Unit | Sides | Back |
| --- | --- | --- |
| supermarket | 3 high windows (1.8 × 0.8, green frames) each, pale blue band | 4 high windows, pale blue band, blue service door with a step, lamp, meter box, bin store, 2 downpipes |
| sports | 3 high windows (1.6 × 0.7) each, pale green band | green service door, lamp, meter box, bin store, 2 high windows, 2 downpipes |
| furniture | 3 high windows (2.0 × 0.7) each, pale teal band | teal service door, lamp, meter box, bin store, 3 high windows, 2 downpipes |
| bakery | 3 high windows (1.6 × 0.7) each, pale coral band | red kitchen door (at the south end, clear of the tree), lamp, vent, meter box, bin store, 2 high windows, 2 downpipes |
| police | 3 high windows (1.2 × 0.7) each, pale blue band | blue staff door, lamp, meter box, bin store, 3 high windows, 2 downpipes |
| clothing | — | rose service door, lamp, meter box, bin store, 2 high windows, 2 downpipes |
| electronics | — | blue service door, lamp, meter box, bin store, 2 high windows, 2 downpipes |
| bank | 2 tall windows (1.4 × 1.6, cream frame, stone sill) each on the main block; a vent on the annex's south side | annex: security lamp, meter box, 2 downpipes. No window or door: the vault is behind |
| warehouse | — | reception end: dark staff door, lamp, meter box |

- **Windows are blind.** They are built by the shared window component (`see_through` off, the
  dark outdoors glass, a preset frame) and sit on the wall's outer face. No wall is cut, so
  nothing shows of an inside, loaded or not, and nothing appears on the room side.
- **Doors never open.** Built by the shared door component (`interactive` off) 0.1 in front of
  the wall, on a stone step.
- **No new nodes.** The helper writes every piece (the components' built boxes too) as a
  vertex-coloured box into the unit's existing merged shell mesh that covers the spot. So there is
  no new mesh, material or draw call, no new "door" or "window" word object, and the closed
  buildings' outside copies carry the pieces ([bakery](outside-copy-bakery.jpg),
  [supermarket](outside-copy-supermarket.jpg), rendered with `VT_NEARBY=1`). A later change to
  the window or door component does not reach these copies.
- The bin stores are solid (one invisible body each); everything else has no collision.

## Triangles and draw calls

Unit scenes and closed outsides ([triangles.gd](triangles.gd)); a box is 12 triangles.

| Scene | triangles before | after | mesh nodes | nodes |
| --- | ---: | ---: | --- | --- |
| supermarket | 500,036 | 501,246 (+1210) | 1379 → 1379 | 2615 → 2617 |
| outside/supermarket | 12,890 | 14,044 (+1154) | 5 → 5 | 83 → 84 |
| sports | 332,277 | 333,449 (+1172) | 755 → 755 | 2156 → 2158 |
| outside/sports | 8,009 | 9,167 (+1158) | 5 → 5 | 22 → 24 |
| clothing | 173,341 | 173,935 (+594) | 215 → 215 | 1300 → 1302 |
| outside/clothing | 3,947 | 4,499 (+552) | 4 → 4 | 65 → 67 |
| electronics | 157,778 | 158,358 (+580) | 103 → 103 | 709 → 711 |
| outside/electronics | 4,378 | 4,926 (+548) | 2 → 2 | 61 → 63 |
| furniture | 376,024 | 377,154 (+1130) | 640 → 640 | 1380 → 1382 |
| bakery | 417,053 | 418,151 (+1098) | 296 → 296 | 1428 → 1430 |
| outside/bakery | 9,125 | 10,165 (+1040) | 5 → 5 | 42 → 44 |
| bank | 75,140 | 75,692 (+552) | 472 → 472 | 1275 → 1275 |
| police | 337,932 | 340,320 (+2388) | 346 → 346 | 1488 → 1490 |
| warehouse | 45,872 | 46,144 (+272) | 432 → 432 | 1502 → 1502 |

The two extra nodes per unit are the bin store's body and shape. Police rose by 2,388 triangles,
of which 1,080 are this pass (90 boxes). The rest is the baker: three pieces the door pass's bake
had left unmerged (ceiling finish, lobby tiles, the peaked roof) were merged and room-lit in this
bake; any rebake of police does the same.

Draw calls of each view, before → after, same cameras, native game with these thirteen units
loaded (`capture.gd` prints them):

| Unit | views |
| --- | --- |
| supermarket | left 686→687; back 1712→1712; right 571→571; rear-left 1252→1253; rear-right 1500→1500; front 305→307 |
| sports | left 1578→1578; back 1150→1150; right 1046→1046; rear-left 2024→2024; rear-right 632→632; front 300→300 |
| clothing | left 794→797; back 1610→1610; right 363→363; rear-left 1456→1459; rear-right 994→994; front 254→254 |
| electronics | left 538→538; back 1439→1439; right 402→402; rear-left 1268→1268; rear-right 1083→1083; front 207→207 |
| furniture | left 1477→1477; back 751→751; right 622→622; rear-left 1643→1643; rear-right 349→349; front 203→203 |
| bakery | left 322→322; back 1439→1439; right 551→551; rear-left 1172→1172; rear-right 1317→1317; front 173→173 |
| bank | left 1498→1498; back 1378→1378; right 307→307; rear-left 1423→1423; rear-right 1050→1050; front 235→235 |
| police | left 313→314; back 1673→1675; right 981→982; rear-left 673→674; rear-right 1768→1769; front 310→311 |
| warehouse | left 627→627; back 1382→1382; right 941→941; rear-left 940→940; rear-right 1305→1305; front 290→290 |

Most views are unchanged. Police is +1 or +2 (the baker's two new shell meshes above). The +1 to
+3 on a few supermarket and clothing views are other things in the frame (those units gained no
mesh node).

## Views

- `after-<unit>.jpg` against `before-<unit>.jpg` for the nine changed units.
- Close: [supermarket door, meter box, bins](after-close-supermarket-door.jpg),
  [police window and band](after-close-police-window.jpg), [bank window](after-close-bank-window.jpg),
  [furniture back](after-close-furniture-rear.jpg), [electronics back](after-close-electronics-rear.jpg).
- Seen in them: nothing floats, no window crosses a sign or a colour band, no flicker between a
  band and the wall. The sports, furniture, bank and Mystery House walls that face a neighbour
  across a narrow gap are shown along the wall from the rear corner.
- Not from this pass: the small white dot in front of several walls (a runtime marker, already
  noted in the leisure pass) and the orange tint at one end of the supermarket's rear base.

## Chapel sign

The brief's open item "resolve chapel sign obstruction" dates from the 25 Oct audit: the old
CHAPEL lettering was partly hidden behind the portico lintel. The 10–12 Nov rebuild removed the
portico and put the board on the wall over the door. Approach views at eye height:
[from the path](chapel-sign-approach-far.jpg), [near](chapel-sign-approach-near.jpg),
[from the east](chapel-sign-approach-east.jpg). The CAPILLA board and the IGLESIA notice board by
the path are fully visible in all three; the tree stands left of the building and the tower right
of the gable, clear of both. Nothing was changed in the chapel unit; the brief's line now says so.

## How it was baked

`tools/bake_unit.gd -- supermarket sports clothing electronics furniture bakery bank police warehouse`
on the scenes as the door pass left them (police and warehouse are uncommitted results of that
pass). The step only adds, so no scene was restored from before the merge.
**`data/shader_catalog.res` was not rebuilt** (shared with other work in this folder): run
`tools/shader_catalog.gd` once after everything is merged.

## Checks (run once, `dev_focus.txt` = `all`, isolated HOME)

| Check | Result |
| --- | --- |
| `runtime_resources` | pass |
| `building_access` | pass |
| `map_facades` | 1 label, already known: "street ray picks new facade LIBRARY" (school rebuild; recorded by the door pass and the three exterior passes). HOSPITAL no longer fails, as the door pass recorded |
| `world_signs` | 1 label: "supermarket sign labels: 36 (37 since 18 Nov 2026)". Not from this pass: the committed `supermarket.scn` (HEAD) and the scene before this bake both hold 36 labels; the shops exterior pass removed the hidden old lettering. Not in `data/expected_check_failures.json` and not in the door pass's notes (it did not run this check); the check's expected number needs updating |
| `closed-buildings-20261214/verify.gd` (windowed, `VT_NEARBY=1 VT_PHONE=1`) | 231 checks, 0 failed (the door pass: 231, 0) |

The three checks that load the town crashed on exit after their summaries (exit -6) and were
judged by the summary, as usual. Another agent was changing restaurants, burger, taquería, barn
and airport in this folder while these ran, so their state in these runs is whatever was on disk.
Not run: the full suite, baseline comparisons.

## Tools here

`capture.gd` (views and draw calls), `triangles.gd`, `survey.gd` (where rays meet each wall, wall
tops, shell meshes), `faces.gd` (wall planes in a unit scene).
