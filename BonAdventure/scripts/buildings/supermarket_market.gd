extends "res://scripts/buildings/shop_fitout.gd"
## The supermarket as a market hall (23 Dec 2026, docs/evidence/shops-20261223): bakery, butcher and
## fishmonger are three little shopfronts with striped awnings and tiled walls along the back, the
## produce lies on slatted timber stalls, shelves and checkouts are oak and cream, the floor is one
## quiet stone and the ceiling has beams. Goods, words and places are untouched.
## Sales floor: x -152.3..-133.25, z 113.25..138.75, floor .10, ceiling 5.74; door side is +x.
const F := .1
const N := Vector2(0, 1)
const SOUTH := Vector2(0, -1)
const W := Vector2(1, 0)
const E := Vector2(-1, 0)
var timber := hexm(Palette.WOOD, Palette.CREAM, .28)
var fish := hexm(Palette.accent("sky", 2), Palette.accent("teal", 1), .4)
var meat := hexm(Palette.accent("coral", 2), Palette.WOOD_DARK, .25)
var bread := hexm(Palette.SUN, Palette.WOOD, .55)
var leaf := hexm(Palette.accent("meadow", 2), Palette.STONE, .2)

func build(the_town: Node3D, game) -> void:
	open(the_town, game, "RelocatedSites/Supermarket", "RelocatedSites/Supermarket/MarketInterior", "Market hall", Vector3(-152.3, F, 113.25), Vector3(-133.25, 5.74, 138.75))
	sweep([
		[-152.31, .092, 113.2, -133.2, .125, 138.8, "c9b79c,c2cfae,e2caa8,b9c7c9,dab7aa,e0cdad,b8cfc6"],   # joints, coloured carpets
		[-152.31, .092, 121.9, -152.2, .24, 138.8, "c9b79c"],
		[-152.31, 1.75, 113.3, -152.24, 3.45, 138.7, "749ebb,c6766c,c9b79c,f7f2e6"],                         # flat boards with icons
		[-152.297, 1.75, 113.3, -152.2, 3.45, 138.7, ""],
		[-146.5, 1.75, 113.2, -141.4, 3.45, 113.32, "d9a568"], [-146.3, 1.75, 138.68, -134.3, 3.45, 138.76, "6ea3c7"],
	])
	_shell()
	_signs()
	_counters()
	_produce()
	_shelves()
	_coolers()
	_checkouts()
	lo.x = -158.7   # the staff side of the rear wall keeps its boards
	shut()

## The plain boxes of a fixture go (goods, tags, glass and its click body stay) and one drawing takes
## their place on the first of them. `draw` gets the size, about the bottom centre, in town axes.
func fit(node: Node3D, key: String, draw: Callable) -> void:
	var boxes := []
	var box := AABB()
	for view in node.get_children():
		if not (view is MeshInstance3D and view.mesh and view.mesh.get_faces().size() == 36):
			continue
		var b: AABB = (to_town * view.global_transform) * view.get_aabb()
		var paint := view.get_active_material(0) as BaseMaterial3D
		if maxf(b.size.x, maxf(b.size.y, b.size.z)) < .5 or (paint and _same(Color(paint.albedo_color, 1), Color("bfe0e6"))):
			continue
		box = b if boxes.is_empty() else box.merge(b)
		boxes.append(view)
	if boxes.is_empty():
		push_error("Market hall: nothing to redraw in %s" % node.name)
		return
	var full := "%s %s" % [key, (box.size * 20.0).round()]
	if not drawings.has(full):
		frame = Transform3D.IDENTITY
		kit.begin()
		long_ones = false
		draw.call(box.size)
		long_ones = true
		drawings[full] = kit.finish("Shop " + key)
	for k in boxes.size():
		var view: MeshInstance3D = boxes[k]
		if k > 0:
			view.mesh = NOTHING
			continue
		for s in view.get_surface_override_material_count():
			view.set_surface_override_material(s, null)
		view.mesh = drawings[full]
		view.material_override = drawings[full].surface_get_material(0) if view.material_override != null else null
		view.global_transform = town.global_transform * Transform3D(Basis.IDENTITY, box.position + box.size * Vector3(.5, 0, .5))
	swapped += 1

func _shell() -> void:
	ground("Market floor", func() -> void:
		flags(-152.28, hi.x, lo.z, hi.z, F + .008, hexm(Palette.STONE, Palette.CREAM, .6), 1.6)
		frame = Transform3D(Basis.IDENTITY, Vector3(-134.7, F + .012, 126))
		_mat(1.9, 3.8, .25, .012, leaf)
		_mat(1.6, 3.5, .18, .02, tone(leaf, cream, .3)))
	ceiling(cream)
	beams([116.8, 121.4, 126.0, 130.6, 135.2], true)
	piece("Market walls", func() -> void:
		wall(Vector3(lo.x, F, lo.z), N)
		boards(0, 19.0, 1.25, sage_light, tone(cream, sage_light, .22), 5.6)
		rail(0, 19, 5.5, .16, 0, .14, white)
		wall(Vector3(hi.x, F, hi.z), SOUTH)
		boards(0, 19.0, 1.25, sage_light, tone(cream, sage_light, .22), 5.6)
		rail(0, 19, 5.5, .16, 0, .14, white)
		# Rear wall between the shopfronts (the staff door is z 120.6..122).
		wall(Vector3(lo.x, F, hi.z), W)
		boards(9.7, 16.7, 1.25, sage_light)
		rail(0, 25.5, 5.5, .16, 0, .14, white)
		# Staff side: boards and a peg rail with aprons.
		wall(Vector3(-152.51, F, 122.1), E)
		boards(0, 16.6, 1.25, sage_light)
		rail(1.2, 4.6, 1.85, .12, 0, .05, worktop, true)
		for k in 4:
			var x := 1.65 + k * .85
			knob(x, 1.91, .05, .07)
			cloth(x - .2, x + .2, .95, 1.86, .06, [fish, cream, meat, leaf][k], 3, 1.35))
	for lamp in room.find_children("*", "Node3D", true, false):
		var all := lamp.get_children().filter(func(n): return n is MeshInstance3D and n.mesh and n.mesh.get_faces().size() == 36)
		if town_at(lamp).y > 5.2 and not all.is_empty() and shape_of(lamp).size.length() > 3.3 and shape_of(lamp).size.length() < 5.0:
			redo(lamp, "hall lamp", func(s: Vector3) -> void:
				frame = Transform3D(Basis(Vector3.UP, 0.0 if s.z > s.x else PI / 2), Vector3.ZERO)
				var long := maxf(s.x, s.z)
				plain(Vector3(0, -.02, 0), Vector3(.05, .05, long), brass)
				for k in 3:
					var z := (k - 1) * long * .38
					disc(Vector3(0, .05, z), Vector3(.03, .2, .03), brass, 5)
					shade(Vector3(0, -.5, z), .34, 0, leaf))

func _signs() -> void:
	var tints := {"FRUTAS": leaf, "FRUIT": leaf, "VERDURAS": leaf, "VEGETABLES": leaf, "MARISCOS": fish, "SEAFOOD": fish, "CARNE": meat, "MEAT": meat, "PANADERÍA": bread, "BAKERY": bread,
		"BOTANAS": bread, "SNACKS": bread, "CAJA": fish, "CHECKOUT": fish}
	var done := {}
	var list := []
	for label: Label3D in room.find_children("*", "Label3D", true, false):
		var at := town_at(label)
		if at.y < 3 or at.y > 4.2:
			continue
		var flat_z: bool = absf((to_town.basis * label.global_basis * Vector3(0, 0, 1)).normalized().z) > .5
		var half := Vector3(3.0, 0, .14) if flat_z else Vector3(.14, 0, 3.0)
		var c := Vector3(-144.0, 0, 114.6) if at.z < 115 else Vector3([-151.45, -142.6, -141.6, -141.2, -137.2].reduce(func(a, b): return a if absf(a - at.x) < absf(b - at.x) else b), 0, at.z)
		if flat_z:
			c = Vector3(snappedf(at.x, .1), 0, 114.6 if at.z < 130 else 137.5)
		if done.has(str(c)):
			continue
		done[str(c)] = true
		var old := sweep([[c.x - half.x, at.y - .4, c.z - half.z, c.x + half.x, at.y + .36, c.z + half.z]])
		sweep([[c.x - half.x, at.y + .2, c.z - half.z, c.x + half.x, 5.56, c.z + half.z]])
		var wide := maxf(old.size.x, old.size.z)
		if wide < 1.0:
			push_error("Market hall: no board behind %s %s" % [label.text, old])
			continue
		var at_board := AABB(Vector3(old.get_center().x if not flat_z else old.position.x, at.y - .25, old.get_center().z if flat_z else old.position.z), Vector3(0.0 if not flat_z else wide, .5, 0.0 if flat_z else wide))
		list.append([at_board, tints.get(label.text, tone(sea, iron, .35))])
	piece("Market signs", func() -> void:
		for b in list:
			sign_board(b[0], b[1]))

# ------------------------------------------------------------------------------- the three shops

func _counters() -> void:
	for spec in [["Seafood counter", "Seafood back bench", fish], ["Deli Counter", "Deli Counter back bench", meat], ["Bakery counter", "Bakery back bench", bread]]:
		var tint: String = spec[2]
		fit(room.get_node(spec[0]), spec[0], func(s: Vector3) -> void:
			plain(Vector3(-.03, .06, 0), Vector3(1.0, .12, s.z - .2), tone(tint, iron, .3))
			plain(Vector3(-.02, .56, 0), Vector3(1.06, .88, s.z - .06), white)
			soft(Vector3(0, s.y - .035, 0), Vector3(1.2, .07, s.z + .04), worktop, S, .7)
			frame = Transform3D(Basis(Vector3.UP, PI / 2), Vector3.ZERO)
			for k in 8:
				raised((k - 3.5) * (s.z - .1) / 8, .55, .51, (s.z - .1) / 8 - .07, .74, .035, tint, .04)
				raised((k - 3.5) * (s.z - .1) / 8, .55, .544, (s.z - .1) / 8 - .25, .56, .012, tone(tint, cream, .14), .03))
		fit(room.get_node(spec[1]), "shop bench", func(s: Vector3) -> void:
			plain(Vector3(-.03, s.y * .5 - .02, 0), Vector3(s.x - .06, s.y - .08, s.z), white)
			soft(Vector3(0, s.y - .035, 0), Vector3(s.x + .04, .07, s.z + .06), worktop, S, .7)
			frame = Transform3D(Basis(Vector3.UP, PI / 2), Vector3.ZERO)
			for k in 8:
				front((k - 3.5) * s.z / 8, .5, s.x * .5 - .06, s.z / 8 - .05, .72, white, sage_light, 0.0))
	fit(room.get_node("Bread rack"), "bread rack", func(s: Vector3) -> void:
		for y in [.015, .415, .815]:
			plain(Vector3(0, y, 0), Vector3(s.x, .03, s.z), worktop)
		for z in [-1.0, 1.0]:
			soft(Vector3(0, s.y * .5, z * (s.z * .5 - .02)), Vector3(s.x + .02, s.y + .06, .06), worktop, S, .5))
	piece("Shopfronts", func() -> void:
		for spec in [[116.6, fish], [126.0, meat], [135.4, bread]]:
			var tint: String = spec[1]
			wall(Vector3(lo.x, F, spec[0]), W)
			_tiled(-3.2, 3.2, .9, 2.75, .015, tint)
			for x in [-3.25, 3.25]:
				soft(Vector3(x, 1.5, .08), Vector3(.18, 3.0, .16), worktop, S, .5)
			soft(Vector3(0, 3.02, .1), Vector3(6.8, .14, .24), worktop, S, .5)
			_awning(-3.3, 3.3, 2.93, 2.55, .12, 1.0, tint)
			# A slate with chalk lines (a price list) in a wooden frame.
			raised(0, 2.02, .02, 2.3, .74, .05, worktop, .02)
			raised(0, 2.02, .068, 2.16, .6, .004, tone(iron, tint, .12), .01)
			for k in 3:
				for side in [-1.0, 1.0]:
					var y := 2.18 - k * .16
					var long: float = [.62, .48, .56][(k + (1 if side > 0 else 0)) % 3]
					_rect(side * .55 - .4, side * .55 - .4 + long, y - .014, y + .014, .076, cream)
					_rect(side * .55 + .3, side * .55 + .42, y - .014, y + .014, .076, butter))

## Two rows of big glazed tiles with a coloured border.
func _tiled(x0: float, x1: float, y0: float, y1: float, z: float, tint: String) -> void:
	_rect(x0, x1, y0, y1, z, tone(tint, cream, .8))
	_rect(x0, x1, y1 - .16, y1, z + .004, tone(tint, cream, .25))
	_rect(x0, x1, y1 - .24, y1 - .2, z + .004, tone(tint, cream, .45))
	var line := tone(tint, cream, .66)
	for k in range(1, 5):
		var y := y0 + (y1 - .28 - y0) * k / 5.0
		_rect(x0, x1, y - .006, y + .006, z + .004, line)
	for k in range(1, 16):
		var x := lerpf(x0, x1, k / 16.0)
		_rect(x - .006, x + .006, y0, y1 - .24, z + .004, line)

## Striped awning off the wall frame, sloping from y1 (at z0) down to y0 (at z1), with scallops.
func _awning(x0: float, x1: float, y1: float, y0: float, z0: float, z1: float, tint: String) -> void:
	var count := roundi((x1 - x0) / .44)
	var w := (x1 - x0) / count
	var up := Vector3(0, z1 - z0, y1 - y0).normalized()
	for k in count:
		var a := x0 + w * k
		var b := a + w
		var c: String = tint if k % 2 == 0 else white
		_quad([Vector3(a, y1, z0), Vector3(b, y1, z0), Vector3(b, y0, z1), Vector3(a, y0, z1)], up, c, M)
		_quad([Vector3(a, y1 - .02, z0), Vector3(b, y1 - .02, z0), Vector3(b, y0 - .02, z1), Vector3(a, y0 - .02, z1)], -up, tone(c, stone, .3), M)
		for side in [1.0, -1.0]:
			_quad([Vector3(a, y0, z1), Vector3(b, y0, z1), Vector3(b, y0 - .13, z1), Vector3(b - w * .18, y0 - .21, z1), Vector3(a + w * .5, y0 - .24, z1), Vector3(a + w * .18, y0 - .21, z1), Vector3(a, y0 - .13, z1)], Vector3(0, 0, side), c, M)

# ------------------------------------------------------------------------------- fruit and vegetables

## Slatted side on the wall frame from x0 to x1, y0 to y1.
func _slats(x0: float, x1: float, y0: float, y1: float, z: float, rows: int) -> void:
	_rect(x0, x1, y0, y1, z, tone(wood, iron, .15))
	var h := (y1 - y0) / rows
	for k in rows:
		raised((x0 + x1) * .5, y0 + h * (k + .5), z, x1 - x0, h - .025, .035, timber if k % 2 == 0 else tone(timber, wood, .22), .015)

func _stall(s: Vector3, top: float, rows: int) -> void:
	plain(Vector3(0, .05, 0), Vector3(s.x - .3, .1, s.z - .3), tone(wood, iron, .35))
	for side in 4:
		var along := s.z if side % 2 == 1 else s.x
		var out := (s.x if side % 2 == 1 else s.z) * .5 - .06
		frame = Transform3D(Basis(Vector3.UP, side * PI / 2), Vector3.ZERO)
		_slats(-along * .5 + .06, along * .5 - .06, .1, top - .06, out - .02, rows)
		for x in ([-1.0, 1.0] if along < 3.0 else [-1.0, 0.0, 1.0]):
			raised(x * (along * .5 - .1), top * .5, out - .01, .12, top - .02, .06, wood, .02)
	frame = Transform3D.IDENTITY

func _produce() -> void:
	fit(room.get_node("Vegetable stand"), "vegetable stall", func(s: Vector3) -> void:
		_stall(s, .78, 4)
		soft(Vector3(0, .745, 0), Vector3(s.x + .04, .07, s.z + .04), timber, S, .7)
		soft(Vector3(0, 1.0, 0), Vector3(.3, .5, s.z - .06), wood, S, .4)
		soft(Vector3(0, 1.235, 0), Vector3(.36, .05, s.z), timber, S, .6))
	fit(room.get_node("Produce Stand"), "produce stall", func(s: Vector3) -> void:
		_stall(s, .83, 4)
		soft(Vector3(0, .795, 0), Vector3(s.x + .04, .07, s.z + .04), timber, S, .7)
		soft(Vector3(0, 1.0, 0), Vector3(s.x - .06, .4, .24), wood, S, .4)
		soft(Vector3(0, 1.18, 0), Vector3(s.x, .05, .3), timber, S, .6))
	for c in room.get_children():
		if c is Node3D and str(c.name).contains("Crate") or str(c.name) == "@Node3D@6041":
			fit(c, "crate", func(s: Vector3) -> void:
				crate(Vector3(s.x, s.y - .03, s.z), timber, 3)
				plain(Vector3(0, s.y - .015, 0), Vector3(s.x - .03, .03, s.z - .03), tone(timber, cream, .25)))
	for spec in [["Fruit wall display", 1.0], ["Fruit wall display2", -1.0]]:
		fit(room.get_node(spec[0]), "fruit wall %d" % spec[1], func(s: Vector3) -> void:
			# Low step in front (+x for the first, -x for its twin): .60, .95 and 1.30 high.
			frame = Transform3D(Basis(Vector3.UP, spec[1] * PI / 2), Vector3.ZERO)
			var deep_by := s.x
			var z1 := deep_by * .5
			var half := s.z * .5
			var here := frame
			for k in 3:
				var high: float = [.6, .95, 1.3][k]
				var z := z1 - .015 - k * .55
				var low: float = 0.0 if k == 0 else [.6, .95, 1.3][k - 1]
				_slats(-half, half, low + (.08 if k == 0 else 0.0), high, z - .035, 3 if k == 0 else 1)
				_quad([Vector3(-half, high, z - .55), Vector3(half, high, z - .55), Vector3(half, high, z), Vector3(-half, high, z)], Vector3.UP, timber)
				rail(-half, half, high - .05, .11, z - .02, .04, wood)
				for side in [-1.0, 1.0]:
					frame = here * Transform3D(Basis(Vector3.UP, side * PI / 2), Vector3(side * (half + .005), 0, z - .275))
					_rect(-.275, .275, 0, high, 0, tone(timber, wood, .3))
				frame = here
			var back := z1 - .015 - 3 * .55
			plain(Vector3(0, 1.05, back - .05), Vector3(s.z, 2.0, .08), leaf)
			for x in [-half + .05, half - .05]:
				plain(Vector3(x, 1.2, back - .02), Vector3(.1, 2.3, .1), white)
			_awning(-half - .08, half + .08, 2.36, 2.08, back - .06, back + .9, leaf))

# ------------------------------------------------------------------------------- shelves and coolers

func _shelves() -> void:
	for title in ["Household gondola", "Pantry gondola", "Household endcap"]:
		fit(room.get_node(title), title, func(s: Vector3) -> void:
			var end: bool = title.ends_with("endcap")
			var back := 0.0 if not end else -s.x * .5 + .02
			plain(Vector3(0, .07, 0), Vector3(s.x - .06, .14, s.z - .04), sage)
			if end:
				plain(Vector3(back, s.y * .5, 0), Vector3(.05, s.y - .06, s.z), white)
			else:
				plain(Vector3(0, s.y * .5, 0), Vector3(s.x - .06, s.y - .06, .06), white)
				for x in [-1.0, 1.0]:
					plain(Vector3(x * (s.x * .5 - .03), s.y * .5 - .02, 0), Vector3(.05, s.y - .05, s.z), white)
					frame = Transform3D(Basis(Vector3.UP, x * PI / 2), Vector3.ZERO)
					for k in 2:
						raised(0, s.y * (.28 + k * .46), s.x * .5 - .006, s.z - .16, s.y * .38, .012, sage_light)
					frame = Transform3D.IDENTITY
			soft(Vector3(0, s.y - .025, 0), Vector3(s.x + .05, .07, s.z + .05), worktop, S, .7)
			for y in ([.575, 1.025, 1.475] if s.y > 2 else [.575, 1.025]):
				if end:
					plain(Vector3(.0, y, 0), Vector3(s.x - .06, .035, s.z - .04), white)
				else:
					plain(Vector3(0, y, 0), Vector3(s.x - .1, .035, s.z - .03), white)
					for z in [-1.0, 1.0]:
						plain(Vector3(0, y - .003, z * (s.z * .5 - .011)), Vector3(s.x - .1, .045, .018), worktop))

func _coolers() -> void:
	for spec in [["Drinks cooler", 3, [.28, .83, 1.385, 1.93], fish], ["Refrigerator", 2, [.735, 1.235, 1.735], sea], ["Refrigerator2", 2, [.735, 1.235, 1.735], sea]]:
		fit(room.get_node(spec[0]), spec[0], func(s: Vector3) -> void:
			var tint: String = spec[3]
			var z := s.z * .5
			plain(Vector3(0, s.y * .5, z - .04), Vector3(s.x - .06, s.y - .2, .08), tone(white, sky, .12))
			plain(Vector3(0, .12, .02), Vector3(s.x - .04, .24, s.z - .06), tone(tint, iron, .35))
			for x in [-1.0, 1.0]:
				soft(Vector3(x * (s.x * .5 - .035), s.y * .5, 0), Vector3(.09, s.y - .02, s.z), tint, S, .4)
			for k in range(1, spec[1]):
				plain(Vector3(-s.x * .5 + s.x * k / spec[1], s.y * .47, -z + .04), Vector3(.05, s.y * .84, .05), tint)
			soft(Vector3(0, s.y - .13, 0), Vector3(s.x + .04, .26, s.z + .04), tint, S, .35)
			for y in spec[2]:
				plain(Vector3(0, y, .06), Vector3(s.x - .1, .025, s.z - .2), white)
			plain(Vector3(0, s.y - .285, -z + .16), Vector3(s.x - .14, .035, .1), glow))

func _checkouts() -> void:
	for spec in [["Checkout counter", 1.0], ["Checkout counter2", -1.0], ["Cashier Counter", 1.0]]:
		fit(room.get_node(spec[0]), "till %s" % spec[0], func(s: Vector3) -> void:
			var lane: bool = s.y > 1.5
			var high := 1.0 if lane else s.y
			var long := s.x - .06
			var body := Vector3(0, 0, spec[1] * .06 if lane else 0.0)
			frame = Transform3D(Basis.IDENTITY, body)
			plain(Vector3(0, .06, 0), Vector3(long - .1, .12, .8), fish)
			plain(Vector3(0, .5, 0), Vector3(long - .02, .8, .84), tone(white, stone, .12))
			soft(Vector3(0, high - .035, 0), Vector3(long + .04, .07, .97), worktop, S, .7)
			for side in 2:
				frame = Transform3D(Basis(Vector3.UP, side * PI), body)
				var n := roundi((long - .1) / .55)
				for k in n:
					raised((k - (n - 1) * .5) * (long - .1) / n, .52, .42, (long - .1) / n - .05, .74, .03, sage_light)
			if lane:
				# The lane sign's post: x is the counter's belt end.
				frame = Transform3D.IDENTITY
				var x := -s.x * .5 + .16
				var z: float = -spec[1] * .24
				disc(Vector3(x, 1.5, z), Vector3(.05, 1.0, .05), brass, 7)
				soft(Vector3(x, 2.575, z), Vector3(.31, .35, .31), fish, S, .35)
				soft(Vector3(x, 2.305, z), Vector3(.27, .22, .58), tone(leaf, cream, .5), S, .4))
