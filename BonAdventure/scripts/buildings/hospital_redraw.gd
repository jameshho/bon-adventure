extends RefCounted
## The hospital's three floors redrawn inside (23 Dec 2026, docs/evidence/civic-redraw-20261223): paler
## walls over a lower wall in each room's own colour with a wooden handrail (also along the corridors),
## quiet stone floors and plain ceilings (shaders/hospital_floor.gdshader), a panelled reception desk,
## medicine cabinets and drawer units where grey boxes stood, leafy plants for the green balls.
## Step `hospital_redraw` of hospital.gd; tools: civic_kit.gd. Beds, machines, signs and seats are untouched.
const Civic := preload("res://scripts/buildings/civic_kit.gd")
const Palette := preload("res://scripts/core/game_palette.gd")
const STOREY := 5.6
## Per storey: [wall colour now, the room's sign colour] for the rooms at x 56-63 / 67-74, z 221-229 / 245-253.
const ROOMS := [
	[["cde7c6", "88c579"], ["fae4bb", "f3bf5d"], ["bcdcee", "61acd6"], ["f1bebc", "dd6461"]],
	[["c0d4ef", "5a8fd6"], ["fadacd", "f29e7b"], ["b6e2de", "3fb2a8"], ["d9ceee", "9b7ed0"]],
	[["eacee5", "cd8ac1"], ["ccc8ee", "877dd6"], ["fbdcc0", "f5ab6a"], ["bde4d2", "63be94"]],
]
const BANDS := ["2a9d8f", "3d7ec1", "e38b3c"]

var k
var wood := Civic.mix(Palette.WOOD, Palette.CREAM, .2)
var wood_light := Civic.mix(Palette.WOOD, Palette.CREAM, .45)
var wood_deep := Civic.mix(Palette.WOOD, Palette.BROWN, .3)
var cream := Civic.mix(Palette.TRIM, Palette.WALL_CREAM, .3)

func build(town: Node3D, game) -> void:
	k = Civic.new(town, game, ["Buildings/Hospital", "RelocatedSites/Hospital"], "Hospital redraw")
	_clear()
	_lower_walls()
	_reception()
	_cabinets()
	_plants()
	_small_things()
	k.done()

static func hue(room: Array, t: float) -> String:
	return Color(room[0]).lerp(Color(room[1]), t).to_html(false)

func _clear() -> void:
	var out := [
		[69.9, STOREY - .1, 243.8, 71.3, STOREY + .25, 245.2, ["7eb8b0", "cfe3e0"]],
		[68.5, -.1, 226.0, 72.4, 1.1, 228.1, ["c4946a", "f4efe4", "e38b3c", "f2b84b", "5a4632", "53402f"]],
	]
	var rules := {}
	for n in 3:
		var y := n * STOREY
		out.append([56.0, y - .1, 221.0, 81.2, y + 1.8, 253.2, ["7e9c76", "c7b291", "dfe6e8", "cbb694", "9dbbb8"]])
		out.append([63.0, y + .9, 221.0, 67.0, y + 1.2, 253.2, [BANDS[n]]])
		for room in ROOMS[n]:
			rules[room[0]] = Color(room[0]).lerp(Color(cream), .55)
	k.cut(out)
	k.paint([[[55.9, -.5, 220.9, 81.2, 17.0, 253.2], rules], [[66.9, -.1, 237.8, 81.0, 5.5, 245.4], {"abd8bd": Color("abd8bd").lerp(Color(cream), .35)}]])

## A flat lower wall and a wooden rail, from x0 to x1 in the wall frame.
func _dado(long: float, field: String) -> void:
	k.face(Vector3(0, .6, .012), long, 1.2, field)
	k.strip(Vector3(0, 1.16, .05), Vector3(long, .11, .1), wood)
	if long < 2.5:   # beside a doorway its end shows
		for x in [-long * .5, long * .5]:
			k.quad([Vector3(x, 1.105, 0), Vector3(x, 1.105, .1), Vector3(x, 1.215, .06), Vector3(x, 1.215, 0)], Vector3(signf(x), 0, 0), wood)

func _lower_walls() -> void:
	for n in 3:
		var y := n * STOREY
		k.piece("Lower walls %d" % (n + 1), func() -> void:
			for r in 4:
				var left := r % 2 == 0
				var front := r < 2
				var tint: String = hue(ROOMS[n][r], .3)
				var x0 := 56.11 if left else 67.09
				var x1 := 62.91 if left else 73.89
				var z0 := 221.11 if front else 245.49
				var z1 := 228.61 if front else 252.99
				var back := x0 if left else x1
				var door := x1 if left else x0
				var inward := Vector2(1, 0) if left else Vector2(-1, 0)
				for run in [[Vector3(back, y, (z0 + z1) * .5), inward, z1 - z0], [Vector3((x0 + x1) * .5, y, z0), Vector2(0, 1), x1 - x0], [Vector3((x0 + x1) * .5, y, z1), Vector2(0, -1), x1 - x0],
						[Vector3(door, y, z0 + 1.045), -inward, 2.09], [Vector3(door, y, z1 - 1.045), -inward, 2.09]]:
					k.wall(run[0], run[1])
					_dado(run[2], tint)
			var hall := Color(BANDS[n]).lerp(Color(cream), .62).to_html(false)
			for side in [[63.07, Vector2(1, 0)], [66.93, Vector2(-1, 0)]]:
				for z in [222.1, 227.6, 246.5, 252.0]:
					k.wall(Vector3(side[0], y, z), side[1])
					_dado(2.2, hall)
			for run in [[Vector3(59.55, y, 228.77), Vector2(0, 1), 6.9], [Vector3(59.55, y, 245.33), Vector2(0, -1), 6.9], [Vector3(56.11, y, 240.55), Vector2(1, 0), 9.5], [Vector3(56.11, y, 229.68), Vector2(1, 0), 1.8]]:
				k.wall(run[0], run[1])
				_dado(run[2], hall)
			if n > 0:
				k.wall(Vector3(73.95, y, 245.12 if n == 0 else 245.09), Vector2(0, -1))
				_dado(13.7, hall)
				k.wall(Vector3(80.89, y, 238.2), Vector2(-1, 0))
				_dado(13.7, hall))

## Faces the door side (-z): three amber panels, a thick pale top, a lower wing for the chair side.
func _reception() -> void:
	var amber := Civic.mix(Color("f3bf5d"), Palette.CREAM, .25)
	k.piece("Reception desk", func() -> void:
		k.wall(Vector3(70.5, 0, 226.12), Vector2(0, -1))
		k.desk(-1.8, 1.8, .99, .32, wood, amber, cream, wood_deep, 4)
		k.plain(Vector3(0, .7, -.65), Vector3(3.3, .06, .7), wood_light)
		k.wall(Vector3(68.56, 0, 227.3), Vector2(-1, 0))
		k.desk(-.68, .68, .76, .66, wood, amber, cream, wood_deep, 2, .03))

func _cabinets() -> void:
	# [x0, x1, z0, z1, storey, room]: tall cabinets for the grey boxes, bedside drawers for the tan ones.
	var tall := [[57.1, 58.3, 251.0, 252.5, 0, 2], [71.7, 72.9, 246.0, 247.5, 0, 3], [57.1, 58.3, 226.6, 228.1, 1, 0], [57.1, 58.3, 251.0, 252.5, 1, 2], [71.7, 72.9, 221.6, 223.1, 1, 1], [71.7, 72.9, 246.0, 247.5, 1, 3]]
	var low := [[57.25, 58.15, 248.5, 249.2, 0, 2], [71.85, 72.75, 249.3, 250.0, 0, 3], [57.25, 58.15, 224.1, 224.8, 1, 0], [57.25, 58.15, 248.5, 249.2, 1, 2], [71.85, 72.75, 224.9, 225.6, 1, 1], [71.85, 72.75, 249.3, 250.0, 1, 3]]
	k.piece("Medicine cabinets", func() -> void:
		for c in tall:
			var room: Array = ROOMS[c[4]][c[5]]
			var right: bool = c[5] % 2 == 1
			k.wall(Vector3(c[0] if right else c[1], c[4] * STOREY, (c[2] + c[3]) * .5), Vector2(-1, 0) if right else Vector2(1, 0))
			k.case(Vector3(0, .06, -.6), Vector3(1.4, .12, 1.08), wood_deep)
			k.case(Vector3(0, .88, -.6), Vector3(1.5, 1.54, 1.2), cream)
			k.plain(Vector3(0, 1.67, -.59), Vector3(1.54, .07, 1.24), wood)
			for side in [-1.0, 1.0]:
				k.face(Vector3(side * .365, 1.2, .02), .67, .76, hue(room, .15))
				k.face(Vector3(side * .365, .46, .02), .67, .6, hue(room, .45))
				k.face(Vector3(side * .09, 1.08, .034), .04, .16, wood_deep)
				k.face(Vector3(side * .09, .58, .034), .04, .16, wood_deep)
			k.face(Vector3(.365, 1.3, .034), .26, .08, Civic.mix(Palette.CORAL, Palette.OUTLINE, .1))
			k.face(Vector3(.365, 1.3, .035), .08, .26, Civic.mix(Palette.CORAL, Palette.OUTLINE, .1))
		for c in low:
			var room: Array = ROOMS[c[4]][c[5]]
			var right: bool = c[5] % 2 == 1
			k.wall(Vector3(c[0] if right else c[1], c[4] * STOREY, (c[2] + c[3]) * .5), Vector2(-1, 0) if right else Vector2(1, 0))
			k.case(Vector3(0, .54, -.45), Vector3(.66, 1.0, .86), wood_light)
			k.plain(Vector3(0, 1.07, -.45), Vector3(.7, .06, .92), wood)
			for y in [.26, .56, .86]:
				k.face(Vector3(0, y, .008), .58, .26, hue(room, .3))
				k.face(Vector3(0, y + .04, .013), .18, .04, wood_deep))
	k.piece("Side counters", func() -> void:
		k.wall(Vector3(62.1, 2 * STOREY, 251.8), Vector2(0, -1))
		_counter(.9, .9, .7, hue(ROOMS[2][2], .3))
		k.wall(Vector3(68.35, 2 * STOREY, 227.65), Vector2(1, 0))
		_counter(1.5, .9, .9, hue(ROOMS[2][1], .3))
		k.wall(Vector3(69.0, 2 * STOREY, 223.05), Vector2(1, 0))
		_counter(1.0, 1.0, 1.0, hue(ROOMS[2][1], .3))
		k.wall(Vector3(70.5, 2 * STOREY, 250.45), Vector2(0, -1))
		_counter(4.5, 1.3, 1.2, hue(ROOMS[2][3], .3)))
	for path in ["Floor1/Room2", "Floor1/Room3", "Floor2/Room1", "Floor2/Room2", "Floor2/Room3", "Floor2/Room4"]:
		var stand: Node3D = k.parts[0].get_node(path + "/MonitorStand")
		var at: Vector3 = k.to_town(stand).origin
		var n := 0 if path.begins_with("Floor1") else 1
		var room: Array = ROOMS[n][{"Room1": 1, "Room2": 3, "Room3": 2, "Room4": 0}[path.right(5)]]
		k.dress(stand, func() -> void:
			k.wall(Vector3(at.x, n * STOREY, at.z))
			k.case(Vector3(0, .5, 0), Vector3(.76, .84, .64), cream)
			k.plain(Vector3(0, .965, 0), Vector3(.8, .07, .7), wood)
			for x in [-.3, .3]:
				k.plain(Vector3(x, .04, 0), Vector3(.1, .08, .6), Palette.INK.to_html(false))
			for face in [Vector2(0, 1), Vector2(0, -1)]:
				k.wall(Vector3(at.x, n * STOREY, at.z), face)
				for y in [.29, .7]:
					k.face(Vector3(0, y, .34), .66, .34, hue(room, .3))
					k.face(Vector3(0, y + .06, .348), .2, .04, wood_deep))

func _counter(long: float, high: float, deep: float, tint: String) -> void:
	k.case(Vector3(0, high * .5 - .02, -deep * .5), Vector3(long - .04, high - .08, deep - .04), cream)
	k.plain(Vector3(0, high - .035, -deep * .5), Vector3(long, .07, deep), wood)
	var n := maxi(2, roundi(long / .9))
	for i in n:
		var x := (i + .5) * (long - .1) / n - (long - .1) * .5
		k.face(Vector3(x, high * .46, .008), (long - .1) / n - .06, high - .3, tint)
		k.face(Vector3(x, high * .72, .013), .16, .04, wood_deep)

## The trolley's four wheels and the scale beside the skeleton: a tenth of the old triangles.
func _small_things() -> void:
	for n in range(5, 9):
		var wheel: Node3D = k.parts[1].get_node("Caster%d" % n)
		var at: Vector3 = k.to_town(wheel).origin
		k.dress(wheel, func() -> void:
			k.wall(at)
			k.turn(Vector3(-.05, 0, 0), [Vector2(0, 0), Vector2(.09, 0), Vector2(.09, .1), Vector2(0, .1)], Palette.INK.to_html(false), 10, Vector3(0, 0, -PI / 2)))
	k.piece("Scale", func() -> void:
		k.wall(Vector3(70.6, STOREY, 244.5))
		k.turn(Vector3.ZERO, [Vector2(.59, .0), Vector2(.59, .15), Vector2(.55, .19)], cream, 16)
		k.round_face(Vector3(0, .19, 0), .55, "7eb8b0", 16, Vector3.UP))

func _plants() -> void:
	var pot := Civic.mix(Palette.STONE, Palette.TRIM, .7)
	# Word objects keep their node; their old foliage was merged and is cut above.
	for path in ["Floor1/Pharmacy", "Floor1", "Floor1/Room1", "Floor1/Room4", "Floor2", "Floor3", "Floor3/Room3", "Floor3/Room4"]:
		var node: Node3D = k.parts[0].get_node(path + "/Planter")
		var at: Vector3 = k.to_town(node).origin
		at.y = floorf(at.y / STOREY) * STOREY
		k.dress(node, func() -> void: k.plant(at, 1.55, pot, wood_deep, 5))
	k.piece("Plants", func() -> void:
		for p in [[56.7, 0, 238.4], [62.45, 0, 227.05], [67.9, 0, 228.15], [56.7, 1, 238.4], [73.3, 1, 238.4], [80.3, 1, 238.2], [56.7, 2, 238.4], [73.3, 2, 238.4], [79.5, 2, 243.2]]:
			k.plant(Vector3(p[0], p[1] * STOREY, p[2]), 1.55, pot, wood_deep, 5))
