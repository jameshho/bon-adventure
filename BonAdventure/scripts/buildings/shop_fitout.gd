extends "res://scripts/buildings/chef_kitchen.gd"
## The parts the five big shops share when their rooms are redrawn (23 Dec 2026,
## docs/evidence/shops-20261223): the drawing helpers of the chef's kitchen (chef_kitchen.gd) for a
## room of any size, a calm plank floor, a clean ceiling with beams, panelled walls, rounded
## furniture, lamps, plants, pictures and hanging signs. Used once, by one step in each shop's script.
## - A word object keeps its node, word, click area, body and place: redo() only swaps its drawing.
## - Everything else is a merged vertex-colour piece that the bake folds into the lit room; the old
##   pieces it replaces are cut out of the merged meshes (sweep()).
## Positions are TOWN coordinates (+X west, +Z north). `lo`, `hi`: the room between its wall faces.

## The mesh kit with every repeated corner stored once, so the scenes stay small.
class ShopKit extends "res://scripts/world/soft_kit.gd":
	func finish(title: String) -> ArrayMesh:
		for f in 3:
			if _i[f].is_empty():
				continue
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = _v[f]
			arrays[Mesh.ARRAY_NORMAL] = _n[f]
			arrays[Mesh.ARRAY_COLOR] = _c[f]
			arrays[Mesh.ARRAY_INDEX] = _i[f]
			arrays = load("res://tools/mesh_shrink.gd").weld(arrays)
			_v[f] = arrays[Mesh.ARRAY_VERTEX]
			_n[f] = arrays[Mesh.ARRAY_NORMAL]
			_c[f] = arrays[Mesh.ARRAY_COLOR]
			_i[f] = arrays[Mesh.ARRAY_INDEX]
		return super(title)

	func triangles() -> int:
		return (_i[0].size() + _i[1].size() + _i[2].size()) / 3

## The second and later meshes of a prefab become this empty one: a prefab's own part cannot be taken
## out of a saved scene, and "no mesh" is not saved for it.
var NOTHING := ArrayMesh.new()
var lo := Vector3.ZERO
var hi := Vector3.ZERO
var drawings := {}
var to_town := Transform3D.IDENTITY
var gone := 0

var oak := hexm(Palette.WOOD, Palette.CREAM, .5)
var sage := hexm(Palette.accent("meadow", 2).lerp(Palette.STONE, .5), Palette.WALL_CREAM, .3)
var sage_light := hexm(Palette.accent("meadow", 0).lerp(Palette.STONE, .3), Palette.WALL_CREAM, .5)
var rose := hexm(Palette.accent("rose", 1), Palette.WALL_CREAM, .35)
var rose_light := hexm(Palette.PIG, Palette.WALL_CREAM, .4)
var butter := hexm(Palette.SUN, Palette.WALL_CREAM, .62)
var sky := hexm(Palette.accent("sky", 1), Palette.WALL_CREAM, .35)
var glow := hexm(Palette.SUN, Palette.CREAM, .72)

func open(the_town: Node3D, game, part: String, the_room: String, title: String, low: Vector3, high: Vector3) -> void:
	town = the_town
	room = town.get_node(the_room)
	to_town = town.global_transform.affine_inverse()
	lo = low
	hi = high
	kit = ShopKit.new()
	preload("res://scripts/buildings/soft_seats.gd").new(town).fresh_names()
	fin = Finish.new(town, game, town.get_node(part), title)

## (chef_kitchen.gd) One static piece in town coordinates.
func piece(title: String, draw: Callable) -> void:
	kit.begin()
	draw.call()
	print("  ", title, ": ", kit.triangles())
	fin.flat(title, kit.finish("Shop " + title.to_lower()), Vector3.ZERO)

func shut() -> void:
	_drop_hidden()
	print("%s: %d word drawings, %d old triangles cut; %s" % [fin.root.name, swapped, gone, fin.report()])

# ------------------------------------------------------------------------------- the old pieces

## Cuts old merged triangles. A zone is [x0, y0, z0, x1, y1, z1, colours]: the colours (hex, comma
## separated, "" = any, "-" = a surface without vertex colours) keep the walls and the outside, which share the meshes. Returns the box of
## what went.
func sweep(zones: Array, holders := []) -> AABB:
	var boxes := []
	for z in zones:
		var tints := []
		for t in (str(z[6]) if z.size() > 6 else "").split(",", false):
			tints.append(Color(t) if t != "-" else null)
		boxes.append([AABB(Vector3(z[0], z[1], z[2]), Vector3(z[3] - z[0], z[4] - z[1], z[5] - z[2])), tints])
	var bounds := AABB()
	var first := true
	for holder: Node in (holders if not holders.is_empty() else [fin.root.get_parent()]):
		for node: MeshInstance3D in holder.find_children("*", "MeshInstance3D", true, false):
			if not (node.mesh is ArrayMesh and node.get_meta("baked_merge", "") in ["shell", "area", "room"]):
				continue
			var xf := to_town * node.global_transform
			var near := boxes.filter(func(b): return b[0].intersects((xf * node.get_aabb()).grow(.01)))
			if near.is_empty():
				continue
			var old := node.mesh as ArrayMesh
			var fresh := ArrayMesh.new()
			fresh.resource_name = old.resource_name
			var cut := 0
			for s in old.get_surface_count():
				var arrays := old.surface_get_arrays(s)
				var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				var tints = arrays[Mesh.ARRAY_COLOR]
				var spots := PackedVector3Array()
				for p in points:
					spots.append(xf * p)
				var kept := PackedInt32Array()
				for t in range(0, ids.size(), 3):
					var a := spots[ids[t]]
					var b := spots[ids[t + 1]]
					var c := spots[ids[t + 2]]
					var out := false
					for zone in near:
						if zone[0].has_point(a) and zone[0].has_point(b) and zone[0].has_point(c):
							if zone[1].is_empty() or zone[1].any(func(q): return _same(q, tints[ids[t]]) if tints and q != null else (not tints and q == null)):
								out = true
								break
					if out:
						cut += 1
						for p in [a, b, c]:
							bounds = AABB(p, Vector3.ZERO) if first else bounds.expand(p)
							first = false
					else:
						kept.append(ids[t])
						kept.append(ids[t + 1])
						kept.append(ids[t + 2])
				if kept.is_empty():
					continue
				arrays[Mesh.ARRAY_INDEX] = kept
				fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
				fresh.surface_set_material(fresh.get_surface_count() - 1, old.surface_get_material(s))
				fresh.surface_set_name(fresh.get_surface_count() - 1, old.surface_get_name(s))
			if cut == 0:
				continue
			gone += cut
			if fresh.get_surface_count() == 0:
				node.get_parent().remove_child(node)
				node.queue_free()
			else:
				node.mesh = fresh
	return bounds

func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < .012 and absf(a.g - b.g) < .012 and absf(a.b - b.b) < .012

## Faces pressed flat against the room's walls, floor or ceiling (see chef_kitchen.gd).
func _drop_hidden() -> void:
	for node: MeshInstance3D in fin.root.find_children("*", "MeshInstance3D", false, false):
		if node.is_in_group(Finish.FLOOR_GROUP):
			continue
		var fresh := ArrayMesh.new()
		for s in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(s)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var kept := PackedInt32Array()
			for t in range(0, ids.size(), 3):
				var p := [node.transform * points[ids[t]], node.transform * points[ids[t + 1]], node.transform * points[ids[t + 2]]]
				if not (p.all(func(v): return v.z < lo.z + .004) or p.all(func(v): return v.z > hi.z - .004) or p.all(func(v): return v.x < lo.x + .004)
						or p.all(func(v): return v.x > hi.x - .004) or p.all(func(v): return v.y > hi.y - .004) or p.all(func(v): return v.y < lo.y + .003)):
					kept.append_array(ids.slice(t, t + 3))
			if kept.is_empty():
				continue
			arrays[Mesh.ARRAY_INDEX] = kept
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			fresh.surface_set_material(fresh.get_surface_count() - 1, node.mesh.surface_get_material(s))
		node.mesh = fresh

## (chef_kitchen.gd) Four corners in a row order are cut into pieces under 2.8 m, so the light bake
## has nothing left to split (it makes many slivers of a long one).
func _quad(points: Array, normal: Vector3, tint: String, f := S) -> void:
	if points.size() == 4:
		var a: Vector3 = points[0]
		var b: Vector3 = points[1]
		var c: Vector3 = points[2]
		var d: Vector3 = points[3]
		var wide := maxf(a.distance_to(b), d.distance_to(c))
		var high := maxf(b.distance_to(c), a.distance_to(d))
		if sqrt(wide * wide + high * high) > 2.95 and long_ones:
			var n := ceili(wide / 2.0) if wide > 2.0 else 1
			var m := ceili(high / 2.0) if high > 2.0 else 1
			if minf(wide, high) < .5:
				n = ceili(wide / 2.85)
				m = ceili(high / 2.85)
			for i in n:
				for j in m:
					var u0 := float(i) / n
					var u1 := float(i + 1) / n
					var v0 := float(j) / m
					var v1 := float(j + 1) / m
					super._quad([a.lerp(b, u0).lerp(d.lerp(c, u0), v0), a.lerp(b, u1).lerp(d.lerp(c, u1), v0), a.lerp(b, u1).lerp(d.lerp(c, u1), v1), a.lerp(b, u0).lerp(d.lerp(c, u0), v1)], normal, tint, f)
			return
	super._quad(points, normal, tint, f)

var long_ones := true

## A long moulding on the wall frame: `y` its middle, `z` its back; front, soft edges, top, underside.
func rail(x0: float, x1: float, y: float, h: float, z: float, d: float, tint: String, ends := false) -> void:
	var a := y - h * .5
	var b := y + h * .5
	var e := minf(h, d) * .3
	_rect(x0, x1, a + e, b - e, z + d, tint)
	_quad([Vector3(x0, b - e, z + d), Vector3(x1, b - e, z + d), Vector3(x1, b, z + d - e), Vector3(x0, b, z + d - e)], Vector3(0, .7, .7), tint)
	_quad([Vector3(x0, a, z + d - e), Vector3(x1, a, z + d - e), Vector3(x1, a + e, z + d), Vector3(x0, a + e, z + d)], Vector3(0, -.7, .7), tint)
	_quad([Vector3(x0, b, z + d - e), Vector3(x1, b, z + d - e), Vector3(x1, b, z), Vector3(x0, b, z)], Vector3.UP, tint)
	_quad([Vector3(x0, a, z + d - e), Vector3(x1, a, z + d - e), Vector3(x1, a, z), Vector3(x0, a, z)], Vector3.DOWN, tint)
	if ends:
		for side in [[x0, -1.0], [x1, 1.0]]:
			_quad([Vector3(side[0], a, z), Vector3(side[0], a, z + d - e), Vector3(side[0], b, z + d - e), Vector3(side[0], b, z)], Vector3(side[1], 0, 0), tint)

# ------------------------------------------------------------------------------- word objects

## Every mesh that belongs to `node` itself, not to a word object standing on it.
func views(node: Node) -> Array:
	var found := []
	if node is MeshInstance3D and node.mesh and node.mesh.get_surface_count() > 0:
		found.append(node)
	for child in node.get_children():
		if not (child is Node3D and str(child.get_meta("word_key", "")) != ""):
			found.append_array(views(child))
	return found

## The box of its meshes, in the node's own turn and town sizes, about `at` (bottom centre, town).
func shape_of(node: Node3D) -> Dictionary:
	var turn_by := Basis(Vector3.UP, (to_town.basis * node.global_basis).get_euler().y)
	var box := AABB()
	var first := true
	for view: MeshInstance3D in views(node):
		var xf := Transform3D(turn_by.inverse(), Vector3.ZERO) * to_town * view.global_transform
		for s in view.mesh.get_surface_count():
			for p in view.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				box = AABB(xf * p, Vector3.ZERO) if first else box.expand(xf * p)
				first = false
	return {"turn": turn_by, "size": box.size, "at": turn_by * (box.position + box.size * Vector3(.5, 0, .5))}

## New drawing for a word object (or an old fixture): `draw` gets the old size (x across, y up,
## z deep, in the node's own turn) and draws about the bottom centre. Same key and size = one mesh.
func redo(node: Node3D, key: String, draw: Callable) -> void:
	if node == null:
		push_error("%s: nothing to redraw for %s" % [fin.root.name, key])
		return
	var old := shape_of(node)
	var all := views(node)
	if all.is_empty():
		push_error("%s: %s has no mesh" % [fin.root.name, node.name])
		return
	var full := "%s %s" % [key, (old.size * 20.0).round()]
	if not drawings.has(full):
		frame = Transform3D.IDENTITY
		kit.begin()
		long_ones = false
		draw.call(old.size)
		long_ones = true
		drawings[full] = kit.finish("Shop " + key)
	for k in all.size():
		var view: MeshInstance3D = all[k]
		if k > 0:
			view.mesh = NOTHING
			continue
		for s in view.get_surface_override_material_count():
			view.set_surface_override_material(s, null)
		view.mesh = drawings[full]
		# A prefab's own colour stays unless another one is saved in its place.
		view.material_override = drawings[full].surface_get_material(0) if view.material_override != null else null
		view.visible = true
		view.global_transform = town.global_transform * Transform3D(old.turn, old.at)
	swapped += 1

## The same drawing in calmer colours: `swap` is {old hex: new hex}.
func recolour(node: Node3D, swap: Dictionary) -> void:
	for view: MeshInstance3D in views(node):
		var old: ArrayMesh = view.mesh
		if not drawings.has(old):
			var fresh := ArrayMesh.new()
			fresh.resource_name = "Shop " + old.resource_name
			for s in old.get_surface_count():
				var arrays := old.surface_get_arrays(s)
				var tints: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
				for i in tints.size():
					for key in swap:
						if _same(tints[i], Color(key)):
							tints[i] = Color(swap[key])
							break
				arrays[Mesh.ARRAY_COLOR] = tints
				fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
				fresh.surface_set_material(s, old.surface_get_material(s))
			drawings[old] = fresh
		view.mesh = drawings[old]

## Takes the look off an old fixture: its node, body and goods stay, a merged piece draws it.
func strip(node: Node3D) -> Dictionary:
	var old := shape_of(node)
	for view in views(node):
		view.mesh = NOTHING
	return old

## Frame of an old fixture's box: bottom centre, its own turn.
func on(old: Dictionary) -> void:
	frame = Transform3D(old.turn, old.at)

## Word objects of the room with this word, nearest the door first in scene order.
func words(word: String) -> Array:
	return room.find_children("*", "Node3D", true, false).filter(func(n): return str(n.get_meta("word_key", "")) == word) \
		+ (room.get_parent().get_children().filter(func(n): return n != room and n is Node3D and str(n.get_meta("word_key", "")) == word))

## The English source text of a sign, whatever language it shows at the moment.
func sign_word(label: Label3D) -> String:
	return str(label.get_meta("sign_source", label.get_meta("sign_english", label.text)))

func town_at(node: Node3D) -> Vector3:
	return to_town * node.global_position

# ------------------------------------------------------------------------------- room

func tone(a: String, b: String, t: float) -> String:
	return Color(a).lerp(Color(b), t).to_html(false)

## Wide boards along x or z over the rectangle at height y, a breath of difference between them.
func planks(x0: float, x1: float, z0: float, z1: float, y: float, tint: String, wide := .8, long := 5.0, along_z := true) -> void:
	frame = Transform3D.IDENTITY
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	plain(Vector3((x0 + x1) * .5, y - .009, (z0 + z1) * .5), Vector3(x1 - x0, .006, z1 - z0), tone(tint, Palette.WOOD.to_html(false), .3), M)
	var across := (x1 - x0) if along_z else (z1 - z0)
	var run := (z1 - z0) if along_z else (x1 - x0)
	var rows := roundi(across / wide)
	var w := across / rows
	for i in rows:
		var t := -long * (.2 + .6 * fmod(i * .618, 1.0))
		while t < run:
			var a := maxf(0.0, t) + .007
			var b := minf(run, t + long) - .007
			t += long
			if b - a < .03:
				continue
			var c := i * w + .007
			var d := (i + 1) * w - .007
			var shade := tone(tint, Palette.WOOD.to_html(false) if rng.randf() < .5 else Palette.CREAM.to_html(false), rng.randf_range(0, .1))
			if along_z:
				_quad([Vector3(x0 + c, y, z0 + a), Vector3(x0 + d, y, z0 + a), Vector3(x0 + d, y, z0 + b), Vector3(x0 + c, y, z0 + b)], Vector3.UP, shade, M)
			else:
				_quad([Vector3(x0 + a, y, z0 + c), Vector3(x0 + a, y, z0 + d), Vector3(x0 + b, y, z0 + d), Vector3(x0 + b, y, z0 + c)], Vector3.UP, shade, M)

## Large square stone tiles, joints a breath darker.
func flags(x0: float, x1: float, z0: float, z1: float, y: float, tint: String, side := 1.5) -> void:
	frame = Transform3D.IDENTITY
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	plain(Vector3((x0 + x1) * .5, y - .009, (z0 + z1) * .5), Vector3(x1 - x0, .006, z1 - z0), tone(tint, stone, .55), M)
	var nx := roundi((x1 - x0) / side)
	var nz := roundi((z1 - z0) / side)
	var w := (x1 - x0) / nx
	var d := (z1 - z0) / nz
	for i in nx:
		for j in nz:
			_quad([Vector3(x0 + i * w + .012, y, z0 + j * d + .012), Vector3(x0 + (i + 1) * w - .012, y, z0 + j * d + .012), Vector3(x0 + (i + 1) * w - .012, y, z0 + (j + 1) * d - .012), Vector3(x0 + i * w + .012, y, z0 + (j + 1) * d - .012)],
				Vector3.UP, tone(tint, stone if rng.randf() < .5 else white, rng.randf_range(0, .12)), M)

## The floor as one mesh of its own (never merged, no shadow).
func ground(title: String, draw: Callable) -> void:
	kit.begin()
	long_ones = false
	draw.call()
	long_ones = true
	var node: MeshInstance3D = fin.flat(title, kit.finish("Shop " + title.to_lower()), Vector3.ZERO)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group(Finish.FLOOR_GROUP, true)

## A clean ceiling: one even tone, one mesh of its own like the floor.
func ceiling(tint: String, side := 4.0) -> void:
	ground("Ceiling", func() -> void:
		frame = Transform3D.IDENTITY
		var y := hi.y - .02
		long_ones = false
		_quad([Vector3(lo.x, y, lo.z), Vector3(hi.x, y, lo.z), Vector3(hi.x, y, hi.z), Vector3(lo.x, y, hi.z)], Vector3.DOWN, tint, M)
		long_ones = true)

func beams(spots: Array, along_x: bool, deep := .24, wide := .26, tint := "") -> void:
	piece("Beams", func() -> void:
		frame = Transform3D.IDENTITY
		var c := (lo + hi) * .5
		for s in spots:
			var at := Vector3(c.x, hi.y - deep * .5, s) if along_x else Vector3(s, hi.y - deep * .5, c.z)
			var long := (hi.x - lo.x if along_x else hi.z - lo.z)
			frame = Transform3D(Basis(Vector3.UP, 0.0 if along_x else PI / 2), at)
			var tone_of := wood if tint == "" else tint
			var a := wide * .5
			var b := deep * .5
			var e := .045
			# Underside, two sides and two soft edges; its top is against the ceiling.
			for face in [[Vector2(-a, b), Vector2(-a, -b + e), Vector3(0, 0, -1)], [Vector2(-a, -b + e), Vector2(-a + e, -b), Vector3(0, -1, -1)], [Vector2(-a + e, -b), Vector2(a - e, -b), Vector3.DOWN], [Vector2(a - e, -b), Vector2(a, -b + e), Vector3(0, -1, 1)], [Vector2(a, -b + e), Vector2(a, b), Vector3(0, 0, 1)]]:
				var p: Vector2 = face[0]
				var q: Vector2 = face[1]
				_quad([Vector3(-long * .5, p.y, p.x), Vector3(long * .5, p.y, p.x), Vector3(long * .5, q.y, q.x), Vector3(-long * .5, q.y, q.x)], face[2].normalized(), tone_of))

## A run of wall x0..x1 on the wall frame, from the floor: boards to `high`, a wooden cap and foot,
## and (when `paper` is set) paint above them to `top`.
func boards(x0: float, x1: float, high: float, tint: String, paper := "", top := 0.0, step := .56) -> void:
	var mid := (x0 + x1) * .5
	var w := x1 - x0
	if paper != "":
		_rect(x0, x1, high, top, .006, paper)
	_rect(x0, x1, 0.0, high, .012, tone(tint, stone, .35))
	var n := maxi(1, roundi(w / step))
	for k in n:
		var a := x0 + w * k / n + .012
		_rect(a, x0 + w * (k + 1) / n - .012, .16, high - .02, .022, tint)
	_rect(x0, x1, 0.0, .16, .05, tone(tint, stone, .2))
	_quad([Vector3(x0, .16, 0), Vector3(x1, .16, 0), Vector3(x1, .16, .05), Vector3(x0, .16, .05)], Vector3.UP, tone(tint, stone, .2))
	_rect(x0, x1, high - .01, high + .05, .07, worktop)
	_quad([Vector3(x0, high + .05, 0), Vector3(x1, high + .05, 0), Vector3(x1, high + .05, .07), Vector3(x0, high + .05, .07)], Vector3.UP, worktop)

## A raised front (a door, a drawer, a knob) with soft edges on the wall frame: 10 triangles.
func raised(x: float, y: float, z: float, w: float, h: float, out: float, tint: String, edge := .03) -> void:
	var a := w * .5
	var b := h * .5
	var e := minf(edge, minf(a, b) * .6)
	_rect(x - a + e, x + a - e, y - b + e, y + b - e, z + out, tint)
	for side in [[Vector2(-a, -b), Vector2(a, -b), Vector2(a - e, -b + e), Vector2(-a + e, -b + e), Vector3(0, -.8, .6)], [Vector2(-a, b), Vector2(a, b), Vector2(a - e, b - e), Vector2(-a + e, b - e), Vector3(0, .8, .6)],
			[Vector2(-a, -b), Vector2(-a, b), Vector2(-a + e, b - e), Vector2(-a + e, -b + e), Vector3(-.8, 0, .6)], [Vector2(a, -b), Vector2(a, b), Vector2(a - e, b - e), Vector2(a - e, -b + e), Vector3(.8, 0, .6)]]:
		_quad([Vector3(x + side[0].x, y + side[0].y, z), Vector3(x + side[1].x, y + side[1].y, z), Vector3(x + side[2].x, y + side[2].y, z + out), Vector3(x + side[3].x, y + side[3].y, z + out)], side[4], tint)

func knob(x: float, y: float, z: float, size := .055) -> void:
	raised(x, y, z, size, size, size * .8, brass, size * .3)

## A framed door: a rounded front, a lighter field and a knob at `side` (-1, 0 none, 1).
func front(x: float, y: float, z: float, w: float, h: float, tint: String, light: String, side := 0.0) -> void:
	raised(x, y, z, w, h, .035, tint, .025)
	if w > .3 and h > .3:
		raised(x, y, z + .034, w - .16, h - .16, .018, light, .03)
	if side != 0.0:
		knob(x + side * (w * .5 - .055), y + h * .14, z + .035)
	elif h < .3:
		knob(x, y, z + .035)

## Flat rectangle on the wall frame, `z` off the wall.
func _rect(x0: float, x1: float, y0: float, y1: float, z: float, tint: String, f := S) -> void:
	_quad([Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z)], Vector3(0, 0, 1), tint, f)

## Framed panels (two bevelled fields) from x0 to x1 on the wall frame.
func panelled(x0: float, x1: float, y0: float, y1: float, count: int, tint: String, light: String) -> void:
	_rect(x0, x1, y0, y1, .012, tint)
	var w := (x1 - x0) / count
	for k in count:
		var x := x0 + w * (k + .5)
		soft(Vector3(x, (y0 + y1) * .5, .018), Vector3(w - .22, y1 - y0 - .22, .03), light, S, .8)

# ------------------------------------------------------------------------------- things

## A flat shape with round corners lying at height y.
func _mat(w: float, d: float, r: float, y: float, tint: String) -> void:
	var points := []
	for c in 4:
		var mid := Vector3([1, -1, -1, 1][c] * (w * .5 - r), y, [1, 1, -1, -1][c] * (d * .5 - r))
		for k in 4:
			var a := c * PI / 2 + k * PI / 6
			points.append(mid + Vector3(cos(a), 0, sin(a)) * r)
	_quad(points, Vector3.UP, tint, M)

## A rug with a round-cornered border (or an oval), lying on the floor.
func rug(w: float, d: float, edge: String, field: String, oval := false, high := .035) -> void:
	var small := minf(w, d)
	var r := small * .5 if oval else .3
	if oval:
		for ring in [[0.0, .012, edge], [.14, .022, field], [small * .16, .032, tone(edge, field, .55)], [small * .16 + .12, .042, field]]:
			var points := []
			for k in 28:
				points.append(Vector3(cos(k * TAU / 28) * (w * .5 - ring[0]), ring[1], sin(k * TAU / 28) * (d * .5 - ring[0])))
			_quad(points, Vector3.UP, ring[2], M)
		return
	_mat(w, d, r, high * .4, edge)
	_mat(w - .24, d - .24, r - .06, high * .7, field)
	_mat(w - .62, d - .62, r - .1, high, tone(edge, field, .6))
	_mat(w - .72, d - .72, r - .12, high + .01, field)

## A leafy plant in a round pot: broad leaves in three rings, `h` high.
func leafy(at: Vector3, h: float, pot: String, count := 11) -> void:
	var r := h * .2
	if pot != "":
		turn(at, [Vector2(0, 0), Vector2(r * .72, 0), Vector2(r * .95, h * .1), Vector2(r, h * .27), Vector2(r * 1.06, h * .3), Vector2(r * .9, h * .3), Vector2(0, h * .27)], pot, 12)
	for k in count:
		var a := k * 2.4
		var lift := float(k) / count
		var reach := h * (.34 - .17 * lift)
		var base := at + Vector3(0, h * (.28 if pot != "" else 0.0), 0)
		var tip := at + Vector3(cos(a) * reach, h * (.58 + .42 * lift), sin(a) * reach)
		var mid := base.lerp(tip, .55) + Vector3(cos(a), 0, sin(a)) * reach * .12 + Vector3(0, h * .07, 0)
		_leaf(base, mid, tip, h * .075, [hexm(Palette.LEAF_DARK, Palette.LEAF, .1), hexm(Palette.LEAF_DARK, Palette.LEAF, .4), hexm(Palette.LEAF_DARK, Palette.INK_SOFT, .3)][k % 3])

## One leaf: a pointed blade seen from both sides.
func _leaf(base: Vector3, mid: Vector3, tip: Vector3, wide: float, tint: String) -> void:
	var side := (tip - base).cross(Vector3.UP).normalized() * wide
	var up := side.cross(tip - base).normalized()
	if up.y < 0: up = -up
	var low := base.lerp(mid, .55)
	_quad([base, low - side * .7, mid - side, tip, mid + side, low + side * .7], up, tint)
	_quad([base, low - side * .7, mid - side, tip, mid + side, low + side * .7], -up, tone(tint, iron, .12))

## Old wall lettering stands `out` further off its wall, on a raised board of its own.
func wall_sign(label: Label3D, tint: String, out := .06, wide := 0.0) -> void:
	var to := (to_town.basis * label.global_basis * Vector3(0, 0, 1)).normalized()
	label.global_position += town.global_basis * (to * out)
	var at := town_at(label) - to * .018
	frame = Transform3D(Basis(Vector3.UP, atan2(to.x, to.z)), at)
	var w := wide if wide > 0.0 else maxf(1.5, label.text.length() * .19 + .6)
	raised(0, 0, -out, w + .12, .62, out - .012, oak, .02)
	raised(0, 0, -.013, w, .5, .012, tint, .012)

## A row of books from x0 to x1 standing at height y, z = their backs' plane.
func books(x0: float, x1: float, y: float, z: float, tall: float, deep: float, salt := 0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 23 + salt
	var tints := [cobalt, sea, clay, cream, sage, rose, butter, white]
	var x := x0
	while x < x1 - .05:
		var w := minf(rng.randf_range(.07, .13), x1 - x)
		var h := tall * rng.randf_range(.72, 1.0)
		var tint: String = tints[rng.randi() % tints.size()]
		_rect(x, x + w - .004, y, y + h, z + deep * .5, tint)
		_quad([Vector3(x, y + h, z - deep * .5), Vector3(x + w - .004, y + h, z - deep * .5), Vector3(x + w - .004, y + h, z + deep * .5), Vector3(x, y + h, z + deep * .5)], Vector3.UP, tone(tint, white, .5))
		x += w
		if rng.randf() < .07: x += .1

## A framed picture lying flat on z = 0 looking +z, centred: soft shapes in a few calm colours.
func art_print(kind: String, w: float, h: float, wood_tint := "") -> void:
	soft(Vector3(0, 0, .03), Vector3(w, h, .06), oak if wood_tint == "" else wood_tint, S, .6)
	var a := w * .5 - .07
	var b := h * .5 - .07
	_rect(-a, a, -b, b, .063, white)
	a -= .06
	b -= .06
	match kind:
		"hills":
			_rect(-a, a, -b, b, .066, hexm(Palette.SKY, Palette.PIG, .25))
			_dot(Vector3(a * .42, b * .35, .069), b * .32, butter)
			_hill(-a, a, -b, b * .15, .072, .3, sage_light)
			_hill(-a, a, -b, -b * .15, .075, 1.9, sage)
			_hill(-a, a, -b, -b * .5, .078, 3.4, sea)
		"sea":
			_rect(-a, a, -b, b, .066, hexm(Palette.SKY, Palette.CREAM, .4))
			_dot(Vector3(-a * .35, b * .2, .069), b * .36, rose)
			_rect(-a, a, -b, -b * .05, .072, sea_light)
			_hill(-a, a, -b, -b * .35, .075, .8, sea)
			_quad([Vector3(a * .2, -b * .05, .078), Vector3(a * .62, -b * .05, .078), Vector3(a * .52, -b * .24, .078), Vector3(a * .3, -b * .24, .078)], Vector3(0, 0, 1), clay)
			_quad([Vector3(a * .4, 0, .078), Vector3(a * .62, 0, .078), Vector3(a * .4, b * .6, .078)], Vector3(0, 0, 1), white)
		"leaf":
			_rect(-a, a, -b, b, .066, rose_light)
			for k in 5:
				var t := -b * .7 + k * b * .33
				var s := 1.0 if k % 2 == 0 else -1.0
				_quad([Vector3(0, t, .07), Vector3(s * a * .3, t + b * .06, .07), Vector3(s * a * .62, t + b * .42, .07), Vector3(s * a * .18, t + b * .34, .07)], Vector3(0, 0, 1), sage if k % 2 == 0 else sea)
			_rect(-.012, .012, -b * .9, b * .75, .073, sage)
		"shapes":
			_rect(-a, a, -b, b, .066, cream)
			_dot(Vector3(-a * .25, b * .1, .069), minf(a, b) * .55, clay)
			_dot(Vector3(a * .3, -b * .25, .072), minf(a, b) * .42, sea)
			_dot(Vector3(a * .35, b * .45, .075), minf(a, b) * .22, butter)

func _dot(c: Vector3, r: float, tint: String, sides := 16) -> void:
	var points := []
	for k in sides:
		points.append(c + Vector3(cos(k * TAU / sides), sin(k * TAU / sides), 0) * r)
	_quad(points, Vector3(0, 0, 1), tint)

func _hill(x0: float, x1: float, y0: float, y1: float, z: float, phase: float, tint: String) -> void:
	for k in 8:
		var a := lerpf(x0, x1, k / 8.0)
		var b := lerpf(x0, x1, (k + 1) / 8.0)
		var swing := (y1 - y0) * .16
		_quad([Vector3(a, y0, z), Vector3(b, y0, z), Vector3(b, y1 + sin(phase + (k + 1) * .7) * swing, z), Vector3(a, y1 + sin(phase + k * .7) * swing, z)], Vector3(0, 0, 1), tint)

## Shelving in the box `s` of an old wall unit: front -z, `tiers` the heights the goods stand at.
func unit(s: Vector3, tiers: Array, wood_tint: String, back: String, lip := "") -> void:
	var z0 := s.z * .5
	frame = frame * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	_rect(-s.x * .5 + .04, s.x * .5 - .04, .1, s.y - .05, -z0 + .03, back)
	for side in [-1.0, 1.0]:
		soft(Vector3(side * (s.x * .5 - .04), s.y * .5, 0), Vector3(.08, s.y - .02, s.z), wood_tint, S, .5)
	soft(Vector3(0, s.y - .04, 0), Vector3(s.x + .04, .09, s.z + .03), wood_tint, S, .6)
	plain(Vector3(0, .06, .0), Vector3(s.x - .14, .12, s.z - .04), tone(wood_tint, iron, .2))
	for y in tiers:
		plain(Vector3(0, y - .022, 0), Vector3(s.x - .15, .044, s.z - .06), tone(wood_tint, cream, .45))
		raised(0, y - .026, z0 - .035, s.x - .15, .075, .03, wood_tint if lip == "" else lip, .02)

## A display table in the box `s`: thick rounded top, turned legs, a low shelf.
func table_in(s: Vector3, top: String, leg: String) -> void:
	soft(Vector3(0, s.y - .045, 0), Vector3(s.x, .09, s.z), top, S, .75)
	plain(Vector3(0, s.y - .13, 0), Vector3(s.x - .2, .09, s.z - .2), leg)
	plain(Vector3(0, .26, 0), Vector3(s.x - .16, .04, s.z - .16), tone(top, cream, .4))
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			disc(Vector3(x * (s.x * .5 - .1), (s.y - .08) * .5, z * (s.z * .5 - .1)), Vector3(.085, s.y - .08, .085), leg, 7, 1.35)

## A slatted wooden crate in the box `s` (the goods lie inside it).
func crate(s: Vector3, tint: String, rows := 3) -> void:
	plain(Vector3(0, .06, 0), Vector3(s.x - .05, .06, s.z - .05), tone(tint, iron, .15))
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			plain(Vector3(x * (s.x * .5 - .045), s.y * .5, z * (s.z * .5 - .045)), Vector3(.075, s.y, .075), tint)
	var h := (s.y - .1) / rows
	for k in rows:
		var y := .1 + h * (k + .5)
		for side in [-1.0, 1.0]:
			plain(Vector3(0, y, side * (s.z * .5 - .012)), Vector3(s.x - .02, h * .62, .025), tone(tint, cream, .25))
			plain(Vector3(side * (s.x * .5 - .012), y, 0), Vector3(.025, h * .62, s.z - .02), tone(tint, cream, .25))

## Three-cornered pennants on a sagging line from a to b (town).
func pennants(a: Vector3, b: Vector3, tints: Array, count := 16) -> void:
	frame = Transform3D.IDENTITY
	var along := (b - a).normalized()
	var face := along.cross(Vector3.UP).normalized()
	for k in count:
		var t0 := (k + .12) / count
		var t1 := (k + .88) / count
		var p := a.lerp(b, t0) - Vector3(0, sin(t0 * PI) * .28, 0)
		var q := a.lerp(b, t1) - Vector3(0, sin(t1 * PI) * .28, 0)
		var tip := (p + q) * .5 - Vector3(0, .3, 0)
		for side in [1.0, -1.0]:
			_quad([p, q, tip], face * side, tints[k % tints.size()], M)

## Lamp shades and lamps. `kind`: 0 dome, 1 pleated cone, 2 globe, 3 drum.
func shade(at: Vector3, r: float, kind: int, tint: String) -> void:
	match kind % 4:
		0:
			turn(at, [Vector2(r * .9, 0), Vector2(r, r * .12), Vector2(r * .94, r * .5), Vector2(r * .66, r * .88), Vector2(r * .25, r * 1.05), Vector2(0, r * 1.08)], tint, 9)
			disc(at + Vector3(0, .012, 0), Vector3(r * 1.7, .012, r * 1.7), glow, 9)
		1:
			turn(at, [Vector2(r, 0), Vector2(r * .97, r * .06), Vector2(r * .5, r * 1.2), Vector2(r * .46, r * 1.2), Vector2(r * .9, r * .06)], tint, 9)
			disc(at + Vector3(0, r * .16, 0), Vector3(r * 1.7, .012, r * 1.7), glow, 9)
			disc(at + Vector3(0, .02, 0), Vector3(r * 2.04, .035, r * 2.04), tone(tint, white, .5), 9)
		2:
			ball(at + Vector3(0, r * .8, 0), Vector3(r, r, r) * 1.6, glow, 9)
			disc(at + Vector3(0, r * .1, 0), Vector3(r * .9, r * .2, r * .9), tint, 9)
		_:
			turn(at, [Vector2(r, 0), Vector2(r * .92, r * 1.15), Vector2(r * .86, r * 1.15), Vector2(r * .9, .01)], tint, 9)
			disc(at + Vector3(0, r * .55, 0), Vector3(r * 1.72, .012, r * 1.72), glow, 9)
			disc(at + Vector3(0, r * .1, 0), Vector3(r * 2.03, r * .1, r * 2.03), tone(tint, white, .45), 9)

func table_lamp(s: Vector3, kind: int, tint: String, foot: String) -> void:
	var r := minf(s.x, s.z) * (.5 if kind % 4 != 2 else .42)
	var top: float = s.y - r * [1.08, 1.2, 1.6, 1.15][kind % 4]
	match kind % 4:
		0: turn(Vector3.ZERO, [Vector2(0, 0), Vector2(r * .62, 0), Vector2(r * .66, .02), Vector2(r * .3, top * .3), Vector2(r * .22, top), Vector2(0, top)], foot, 9)
		1: turn(Vector3.ZERO, [Vector2(0, 0), Vector2(r * .4, 0), Vector2(r * .72, top * .3), Vector2(r * .6, top * .62), Vector2(r * .18, top * .86), Vector2(r * .15, top + .03), Vector2(0, top + .03)], foot, 9)
		2:
			disc(Vector3(0, .025, 0), Vector3(r * 1.5, .05, r * 1.5), foot, 12, .9)
			disc(Vector3(0, top * .5, 0), Vector3(.035, top, .035), brass, 6)
		_:
			ball(Vector3(0, top * .3, 0), Vector3(r * 1.1, top * .6, r * 1.1), foot, 9)
			ball(Vector3(0, top * .7, 0), Vector3(r * .75, top * .42, r * .75), foot, 9)
			disc(Vector3(0, top * .92, 0), Vector3(.03, top * .3, .03), brass, 6)
	shade(Vector3(0, top, 0), r, kind, tint)

func floor_lamp(s: Vector3, kind: int, tint: String) -> void:
	var r := minf(s.x, s.z) * .5
	var top: float = s.y - r * [1.08, 1.2, 1.6, 1.15][kind % 4]
	if kind % 2 == 0:
		disc(Vector3(0, .02, 0), Vector3(r * 1.5, .04, r * 1.5), iron, 10, .92)
		disc(Vector3(0, top * .5, 0), Vector3(.035, top, .035), brass, 6)
	else:
		for k in 3:
			var a := k * TAU / 3 + .5
			pipe([Vector3(cos(a) * r * .95, 0, sin(a) * r * .95), Vector3(cos(a) * .02, top, sin(a) * .02)], .02, oak, 5)
	shade(Vector3(0, top, 0), r, kind, tint)

func hung_lamp(s: Vector3, kind: int, tint: String) -> void:
	var r := minf(s.x, s.z) * .5
	disc(Vector3(0, s.y - .03, 0), Vector3(.16, .05, .16), brass, 8)
	disc(Vector3(0, s.y * .5 + r * .5, 0), Vector3(.018, s.y - r, .018), brass, 5)
	shade(Vector3.ZERO, r, kind, tint)

## A hanging sign: a rounded board behind the old lettering (the Label3D nodes stay). `old`: the box
## the old board had.
func sign_board(old: AABB, tint: String, rods := true) -> void:
	var c := old.get_center()
	frame = Transform3D.IDENTITY
	var x_wide := old.size.x > old.size.z
	var w := maxf(old.size.x, old.size.z)
	var y := old.position.y + .25
	frame = Transform3D(Basis(Vector3.UP, 0.0 if x_wide else PI / 2), Vector3(c.x, y, c.z))
	plain(Vector3.ZERO, Vector3(w, .48, .056), tint)
	for s in [-1.0, 1.0]:
		plain(Vector3(0, s * .26, 0), Vector3(w + .12, .05, .085), oak)
	if rods:
		for s in [-1.0, 1.0]:
			disc(Vector3(s * w * .4, (hi.y - .02 - y + .28) * .5, 0), Vector3(.022, hi.y - .02 - y - .28, .022), brass, 4)

## Curtain cloth with soft folds across x0..x1 on the wall frame, hanging from y1 to y0.
func cloth(x0: float, x1: float, y0: float, y1: float, z: float, tint: String, folds := 6, flare := 1.0) -> void:
	var n := folds * 4
	for j in 1:
		var points := []
		var verts := PackedVector3Array()
		var norms := PackedVector3Array()
		var ids := PackedInt32Array()
		var mid := (x0 + x1) * .5
		for i in n + 1:
			var a := i * TAU / 4.0
			var x := lerpf(x0, x1, float(i) / n)
			var bulge := sin(a) * .045
			var lean := -cos(a) * .75
			for row in [[y1, .6, 1.0], [y0, 1.25, flare]]:
				verts.append(frame * Vector3(mid + (x - mid) * row[2], row[0], z + bulge * row[1]))
				norms.append(frame.basis * Vector3(lean, 0, 1).normalized())
		for i in n:
			var k := i * 2
			kit._face(ids, verts, k, k + 1, k + 3, frame.basis * Vector3(0, 0, 1))
			kit._face(ids, verts, k, k + 3, k + 2, frame.basis * Vector3(0, 0, 1))
		kit._emit(Vector3.ZERO, Vector3.ZERO, verts, norms, ids, tint, M)
