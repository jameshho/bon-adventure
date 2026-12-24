extends "res://scripts/buildings/eat_rooms.gd"
## The café and bakery redrawn (23 Dec 2026, docs/evidence/eat-20261223): cream and rose with
## sea-green cupboards on a quiet wooden floor instead of pink stripes on an orange checkerboard.
## One step of bakery.gd (`soft_cafe`). Focal point: the rounded rose counter with its cakes, and
## behind it the sea-green coffee machine under brass-hung lamps.
## Inside x 126.09..147.91, z 159.09..172.91, ceiling 4.57; the street door is at x 126, the counter
## runs along z at x 142.4..143.6.
var rose := hexm(Palette.accent("coral", 1), Palette.WALL_CREAM, .34)
var rose_deep := hexm(Palette.accent("coral", 1), Palette.WOOD, .28)
var rose_pale := hexm(Palette.accent("coral", 1), Palette.WALL_CREAM, .68)
const FACE_IN := Vector2(1, 0)

func build(the_town: Node3D, game) -> void:
	var shop: Node3D = the_town.get_node("Buildings/BakeryCafe")
	var site: Node3D = the_town.get_node("RelocatedSites/Bakery")
	open(the_town, game, shop, shop, "Soft cafe", zone(126.09, 147.91, .03, 4.57, 159.09, 172.91), [shop, site, the_town.get_node("Map facades/BAKERY _ CAFE")])
	_clear_old(game)
	board_floor("Cafe floor", 126.05, 147.95, 159.05, 172.95, .034, .46, hexc(Palette.WOOD, Palette.WALL_CREAM, .56), hexc(Palette.WOOD, Palette.WALL_CREAM, .68), hexc(Palette.WOOD, Palette.WALL_CREAM, .34))
	_walls()
	_counter(game)
	_back_run(game)
	_workbench()
	_seats()
	_front()
	close()

static func hexc(a: Color, b: Color, t: float) -> Color:
	return a.lerp(b, t)

## As the kitchen's cupboard front, with a simpler knob: fourteen of them stand in view here.
func door(x: float, y0: float, w: float, h: float, z: float, knob := 1.0) -> void:
	soft(Vector3(x, y0 + h * .5, z), Vector3(w - .035, h - .03, .05), sea, S, .7)
	soft(Vector3(x, y0 + h * .5, z + .02), Vector3(w - .2, h - .2, .04), sea_light, S, .8)
	disc(Vector3(x + knob * (w * .5 - .068), y0 + h * .74, z + .045), Vector3(.06, .04, .06), brass, 7, .8, Vector3(PI / 2, 0, 0))

## A word object made of several boxes becomes one mesh.
func _one(node: Node3D, mesh: Mesh) -> void:
	node.scene_file_path = ""             # its own nodes now, or the bake saves the prefab's old meshes
	for part in node.find_children("*", "", true, false):
		part.owner = town
	dress(node, mesh)
	for view in node.find_children("*", "MeshInstance3D", false, false):
		if view.mesh == mesh:
			view.set_surface_override_material(0, null)
		else:
			view.mesh = null

func _clear_old(game) -> void:
	var all := zone(126.0, 148.0, -.02, 4.7, 159.0, 173.0)
	cut([
		[["-"], [zone(125.9, 148.1, -.05, .06, 158.9, 173.1)]],
		[["e07a96"], [zone(126, 148, .0, .2, 159, 159.3), zone(126, 148, .0, .2, 172.7, 173), zone(147.7, 148, 0, .2, 159, 173), zone(126, 126.3, 0, .2, 159, 173), zone(126, 148, 1.05, 1.3, 159, 159.3), zone(126, 148, 1.05, 1.3, 172.7, 173), zone(147.7, 148, 1.05, 1.3, 159, 173), zone(126, 126.3, 1.05, 1.3, 159, 173), zone(142.3, 142.6, 0, .2, 164, 173)]],
		[["f9c6cf"], [zone(126, 148, 0, 1.2, 159, 159.13), zone(126, 148, 0, 1.2, 172.87, 173), zone(147.87, 148, 0, 1.2, 159, 173), zone(126, 126.14, 0, 1.2, 159, 173), zone(142.3, 142.5, .1, .9, 164, 173)]],
		[["f99aa2"], [zone(126, 148, 4.1, 4.7, 159, 173)]],
		[["fbf5ea"], [zone(142.2, 143.8, .8, .925, 164, 173), zone(147, 148, .85, 1.1, 164, 173), zone(143.6, 146.8, .85, 1.1, 159, 159.9)]],
		[["a9a6a2"], [zone(147, 148, 0, 1, 164, 173), zone(143.5, 147, 0, 1, 159, 160)]],
		[["d9a560"], [zone(147.0, 147.2, .1, .9, 164, 173), zone(143.6, 146.8, .1, .9, 159.6, 159.8), zone(127, 134, .85, 1, 172, 173)]],
		[["f2e6cf", "f9c6cf", "9c6b33"], [zone(127, 134, 0, .95, 172, 173)]],
		[["e07a96", "ffe2b0", "33454d"], [zone(142.6, 143.4, 2.9, 4.7, 165, 172)]],
		[["9c6b33", "fbf5ea", "f2d08b", "f99aa2", "7a4a22"], [zone(135, 140.4, 1.9, 2.95, 159, 159.3)]],
		[["fbf5ea"], [zone(126.3, 127.2, 0, .75, 159.2, 172.8)]],
	])
	repaint({
		"33454d": wood, "9c6b33": worktop, "d9a560": worktop, "b97e4a": worktop, "8d8f94": sea, "c9b79c": brass,
		"e07a96": rose, "f9c6cf": rose_pale, "f99aa2": rose, "f6e7cc": cream, "c49a83": hexm(Palette.WOOD_DARK, Palette.WOOD, .5),
		"b8463a": rose_deep, "6b2a0f": sea,
	}, zone(126.0, 148.0, -.02, 4.6, 159.05, 172.95))
	bare_in(all, ["52b046", "5aa83a"])
	bare_in(zone(147, 147.2, 0, 1, 171.8, 173), ["d9a560"])
	bare_in(zone(135, 136.2, 2, 3, 159, 159.3), ["9c6b34", "fbf5ea"])
	for node in words("refrigerator", bounds):
		for view in node.find_children("*", "MeshInstance3D", false, false):
			view.material_override = game.material_for(Color(sea))

func _walls() -> void:
	var runs := [
		[Vector2(126.09, 159.09), Vector2(143.6, 159.09), Vector2(0, 1)],
		[Vector2(127.2, 172.91), Vector2(142.3, 172.91), Vector2(0, -1)],
		[Vector2(126.09, 159.1), Vector2(126.09, 164.1), FACE_IN],
		[Vector2(126.09, 167.9), Vector2(126.09, 172.9), FACE_IN],
		[Vector2(147.91, 159.1), Vector2(147.91, 164.5), Vector2(-1, 0)],
	]
	piece("Cafe wall boards", func() -> void:
		for run in runs:
			boards(run[0], run[1], run[2], .03, 1.16, rose_pale, worktop, .85)
		# A plain cream moulding under the ceiling.
		for z in [159.15, 172.85]:
			wall(Vector3(137, 4.46, z))
			soft(Vector3.ZERO, Vector3(21.8, .18, .13), cream, S, .7)
		for x in [126.15, 147.85]:
			wall(Vector3(x, 4.46, 166))
			soft(Vector3.ZERO, Vector3(.13, .18, 13.8), cream, S, .7))
	piece("Cafe door casing", func() -> void:
		wall(Vector3(126.09, .03, 166), FACE_IN)
		for x in [-1.92, 1.92]:
			soft(Vector3(x, 1.7, .05), Vector3(.24, 3.4, .14), worktop, S, .5)
		puff(Vector3(0, 3.46, .06), Vector3(4.24, .24, .18), worktop, S, .5))
	piece("Cafe pictures", func() -> void:
		var up := Vector3(PI / 2, 0, 0)
		var bake := hexm(Palette.WOOD, Palette.SUN, .42)
		for p in [[135.6, sea_light], [139.9, rose_pale]]:
			wall(Vector3(p[0], 2.45, 159.09))
			puff(Vector3(0, 0, .03), Vector3(1.14, 1.32, .1), worktop, S, .7)
			puff(Vector3(0, 0, .055), Vector3(.98, 1.16, .07), p[1], S, .4)
			if p[1] == sea_light:              # a steaming cup
				turn(Vector3(0, -.3, .1), [Vector2(.1, 0), Vector2(.2, .1), Vector2(.25, .32), Vector2(0, .32)], white, 14)
				pipe([Vector3(.22, -.04, .1), Vector3(.35, -.06, .1), Vector3(.33, -.2, .1), Vector3(.18, -.22, .1)], .025, white, 6)
				soft(Vector3(0, -.33, .1), Vector3(.62, .05, .1), white, S, .9)
				for x in [-.1, .06]:
					pipe([Vector3(x, .12, .1), Vector3(x + .05, .2, .1), Vector3(x, .28, .1), Vector3(x + .04, .38, .1)], .014, cream, 4)
			else:                              # a slice of cake
				soft(Vector3(0, -.2, .1), Vector3(.56, .2, .05), bake, S, .3)
				soft(Vector3(0, -.075, .1), Vector3(.56, .05, .055), cream, S, .5)
				soft(Vector3(0, .03, .1), Vector3(.56, .16, .05), bake, S, .3)
				soft(Vector3(0, .15, .1), Vector3(.6, .1, .06), rose, S, .8)
				ball(Vector3(.12, .27, .1), Vector3(.15, .15, .06), rose_deep, 9)
				soft(Vector3(0, -.36, .1), Vector3(.8, .05, .06), white, S, .9)
		# Painted plates between and beside them.
		wall(Vector3(137.75, 2.5, 159.09))
		for p in [[0, .12, .8, cobalt, ""], [-.72, -.28, .52, rose, ""], [.72, -.28, .52, sea, ""]]:
			wall_plate(Vector3(p[0], p[1], 0), p[2], p[3], p[4])
		wall(Vector3(130.2, 2.7, 159.09))
		sea_picture(Vector3.ZERO, 1.9, 1.25, worktop)
		wall(Vector3(137.6, 2.7, 172.91), Vector2(0, -1))
		sea_picture(Vector3.ZERO, 1.9, 1.25, worktop, true))
	piece("Cafe plants", func() -> void:
		wall(Vector3.ZERO)
		for p in [[126.75, 168.6, 1.42], [126.7, 172.3, 1.4], [126.7, 159.7, 1.4]]:
			bush(Vector3(p[0], .03, p[1]), p[2], clay, .6, 5)
		for p in [[135.6, .92, 159.46], [139.9, .92, 159.46], [145.85, 2.1, 159.26], [147.69, 2.46, 171.9]]:
			for k in 4:
				var a := k * TAU / 4
				ball(Vector3(p[0] + cos(a) * .07, p[1] + .06 + (k % 2) * .05, p[2] + sin(a) * .07), Vector3(.17, .19, .17), hexm(Palette.LEAF_DARK, Palette.LEAF, .2 * (k % 3)), 5))
	for node in words("plant", bounds):
		dress(node, drawn("cafe plant", func() -> void:
			frame = Transform3D.IDENTITY
			bush(Vector3(0, -.3, 0), 1.42, clay, .6, 6)))
	piece("Cafe lamps", func() -> void:
		wall(Vector3.ZERO)
		for z in [166.1, 168.7, 171.3]:
			dome_lamp(Vector3(143, 3.0, z), 4.57, .72, rose, brass, 12)
		for p in [[128.6, 162.4], [132.0, 162.4], [129.0, 169.6], [132.4, 169.6], [135.8, 169.6]]:
			dome_lamp(Vector3(p[0], 3.0, p[1]), 4.57, .62, cream, brass, 8))

## Rounded rose counter: cream panels with arched tops, a pale stone slab, a brass foot rail.
func _counter(game) -> void:
	dress(words("counter", bounds)[0], drawn("cafe counter", func() -> void:
		frame = Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(0, -.41, 0))
		plain(Vector3(0, .06, 0), Vector3(8.2, .12, 1.0), stone)
		puff(Vector3(0, .44, -.02), Vector3(8.29, .8, 1.16), rose_deep, S, .3)
		for k in 8:
			var x := -3.61 + k * 1.031
			soft(Vector3(x, .46, .565), Vector3(.98, .7, .06), rose, S, .8)
			_arch(Vector3(x, .17, .6), .36, .22, .24, rose_pale)))
	piece("Cafe counter top", func() -> void:
		wall(Vector3(143.0, .885, 168.74), Vector2(-1, 0))
		soft(Vector3.ZERO, Vector3(8.4, .075, 1.36), white, S, .8)
		pipe([Vector3(-4.05, -.72, .72), Vector3(4.05, -.72, .72)], .03, brass, 7)
		for k in 5:
			pipe([Vector3(-3.8 + k * 1.9, -.72, .72), Vector3(-3.8 + k * 1.9, -.72, .52)], .02, brass, 5))
	# The till, the menu and the bill in the room's colours.
	dress(words("cash register", bounds)[0], drawn("cafe till", func() -> void:
		frame = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0, -.14, 0))
		puff(Vector3(0, .07, 0), Vector3(.5, .14, .42), sea, S, .5)
		soft(Vector3(0, .2, 0), Vector3(.44, .16, .34), sea_light, S, .6, Vector3(-.35, 0, 0))
		soft(Vector3(0, .24, .03), Vector3(.34, .05, .16), cream, S, .7, Vector3(-.35, 0, 0))))
	for name in ["Everyday_Menu", "Everyday_Bill"]:
		var old: Node = room.get_node(name)
		for view in old.find_children("*", "MeshInstance3D", false, false):
			var tone: String = _tones(view)[0]
			if tone in ["304567", "9a5539"]:
				view.material_override = game.material_for(Color(sea if tone == "304567" else worktop))
	# One rounded coffee machine: sea-green body, brass dome, two spouts over a tray.
	var maker := room.get_node("Coffee_Machine")
	_one(maker, drawn("coffee machine", func() -> void:
		frame = Transform3D(Basis(Vector3.UP, -PI / 2), Vector3.ZERO)  # facing the counter
		puff(Vector3(0, .1, .08), Vector3(.92, .2, .74), sea, S, .5)
		soft(Vector3(0, .215, .24), Vector3(.8, .03, .38), iron, S, .5)
		puff(Vector3(0, .42, -.13), Vector3(.88, .6, .3), sea_light, S, .4)
		puff(Vector3(0, .72, .02), Vector3(.94, .3, .62), sea, S, .6)
		turn(Vector3(0, .86, -.02), [Vector2(.22, 0), Vector2(.21, .06), Vector2(.12, .14), Vector2(.04, .17), Vector2(.04, .21), Vector2(0, .23)], brass, 14)
		for x in [-.22, .22]:
			disc(Vector3(x, .56, .16), Vector3(.17, .09, .17), brass, 12)
			soft(Vector3(x, .53, .32), Vector3(.05, .05, .22), worktop, S, .8)
			disc(Vector3(x, .73, .33), Vector3(.13, .03, .13), cream, 12, 1.0, Vector3(PI / 2, 0, 0))
			turn(Vector3(x, .23, .2), [Vector2(.045, 0), Vector2(.07, .1), Vector2(.06, .1), Vector2(0, .08)], white, 10)
		pipe([Vector3(.41, .66, .28), Vector3(.44, .5, .32), Vector3(.42, .32, .34)], .016, brass, 5)))

## Sea-green cupboards behind the counter and under the sink, a tiled wall over them.
func _back_run(_game) -> void:
	piece("Cafe back cupboards", func() -> void:
		wall(Vector3(147.91, .03, 168.75), Vector2(-1, 0))
		cupboards(-4.13, 4.13, .84, 6, .98, 0.0, false)
		soft(Vector3(0, .945, .42), Vector3(8.3, .075, .9), white, S, .7)
		tiles(-4.13, 4.13, 1.0, 1.75, .02, .14)
		soft(Vector3(0, 1.78, .04), Vector3(8.3, .06, .09), worktop, S, .6)
		wall(Vector3(145.2, .03, 159.09))
		cupboards(-1.5, 1.5, .64, 3, .98, 0.0, false)
		soft(Vector3(0, .945, .33), Vector3(3.06, .075, .72), white, S, .7)
		plain(Vector3(0, 1.38, .01), Vector3(3.0, .76, .03), white)
		soft(Vector3(0, 1.78, .04), Vector3(3.0, .06, .09), worktop, S, .6))

func _workbench() -> void:
	piece("Cafe workbench", func() -> void:
		wall(Vector3(130.4, .03, 172.91), Vector2(0, -1))
		cupboards(-3.0, 3.0, .8, 4, .93, 0.0, false)
		soft(Vector3(0, .9, .41), Vector3(6.1, .08, .9), worktop, S, .7)
		plain(Vector3(0, 1.23, .03), Vector3(6.0, .54, .03), white))

func _seats() -> void:
	var map := {"b97f4a": worktop, "e07a96": rose, "f9c6cf": rose_pale, "f6e7cc": cream, "fbf5ea": white}
	var seats := []
	for word in ["chair", "bench", "table"]:
		for node in words(word, bounds):
			seats.append_array(node.find_children("*", "MeshInstance3D", true, false))
	tint(seats, map)

## Rounded awnings, flower boxes and lamps on the street front.
func _front() -> void:
	cut([
		[["e0614f", "fbf5ea"], [zone(124.4, 125.75, 2.7, 3.5, 159, 164.2), zone(124.4, 125.75, 2.7, 3.5, 167.8, 173)]],
		[["b97e4a", "6b5a44"], [zone(125, 125.8, -.05, .7, 160, 172)]],
	])
	cut([[["b8463a"], [zone(125.3, 125.7, 3.6, 4.6, 160, 172)]]])
	repaint({"b8463a": rose_deep}, zone(124.8, 126, -.05, 4.5, 158.5, 173.5))
	for part in parts:
		for node in single(part, zone(124.9, 125.8, .4, 1.1, 160, 172), ["5f8a4c", "b97f4a", "e0614f"]):
			node.mesh = null
	outside("Cafe porch", func() -> void:
		wall(Vector3(125.57, 4.12, 166), Vector2(-1, 0))
		puff(Vector3.ZERO, Vector3(11.0, .82, .2), cream, S, .6)
		puff(Vector3(0, 0, .055), Vector3(10.8, .64, .14), rose_deep, S, .5)
		for z in [161.6, 170.4]:
			wall(Vector3(125.68, 0, z), Vector2(-1, 0))
			awning(Vector3.ZERO, 2.4, 2.96, .52, 1.15, rose, cream, 9)
			puff(Vector3(0, .32, .33), Vector3(3.0, .6, .6), clay, S, .5)
			soft(Vector3(0, .6, .33), Vector3(3.08, .1, .68), hexm(Color(clay), Color(cream), .25), S, .6)
			for k in 7:
				ball(Vector3(-1.2 + k * .4, .78 + .05 * (k % 2), .33), Vector3(.5, .46, .5), hexm(Palette.LEAF_DARK, Palette.LEAF, .15 + .12 * (k % 3)), 6)
			for k in 6:
				ball(Vector3(-1.2 + k * .48, .92 + .08 * (k % 2), .46 + .04 * (k % 3)), Vector3(.13, .13, .11), [rose, white, brass][k % 3], 5))
