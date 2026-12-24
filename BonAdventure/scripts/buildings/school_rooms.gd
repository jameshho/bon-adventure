extends "res://scripts/buildings/homes_kit.gd"
## The school's library, classroom, craft, science, music and nurse rooms, corridor and canteen redrawn
## (23 Dec 2026, user: "all the interiors actually need a upgrade for consistency and better looks";
## docs/evidence/homes-looks-20261223). Used once by the school step `soft_rooms`.
## Town coordinates; the front rooms' floor is 0, the wings' furniture stands on .06.
var sage := hexm(Palette.accent("meadow", 0).lerp(Palette.STONE, .45), Palette.INK_SOFT, .12)
var sage_light := hexm(Palette.accent("meadow", 0).lerp(Palette.STONE, .4), Palette.WHITEWASH, .4)
var teal := hexm(Palette.INK_SOFT, Palette.STONE, .25)
var teal_light := hexm(Palette.INK_SOFT, Palette.WHITEWASH, .5)
var rose := hexm(Palette.PIG, Palette.CORAL_LIGHT, .35)
var honey := hexm(Palette.SUN, Palette.CREAM, .45)
var sky := hexm(Palette.accent("sky", 0).lerp(Palette.STONE, .25), Palette.INK_SOFT, .14)
var rug_cream := hexm(Palette.CREAM_DEEP, Palette.WHITEWASH, .35)

func build(the_town: Node3D, main) -> void:
	start(the_town, main, the_town.get_node("Buildings/School"), "Soft rooms")
	rugs()
	tables()
	shelves()
	lockers()
	nurse()
	canteen()
	slim()
	done("SCHOOL soft rooms")

## Striped rugs become plain bordered ones in the colour of their room.
func rugs() -> void:
	for spec in [[.2, 236.5, 6.8, 238.2, sky], [-13.6, 226.62, -7.4, 231.22, rose], [-13.5, 233.7, -6.5, 237.1, teal],
			[27.2, 236.45, 33.8, 237.95, teal], [-15.2, 250.3, -6.1, 254.5, rose], [-12.9, 246.8, -6.3, 249.4, sky],
			[12.9, 228.7, 20.5, 231.3, sage], [9.05, 221.9, 10.95, 237.5, hexm(Palette.TERRACOTTA, Palette.CORAL_LIGHT, .45)]]:
		clear([[spec[0] - .3, -.02, spec[1] - .3, spec[2] + .3, .035, spec[3] + .3]], ["3d93d6", "a9d8f5", "fdf4e3", "ffc2b5", "e0614f", "3a8f9e", "b2ecdf", "e07a96", "f9c6cf", "52b046", "bfe6a3", "d87e6a", "f6e7cc"])
		piece("Rug", func() -> void:
			frame = Transform3D.IDENTITY
			var c := Vector3((spec[0] + spec[2]) * .5, .0, (spec[1] + spec[3]) * .5)
			var size := Vector2(spec[2] - spec[0], spec[3] - spec[1])
			var field: String = spec[4] if size.x < 2.5 else rug_cream
			var edge: String = hexm(Color(spec[4]), Palette.CREAM, .55) if size.x < 2.5 else spec[4]
			var h := size * .5
			for k in 2:
				var q := h - Vector2.ONE * (.18 * k)
				_quad([c + Vector3(-q.x, .022 + k * .008, -q.y), c + Vector3(q.x, .022 + k * .008, -q.y), c + Vector3(q.x, .022 + k * .008, q.y), c + Vector3(-q.x, .022 + k * .008, q.y)], Vector3.UP, [edge, field][k])
			var q2 := h - Vector2.ONE * .38
			for s in [-1.0, 1.0]:
				_quad([c + Vector3(-q2.x, .036, s * q2.y - .025), c + Vector3(q2.x, .036, s * q2.y - .025), c + Vector3(q2.x, .036, s * q2.y + .025), c + Vector3(-q2.x, .036, s * q2.y + .025)], Vector3.UP, edge)
				_quad([c + Vector3(s * q2.x - .025, .036, -q2.y), c + Vector3(s * q2.x + .025, .036, -q2.y), c + Vector3(s * q2.x + .025, .036, q2.y), c + Vector3(s * q2.x - .025, .036, q2.y)], Vector3.UP, edge))
	# The reading room's floor joints were drawn up to three times over each other: gone, the oak stays plain.
	clear([[25.6, .015, 242.3, 37.45, .06, 257.2]], ["b79b78"])
	for spec in [[-5.4, 224.0, 3.6, sage, honey], [17.6, 225.1, 4.6, teal, honey], [30.6, 261.2, 3.2, teal_light, teal_light]]:
		var a: float = spec[2] * .5
		clear([[spec[0] - a - .05, -.02, spec[1] - a - .05, spec[0] + a + .05, .035, spec[1] + a + .05]], ["52b046", "f6e7cc", "f7cf3f", "3a8f9e", "76bebf", "fdf4e3", "b2ecdf"])
		piece("Round rug", func() -> void:
			frame = Transform3D.IDENTITY
			round_rug(Vector3(spec[0], 0, spec[1]), [[spec[2], spec[3]], [spec[2] - .4, rug_cream], [spec[2] * .5, spec[4]], [spec[2] * .5 - .12, rug_cream]]))
	# The two rugs under the library's reading tables and the reading corner's round one are words.
	for spec in [["Reading table rug 1", sage], ["Reading table rug 2", sky]]:
		var rug: Node3D = town.get_node("RelocatedSites/Library/CosyRoom/" + spec[0])
		var box: AABB = at_town(rug.get_node("Model")) * (rug.get_node("Model") as MeshInstance3D).get_aabb()
		clear([[28.5, .02, 249.4, 36.45, .056, 253.4]], ["df604e", "3d93d6"])
		redraw(rug, func() -> void:
			frame = Transform3D(Basis.IDENTITY, -base)
			var c := box.get_center()
			soft_rug(Vector3(c.x, .035, c.z), Vector2(box.size.x, box.size.z), spec[1], rug_cream, spec[1]))

## Every slab-legged work table: rounded oak top, tapered legs, a drawer cupboard.
func tables() -> void:
	var shades := {"Art table": rose, "Instrument table": rose, "Computer desk": teal, "Reading table": sage}
	for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if not is_instance_valid(view) or not view.mesh is BoxMesh or view.get_parent() == null: continue
		var paint := _plain_colour(view, 0) as BaseMaterial3D
		if paint == null: continue
		var hex := paint.albedo_color.to_html(false)
		var holder := view.get_parent() as Node3D
		var size: Vector3 = view.mesh.size
		var desk := hex == "b97f4a" and size.y < .08 and maxf(size.x, size.z) > 2.0 and holder.get_children().any(func(n): return String(n.name).contains("leg"))
		if not desk and not (hex == "a38d72" and size.y < .2 and maxf(size.x, size.z) > 1.0): continue
		var box := at_town(view) * view.get_aabb()
		var foot := .06 if desk else 0.0
		box = AABB(Vector3(box.position.x, foot, box.position.z), Vector3(box.size.x, box.end.y - foot, box.size.z))
		var tint: String = shades.get(String(holder.name), sage)
		if box.position.x < -4 and box.position.z > 243: tint = rose
		elif box.position.x < -4: tint = teal
		elif box.position.z < 224: tint = sky
		if holder.name == &"Computer desk": tint = teal
		for leg in holder.get_children():
			if String(leg.name).contains("leg") or String(leg.name).begins_with("@Node3D"): strip(leg)
		redraw(holder, func() -> void: work_table(box, tint, holder.name != &"Reading table" and not str(holder.get_meta("word_key", "")) == "reading table"))
	for view: MeshInstance3D in part.get_node("RetainedLearningObjects").find_children("*", "MeshInstance3D", true, false):
		if view.mesh is BoxMesh and _plain_colour(view, 0) != null and _plain_colour(view, 0).albedo_color.to_html(false) == "687579" and view.mesh.size.y > .7:
			view.get_parent().remove_child(view)
			view.queue_free()
			removed += 1

func shelves() -> void:
	for node in part.get_node("Campus/Wing B/Room 1").get_children():
		if not String(node.name).begins_with("Library bookshelf"): continue
		copy(node, "Library bookshelf", func() -> void:
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
			_case(1.34, 2.1, .46, 4, 5))
	for word in ["bookcase", "bookshelf"]:
		copy(find_word(word, Vector3(18.8 if word == "bookcase" else 20.6, 0, 235.7), .3), "Class bookshelf", func() -> void:
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
			_case(1.22, 1.86, .42, 4, 11))
	# The plain orange backs of the category bookcases: framed boards with children's drawings.
	piece("Bookcase backs", func() -> void:
		wall(Vector3(30.885, .02, 235.555), Vector2(0, 1))
		for k in 3:
			var x := -2.45 + k * 2.45
			soft(Vector3(x, 1.5, .015), Vector3(2.44, 3.0, .05), oak_top, S, .7)
			soft(Vector3(x, 1.86, .035), Vector3(2.16, 1.96, .04), sage_light, S, .5)
			for j in 2:
				soft(Vector3(x + (j - .5) * 1.09, .5, .035), Vector3(1.02, .62, .04), hexm(Palette.WOOD, Palette.CREAM, .45), S, .7)
			for j in 3:
				var p := Vector3(x + (j - 1) * .66, 1.95 + .16 * ((j + k) % 2), .06)
				_drawing(p, Vector2(.52, .66), (j + k * 3) % 5)
			plain(Vector3(x, 1.06, .075), Vector3(2.0, .05, .1), oak_top))

## A child's drawing pinned on a board: sun and hill, boat, flower, house or fish.
func _drawing(c: Vector3, size: Vector2, kind: int) -> void:
	var paper: String = [white, hexm(Palette.SUN, Palette.WHITEWASH, .75), hexm(Palette.accent("sky", 0), Palette.WHITEWASH, .55), white, hexm(Palette.PIG, Palette.WHITEWASH, .7)][kind]
	var h := size * .5
	var flat_quad := func(x0: float, y0: float, x1: float, y1: float, tint: String, lift: float) -> void:
		_quad([c + Vector3(x0 * h.x, y0 * h.y, lift), c + Vector3(x1 * h.x, y0 * h.y, lift), c + Vector3(x1 * h.x, y1 * h.y, lift), c + Vector3(x0 * h.x, y1 * h.y, lift)], Vector3(0, 0, 1), tint)
	var round_dot := func(x: float, y: float, r: float, tint: String, lift: float) -> void:
		_quad(range(9).map(func(i): return c + Vector3(x * h.x + cos(i * TAU / 9) * r, y * h.y + sin(i * TAU / 9) * r, lift)), Vector3(0, 0, 1), tint)
	flat_quad.call(-1, -1, 1, 1, paper, .002)
	match kind:
		0:
			flat_quad.call(-.8, -.8, .8, -.35, sage, .006)
			round_dot.call(.35, .4, .09, honey, .006)
		1:
			flat_quad.call(-.8, -.8, .8, -.4, sky, .006)
			flat_quad.call(-.5, -.4, .5, -.18, clay, .008)
			_quad([c + Vector3(0, -.14 * h.y, .008), c + Vector3(.5 * h.x, -.14 * h.y, .008), c + Vector3(0, .6 * h.y, .008)], Vector3(0, 0, 1), white)
		2:
			flat_quad.call(-.04, -.8, .06, .1, sage, .006)
			for i in 5: round_dot.call(cos(i * TAU / 5) * .34, .25 + sin(i * TAU / 5) * .27, .065, rose, .008)
			round_dot.call(0, .25, .05, honey, .01)
		3:
			flat_quad.call(-.5, -.7, .5, .1, honey, .006)
			_quad([c + Vector3(-.65 * h.x, .1 * h.y, .008), c + Vector3(.65 * h.x, .1 * h.y, .008), c + Vector3(0, .65 * h.y, .008)], Vector3(0, 0, 1), clay)
			flat_quad.call(-.13, -.7, .13, -.25, teal, .008)
		4:
			round_dot.call(-.1, 0, .13, sky, .006)
			_quad([c + Vector3(.25 * h.x, 0, .008), c + Vector3(.7 * h.x, -.28 * h.y, .008), c + Vector3(.7 * h.x, .28 * h.y, .008)], Vector3(0, 0, 1), teal)
	round_dot.call(0, .86, .02, clay, .02)

## A bookcase standing on y 0, back at -z, books facing +z.
func _case(w: float, h: float, d: float, rows: int, seed_value: int) -> void:
	plain(Vector3(0, h * .5, -d * .5 + .02), Vector3(w - .06, h - .06, .04), hexm(Palette.WOOD, Palette.CREAM, .5))
	for x in [-w * .5 + .035, w * .5 - .035]:
		plain(Vector3(x, h * .5, 0), Vector3(.07, h, d), oak_top)
	var step := (h - .16) / rows
	for j in rows:
		plain(Vector3(0, .1 + j * step, 0), Vector3(w - .12, .05, d - .02), oak_top)
		books(-w * .5 + .1, w * .5 - .1 - .28 * (j % 2), .125 + j * step, d * .5 - .06, BOOK_TINTS[0], seed_value + j, step - .12)
	puff(Vector3(0, h - .01, 0), Vector3(w + .06, .09, d + .06), oak_top, S, .7)

## Rounded lockers in two calm blues with vents and brass handles.
func lockers() -> void:
	for path in ["Campus/Wing A/Lockers", "Campus/Wing B/Lockers"]:
		var node: Node3D = part.get_node(path)
		var c := at_town(node).origin
		redraw(node, func() -> void:
			wall(Vector3(c.x, 0, 242.08), Vector2(0, -1))
			plain(Vector3(0, .05, .22), Vector3(3.4, .1, .4), oak_top)
			plain(Vector3(0, .99, .21), Vector3(3.46, 1.78, .42), teal)
			for k in 7:
				var x := -1.5 + k * .5
				soft(Vector3(x, .99, .43), Vector3(.47, 1.72, .05), [sky, teal_light, sage][k % 3], S, .8)
				for j in 3: plain(Vector3(x, 1.6 - j * .06, .46), Vector3(.24, .022, .012), teal)
				plain(Vector3(x + .15, 1.02, .475), Vector3(.035, .17, .04), brass)
			puff(Vector3(0, 1.92, .23), Vector3(3.6, .09, .5), oak_top, S, .7))

func nurse() -> void:
	var room: Node3D = part.get_node("Campus/Wing A/Room 3")
	for title in ["Nurse bed", "Nurse bed2"]:
		var node: Node3D = room.get_node(title)
		var z := at_town(node).origin.z
		# Head on the east wall. The mattress top and the headboard stay where they were: the library's stamp coin spins over one of them.
		redraw(node, func() -> void:
			wall(Vector3(37.22, .06, z), Vector2(-1, 0))
			soft(Vector3(0, .25, 1.33), Vector3(1.62, .18, 2.56), white, S, .5)
			puff(Vector3(0, .4, 1.34), Vector3(1.52, .22, 2.46), white, S, .7)
			puff(Vector3(0, .44, 1.82), Vector3(1.6, .19, 1.56), teal_light, S, .8)
			puff(Vector3(0, .51, 1.08), Vector3(1.62, .08, .24), white, S, .9))
		also(node, "Bed legs", func() -> void:
			wall(Vector3(37.22, .06, z), Vector2(-1, 0))
			for x in [-.7, .7]:
				for d in [.2, 2.46]: disc(Vector3(x, .1, d), Vector3(.09, .2, .09), oak_top, 7, 1.3))
		also(node, "Headboard", func() -> void:
			wall(Vector3(37.22, .06, z), Vector2(-1, 0))
			puff(Vector3(0, .58, .22), Vector3(1.02, .24, .2), white, S, .95)
			puff(Vector3(0, .72, .05), Vector3(1.7, 1.12, .12), oak_top, S, .7)
			puff(Vector3(0, .8, .12), Vector3(1.44, .8, .1), sage_light, S, .8))
	# The screen between the beds: a folded curtain on a brass rail.
	clear([[33.9, .15, 260.8, 37.3, 2.5, 261.05]], ["dff3f4"])
	piece("Nurse curtain", func() -> void:
		wall(Vector3(35.6, 0, 260.92), Vector2(0, 1))
		pipe([Vector3(-1.7, 2.45, 0), Vector3(1.7, 2.45, 0)], .025, brass, 5)
		drape(-1.6, 1.6, .25, 2.42, 0, sage_light, hexm(Color(sage_light), Palette.WHITEWASH, .4), 11, .05))
	# Medicine cabinet: cream doors with the red cross, bottles behind the glass row, a wooden top.
	var cabinet: Node3D = room.get_node("Medicine cabinet")
	for child in cabinet.get_children():
		if child is Node3D and not child is MeshInstance3D: strip(child)
	redraw(cabinet, func() -> void:
		wall(Vector3(32.2, .06, 265.0), Vector2(0, -1))
		plain(Vector3(0, .06, .2), Vector3(1.5, .12, .36), oak_top)
		plain(Vector3(0, .94, .19), Vector3(1.58, 1.66, .38), sage)
		for x in [-.39, .39]:
			soft(Vector3(x, .62, .39), Vector3(.76, .92, .05), white, S, .7)
			ball(Vector3(x - signf(x) * .3, .7, .43), Vector3(.06, .06, .06), brass, 6)
		plain(Vector3(0, 1.44, .385), Vector3(1.44, .56, .012), hexm(Palette.accent("sky", 0), Palette.WHITEWASH, .55))
		for k in 7:
			disc(Vector3(-.6 + k * .2, 1.27, .4), Vector3(.12, .2 + .06 * (k % 3), .05), [rose, honey, sky][k % 3], 7)
		for y in [1.14, 1.75]: plain(Vector3(0, y, .4), Vector3(1.52, .05, .05), white)
		for x in [-.75, 0.0, .75]: plain(Vector3(x, 1.44, .4), Vector3(.05, .6, .05), white)
		plain(Vector3(0, .64, .425), Vector3(.13, .42, .02), clay)
		plain(Vector3(0, .64, .426), Vector3(.42, .13, .02), clay)
		puff(Vector3(0, 1.8, .22), Vector3(1.72, .09, .5), oak_top, S, .7))

func canteen() -> void:
	var hall: Node3D = part.get_node("Campus/Canteen")
	# The pink and cream checkers settle into two warm stone tones.
	var tile := part.get_node("Interior finish/Canteen floor finish") as MeshInstance3D
	var seen := {}
	for c: Color in tile.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]: seen[c.to_html(false)] = true
	var warm := {}
	for hex: String in seen:
		var c := Color(hex)
		if c.r - c.b > .1 and c.r - c.g > .07 and c.r > .85: warm[hex] = Palette.CREAM_DEEP.lerp(Palette.STONE, .22)
	recolour(tile, warm)
	# Benches in sage instead of pink; a soft edge of the same colour on the tables.
	var known := {}
	for view: MeshInstance3D in hall.find_children("Soft seat", "MeshInstance3D", true, false):
		var old: Mesh = view.mesh
		if not known.has(old):
			var pinks := {}
			for c: Color in old.surface_get_arrays(0)[Mesh.ARRAY_COLOR]:
				if c.r > .8 and c.r - c.g > .15 and c.b > .45: pinks[c.to_html(false)] = Color(sage)
			recolour(view, pinks)
			known[old] = view.mesh
		view.mesh = known[old]
	# The serving counter: boarded front, oak top and tray rail; a tiled back wall under the menu.
	redraw(hall.get_node("Serving counter"), func() -> void:
		wall(Vector3(10, .0, 276.25), Vector2(0, -1))
		plain(Vector3(0, .07, .38), Vector3(9.8, .14, .66), oak_top)
		plain(Vector3(0, .56, .39), Vector3(9.9, .9, .74), sage)
		for k in 9:
			var x := -4.4 + k * 1.1
			soft(Vector3(x, .55, .77), Vector3(1.04, .74, .05), sage, S, .7)
			plain(Vector3(x, .55, .79), Vector3(.8, .5, .02), sage_light)
		for y in [.8]:
			for z in [.93, 1.03, 1.13]:
				pipe([Vector3(-4.8, y, z), Vector3(4.8, y, z)], .022, brass, 5)
		for k in 6: soft(Vector3(-4.5 + k * 1.8, .76, .95), Vector3(.06, .05, .4), brass)
		puff(Vector3(0, 1.0, .4), Vector3(10.2, .11, .96), oak_top, S, .7))
	repaint([4.4, 2.4, 274.9, 15.8, 3.4, 276.8], {"e0614f": Palette.CORAL.lerp(Palette.TERRACOTTA, .3).lerp(Palette.CREAM, .14)})
