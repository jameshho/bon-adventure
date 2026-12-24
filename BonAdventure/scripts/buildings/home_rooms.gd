extends "res://scripts/buildings/homes_kit.gd"
## The home's kitchen, bathrooms, bedrooms, study and garage redrawn (23 Dec 2026, user: "all the interiors
## actually need a upgrade for consistency and better looks"; docs/evidence/homes-looks-20261223). Used
## once by the home step `soft_rooms`. The living room and its plain wood floor stay.
## Town coordinates; floor .03, wall faces .09 from the wall lines, ceiling 7.2.
const F := .03
const PLANTS := [[14.5, 27.2], [-10.05, 41.0], [-10.3, 25.2], [25.3, 26.7], [19.6, 43.6], [18.6, 51.4], [25.5, 42.4]]

var mist := hexm(Palette.accent("sky", 0).lerp(Palette.STONE, .35), Palette.INK_SOFT, .26)
var mist_light := hexm(Palette.accent("sky", 0).lerp(Palette.STONE, .3), Palette.WALL_CREAM, .35)
var oak := hexm(Palette.WOOD, Palette.CREAM, .3)
var stone_top := hexm(Palette.WHITEWASH, Palette.STONE, .14)
var lemon := hexm(Palette.SUN, Palette.CREAM, .3)

func build(the_town: Node3D, main) -> void:
	start(the_town, main, the_town.get_node("RelocatedSites/Home"), "Soft rooms")
	sea = mist
	sea_light = mist_light
	even_floor("dcb98c", [[-11, 26.09, 26.0, 45.91], [6.0, 43.0, 26.0, 51.95], [-11, 17.05, -2.5, 25.95]])
	for p in PLANTS:
		clear([[p[0] - .45, -.01, p[1] - .45, p[0] + .45, 1.6, p[1] + .45]], ["2f8a3a", "fbf5ea"])
	kitchen()
	for spec in [["Family", Rect2(-10.91, 32.09, 5.82, 7.82), Color("e9c56c"), [["x1", 38.5, 1.08]]],
			["Suite", Rect2(-10.91, 26.09, 5.82, 5.82), Palette.INK_SOFT, [["z0", -8.0, 1.08]]],
			["East", Rect2(18.49, 36.59, 7.42, 6.32), Color("a58bc4"), [["x0", 39.5, 1.08]]]]:
		bathroom(spec[0], spec[1], spec[2], spec[3])
	bedrooms()
	study()
	garage()
	piece("House plants", func() -> void:
		for p in PLANTS:
			leafy(Vector3(p[0], F, p[1]), 1.45, white))
	slim()
	done("HOME soft rooms")

# ------------------------------------------------------------------------------- kitchen

func kitchen() -> void:
	clear([[14.9, 1.22, 34.6, 15.6, 1.36, 36.3]])   # burners and the pan's handle
	planes = [[0, 15.91, 1.0], [1, F, -1.0], [1, 7.17, 1.0]]
	var home := part
	var face := Vector2(-1, 0)
	var o := Vector3(15.91, F, 36.3)      # +x along the wall is town +z
	# Cupboards: the word "cabinet" keeps its box, drawn as seven soft fronts.
	redraw(home.get_node("Kitchen cabinetry"), func() -> void:
		wall(o, face)
		plain(Vector3(0, .06, .55), Vector3(6.9, .12, .98), stone)
		plain(Vector3(0, .62, .57), Vector3(7.0, 1.02, 1.12), mist)
		for k in 7:
			if k == 2 or k == 3: continue    # the cooker
			var x := -3.05 + k * 1.0167 - .05 + (.05 if k > 3 else 0.0)
			_front(x, .82, .96, .26, 1.14, true)
			_front(x, .14, .47, .66, 1.14, false, 1.0, -.2375)
			_front(x, .14, .47, .66, 1.14, false, -1.0, .2375))
	redraw(home.get_node("Stone worktop"), func() -> void:
		wall(o, face)
		soft(Vector3(-2.555, 1.155, .62), Vector3(2.24, .08, 1.26), stone_top, S, .7)
		soft(Vector3(1.86, 1.155, .62), Vector3(3.64, .08, 1.26), stone_top, S, .7))
	# The cooker: a cobalt range between the cupboards, black top, four burners.
	redraw(home.get_node("Oven front"), func() -> void:
		wall(Vector3(15.91, F, 35.6), face)
		puff(Vector3(0, .62, .62), Vector3(1.42, 1.1, 1.24), cobalt, S, .2)
		var light := hexm(Color(cobalt), Palette.accent("sky", 0), .24)
		soft(Vector3(0, .5, 1.235), Vector3(1.24, .62, .06), light, S, .7)
		soft(Vector3(0, .47, 1.262), Vector3(.9, .34, .03), hexm(Palette.TERRACOTTA, Palette.IRON, .6), S, .7)
		soft(Vector3(0, .38, 1.27), Vector3(.74, .1, .03), hexm(Palette.TERM, Palette.SUN, .35), S, .9)
		pipe([Vector3(-.5, .74, 1.25), Vector3(-.46, .74, 1.33), Vector3(.46, .74, 1.33), Vector3(.5, .74, 1.25)], .024, brass, 5)
		for k in 5:
			disc(Vector3(-.48 + k * .24, .98, 1.26), Vector3(.11, .07, .11), cream, 9, .85, Vector3(PI / 2, 0, 0)))
	redraw(home.get_node("Cooktop"), func() -> void:
		wall(Vector3(15.91, F, 35.6), face)
		soft(Vector3(0, 1.185, .63), Vector3(1.44, .07, 1.28), iron, S, .6)
		for x in [-.36, .36]:
			for z in [.38, .9]:
				kit.ring(frame * Vector3(x, 1.226, z), Vector3(.4, .03, .4), hexm(Palette.IRON, Palette.STONE, .35), S, Vector3.ZERO, .7, 12))
	redraw(home.get_node("Frying pan"), func() -> void:
		wall(Vector3(15.25, 1.27, 35.24), face)
		turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.17, 0), Vector2(.215, .07), Vector2(.2, .07), Vector2(.16, .02), Vector2(0, .02)], iron, 14)
		soft(Vector3(-.12, .06, .3), Vector3(.05, .035, .3), wood, S, .8, Vector3(0, -.35, 0)))
	# Small things on the worktop: the same places, real shapes.
	for spec in [["Salt shaker", white], ["Pepper shaker", hexm(Palette.WOOD_DARK, Palette.IRON, .3)]]:
		redraw(home.get_node(spec[0]), func() -> void:
			wall(at_town(home.get_node(spec[0])).origin - Vector3(0, .07, 0), face)
			turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.05, 0), Vector2(.055, .04), Vector2(.038, .1), Vector2(0, .1)], spec[1], 10)
			ball(Vector3(0, .12, 0), Vector3(.085, .07, .085), brass, 7))
	redraw(home.get_node("Oil bottle"), func() -> void:
		wall(at_town(home.get_node("Oil bottle")).origin - Vector3(0, .15, 0), face)
		turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.06, 0), Vector2(.066, .03), Vector2(.066, .15), Vector2(.026, .22), Vector2(.026, .27), Vector2(0, .27)], hexm(Palette.SUN, Palette.LEAF_DARK, .4), 10)
		disc(Vector3(0, .285, 0), Vector3(.05, .04, .05), wood, 8))
	redraw(home.get_node("Tea box"), func() -> void:
		wall(at_town(home.get_node("Tea box")).origin, face)
		soft(Vector3(0, 0, 0), Vector3(.14, .15, .19), hexm(Palette.LEAF_DARK, Palette.INK_SOFT, .4), S, .3)
		soft(Vector3(0, -.01, .092), Vector3(.09, .08, .015), cream, S, .3))
	redraw(home.get_node("Cup"), func() -> void:
		wall(at_town(home.get_node("Cup")).origin - Vector3(0, .07, 0), face)
		_cup(Vector3.ZERO, cobalt))
	redraw(home.get_node("Juice carton"), func() -> void:
		wall(at_town(home.get_node("Juice carton")).origin - Vector3(0, .14, 0), face)
		var orange := hexm(Palette.TERM, Palette.SUN, .4)
		soft(Vector3(0, .11, 0), Vector3(.14, .22, .14), orange, S, .15)
		kit.prism(frame * Vector3(0, .255, 0), Vector3(.14, .07, .14), orange, S, turned(Vector3.ZERO))
		soft(Vector3(0, .295, 0), Vector3(.14, .035, .025), white, S, .3)
		ball(Vector3(0, .11, .07), Vector3(.09, .09, .02), lemon, 7))
	# Rounded fridge in a cupboard frame.
	redraw(home.get_node("Refrigerator"), func() -> void:
		wall(Vector3(15.91, F, 31.905), face)
		puff(Vector3(0, 1.27, .78), Vector3(1.34, 2.4, 1.42), white, S, .3)
		puff(Vector3(0, .84, 1.47), Vector3(1.26, 1.4, .16), cream, S, .8)
		puff(Vector3(0, 2.0, 1.47), Vector3(1.26, .82, .16), cream, S, .8)
		for h in [[1.12, .56], [1.86, .36]]:
			pipe([Vector3(.46, h[0] - h[1] * .5, 1.53), Vector3(.46, h[0] - h[1] * .4, 1.6), Vector3(.46, h[0] + h[1] * .4, 1.6), Vector3(.46, h[0] + h[1] * .5, 1.53)], .03, brass, 6))
	piece("Fridge cupboard", func() -> void:
		wall(Vector3(15.91, F, 31.905), face)
		for x in [-.735, .735]:
			soft(Vector3(x, 1.72, .62), Vector3(.09, 3.44, 1.24), mist, S, .3)
		plain(Vector3(0, 3.0, .6), Vector3(1.4, .84, 1.18), mist)
		_front(-.34, 2.62, .67, .78, 1.2, false, 1.0, 0.0, .25)
		_front(.34, 2.62, .67, .78, 1.2, false, -1.0, 0.0, .25)
		puff(Vector3(0, 3.5, .63), Vector3(1.72, .13, 1.36), mist, S, .6)
		_basket(Vector3(-.3, 3.56, .7), .62)
		_jug(Vector3(.36, 3.56, .72), white))
	block(Vector3(14.6, F, 32.55), Vector3(15.91, 1.3, 32.75))
	# Tiles, a plaster hood with an oak beam, a wall cupboard on one side and shelves on the other.
	piece("Kitchen wall", func() -> void:
		wall(o, face)
		var a := Palette.WHITEWASH.lerp(Palette.accent("sky", 0), .16)
		var b := Palette.accent("sky", 0).lerp(Palette.INK_SOFT, .25)
		glaze(-3.64, -1.85, 1.2, 2.32, .03, a, b, Palette.WALL_CREAM, Vector2(.33, .16), .34)
		glaze(-1.85, .45, 1.2, 2.68, .03, a, b, Palette.WALL_CREAM, Vector2(.33, .165), .6)
		glaze(.45, 3.5, 1.2, 2.16, .03, a, b, Palette.WALL_CREAM, Vector2(.33, .16), .34)
		soft(Vector3(1.98, 2.19, .05), Vector3(3.06, .06, .1), oak, S, .6)
		wall(Vector3(15.91, 0, 35.6), face)
		_flare([Vector3(1.1, 1.12, 2.78), Vector3(1.08, 1.1, 2.86), Vector3(.92, .9, 3.05), Vector3(.76, .72, 3.32), Vector3(.67, .62, 3.65), Vector3(.64, .58, 4.02), Vector3(.64, .58, 4.2)], cream)
		puff(Vector3(0, 2.68, .58), Vector3(2.34, .24, 1.18), oak, S, .4)
		plain(Vector3(0, 2.556, .55), Vector3(2.1, .012, 1.0), iron)
		soft(Vector3(0, 4.22, .32), Vector3(1.5, .08, .72), oak, S, .6)
		for x in [-.95, .95]:
			soft(Vector3(x, 2.44, .2), Vector3(.16, .3, .32), oak, S, .5)
		var c := Vector3(0, 3.42, .68)
		var tilt := Vector3(PI / 2 - .25, 0, 0)
		disc(c, Vector3(.5, .05, .5), white, 18, 1.0, tilt)
		disc(c + Vector3(0, .008, .026), Vector3(.42, .012, .42), cobalt, 18, 1.0, tilt)
		disc(c + Vector3(0, .012, .036), Vector3(.34, .012, .34), white, 18, 1.0, tilt)
		for p in [[-.06, -.02], [.065, .01]]:
			ball(c + Vector3(p[0], p[1], .05), Vector3(.11, .09, .05), hexm(Palette.SUN, Palette.TERM, .08), 7)
		ball(c + Vector3(.01, .08, .03), Vector3(.12, .045, .03), hexm(Palette.LEAF_DARK, Palette.LEAF, .2), 7))
	piece("Kitchen shelves", func() -> void:
		wall(o, face)
		plain(Vector3(-2.72, 2.86, .3), Vector3(1.5, 1.1, .56), mist)
		_front(-3.09, 2.34, .73, 1.06, .585, false, 1.0, 0.0, .25)
		_front(-2.35, 2.34, .73, 1.06, .585, false, -1.0, 0.0, .25)
		puff(Vector3(-2.72, 3.45, .32), Vector3(1.66, .12, .72), mist, S, .6)
		for y in [2.5, 3.1]:
			soft(Vector3(2.1, y, .21), Vector3(2.6, .07, .4), oak, S, .6)
			for x in [.98, 3.22]:
				soft(Vector3(x, y - .1, .13), Vector3(.06, .15, .22), brass, S, .6)
		_plates(Vector3(1.15, 2.535, .21), .32, 5)
		_bowls(Vector3(1.62, 2.535, .21), .36, white)
		for k in 3:
			_cup(Vector3(2.08 + k * .25, 2.535, .21), [cobalt, white, mist][k])
		_pot(Vector3(3.05, 2.535, .21), .36, .2, copper)
		_jug(Vector3(1.1, 3.135, .21), cobalt)
		_bowls(Vector3(1.55, 3.135, .21), .34, mist_light)
		_herb(Vector3(2.15, 3.135, .21), 1.1)
		_plates(Vector3(2.65, 3.135, .21), .34, 4)
		_pot(Vector3(3.1, 3.135, .21), .3, .2, clay)
		# On the worktop: herbs, a bread board, a crock of spoons.
		for k in 3:
			_herb(Vector3(-3.2 + k * .42, 1.2, .3), .95 + .1 * (k % 2))
		soft(Vector3(2.75, 1.22, .55), Vector3(.85, .05, .5), oak, S, .6)
		_loaf(Vector3(2.6, 1.31, .55))
		_loaf(Vector3(2.92, 1.31, .55))
		turn(Vector3(.62, 1.2, .32), [Vector2(0, 0), Vector2(.1, 0), Vector2(.13, .1), Vector2(.115, .26), Vector2(.09, .26), Vector2(0, .2)], white, 12)
		for k in 3:
			var lean := (k - 1) * .13
			pipe([Vector3(.62 + lean * .3, 1.36, .32), Vector3(.62 + lean, 1.68, .3)], .015, oak, 4)
			ball(Vector3(.62 + lean * 1.12, 1.73, .3), Vector3(.085, .12, .04), oak, 6))
	# Island: framed cream panels, an oak top, a ceramic sink and four round stools.
	redraw(home.get_node("Kitchen island"), func() -> void:
		wall(Vector3(11.6, F, 36.2), face)
		plain(Vector3(0, .06, 0), Vector3(4.6, .12, 1.2), stone)
		plain(Vector3(0, .62, 0), Vector3(4.76, 1.04, 1.36), cream)
		for side in [face, -face]:
			wall(Vector3(11.6, F, 36.2), side)
			for k in 4:
				soft(Vector3(-1.77 + k * 1.18, .64, .69), Vector3(1.06, .9, .05), white, S, .6)
				plain(Vector3(-1.77 + k * 1.18, .64, .712), Vector3(.8, .64, .02), cream)
				if side.x > 0: ball(Vector3(-1.77 + k * 1.18 + (.4 if k % 2 == 0 else -.4), .78, .74), Vector3(.065, .065, .065), brass, 7)
		for side in [Vector2(0, 1), Vector2(0, -1)]:
			wall(Vector3(11.6, F, 36.2), side)
			soft(Vector3(0, .64, 2.38), Vector3(1.2, .9, .05), white, S, .6)
			plain(Vector3(0, .64, 2.402), Vector3(.92, .64, .02), cream))
	strip(home.get_node("Island stone worktop"))
	piece("Island top", func() -> void:
		wall(Vector3(11.6, 1.2, 36.2), face)
		puff(Vector3(0, 0, .01), Vector3(5.06, .12, 1.72), oak, S, .7)
		# A bowl of lemons and a board on the free end.
		_lemons(Vector3(1.75, .06, .1)))
	redraw(home.get_node("Sink"), func() -> void:
		wall(Vector3(11.6, 1.26, 36.2), face)
		for z in [-.4, .4]:
			soft(Vector3(0, .02, z), Vector3(1.24, .07, .1), white, S, .7)
		for x in [-.57, .57]:
			soft(Vector3(x, .02, 0), Vector3(.1, .07, .86), white, S, .7)
		plain(Vector3(0, .004, 0), Vector3(1.1, .008, .76), hexm(Palette.accent("sky", 0).lerp(Palette.STONE, .55), Palette.INK_SOFT, .2))
		disc(Vector3(0, .014, 0), Vector3(.12, .012, .12), brass, 9))
	for z in [34.4, 35.6, 36.8, 38.0]:
		var island_stool := find_word("chair", Vector3(10.35, .72, z))
		# One mesh, legs and top together: the game then sits on its top (seating_controller.gd high_seat_top()).
		island_stool.set_meta("sit_enabled", true)
		copy(island_stool, "Island stool", func() -> void:
			frame = Transform3D(Basis.IDENTITY, Vector3(0, -.72, 0))
			for k in 4:
				var a := PI / 4 + k * PI / 2
				kit.cyl(frame * Vector3(cos(a) * .23, .35, sin(a) * .23), Vector3(.075, .72, .075), oak, S, Vector3(sin(a) * -.12, 0, cos(a) * .12) + Vector3(PI, 0, 0), 6, .75)
			kit.ring(frame * Vector3(0, .27, 0), Vector3(.62, .05, .62), oak, S, Vector3.ZERO, .86, 12)
			disc(Vector3(0, .69, 0), Vector3(.52, .06, .52), oak, 14)
			turn(Vector3(0, .71, 0), [Vector2(0, 0), Vector2(.27, 0), Vector2(.315, .035), Vector2(.3, .085), Vector2(.2, .11), Vector2(0, .115)], Palette.INK_SOFT.to_html(false), 14))
	for node in home.get_children():
		if node is Node3D and node.get_child_count() > 0 and absf(at_town(node).origin.x - 10.35) < .3 and at_town(node).origin.y < .5 and at_town(node).origin.z > 34 and at_town(node).origin.z < 38.4 and not node.has_meta("word_key"):
			strip(node)
	piece("Island lamps", func() -> void:
		for z in [34.7, 36.2, 37.7]:
			hung_lamp(Vector3(11.6, 3.05, z), 7.17, mist, .7))

## A framed cupboard or drawer front in the wall frame, its middle `shift` from x: soft frame, flat
## lighter panel, a brass bar or knob.
func _front(x: float, y0: float, w: float, h: float, z: float, bar: bool, side := 1.0, shift := 0.0, knob_at := .78) -> void:
	x += shift
	soft(Vector3(x, y0 + h * .5, z), Vector3(w - .03, h - .03, .05), mist, S, .7)
	if bar:
		pipe([Vector3(x - .13, y0 + h * .5, z + .02), Vector3(x - .1, y0 + h * .5, z + .07), Vector3(x + .1, y0 + h * .5, z + .07), Vector3(x + .13, y0 + h * .5, z + .02)], .017, brass, 4)
	else:
		plain(Vector3(x, y0 + h * .5, z + .02), Vector3(w - .19, h - .19, .025), mist_light)
		ball(Vector3(x + side * (w * .5 - .065), y0 + h * knob_at, z + .055), Vector3(.062, .062, .062), brass, 6)

# ------------------------------------------------------------------------------- bathrooms

func bathroom(title: String, r: Rect2, tint: Color, gaps: Array) -> void:
	var x0 := r.position.x
	var x1 := r.end.x
	var z0 := r.position.y
	var z1 := r.end.y
	room_box(x0, x1, z0, z1)
	var soft_tint := hexm(tint, Palette.WHITEWASH, .28)
	var pale := hexm(tint, Palette.WHITEWASH, .62)
	# Quieter joints, and the brown skirting gives way to the tiles.
	repaint([x0 - .1, 0, z0 - .1, x1 + .1, .1, z1 + .1], {"c9cdc5": Palette.WALL_CREAM.lerp(Palette.WHITEWASH, .2), "e9eae0": Palette.WHITEWASH.lerp(tint, .12), "f4f0e4": Palette.WHITEWASH.lerp(Palette.WALL_CREAM, .5)})
	_no_skirting(r)
	var bath: Node3D = part.get_node(title + " bathtub")
	var vanity: Node3D = part.get_node(title + " vanity")
	var shower := part.get_node_or_null(title + " shower")
	piece(title + " bathroom tiles", func() -> void:
		dado_room(x0, x1, z0, z1, F, 1.3, tint.lerp(Palette.WHITEWASH, .1), white, gaps, true))
	# The mat: its flat old one was merged into the room.
	var mats := {"Family": [Vector3(-8.75, F, 38.6), Vector2(.9, 1.5), [-9.4, .035, 37.8, -8.4, .1, 39.4]], "Suite": [Vector3(-9.6, F, 29.85), Vector2(1.5, .9), [-10.4, .035, 29.2, -8.8, .1, 30.4]], "East": [Vector3(24.6, F, 38.75), Vector2(1.5, .9), [23.8, .035, 38.2, 25.4, .1, 39.3]]}
	var mat: Array = mats[title]
	clear([mat[2]], ["e8c26a", "b9a1cf", "6d929a", "7aa5a8", "8fbfc0", "7fb3b5", "7fb0b5"])
	piece(title + " bath mat", func() -> void:
		frame = Transform3D.IDENTITY
		puff(mat[0] + Vector3(0, .035, 0), Vector3(mat[1].x, .07, mat[1].y), soft_tint, S, .9)
		var long: bool = mat[1].x > mat[1].y
		for s in [-.34, .34]:
			plain(mat[0] + (Vector3(s * mat[1].x, .071, 0) if long else Vector3(0, .071, s * mat[1].y)), Vector3(.07, .006, mat[1].y - .2) if long else Vector3(mat[1].x - .2, .006, .07), white, S))
	_tub(bath, soft_tint, title)
	_vanity(vanity, soft_tint, pale)
	# A stool with rolled towels, a plant and a shelf with jars over the towel rail's wall.
	var corner := {"Family": Vector3(-5.6, F, 36.9), "Suite": Vector3(-10.4, F, 28.9), "East": Vector3(25.4, F, 42.35)}[title] as Vector3
	piece(title + " bathroom things", func() -> void:
		frame = Transform3D.IDENTITY
		var stool := {"Family": Vector3(-8.75, F, 37.2), "Suite": Vector3(-7.75, F, 31.4), "East": Vector3(22.75, F, 38.6)}[title] as Vector3
		for k in 3:
			var a := k * TAU / 3 + .3
			disc(stool + Vector3(cos(a) * .15, .22, sin(a) * .15), Vector3(.06, .44, .06), oak, 6, 1.2)
		disc(stool + Vector3(0, .46, 0), Vector3(.46, .06, .46), oak, 14)
		for k in 3:
			var p := stool + Vector3([-.09, .09, 0][k], [.565, .565, .71][k], 0)
			disc(p, Vector3(.17, .34, .17), [soft_tint, white, pale][k], 10, 1.0, Vector3(PI / 2, 0, 0))
		if title != "East": leafy(corner, 1.25, white)
		if shower != null:
			_shower_wall(shower, tint)
		_wall_lamps(vanity)
		_shelf(title, soft_tint))
	if title != "East": block(corner - Vector3(.25, 0, .25), corner + Vector3(.25, 1.2, .25))

## The boards or tiles bring their own skirting.
func _no_skirting(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	clear([[a.x - .01, .035, a.y - .02, a.x + .06, .27, b.y + .02], [b.x - .06, .035, a.y - .02, b.x + .01, .27, b.y + .02], [a.x - .02, .035, a.y - .01, b.x + .02, .27, a.y + .06], [a.x - .02, .035, b.y - .06, b.x + .02, .27, b.y + .01]], ["b97e4a"])

func _tub(bath: Node3D, tint: String, title: String) -> void:
	for spec in [["Shampoo/Shampoo bottle", Palette.CORAL_LIGHT, .24], ["Shampoo bottle", Palette.accent("sky", 1), .19]]:
		var old: MeshInstance3D = bath.get_node(spec[0])
		var pose := at_town(old)
		var h: float = spec[2]
		if not made.has(spec[0]):
			frame = Transform3D(Basis.IDENTITY, Vector3(0, -h * .5, 0))
			kit.begin()
			turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.05, 0), Vector2(.058, .02), Vector2(.058, h * .62), Vector2(.03, h * .75), Vector2(0, h * .75)], hexm(spec[1], Palette.WHITEWASH, .15), 10)
			disc(Vector3(0, h * .86, 0), Vector3(.05, h * .26, .05), white, 8)
			made[spec[0]] = kit.finish("Shampoo")
		old.mesh = made[spec[0]]
		old.material_override = null
		old.global_transform = town.global_transform * Transform3D(Basis.IDENTITY, pose.origin)
		swapped += 1
	# Boards round the free sides of the tub, under its white rim, on a small plinth.
	var tub := bath.get_node("Tub") as MeshInstance3D
	var box := at_town(tub) * tub.get_aabb()
	var x0 := box.position.x
	var x1 := box.end.x
	var z0 := box.position.z
	var z1 := box.end.z
	piece(title + " tub boards", func() -> void:
		for side in {"Family": [Vector2(1, 0), Vector2(0, -1)], "Suite": [Vector2(1, 0), Vector2(0, -1)], "East": [Vector2(-1, 0), Vector2(0, 1)]}[title]:
			var across: float = (z1 - z0) if side.x != 0 else (x1 - x0)
			var at := Vector3(x1 if side.x > 0 else x0, F, (z0 + z1) * .5) if side.x != 0 else Vector3((x0 + x1) * .5, F, z1 if side.y > 0 else z0)
			wall(at, side)
			var n := roundi(across / .3)
			for k in n:
				soft(Vector3(-across * .5 + across * (k + .5) / n, .33, .012), Vector3(across / n - .012, .5, .05), tint, S, .6)
			plain(Vector3(0, .05, .01), Vector3(across, .1, .06), white)
			soft(Vector3(0, .615, .02), Vector3(across + .06, .09, .09), white, S, .8))

func _vanity(vanity: Node3D, tint: String, pale: String) -> void:
	copy(vanity, "Vanity " + tint, func() -> void:
		# Origin on the wall at the top (y 1.05); the cabinet box is 1.56 x .55 x .76.
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -1.05 + F, 0))
		plain(Vector3(0, .62, .37), Vector3(1.5, .72, .66), tint)
		for x in [-.66, .66]:
			disc(Vector3(x, .14, .6), Vector3(.1, .28, .1), oak, 8, 1.25)
		for x in [-.375, .375]:
			soft(Vector3(x, .6, .705), Vector3(.7, .64, .05), tint, S, .7)
			plain(Vector3(x, .6, .728), Vector3(.5, .44, .02), pale)
			ball(Vector3(x - signf(x) * .28, .74, .755), Vector3(.06, .06, .06), brass, 7)
		soft(Vector3(0, .99, .38), Vector3(1.6, .07, .78), oak, S, .7))
	for child in vanity.get_children():
		match str(child.get_meta("word_key", "")):
			"toothbrush":
				copy(child, "Toothbrush cup", func() -> void:
					turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.045, 0), Vector2(.055, .13), Vector2(.045, .13), Vector2(0, .05)], white, 10)
					for k in 2:
						soft(Vector3(.012 - k * .03, .17, .01 - k * .02), Vector3(.018, .2, .018), [cobalt, clay][k], S, .5, Vector3(0, 0, -.14 + k * .3))
						soft(Vector3(.03 - k * .068, .27, .01 - k * .02), Vector3(.03, .05, .03), white, S, .5, Vector3(0, 0, -.14 + k * .3)))
			"perfume":
				copy(child, "Perfume", func() -> void:
					soft(Vector3(0, .06, 0), Vector3(.1, .12, .07), hexm(Palette.PIG, Palette.CORAL_LIGHT, .4), S, .6)
					ball(Vector3(0, .15, 0), Vector3(.05, .06, .05), brass, 7))
			"mirror":
				var glass := child.get_node("Glass") as MeshInstance3D
				var size: Vector3 = glass.mesh.get_aabb().size
				kit.begin()
				frame = Transform3D.IDENTITY
				var w := size.x * .5
				var h := size.y * .5
				var sky := hexm(Palette.accent("sky", 0), Palette.WHITEWASH, .45)
				_quad([Vector3(-w, -h, .006), Vector3(w, -h, .006), Vector3(w, h, .006), Vector3(-w, h, .006)], Vector3(0, 0, 1), sky)
				for x in [-.3, .12]:
					_quad([Vector3(x, -h * .8, .008), Vector3(x + .1, -h * .8, .008), Vector3(x + .4, h * .8, .008), Vector3(x + .3, h * .8, .008)], Vector3(0, 0, 1), Palette.WHITEWASH.to_html(false))
				glass.mesh = kit.finish("Mirror glass")
				glass.material_override = null

## Two round lamps beside the mirror.
func _wall_lamps(vanity: Node3D) -> void:
	var pose := at_town(vanity)
	frame = Transform3D(pose.basis.orthonormalized(), Vector3(pose.origin.x, 0, pose.origin.z))
	for x in [-.86, .86]:
		disc(Vector3(x, 2.2, .03), Vector3(.14, .05, .14), brass, 10, 1.0, Vector3(PI / 2, 0, 0))
		pipe([Vector3(x, 2.2, .04), Vector3(x, 2.2, .16), Vector3(x, 2.27, .18)], .016, brass, 5)
		ball(Vector3(x, 2.38, .18), Vector3(.22, .24, .22), hexm(Palette.SUN, Palette.WHITEWASH, .82), 10)

## A small oak shelf over the towels, with a basket and jars.
func _shelf(title: String, tint: String) -> void:
	match title:
		"Family": wall(Vector3(-5.09, 0, 35.4), Vector2(-1, 0))
		"Suite": wall(Vector3(-10.0, 0, 26.09), Vector2(0, 1))
		"East": wall(Vector3(21.6, 0, 42.91), Vector2(0, -1))
	soft(Vector3(0, 2.2, .17), Vector3(1.3, .06, .32), oak, S, .6)
	for x in [-.5, .5]:
		soft(Vector3(x, 2.11, .1), Vector3(.05, .13, .18), brass, S, .6)
	turn(Vector3(-.42, 2.23, .17), [Vector2(0, 0), Vector2(.09, 0), Vector2(.105, .04), Vector2(.1, .17), Vector2(0, .19)], white, 10)
	turn(Vector3(-.16, 2.23, .17), [Vector2(0, 0), Vector2(.07, 0), Vector2(.085, .04), Vector2(.08, .13), Vector2(0, .15)], tint, 10)
	soft(Vector3(.3, 2.34, .17), Vector3(.5, .2, .26), wood, S, .5)
	for x in [.18, .4]:
		disc(Vector3(x, 2.46, .17), Vector3(.13, .2, .13), white, 8, 1.0, Vector3(PI / 2, 0, 0))

## Tall tiles on the two walls of a shower.
func _shower_wall(shower: Node3D, tint: Color) -> void:
	var tray := at_town(shower.get_node("Tray")) * (shower.get_node("Tray") as MeshInstance3D).get_aabb()
	var a := Palette.WHITEWASH.lerp(tint, .3)
	var b := Palette.WHITEWASH.lerp(tint, .8)
	for side in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var k := 0 if side.x != 0 else 2
		var sign_of: float = side.x + side.y
		var wall_at: float = planes[(1 if sign_of < 0 else 0) + (0 if k == 0 else 2)][1]
		var edge: float = tray.end[k] if sign_of < 0 else tray.position[k]
		if absf(edge - wall_at) > .2:
			continue
		var c := tray.get_center()
		wall(Vector3(wall_at if k == 0 else c.x, 0, wall_at if k == 2 else c.z), side)
		var half: float = (tray.size.z if k == 0 else tray.size.x) * .5
		glaze(-half, half, 1.38, 3.82, .036, a, b, Palette.WALL_CREAM)

# ------------------------------------------------------------------------------- bedrooms

func bedrooms() -> void:
	var plum := Color("9c86bd").lerp(Palette.STONE, .18)
	var butter := Color("ecc877")
	var teal := Palette.INK_SOFT.lerp(Palette.STONE, .3)
	# title, room, colour, gaps, bed, pillows, blanket, small bed
	for spec in [["Guest", Rect2(-10.91, 17.09, 8.32, 8.82), teal, [["z1", -3.75, 1.08], ["z1", -8.0, 1.08]], "Bed2", ["Pillow", "Pillow4"], "Blanket2", false],
			["Master", Rect2(16.09, 26.09, 9.82, 10.32), plum, [["z1", 17.2, 1.08]], "Bed3", ["Pillow5", "Pillow6"], "Blanket3", false],
			["Yellow", Rect2(-10.91, 40.09, 5.82, 5.82), butter, [["x1", 43.8, 1.08]], "Bed", ["Pillow2", "Pillow3"], "Blanket", true]]:
		var r: Rect2 = spec[1]
		room_box(r.position.x, r.end.x, r.position.y, r.end.y)
		var tint: Color = spec[2]
		_no_skirting(r)
		piece(spec[0] + " bedroom boards", func() -> void:
			dado_room(r.position.x, r.end.x, r.position.y, r.end.y, F, 1.35, Palette.WHITEWASH.lerp(tint, .34), white, spec[3], false, .5))
		_bed(part.get_node(spec[4]), spec[5], part.get_node(spec[6]), tint, spec[7])
	for title in ["Nightstand", "Nightstand2", "Nightstand3", "Nightstand4", "Nightstand5", "Nightstand6"]:
		copy(part.get_node(title), "Nightstand", _nightstand)
	for title in ["Bedside lamp", "Bedside lamp2", "Bedside lamp3", "Bedside lamp4", "Bedside lamp5", "Bedside lamp6"]:
		var n := int(title.right(1))
		copy(part.get_node(title), "Bedside lamp %d" % (0 if n in [0, 4] else (1 if n < 4 else 2)), _table_lamp.bind(teal if n in [0, 4] else (butter if n < 4 else plum)))
	for title in ["Master dresser", "Guest suite dresser"]:
		copy(part.get_node(title), "Dresser " + title, _drawers.bind(plum if title.begins_with("M") else teal))
	for title in ["Bedroom wardrobe", "Master wardrobe"]:
		copy(part.get_node(title), title, _wardrobe.bind(butter if title.begins_with("B") else plum))
	var sheets := {"Window curtains": teal, "Window curtains2": teal, "Window curtains3": teal, "Window curtains4": plum, "Window curtains5": plum, "Window curtains6": butter, "Window curtains7": Palette.INK_SOFT, "Window curtains8": Palette.INK_SOFT}
	for title in sheets:
		_curtains(part.get_node(title), sheets[title])
	for spec in [["Bed bench", teal], [Vector3(20.5, .3, 30.6), plum]]:
		var bench: Node3D = part.get_node(spec[0]) if spec[0] is String else find_word("bench", spec[0])
		copy(bench, "Bed bench " + hexm(spec[1], spec[1], 0), func() -> void:
			frame = Transform3D(Basis.IDENTITY, Vector3(0, -.3, 0))
			for x in [-1.12, 1.12]:
				for z in [-.24, .24]:
					disc(Vector3(x, .17, z), Vector3(.08, .28, .08), oak, 6, 1.3)
			soft(Vector3(0, .33, 0), Vector3(2.5, .08, .66), oak, S, .6)
			for x in [-.63, .63]:
				puff(Vector3(x, .45, 0), Vector3(1.24, .18, .68), hexm(spec[1], Palette.WHITEWASH, .12), S, .85))
	for spec in [["Bedroom rug", teal], [Vector3(20.5, .05, 29.2), plum], ["Study rug", teal]]:
		var rug: Node3D = part.get_node(spec[0]) if spec[0] is String else find_word("rug", spec[0])
		var size: Vector3 = (views(rug)[0].mesh as Mesh).get_aabb().size
		redraw(rug, func() -> void:
			soft_rug(Vector3(base.x, F, base.z), Vector2(size.x, size.z), hexm(spec[1], Palette.WHITEWASH, .4), hexm(Palette.CREAM_DEEP, spec[1], .12), hexm(spec[1], Palette.WHITEWASH, .4)))
	# Pictures and plants where the walls were bare.
	planes = []
	fin.picture("boat", Vector3(-10.91, 3.0, 24.0), Vector2(1, 0), Vector2(1.3, 1.0), Color(oak))
	fin.picture("hills", Vector3(16.09, 2.9, 30.5), Vector2(1, 0), Vector2(1.5, 1.1), Color(oak))
	fin.picture("beach", Vector3(-6.6, 2.9, 45.91), Vector2(0, -1), Vector2(1.2, .95), Color(oak))

func _bed(bed: Node3D, pillows: Array, blanket: Node3D, tint: Color, small: bool) -> void:
	var w := 2.12 if small else 2.58
	var foot := -1.55 if small else -1.88
	var head := 1.51 if small else 1.83
	var top := .76 if small else .92
	var high := 1.75 if small else 2.12
	var main := hexm(tint, Palette.WHITEWASH, .1)
	var light := hexm(tint, Palette.WHITEWASH, .45)
	var pose := at_town(bed)
	pose = Transform3D(pose.basis.orthonormalized(), pose.origin)
	kit.begin()
	frame = Transform3D.IDENTITY
	var mid := (foot + head) * .5
	for x in [-w * .5 + .14, w * .5 - .14]:
		for z in [foot + .14, head - .1]:
			disc(Vector3(x, .12, z), Vector3(.13, .24, .13), oak, 8, 1.3)
	soft(Vector3(0, .36, mid), Vector3(w, .28, head - foot), oak, S, .35)
	puff(Vector3(0, .46, foot + .07), Vector3(w + .04, .6, .15), oak, S, .7)
	# Headboard: an oak frame round upright cushions.
	puff(Vector3(0, .2 + high * .5 - .1, head + .0), Vector3(w + .16, high - .2, .13), oak, S, .7)
	var n := 4 if small else 5
	for k in n:
		puff(Vector3((k + .5 - n * .5) * (w - .16) / n, top + (high - top) * .5 - .06, head - .09), Vector3((w - .16) / n - .01, high - top - .12, .17), main, S, .85)
	puff(Vector3(0, top - .14, mid - .02), Vector3(w - .14, .3, head - foot - .24), white, S, .6)
	put(bed, kit.finish("Soft bed"), pose)
	for title in pillows:
		copy(part.get_node(title), "Pillow %s" % small, func() -> void:
			var s := .9 if small else 1.0
			puff(Vector3(0, .1, 0), Vector3(1.0 * s, .24, .62), white, S, .95)
			puff(Vector3(0, .19, -.12), Vector3(.62 * s, .16, .4), light, S, .95))
	var cloth := (views(blanket)[0] as MeshInstance3D)
	var box := at_town(cloth) * cloth.get_aabb()
	var length := box.size.z
	redraw(blanket, func() -> void:
		wall(Vector3(box.get_center().x, 0, box.get_center().z))
		var wide := box.size.x
		puff(Vector3(0, top + .045, 0), Vector3(wide, .15, length), main, S, .9)
		for x in [-wide * .5 + .03, wide * .5 - .03]:
			# The whole blanket stays under .6 m in the world (x 1.3): seating_controller.gd takes anything higher for a headboard.
			puff(Vector3(x, top - .09, 0), Vector3(.09, .32, length - .02), main, S, .8)
		puff(Vector3(0, top + .1, -length * .5 + .2), Vector3(wide + .03, .1, .46), light, S, .9)
		# Quilted seams.
		for k in 3:
			plain(Vector3(0, top + .121, length * (-.12 + k * .19)), Vector3(wide - .2, .004, .02), light, S))

func _nightstand() -> void:
	# 1.02 x .97 x .8, front -Z.
	frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	for x in [-.38, .38]:
		for z in [-.27, .27]:
			disc(Vector3(x, .13, z), Vector3(.08, .26, .08), oak, 6, 1.3)
	soft(Vector3(0, .57, 0), Vector3(.94, .66, .72), white, S, .25)
	for y in [.41, .73]:
		soft(Vector3(0, y, .36), Vector3(.8, .27, .05), cream, S, .7)
		ball(Vector3(0, y, .405), Vector3(.07, .07, .07), brass, 7)
	soft(Vector3(0, .93, 0), Vector3(1.02, .08, .8), oak, S, .7)

func _table_lamp(tint: Color) -> void:
	frame = Transform3D.IDENTITY
	turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.13, 0), Vector2(.14, .03), Vector2(.17, .13), Vector2(.13, .27), Vector2(.05, .36), Vector2(.03, .5), Vector2(0, .5)], hexm(tint, Palette.WHITEWASH, .12), 12)
	turn(Vector3(0, .47, 0), [Vector2(.31, 0), Vector2(.305, .02), Vector2(.2, .36), Vector2(.19, .37)], hexm(Palette.SUN, Palette.WHITEWASH, .78), 14)
	turn(Vector3(0, .47, 0), [Vector2(0, .1), Vector2(.25, .1), Vector2(.3, .005)], hexm(Palette.SUN, Palette.WHITEWASH, .5), 14)

func _drawers(tint: Color) -> void:
	# 1.32 x 1.25 x .75, front -Z.
	frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	var main := hexm(tint, Palette.WHITEWASH, .2)
	for x in [-.54, .54]:
		for z in [-.26, .26]:
			disc(Vector3(x, .1, z), Vector3(.1, .2, .1), oak, 6, 1.3)
	soft(Vector3(0, .67, 0), Vector3(1.26, .98, .7), main, S, .2)
	for j in 3:
		for x in [-.3, .3]:
			soft(Vector3(x, .34 + j * .32, .35), Vector3(.57, .29, .05), hexm(tint, Palette.WHITEWASH, .42), S, .7)
			ball(Vector3(x, .34 + j * .32, .395), Vector3(.065, .065, .065), brass, 7)
	soft(Vector3(0, 1.2, 0), Vector3(1.34, .08, .77), oak, S, .7)
	_jug(Vector3(-.4, 1.24, 0), white)
	for p in [[-.42, 1.62, .02, .2], [-.3, 1.7, 0, .17], [-.52, 1.68, -.03, .16]]:
		ball(Vector3(p[0], p[1], p[2]), Vector3.ONE * p[3], hexm(Palette.LEAF_DARK, Palette.LEAF, .3), 6)
	soft(Vector3(.3, 1.3, 0), Vector3(.42, .1, .3), hexm(tint, Palette.WHITEWASH, .55), S, .5)
	soft(Vector3(.3, 1.39, 0), Vector3(.36, .07, .26), cream, S, .4)

func _wardrobe(tint: Color) -> void:
	# 1.94 x 2.6 x .85, front -Z.
	frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	var main := hexm(tint, Palette.WHITEWASH, .28)
	var light := hexm(tint, Palette.WHITEWASH, .55)
	plain(Vector3(0, .07, 0), Vector3(1.8, .14, .72), oak)
	soft(Vector3(0, 1.32, 0), Vector3(1.9, 2.4, .78), main, S, .15)
	for x in [-.465, .465]:
		soft(Vector3(x, 1.52, .39), Vector3(.89, 1.86, .05), main, S, .7)
		for y in [[1.94, .84], [1.05, .74]]:
			soft(Vector3(x, y[0], .412), Vector3(.66, y[1], .04), light, S, .8)
		pipe([Vector3(x - signf(x) * .35, 1.36, .41), Vector3(x - signf(x) * .35, 1.4, .47), Vector3(x - signf(x) * .35, 1.64, .47), Vector3(x - signf(x) * .35, 1.68, .41)], .018, brass, 5)
		soft(Vector3(x, .36, .39), Vector3(.89, .38, .05), main, S, .7)
		ball(Vector3(x, .36, .43), Vector3(.07, .07, .07), brass, 7)
	puff(Vector3(0, 2.55, 0), Vector3(2.02, .13, .9), oak, S, .7)

## Two gathered curtains on a brass rail, tied back low; one mesh a window.
func _curtains(node: Node3D, tint: Color) -> void:
	var rod := node.get_node("Rod") as MeshInstance3D
	var pose := at_town(node)
	pose = Transform3D(pose.basis.orthonormalized(), pose.origin)
	var box := pose.affine_inverse() * at_town(rod) * rod.get_aabb()
	var low := INF
	for view in views(node):
		var b: AABB = pose.affine_inverse() * at_town(view) * view.get_aabb()
		low = minf(low, b.position.y)
	var key := "Curtains %s %.2f" % [tint.to_html(false), low]
	copy(node, key, func() -> void:
		var y1 := box.get_center().y
		var half := box.size.x * .5 if box.size.x > box.size.z else box.size.z * .5
		pipe([Vector3(-half, y1, 0), Vector3(half, y1, 0)], .032, brass, 6)
		for x in [-half, half]:
			ball(Vector3(x, y1, 0), Vector3(.12, .12, .12), brass, 7)
		var body := hexm(tint, Palette.WHITEWASH, .42)
		for side in [-1.0, 1.0]:
			drape(side * (half - .06), side * (half - .6), low, y1 - .06, 0, body, hexm(tint, Palette.WHITEWASH, .58), 4, .055)
			soft(Vector3(side * (half - .33), low + (y1 - low) * .3, 0), Vector3(.57, .11, .17), hexm(tint, Palette.WHITEWASH, .05), S, .7)
			soft(Vector3(side * (half - .33), y1 - .07, 0), Vector3(.55, .1, .14), body, S, .6))

# ------------------------------------------------------------------------------- study

func study() -> void:
	for title in ["Study bookshelf", "Study bookshelf2"]:
		copy(part.get_node(title), "Study bookshelf", _bookcase.bind(8))
	copy(part.get_node("Study globe"), "Study globe", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -at_town(part.get_node("Study globe")).origin.y, 0))
		disc(Vector3(0, .05, 0), Vector3(.62, .1, .62), oak, 16, .8)
		pipe([Vector3(0, .1, 0), Vector3(0, .3, 0)], .05, brass, 6)
		ball(Vector3(0, .57, 0), Vector3(.66, .66, .66), hexm(Palette.accent("sky", 1), Palette.INK_SOFT, .3), 14)
		for p in [[.6, .3, .6, .3], [-.4, .5, .7, .26], [.8, -.1, -.5, .28], [-.7, .1, -.6, .3], [-.8, -.3, .4, .2], [.1, .1, -1.0, .24]]:
			var d := Vector3(p[0], p[1], p[2]).normalized()
			ball(Vector3(0, .57, 0) + d * .27, Vector3(p[3], p[3] * .8, p[3]), hexm(Palette.LEAF_DARK, Palette.CREAM, .3), 6)
		kit.ring(frame * Vector3(0, .57, 0), Vector3(.76, .05, .76), brass, S, Vector3(PI / 2, .5, 0), .9, 16))
	for title in ["Washing machine", "Dryer"]:
		copy(part.get_node(title), title, func() -> void:
			var o: float = at_town(part.get_node(title)).origin.y
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3(0, F - o, 0))
			puff(Vector3(0, .62, 0), Vector3(.9, 1.22, .72), white, S, .2)
			soft(Vector3(0, 1.1, .35), Vector3(.8, .17, .05), mist, S, .6)
			disc(Vector3(.26, 1.1, .39), Vector3(.12, .05, .12), brass, 9, 1.0, Vector3(PI / 2, 0, 0))
			kit.ring(frame * Vector3(0, .6, .37), Vector3(.64, .09, .64), brass if title == "Dryer" else mist, S, turned(Vector3(PI / 2, 0, 0)), .76, 16)
			disc(Vector3(0, .6, .36), Vector3(.5, .05, .5), hexm(Palette.accent("sky", 0), Palette.INK_SOFT, .55), 14, 1.0, Vector3(PI / 2, 0, 0))
			_quad([Vector3(-.14, .5, .39), Vector3(-.07, .5, .39), Vector3(.08, .74, .39), Vector3(.01, .74, .39)], Vector3(0, 0, 1), hexm(Palette.accent("sky", 0), Palette.WHITEWASH, .4)))
	room_box(16.09, 25.91, 43.09, 51.91)
	_no_skirting(Rect2(16.09, 43.09, 9.82, 8.82))
	piece("Study boards", func() -> void:
		dado_room(16.09, 25.91, 43.09, 51.91, F, 1.35, Palette.WHITEWASH.lerp(Palette.INK_SOFT, .3), white, [["z0", 17.2, 1.08]], false, .5))

func _bookcase(seed_value: int) -> void:
	# 1.62 x 2.5 x .55, back on the wall behind (+Z), front -Z.
	frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	plain(Vector3(0, 1.25, -.24), Vector3(1.54, 2.4, .05), hexm(Color(oak), Palette.CREAM, .35))
	for x in [-.77, .77]:
		soft(Vector3(x, 1.25, 0), Vector3(.09, 2.5, .54), oak, S, .5)
	for j in 5:
		soft(Vector3(0, .13 + j * .585, 0), Vector3(1.5, .07, .52), oak, S, .5)
	puff(Vector3(0, 2.5, 0), Vector3(1.72, .1, .6), oak, S, .7)
	for j in 4:
		books(-.7, .68 - .4 * (j % 2), .165 + j * .585, .2, BOOK_TINTS[0], seed_value + j, .42)
	_jug(Vector3(.48, .75, .05), white)
	_bowls(Vector3(.46, 1.92, .05), .32, mist)

# ------------------------------------------------------------------------------- garage

func garage() -> void:
	room_box(6.11, 15.89, 43.09, 51.9)
	var blue := Palette.accent("sky", 0).lerp(Palette.STONE, .4).lerp(Palette.INK_SOFT, .22)
	piece("Garage painted wall", func() -> void:
		dado_room(6.11, 15.89, 43.09, 51.8, F, 1.3, blue, cream, [["x0", 45.0, 1.08], ["z1", 11.0, 4.3], ["x0", 49.6, .01]], false, .7))
	var shelf: Node3D = part.get_node("Garage shelf")
	redraw(shelf, func() -> void:
		wall(Vector3(15.89, F, 45.0), Vector2(-1, 0))
		for x in [-1.5, 1.5]:
			for z in [.1, .8]:
				soft(Vector3(x, 1.2, z), Vector3(.09, 2.4, .09), cobalt, S, .5)
		for y in [.36, 1.18, 2.02]:
			soft(Vector3(0, y, .45), Vector3(3.14, .08, .88), oak, S, .5)
		var tints := [mist, clay, cream, lemon, mist_light, sea]
		for j in 3:
			for k in 3:
				var h: float = [.42, .5, .36][(j + k) % 3]
				var x := -1.0 + k * 1.0
				var y: float = [.4, 1.22, 2.06][j]
				plain(Vector3(x, y + h * .5, .46), Vector3(.82, h, .62), tints[(j * 2 + k) % 6])
				soft(Vector3(x, y + h, .46), Vector3(.88, .07, .68), white, S, .7)
				plain(Vector3(x, y + h * .5, .775), Vector3(.26, .13, .02), white))
	for child in shelf.get_children():
		if child is Node3D and not child.has_meta("word_key") and not (child is Area3D or child is MeshInstance3D):
			strip(child)
	for y in [.17, .47, .77]:
		copy(find_word("tire", Vector3(15.1, y, 50.6)), "Spare tire", func() -> void:
			var rubber := hexm(Palette.IRON, Palette.INK, .2)
			kit.lathe(Vector3.ZERO, [Vector2(.24, -.1), Vector2(.32, -.14), Vector2(.4, -.1), Vector2(.42, 0), Vector2(.4, .1), Vector2(.32, .14), Vector2(.24, .1), Vector2(.23, 0)], rubber, S, 18)
			disc(Vector3.ZERO, Vector3(.48, .16, .48), cream, 14)
			disc(Vector3(0, .085, 0), Vector3(.16, .02, .16), stone, 10))
	piece("Workbench", func() -> void:
		wall(Vector3(15.89, F, 48.35), Vector2(-1, 0))
		for x in [-1.32, 1.32]:
			soft(Vector3(x, .46, .36), Vector3(.12, .92, .6), oak, S, .4)
		puff(Vector3(0, .97, .38), Vector3(3.0, .12, .8), oak, S, .6)
		soft(Vector3(0, .3, .36), Vector3(2.6, .06, .56), oak, S, .5)
		soft(Vector3(.72, .64, .36), Vector3(1.0, .52, .62), hexm(Palette.accent("coral", 1), Palette.STONE, .22), S, .2)
		for j in 3:
			soft(Vector3(.72, .48 + j * .165, .68), Vector3(.92, .14, .03), hexm(Palette.accent("coral", 0), Palette.accent("coral", 1), .55), S, .7)
			soft(Vector3(.72, .48 + j * .165, .7), Vector3(.3, .03, .04), brass, S, .5)
		_basket(Vector3(-.75, .34, .36), .7)
		# Pegboard with tools.
		soft(Vector3(0, 2.0, .04), Vector3(3.0, 1.35, .06), hexm(Palette.WALL_CREAM, Palette.WOOD, .28), S, .4)
		for run in [[0, 2.68], [0, 1.32]]:
			soft(Vector3(0, run[1], .05), Vector3(3.08, .08, .1), oak, S, .6)
		var steel := hexm(Palette.STONE, Palette.IRON, .3)
		for k in 4:
			var x := -1.25 + k * .2
			soft(Vector3(x, 2.2 - .02 * k, .1), Vector3(.06, .36 - .05 * k, .035), steel, S, .7)
			for y in [2.38 - .045 * k, 2.02 + .005 * k]:
				kit.ring(frame * Vector3(x, y, .1), Vector3(.14, .035, .14), steel, S, turned(Vector3(PI / 2, 0, 0)), .5, 8)
		soft(Vector3(-.2, 2.08, .1), Vector3(.055, .52, .05), oak, S, .7)
		soft(Vector3(-.2, 2.36, .11), Vector3(.3, .11, .1), steel, S, .6)
		for k in 3:
			pipe([Vector3(.2 + k * .17, 2.3, .1), Vector3(.2 + k * .17, 1.98, .1)], .014, steel, 5)
			soft(Vector3(.2 + k * .17, 2.38, .1), Vector3(.075, .2, .07), [clay, cobalt, lemon][k], S, .8)
		kit.ring(frame * Vector3(1.1, 2.1, .1), Vector3(.5, .1, .5), hexm(Palette.accent("coral", 1), Palette.STONE, .2), S, turned(Vector3(PI / 2, 0, 0)), .74, 14)
		# On the bench: a paint pot, a jar of brushes, a small vice.
		disc(Vector3(-1.1, 1.13, .36), Vector3(.24, .22, .24), cream, 12)
		disc(Vector3(-1.1, 1.245, .36), Vector3(.2, .012, .2), cobalt, 12)
		disc(Vector3(-.75, 1.11, .3), Vector3(.15, .18, .15), mist, 10)
		for k in 3:
			pipe([Vector3(-.75, 1.15, .3), Vector3(-.82 + k * .07, 1.42, .28)], .013, oak, 4)
			soft(Vector3(-.83 + k * .08, 1.46, .28), Vector3(.045, .09, .025), [clay, lemon, cobalt][k], S, .5)
		soft(Vector3(1.15, 1.1, .5), Vector3(.2, .16, .3), cobalt, S, .4))
	block(Vector3(15.1, F, 46.85), Vector3(15.89, 1.03, 49.85))
	planes = []
	fin.picture("routes", Vector3(9.2, 2.9, 43.09), Vector2(0, 1), Vector2(1.9, 1.25), Color(oak))
	fin.clock(Vector3(12.6, 3.1, 43.09), Vector2(0, 1), Color(cobalt))
	# The door's grey inside rails take the wall trim's tone.
	for view in part.get_node("Garage door").find_children("*", "MeshInstance3D", true, false):
		var paint: BaseMaterial3D = view.material_override
		if paint != null and paint.albedo_color.to_html(false) == "9aa0a4":
			view.material_override = game.material_for(Palette.WALL_CREAM.lerp(Palette.STONE, .4))
