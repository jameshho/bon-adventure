extends "res://scripts/buildings/shop_fitout.gd"
## The sports store as one calm wooden hall (23 Dec 2026, docs/evidence/shops-20261223): a maple floor
## with a soft clay track, boarded sage walls, rounded oak shelving, crates of balls, and a winter
## lodge with a mountain wall at the end of the track. The goods and the clothes are untouched.
## Room: x 89.1..102.9, z 230.1..253.9, floor .04, ceiling 4.54.
const F := .04
const N := Vector2(0, 1)
const SOUTH := Vector2(0, -1)
const W := Vector2(1, 0)
const E := Vector2(-1, 0)
var maple := hexm(Palette.WOOD, Palette.CREAM, .6)
var ice := hexm(Palette.SKY, Palette.WHITEWASH, .35)

## The hall shows through the neighbours' windows: posts and rails get square edges, thin legs five sides.
func soft(c: Vector3, s: Vector3, tint: String, f := S, bevel := .4, r := Vector3.ZERO) -> void:
	var sides := [s.x, s.y, s.z]
	sides.sort()
	if (sides[1] < .19 or s.x < .1 or (s.y < .08 and sides[1] < .8)) and r == Vector3.ZERO:
		plain(c, s, tint, f)
	else:
		super(c, s, tint, f, bevel, r)

func turn(c: Vector3, profile: Array, tint: String, sides := 14, r := Vector3.ZERO) -> void:
	super(c, profile, tint, mini(sides, 8), r)

func disc(c: Vector3, s: Vector3, tint: String, sides := 12, top := 1.0, r := Vector3.ZERO) -> void:
	super(c, s, tint, mini(sides, 5) if maxf(s.x, s.z) < .12 else sides, top, r)

func build(the_town: Node3D, game) -> void:
	open(the_town, game, "Buildings/SportsStore", "Buildings/SportsStore/Interior", "Sports hall", Vector3(89.1, F, 230.1), Vector3(102.9, 4.54, 253.9))
	sweep([
		[89.0, .036, 230.05, 102.95, .075, 253.95, ""],
		[89.0, .03, 230.05, 102.95, 4.0, 253.95, "dff3f4,2c4f86,9c6b33,2c4e81"],
		[89.0, 4.4, 230.05, 102.95, 4.555, 253.95, "f2e6cf,fffaf0"],
	])
	_shell()
	_shelves()
	_islands()
	_lodge()
	_checkout()
	_signs()
	shut()

func _shell() -> void:
	ground("Hall floor", func() -> void:
		planks(lo.x, hi.x, lo.z, hi.z, F + .02, maple, .8, 5.0)
		var y := F + .03
		# The track: clay with rounded ends, three quiet lanes.
		frame = Transform3D(Basis.IDENTITY, Vector3(96, 0, 241.55))
		_mat(1.9, 19.2, .5, y, clay)
		for x in [-.8, -.27, .27, .8]:
			_quad([Vector3(x - .02, y + .008, -9.1), Vector3(x + .02, y + .008, -9.1), Vector3(x + .02, y + .008, 9.1), Vector3(x - .02, y + .008, 9.1)], Vector3.UP, tone(clay, cream, .6), M)
		# The court corner.
		frame = Transform3D(Basis.IDENTITY, Vector3(101.6, 0, 248.9))
		_mat(2.6, 5.7, .3, y, sage)
		_mat(2.36, 5.46, .24, y + .008, tone(sage, white, .75))
		_mat(2.28, 5.38, .22, y + .016, sage)
		for r in [[.72, tone(sage, white, .75), .024], [.65, sage, .032]]:
			var points := []
			for k in 24:
				points.append(Vector3(cos(k * TAU / 24) * r[0], y + r[2], sin(k * TAU / 24) * r[0]))
			_quad(points, Vector3.UP, r[1], M)
		# Mats: at the door and under the weight bench.
		frame = Transform3D(Basis.IDENTITY, Vector3(96, 0, 231.0))
		_mat(3.2, 1.5, .25, y + .02, sea)
		_mat(2.95, 1.25, .2, y + .028, tone(sea, cream, .25))
		frame = Transform3D(Basis.IDENTITY, Vector3(98.7, 0, 240.9))
		_mat(1.9, 3.1, .3, y, tone(sea, iron, .3)))
	ceiling(cream)
	beams([233.4, 238.6, 243.8, 249.0], true)
	piece("Wall boards", func() -> void:
		var paint := tone(cream, sage_light, .3)
		wall(Vector3(lo.x, F, hi.z), W)
		boards(0, 23.8, 1.15, sage_light, paint, 4.5)
		wall(Vector3(hi.x, F, lo.z), E)
		boards(0, 23.8, 1.15, sage_light, paint, 4.5)
		wall(Vector3(lo.x, F, lo.z), N)
		boards(0, 5.1, 1.15, sage_light, paint, 4.5)
		boards(8.7, 13.8, 1.15, sage_light, paint, 4.5)
		wall(Vector3(hi.x, F, hi.z), SOUTH)
		boards(0, 2.5, 1.15, sage_light, paint, 4.5)
		boards(11.5, 13.8, 1.15, sage_light, paint, 4.5))
	piece("Hall lamps", func() -> void:
		for z in [236.0, 241.3, 246.4, 250.2]:
			frame = Transform3D(Basis.IDENTITY, Vector3(96, 3.55, z))
			hung_lamp(Vector3(.95, .97, .95), 0, sea))
	for p in words("planter"):
		redo(p, "planter", func(s: Vector3) -> void:
			var a := s.x * .5
			turn(Vector3.ZERO, [Vector2(0, 0), Vector2(a * .7, 0), Vector2(a * .95, s.y * .7), Vector2(a, s.y * .8), Vector2(a, s.y), Vector2(a * .85, s.y), Vector2(0, s.y * .9)], white, 12))
	for p in words("plant"):
		redo(p, "plant", func(s): leafy(Vector3.ZERO, s.y, "", 13))

func fixture_box(title: String) -> Dictionary:
	return strip(room.get_node(title))

func _shelves() -> void:
	var specs := [["Outdoor shelves", [.62, 1.32, 2.02]], ["Ball shelves", [.55, 1.2, 1.85]], ["Fitness shelves", [.5, 1.1, 1.7, 2.3]], ["Apparel shelves", [.5, 1.1, 1.7, 2.3]]]
	piece("Oak shelving", func() -> void:
		for spec in specs:
			var old := fixture_box(spec[0])
			on(old)
			unit(old.size, spec[1], worktop, tone(sage_light, cream, .3))
		var rack := fixture_box("Dumbbell rack")
		on(rack)
		for tier in [[.82, .05], [.42, -.15]]:
			soft(Vector3(0, tier[0] - .03, tier[1]), Vector3(2.95, .06, .4), worktop, S, .6, Vector3(-.25, 0, 0))
		for x in [-1.42, 0.0, 1.42]:
			soft(Vector3(x, .4, .12), Vector3(.09, .8, .34), tone(sea, iron, .35), S, .5)
			soft(Vector3(x, .04, 0), Vector3(.13, .08, .68), tone(sea, iron, .35), S, .6)
		var pegs := fixture_box("Racket board")
		on(pegs)
		frame = frame * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
		soft(Vector3(0, .81, -.05), Vector3(2.8, 1.72, .08), worktop, S, .6)
		_rect(-1.3, 1.3, .06, 1.56, -.006, tone(sea_light, cream, .4))
		for x in [-.9, -.3, .3, .9]:
			raised(x, 1.28, -.006, .07, .07, .03, brass, .02)
		var rail := fixture_box("Shirt rail")
		on(rail)
		pipe([Vector3(-1.5, .02, 0), Vector3(1.5, .02, 0)], .022, brass, 6)
		for x in [-1.4, 0.0, 1.4]:
			pipe([Vector3(x, .02, 0), Vector3(x, -.02, .17)], .02, brass, 5)
		var bin := fixture_box("Tennis ball bin")
		on(bin)
		crate(bin.size, worktop, 2))
	for m in words("mirror"):
		redo(m, "mirror", func(s: Vector3) -> void:
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, s.z * .5 - .05))
			_arch(Vector3(0, 0, .03), s.x * .5 + .04, s.y - s.x * .5, s.x * .5, worktop)
			_arch(Vector3(0, .07, .05), s.x * .5 - .04, s.y - s.x * .5 - .06, s.x * .5 - .06, hexm(Palette.SKY, Palette.accent("sky", 0), .35))
			_quad([Vector3(-.25, .5, .06), Vector3(-.12, .5, .06), Vector3(.24, 1.5, .06), Vector3(.11, 1.5, .06)], Vector3(0, 0, 1), white))
	var bench: Node3D = room.get_node("Bench")
	redo(bench, "bench", func(s: Vector3) -> void:
		soft(Vector3(0, s.y - .08, 0), Vector3(s.x, .17, s.z), clay, M, .9)
		plain(Vector3(0, s.y - .19, 0), Vector3(s.x - .08, .06, s.z - .06), worktop)
		for x in [-1.0, 1.0]:
			for z in [-1.0, 1.0]:
				disc(Vector3(x * (s.x * .5 - .14), .14, z * (s.z * .5 - .1)), Vector3(.07, .28, .07), wood, 6, 1.3))

func _islands() -> void:
	piece("Display tables", func() -> void:
		for title in ["Skate table", "Running shoe table", "Dumbbell table", "Shorts table"]:
			var old := fixture_box(title)
			on(old)
			table_in(old.size, worktop, wood)
		for title in ["Ball bin 1", "Ball bin 2"]:
			var old := fixture_box(title)
			on(old)
			crate(old.size, worktop, 2)
		var steps := fixture_box("Sneaker display")
		on(steps)
		soft(Vector3(0, .25, 0), Vector3(2.6, .5, 1.4), tone(sage, cream, .25), S, .2)
		soft(Vector3(0, .505, 0), Vector3(2.66, .035, 1.46), worktop, S, .5)
		soft(Vector3(0, .62, .3), Vector3(2.4, .2, .7), tone(sage, cream, .25), S, .4)
		soft(Vector3(0, .73, .3), Vector3(2.46, .035, .76), worktop, S, .5)
		var bike := fixture_box("Bike display")
		on(bike)
		soft(Vector3(0, .08, 0), Vector3(1.4, .16, 2.6), worktop, S, .5)
		_mat(1.24, 2.44, .2, .187, sage)
		var rail := fixture_box("Jacket rail")
		on(rail)
		pipe([Vector3(0, .02, -1.3), Vector3(0, 1.42, -1.3), Vector3(0, 1.55, -1.17), Vector3(0, 1.55, 1.17), Vector3(0, 1.42, 1.3), Vector3(0, .02, 1.3)], .026, brass, 6)
		for z in [-1.3, 1.3]:
			soft(Vector3(0, .035, z), Vector3(.62, .07, .12), worktop, S, .7))
	redo(room.get_node("Weight bench"), "weight bench", func(s: Vector3) -> void:
		puff(Vector3(0, s.y - .08, 0), Vector3(.44, .17, s.z), clay, M, .8)
		for z in [-.45, .45]:
			disc(Vector3(0, .22, z), Vector3(.08, .44, .08), iron, 7)
			soft(Vector3(0, .04, z), Vector3(s.x, .07, .12), iron, S, .7))

# ------------------------------------------------------------------------------- the winter lodge

func _pine(x: float, y: float, z: float, h: float, tint: String) -> void:
	for k in 3:
		var w := h * (.36 - .08 * k)
		var b := y + h * (.12 + .24 * k)
		_quad([Vector3(x - w, b, z + k * .002), Vector3(x + w, b, z + k * .002), Vector3(x, b + h * .4, z + k * .002)], Vector3(0, 0, 1), tone(tint, white, .12 * k))

func _peak(x: float, half: float, y0: float, y1: float, z: float, tint: String) -> void:
	_quad([Vector3(x - half, y0, z), Vector3(x + half, y0, z), Vector3(x + half * .12, y1, z), Vector3(x - half * .06, y1 + .02, z)], Vector3(0, 0, 1), tint)
	# Snow cap with a zigzag hem and a shaded side.
	var t := .34
	var a := Vector3(x - half * lerpf(.06, 1.0, t), lerpf(y1, y0, t), z + .005)
	var b := Vector3(x + half * lerpf(.12, 1.0, t), lerpf(y1, y0, t), z + .005)
	var top := Vector3(x + half * .03, y1 + .02, z + .005)
	for k in 4:
		var p := a.lerp(b, k / 4.0)
		var q := a.lerp(b, (k + 1) / 4.0)
		var low := (p + q) * .5 - Vector3(0, (y1 - y0) * (.12 if k % 2 == 0 else .06), 0)
		_quad([p, low, q, top], Vector3(0, 0, 1), white if k < 3 else tone(white, sky, .3))

func _lodge() -> void:
	piece("Mountain wall", func() -> void:
		wall(Vector3(95.9, F, hi.z), SOUTH)
		# x here runs towards -X: 4.5 = town x 91.4.
		for k in 4:
			_rect(-4.5, 4.5, 1.0 + k * .87, 1.0 + (k + 1) * .87, .008, tone(tone(sky, cream, .25), ice, 1.0 - k / 3.4))
		_dot(Vector3(2.9, 3.75, .014), .36, tone(butter, white, .4))
		_peak(-2.7, 2.2, .9, 3.3, .016, tone(sea_light, ice, .45))
		_peak(3.0, 1.9, .9, 2.95, .017, tone(sea_light, ice, .45))
		_peak(.35, 2.9, .9, 4.0, .026, tone(sea, tone(cobalt, ice, .45), .5))
		_hill(-4.5, 4.5, 0.0, 1.35, .036, .6, ice)
		_hill(-4.5, 4.5, 0.0, 1.0, .042, 2.6, white)
		for p in [[-4.1, .95, 1.3], [-3.5, 1.05, .95], [4.15, .95, 1.4], [3.55, 1.05, 1.0], [-1.75, 1.15, .8], [1.9, 1.15, .75]]:
			_pine(p[0], p[1], .046, p[2], hexm(Palette.LEAF_DARK, Palette.INK_SOFT, .55))
		_rect(-4.5, 4.5, 0, .5, .05, tone(white, ice, .5))
		# Timber frame: posts, a cross beam and two braces, snow on the beam.
		for x in [-4.5, 4.5]:
			raised(x, 2.2, 0, .28, 4.4, .2, wood, .05)
		rail(-4.64, 4.64, 4.12, .3, 0, .26, wood)
		for side in [-1.0, 1.0]:
			_quad([Vector3(side * 4.4, 3.1, .15), Vector3(side * 4.4, 2.86, .15), Vector3(side * 3.45, 3.97, .15), Vector3(side * 3.7, 3.97, .15)], Vector3(0, 0, 1), worktop)
		for k in 9:
			var x := -4.2 + k * 1.05
			soft(Vector3(x, 4.29, .14), Vector3(1.12, .09 + .05 * (k % 3), .3), white, M, .95))
	piece("Lodge fittings", func() -> void:
		var old := fixture_box("Winter accessory shelves")
		on(old)
		unit(old.size, [.55, 1.15, 1.75], worktop, tone(sea_light, cream, .4))
		var skis := fixture_box("Ski rack")
		on(skis)
		soft(Vector3(0, .1, -.02), Vector3(1.76, .2, .36), worktop, S, .5)
		soft(Vector3(0, 1.6, .12), Vector3(1.76, .1, .1), worktop, S, .6)
		for x in [-.82, .82]:
			soft(Vector3(x, .86, .1), Vector3(.09, 1.72, .14), wood, S, .6)
		var poles := fixture_box("Pole bin")
		on(poles)
		turn(Vector3.ZERO, [Vector2(.2, 0), Vector2(.25, .05), Vector2(.24, .58), Vector2(.27, .6), Vector2(.27, .65), Vector2(.21, .65), Vector2(.2, .1), Vector2(0, .1)], worktop, 12)
		for y in [.16, .46]:
			turn(Vector3(0, y, 0), [Vector2(.253, 0), Vector2(.262, .02), Vector2(.262, .06), Vector2(.25, .08)], brass, 12)
		var boards_box := fixture_box("Snowboard wall")
		on(boards_box)
		for x in [-.62, 0.0, .62]:
			soft(Vector3(x, .02, .03), Vector3(.34, .06, .14), worktop, S, .6)
			soft(Vector3(x, 1.45, .04), Vector3(.12, .06, .1), worktop, S, .6))
	# Snow drifts instead of the flat white board: a soft field with a wavy front.
	ground("Snow", func() -> void:
		frame = Transform3D.IDENTITY
		for layer in [[.036, 0.0, tone(ice, sky, .12)], [.046, .16, white]]:
			for k in 11:
				var a := 91.4 + k * .8
				var hem := func(x): return 251.95 + sin(x * 2.1) * .13 + sin(x * .9) * .1 + layer[1]
				_quad([Vector3(a, F + layer[0], hem.call(a)), Vector3(a + .8, F + layer[0], hem.call(a + .8)), Vector3(a + .8, F + layer[0], hi.z), Vector3(a, F + layer[0], hi.z)], Vector3.UP, layer[2], M))

# ------------------------------------------------------------------------------- checkout and signs

func _checkout() -> void:
	redo(room.get_node("Checkout counter"), "counter", func(s: Vector3) -> void:
		# Customers stand on the +x side.
		plain(Vector3(0, .06, 0), Vector3(s.x - .2, .12, s.z - .16), tone(sea, iron, .25))
		plain(Vector3(0, s.y * .5, 0), Vector3(s.x - .1, s.y - .1, s.z - .1), sea)
		soft(Vector3(0, s.y - .035, 0), Vector3(s.x + .06, .07, s.z + .04), worktop, S, .7)
		for side in [1.0, -1.0]:
			frame = Transform3D(Basis(Vector3.UP, side * PI / 2), Vector3.ZERO)
			for k in 4:
				front(-1.17 + k * .78, .56, s.x * .5 - .05, .72, .8, sea, sea_light))
	redo(room.get_node("Cash register"), "register", func(s: Vector3) -> void:
		soft(Vector3(0, .07, 0), Vector3(s.x, .13, s.z - .04), cream, S, .6)
		soft(Vector3(0, .16, .04), Vector3(s.x - .06, .07, s.z * .55), tone(cream, stone, .4), S, .6)
		soft(Vector3(.03, s.y - .11, -.1), Vector3(s.x * .8, .22, .06), sea, S, .7)
		frame = Transform3D(Basis(Vector3.UP, PI), Vector3(.03, s.y - .11, -.132))
		_rect(-s.x * .34, s.x * .34, -.08, .08, .0, ice))
	piece("Checkout wall", func() -> void:
		var old := fixture_box("Checkout feature wall")
		on(old)
		frame = frame * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, old.size.z * .5))
		_rect(-2.05, 2.05, 1.1, 2.66, .05, tone(sage, cream, .12))
		rail(-2.1, 2.1, 2.7, .1, .0, .32, worktop, true)
		for x in [-2.05, 2.05]:
			raised(x, 1.88, 0, .1, 1.6, .3, worktop)
		for y in [1.45, 1.95, 2.45]:
			rail(-1.98, 1.98, y - .08 - .025, .05, .02, .28, worktop))

func _signs() -> void:
	var tints := {"OUTDOOR": sage, "AIRE LIBRE": sage, "FITNESS": clay, "EJERCICIO": clay, "BALLS": sea, "BALONES": sea, "RUNNING": clay, "CORRER": clay, "RACKETS": sea, "RAQUETAS": sea,
		"APPAREL": rose, "ROPA": rose, "CHECKOUT": sea, "CAJA": sea}
	for title in ["Poster basketball", "Poster soccer", "Poster fitness", "Poster court", "Poster tennis"]:
		fixture_box(title)
	for node in room.get_children():
		if node is Node3D and node.get_child_count() == 1 and str(node.get_meta("word_key", "")) == "" and not views(node).is_empty() and shape_of(node).size.x > 12 and town_at(node).y > 4:
			strip(node)
	piece("Signs", func() -> void:
		for node in room.get_children():
			if str(node.name).ends_with(" hanging sign"):
				var old := strip(node)
				var label: Label3D = node.find_children("*", "Label3D", true, false)[0]
				sign_board(AABB(old.at - Vector3(old.size.x * .5, 0, 0), Vector3(old.size.x, .5, 0)), tints.get(label.text, tone(cobalt, cream, .15)))
			elif str(node.name).ends_with(" sign board"):
				var label: Label3D = node.find_children("*", "Label3D", true, false)[0]
				wall_sign(label, tints.get(label.text, tone(cobalt, cream, .15)), .1))
	sweep([[89.88, 1.13, 251.36, 90.42, 1.18, 252.14, "2d2f3a"]])
	piece("Till tray", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(90.15, 1.155, 251.75))
		plain(Vector3.ZERO, Vector3(.5, .03, .7), worktop)
		for side in [-1.0, 1.0]:
			plain(Vector3(side * .25, .015, 0), Vector3(.03, .06, .73), wood)
			plain(Vector3(0, .015, side * .35), Vector3(.5, .06, .03), wood))
	piece("Corner plant", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(102.5, F, 253.5))
		crate(Vector3(.74, .55, .74), worktop, 2)
		plain(Vector3(0, .47, 0), Vector3(.66, .04, .66), wood)
		leafy(Vector3(0, .48, 0), 1.25, "", 8))
	piece("Pennants", func() -> void:
		for z in [235.0, 247.0]:
			pennants(Vector3(89.4, 4.42, z), Vector3(102.6, 4.42, z), [clay, cream, sea, butter, sage]))
	piece("Pictures", func() -> void:
		for p in [[Vector3(100.6, 2.35, lo.z), N, "hills", 1.7, 1.25], [Vector3(91.4, 2.35, lo.z), N, "sea", 1.7, 1.25], [Vector3(hi.x, 2.0, 240.4), E, "shapes", 1.2, 1.2], [Vector3(lo.x, 2.75, 241.4), W, "hills", 1.0, .75]]:
			wall(p[0], p[1])
			art_print(p[2], p[3], p[4])
		# Behind the hoop: a big ball in the court's colours.
		wall(Vector3(hi.x, 2.55, 249.6), E)
		_dot(Vector3(0, 0, .02), .62, clay, 24)
		_rect(-.6, .6, -.012, .012, .026, tone(clay, iron, .5))
		_rect(-.012, .012, -.6, .6, .026, tone(clay, iron, .5)))
