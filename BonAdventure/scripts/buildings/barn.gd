extends RefCounted
## Farm barn own script (docs/guides/MODULAR_TOWN.md, "Changing a building"); the barn is saved in
## scenes/town/barn.scn. Design (1 Nov 2026, docs/guides/TOWN_DESIGN_BRIEF.md farm barn record):
## gambrel roof, open X-braced double doors, a walkable hayloft reached by a climbable ladder;
## 12 x 9 foundation. Barn frame: town units (Apartment scale 1.3 applies), door on local -Z,
## walls centred on x +-6 and z +-4.5. The constants were moved here from the deleted startup
## pass barn_interior.gd (6 Nov 2026); docs/evidence/barn-20261101/verify.gd uses them.
const STEPS := []

const IN_Z := 4.375
## Gambrel profile (x, y) on the right half: wall top at the outer face, knee, ridge.
const EAVE := 6.0
## Plank floor top: above the farm lawn slab (LA GRANJA lawn, top 0.12) that runs under the barn.
const FLOOR := .16
## Hayloft over the rear band; the ladder rises through a notch in its front edge, standing at
## the notch's back and facing the door.
const LOFT := 3.0
const LOFT_Z := .6
const NOTCH_Z := 2.1
## Parts of the old 5-high shell that the remodel removed (the check confirms they stay gone).
const OLD_SHELL := ["WestWall", "EastWall", "RearWall", "FrontPier", "FrontPier2", "DoorHeader", "Roof"]
const LAWN := .12
const WALK_W2 := 3.5
const WALK_D2 := 2.5
const WALK_EAVE := 3.0
const WALK_RIDGE := 4.3
const WALK_DOOR_W2 := 1.0
const WALK_DOOR_H := 2.6

## The roomier hen house (user, 25 Nov 2026: "improve the interior of the hen house and make it
## bigger by 20%. also fix the flickering, the baskets in the house is flickering"; and "the new
## hen should replace the old ones"). Replaces everything `walk_in_hen_house` built under
## `Barn/Hen house` (same node, script, child names and spot order: five nest boxes, the corner
## nest, five yard nests, so saved eggs keep their spots). Every size is the walk-in coop's
## times 1.2: 8.4 x 6.0, eave 3.58, ridge 5.14, doorway 2.4 x 3.1, on the lawn at town
## x 81.1...89.5, z 73.4...79.4 (west fence x 90, south fence z 73).
## Flicker fix: the old nest row put its straw's underside on the shelf top and its dividers' and
## lip's faces in the shelf's planes. Here no two parts share a face plane: boards meet edge to
## face, dividers stop short of the shelf fronts, straw floats a centimetre up, and window panes
## sit inside their frame bars instead of behind them.
## Inside: a plank floor with loose straw patches (each at its own height), a wood wainscot on
## three walls, tie beams and a ridge beam, five separate nest cubbies on a stand with a perch
## bar and a ladder plank up to it, a ladder roost against the south wall, a hanging tube feeder
## and a bell waterer on a block, a dust bath, a hay bale with a feed sack and a lantern. The
## six hens are copies of the farm's clay hen ParkZoo/Hen (base step `hen_clay_roams`; bake the
## base first): four in the yard, two inside.
const ROOMY := 1.2
const ROOMY_COOP := Vector3(85.3, 0.0, 76.4)
const ROOMY_W2 := WALK_W2 * ROOMY
const ROOMY_D2 := WALK_D2 * ROOMY
const ROOMY_EAVE := LAWN + (WALK_EAVE - LAWN) * ROOMY
const ROOMY_RIDGE := LAWN + (WALK_RIDGE - LAWN) * ROOMY
const ROOMY_DOOR_W2 := WALK_DOOR_W2 * ROOMY
const ROOMY_DOOR_H := WALK_DOOR_H * ROOMY
## The egg crate's table: outside, against the east wall north of the doorway (town).
const ROOMY_CRATE_TABLE := Vector3(80.45, LAWN, 78.6)
