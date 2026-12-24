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

## The library half of the building hangs under its own old site.
var library: Node3D

func build(the_town: Node3D, main) -> void:
	library = the_town.get_node("RelocatedSites/Library")
	start(the_town, main, the_town.get_node("Buildings/School"), "Soft rooms")
	flower_boxes()
	rugs()
	tables()
	shelves()
	lockers()
	full_round = true # a bed's lying place is measured from its cushions
	nurse()
	full_round = false
	canteen()
	lamps()
	library_nook()
	book_wall()
	flags()
	genre_corner()
	office_desk()
	desks()
	chairs()
	soft_colours()
	ranges()
	class_front()
	class_corner()
	craft_shelves()
	cloakroom()
	welcome()
	music_stage()
	instrument_wall()
	slivers()
	plants()
	slim()
	halve()
	done("SCHOOL soft rooms")

## Striped rugs become plain bordered ones in the colour of their room.
func rugs() -> void:
	clear([[-15.6, -.02, 250.0, -5.7, .035, 254.8], [8.8, -.02, 221.6, 11.2, .035, 237.8]], ["e07a96", "f9c6cf", "fdf4e3", "d87e6a", "f6e7cc"])
	for spec in [[.2, 236.5, 6.8, 238.2, sky], [-13.6, 226.62, -7.4, 231.22, rose], [-13.5, 233.7, -6.5, 237.1, teal],
			[27.2, 236.45, 33.8, 237.95, teal], [-12.9, 246.8, -6.3, 249.4, sky],
			[12.9, 228.7, 20.5, 231.3, sage], [9.05, 224.2, 10.95, 237.5, hexm(Palette.TERRACOTTA, Palette.CORAL_LIGHT, .45)]]:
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
				for j in 3: panel(x - .12, 1.59 - j * .06, x + .12, 1.612 - j * .06, .46, teal)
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

# ------------------------------------------------------------------------------- shared parts

## Long boards and thin tops: a bevelled box looks the same as the kitchen's fully rounded one for less than half.
var full_round := false

func puff(c: Vector3, s: Vector3, tint: String, f := S, roundness := .6) -> void:
	var sides := [s.x, s.y, s.z]
	sides.sort()
	if sides[0] < .21 and sides[2] > .7 and not full_round: kit.soft_box(frame * c, s, tint, f, turned(Vector3.ZERO), clampf(roundness, .5, .8))
	else: super(c, s, tint, f, roundness)

## Every piece stands at its own place and is seen up to 70 m, so the bake keeps the rooms apart: with all
## of them at the town's origin one mesh ran through the whole building and every room drew it.
func piece(title: String, draw: Callable) -> void:
	var before: int = 0 if fin.root == null else fin.root.get_child_count()
	super(title, draw)
	if _together or fin.root.get_child_count() == before: return
	var view := fin.root.get_child(-1) as MeshInstance3D
	var old := view.mesh as ArrayMesh
	var middle := old.get_aabb().get_center()
	var fresh := ArrayMesh.new()
	fresh.resource_name = old.resource_name
	for s in old.get_surface_count():
		var arrays := old.surface_get_arrays(s)
		arrays[Mesh.ARRAY_VERTEX] = Transform3D(Basis.IDENTITY, -middle) * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		fresh.surface_set_material(s, old.surface_get_material(s))
	view.mesh = fresh
	view.position = middle
	view.visibility_range_end = 70.0

## The top and bottom faces of the thin wall rails and paint edges, one or two centimetres deep and above
## eye height: thousands of triangles nobody can see. (Exact colours: the ceiling beams are one shade away.)
func slivers() -> void:
	const PAINTS := ["cc9f74", "a6d4ce", "dbba98", "cde4ed", "b1cdc8", "d4deb4", "fad8d7"]
	var gone := 0
	for top in [part, library]:
		for view: MeshInstance3D in top.find_children("*", "MeshInstance3D", true, false):
			if not (view.mesh is ArrayMesh and view.get_meta("baked_merge", "") in MERGED): continue
			var pose := at_town(view)
			var old := view.mesh as ArrayMesh
			var fresh := ArrayMesh.new()
			fresh.resource_name = old.resource_name
			var before := gone
			for s in old.get_surface_count():
				var arrays := old.surface_get_arrays(s)
				var kept := PackedInt32Array()
				if arrays[Mesh.ARRAY_COLOR] != null:
					var points: PackedVector3Array = pose * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
					var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
					for t in range(0, ids.size(), 3):
						var a := points[ids[t]]
						var b := points[ids[t + 1]]
						var c := points[ids[t + 2]]
						var face := (b - a).cross(c - a)
						var long := maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a)))
						if minf(a.y, minf(b.y, c.y)) > 3.0 and absf(face.y) > .95 * face.length() and face.length() < .04 * long and arrays[Mesh.ARRAY_COLOR][ids[t]].to_html(false) in PAINTS:
							gone += 1
						else: kept.append_array(PackedInt32Array([ids[t], ids[t + 1], ids[t + 2]]))
					arrays[Mesh.ARRAY_INDEX] = kept
					if kept.is_empty(): continue
				fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
				fresh.surface_set_material(fresh.get_surface_count() - 1, old.surface_get_material(s))
			if gone > before and fresh.get_surface_count() > 0: view.mesh = fresh
	cut += gone
	print("  slivers: %d triangles" % gone)

## The potted plants' leaf balls had far more sides than a leaf needs: four rounded clumps each.
func plants() -> void:
	const GREENS := ["45a83c", "5aa83a", "8fd067"]
	for spec in [[12.6, 221.9], [21.6, 221.9], [11.4, 228.8], [11.4, 236.95], [-1.2, 238.1], [-1.35, 228.1], [-16.9, 240.56], [-4.2, 255.0], [-16.8, 242.9], [35.9, 241.6], [13.6, 241.6], [-16.2, 238.4]]:
		var box := AABB()
		for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			if not (view.mesh is ArrayMesh and view.get_meta("baked_merge", "") in MERGED): continue
			var pose := at_town(view)
			if not (pose * view.get_aabb()).grow(1.0).has_point(Vector3(spec[0], .8, spec[1])): continue
			for s in view.mesh.get_surface_count():
				var arrays: Array = view.mesh.surface_get_arrays(s)
				if arrays[Mesh.ARRAY_COLOR] == null: continue
				for k in arrays[Mesh.ARRAY_VERTEX].size():
					if not _tint_in(arrays[Mesh.ARRAY_COLOR][k], GREENS): continue
					var p: Vector3 = pose * arrays[Mesh.ARRAY_VERTEX][k]
					if absf(p.x - spec[0]) < .8 and absf(p.z - spec[1]) < .8 and p.y > .5 and p.y < 1.5:
						box = AABB(p, Vector3.ZERO) if box.size == Vector3.ZERO and box.position == Vector3.ZERO else box.expand(p)
		if box.size.y < .3 or box.size.x > 1.1:
			print("  no plant at ", spec, " ", box)
			continue
		clear([[box.position.x, box.position.y, box.position.z, box.end.x, box.end.y, box.end.z]], GREENS)
		piece("Plant", func() -> void:
			frame = Transform3D(Basis.IDENTITY, box.get_center())
			var greens := [hexm(Palette.LEAF_DARK, Palette.LEAF, .15), hexm(Palette.LEAF_DARK, Palette.LEAF, .4), hexm(Palette.LEAF_DARK, Palette.LEAF, .62)]
			for k in 3:
				var a := k * TAU / 3 + .4
				kit.ball(frame * (Vector3(cos(a) * .2, -.1 + .03 * k, sin(a) * .2) * box.size), box.size * Vector3(.64, .66, .64), greens[k % 2], S, Vector3.ZERO, 6)
			kit.ball(frame * (Vector3(0, .2, 0) * box.size), box.size * Vector3(.6, .6, .6), greens[2], S, Vector3.ZERO, 6))
	# A notebook's wire no wider than a hair, on the music table: 672 triangles.
	clear([[-4.65, 1.7, 246.55, -4.42, 1.8, 247.1]], ["58636c"])
	piece("Notebook wire", func() -> void:
		frame = Transform3D.IDENTITY
		plain(Vector3(-4.53, 1.745, 246.82), Vector3(.04, .04, .38), iron))

## Room meshes longer than 40 m keep full-size corners (tools/mesh_shrink.gd) and are drawn from every room:
## cut in two across their long side, by whole triangles.
func halve() -> void:
	for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if view.get_meta("baked_merge", "") != "room" or view.mesh == null or view.mesh.get_surface_count() != 1: continue
		var box := view.get_aabb()
		if maxf(box.size.x, box.size.z) * view.global_basis.get_scale().x / town.global_basis.get_scale().x <= 40.0: continue
		var axis := 0 if box.size.x > box.size.z else 2
		var arrays: Array = view.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var middles := []
		for t in range(0, ids.size(), 3): middles.append((points[ids[t]][axis] + points[ids[t + 1]][axis] + points[ids[t + 2]][axis]) / 3.0)
		var cut_at: float = box.get_center()[axis]
		var paint: Material = view.mesh.surface_get_material(0)
		for side in 2:
			var place := {}
			var into := []
			into.resize(Mesh.ARRAY_MAX)
			for k in Mesh.ARRAY_MAX:
				if arrays[k] != null and k != Mesh.ARRAY_INDEX and k != Mesh.ARRAY_TANGENT: into[k] = arrays[k].slice(0, 0)
			var fresh_ids := PackedInt32Array()
			for t in middles.size():
				if (middles[t] > cut_at) != (side == 1): continue
				for j in 3:
					var id := ids[t * 3 + j]
					if not place.has(id):
						place[id] = place.size()
						for k in Mesh.ARRAY_MAX:
							if into[k] != null: into[k].append(arrays[k][id])
					fresh_ids.append(place[id])
			var low: Vector3 = into[Mesh.ARRAY_VERTEX][0]
			var high := low
			for p: Vector3 in into[Mesh.ARRAY_VERTEX]:
				low = low.min(p)
				high = high.max(p)
			var middle := (low + high) * .5
			into[Mesh.ARRAY_VERTEX] = Transform3D(Basis.IDENTITY, -middle) * (into[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			into[Mesh.ARRAY_INDEX] = fresh_ids
			var fresh := ArrayMesh.new()
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, into)
			fresh.surface_set_material(0, paint)
			var half := MeshInstance3D.new()
			half.name = "Baked room half"
			half.mesh = fresh
			half.layers = view.layers
			half.cast_shadow = view.cast_shadow
			half.visibility_range_end = view.visibility_range_end
			half.set_meta("baked_merge", "room")
			view.get_parent().add_child(half, true)
			half.owner = town
			half.transform = view.transform * Transform3D(Basis.IDENTITY, middle)
		view.get_parent().remove_child(view)
		view.queue_free()

## Boxes standing against a wall: no back, and no underside below eye height.
var pressed := false

func plain(c: Vector3, s: Vector3, tint: String, f := S) -> void:
	if not pressed:
		super(c, s, tint, f)
		return
	var h := s * .5
	panel(c.x - h.x, c.y - h.y, c.x + h.x, c.y + h.y, c.z + h.z, tint)
	for x in [-1.0, 1.0]:
		_quad([c + Vector3(x * h.x, -h.y, -h.z), c + Vector3(x * h.x, -h.y, h.z), c + Vector3(x * h.x, h.y, h.z), c + Vector3(x * h.x, h.y, -h.z)], Vector3(x, 0, 0), tint)
	for y in ([1.0, -1.0] if c.y - h.y > 1.3 else [1.0]):
		_quad([c + Vector3(-h.x, y * h.y, -h.z), c + Vector3(h.x, y * h.y, -h.z), c + Vector3(h.x, y * h.y, h.z), c + Vector3(-h.x, y * h.y, h.z)], Vector3(0, y, 0), tint)

func against(title: String, draw: Callable) -> void:
	pressed = true
	piece(title, draw)
	pressed = false

## A flat round face toward the room.
func spot(c: Vector3, r: float, tint: String, sides := 8) -> void:
	_quad(range(sides).map(func(i): return c + Vector3(cos(i * TAU / sides) * r, sin(i * TAU / sides) * r, 0)), Vector3(0, 0, 1), tint)

var dark_sage := hexm(Color(sage), Palette.INK_SOFT, .3)
var pale_oak := hexm(Palette.WOOD, Palette.CREAM, .58)
var lamp_glow := hexm(Palette.SUN, Palette.CREAM, .7)

## The front's two window boxes: eleven thousand triangles of leaves too small to see become soft tufts.
func flower_boxes() -> void:
	clear([[.3, .5, 220.1, 7.4, 1.05, 220.8], [12.6, .5, 220.1, 19.7, 1.05, 220.8]], ["5f8a4c", "f7cf3f", "e0614f", "c45ab2", "ef8a3c"], town.get_node("Map facades/SCHOOL"))
	piece("Window box flowers", func() -> void:
		for x0 in [2.8, 17.2]:
			frame = Transform3D(Basis.IDENTITY, Vector3(x0, .6, 220.46))
			for k in 8:
				var x := -1.92 + k * .55
				kit.ball(frame * Vector3(x, .1, 0), Vector3(.66, .36 + .06 * (k % 3), .44), [hexm(Palette.LEAF_DARK, Palette.LEAF, .3), hexm(Palette.LEAF_DARK, Palette.LEAF, .55)][k % 2], S, Vector3.ZERO, 6)
				for j in 3:
					var c := Vector3(x - .18 + j * .18, .29 + .06 * ((k + j) % 2) - .03 * absf(j - 1), -.13)
					for n in [Vector3(0, .35, -1), Vector3.UP]:
						var up := Vector3.UP if n.z < 0 else Vector3(0, 0, 1)
						_quad(range(6).map(func(i): return c + Vector3(cos(i * TAU / 6) * .07, 0, 0) + up * sin(i * TAU / 6) * .07), n.normalized(), [clay, honey, rose][(k + j) % 3]))

## Every ceiling lamp of the front wing: a deep round shade in its room's colour, a little lower.
func lamps() -> void:
	for spec in [[10, 226.2, honey], [10, 233.7, honey], [10, 240.55, honey], [-1, 240.55, honey], [-12, 240.55, honey],
			[17, 233.7, sage], [24.5, 226.7, sage], [24.5, 233.7, sage], [31.5, 226.7, sage], [31.5, 233.7, sage],
			[3.5, 228.2, teal_light], [3.5, 235.2, teal_light], [-10, 226.2, teal_light], [-10, 234.2, teal_light], [-10.5, 245.7, rose], [-10.5, 252.2, rose]]:
		var x: float = spec[0]
		var z: float = spec[1]
		clear([[x - .5, 4.4, z - .5, x + .5, 4.85, z + .5]], ["fdf4e3", "fbe7aa"])
		piece("Lamp", func() -> void:
			frame = Transform3D(Basis.IDENTITY, Vector3(x, 4.05, z))
			plain(Vector3(0, .6, 0), Vector3(.025, .5, .025), brass)
			turn(Vector3.ZERO, [Vector2(.46, 0), Vector2(.42, .17), Vector2(.25, .33), Vector2(0, .39)], spec[2], 10)
			turn(Vector3.ZERO, [Vector2(0, .1), Vector2(.45, .004)], cream, 10)
			kit.ball(frame * Vector3(0, .05, 0), Vector3(.26, .22, .26), lamp_glow, S, Vector3.ZERO, 5))
	clear([[16.5, 4.4, 226.2, 17.5, 6.1, 227.2]], ["fdf4e3", "fbe7aa", "33454d"])

## Book spines seen from the front: a front and a top each. Backs of the books are against dark wood.
func _spines(x0: float, x1: float, y: float, z: float, high: float, seed_value: int, tints := []) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var x := x0
	while x < x1 - .07:
		var w := minf(rng.randf_range(.08, .15), x1 - x)
		var h := high * rng.randf_range(.74, 1.0)
		var from: Array = BOOK_TINTS[0] if tints.is_empty() else tints
		var tint: String = from[rng.randi() % from.size()]
		_quad([Vector3(x, y, z), Vector3(x + w - .012, y, z), Vector3(x + w - .012, y + h, z), Vector3(x, y + h, z)], Vector3(0, 0, 1), tint)
		_quad([Vector3(x, y + h, z), Vector3(x + w - .012, y + h, z), Vector3(x + w - .012, y + h, z - .2), Vector3(x, y + h, z - .2)], Vector3.UP, tint)
		x += w

## Low shelf unit with a rounded top on the wall frame, `l` long: bays of books ("b"), boxes ("o") or picture books ("p").
func _low_case(l: float, h: float, d: float, bays: String, rows := 2, seed_value := 3, body := "") -> void:
	var tint := oak_top if body == "" else body
	plain(Vector3(0, h * .5, .03), Vector3(l - .06, h - .06, .03), dark_sage if body == "" else hexm(Color(body), Palette.INK_SOFT, .3))
	plain(Vector3(0, .05, d * .5), Vector3(l - .08, .1, d - .08), hexm(Palette.WOOD, Palette.CREAM, .12))
	var n := bays.length()
	var w := l / n
	for k in n + 1:
		plain(Vector3(-l * .5 + .03 + (l - .06) * k / n, h * .5, d * .5), Vector3(.06, h - .06, d), tint)
	var step := (h - .16) / rows
	for j in rows:
		plain(Vector3(0, .11 + step * j, d * .5), Vector3(l - .08, .05, d - .02), tint)
		for k in n:
			var x := -l * .5 + w * (k + .5)
			var y := .135 + step * j
			match bays[(k + j * 2) % n]:
				"b": _spines(x - w * .5 + .08, x + w * .5 - .1, y, d - .08, step - .1, seed_value + k + j * 9)
				"o":
					soft(Vector3(x, y + (step - .16) * .5, d - .07), Vector3(w - .16, step - .16, .06), [honey, teal_light, sage_light][(k + j) % 3], S, .8)
					panel(x - w * .12, y + (step - .16) * .56, x + w * .12, y + (step - .16) * .68, d - .038, white)
				"p":
					for i in 2: _drawing(Vector3(x + (i - .5) * w * .42, y + step * .4, d - .1), Vector2(w * .36, step * .74), (k + j + i * 2) % 5)
	puff(Vector3(0, h, d * .5 + .01), Vector3(l + .08, .1, d + .08), oak_top, S, .7)

## Small things a class has made, standing in a row: paper house, clay pot with a flower, book pile, paper boat.
func _made(x0: float, x1: float, y: float, z: float, count: int, first := 0) -> void:
	for k in count:
		var c := Vector3(lerpf(x0, x1, (k + .5) / count), y, z)
		match (k + first) % 4:
			0:
				var wide := .3
				plain(c + Vector3(0, .12, 0), Vector3(wide, .24, .2), [white, honey][k % 2])
				for s in [-1.0, 1.0]:
					_quad([c + Vector3(s * .2, .22, .13), c + Vector3(0, .41, .13), c + Vector3(0, .41, -.13), c + Vector3(s * .2, .22, -.13)], Vector3(s, .9, 0).normalized(), clay)
				flat([Vector2(c.x - .15, y + .24), Vector2(c.x + .15, y + .24), Vector2(c.x, y + .39)], c.z + .1, [white, honey][k % 2])
				panel(c.x - .045, y, c.x + .045, y + .14, c.z + .104, teal)
			1:
				turn(c, [Vector2(0, 0), Vector2(.07, 0), Vector2(.12, .09), Vector2(.08, .23), Vector2(0, .21)], [clay, teal][k / 4 % 2], 7)
				panel(c.x - .012, y + .2, c.x + .012, y + .42, c.z, sage)
				for i in 5: spot(c + Vector3(cos(i * TAU / 5) * .06, .44 + sin(i * TAU / 5) * .06, .01), .045, rose, 6)
				spot(c + Vector3(0, .44, .016), .04, honey, 6)
			2:
				for j in 3:
					plain(c + Vector3(.015 * (j % 2), .035 + j * .07, 0), Vector3(.34 - j * .03, .064, .22), [sky, honey, clay][j])
			3:
				_quad([c + Vector3(-.2, .14, .07), c + Vector3(-.1, 0, .05), c + Vector3(.1, 0, .05), c + Vector3(.2, .14, .07)], Vector3(0, 0, 1), sky)
				_quad([c + Vector3(-.13, .14, .03), c + Vector3(.13, .14, .03), c + Vector3(0, .36, .03)], Vector3(0, 0, 1), white)

# ------------------------------------------------------------------------------- library

## The heart of the front library: beanbags on their round rug under a cloth canopy, low shelves behind.
func library_nook() -> void:
	piece("Canopy", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(17.6, 0, 225.1))
		const N := 12
		var rows := [Vector2(0, 5.25), Vector2(.42, 4.5), Vector2(1.05, 3.85), Vector2(1.95, 3.35)]
		for i in N:
			var tint: String = [rug_cream, sage_light][i % 2]
			var a := Vector3(cos(i * TAU / N), 0, sin(i * TAU / N))
			var b := Vector3(cos((i + 1) * TAU / N), 0, sin((i + 1) * TAU / N))
			var m := (a + b).normalized()
			for face in [1.0, -1.0]:
				for j in 3:
					var p: Vector2 = rows[j]
					var q: Vector2 = rows[j + 1]
					var points := [a * p.x + Vector3.UP * p.y, b * p.x + Vector3.UP * p.y, b * q.x + Vector3.UP * q.y, a * q.x + Vector3.UP * q.y]
					if j == 0: points.remove_at(0)
					_quad(points, (m * .6 + Vector3.UP).normalized() * face, tint)
				var r: float = rows[3].x
				_quad([a * r + Vector3.UP * 3.35, b * r + Vector3.UP * 3.35, b * r + Vector3.UP * 3.18, (a * .2 + b * .8) * r + Vector3.UP * 3.08, (a + b) * .5 * r + Vector3.UP * 3.03, (a * .8 + b * .2) * r + Vector3.UP * 3.08, a * r + Vector3.UP * 3.18], m * face, [sage, honey][i % 2])
		pipe([Vector3(0, 5.2, 0), Vector3(0, 6.02, 0)], .025, brass, 4)
		plain(Vector3(0, 4.3, 0), Vector3(.02, 1.4, .02), brass)
		ball(Vector3(0, 3.6, 0), Vector3(.42, .42, .42), lamp_glow, 9))
	against("Nook shelves", func() -> void:
		wall(Vector3(17.2, 0, 221.27))
		_low_case(7.2, 1.2, .44, "bpbobpb", 2, 21)
		_made(-3.4, -.4, 1.25, .24, 3, 1)
		_made(1.9, 3.4, 1.25, .24, 2, 0))
	block(Vector3(13.6, 0, 221.27), Vector3(20.8, 1.25, 221.73))

## The reading room's bare long wall: three arches of books with a ladder on a brass rail.
func book_wall() -> void:
	for top in [part, library]: clear([[25.6, .02, 246.8, 25.78, 3.1, 255.4]], ["7e9e8e", "b97e4a", "f2e6cf"], top)
	clear([[25.7, 0, 243.5, 26.55, .9, 246.45]], ["87664c"], library)
	against("Arched bookcase", func() -> void:
		wall(Vector3(25.68, .03, 251.1), Vector2(1, 0))
		const D := .44
		const TALL := 3.02
		plain(Vector3(0, TALL * .5, .02), Vector3(8.9, TALL, .04), dark_sage)
		plain(Vector3(0, .06, D * .5), Vector3(8.96, .12, D), hexm(Palette.WOOD, Palette.CREAM, .12))
		for k in 4:
			plain(Vector3(-4.41 + k * 2.94, 1.5, D * .5 + .02), Vector3(.2, 3.0, D + .04), oak_top)
		for k in 3:
			var c := -2.94 + k * 2.94
			# Cupboards below, shelves above.
			plain(Vector3(c, .38, D * .5 - .02), Vector3(2.74, .56, D - .04), sage)
			for j in 3:
				soft(Vector3(c + (j - 1) * .91, .39, D - .02), Vector3(.86, .48, .05), sage_light, S, .8)
				plain(Vector3(c + (j - 1) * .91 + .3, .47, D + .02), Vector3(.05, .05, .04), brass)
			soft(Vector3(c, .7, D * .5 + .03), Vector3(2.76, .08, D + .06), oak_top, S, .7)
			for j in 3:
				var y := .74 + j * .56
				if j > 0: plain(Vector3(c, y - .025, D * .5), Vector3(2.74, .05, D - .02), oak_top)
				if k == 1:
					for i in 5: _drawing(Vector3(c + (i - 2) * .52, y + .24, D - .14), Vector2(.4, .44), (i * 2 + j) % 5)
				else:
					_spines(c - 1.33, c + (1.3 if j != 1 else .75), y, D - .1, .44, 40 + k * 5 + j)
			if k != 1: _made(c + .75, c + 1.3, 1.3, D * .5, 1, 1)
			# Arched head.
			var top_y := 2.95
			var old := Vector2(-1.27, 2.3)
			for i in range(1, 11):
				var a := PI - i * PI / 10
				var p := Vector2(cos(a) * 1.27, 2.3 + sin(a) * .5)
				_quad([Vector3(c + old.x, old.y, D), Vector3(c + p.x, p.y, D), Vector3(c + p.x, top_y, D), Vector3(c + old.x, top_y, D)], Vector3(0, 0, 1), oak_top)
				_quad([Vector3(c + old.x, old.y, D), Vector3(c + p.x, p.y, D), Vector3(c + p.x, p.y, .04), Vector3(c + old.x, old.y, .04)], -Vector3((old.x + p.x) * .4, 1, 0).normalized(), pale_oak)
				old = p
			for s in [-1.0, 1.0]: plain(Vector3(c + s * 1.32, 1.52, D - .03), Vector3(.1, 1.56, .06), oak_top)
			# A brass picture lamp over each arch.
			ball(Vector3(c, 2.87, D + .1), Vector3(.24, .13, .15), lamp_glow, 7)
		puff(Vector3(0, TALL, D * .5 + .03), Vector3(9.16, .14, D + .16), oak_top, S, .8)
		# The ladder and its rail.
		pipe([Vector3(-4.3, 2.18, D + .1), Vector3(4.3, 2.18, D + .1)], .025, brass, 5)
		for x in [-3.2, -2.7]:
			pipe([Vector3(x, 0, 1.1), Vector3(x, 2.45, D + .13)], .036, hexm(Palette.WOOD, Palette.CREAM, .1), 5)
		for j in 6:
			var t := (j + .8) / 6.9
			plain(Vector3(-2.95, 2.45 * t, lerpf(1.1, D + .13, t)), Vector3(.52, .045, .09), hexm(Palette.WOOD, Palette.CREAM, .1)))
	piece("Reading runner", func() -> void:
		frame = Transform3D.IDENTITY
		soft_rug(Vector3(27.6, .03, 251.1), Vector2(1.5, 7.6), sage, rug_cream, sage_light))
	block(Vector3(25.68, 0, 246.6), Vector3(26.14, 3.0, 255.6))

## The reading room's three strings of flags: one shape of fewer, larger flags in the room's own colours.
func flags() -> void:
	for spec in [["Rear bunting", Vector3(31.53, 4.8, 257.12), Vector2(0, -1), 11.2], ["West bunting", Vector3(25.71, 4.8, 249.9), Vector2(1, 0), 11.2], ["East bunting", Vector3(37.36, 4.8, 249.9), Vector2(-1, 0), 11.2]]:
		var pose := Transform3D(Basis(Vector3.UP, Finish.yaw_of(spec[2])), spec[1])
		copy_at(library.find_child(spec[0], true, false), "Flags", pose, func() -> void:
			for k in 16:
				var x := -5.6 + k * .7
				var sag := func(t: float) -> float: return -.22 * (1.0 - pow((t / 2.8 if t >= -5.6 and t <= 5.6 else 0.0) - 2.0 * roundf(t / 5.6), 2.0))
				var a: float = sag.call(x)
				var b: float = sag.call(x + .7)
				panel(x, minf(a, b), x + .7, minf(a, b) + .02, .004, oak_top)
				_quad([Vector3(x + .06, a + .01, .008), Vector3(x + .64, b + .01, .008), Vector3(x + .35, (a + b) * .5 - .32, .008)], Vector3(0, 0, 1), [clay, rug_cream, sage, honey][k % 4]))

## Colour sorting side: a sand carpet so the six genre colours stand out, oak posts, the librarian's desk.
func genre_corner() -> void:
	repaint([22, 0, 221, 37.6, .03, 236], {"e8a27c": Palette.CREAM_DEEP.lerp(Palette.STONE, .32).lerp(Palette.TERRACOTTA_LIGHT, .12), "b97e4a": Color(sage)})
	for view: MeshInstance3D in library.find_children("Model", "MeshInstance3D", true, false):
		if not String(view.get_parent().name).begins_with("Bookcase ") or not view.mesh is ArrayMesh: continue
		recolour(view, {"c8823f": Color(pale_oak), "d99448": Color(oak_top), "b8733a": Palette.WOOD.lerp(Palette.CREAM, .2), "e6a85c": Palette.WOOD.lerp(Palette.CREAM, .42), "d8b85a": Color(brass)})
	piece("Bookcase posts", func() -> void:
		for run in [[Vector3(30.885, .02, 235.0), Vector2(0, -1)], [Vector3(36.86, .02, 235.345), Vector2(-1, 0)]]:
			wall(run[0], run[1])
			for x in [-3.72, -1.225, 1.225, 3.72]:
				disc(Vector3(x, 1.5, .02), Vector3(.17, 2.96, .17), oak_top, 9)
				ball(Vector3(x, 3.03, .02), Vector3(.24, .24, .24), brass, 8)
			puff(Vector3(0, .07, .04), Vector3(7.5, .14, .16), oak_top, S, .7))
	redraw(library.find_child("Library help desk", true, false), func() -> void:
		wall(Vector3(36.32, 0, 229.66), Vector2(-1, 0))
		plain(Vector3(0, .06, .42), Vector3(2.36, .12, .78), hexm(Palette.WOOD, Palette.CREAM, .12))
		plain(Vector3(0, .6, .42), Vector3(2.4, .98, .76), sage)
		for k in 4: soft(Vector3(-.87 + k * .58, .62, .81), Vector3(.52, .78, .05), sage_light, S, .8)
		for s in [-1.0, 1.0]:
			for z in [.09, .79]: disc(Vector3(s * 1.19, .56, z), Vector3(.16, 1.1, .16), oak_top, 9)
			kit.soft_box(frame * Vector3(s * 1.2, .62, .44), Vector3(.05, .78, .5), sage_light, S, turned(Vector3.ZERO), .6))
	redraw(library.find_child("Library help desktop", true, false), func() -> void:
		wall(Vector3(36.38, 0, 229.665), Vector2(-1, 0))
		puff(Vector3(0, 1.155, .5), Vector3(2.68, .12, 1.0), oak_top, S, .7))
	piece("Desk things", func() -> void:
		wall(Vector3(36.38, 1.21, 229.665), Vector2(-1, 0))
		disc(Vector3(.95, .02, .4), Vector3(.24, .04, .24), brass, 10)
		plain(Vector3(.95, .2, .4), Vector3(.035, .36, .035), brass)
		turn(Vector3(.95, .34, .42), [Vector2(.2, 0), Vector2(.17, .12), Vector2(.07, .19), Vector2(0, .2)], teal, 11)
		ball(Vector3(.95, .36, .42), Vector3(.17, .12, .17), lamp_glow, 6)
		ball(Vector3(.35, .03, .75), Vector3(.17, .15, .17), brass, 8)
		plain(Vector3(.35, .11, .75), Vector3(.03, .04, .03), clay)
		plain(Vector3(-.2, .03, .5), Vector3(.4, .05, .28), hexm(Palette.WOOD, Palette.CREAM, .12))
		for k in 5: plain(Vector3(-.34 + k * .07, .075, .5), Vector3(.045, .06, .2), white))

## The brown block under the study corner's computer: a panelled desk with an oak top at the same height.
func office_desk() -> void:
	clear([[15.4, -.01, 233.3, 18.6, 1.32, 234.35]])
	piece("Office desk", func() -> void:
		wall(Vector3(17, 0, 233.83))
		plain(Vector3(0, .05, 0), Vector3(2.8, .1, .74), hexm(Palette.WOOD, Palette.CREAM, .12))
		plain(Vector3(0, .65, 0), Vector3(2.9, 1.14, .8), sage)
		for k in 3:
			for turn_by in [0.0, PI]:
				kit.soft_box(frame * Vector3(-.95 + k * .95, .66, .4 if turn_by == 0.0 else -.4), Vector3(.86, .92, .07), sage_light, S, Vector3.ZERO, .7)
		puff(Vector3(0, 1.255, 0), Vector3(3.12, .1, 1.0), oak_top, S, .8))

## Loud blue and green plastic chairs settle into the rooms' own blue and sage; shapes and seats stay.
func chairs() -> void:
	var known := {}
	for top in [part, library]:
		for view: MeshInstance3D in top.find_children("*", "MeshInstance3D", true, false):
			var holder := view.get_parent()
			if str(holder.get_meta("word_key", "")) != "chair" or not view.mesh is ArrayMesh: continue
			if not known.has(view.mesh):
				var old := view.mesh
				recolour(view, {"3d93d6": Color(sky), "a9d8f5": Color(rug_cream), "52b046": Color(sage), "bfe6a3": Color(rug_cream)})
				known[old] = view.mesh
				known[view.mesh] = view.mesh
			view.mesh = known[view.mesh]

## Beanbags, cushions, trophies' boxes and toy boxes: the rooms' own colours instead of plain red, blue, yellow and green.
func soft_colours() -> void:
	var rules := {}
	for pair in [["e0614f", clay], ["2f87cf", sky], ["f7cf3f", honey], ["5aa83a", sage], ["8fd067", sage], ["3a8f9e", teal], ["e07a96", rose]]: rules[pair[0]] = Color(pair[1])
	for pair in [["e78674", clay], ["63a2d4", sky], ["f9d868", honey], ["abd986", sage]]: rules[pair[0]] = Color(pair[1]).lerp(Palette.WHITEWASH, .3)
	for zone in [[-7.5, -.02, 222, -3.4, .8, 226], [15.2, -.02, 222.6, 20, .8, 227.6], [11.35, .02, 234.4, 11.75, .55, 236.4], [-1.72, .05, 224.1, -1.25, .98, 227.1], [-1.72, .05, 229.1, -1.25, .98, 232.1], [-17.4, .05, 233.6, -16.8, .98, 236.8], [-14.1, .05, 221.25, -10.9, .98, 221.8]]:
		repaint(zone, rules)
	var corner := library.get_node("CosyRoom")
	recolour(corner.get_node("Reading corner rug/Model"), {"d9784a": Color(sage), "f3d7a6": Color(rug_cream), "e8a25a": Color(sage_light), "f2c231": Color(honey)})
	for spec in [[1, "e8687a", "ae4e5c", clay], [2, "f2c231", "b69225", honey], [3, "5aa0c8", "447896", sky], [4, "7cc35a", "5d9244", sage]]:
		recolour(corner.get_node("Floor cushion %d/Model" % spec[0]), {spec[1]: Color(spec[3]), spec[2]: Color(spec[3]).lerp(Palette.INK_SOFT, .25)})

## Small room meshes seen up to 270 or 400 m join those seen up to 70 m: nobody sees them from farther indoors.
func ranges() -> void:
	for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if view.get_meta("baked_merge", "") == "room" and view.visibility_range_end > 70.0 and view.visibility_range_end < 500.0:
			view.visibility_range_end = 70.0

# ------------------------------------------------------------------------------- classroom

## The six answer desks: rounded oak tops with a coloured tray underneath, at the same place and height.
func desks() -> void:
	for node in part.find_children("*", "Node3D", true, false):
		if str(node.get_meta("word_key", "")) != "desk": continue
		var box := boxed(node)
		if box.position.x < -.5 or box.end.x > 8 or box.position.z < 229 or box.end.z > 236.5: continue
		var c := box.get_center()
		var high := box.size.y
		copy_at(node, "Class desk", Transform3D(Basis.IDENTITY, Vector3(c.x, box.position.y, c.z)), func() -> void:
			puff(Vector3(0, high - .04, 0), Vector3(1.4, .08, .8), oak_top, S, .8)
			plain(Vector3(0, high - .15, .03), Vector3(1.14, .14, .6), teal_light)
			plain(Vector3(0, high - .14, -.29), Vector3(1.02, .07, .04), teal)
			for x in [-.58, .58]:
				for z in [-.28, .28]: disc(Vector3(x, (high - .08) * .5, z), Vector3(.07, high - .08, .07), oak_top, 7, 1.4)
				plain(Vector3(x, .2, 0), Vector3(.035, .035, .56), oak_top))

## The board gets a shelf over it, a long tray and cubbies under it; the teacher a rounded table.
func class_front() -> void:
	against("Board wall", func() -> void:
		wall(Vector3(3.5, 0, 238.76), Vector2(0, -1))
		puff(Vector3(-.2, 3.62, .19), Vector3(6.0, .11, .38), oak_top, S, .8)
		for x in [-2.7, -.2, 2.3]: soft(Vector3(x, 3.5, .13), Vector3(.12, .16, .24), oak_top)
		_made(-3.0, 2.6, 3.67, .2, 5, 2)
		_low_case(6.3, .6, .4, "obobobo", 1, 31, "")
		plain(Vector3(0, .69, .2), Vector3(6.2, .09, .36), oak_top)
		plain(Vector3(0, .75, .37), Vector3(6.2, .05, .03), oak_top)
		for k in 4: plain(Vector3(-1.2 + k * .3, .745, .3), Vector3(.2, .03, .04), [sky, clay, sage, teal][k]))
	piece("Teacher's table", func() -> void:
		wall(Vector3(-.6, 0, 236.9), Vector2(0, -1))
		for x in [-.62, .62]:
			for z in [-.3, .3]: disc(Vector3(x, .36, z), Vector3(.09, .72, .09), oak_top, 7, 1.3)
		soft(Vector3(0, .46, .27), Vector3(1.24, .5, .06), teal_light, S, .8)
		ball(Vector3(0, .47, .3), Vector3(.26, .26, .05), honey, 8)
		puff(Vector3(0, .77, 0), Vector3(1.52, .1, .86), oak_top, S, .8)
		_made(-.6, -.25, .82, -.05, 1, 2)
		ball(Vector3(-.43, 1.09, -.05), Vector3(.13, .13, .13), clay, 7)
		disc(Vector3(.5, .84, -.1), Vector3(.2, .04, .2), brass, 9)
		plain(Vector3(.5, 1.0, -.1), Vector3(.03, .32, .03), brass)
		turn(Vector3(.5, 1.12, -.1), [Vector2(.17, 0), Vector2(.13, .12), Vector2(0, .17)], teal, 9)
		plain(Vector3(.05, .835, .12), Vector3(.36, .02, .26), white))
	block(Vector3(-1.3, 0, 236.5), Vector3(.1, .82, 237.3))

## Cosy corner at the back of the class: a reading tent on a round rug; shelves carry things the class has made.
func class_corner() -> void:
	piece("Reading tent", func() -> void:
		var turn_by := Transform3D(Basis(Vector3.UP, .62), Vector3(.8, 0, 225.5))
		frame = Transform3D(Basis.IDENTITY, Vector3(.8, 0, 225.5))
		round_rug(Vector3.ZERO, [[3.0, sky], [2.7, rug_cream]])
		frame = turn_by
		const N := 6
		var foot := func(i: int) -> Vector3: return Vector3(sin(i * TAU / N + PI / N) * 1.02, .03, cos(i * TAU / N + PI / N) * 1.02)
		var tip := Vector3(0, 2.2, 0)
		for i in N:
			var a: Vector3 = foot.call(i)
			var b: Vector3 = foot.call(i + 1)
			pipe([a * 1.02, tip + (tip - a) * .13], .025, oak_top, 4)
			if i == N - 1:
				# The way in: two flaps tied back.
				for s in [[a, b], [b, a]]:
					var mid: Vector3 = s[0].lerp(s[1], .2)
					for face in [1.0, -1.0]:
						_quad([s[0], mid, tip.lerp((a + b) * .5, .3), tip], Vector3(0, .4, 1).normalized() * face, sage_light)
				continue
			for face in [1.0, -1.0]:
				var n: Vector3 = Vector3(a.x + b.x, 1.0, a.z + b.z).normalized() * face
				_quad([a, b, tip], n, [rug_cream, sage_light][i % 2])
				_quad([a * 1.004, b * 1.004, b.lerp(tip, .1) * 1.004, a.lerp(tip, .1) * 1.004], n, sage)
		puff(Vector3(-.2, .13, -.15), Vector3(.62, .2, .56), clay, S, .95)
		puff(Vector3(.32, .12, .12), Vector3(.5, .17, .5), honey, S, .95))
	against("Class work", func() -> void:
		for z in [225.6, 230.6]:
			wall(Vector3(-1.72, 1.0, z), Vector2(1, 0))
			puff(Vector3(0, .02, .22), Vector3(3.12, .08, .5), oak_top, S, .8)
			_made(-1.4, 1.4, .06, .22, 4, 0 if z < 228 else 1))
	block(Vector3(.1, 0, 224.8), Vector3(1.5, 1.5, 226.2))

## Craft room: boxes of material and the class's models under the paintings.
func craft_shelves() -> void:
	against("Craft shelf", func() -> void:
		wall(Vector3(-2.02, 0, 229.3), Vector2(-1, 0))
		_low_case(6.6, 1.05, .25, "oobopo", 2, 51) # slim: the walk beside it needs 0.7 m
		_made(-3.1, 3.1, 1.1, .14, 7, 3))
	block(Vector3(-2.28, 0, 226.0), Vector3(-2.02, 1.1, 232.6))
	# Books and picture books behind the beanbags, under the window.
	against("Craft corner", func() -> void:
		wall(Vector3(-5.6, 0, 221.27))
		_low_case(4.6, .9, .4, "pbpb", 2, 55)
		_made(-2.1, 2.1, .95, .2, 3, 0))
	block(Vector3(-7.9, 0, 221.27), Vector3(-3.3, .95, 221.68))

# ------------------------------------------------------------------------------- corridor and hall

## A flat outline in the wall frame with its sides going back `deep` metres.
func _cut_out(points: Array, z: float, deep: float, tint: String) -> void:
	flat(points, z, tint)
	for k in points.size():
		var a: Vector2 = points[k]
		var b: Vector2 = points[(k + 1) % points.size()]
		var out := Vector3(b.y - a.y, a.x - b.x, 0).normalized()
		_quad([Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(b.x, b.y, z - deep), Vector3(a.x, a.y, z - deep)], out, tint)

func _coat(x: float, y: float, z: float, tint: String, small: float) -> void:
	var at := func(px: float, py: float) -> Vector2: return Vector2(x + px * small, y + py * small)
	var dark := hexm(Color(tint), Palette.INK_SOFT, .16)
	for s in [-1.0, 1.0]:
		var sleeve := [at.call(s * .12, -.05), at.call(s * .3, -.5), at.call(s * .2, -.54), at.call(s * .08, -.2)]
		if s > 0: sleeve.reverse()
		_cut_out(sleeve, z + .02, .08, dark)
	_cut_out([at.call(-.22, -.72), at.call(.22, -.72), at.call(.15, -.06), at.call(.06, 0), at.call(-.06, 0), at.call(-.15, -.06)], z + .06, .12, tint)
	panel(x - .006, y - .7 * small, x + .006, y - .1 * small, z + .063, dark)
	for k in 3: spot(Vector3(x + .03, y - (.2 + k * .15) * small, z + .064), .014, white, 5)
	flat([at.call(-.1, -.02), at.call(0, -.14), at.call(.1, -.02), at.call(.05, .05), at.call(-.05, .05)], z + .068, hexm(Color(tint), Palette.WHITEWASH, .35))

func _bag(x: float, y: float, z: float, tint: String) -> void:
	kit.soft_box(frame * Vector3(x, y - .46, z + .02), Vector3(.36, .42, .18), tint, S, turned(Vector3.ZERO), .9)
	soft(Vector3(x, y - .55, z + .12), Vector3(.25, .17, .05), hexm(Color(tint), Palette.WHITEWASH, .35), S, .9)
	line([Vector2(x - .13, y - .28), Vector2(x - .02, y), Vector2(x + .02, y), Vector2(x + .13, y - .28)], .035, z + .03, hexm(Color(tint), Palette.INK_SOFT, .25))

func _hang(slot: int, x: float) -> void:
	match slot:
		0: _coat(x, 1.36, .13, clay, 1.0)
		2: _coat(x, 1.36, .13, sky, .9)
		3: _bag(x, 1.4, .12, honey)
		5: _coat(x, 1.36, .13, sage, 1.0)
		7: _bag(x, 1.4, .12, rose)

## Coat hooks over shoe cubbies on the class side, the pupils' gallery on the other.
func cloakroom() -> void:
	for spec in [[.1, 3.3, 0], [6.2, 3.2, 1]]:
		against("Coat hooks", func() -> void:
			wall(Vector3(spec[0], 0, 239.02))
			var l: float = spec[1]
			_low_case(l, .44, .38, "oboob" if spec[2] == 0 else "boobo", 1, 61 + spec[2])
			soft(Vector3(0, 1.44, .03), Vector3(l, .17, .05), oak_top, S, .9)
			for k in 8:
				var x := -l * .5 + .24 + k * (l - .48) / 7.0
				plain(Vector3(x, 1.43, .085), Vector3(.035, .035, .09), brass)
				_hang((k + spec[2] * 3) % 8, x))
		block(Vector3(spec[0] - spec[1] * .5, 0, 239.02), Vector3(spec[0] + spec[1] * .5, .5, 239.42))
	for spec in [[-13.4, 3.7, 0], [7.25, 3.7, 2]]:
		against("Pupils' gallery", func() -> void:
			wall(Vector3(spec[0], 0, 242.08), Vector2(0, -1))
			var l: float = spec[1]
			puff(Vector3(0, 1.93, .03), Vector3(l, 1.42, .08), oak_top, S, .7)
			soft(Vector3(0, 1.93, .055), Vector3(l - .2, 1.22, .05), sage_light, S, .4)
			for k in 5: _drawing(Vector3((k - 2) * .66, 1.93 + .1 * (k % 2) - .04, .085), Vector2(.54, .72), (k * 2 + spec[2]) % 5)
			_low_case(l, .56, .34, "boobo", 1, 71 + spec[2])
			_made(-l * .5 + .1, l * .5 - .1, .61, .17, 4, spec[2]))
		block(Vector3(spec[0] - spec[1] * .5, 0, 241.7), Vector3(spec[0] + spec[1] * .5, .6, 242.08))

## Inside the front door: an arch with a sun over it, a round-cornered mat, shelves and the framed trophies.
func welcome() -> void:
	against("Door arch", func() -> void:
		wall(Vector3(10, 0, 221.27))
		for s in [-1.0, 1.0]:
			puff(Vector3(s * 1.5, 1.6, .08), Vector3(.26, 3.2, .2), oak_top, S, .7)
			plain(Vector3(s * 1.5, .12, .1), Vector3(.34, .24, .26), pale_oak)
		puff(Vector3(0, 3.24, .09), Vector3(3.36, .2, .26), oak_top, S, .8))
	piece("Door mat", func() -> void:
		frame = Transform3D.IDENTITY
		var outline := func(w: float, d: float, y: float) -> Array:
			var points := []
			for k in 16:
				var a := (k + .5) * TAU / 16
				var corner := Vector2(signf(cos(a)) * (w * .5 - .4), signf(sin(a)) * (d * .5 - .4))
				points.append(Vector3(10 + corner.x + cos(a) * .4, y, 223.0 + corner.y + sin(a) * .4))
			return points
		_quad(outline.call(2.7, 1.8, .024), Vector3.UP, teal)
		_quad(outline.call(2.5, 1.6, .03), Vector3.UP, rug_cream)
		_quad(outline.call(2.4, 1.5, .036), Vector3.UP, teal_light)
		# A half sun rising toward whoever comes in.
		var c := Vector3(10, .042, 222.6)
		_quad(range(9).map(func(i): return c + Vector3(cos(i * PI / 8) * .34, 0, sin(i * PI / 8) * .34)), Vector3.UP, honey)
		for i in 7:
			var a := (i + .5) * PI / 7
			var out := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-out.z, 0, out.x) * .045
			_quad([c + out * .44 - side, c + out * .44 + side, c + out * .68 + side, c + out * .68 - side], Vector3.UP, honey))
	against("Hall shelf", func() -> void:
		wall(Vector3(11.78, 0, 231.0), Vector2(-1, 0))
		_low_case(3.2, .8, .38, "boob", 1, 81)
		_made(-1.5, 1.5, .85, .2, 4, 1)
		# The trophy cabinet: rounded posts, a cornice and an arch with a star.
		wall(Vector3(11.78, 0, 235.4), Vector2(-1, 0))
		for s in [-1.0, 1.0]: puff(Vector3(s * 1.05, .98, .24), Vector3(.14, 1.96, .52), oak_top, S, .7)
		puff(Vector3(0, 1.98, .24), Vector3(2.3, .13, .58), oak_top, S, .8)
		puff(Vector3(0, .05, .24), Vector3(2.26, .12, .56), oak_top, S, .8)
		_quad(range(11).map(func(i): return Vector3(cos(i * PI / 10) * .95, 2.03 + sin(i * PI / 10) * .5, .3)), Vector3(0, 0, 1), oak_top)
		_quad(range(11).map(func(i): return Vector3(cos(i * PI / 10) * .82, 2.05 + sin(i * PI / 10) * .39, .306)), Vector3(0, 0, 1), sage_light)
		for k in 5:
			var a := PI / 2 + k * TAU / 5
			_quad([Vector3(cos(a) * .2, 2.22 + sin(a) * .2, .32), Vector3(cos(a + .63) * .08, 2.22 + sin(a + .63) * .08, .32), Vector3(0, 2.22, .32), Vector3(cos(a - .63) * .08, 2.22 + sin(a - .63) * .08, .32)], Vector3(0, 0, 1), brass))
	block(Vector3(11.4, 0, 229.4), Vector3(11.8, .85, 232.6))

# ------------------------------------------------------------------------------- music room

## A low oak stage under the band's instruments, with curtains, a scalloped pelmet and a painted backdrop.
func music_stage() -> void:
	clear([[-17.4, 3.8, 255.5, -3.6, 4.58, 255.57]], ["7a4a22", "e07a96", "f7cf3f", "3d93d6", "8fd067", "e0614f"])
	var deep_rose := hexm(Color(rose), Palette.TERRACOTTA, .42)
	piece("Stage", func() -> void:
		frame = Transform3D.IDENTITY
		var deck := hexm(Palette.WOOD, Palette.CREAM, .22)
		var front := range(15).map(func(i): return Vector3(lerpf(-16.4, -5.5, i / 14.0), 0, 250.15 - .75 * sin(i * PI / 14)))
		var y := Vector3.UP * .055
		_quad([Vector3(-16.4, .055, 255.56)] + front.map(func(p): return p + y) + [Vector3(-5.5, .055, 255.56)], Vector3.UP, deck)
		for k in range(1, 9):
			var z := 250.3 + k * .6
			_quad([Vector3(-16.4, .058, z), Vector3(-5.5, .058, z), Vector3(-5.5, .058, z + .025), Vector3(-16.4, .058, z + .025)], Vector3.UP, hexm(Palette.WOOD, Palette.CREAM, .06))
		for i in 14:
			var a: Vector3 = front[i]
			var b: Vector3 = front[i + 1]
			_quad([a, b, b + y, a + y], Vector3(0, 0, -1), deep_rose)
			_quad([a + y * 1.1, b + y * 1.1, b + y * 1.1 + Vector3(0, 0, .16), a + y * 1.1 + Vector3(0, 0, .16)], Vector3.UP, pale_oak)
			if i % 2 == 0: ball((a + b) * .5 + Vector3(0, .07, .09), Vector3(.15, .13, .15), lamp_glow, 6)
		for x in [-16.4, -5.5]:
			_quad([Vector3(x, 0, 250.15), Vector3(x, .055, 250.15), Vector3(x, .055, 255.56), Vector3(x, 0, 255.56)], Vector3(signf(x + 11), 0, 0), deep_rose))
	against("Curtains", func() -> void:
		wall(Vector3(-10.95, 0, 255.57), Vector2(0, -1))
		# Backdrop: a cream arch with a line of music.
		var arch := [Vector2(-2.9, .06), Vector2(2.9, .06)] + range(13).map(func(i): return Vector2(cos(i * PI / 12) * 2.9, 2.45 + sin(i * PI / 12) * 1.25))
		flat(arch, .03, sage)
		flat([Vector2(-2.72, .06), Vector2(2.72, .06)] + range(13).map(func(i): return Vector2(cos(i * PI / 12) * 2.72, 2.45 + sin(i * PI / 12) * 1.09)), .036, rug_cream)
		var wave := func(x: float) -> float: return 2.2 + .22 * sin(x * 1.5)
		for j in 5:
			line(range(9).map(func(i): return Vector2(-2.2 + i * .55, wave.call(-2.2 + i * .55) + j * .16)), .025, .042, sage)
		for k in 4:
			var x := -1.55 + k * 1.05
			var y: float = wave.call(x) + [.08, .32, .16, .48][k]
			flat(range(9).map(func(i): return Vector2(x + cos(i * TAU / 9) * .13, y + sin(i * TAU / 9) * .1)), .05, deep_rose)
			panel(x + .09, y, x + .13, y + .55, .05, deep_rose)
			flat([Vector2(x + .13, y + .55), Vector2(x + .33, y + .36), Vector2(x + .13, y + .41)], .05, deep_rose)
		for s in [-1.0, 1.0]:
			drape(s * 5.35, s * 2.95, .07, 4.1, .2, rose, hexm(Color(rose), Palette.TERRACOTTA, .2), 7, .07)
			soft(Vector3(s * 4.15, 1.5, .22), Vector3(2.44, .09, .2), brass)
		puff(Vector3(0, 4.2, .22), Vector3(11.1, .18, .44), oak_top, S, .8)
		for k in 14:
			var x := -5.46 + (k + .5) * .78
			var drop := [Vector3(x - .39, 4.14, .41), Vector3(x + .39, 4.14, .41), Vector3(x + .39, 3.86, .41), Vector3(x + .22, 3.72, .41), Vector3(x, 3.67, .41), Vector3(x - .22, 3.72, .41), Vector3(x - .39, 3.86, .41)]
			_quad(drop, Vector3(0, 0, 1), [rose, deep_rose][k % 2]))

## The bare wall by the door: instruments on a pegboard over drawers for the sheet music.
func instrument_wall() -> void:
	against("Pegboard", func() -> void:
		wall(Vector3(-6.75, 0, 242.32))
		puff(Vector3(0, 2.0, .03), Vector3(3.7, 1.8, .08), oak_top, S, .7)
		soft(Vector3(0, 2.0, .055), Vector3(3.5, 1.6, .05), pale_oak, S, .4)
		for x in [-1.42, -.62]: _strings(Vector3(x, 1.62, .11), .95 if x < -1 else .8, clay if x < -1 else brass)
		# Tambourine, triangle, maracas, trumpet.
		disc(Vector3(.12, 2.4, .11), Vector3(.46, .07, .46), white, 14, 1.0, Vector3(PI / 2, 0, 0))
		disc(Vector3(.12, 2.4, .1), Vector3(.52, .05, .52), clay, 14, 1.0, Vector3(PI / 2, 0, 0))
		pipe([Vector3(-.12, 1.5, .11), Vector3(.36, 1.5, .11), Vector3(.12, 1.9, .11), Vector3(-.12, 1.5, .11)], .022, brass, 5)
		for x in [.72, 1.0]:
			ball(Vector3(x, 2.5, .13), Vector3(.2, .27, .17), [teal, honey][int(x > .9)], 8)
			plain(Vector3(x, 2.22, .12), Vector3(.045, .34, .045), oak_top)
		disc(Vector3(1.4, 1.78, .12), Vector3(.05, .82, .05), brass, 6)
		disc(Vector3(1.4, 2.28, .12), Vector3(.1, .22, .1), brass, 10, 3.2)
		pipe([Vector3(1.4, 1.95, .12), Vector3(1.22, 1.9, .12), Vector3(1.22, 1.6, .12), Vector3(1.4, 1.55, .12)], .022, brass, 5)
		# Drawers.
		plain(Vector3(0, .38, .2), Vector3(3.5, .74, .38), rose)
		for k in 4:
			for j in 2:
				soft(Vector3(-1.29 + k * .86, .21 + j * .34, .4), Vector3(.8, .3, .05), hexm(Color(rose), Palette.WHITEWASH, .45), S, .8)
				plain(Vector3(-1.29 + k * .86, .22 + j * .34, .44), Vector3(.2, .035, .03), brass)
		puff(Vector3(0, .79, .21), Vector3(3.64, .1, .5), oak_top, S, .8)
		_made(-1.5, -.8, .84, .22, 1, 2))
	block(Vector3(-8.5, 0, 242.32), Vector3(-5.0, .84, 242.75))

## A small guitar hanging by its neck.
func _strings(c: Vector3, high: float, tint: String) -> void:
	var dark := hexm(Palette.WOOD, Palette.INK_SOFT, .5)
	ball(c, Vector3(.46, .42, .1) * high, tint, 11)
	ball(c + Vector3(0, .3 * high, 0), Vector3(.35, .32, .1) * high, tint, 10)
	flat(range(9).map(func(i): return Vector2(c.x + cos(i * TAU / 9) * .075, c.y + .12 * high + sin(i * TAU / 9) * .075)), c.z + .056, dark)
	plain(c + Vector3(0, .72 * high, .03), Vector3(.055, .72 * high, .04), dark)
	soft(c + Vector3(0, 1.12 * high, .03), Vector3(.1, .15, .05), tint)
