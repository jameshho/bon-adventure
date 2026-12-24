extends RefCounted
## The police station redrawn inside (23 Dec 2026, docs/evidence/civic-redraw-20261223): quiet stone floor,
## powder-blue panelled lower walls under a wooden rail, a rounded wooden front desk with a brass shield
## (the focal point beside the door), a matching evidence counter, blue enamel lamps, soft cabinets and
## cork board in the back rooms. Step `police_redraw` of police.gd; tools: civic_kit.gd.
## Inside x -160.86..-139.13, z 70.14..89.86, floor .03; the row of back rooms starts at x -153.5.
## The posters, the lineup wall, its numbers and marks, the evidence and all chairs are untouched.
const Civic := preload("res://scripts/buildings/civic_kit.gd")
const Palette := preload("res://scripts/core/game_palette.gd")
const FLOOR := .03

var k
var wood := Civic.mix(Palette.WOOD, Palette.CREAM, .2)
var wood_light := Civic.mix(Palette.WOOD, Palette.CREAM, .42)
var wood_deep := Civic.mix(Palette.WOOD, Palette.BROWN, .3)
var cream := Civic.mix(Palette.TRIM, Palette.WALL_CREAM, .3)
var stone := Civic.mix(Palette.STONE, Palette.TRIM, .45)
var powder := Civic.mix(Palette.accent("sky", 0), Palette.accent("teal", 1), .32)
var powder_light := Civic.mix(Palette.accent("sky", 0), Palette.STONE, .3)
var navy := Civic.mix(Palette.COBALT_DEEP, Palette.INK, .35)
var navy_light := Civic.mix(Palette.COBALT, Palette.INK_SOFT, .3)
var brass := Civic.mix(Palette.WOOD, Palette.SUN, .55)

func build(town: Node3D, game) -> void:
	k = Civic.new(town, game, ["RelocatedSites/Police"], "Police redraw")
	k.hidden = [[2, 89.855, 1], [2, 70.145, -1], [0, -139.135, 1], [0, -160.855, -1], [1, .033, -1], [1, 5.715, 1]]
	_clear()
	_floors()
	_walls()
	_front_desk()
	_evidence()
	_back_rooms()
	_lamps_and_plants()
	k.done()

func _clear() -> void:
	k.cut([
		[-160.9, .0, 70.0, -139.0, .045, 90.0, ["ffffff"]],
		[-160.9, .0, 70.0, -139.0, .25, 90.0, ["8f5e33"]],
		[-160.9, 4.4, 70.0, -139.0, 4.8, 90.0, ["2a6aa8"]],
		[-147.1, .0, 78.7, -139.1, .06, 81.3],
		[-144.8, .0, 71.8, -141.4, 1.55, 73.0, ["b97e4a", "2a6aa8", "1f3f78", "c9a24a", "f6e7cc"]],
		[-146.6, .1, 83.0, -143.4, .9, 84.2, ["2a6aa8", "f6e7cc"]],
		[-151.4, 3.6, 86.4, -150.6, 5.3, 87.2], [-149.3, 3.6, 79.6, -148.7, 5.3, 80.4],
		[-143.8, 3.6, 79.6, -143.2, 5.3, 80.4], [-143.4, 3.6, 72.1, -142.8, 5.3, 72.7], [-147.8, 3.6, 73.2, -147.2, 5.3, 73.8],
		[-139.9, .0, 83.7, -139.2, 1.3, 84.4], [-142.8, .0, 70.2, -142.2, .6, 70.9], [-149.4, .0, 89.1, -148.7, .6, 89.8],
	])
	k.bare_in([
		[-140.0, .0, 70.15, -139.2, 1.3, 70.95], [-142.9, .3, 70.15, -142.1, 1.3, 70.95], [-149.5, .3, 89.0, -148.6, 1.3, 89.85],
		[-160.9, .5, 81.5, -156.0, 1.0, 82.0], [-142.1, 2.3, 70.2, -139.5, 3.3, 70.4], [-148.6, 2.3, 86.9, -148.4, 2.6, 87.2],
	])
	k.paint([
		[[-161.0, 2.9, 70.0, -139.0, 3.2, 90.0], {"2a6aa8": Color(wood_deep)}],
		[[-161.0, .0, 70.0, -139.0, 4.4, 90.0], {"2a6aa8": Color(navy_light), "1f3f78": Color(navy), "2f4a78": Color(navy)}],
		[[-148.1, .0, 89.2, -140.4, 2.1, 89.9], {"2d2f3a": Color(wood_deep), "8c949c": Color(wood_light), "f7cf3f": Color(cream)}],
		[[-158.2, .0, 81.5, -154.0, 2.0, 82.1], {"2d2f3a": Color(wood_deep), "8c949c": Color(wood_light)}],
		[[-155.8, .0, 72.3, -155.6, 1.1, 77.1], {"8c949c": Color(navy)}],
		[[-145.2, .0, 87.1, -142.3, .95, 88.2], {"8c949c": Color(wood_deep), "2f4a78": Color(navy_light)}],
		[[-160.9, .0, 81.9, -160.7, 2.0, 83.9], {"3f5770": Color(navy_light), "c9d0d6": Color(brass)}],
	])

func _floors() -> void:
	var tile := Palette.SANDY_PAVING.lerp(Palette.TRIM, .3)
	k.tiles("Hall floor", [[-153.5, 70.14, -139.13, 83.6], [-153.5, 83.6, -148.5, 89.86], [-160.86, 81.4, -153.5, 84.4], [-160.84, 77.25, -153.55, 81.35, .063]], FLOOR + .002, .9,
			tile, Palette.STONE.lerp(tile, .4), Color(powder).lerp(Palette.STONE, .35), "corners", Vector2(-139.13, 80.0))
	k.tiles("Wooden floor", [[-148.5, 83.6, -139.13, 89.86], [-160.84, 84.45, -153.55, 89.84, .063]], FLOOR + .002, .55, Palette.WOOD.lerp(Palette.CREAM, .42), Palette.WOOD.lerp(Palette.CREAM, .12), null, "boards_x")
	k.tiles("Lineup floor", [[-160.84, 70.17, -153.5, 77.14]], FLOOR + .002, .8, Palette.ROOF.lerp(Palette.STONE, .3).lerp(Color(powder), .2), Palette.ROOF.lerp(Color(navy), .15))
	k.piece("Door runner", func() -> void:
		k.wall(Vector3(-143.1, FLOOR, 80.0))
		k.plain(Vector3(0, .008, 0), Vector3(7.7, .016, 2.3), navy_light)
		for z in [-.98, .98]:
			k.face_up(Vector3(0, .019, z), 7.4, .05, cream)
		for x in [-3.7, 3.7]:
			k.face_up(Vector3(x, .019, 0), .05, 1.96, cream))

func _walls() -> void:
	k.piece("Panelled lower walls", func() -> void:
		var runs := [
			[Vector3(-139.135, FLOOR, 74.15), Vector2(-1, 0), 7.8, .72], [Vector3(-139.135, FLOOR, 82.7), Vector2(-1, 0), 1.5, .72],
			[Vector3(-142.1, FLOOR, 70.145), Vector2(0, 1), 5.8, .72], [Vector3(-147.5, FLOOR, 70.145), Vector2(0, 1), 5.0, .42],
			[Vector3(-151.75, FLOOR, 70.145), Vector2(0, 1), 3.4, .72],
			[Vector3(-147.5, FLOOR, 83.525), Vector2(0, -1), 1.95, .72], [Vector3(-141.35, FLOOR, 83.525), Vector2(0, -1), 4.2, .42],
			[Vector3(-148.575, FLOOR, 87.6), Vector2(-1, 0), 4.4, .72], [Vector3(-151.0, FLOOR, 89.855), Vector2(0, -1), 4.8, .72],
			[Vector3(-153.425, FLOOR, 85.77), Vector2(1, 0), 2.7, .72], [Vector3(-153.425, FLOOR, 74.65), Vector2(1, 0), 5.0, .72],
			[Vector3(-160.8, FLOOR, 87.15), Vector2(1, 0), 5.3, .72], [Vector3(-157.2, FLOOR, 89.855), Vector2(0, -1), 7.2, .72],
			[Vector3(-160.8, FLOOR, 79.3), Vector2(1, 0), 4.0, .72], [Vector3(-157.2, FLOOR, 81.325), Vector2(0, -1), 7.2, .72],
			[Vector3(-143.8, FLOOR, 89.855), Vector2(0, -1), 9.2, .42],
		]
		for run in runs:
			k.wall(run[0], run[1])
			k.panels(-run[2] * .5, run[2] * .5, run[3], powder, powder_light, wood, 1.15))
	k.piece("Wall moulding", func() -> void:
		k.moulding([[Vector3(-150, 4.55, 70.15), Vector2(0, 1), 21.7], [Vector3(-150, 4.55, 89.85), Vector2(0, -1), 21.7], [Vector3(-160.85, 4.55, 80), Vector2(1, 0), 19.7],
				[Vector3(-139.14, 4.55, 74.1), Vector2(-1, 0), 8.0], [Vector3(-139.14, 4.55, 85.9), Vector2(-1, 0), 8.0]], cream, powder))

## The desk by the door: thick rounded top, blue panels between wooden posts, a brass shield.
func _front_desk() -> void:
	k.dress(k.find("Police reception"), func() -> void:
		k.wall(Vector3(-143.1, FLOOR, 72.88))
		k.desk(-1.6, 1.6, 1.47, .98, wood, navy_light, wood_light, wood_deep, 3)
		for x in [-1.6, -.533, .533, 1.6]:
			k.raised(Vector3(x, .7, .0), .15, 1.36, .06, wood_deep)
		k.soft(Vector3(0, .16, .02), Vector3(3.3, .1, .1), brass, .7))
	k.dress(k.find("Interior/Badge emblem"), func() -> void:
		k.wall(Vector3(-143.1, .8, 72.95))
		k.shield(Vector3.ZERO, .72, brass, cream, navy))
	k.recolour(k.find("Reception monitor"), {"3d4e59": Palette.IRON})

func _evidence() -> void:
	k.dress(k.find("Partitions/Evidence counter"), func() -> void:
		k.wall(Vector3(-145.0, .0, 83.1), Vector2(0, -1))
		k.desk(-1.5, 1.5, .86, 1.0, wood, navy_light, wood_light, wood_deep, 3, .04))
	k.dress(k.find("Interior/Examination table top"), func() -> void:
		k.wall(Vector3(-143.8, .92, 87.65))
		k.soft(Vector3(0, -.01, 0), Vector3(2.96, .07, 1.06), wood_light, .8)
		k.plain(Vector3(0, -.1, 0), Vector3(2.7, .12, .84), wood))

func _back_rooms() -> void:
	for leg in k.parts[0].get_node("Interior").get_children():
		if leg is Node3D and k.to_town(leg).origin.distance_to(Vector3(-143.8, .45, 87.65)) < 1.7 and leg.name.begins_with("@"):
			k.recolour(leg, {"8c949c": Color(wood_deep)})
	# Records: three soft cabinets, each drawer with a brass pull and a label.
	for n in 3:
		k.dress(k.find("Records cabinet" + ("" if n == 0 else str(n + 1))), func() -> void:
			k.wall(Vector3(-154.6 - 1.1 * n, .0, 84.33), Vector2(0, -1))
			k.plain(Vector3(0, 1.04, .35), Vector3(1.06, 2.06, .68), powder)
			k.soft(Vector3(0, 2.08, .36), Vector3(1.1, .07, .74), wood, .8))
	for n in 9:
		var x := -154.6 - 1.1 * (n / 3)
		var y: float = [.58, 1.1, 1.62][n % 3]
		k.dress(k.find("File drawer face" + ("" if n == 0 else str(n + 1))), func() -> void:
			k.wall(Vector3(x, y, 83.63), Vector2(0, -1))
			k.raised(Vector3(0, 0, -.01), .9, .44, .06, powder_light)
			k.plain(Vector3(0, -.06, .06), Vector3(.24, .045, .05), brass)
			k.face(Vector3(0, .1, .053), .3, .1, cream))
	for title in ["Interior/Riot helmet", "Interior/@Node3D@15333", "Interior/@Node3D@15335"]:
		var node: Node3D = k.find(title)
		var at: Vector3 = k.to_town(node).origin
		k.dress(node, func() -> void:
			k.wall(at)
			k.ball(Vector3(0, .0, 0), Vector3(.26, .22, .26), navy_light, 7)
			k.plain(Vector3(0, -.02, .09), Vector3(.2, .08, .09), Civic.mix(Palette.accent("sky", 0), Palette.TRIM, .3)))
	for title in ["Interior/Police locker A", "Interior/Police locker B"]:
		if k.parts[0].get_node_or_null(title) != null:
			k.recolour(k.find(title), {"5f7f9f": Color(powder)})
	# The gold rectangle on the end wall becomes a shield, the bare board a cork board with a case on it.
	k.dress(k.find("Police badge"), func() -> void:
		k.wall(Vector3(-160.74, 3.3, 82.895), Vector2(1, 0))
		k.shield(Vector3.ZERO, .86, brass, navy_light, cream))
	k.dress(k.find("Evidence board"), func() -> void:
		k.wall(Vector3(-160.78, 2.6, 87.14), Vector2(1, 0))
		k.soft(Vector3(0, 0, .03), Vector3(2.44, 1.2, .07), wood, .6)
		k.face(Vector3(0, 0, .067), 2.26, 1.02, Civic.mix(Palette.WOOD, Palette.CREAM, .55))
		var notes := [[-.85, .22, cream], [-.3, .28, powder_light], [.3, .2, cream], [.86, .24, Civic.mix(Palette.SUN, Palette.CREAM, .55)], [-.6, -.26, Civic.mix(Palette.CORAL, Palette.CREAM, .55)], [.05, -.24, cream], [.65, -.28, powder_light]]
		for note in notes:
			k.face(Vector3(note[0], note[1], .072), .34, .38, note[2])
			k.round_face(Vector3(note[0], note[1] + .15, .078), .026, Civic.mix(Palette.CORAL, Palette.OUTLINE, .1), 6)
		for pair in [[0, 5], [5, 2], [1, 5], [5, 6]]:
			var a := Vector3(notes[pair[0]][0], notes[pair[0]][1] + .15, .085)
			var b := Vector3(notes[pair[1]][0], notes[pair[1]][1] + .15, .085)
			var up := Vector3(a.y - b.y, b.x - a.x, 0).normalized() * .006
			k.quad([a - up, b - up, b + up, a + up], Vector3(0, 0, 1), Civic.mix(Palette.CORAL, Palette.OUTLINE, .1)))
	k.dress(k.find("Cell bench"), func() -> void:
		k.wall(Vector3(-157.7, .0, 77.6))
		k.soft(Vector3(0, .35, 0), Vector3(2.3, .1, .65), wood_light, .7)
		for x in [-.95, .95]:
			k.soft(Vector3(x, .15, 0), Vector3(.14, .3, .52), wood_deep, .5))
	k.dress(k.find("Interview table surface"), func() -> void:
		k.wall(Vector3(-157.425, .755, 86.51))
		k.soft(Vector3.ZERO, Vector3(.94, .1, 1.7), wood_light, .8))
	k.dress(k.find("Officer workstation surface"), func() -> void:
		k.wall(Vector3(-149.095, .755, 86.8))
		k.soft(Vector3.ZERO, Vector3(.94, .1, 2.1), wood_light, .8))
	for n in 5:
		var bar: Node3D = k.find("Cell bars" + ("" if n == 0 else str(n + 1)))
		var at: Vector3 = k.to_town(bar).origin
		k.dress(bar, func() -> void:
			k.wall(Vector3(at.x, 0, at.z))
			k.turn(Vector3.ZERO, [Vector2(.037, 0), Vector2(.037, 3.0)], navy, 6))

func _lamps_and_plants() -> void:
	k.piece("Enamel lamps", func() -> void:
		for at in [[-151.0, 86.8], [-149.0, 80.0], [-143.5, 80.0], [-143.1, 72.4], [-147.5, 73.5]]:
			k.shade(Vector3(at[0], 5.72, at[1]), 1.6, navy_light, brass, .7))
	for suffix in ["", "2"]:
		k.dress(k.find("Police Station interior lamp" + suffix), func() -> void:
			k.wall(Vector3(-146.5, 4.83, 77.0 if suffix == "" else 83.0))
			k.turn(Vector3(0, -.06, 0), [Vector2(0, 0), Vector2(.26, .02), Vector2(.31, .12)], Civic.mix(Palette.SUN, Palette.RIM, .75), 10))
	k.piece("Plants", func() -> void:
		for p in [[-139.55, 70.54, 1.15], [-142.5, 70.54, 1.15], [-149.05, 89.46, 1.15], [-139.57, 84.05, 1.1]]:
			k.plant(Vector3(p[0], FLOOR, p[1]), p[2], cream, navy_light))
	k.piece("Notice pins", func() -> void:
		for p in [[-139.65, 3.07], [-141.0, 3.12], [-141.55, 3.02], [-141.9, 3.12], [-140.55, 2.52], [-141.2, 2.47], [-141.75, 2.52]]:
			k.wall(Vector3(p[0], p[1], 70.3))
			k.round_face(Vector3(0, 0, .012), .028, Civic.mix(Palette.CORAL, Palette.OUTLINE, .1), 6))
