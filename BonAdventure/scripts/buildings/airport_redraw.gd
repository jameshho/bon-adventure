extends RefCounted
## The airport terminal and the control tower cabin redrawn inside (23 Dec 2026,
## docs/evidence/civic-redraw-20261223). Terminal: one quiet stone floor for the checkers and the grey and
## sand-coloured patches, panelled lower walls, wooden desks with rounded tops, a low soft baggage belt,
## leafy plants, a picture on the bare washroom wall. Tower: a plank floor, powder-blue sill walls and wooden desks for the red ones.
## Step `airport_redraw` of airport.gd; tools: civic_kit.gd. Boards, signs, seats, the radar and the games' things are untouched.
const Civic := preload("res://scripts/buildings/civic_kit.gd")
const Palette := preload("res://scripts/core/game_palette.gd")
const FLOOR := .08
const CABIN := 22.08

var k
var wood := Civic.mix(Palette.WOOD, Palette.CREAM, .2)
var wood_light := Civic.mix(Palette.WOOD, Palette.CREAM, .45)
var wood_deep := Civic.mix(Palette.WOOD, Palette.BROWN, .3)
var cream := Civic.mix(Palette.TRIM, Palette.WALL_CREAM, .3)
var blue := Civic.mix(Palette.COBALT, Palette.INK_SOFT, .3)
var powder := Civic.mix(Palette.accent("sky", 0), Palette.accent("teal", 1), .25)
var powder_light := Civic.mix(Palette.accent("sky", 0), Palette.STONE, .3)
var navy := Civic.mix(Palette.COBALT_DEEP, Palette.INK, .35)
var coral := Civic.mix(Palette.CORAL, Palette.CREAM, .15)
const PLANTS := [[-79.7, 238.6], [-101.2, 237.2], [-90.8, 237.2], [-101.0, 246.4], [-91.1, 243.4], [-79.7, 246.6], [-89.9, 253.3]]

func build(town: Node3D, game) -> void:
	k = Civic.new(town, game, ["Airport"], "Airport redraw")
	_clear()
	_shell()
	_desks()
	_carousel()
	_plants()
	_cabin()
	k.done()

func _clear() -> void:
	var out := [
		[-113.1, .05, 235.9, -78.9, .101, 254.1, ["ffffff", "dff3f4", "e8d2a8", "f2e6cf", "d8d3c7"]],
		[-113.1, .05, 235.9, -78.9, .3, 254.1, ["8f5e33"]],
		[-113.1, 5.3, 235.9, -78.9, 5.9, 254.1, ["2a6aa8"]],
		[-111.3, .3, 251.1, -102.2, 1.3, 252.2, ["2a6aa8", "f6e7cc"]], [-84.6, .3, 251.6, -82.1, 1.3, 252.7, ["2a6aa8", "f6e7cc"]],
		[-105.4, 1.0, 236.7, -103.4, 1.2, 237.7, ["f6e7cc"]], [-112.8, 1.05, 241.9, -111.5, 1.2, 246.1, ["f6e7cc"]],
		[-99.8, .5, 238.1, -98.8, 1.0, 240.7, ["f2e6cf", "2a6aa8"]],
		[-88.8, .05, 238.2, -81.2, .7, 241.0, ["5b6670", "2d2f3a", "8c949c"]],
		[-76.4, CABIN - .02, 243.6, -65.6, CABIN + .04, 254.4, ["33454d"]],
	]
	var soft := []
	for p in PLANTS:
		out.append([p[0] - .4, .05, p[1] - .4, p[0] + .4, .75, p[1] + .4, ["f2e6cf", "efe6d6", "2a6aa8"]])
		soft.append([p[0] - .45, .4, p[1] - .45, p[0] + .45, 1.5, p[1] + .45])
	k.cut(out)
	k.bare_in(soft)
	k.paint([
		[[-76.7, CABIN - .1, 243.2, -65.2, 23.1, 254.8], {"2a6aa8": Color(powder)}],
		[[-103.0, .05, 248.0, -90.0, 1.1, 251.5], {"aab2bb": Palette.STONE.lerp(Color(powder), .5)}],
	])

func _shell() -> void:
	var tile := Palette.SANDY_PAVING.lerp(Palette.TRIM, .35)
	k.tiles("Terminal floor", [[-112.85, 236.15, -79.15, 253.85]], FLOOR + .004, 1.2, tile, Palette.STONE.lerp(tile, .4), Color(powder).lerp(Palette.STONE, .3), "corners", Vector2(-97.0, 241.3))
	k.piece("Panelled lower walls", func() -> void:
		for run in [[Vector3(-100.75, FLOOR, 236.15), Vector2(0, 1), 5.9], [Vector3(-86.7, FLOOR, 236.15), Vector2(0, 1), 15.0], [Vector3(-100.2, FLOOR, 253.85), Vector2(0, -1), 25.2], [Vector3(-82.75, FLOOR, 253.85), Vector2(0, -1), 7.1],
				[Vector3(-112.87, FLOOR, 247.3), Vector2(1, 0), 13.0], [Vector3(-79.13, FLOOR, 239.55), Vector2(-1, 0), 6.7], [Vector3(-79.13, FLOOR, 249.95), Vector2(-1, 0), 7.7],
				[Vector3(-85.0, FLOOR, 244.47), Vector2(-1, 0), 2.8], [Vector3(-82.08, FLOOR, 243.04), Vector2(0, -1), 2.3], [Vector3(-82.1, FLOOR, 245.91), Vector2(0, 1), 5.7]]:
			k.wall(run[0], run[1])
			k.panels(-run[2] * .5, run[2] * .5, 1.05, powder, powder_light, wood, 1.7))
	k.piece("Wall moulding", func() -> void:
		k.moulding([[Vector3(-96, 5.5, 236.15), Vector2(0, 1), 33.7], [Vector3(-96, 5.5, 253.85), Vector2(0, -1), 33.7], [Vector3(-112.87, 5.5, 245), Vector2(1, 0), 17.7], [Vector3(-79.13, 5.5, 245), Vector2(-1, 0), 17.7]], cream, powder))
	# An aeroplane over clouds on the bare wall beside the waiting seats.
	k.piece("Aeroplane picture", func() -> void:
		k.wall(Vector3(-85.0, 2.2, 244.47), Vector2(-1, 0))
		k.raised(Vector3.ZERO, 2.1, 1.4, .05, wood)
		k.face(Vector3(0, 0, .054), 1.92, 1.22, Civic.mix(Palette.accent("sky", 1), Palette.CREAM, .35))
		k.round_face(Vector3(.62, .3, .058), .17, Civic.mix(Palette.SUN, Palette.CREAM, .3), 12)
		for c in [[-.62, -.38, .2], [-.36, -.42, .15], [-.84, -.44, .11], [.5, -.4, .17], [.74, -.45, .13]]:
			k.round_face(Vector3(c[0], c[1], .06), c[2], cream, 10)
		var tilt := Transform3D(Basis(Vector3(0, 0, 1), .28), Vector3(-.05, .06, .066))
		for shape in [[[[-.55, -.05], [.4, -.075], [.56, -.02], [.42, .065], [-.5, .06]], cream], [[[-.56, .04], [-.38, .05], [-.52, .3], [-.64, .3]], coral], [[[-.05, .0], [.17, .0], [-.12, -.36], [-.25, -.36]], blue], [[[.0, .06], [.14, .06], [-.02, .24], [-.1, .24]], powder]]:
			k.quad(shape[0].map(func(p): return tilt * Vector3(p[0], p[1], 0)), Vector3(0, 0, 1), shape[1]))

## Desks that are words keep their own mesh; the rest join the room.
func _desks() -> void:
	var fronts := []
	for node in k.parts[0].get_node("Terminal/Interior").get_children():
		var at: Vector3 = k.to_town(node).origin if node is Node3D else Vector3.INF
		if absf(at.z - 251.7) < .06 and absf(at.y - .63) < .03 and node.has_meta("word_key"):
			fronts.append([node, at.x])
	for f in fronts:
		k.dress(f[0], func() -> void:
			k.wall(Vector3(f[1], FLOOR, 251.35), Vector2(0, -1))
			k.desk(-1.0, 1.0, 1.14, .72, wood, blue, wood_light, wood_deep, 2))
	k.count("check-in desks", fronts.size())
	k.dress(k.parts[0].get_node("Terminal/Interior/Gate desk"), func() -> void:
		k.wall(Vector3(-83.4, FLOOR, 252.44), Vector2(0, -1))
		k.desk(-1.1, 1.1, 1.14, .73, wood, blue, wood_light, wood_deep, 2))
	k.dress(k.parts[0].get_node("Terminal/Interior/Shop counter"), func() -> void:
		k.wall(Vector3(-104.4, FLOOR, 237.53))
		k.desk(-.8, .8, 1.04, .68, wood, coral, wood_light, wood_deep, 2))
	k.dress(k.parts[0].get_node("Terminal/Interior/Cafe counter"), func() -> void:
		k.wall(Vector3(-111.69, FLOOR, 244.0), Vector2(1, 0))
		k.desk(-1.9, 1.9, 1.08, .98, wood, coral, wood_light, wood_deep, 4))
	k.bare(k.parts[0].get_node("Terminal/Interior/Information desk"))
	k.piece("Information desk", func() -> void:
		k.wall(Vector3(-98.97, FLOOR, 239.4), Vector2(1, 0))
		k.desk(-1.1, 1.1, .91, .68, wood, blue, wood_light, wood_deep, 2))
	k.bare(k.parts[0].get_node("Terminal/Interior/Display table"))
	k.piece("Display table", func() -> void:
		k.wall(Vector3(-108.2, FLOOR, 238.7))
		k.soft(Vector3(0, .755, 0), Vector3(2.4, .09, 1.2), wood_light, .7)
		k.plain(Vector3(0, .64, 0), Vector3(2.2, .14, 1.0), wood)
		k.plain(Vector3(0, .2, 0), Vector3(2.1, .06, .9), wood_light)
		for x in [-1.05, 1.05]:
			for z in [-.45, .45]:
				k.plain(Vector3(x, .34, z), Vector3(.1, .68, .1), wood_deep))
	for title in ["Bin table", "Belt end"]:
		k.recolour(k.parts[0].get_node("Terminal/Interior/" + title), {"aab3bb": Palette.STONE.lerp(Color(powder), .5)})
	k.recolour(k.parts[0].get_node("Terminal/Interior/X-ray machine"), {"c9d1d6": Color(cream)})
	for x in [247.4, 248.6]:
		for node in k.parts[0].get_node("Terminal/Interior").get_children():
			if node is Node3D and k.to_town(node).origin.distance_to(Vector3(-112.52, .88, x)) < .06:
				k.bare(node)
				k.piece("Kiosk", func() -> void:
					k.wall(Vector3(-112.29, FLOOR, x), Vector2(1, 0))
					k.plain(Vector3(0, .05, -.24), Vector3(.7, .1, .48), navy)
					k.plain(Vector3(0, .84, -.25), Vector3(.66, 1.5, .46), cream)
					k.raised(Vector3(0, .45, -.02), .5, .5, .035, blue))

## Rounded belt: a wooden skirt, a pale rim, the dark belt and a planted-looking island in the middle.
func _carousel() -> void:
	k.dress(k.parts[0].get_node("Terminal/Interior/Carousel belt"), func() -> void:
		k.wall(Vector3(-85.0, FLOOR, 239.6))
		var line := func(half: float, radius: float) -> Array:
			var points := []
			for end in [1.0, -1.0]:
				for i in 9:
					var a: float = -PI / 2 + PI * i / 8.0 if end > 0 else PI / 2 + PI * i / 8.0
					points.append(Vector2(end * half + cos(a) * radius, sin(a) * radius))
			return points
		var rings := [[1.24, .0, blue], [1.24, .24, blue], [1.27, .26, cream], [1.27, .36, cream], [1.17, .37, cream], [.52, .37, navy], [.5, .56, cream], [.42, .62, cream]]
		for r in rings.size() - 1:
			var low: Array = line.call(2.4, rings[r][0])
			var high: Array = line.call(2.4, rings[r + 1][0])
			var tint: String = rings[r + 1][2]
			for i in low.size():
				var j := (i + 1) % low.size()
				var a := Vector3(low[i].x, rings[r][1], low[i].y)
				var b := Vector3(low[j].x, rings[r][1], low[j].y)
				var c := Vector3(high[j].x, rings[r + 1][1], high[j].y)
				var d := Vector3(high[i].x, rings[r + 1][1], high[i].y)
				var mid: Vector3 = (a + b) * .5
				var out := Vector3(mid.x - clampf(mid.x, -2.4, 2.4), 0, mid.z).normalized()
				var rise := Vector2(rings[r + 1][1] - rings[r][1], rings[r][0] - rings[r + 1][0])
				k.quad([a, b, c, d], (out * rise.x + Vector3.UP * rise.y).normalized(), tint)
		k.quad(line.call(2.4, .42).map(func(p): return Vector3(p.x, .62, p.y)), Vector3.UP, wood_light)
		for i in 13:   # joints of the belt's plates
			for side in [-1.0, 1.0]:
				k.face_up(Vector3(-2.4 + i * .4, .374, side * .85), .02, .62, Civic.mix(Color(navy), Palette.STONE, .3)))

func _plants() -> void:
	k.piece("Plants", func() -> void:
		for p in PLANTS:
			k.plant(Vector3(p[0], FLOOR, p[1]), 1.35, cream, wood_deep))

func _cabin() -> void:
	k.tiles("Cabin floor", [[-76.35, 243.65, -74.9, 254.35], [-74.9, 243.65, -73.6, 247.85], [-74.9, 249.15, -73.6, 254.35], [-73.6, 243.65, -70.3, 254.35], [-70.3, 243.65, -67.1, 249.65], [-70.3, 252.9, -67.1, 254.35], [-67.1, 243.65, -65.65, 254.35]],
			CABIN + .022, .6, Palette.WOOD.lerp(Palette.CREAM, .42), Palette.WOOD.lerp(Palette.CREAM, .12), null, "boards_x")
	# Never drawn from the hall 22 m below or from the street.
	(k.parts[0].get_node("Airport redraw/Cabin floor") as MeshInstance3D).visibility_range_end = 18.0
	for desk in [["South desk", Vector3(-71.0, CABIN, 244.53), Vector2(0, 1), 8.8, .95, 6], ["East desk", Vector3(-66.4, CABIN, 246.45), Vector2(-1, 0), 3.6, .8, 3], ["North desk", Vector3(-73.6, CABIN, 253.7), Vector2(0, -1), 3.8, .8, 3]]:
		k.dress(k.parts[0].get_node("ControlTower/Interior/" + desk[0]), func() -> void:
			k.wall(desk[1], desk[2])
			k.desk(-desk[3] * .5, desk[3] * .5, .84, desk[4], wood, blue, cream, wood_deep, desk[5], .05))
