extends "res://scripts/buildings/school_interior.gd"
## The school's second look (21 Dec 2026, user: "improve the layout and look of the school";
## docs/guides/TOWN_DESIGN_BRIEF.md "School refresh"). Called by step `school_refresh` of
## scripts/buildings/school.gd after it has moved the furniture. Decoration only, except the extra
## canteen tables (copies of the word "table" and its benches): no lights, no new words. Pieces,
## palette and coordinates are those of school_interior.gd; everything stands under "School refresh".
const REFRESH := "School refresh"
## The painted upper walls start over the door heads (2.8) and window tops (2.93).
const UPPER := 3.2
const TALL := 8.45       # sports and pool hall ceilings

func refresh(loaded_town: Node3D, main) -> void:
	town = loaded_town
	game = main
	school = town.get_node("Buildings/School")
	art = Art.new()
	room = Node3D.new()
	room.name = REFRESH
	school.add_child(room)
	room.owner = town
	_upper_walls()
	_beams()
	_library_welcome()
	_classroom_wall()
	_courtyard()
	_canteen_rows()
	_changing_corner()
	_front()
	print("school_refresh: %s; %d shared meshes" % [counts, meshes.size()])

## Each room's own colour on the tall blank walls, over a wood picture rail.
func _upper_walls() -> void:
	var plans := _wall_plans()
	# The reading room has its own panelling, so the wall plans leave it out.
	plans["Reading room"] = [plans["Library"][0], [[false, X, -1, 9.1, 24.2], [false, 15.666, 1, 9.1, 24.2], [true, 24.2, -1, 15.666, X]]]
	for title in plans:
		var colour: Color = (plans[title][0] as Color).lerp(Palette.CREAM, .3)
		var top := TALL if title in ["Sports hall", "Pool hall"] else CEILING - .01
		for w in plans[title][1]:
			if title == "Library" and w[0] and w[3] == 11.88:
				continue   # the library's tall front window
			var along := Vector2(w[3], w[4])
			var across := Vector2(w[1], w[1] + w[2] * .012)
			_box(title + " upper wall", along if w[0] else across, Vector2(UPPER, top), across if w[0] else along, colour)
			across = Vector2(w[1], w[1] + w[2] * .02)
			_box(title + " picture rail", along if w[0] else across, Vector2(UPPER - .07, UPPER), across if w[0] else along, oak_joint)

## Wood beams under the ceilings, clear of the lamps.
func _beams() -> void:
	for x in [-23.5, -16.6, -9.4, -4.0, 4.2, 10.8, 18.0, 24.6]:
		_beam(x, FRONT, 5.55)
	for x in [-24.0, -17.0]:
		_beam(x, 9.1, 22.4)
	for x in [-10.6, -5.5, 0.0, 5.5, 11.0]:
		_beam(x, 32.13, 43.85)
	for x in [18.5, 24.5]:
		_beam(x, 24.4, 32.4)
		_beam(x, 32.6, 43.85)

func _beam(x: float, z0: float, z1: float) -> void:
	var length := z1 - z0
	_flat("Ceiling beam", _mesh("beam %.2f" % length, func() -> void:
		art.bx(Vector3.ZERO, Vector3(.24, .3, length), _hex(oak_joint), Art.SATIN)), Vector3(x, CEILING - .16, (z0 + z1) * .5))
	_count("beams")

## Where the old craft table blocked the way in: a round rug with beanbags and a book table.
func _library_welcome() -> void:
	var at := Vector3(7.6, 0, -8.1)
	_round_rug(at, 4.6, [Palette.accent("teal", 1), Palette.CREAM_DEEP, Palette.SUN])
	var n := 0
	for tint in [Palette.CORAL, Palette.SUN, Palette.BLUE, Palette.LEAF]:
		var a := PI * .25 + n * PI * .5
		_beanbag(at + Vector3(sin(a), 0, cos(a)) * 1.55, tint)
		n += 1
	_flat("Book table", _mesh("book table", func() -> void:
		art.cyl(Vector3(0, .42, 0), Vector3(1.1, .07, 1.1), _hex(Palette.WOOD), Art.SATIN, Vector3.ZERO, 18)
		art.cyl(Vector3(0, .2, 0), Vector3(.3, .4, .3), _hex(Palette.WOOD_DARK), Art.SATIN, Vector3.ZERO, 10)
		var covers := [Palette.CORAL, Palette.BLUE, Palette.LEAF_DARK, Palette.SUN]
		for k in 4:
			art.bx(Vector3(-.2, .485 + k * .055, -.1), Vector3(.4 - k * .03, .05, .28), _hex(covers[k]), Art.SATIN, Vector3(0, .25 * k, 0))
		for side in [-1.0, 1.0]:
			art.bx(Vector3(.22 + side * .1, .48, .16), Vector3(.2, .025, .28), _hex(Palette.TRIM), Art.MATTE, Vector3(0, 0, side * -.12))), at, .4, Vector3(1.0, .5, 1.0))

func _beanbag(at: Vector3, tint: Color) -> void:
	_flat("Beanbag", _mesh("beanbag " + _hex(tint), func() -> void:
		art.ball(Vector3(0, .24, 0), Vector3(.95, .5, .95), _hex(tint), Art.SATIN, Vector3.ZERO, 12)
		art.ball(Vector3(0, .5, -.05), Vector3(.55, .3, .5), _hex(tint.lerp(Palette.CREAM, .25)), Art.SATIN, Vector3.ZERO, 10)), at)
	_count("beanbags")

## Where the instruments stood: low shelves under pictures, and a plant between them.
func _classroom_wall() -> void:
	_low_shelf(Vector3(-11.5, 0, -7.6), Vector2(1, 0))
	_low_shelf(Vector3(-11.5, 0, -2.6), Vector2(1, 0))
	_plant(Vector3(-11.35, 0, -5.1), 1.2)
	_wall_piece("shapes", Vector3(-11.74, 2.05, -8.4), Vector2(1, 0))
	_wall_piece("hills", Vector3(-11.74, 2.05, -6.8), Vector2(1, 0))
	_wall_piece("notice", Vector3(-11.74, 2.05, -2.6), Vector2(1, 0))
	_bench(Vector3(15.95, 0, 29.8), PI / 2, 2.4)

# ------------------------------------------------------------------------------- courtyard

## Lawn, soft play ground, hopscotch, flower boxes and a painted wall instead of bare paving.
func _courtyard() -> void:
	var lawn := Palette.GREEN.lerp(Palette.LEAF, .45)
	var soft := Palette.accent("teal", 1).lerp(Palette.CREAM, .3)
	var soft_2 := Palette.accent("teal", 0).lerp(Palette.CREAM, .25)
	_floor("Playground ground", func() -> void:
		_slab(1.9, 13.4, 12.2, 30.0, lawn, .03)
		for z in [12.2, 30.0]:
			_slab(1.9, 13.4, z - .1, z + .1, Palette.TRIM, .05)
		_slab(13.3, 13.5, 12.1, 30.1, Palette.TRIM, .05)
		# The soft ground reaches under the whole swing set (the old red mat stopped half way).
		_slab(-11.0, 1.9, 11.2, 30.0, soft, MAT_TOP)
		for c in [[-7.6, 15.6, 5.4, soft_2], [-6.0, 24.5, 6.4, soft_2], [-.6, 19.5, 4.6, Palette.SUN.lerp(Palette.CREAM, .35)], [-9.2, 20.2, 2.4, Palette.CORAL_LIGHT], [-2.6, 27.8, 2.6, Palette.CORAL_LIGHT], [-2.4, 13.4, 2.0, Palette.accent("sky", 1)]]:
			art.cyl(Vector3(c[0], MAT_TOP + .004, c[1]), Vector3(c[2], .008, c[2]), _hex(c[3]), Art.MATTE, Vector3.ZERO, 28)
		# Hopscotch on the paving in front of the canteen: squares only, no numbers.
		var tints := [Palette.CORAL, Palette.SUN, Palette.BLUE, Palette.LEAF, Palette.accent("rose", 1)]
		var row := 0
		for wide in [1, 1, 2, 1, 2, 1]:
			for k in wide:
				var x: float = 4.2 + row * .74
				var z: float = 31.0 + (0.0 if wide == 1 else (k - .5) * .74)
				_slab(x - .34, x + .34, z - .34, z + .34, tints[(row + k) % tints.size()], .06)
			row += 1
		# Stepping stones across the lawn, from the hall door to the canteen.
		for k in 11:
			art.cyl(Vector3(6.55 + sin(k * .7) * .3, .035, 13.0 + k * 1.62), Vector3(.95, .03, .8), _hex(Palette.STONE.lerp(Palette.CREAM, .5)), Art.MATTE, Vector3(0, k * .6, 0), 10))
	for z in [12.6, 16.2, 19.8]:
		_flower_box(Vector3(-13.02, 0, z), PI / 2)
	for z in [13.4, 17.0, 22.4]:
		_flower_box(Vector3(15.12, 0, z), -PI / 2)
	_mural()

const MAT_TOP := .09

func _flower_box(at: Vector3, yaw: float) -> void:
	_flat("Flower box", _mesh("flower box", func() -> void:
		art.bx(Vector3(0, .24, 0), Vector3(2.8, .48, .62), _hex(Palette.WOOD), Art.SATIN)
		art.bx(Vector3(0, .47, 0), Vector3(2.9, .06, .7), _hex(oak_joint), Art.SATIN)
		for k in 6:
			art.ball(Vector3(-1.12 + k * .45, .62, .04 * (k % 2)), Vector3(.56, .42, .52), _hex(Palette.LEAF_DARK if k % 2 else Palette.GREEN), Art.SATIN, Vector3.ZERO, 8)
		var petals := [Palette.CORAL, Palette.SUN, Palette.TRIM, Palette.accent("rose", 1)]
		for k in 9:
			art.ball(Vector3(-1.2 + k * .3, .8 + .06 * (k % 3), .1 - .1 * (k % 3)), Vector3(.17, .13, .17), _hex(petals[k % 4]), Art.SATIN, Vector3.ZERO, 6)), at, yaw, Vector3(2.8, .6, .62))
	_count("flower boxes")

## Hills, sun, clouds and a rainbow painted on the music room's outside wall (it faces +x).
func _mural() -> void:
	_flat("Playground mural", _mesh("mural", func() -> void:
		var flat := Vector3(PI / 2, 0, 0)
		art.bx(Vector3(0, 0, .01), Vector3(12.4, 3.9, .02), _hex(Palette.TRIM))
		art.bx(Vector3(0, 0, .024), Vector3(12.1, 3.6, .01), _hex(Palette.SKY))
		var bow := [Palette.CORAL, Palette.SUN, Palette.LEAF, Palette.BLUE]
		for k in 4:
			for i in 14:
				var a := PI * (i + .5) / 14.0
				var r := 2.75 - k * .24
				art.bx(Vector3(1.2 + cos(a) * r, -1.25 + sin(a) * r, .034 + k * .001), Vector3(.25, PI * r / 14.0 + .05, .008), _hex(bow[k]), Art.MATTE, Vector3(0, 0, a))
		art.cyl(Vector3(-4.4, .8, .034), Vector3(1.3, .01, 1.3), _hex(Palette.SUN), Art.MATTE, flat, 20)
		for c in [[-1.9, 1.15, 1.0], [-1.35, 1.25, .8], [4.9, 1.0, 1.0], [4.35, 1.12, .75], [5.35, .98, .6]]:
			art.cyl(Vector3(c[0], c[1], .044), Vector3(c[2], .01, c[2] * .62), _hex(Palette.TRIM), Art.MATTE, flat, 16)
		# Hills: low domes cut by the green strip along the bottom.
		for h in [[-4.0, 2.2, Palette.LEAF], [3.9, 2.3, Palette.LEAF], [0.0, 2.0, Palette.GREEN]]:
			for i in 12:
				var x: float = -h[1] + (i + .5) * h[1] / 6.0
				var y := sqrt(maxf(0.0, 1.0 - pow(x / h[1], 2.0))) * 1.0
				art.bx(Vector3(h[0] + x, -1.5 + y * .5, .052 if h[2] == Palette.LEAF else .058), Vector3(h[1] / 6.0 + .01, y, .01), _hex(h[2]))
		art.bx(Vector3(0, -1.6, .064), Vector3(12.1, .4, .012), _hex(Palette.LEAF_DARK))
		for k in 13:
			art.cyl(Vector3(-5.7 + k * .95, -1.42 + .1 * (k % 2), .074), Vector3(.26, .01, .26), _hex([Palette.CORAL, Palette.SUN, Palette.TRIM][k % 3]), Art.MATTE, flat, 8)), Vector3(-13.375, 3.05, 16.2), PI / 2)
	_count("murals")

# ------------------------------------------------------------------------------- canteen, changing corner

## A second row of tables with their benches (copies, so they read and seat like the first row),
## and a striped awning over the serving counter.
func _canteen_rows() -> void:
	var canteen: Node3D = school.get_node("Campus/Canteen")
	var copies := 0
	for node in canteen.get_children():
		if not node is Node3D:
			continue
		var at: Vector3 = (school.global_transform.affine_inverse() * node.global_transform).origin
		var is_table := String(node.get_meta("word_key", "")) == "table"
		if at.z < 36.2 or at.z > 38.7 or not (is_table or node.has_meta("sit_enabled")):
			continue
		var copy := node.duplicate() as Node3D
		copy.name = "Canteen front " + ("table" if is_table else "bench")
		canteen.add_child(copy, true)
		copy.global_position = node.global_position - school.global_basis.z * 3.35
		copy.owner = town
		for part in copy.find_children("*", "", true, false):
			part.owner = town
		copies += 1
	assert(copies == 12, "school_refresh: %d canteen copies" % copies)
	counts["canteen copies"] = copies
	_flat("Canteen awning", _mesh("canteen awning", func() -> void:
		for side in [-1.0, 1.0]:
			art.cyl(Vector3(side * 5.25, 1.45, -.5), Vector3(.12, 2.9, .12), _hex(Palette.WOOD), Art.SATIN, Vector3.ZERO, 8)
			art.cyl(Vector3(side * 5.25, 1.6, .55), Vector3(.12, 3.2, .12), _hex(Palette.WOOD), Art.SATIN, Vector3.ZERO, 8)
		for k in 15:
			var tint := _hex(Palette.CORAL if k % 2 == 0 else Palette.TRIM)
			art.bx(Vector3(-5.04 + k * .72, 3.02, 0), Vector3(.72, .06, 1.5), tint, Art.MATTE, Vector3(-.25, 0, 0))
			art.cyl(Vector3(-5.04 + k * .72, 2.76, -.73), Vector3(.72, .05, .5), tint, Art.MATTE, Vector3(PI / 2, 0, 0), 14)), Vector3(0, 0, 42.6))

## The empty half of the restrooms becomes the swimmers' changing corner: cubbies, a bench, hooks.
func _changing_corner() -> void:
	for z in [36.2, 39.4]:
		_low_shelf(Vector3(X - .25, 0, z), Vector2(-1, 0))
	_rug("Changing rug", Vector3(21.4, 0, 38.4), Vector2(5.2, 2.6), [Palette.accent("teal", 1), Palette.accent("teal", 0), Palette.CREAM], true)
	_bench(Vector3(21.4, 0, 38.0), PI, 3.4)
	_bench(Vector3(21.4, 0, 38.8), 0.0, 3.4)
	_flat("Towel hooks", _mesh("towel hooks", func() -> void:
		art.bx(Vector3(0, 0, .03), Vector3(3.4, .14, .05), _hex(Palette.WOOD), Art.SATIN)
		var towels := [Palette.CORAL, Palette.SUN, Palette.BLUE, Palette.LEAF, Palette.accent("rose", 1)]
		for k in 5:
			var x := -1.36 + k * .68
			art.cyl(Vector3(x, 0, .09), Vector3(.05, .1, .05), _hex(Palette.IRON), Art.SATIN, Vector3(PI / 2, 0, 0), 6)
			art.bx(Vector3(x, -.38, .1), Vector3(.36, .72, .05), _hex(towels[k]))
			art.bx(Vector3(x, -.62, .1), Vector3(.365, .07, .055), _hex(Palette.TRIM))), Vector3(24.7, 1.95, 32.63), 0.0)
	_plant(Vector3(26.8, 0, 33.2), 1.2)

# ------------------------------------------------------------------------------- front

## A gabled entrance over the doors and striped awnings over the front windows.
func _front() -> void:
	var red := school_red
	_flat("Entrance gable", _mesh("entrance gable", func() -> void:
		# prism(): base down, apex up, `s` its whole size.
		art.bx(Vector3(0, 5.6, -.18), Vector3(6.5, 1.7, .36), _hex(Palette.CREAM), Art.MATTE)
		art.prism(Vector3(0, 7.35, -.18), Vector3(6.5, 1.8, .36), _hex(Palette.CREAM))
		var slope := atan2(1.8, 3.25)
		for side in [-1.0, 1.0]:
			art.bx(Vector3(side * 1.78, 7.4, .1), Vector3(4.15, .2, 1.5), _hex(red), Art.SATIN, Vector3(0, 0, -side * slope))
			art.bx(Vector3(side * 3.16, 4.98, -.2), Vector3(.2, 2.9, .44), _hex(Palette.TRIM), Art.SATIN)
		art.bx(Vector3(0, 6.42, -.4), Vector3(6.3, .12, .1), _hex(oak_joint), Art.SATIN)
		# A round window with a sunburst, no lettering.
		art.cyl(Vector3(0, 7.2, -.38), Vector3(1.15, .08, 1.15), _hex(Palette.TRIM), Art.SATIN, Vector3(PI / 2, 0, 0), 22)
		art.cyl(Vector3(0, 7.2, -.42), Vector3(.92, .06, .92), _hex(Palette.accent("sky", 1)), Art.SATIN, Vector3(PI / 2, 0, 0), 22)
		for k in 2:
			art.bx(Vector3(0, 7.2, -.46), Vector3(.07, .92, .03), _hex(Palette.TRIM), Art.SATIN, Vector3(0, 0, k * PI / 2))), Vector3(0, 0, -12.21))
	for x in [-23.7, -15.85, 15.85, 23.7]:
		_flat("Window awning", _mesh("window awning", func() -> void:
			for k in 11:
				var tint := _hex(red if k % 2 == 0 else Palette.CREAM)
				art.bx(Vector3(-3.4 + k * .68, .1, -.45), Vector3(.68, .06, 1.05), tint, Art.MATTE, Vector3(-.42, 0, 0))
				art.bx(Vector3(-3.4 + k * .68, -.2, -.93), Vector3(.68, .24, .04), tint)), Vector3(x, 3.2, -12.2))
		_count("window awnings")
