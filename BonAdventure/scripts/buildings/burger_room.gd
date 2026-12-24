extends "res://scripts/buildings/eat_rooms.gd"
## Pizza and Burger redrawn (23 Dec 2026, docs/evidence/eat-20261223): a cream and coral diner with
## a mint second colour instead of red, green and a yellow checkerboard. One step of burger.gd
## (`soft_diner`). Focal points: the rounded order counter with its three menu boards, and the white
## brick-mouthed pizza oven behind it.
## Dining room x -100.75..-71.25, z 32.25..41.75, ceiling 4.3; kitchen x -84.75..-71.25, z 24.25..32.
var coral := hexm(Palette.accent("coral", 1), Palette.WALL_CREAM, .16)
var coral_deep := hexm(Palette.accent("coral", 1), Palette.accent("coral", 2), .4)
var coral_pale := hexm(Palette.accent("coral", 1), Palette.WALL_CREAM, .55)
var board_ink := hexm(Palette.INK, Palette.IRON, .45)

func build(the_town: Node3D, game) -> void:
	var site: Node3D = the_town.get_node("BurgerSite")
	open(the_town, game, site.get_node("Burger"), site, "Soft diner", zone(-100.75, -71.25, .08, 4.3, 24.25, 41.75), [site, the_town.get_node("Map facades/PIZZA AND BURGER")])
	_clear_old()
	var tile := Palette.SANDY_PAVING.lerp(Palette.WALL_CREAM, .35)
	tile_floor("", -100.8, -71.2, 32.0, 41.8, .1, .98, tile, Palette.STONE, Palette.STONE.lerp(Palette.accent("coral", 0), .3), .12, .14)
	tile_floor("Diner floor", -84.8, -71.2, 24.2, 32.0, .1, .98, tile, Palette.STONE, Palette.STONE.lerp(Palette.accent("coral", 0), .3), .12, .14)
	_walls()
	_counter()
	_menus()
	_kitchen()
	_oven()
	_furniture()
	_front()
	close()

func _clear_old() -> void:
	var dining := zone(-100.95, -71.1, .04, 4.4, 31.95, 41.9)
	var back := zone(-84.95, -71.1, .04, 4.4, 24.1, 32.4)
	var rooms: Array = [dining, back]
	var ground: Array = [zone(-101.05, -70.98, .06, .13, 31.9, 42.02), zone(-85, -70.98, .06, .13, 24.0, 32.1)]
	cut([
		[["e8c577", "f1d58a", "c8cac4", "f2e6cf"], ground],
		[["c62f24"], [zone(-101, -71.2, .05, 1.35, 24.2, 42)]],                  # red lower wall
		[["c9d0d6", "f4ead6", "f7f4ee", "e2d9c9"], [zone(-101, -84, .05, 1.5, 32, 32.4), zone(-71.4, -71.1, .05, 1.5, 24, 42), zone(-85, -71.1, .05, 1.5, 24.1, 24.4), zone(-84.9, -84.6, .05, 1.5, 24, 32.1)]],
		[["b8463a"], [zone(-71.4, -71.1, 2.7, 3.3, 24, 42), zone(-85, -71, 2.9, 3.3, 24.1, 24.4)]],
		[["c62f24", "fbe7aa", "33454d"], [zone(-74.6, -72.6, 2.8, 4.6, 35.8, 40.2), zone(-78.4, -76.4, 2.8, 4.6, 35.8, 40.2), zone(-82.2, -80.2, 2.8, 4.6, 35.8, 40.2), zone(-98, -90, 2.8, 4.6, 34, 41)]],
		[["f7f4ee", "fbe7aa", "33454d"], [zone(-81.5, -80.5, 3.1, 4.6, 28.4, 29.4), zone(-75.5, -74.5, 3.1, 4.6, 28.4, 29.4)]],
		[["f2e6cf"], [zone(-85.1, -70.9, .3, 1.25, 31.9, 33.1), zone(-83, -79, .9, 1.12, 27.4, 28.6)]],
		[["7a4a22"], [zone(-84.9, -72, 2.7, 4.2, 32.0, 32.3), zone(-96.6, -90.8, 2.4, 4, 32.2, 32.35), zone(-78, -76.8, 1.9, 3, 24.9, 25.7)]],
		[["d9923a", "e0a050", "f2e6cf"], [zone(-84, -73, 3.1, 3.9, 32.1, 32.2)]],
		[["2a1913"], [back]], [["1f1f22", "2a2a2e", "4a2a19", "d9c98a"], [zone(-84.9, -82, 1, 1.4, 24.8, 26)]],
		[["5b6670"], [zone(-72.7, -72.3, .8, 1.8, 27, 30.3), zone(-84.7, -84.4, .05, 3, 27.5, 30.5)]],
		[["8f9499"], [back]],
		[["33454d", "cd704d", "e2d6c3"], [zone(-82, -80, 1.4, 2.2, 24.2, 24.4)]],  # flat pans and rail
	])
	repaint({"c62f24": worktop, "2f8a3a": hexm(Color(sea), Palette.INK, .1), "b97e4a": worktop}, zone(-101, -71.1, 1.5, 4.2, 24.2, 41.7))
	bare_in(zone(-79, -76, 0, 1.2, 24.3, 26.4), ["7a4a22"])

## White tiles with one row of coral squares and a rounded coral cap, round both rooms.
func _band(a: Vector2, b: Vector2, facing: Vector2) -> void:
	var length := a.distance_to(b)
	wall(Vector3((a.x + b.x) * .5, .08, (a.y + b.y) * .5), facing)
	_quad([Vector3(-length * .5, 0, .02), Vector3(length * .5, 0, .02), Vector3(length * .5, 1.16, .02), Vector3(-length * .5, 1.16, .02)], Vector3(0, 0, 1), hexm(Color(cream), Color(coral_pale), .12))
	soft(Vector3(0, .08, .03), Vector3(length, .16, .06), coral, S, .5)
	var n := roundi(length / .2)
	var w := length / n
	for k in range(0, n, 2):
		for row in 2:
			var x := -length * .5 + (k + row) * w
			if x + w <= length * .5 + .001:
				_quad([Vector3(x, .74 + row * .17, .026), Vector3(x + w, .74 + row * .17, .026), Vector3(x + w, .91 + row * .17, .026), Vector3(x, .91 + row * .17, .026)], Vector3(0, 0, 1), coral_pale)
	soft(Vector3(0, 1.17, .04), Vector3(length, .09, .11), coral, S, .7)

func _walls() -> void:
	piece("Diner lower walls", func() -> void:
		_band(Vector2(-100.75, 32.25), Vector2(-85.0, 32.25), Vector2(0, 1))
		_band(Vector2(-71.25, 33.0), Vector2(-71.25, 41.75), Vector2(-1, 0)))
	piece("Diner kitchen tiles", func() -> void:
		wall(Vector3(-78, .08, 24.25))
		tiles(-6.75, 6.75, .9, 1.75, .03, .16)
		plain(Vector3(0, .45, .01), Vector3(13.5, .9, .03), white)
		soft(Vector3(0, 1.78, .05), Vector3(13.5, .07, .1), coral, S, .6)
		wall(Vector3(-84.75, .08, 28.1), Vector2(1, 0))
		plain(Vector3(0, .88, .01), Vector3(7.6, 1.76, .04), white)
		soft(Vector3(0, 1.78, .05), Vector3(7.6, .07, .1), coral, S, .6)
		wall(Vector3(-71.25, .08, 28.1), Vector2(-1, 0))
		plain(Vector3(0, .88, .01), Vector3(7.6, 1.76, .04), white)
		soft(Vector3(0, 1.78, .05), Vector3(7.6, .07, .1), coral, S, .6))
	piece("Diner lamps", func() -> void:
		wall(Vector3.ZERO)
		for p in [[-73.6, 39.6], [-77.4, 39.6], [-81.2, 39.6], [-73.6, 36.4], [-77.4, 36.4], [-81.2, 36.4], [-92.6, 39.0], [-95.9, 39.0], [-92.6, 35.8], [-95.9, 35.8]]:
			dome_lamp(Vector3(p[0], 2.95, p[1]), 4.33, .78, coral, brass, 12)
		for x in [-81.0, -75.0]:
			dome_lamp(Vector3(x, 3.2, 28.9), 4.33, .74, cream, brass, 12))

## Rounded coral counter with cream panels, a wooden top and a brass rail.
func _counter() -> void:
	dress(words("counter", zone(-79, -77, 0, 1, 32, 33))[0], drawn("diner counter", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.52, 0))
		plain(Vector3(0, .06, -.03), Vector3(13.6, .12, .72), stone)
		plain(Vector3(0, .57, -.02), Vector3(13.7, .92, .8), coral_deep, S)
		for k in 9:
			var x := -6.05 + k * 1.5125
			soft(Vector3(x, .57, .4), Vector3(1.4, .8, .08), coral, S, .8)
			soft(Vector3(x, .57, .435), Vector3(1.12, .52, .05), cream, S, .8)))
	piece("Diner counter top", func() -> void:
		wall(Vector3(-78, 1.15, 32.52))
		soft(Vector3.ZERO, Vector3(14.0, .1, 1.1), worktop, S, .7)
		pipe([Vector3(-6.9, -.86, .6), Vector3(6.9, -.86, .6)], .035, brass, 7)
		for k in 6:
			pipe([Vector3(-6.4 + k * 2.56, -.86, .6), Vector3(-6.4 + k * 2.56, -.86, .4)], .022, brass, 5))
	var bake := hexm(Palette.WOOD, Palette.SUN, .4)
	dress(words("cash register", bounds)[0], drawn("diner till", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.15, 0))
		puff(Vector3(0, .07, 0), Vector3(.5, .14, .42), sea, S, .5)
		soft(Vector3(0, .2, .0), Vector3(.44, .16, .34), sea_light, S, .6, Vector3(-.35, 0, 0))
		for k in 9:
			soft(Vector3(-.12 + (k % 3) * .12, .27 + (k / 3) * .035 - .05, -.06 + (k / 3) * -.07 + .08), Vector3(.08, .04, .05), cream, S, .7, Vector3(-.35, 0, 0))))
	# The pizzas under the glass: a puffed crust, cheese and tomato slices.
	var show := drawn("display pizza", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.02, 0))
		turn(Vector3.ZERO, [Vector2(.33, 0), Vector2(.4, .02), Vector2(.4, .055), Vector2(.35, .075), Vector2(.33, .05), Vector2(0, .055)], bake, 20)
		disc(Vector3(0, .056, 0), Vector3(.66, .012, .66), hexm(Palette.SUN, Palette.CREAM, .45), 20)
		for k in 7:
			var a := k * TAU / 6
			var r := .2 if k < 6 else 0.0
			disc(Vector3(cos(a) * r, .067, sin(a) * r), Vector3(.13, .014, .13), coral_deep, 10)
			ball(Vector3(cos(a + .5) * .13, .068, sin(a + .5) * .13), Vector3(.07, .02, .045), hexm(Palette.LEAF_DARK, Palette.LEAF, .2), 6))
	cut([[["b8463a", "f7cf3f", "a8261d"], [zone(-79, -75, 1.2, 1.5, 32, 33)]]])
	for node in words("pizza", zone(-79, -75, 1.2, 1.4, 32, 33)):
		dress(node, show)

## Menu boards with rounded wooden frames; the pictures move clear of the words.
func _menus() -> void:
	var small := drawn("menu board", func() -> void:
		frame = Transform3D.IDENTITY
		puff(Vector3(0, 0, -.02), Vector3(2.86, 1.2, .1), worktop, S, .7)
		puff(Vector3(0, 0, .015), Vector3(2.68, 1.02, .07), board_ink, S, .6))
	for node in words("menu", zone(-83, -73, 3, 4, 32, 32.2)):
		dress(node, small)
	dress(words("menu", zone(-95, -92, 3, 3.5, 32, 32.4))[0], drawn("wall menu", func() -> void:
		frame = Transform3D.IDENTITY
		puff(Vector3(0, 0, .0), Vector3(5.5, 1.5, .1), worktop, S, .7)
		puff(Vector3(0, 0, .03), Vector3(5.28, 1.28, .07), board_ink, S, .6)))
	for name in ["PIZZA lettering", "BURGER lettering", "DRINKS lettering", "MENU lettering"]:
		var text: Node3D = room.get_node(name)
		var at: Vector3 = town.global_transform.affine_inverse() * text.global_position
		text.global_position = town.global_transform * (at + Vector3(0 if name.begins_with("MENU") else -.34, 0, .03))
	piece("Menu pictures", func() -> void:
		var up := Vector3(PI / 2, 0, 0)
		wall(Vector3(-75.0 + .98, 3.5, 32.16))
		# A slice of pizza.
		_quad([Vector3(-.26, .2, .02), Vector3(0, -.3, .02), Vector3(.26, .2, .02)], Vector3(0, 0, 1), hexm(Palette.SUN, Palette.CREAM, .35))
		soft(Vector3(0, .23, .03), Vector3(.62, .11, .08), hexm(Palette.WOOD, Palette.SUN, .4), S, .9)
		for p in [[-.09, .09], [.1, .07], [.0, -.09]]:
			disc(Vector3(p[0], p[1], .03), Vector3(.12, .02, .12), coral, 10, 1.0, up)
		wall(Vector3(-78.0 + 1.02, 3.5, 32.18))
		var bun := hexm(Palette.WOOD, Palette.SUN, .42)
		ball(Vector3(0, .1, 0), Vector3(.52, .36, .08), bun, 12)
		soft(Vector3(0, .03, .01), Vector3(.56, .07, .09), hexm(Palette.LEAF_DARK, Palette.LEAF, .4), S, .9)
		soft(Vector3(0, -.05, .01), Vector3(.52, .1, .09), hexm(Palette.WOOD_DARK, Palette.WOOD, .2), S, .8)
		soft(Vector3(0, -.15, .0), Vector3(.52, .12, .08), bun, S, .8)
		wall(Vector3(-81.0 + .95, 3.5, 32.18))
		_quad([Vector3(-.13, -.28, .03), Vector3(.13, -.28, .03), Vector3(.18, .14, .03), Vector3(-.18, .14, .03)], Vector3(0, 0, 1), coral)
		_quad([Vector3(-.15, -.12, .034), Vector3(.15, -.12, .034), Vector3(.165, .02, .034), Vector3(-.165, .02, .034)], Vector3(0, 0, 1), cream)
		soft(Vector3(0, .16, .03), Vector3(.42, .06, .06), cream, S, .8)
		soft(Vector3(.05, .27, .03), Vector3(.035, .2, .03), sea_light, S, .8, Vector3(0, 0, -.2)))
	# The little hanging sign: rounded, on two brass rods.
	repaint({"c62e22": coral_deep, "f2c02f": cream, "2e2e31": brass}, zone(-85, -82, 2.7, 4.4, 32.9, 33.1))

func _kitchen() -> void:
	dress(words("stove", bounds)[0], drawn("diner grill", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.5, 0))
		plain(Vector3(0, .05, 0), Vector3(1.86, .1, .9), iron)
		puff(Vector3(0, .52, 0), Vector3(2.0, .86, 1.06), coral, S, .22)
		soft(Vector3(0, .965, 0), Vector3(2.04, .07, 1.12), iron, S, .6)
		for x in [-.5, .5]:
			soft(Vector3(x, .42, .52), Vector3(.86, .44, .05), coral_deep, S, .7)
			pipe([Vector3(x - .32, .7, .52), Vector3(x - .28, .7, .59), Vector3(x + .28, .7, .59), Vector3(x + .32, .7, .52)], .022, brass, 6)
		for k in 5:
			disc(Vector3(-.72 + k * .36, .83, .54), Vector3(.09, .06, .09), cream, 10, .85, Vector3(PI / 2, 0, 0))
		# Griddle with two burgers, fryer baskets beside it.
		soft(Vector3(.42, 1.01, 0), Vector3(1.0, .04, .86), hexm(Palette.IRON, Palette.STONE, .35), S, .6)
		for p in [[.2, -.15], [.62, .12]]:
			disc(Vector3(p[0], 1.045, p[1]), Vector3(.24, .05, .24), hexm(Palette.WOOD_DARK, Palette.WOOD, .15), 12)
		soft(Vector3(-.52, 1.03, 0), Vector3(.62, .1, .7), stone, S, .5)
		for k in 6:
			soft(Vector3(-.7 + (k % 3) * .18, 1.09, -.12 + (k / 3) * .24), Vector3(.05, .06, .2), hexm(Palette.SUN, Palette.WOOD, .15), S, .6, Vector3(0, .5 * (k % 2), .0))))
	var cold := drawn("diner fridge", func() -> void:
		fridge_mesh(Vector3(.9, 2.0, 1.1), sea_light, hexm(Color(sea_light), Color(cream), .35)))
	for node in words("refrigerator", zone(-72.5, -71, 0, 2, 27, 31)):
		dress(node, cold)
		for view in node.find_children("*", "MeshInstance3D", false, false):
			view.rotate_object_local(Vector3.UP, -PI / 2)
	dress(words("counter", zone(-82, -80, 0, 1, 27, 29))[0], drawn("diner prep table", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.45, 0))
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.45, -.36))
		cupboards(-1.5, 1.5, .74, 3, .9, 0.0, false)
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.45, 0))
		puff(Vector3(0, .89, 0), Vector3(3.3, .1, .92), worktop, S, .7)))
	dress(words("sink", bounds)[0], drawn("diner sink", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.45, -.4))
		cupboards(-.88, .88, .78, 3, .88, 0.0, false)
		slab_top(-.9, .9, .82, .92)
		var inner := hexm(Palette.STONE, Palette.TRIM, .5)
		puff(Vector3(0, .9, .42), Vector3(1.02, .1, .6), white, S, .7)
		soft(Vector3(0, .935, .42), Vector3(.86, .04, .44), inner, S, .8)
		pipe([Vector3(0, .92, .1), Vector3(0, 1.22, .1), Vector3(0, 1.3, .18), Vector3(0, 1.26, .3), Vector3(0, 1.18, .32)], .03, brass, 7)
		for x in [-.17, .17]:
			ball(Vector3(x, .98, .1), Vector3(.1, .08, .07), white, 7)))
	var plank := drawn("diner shelf", func() -> void:
		frame = Transform3D.IDENTITY
		soft(Vector3.ZERO, Vector3(.54, .07, 2.7), worktop, S, .6))
	for node in words("shelf", bounds):
		dress(node, plank)
	piece("Diner shelf posts", func() -> void:
		wall(Vector3.ZERO)
		for z in [27.68, 30.32]:
			soft(Vector3(-84.55, 1.48, z), Vector3(.42, 2.8, .08), sea, S, .5))
	piece("Diner copper pans", func() -> void:
		wall(Vector3(-82.4, 0, 24.25))
		pipe([Vector3(-.95, 2.55, .1), Vector3(.95, 2.55, .1)], .022, brass, 6)
		for x in [-.8, .8]:
			pipe([Vector3(x, 2.55, 0), Vector3(x, 2.55, .1)], .02, brass, 5)
		for k in 4:
			_hung_pan(Vector3(-.66 + k * .44, 2.52, .1), [.36, .3, .25, .2][k]))

func _oven() -> void:
	var brick := hexm(Palette.TERRACOTTA, Palette.TERRACOTTA_LIGHT, .4)
	var brick_light := hexm(Palette.TERRACOTTA_LIGHT, Palette.CREAM, .12)
	piece("Pizza oven base", func() -> void:
		wall(Vector3(-77.4, .08, 25.4))
		puff(Vector3(0, .48, 0), Vector3(2.6, .96, 1.9), cream, S, .3)
		soft(Vector3(0, .98, .02), Vector3(2.7, .1, 2.0), brick, S, .5)
		_arch(Vector3(0, .14, .956), .62, .3, .32, hexm(Palette.OUTLINE, Palette.IRON, .3))
		for p in [[-.42, .24], [-.14, .24], [.14, .24], [.42, .24], [-.28, .47], [0, .47], [.28, .47], [-.14, .69], [.14, .69]]:
			disc(Vector3(p[0], p[1], .96), Vector3(.24, .08, .24), wood, 9, 1.0, Vector3(PI / 2, 0, 0))
			disc(Vector3(p[0], p[1], 1.002), Vector3(.17, .01, .17), worktop, 9, 1.0, Vector3(PI / 2, 0, 0)))
	dress(words("oven", bounds)[0], drawn("diner oven", func() -> void:
		oven_dome(-.02, 1.06, .95, white, brick, brick_light)))
	piece("Pizza oven chimney", func() -> void:
		wall(Vector3(-77.4, 0, 25.2))
		turn(Vector3(0, 1.75, 0), [Vector2(.42, 0), Vector2(.34, .2), Vector2(.28, .42), Vector2(.26, .8), Vector2(.26, 2.6)], white, 16)
		turn(Vector3(0, 2.7, 0), [Vector2(.26, 0), Vector2(.32, .03), Vector2(.32, .11), Vector2(.26, .14)], coral, 16))
	glow(Vector3(-77.4, 2.2, 28.2), .8, 4.5, "ffc99a")

func _furniture() -> void:
	var map := {
		"b8463a": coral_deep, "e0614f": coral, "2f8a3a": sea, "52b046": sea_light, "b97f4a": worktop,
		"2e2f33": wood, "c62f24": coral, "c9d1d6": worktop, "f4ead6": white, "2a2d33": sea, "e4eaee": white,
	}
	var wanted := []
	for holder in ["Dining room", "Booths", "Drinks fridge", "Patio furniture"]:
		for view in room.get_node(holder).find_children("*", "MeshInstance3D", true, false):
			var word := ""
			var node: Node = view
			while node != room and word == "":
				word = str(node.get_meta("word_key", ""))
				node = node.get_parent()
			if word in ["table", "chair", "bench", "tray", "refrigerator"] or word.begins_with("ceiling"):
				wanted.append(view)
	tint(wanted, map)
	var green := drawn("diner plant", leaves.bind(Vector3(.9, 1.0, .9)))
	var tub := drawn("diner planter", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.3, 0))
		pot(Vector3.ZERO, .66, .62, hexm(Color(clay), Palette.CREAM, .06), 16))
	var inside := zone(-101, -71, 0, 2, 32, 42)
	for node in words("plant", inside):
		dress(node, green)
	for node in words("planter", inside):
		dress(node, tub)
	_far_dining()

## The tables and chairs seen from the street (burger.gd far_dining) were a full copy of every
## shape: 14,720 triangles, a third of the scene file. From 12 m and more a seat, a back and legs do.
func _far_dining() -> void:
	var far: MeshInstance3D = room.get_node("Far dining")
	var to_far := far.global_transform.affine_inverse()
	kit.begin()
	for holder in ["Dining room", "Booths"]:
		for prop: Node3D in room.get_node(holder).find_children("*", "Node3D", true, false):
			var word := str(prop.get_meta("word_key", ""))
			if not word in ["table", "chair", "bench"]:
				continue
			var parts := {}                                   # height band -> [box, colour]
			for view in prop.get_children():
				if not (view is MeshInstance3D and view.mesh is ArrayMesh and String(view.name) in ["Model", "Seat"]):
					continue
				for s in view.mesh.get_surface_count():
					var arrays: Array = view.mesh.surface_get_arrays(s)
					var tones = arrays[Mesh.ARRAY_COLOR]
					for k in arrays[Mesh.ARRAY_VERTEX].size():
						var p: Vector3 = view.transform * arrays[Mesh.ARRAY_VERTEX][k]
						var band := "seat" if view.name == "Seat" else ("low" if p.y < .4 else "high")
						if word == "table":
							band = "high" if p.y > .66 else ("low" if p.y < .12 else "")
						if band == "":
							continue
						var tone: Color = tones[k] if tones != null else Color.WHITE
						if not parts.has(band):
							parts[band] = [AABB(p, Vector3.ZERO), tone]
						parts[band][0] = parts[band][0].expand(p)
			frame = to_far * prop.global_transform
			for band in parts:
				var box: AABB = parts[band][0].grow(-.006)
				var tone: String = (parts[band][1] as Color).to_html(false)
				if word == "chair" and band == "low":
					for x in [box.position.x + .03, box.end.x - .03]:
						for z in [box.position.z + .03, box.end.z - .03]:
							_block(Vector3(x, box.get_center().y, z), Vector3(.05, box.size.y, .05), worktop)
				else:
					_block(box.get_center(), box.size, tone if word != "table" else (cream if band == "high" else worktop))
			if word == "table":
				_block(Vector3(0, .4, 0), Vector3(.09, .7, .09), wood)
	far.mesh = kit.finish("Far dining")
	print("EAT far dining: ", (far.mesh as ArrayMesh).surface_get_array_index_len(0) / 3, " triangles")

## A plain box without its underside, for things only seen from far away.
func _block(at: Vector3, size: Vector3, tone: String) -> void:
	var h := size * .5
	for side in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.BACK, Vector3.FORWARD]:
		var u := Vector3(0, 0, 1) if side.x != 0 else Vector3(1, 0, 0)
		var v: Vector3 = side.cross(u)
		var ring := []
		for c in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
			ring.append(at + (side + u * c[0] + v * c[1]) * h)
		_quad(ring, side, tone)

## The street front: a round striped awning over the door, tubs with bushes, round lamps.
func _front() -> void:
	cut([
		[["b8463a", "f6e7cc"], [zone(-91, -87, 2.8, 3.8, 42.0, 43.8)]],
		[["7a4a22"], [zone(-94, -84, 0, .8, 42.4, 43.4)]],
		[["fff3c8"], [zone(-92, -86, 2.1, 2.7, 42.0, 42.6), zone(-88, -87, 3.7, 4.2, 42.0, 42.8)]],
	])
	repaint({"6b2a0f": coral_deep}, zone(-91, -87, .1, .3, 42.2, 43.1))
	var facade: Node3D = town.get_node("Map facades/PIZZA AND BURGER")
	for node in single(facade, zone(-94, -84, .3, 1.4, 42.3, 43.5), []):
		node.mesh = null
	outside("Diner porch", func() -> void:
		wall(Vector3(-89, 0, 42.05))
		awning(Vector3.ZERO, 2.05, 3.08, .55, 1.4, coral, cream)
		for x in [-2.35, 2.35]:
			disc(Vector3(x, 2.4, .1), Vector3(.17, .1, .17), brass, 10, 1.0, Vector3(PI / 2, 0, 0))
			turn(Vector3(x, 2.28, .26), [Vector2(.02, -.02), Vector2(.12, .02), Vector2(.15, .13), Vector2(.12, .24), Vector2(.05, .28), Vector2(0, .28)], hexm(Palette.SUN, Palette.CREAM, .8), 12)
			turn(Vector3(x, 2.53, .26), [Vector2(.08, 0), Vector2(.17, .0), Vector2(.05, .1), Vector2(0, .1)], brass, 12)
		for x in [-4.0, 4.0]:
			puff(Vector3(x, .33, .85), Vector3(1.6, .62, .66), hexm(Color(clay), Palette.CREAM, .06), S, .5)
			soft(Vector3(x, .62, .85), Vector3(1.66, .1, .72), clay, S, .6)
			for p in [[-.5, .86, 0, .62], [0, .96, .04, .74], [.5, .86, 0, .62], [-.25, .78, .2, .46], [.27, .78, .2, .46]]:
				ball(Vector3(x + p[0], p[1], .85 + p[2]), Vector3(p[3], p[3] * .84, p[3]), hexm(Palette.LEAF_DARK, Palette.LEAF, .1 + p[2]), 10)
			for p in [[-.4, 1.0, .25], [.05, 1.12, .32], [.42, .98, .27], [-.1, .82, .42], [.24, .84, .4]]:
				ball(Vector3(x + p[0], p[1], .85 + p[2]), Vector3(.13, .13, .1), [coral, white][int(absf(p[0]) * 100) % 2], 7))
