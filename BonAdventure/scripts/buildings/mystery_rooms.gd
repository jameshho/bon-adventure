extends "res://scripts/buildings/homes_kit.gd"
## The Mystery House's hall and star room redrawn (23 Dec 2026, user: "all the interiors actually need a
## upgrade for consistency and better looks"; docs/evidence/homes-looks-20261223). Used once by the
## mystery step `soft_rooms`. Town coordinates; the floor is .62, the endless rooms' -11.
## Doors, plaques, posters, the floor star and the minigame's places are not touched.
const F := .62
const TWIN_F := -11.0
var plum := Color("6c569c").lerp(Palette.STONE, .1)
var plum_hex := plum.to_html(false)
var plum_deep := plum.lerp(Palette.IRON, .4).to_html(false)
var lilac := hexm(plum, Palette.WHITEWASH, .45)
var oak := hexm(Palette.WOOD, Palette.CREAM, .3)
var oak_dark := hexm(Palette.WOOD, Palette.WOOD_DARK, .35)
var night := "2a3566"
var moon := hexm(Palette.SUN, Palette.CREAM, .5)
var teal := hexm(Palette.INK_SOFT, Palette.STONE, .25)
var rose := hexm(Palette.PIG, Palette.CORAL_LIGHT, .35)

func build(the_town: Node3D, main) -> void:
	start(the_town, main, the_town.get_node("MysteryHouse"), "Soft mystery")
	shell()
	together("Soft furniture", func() -> void:
		hall_pieces()
		star_room_pieces())
	hall()
	star_room()
	slim(18)
	done("MYSTERY soft rooms")

## Floors in quiet lilac stone and warm wood, walls a softer lavender, plum boards round both rooms and
## the endless ones behind the doors (they must look like the star room).
func shell() -> void:
	var walls := {"c4b0e8": Color("c4b0e8").lerp(Palette.CREAM, .3)}
	var stone := {"dff3f4": Color("c4b0e8").lerp(Palette.CREAM, .66)}
	print("  walls ", retint(part, walls), " floors ", retint(part, stone), " hall floor ", retint(part.get_node("Shell/Hall floor"), {"f2e6cf": Color(hexm(Palette.WOOD, Palette.CREAM, .52))}))
	print("  merged walls ", repaint([113, -12, 68, 160, 8, 96], walls), " floors ", repaint([113, -12, 68, 160, 8, 96], stone))
	for k in Geo.HALL_WALLS.size() - 1:
		var x0: float = 131.0 + Geo.HALL_WALLS[k] + Geo.WALL
		var x1: float = 131.0 + Geo.HALL_WALLS[k + 1]
		piece_under(part.get_node(Geo.ENDLESS + "/Endless room %d" % (k + 1)), "Endless boards", func() -> void:
			dado_room(x0, x1 - .3, 70.46, 93.54, TWIN_F, .98, plum, oak, [["x0", 82.0, 20.0], ["x1", 82.0, 20.0]], false, .62))

const Geo := preload("res://scripts/buildings/mystery.gd")

func hall() -> void:
	# The runner keeps its two boxes in the calmer plum and gold; its stars are in the shared mesh.
	print("  runner ", retint(part.get_node("Hall"), {"6b3fb0": plum, "e2b54e": Color(moon)}, ["Runner", "@Node3D"]))

func hall_pieces() -> void:
	piece("Hall boards", func() -> void:
		dado_room(116.4, 125.8, 70.4, 93.6, F, .98, plum, oak, [["x0", 82.0, 1.85], ["x1", 82.0, 2.35]], false, .62)
		var joint := hexm(Palette.WOOD, Palette.CREAM, .36)
		frame = Transform3D.IDENTITY
		for k in range(1, 23):
			var z := 70.4 + k
			for run in [[116.42, 125.78]]:
				if z > 80.8 and z < 83.2: continue
				_quad([Vector3(run[0], F + .004, z - .01), Vector3(run[1], F + .004, z - .01), Vector3(run[1], F + .004, z + .01), Vector3(run[0], F + .004, z + .01)], Vector3.UP, joint))
	piece("Runner stars", func() -> void:
		for k in 5: _star(Vector3(117.4 + k * 1.8, F + .026, 82), [.34, .2][k % 2], moon))
	# Velvet curtains frame the arch into the star room.
	for spec in [[125.7, -1.0, 2.3, 5.35]]:
		piece("Hall curtains", func() -> void:
			wall(Vector3(spec[0], F, 82), Vector2(spec[1], 0))
			_curtains(spec[2], spec[3], .5, plum.lerp(Palette.PIG, .1)))
	# A console on both sides of the arch: moon mirror, crystal, books, a candle.
	for z in [75.6, 88.4]:
		piece("Hall console", func() -> void:
			wall(Vector3(125.78, F, z), Vector2(-1, 0))
			_console()
			_moon(Vector3(0, 2.55, .05), .72))
		block(Vector3(125.2, F, z - .95), Vector3(125.8, F + 1.0, z + .95))
	# Leafy plants in the places of the old pots with ball flowers.
	for node in part.get_node("Hall").get_children():
		if not node is Node3D or not node.get_children().any(func(n): return String(n.name).begins_with("Flower")): continue
		var box := boxed(node)
		strip(node)
		piece("Hall plant", func() -> void:
			frame = Transform3D.IDENTITY
			leafy(Vector3(box.get_center().x, F, box.get_center().z), 1.6, lilac))
	# Paper star lamps over the runner (painted, no light of their own).
	for x in [118.6, 121.0, 123.4]:
		piece("Star lamp", func() -> void:
			frame = Transform3D.IDENTITY
			pipe([Vector3(x, 6.08, 82), Vector3(x, 4.75, 82)], .015, brass, 4)
			_star_lamp(Vector3(x, 4.4, 82), .36))

func star_room() -> void:
	# The fortune table in a long draped cloth with a gold hem; the crystal ball stays a ball, only lighter.
	var table: Node3D = part.get_node("MysteryRoom/Fortune table")
	redraw(table, func() -> void:
		frame = Transform3D(Basis.IDENTITY, -base + Vector3(129.4, F, 74.7))
		var around := 14
		for i in around:
			var a := TAU * i / around
			var b := TAU * (i + 1) / around
			var ra: float = [.98, .86][i % 2]
			var rb: float = [.86, .98][i % 2]
			var p := Vector3(cos(a), 0, sin(a))
			var q := Vector3(cos(b), 0, sin(b))
			var out := (p + q).normalized()
			_quad([p * ra + Vector3.UP * .03, q * rb + Vector3.UP * .03, q * .8 + Vector3.UP * .82, p * .8 + Vector3.UP * .82], out, plum_hex if i % 2 == 0 else plum_deep)
			_quad([p * (ra + .004) + Vector3.UP * .03, q * (rb + .004) + Vector3.UP * .03, q * (rb - .006) + Vector3.UP * .1, p * (ra - .006) + Vector3.UP * .1], out, moon)
		_quad(range(around).map(func(i): return Vector3(cos(TAU * i / around) * .8, .82, sin(TAU * i / around) * .8)), Vector3.UP, lilac)
		_star(Vector3(0, .826, 0), .62, moon)
		disc(Vector3(0, .87, 0), Vector3(.46, .1, .46), brass, 14, .7), ["Crystal ball"])
	for view: MeshInstance3D in views(table):
		if String(view.name) == "Crystal ball" and view.mesh is SphereMesh:
			var ball_mesh: SphereMesh = view.mesh.duplicate()
			ball_mesh.radial_segments = 20
			ball_mesh.rings = 10
			view.mesh = ball_mesh

func star_room_pieces() -> void:
	piece("Star room boards", func() -> void:
		dado_room(126.26, 141.6, 70.46, 93.54, F, .98, plum, oak, [["x0", 82.0, 2.35], ["x1", 82.0, 20.0]], false, .62))
	piece("Fortune rug", func() -> void:
		frame = Transform3D.IDENTITY
		round_rug(Vector3(129.4, F, 74.7), [[4.2, plum_deep], [3.95, moon], [3.85, plum_hex]]))
	# Curtains on every window, a low case of books and potions under the two nearest the hall.
	for side in [[70.46, 1.0], [93.54, -1.0]]:
		# (Not the window by the doors: the endless rooms have none there.)
		for x in [130.0, 135.0]:
			piece("Star room curtains", func() -> void:
				wall(Vector3(x, F, side[0]), Vector2(0, side[1]))
				_curtains(.78, 4.12, .42, plum, 1.42))
		for x in [135.0]:
			piece("Potion shelf", func() -> void:
				wall(Vector3(x, F, side[0]), Vector2(0, side[1]))
				_potions(int(x)))
			block(Vector3(x - 1.15, F, minf(side[0], side[0] + side[1] * .46)), Vector3(x + 1.15, F + 1.2, maxf(side[0], side[0] + side[1] * .46)))
	# A telescope on its tripod, looking up at the dome.
	piece("Telescope", func() -> void:
		wall(Vector3(128.0, F, 91.4), Vector2(1, -1).normalized())
		for k in 3:
			var a := TAU * k / 3.0 + .5
			pipe([Vector3(cos(a) * .55, 0, sin(a) * .55), Vector3(0, 1.25, 0)], .04, oak, 5)
		ball(Vector3(0, 1.3, 0), Vector3(.2, .2, .2), brass, 8)
		var dir := Vector3(0, .62, .78).normalized()
		var tilt := Vector3(acos(dir.y), 0, 0)
		disc(Vector3(0, 1.42, 0) + dir * .3, Vector3(.3, 1.15, .3), night, 9, 1.12, tilt)
		disc(Vector3(0, 1.42, 0) + dir * .9, Vector3(.38, .12, .38), brass, 9, 1.0, tilt)
		disc(Vector3(0, 1.42, 0) - dir * .3, Vector3(.24, .1, .24), brass, 7, 1.0, tilt)
		disc(Vector3(0, 1.42, 0) - dir * .42, Vector3(.16, .2, .16), night, 7, 1.0, tilt))
	block(Vector3(127.55, F, 90.95), Vector3(128.45, F + 1.8, 91.85))

func _star(c: Vector3, r: float, tint: String) -> void:
	for k in 5:
		var a := TAU * k / 5.0 - PI * .5
		var u := Vector3(cos(a), 0, sin(a))
		var p := Vector3(cos(a - PI / 5.0), 0, sin(a - PI / 5.0)) * r * .42
		var q := Vector3(cos(a + PI / 5.0), 0, sin(a + PI / 5.0)) * r * .42
		_quad([c, c + p, c + u * r, c + q], Vector3.UP, tint)

## Two tied-back curtains either side of an opening `half` wide, on a brass rail at `top`.
func _curtains(half: float, top: float, wide: float, tint: Color, low := .06) -> void:
	var a := tint.to_html(false)
	var b := tint.lerp(Palette.WHITEWASH, .14).to_html(false)
	pipe([Vector3(-half - wide - .06, top, .14), Vector3(half + wide + .06, top, .14)], .03, brass, 5)
	for s in [-1.0, 1.0]:
		ball(Vector3(s * (half + wide + .1), top, .14), Vector3(.12, .12, .12), brass, 6)
		var tie := lerpf(low, top, .38)
		var folds := 4
		for k in folds:
			var u0 := k / float(folds)
			var u1 := (k + 1) / float(folds)
			var z0 := .1 + (.07 if k % 2 == 0 else 0.0)
			var z1 := .1 + (0.0 if k % 2 == 0 else .07)
			# Rows: bottom, tie, top; the tie draws the cloth to its outer edge.
			var rows := [[low, 0.0, .86], [tie, .34, .62], [top, 0.0, 1.0]]
			for j in 2:
				var lo: Array = rows[j]
				var hi: Array = rows[j + 1]
				var p := func(row: Array, u: float, z: float) -> Vector3: return Vector3(s * (half + wide - (row[1] * .3 + u * row[2]) * wide), row[0], z)
				var n := Vector3(s * (.5 if k % 2 == 0 else -.5), 0, 1).normalized()
				_quad([p.call(lo, u0, z0), p.call(lo, u1, z1), p.call(hi, u1, z1), p.call(hi, u0, z0)], n, a if k % 2 == 0 else b)
		soft(Vector3(s * (half + wide * .62), tie, .14), Vector3(wide * .72, .08, .16), moon, S, .8)

func _console() -> void:
	puff(Vector3(0, .9, .28), Vector3(1.9, .09, .52), oak, S, .7)
	plain(Vector3(0, .76, .27), Vector3(1.7, .18, .42), plum_hex)
	for x in [-.42, .42]:
		plain(Vector3(x, .76, .49), Vector3(.74, .13, .02), lilac)
		ball(Vector3(x, .76, .515), Vector3(.05, .05, .05), brass, 4)
	for x in [-.8, .8]:
		for z in [.1, .44]: disc(Vector3(x, .34, z), Vector3(.075, .68, .075), oak, 5, 1.4)
	plain(Vector3(0, .2, .27), Vector3(1.6, .05, .36), oak)
	for k in 3: plain(Vector3(-.5, .27 + k * .085, .27), Vector3(.42 - k * .04, .07, .28), [teal, rose, plum_deep][k])
	disc(Vector3(.45, .4, .27), Vector3(.3, .32, .3), teal, 7, .7)
	disc(Vector3(-.55, .98, .28), Vector3(.24, .08, .24), brass, 7, .7)
	ball(Vector3(-.55, 1.13, .28), Vector3(.27, .27, .27), hexm(Palette.accent("sky", 0), Palette.WHITEWASH, .45), 7)
	for k in 3:
		disc(Vector3(.35 + k * .17, 1.02 + k * .035, .26), Vector3(.09, .16 + k * .07, .09), white, 5)
		ball(Vector3(.35 + k * .17, 1.14 + k * .07, .26), Vector3(.035, .07, .035), moon, 5)

## A round night-blue picture with a crescent moon and stars in a brass ring, on the wall frame.
func _moon(c: Vector3, r: float) -> void:
	var ring := func(a: float, z: float, tint: String) -> void:
		_quad(range(24).map(func(i): return c + Vector3(cos(TAU * i / 24) * a, sin(TAU * i / 24) * a, z)), Vector3(0, 0, 1), tint)
	ring.call(r, 0.0, brass)
	ring.call(r * .9, .008, night)
	ring.call(r * .56, .016, moon)
	_quad(range(20).map(func(i): return c + Vector3(r * .2 + cos(TAU * i / 20) * r * .46, r * .1 + sin(TAU * i / 20) * r * .46, .024)), Vector3(0, 0, 1), night)
	for spec in [[.42, .3, .1], [.2, -.16, .07], [.52, -.2, .06], [-.2, .68, .05], [.1, .42, .05]]:
		for k in 5:
			var a := TAU * k / 5.0 + PI * .5
			var s: float = r * spec[2]
			var at := c + Vector3(r * spec[0], r * spec[1], .03)
			_quad([at, at + Vector3(cos(a - .63), sin(a - .63), 0) * s * .42, at + Vector3(cos(a), sin(a), 0) * s, at + Vector3(cos(a + .63), sin(a + .63), 0) * s * .42], Vector3(0, 0, 1), moon)

func _star_lamp(c: Vector3, r: float) -> void:
	for face in [-1.0, 1.0]:
		for k in 5:
			var a := TAU * k / 5.0 + PI * .5
			var tip := c + Vector3(0, sin(a), cos(a)) * r
			var p := c + Vector3(0, sin(a - PI / 5), cos(a - PI / 5)) * r * .5
			var q := c + Vector3(0, sin(a + PI / 5), cos(a + PI / 5)) * r * .5
			var mid := c + Vector3(face * r * .36, 0, 0)
			_quad([mid, p, tip], (Vector3(face, 0, 0) + (p - c)).normalized(), moon)
			_quad([mid, tip, q], (Vector3(face, 0, 0) + (q - c)).normalized(), hexm(Color(moon), Palette.WHITEWASH, .4))

func _potions(seed_value: int) -> void:
	plain(Vector3(0, .06, .22), Vector3(2.2, .12, .4), oak_dark)
	plain(Vector3(0, .62, .03), Vector3(2.2, 1.1, .04), plum_deep)
	for x in [-1.1, 0.0, 1.1]: plain(Vector3(x, .62, .23), Vector3(.07, 1.06, .42), oak)
	plain(Vector3(0, .62, .22), Vector3(2.2, .05, .4), oak)
	puff(Vector3(0, 1.17, .23), Vector3(2.36, .09, .52), oak, S, .7)
	books(-1.04, -.06, .13, .36, BOOK_TINTS[0], seed_value, .4)
	books(.06, .7, .65, .36, BOOK_TINTS[0], seed_value + 3, .4)
	for k in 4:
		var row: Array = [[-.85, .65], [-.45, .65], [.92, .65], [.35, .13], [.8, .13]][k]
		_bottle(Vector3(row[0], row[1], .24), .3 + .04 * (k % 3), [teal, rose, honey_glass(), lilac][k % 4], k % 2 == 0)
	for k in 3: _bottle(Vector3(-.75 + k * .3, 1.21, .24), [.34, .26, .4][k], [rose, teal, honey_glass()][k], k != 1)
	disc(Vector3(.62, 1.25, .24), Vector3(.22, .07, .22), brass, 9, .7)
	ball(Vector3(.62, 1.4, .24), Vector3(.26, .26, .26), lilac, 7)

func honey_glass() -> String: return hexm(Palette.SUN, Palette.CREAM, .3)

func _bottle(at: Vector3, h: float, tint: String, wide: bool) -> void:
	if wide: ball(at + Vector3(0, h * .32, 0), Vector3(h * .62, h * .64, h * .62), tint, 6)
	else: disc(at + Vector3(0, h * .32, 0), Vector3(h * .5, h * .64, h * .5), tint, 6, .8)
	disc(at + Vector3(0, h * .74, 0), Vector3(h * .16, h * .32, h * .16), tint, 5)
	plain(at + Vector3(0, h * .94, 0), Vector3(h * .16, h * .12, h * .16), oak)
