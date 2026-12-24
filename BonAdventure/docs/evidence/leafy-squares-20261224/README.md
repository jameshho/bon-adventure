# Car parks as small leafy squares, 24 December 2026

Approved in Judgment (aa6e0dd8679a). Twelve car parks keep their parking places on one side of the drive; the other side is light
plain paving with a tree in a round planter, flower islands and one or two benches (13 squares: the restaurants' lot has two). The
warehouse yard stays as it is: its truck and pickup need the room. Base step `leafy_squares` (`scripts/buildings/base.gd`, with
the layout of every square in `scripts/buildings/leafy_squares.gd`).

- Cars, drives, kerbs, the lots with their words and solids: not moved. No toy cars. Bay lines are left only where cars park.
- One mesh a square (paving, planter, islands, flowers, plus the lot's own bay lines and bollards, 178 loose nodes before), with a
  lighter far version. Trees are the town's species scenes, benches `natural_town_layout.gd` `bench()` drawn in one piece.
- Bollards beside a square are gone with the parking places they guarded; the restaurants' kerbs are drawn in the square's mesh.

| Phone mode, 1280 x 720, 27 views (`capture.gd`) | Before to after |
| --- | --- |
| Draws | never higher; up to 8 fewer (sports 640 to 632) |
| Triangles | 0.4 to 4.8% more (most: furniture 45518 to 47691) |
| `base.scn` | 12.12 to 12.56 MB (+3.6%), 13083 to 13001 nodes |

Checks: `verify.gd` 1971, 0 failures (seats and their direction, nothing solid in drives, parking places or door ways, a walker to
every door, no old word gone or moved; new words: 13 trees and 18 benches); coast 3589, 0 failures; `vehicle_arcade`,
`vehicle_boarding`, `building_access`, `seats_swan_boats`, `unstuck`, `road_physics`, `compact_layout`, `runtime_resources`,
`interaction`, `day_night`, `language` pass. `before-after.jpg` and `from-above.jpg`: before left, after right.
Not checked: a real phone. The town map picture still shows whole car parks until it is drawn again.
