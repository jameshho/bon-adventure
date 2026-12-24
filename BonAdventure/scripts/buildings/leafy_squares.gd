extends RefCounted
## Car parks as small leafy squares (user, 24 Dec 2026, Judgment aa6e0dd8679a). One side of a car park keeps its
## parking places, the other side becomes light plain paving with a tree in a round planter, flower islands and benches.
## Base step `leafy_squares` (base.gd); town coordinates: +X west, +Z north.
##
## A lot's own frame: `at` is the point on its middle line at the street edge, `u` points along the street to the square,
## `v` from the street to the building. Everything in LOTS is [u, v]. The middle (|u| under 3.4: the drive and the way to
## the door) stays free of anything solid. Each square is one mesh with its colours in the vertices: paving, planter,
## islands, flowers, and the lot's own bay lines and bollards, which were 70 loose pieces. Tree and benches are the
## town's own (tree_species.gd, natural_town_layout.gd bench()). The lot, its drive, words and kerbs are not touched.
const PAVING := Color("e9dfc9")
const EDGE := Color("d9c9ab")
const STONE := Color("f3ecdf")
const LEAF := [Color("5a934c"), Color("7cb859"), Color("a3d171")]
const LINE := Color("f5eddb")
const RAISE := 0.03
## paved: rectangles [u0, v0, u1, v1]. tree: [kind, profile, size, u, v]. islands: [u, v, half along u, half along v].
## benches: [u, v, where its sitter looks: u, v]. flowers: two colours. lot: a second square on that lot, in the same
## mesh. one_mesh: its benches are drawn in the square's mesh too (nothing near them to share a draw with).
const LOTS := {
	"Bakery": {"at": Vector2(111.45, 166), "u": Vector2(0, 1), "v": Vector2(1, 0),
		"paved": [[3.9, 0, 10.8, 11.4], [-2.2, 7.9, 3.9, 11.4]], "tree": ["maple", 0, .66, 7.2, 5.6],
		"islands": [[10.0, 2.6, .55, 1.7], [10.0, 8.8, .55, 1.7], [5.4, 1.0, 1.2, .55]],
		"benches": [[7.2, 8.6, 0, -1], [7.2, 2.6, 0, 1]], "flowers": ["f2856d", "fbf3e4"]},
	"Electronics": {"at": Vector2(112.35, 137), "u": Vector2(0, 1), "v": Vector2(1, 0),
		"paved": [[3.9, 0, 10.8, 9.5], [-2.2, 6.4, 3.9, 9.5]], "tree": ["birch", 0, .7, 7.2, 4.7],
		"islands": [[10.0, 2.2, .55, 1.4], [10.0, 7.2, .55, 1.4], [5.2, 1.0, 1.1, .55]],
		"benches": [[7.2, 7.6, 0, -1]], "flowers": ["f4c94f", "fbf3e4"]},
	"Bank": {"at": Vector2(111.45, 108), "u": Vector2(0, -1), "v": Vector2(1, 0),
		"paved": [[3.9, 0, 10.8, 11.4], [-2.2, 7.9, 3.9, 11.4]], "tree": ["oak", 2, .62, 7.2, 5.6],
		"islands": [[10.0, 2.6, .55, 1.7], [10.0, 8.8, .55, 1.7], [5.4, 1.0, 1.2, .55]],
		"benches": [[7.2, 8.6, 0, -1], [7.2, 2.6, 0, 1]], "flowers": ["f4c94f", "f2856d"]},
	"Clothing": {"at": Vector2(-120.65, 164), "u": Vector2(0, -1), "v": Vector2(-1, 0),
		"paved": [[3.9, 0, 10.8, 6.2], [-2.2, 3.7, 3.9, 6.2]], "tree": ["birch", 2, .68, 6.6, 3.0],
		"islands": [[10.1, 3.1, .5, 2.2], [6.2, .75, 1.6, .5]],
		"benches": [[8.75, 3.1, -1, 0]], "flowers": ["ee9db0", "fbf3e4"]},
	"East delivery": {"at": Vector2(-120.45, 115), "u": Vector2(0, 1), "v": Vector2(-1, 0),
		"paved": [[3.9, 0, 12.3, 9.4]], "tree": ["maple", 0, .64, 6.6, 3.1],
		"islands": [[9.85, 3.1, .4, 1.5], [6.6, .75, 1.9, .5]],      # the way to the supermarket's door is at u 11
		"benches": [[9.0, 3.1, -1, 0]], "flowers": ["f2856d", "f4c94f"], "one_mesh": true},
	"Police": {"at": Vector2(-120.95, 85), "u": Vector2(0, -1), "v": Vector2(-1, 0),
		"paved": [[7.0, 0, 11.3, 9.4], [3.0, 6.3, 7.0, 9.4]], "tree": ["oak", 0, .56, 9.4, 3.0],
		"islands": [[9.4, .75, 1.6, .5], [9.4, 8.5, 1.5, .5]],
		"benches": [[9.4, 5.9, 0, -1]], "flowers": ["8fb7e6", "fbf3e4"]},
	"Airport": {"at": Vector2(-77, 213.35), "u": Vector2(-1, 0), "v": Vector2(0, 1),
		"paved": [[4.0, 0, 12.8, 11.4]], "tree": ["oak", 1, .62, 8.2, 5.6],
		"islands": [[12.0, 2.6, .55, 1.8], [12.0, 8.8, .55, 1.8], [6.2, .9, 1.5, .55]],
		"benches": [[8.2, 8.8, 0, -1], [8.2, 2.5, 0, 1]], "flowers": ["8fb7e6", "f4c94f"], "one_mesh": true},
	"Furniture": {"at": Vector2(126, 210.35), "u": Vector2(1, 0), "v": Vector2(0, 1),
		"paved": [[3.9, 0, 11.8, 11.4], [-2.2, 8.2, 3.9, 11.4]], "tree": ["maple", 1, .66, 7.6, 5.6],
		"islands": [[11.0, 2.6, .55, 1.8], [11.0, 8.8, .55, 1.8], [5.7, .9, 1.4, .55]],
		"benches": [[7.6, 8.7, 0, -1], [7.6, 2.5, 0, 1]], "flowers": ["b9a3e0", "fbf3e4"]},
	"Sports": {"at": Vector2(96, 214.35), "u": Vector2(-1, 0), "v": Vector2(0, 1),
		"paved": [[2.2, 5.4, 8.8, 11.4], [-2.2, 8.2, 2.2, 11.4]], "tree": ["birch", 0, .7, 5.6, 8.0],
		"islands": [[5.6, 6.0, 2.0, .45], [5.6, 10.7, 1.9, .5]],
		"benches": [[8.0, 8.3, -1, 0]], "flowers": ["f4c94f", "fbf3e4"]},
	"Restaurant": {"at": Vector2(-45, 56.35), "u": Vector2(-1, 0), "v": Vector2(0, -1),
		"paved": [[11.0, 0, 20.8, 11.2]], "tree": ["oak", 0, .6, 16.0, 3.1],
		"islands": [[20.0, 3.0, .55, 2.0], [16.0, .75, 2.4, .5], [20.0, 9.0, .55, 1.5]],
		"benches": [[18.5, 3.1, -1, 0], [13.4, 3.1, 1, 0]], "flowers": ["f2856d", "fbf3e4"], "one_mesh": true, "kerbs": "Kerbs south"},
	"Restaurant east": {"at": Vector2(-45, 56.35), "u": Vector2(1, 0), "v": Vector2(0, -1), "lot": "Restaurant",
		"paved": [[16.6, 0, 20.8, 11.2]], "tree": ["birch", 0, .66, 18.8, 5.0],
		"islands": [[18.8, .9, 1.5, .55], [18.8, 10.2, 1.5, .55]],
		"benches": [[18.8, 7.9, 0, -1]], "flowers": ["ee9db0", "f4c94f"], "one_mesh": true},
	"Hospital": {"at": Vector2(65, 208.7), "u": Vector2(-1, 0), "v": Vector2(0, 1),
		"paved": [[3.9, 0, 13.8, 5.1], [-2.2, 3.0, 3.9, 5.1]], "tree": ["maple", 0, .62, 8.4, 2.6],
		"islands": [[13.0, 2.5, .55, 1.8], [5.2, .8, 1.1, .5]],
		"benches": [[11.0, 2.6, -1, 0]], "flowers": ["ee9db0", "fbf3e4"]},
	"School": {"at": Vector2(10, 208.6), "u": Vector2(-1, 0), "v": Vector2(0, 1),
		"paved": [[3.9, 0, 12.8, 7.2], [-2.2, 4.4, 3.9, 7.2]], "tree": ["oak", 2, .6, 8.0, 3.5],
		"islands": [[12.0, 3.6, .55, 2.4], [7.2, .8, 2.0, .5]],
		"benches": [[10.4, 3.5, -1, 0]], "flowers": ["f4c94f", "f2856d"]},
}
var verts := PackedVector3Array()
var norms := PackedVector3Array()
var cols := PackedColorArray()
var ids := PackedInt32Array()
var far := PackedInt32Array()      # the lighter version Godot draws from far off: no flowers, bushes or bollards
var small := false
var _bench: ArrayMesh
var rng := RandomNumberGenerator.new()
var _u := Vector2.ZERO
var _v := Vector2.ZERO
var _at := Vector2.ZERO
var _y := 0.0

func build(town: Node3D, game) -> void:
	var holder: Node3D = town.get_node("OutdoorDressing")
	var layout = preload("res://scripts/world/natural_town_layout.gd").new()
	layout.game = game
	# natural_town_layout.gd puts benches under the town; they go to the dressing with the rest.
	var gone := 0
	for name in LOTS:
		var plan: Dictionary = LOTS[name]
		var lot: Node3D = town.get_node(str(plan.get("lot", name)) + " parking")
		var ground: MeshInstance3D = lot.get_child(0)
		var box: AABB = town.global_transform.affine_inverse() * ground.global_transform * ground.get_aabb()
		_at = plan.at; _u = plan.u; _v = plan.v; _y = box.end.y
		rng.seed = hash(name)
		if not plan.has("lot"): verts = PackedVector3Array(); norms = PackedVector3Array(); cols = PackedColorArray(); ids = PackedInt32Array(); far = PackedInt32Array(); small = false
		var paved: Array[Rect2] = []
		for r in plan.paved: paved.append(_rect(r))
		for r in plan.paved: _slab(r)
		if plan.has("kerbs"):      # drawn here as well, so a lot with two squares costs no more draws than before
			var kerbs: MeshInstance3D = holder.get_node(plan.kerbs)
			_take(kerbs.mesh, town.global_transform.affine_inverse() * kerbs.global_transform, kerbs.get_active_material(0).get_shader_parameter("base_color"))
			kerbs.free()
		if not plan.has("lot"): gone += _own_lines(town, holder, box, _taken(name))
		var solid := StaticBody3D.new()
		solid.name = "Leafy square solids " + name
		var tree: Array = plan.tree
		_island(tree[3], tree[4], 1.15, 1.15, plan.flowers, 8, true)
		_solid(solid, tree[3], tree[4], 1.15, 1.15, true)
		for island in plan.islands:
			_island(island[0], island[1], island[2], island[3], plan.flowers, 4 + int(4.0 * maxf(island[2], island[3])), false)
			_solid(solid, island[0], island[1], island[2], island[3], false)
		holder.add_child(solid)
		_own(solid, town)
		var plant: Node3D = load("res://scenes/props/nature/species/%s.tscn" % tree[0]).instantiate()
		plant.name = "Square tree " + name
		plant.profile = tree[1]
		plant.draw_range = 150.0
		plant.scale = Vector3.ONE * tree[2]
		plant.position = _point(tree[3], tree[4], 0.3)
		plant.rotation.y = rng.randf_range(0.0, TAU)
		holder.add_child(plant)
		plant.owner = town
		for bench in plan.benches:
			var before: Array = game.apartment.get_children()
			var look: Vector2 = _u * bench[2] + _v * bench[3]
			layout.bench(_point(bench[0], bench[1], RAISE), atan2(-look.x, -look.y))
			var parts: Array = game.apartment.get_children().filter(func(node): return node not in before)
			_one_piece(parts, town, plan.has("one_mesh"))
			for node in parts.slice(0, 2):
				node.reparent(holder)
				node.name = "Square bench " + name
				_own(node, town)
		if LOTS.values().any(func(other): return other.get("lot", "") == name): continue
		var view := MeshInstance3D.new()
		view.name = "Leafy square " + name
		view.mesh = _mesh(name)
		view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(view)
		view.owner = town
	print("LEAFY SQUARES: %d squares, %d loose lines and bollards taken into them" % [LOTS.size(), gone])

## A bench of natural_town_layout.gd (seat, back, two feet) drawn as one mesh on its seat: one draw instead of
## three. The seat and back keep their click areas and solids; the feet, behind both, need none of their own.
func _one_piece(parts: Array, town: Node3D, in_square: bool) -> void:
	var seat: Node3D = parts[0]
	var into := seat.global_transform.affine_inverse()
	var views: Array = parts.map(func(part): return part.find_children("*", "MeshInstance3D", false, false)[0])
	if _bench == null:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		for view in views: tool.append_from(view.mesh, 0, into * view.global_transform)
		_bench = tool.commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		_bench.resource_name = "Soft bench in one piece"
		_bench.surface_set_material(0, views[0].mesh.surface_get_material(0))
	views[1].free()
	if in_square:
		_take(_bench, town.global_transform.affine_inverse() * seat.global_transform)
		views[0].free()
	else:
		views[0].mesh = _bench
		views[0].transform = Transform3D.IDENTITY
	# One mesh has no flat seat to find (seating_controller.gd), so the seat says where it is.
	seat.set_meta("sit_enabled", true)
	seat.set_meta("sit_position", Vector3(0, 0.065, 0))
	seat.set_meta("sit_forward", Vector3(0, 0, -1))
	for foot in parts.slice(2): foot.free()

## Draws `mesh` in this square's mesh, each corner of it once (its flat faces shade a little rounder).
## `tint`: over the colours in its vertices.
func _take(mesh: Mesh, pose: Transform3D, tint := Color.WHITE) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var place := PackedInt32Array()
	var known := {}
	for i in points.size():
		var own: Color = arrays[Mesh.ARRAY_COLOR][i] * tint if arrays[Mesh.ARRAY_COLOR] != null else tint
		var normal: Vector3 = pose.basis * arrays[Mesh.ARRAY_NORMAL][i]
		var key := [points[i].snapped(Vector3.ONE * 0.002), own]
		if known.has(key): norms[known[key]] += normal
		else: known[key] = _add(pose * points[i], normal, own)
		place.append(known[key])
	for at in known.values(): norms[at] = norms[at].normalized()
	for i in arrays[Mesh.ARRAY_INDEX]:
		ids.append(place[i])
		far.append(place[i])

func _own(node: Node, town: Node) -> void:
	node.owner = town
	for child in node.get_children(): _own(child, town)

## Every paved rectangle of the lot `name` belongs to (the restaurants' lot has two squares).
func _taken(name: String) -> Array[Rect2]:
	var found: Array[Rect2] = []
	var keep := [_at, _u, _v]
	for other in LOTS:
		if other != name and LOTS[other].get("lot", "") != name: continue
		_at = LOTS[other].at; _u = LOTS[other].u; _v = LOTS[other].v
		for r in LOTS[other].paved: found.append(_rect(r))
	_at = keep[0]; _u = keep[1]; _v = keep[2]
	return found

func _flat(u: float, v: float) -> Vector2:
	return _at + _u * u + _v * v

func _point(u: float, v: float, up := 0.0) -> Vector3:
	var p := _flat(u, v)
	return Vector3(p.x, _y + up, p.y)

func _rect(r: Array) -> Rect2:
	return Rect2(_flat(r[0], r[1]), Vector2.ZERO).expand(_flat(r[2], r[3]))

## The lot's bay lines outside the squares and its bollards beside the parking places, drawn in the square's mesh;
## the loose nodes go.
func _own_lines(town: Node3D, holder: Node3D, lot: AABB, squares: Array[Rect2]) -> int:
	var gone := 0
	var inverse := town.global_transform.affine_inverse()
	for node in town.get_children():
		if not str(node.name).begins_with("Parking bay "): continue
		var line: MeshInstance3D = node.get_child(0)
		var box: AABB = inverse * line.global_transform * line.get_aabb()
		if not lot.grow(0.2).has_point(box.get_center()): continue
		var strip := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
		for square in squares: strip = _cut(strip, square)
		if minf(strip.size.x, strip.size.y) > 0.05 and maxf(strip.size.x, strip.size.y) > 1.5:
			_lid(Vector3(strip.position.x, box.end.y, strip.position.y), Vector3(strip.size.x, 0, 0), Vector3(0, 0, strip.size.y), LINE)
		town.remove_child(node)
		node.free()
		gone += 1
	for node in holder.get_children():
		if not str(node.name).begins_with("Bollard"): continue
		var box: AABB = inverse * node.global_transform * node.get_aabb()
		if not lot.grow(1.0).has_point(Vector3(box.get_center().x, lot.get_center().y, box.get_center().z)): continue
		var spot := Vector2(box.get_center().x, box.get_center().z)
		if not squares.any(func(r: Rect2): return r.grow(0.7).has_point(spot)):
			var tint: Color = (node.material_override if node.material_override != null else node.get_active_material(0)).albedo_color
			_post(Vector3(spot.x, box.position.y, spot.y), box.size.x * 0.5, box.size.y, tint)
		holder.remove_child(node)
		node.free()
		gone += 1
	return gone

## `strip` without the part a square covers.
func _cut(strip: Rect2, square: Rect2) -> Rect2:
	var over := strip.intersection(square.grow(0.1))
	if over.size.x <= 0.0 or over.size.y <= 0.0: return strip
	if strip.size.x > strip.size.y:
		var left := over.position.x - strip.position.x
		var right := strip.end.x - over.end.x
		return Rect2(strip.position.x, strip.position.y, left, strip.size.y) if left > right else Rect2(over.end.x, strip.position.y, right, strip.size.y)
	var low := over.position.y - strip.position.y
	var high := strip.end.y - over.end.y
	return Rect2(strip.position.x, strip.position.y, strip.size.x, low) if low > high else Rect2(strip.position.x, over.end.y, strip.size.x, high)

# ------------------------------------------------------------------------------ the mesh

func _add(p: Vector3, n: Vector3, tint: Color) -> int:
	verts.append(p); norms.append(n); cols.append(tint)
	return verts.size() - 1

func _tri(a: int, b: int, c: int) -> void:
	var turned := (verts[b] - verts[a]).cross(verts[c] - verts[a]).dot(norms[a] + norms[b] + norms[c]) > 0.0
	var three := [a, c, b] if turned else [a, b, c]
	ids.append_array(three)
	if not small: far.append_array(three)

func _lid(corner: Vector3, a: Vector3, b: Vector3, tint: Color) -> void:
	var k := _add(corner, Vector3.UP, tint)
	_add(corner + a, Vector3.UP, tint); _add(corner + a + b, Vector3.UP, tint); _add(corner + b, Vector3.UP, tint)
	_tri(k, k + 1, k + 2); _tri(k, k + 2, k + 3)

## Light paving with one plain border, no pattern; its thin sides close the step down to the car park.
func _slab(r: Array) -> void:
	var rect := _rect(r)
	var y := _y + RAISE
	const BORDER := 0.22
	var outer := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	var small := rect.grow(-BORDER)
	var inner := [small.position, Vector2(small.end.x, small.position.y), small.end, Vector2(small.position.x, small.end.y)]
	# The arm to the door runs on into the square: no border between them.
	var joined: bool = absf(float(r[0])) < 3.0 and r[2] < 7.1 and r[0] < 3.1
	if joined:
		_lid(Vector3(rect.position.x, y, rect.position.y), Vector3(rect.size.x, 0, 0), Vector3(0, 0, rect.size.y), PAVING)
	else:
		_lid(Vector3(small.position.x, y, small.position.y), Vector3(small.size.x, 0, 0), Vector3(0, 0, small.size.y), PAVING)
	for i in 4:
		var j := (i + 1) % 4
		var a: Vector2 = outer[i]
		var b: Vector2 = outer[j]
		if not joined:
			var k := _add(Vector3(a.x, y, a.y), Vector3.UP, EDGE)
			_add(Vector3(b.x, y, b.y), Vector3.UP, EDGE)
			_add(Vector3(inner[j].x, y, inner[j].y), Vector3.UP, EDGE)
			_add(Vector3(inner[i].x, y, inner[i].y), Vector3.UP, EDGE)
			_tri(k, k + 1, k + 2); _tri(k, k + 2, k + 3)
		var out := ((a + b) * 0.5 - rect.get_center()).normalized()
		var side := Vector3(out.x, 0, out.y)
		var s := _add(Vector3(a.x, y, a.y), side, EDGE)
		_add(Vector3(b.x, y, b.y), side, EDGE); _add(Vector3(b.x, _y, b.y), side, EDGE); _add(Vector3(a.x, _y, a.y), side, EDGE)
		_tri(s, s + 1, s + 2); _tri(s, s + 2, s + 3)

## A flower island: a low round stone rim, a soft green mound in it and flowers on that. `hu`, `hv`: half its size.
func _island(u: float, v: float, hu: float, hv: float, flowers: Array, count: int, round_one: bool) -> void:
	var sides := 14
	var ends := minf(hu, hv)
	var outline := []      # [middle of its round end, way out]
	for q in sides:
		var a := TAU * (q + 0.5) / sides
		var way := Vector2(cos(a), sin(a))
		outline.append([Vector2(signf(way.x) * (hu - ends), signf(way.y) * (hv - ends)), way])
	# [share of the round end, height, outward and upward part of its normal, colour]
	var steps := [[1.0, 0.0, 1.0, 0.0, STONE.darkened(0.06)], [1.0, 0.2, 1.0, 0.35, STONE], [0.93, 0.25, 0.3, 1.0, STONE],
		[0.8, 0.25, -0.3, 1.0, STONE], [0.78, 0.2, 0.7, 0.7, LEAF[0]], [0.5, 0.38, 0.45, 0.9, LEAF[1]]]
	var rings := []
	for step in steps:
		rings.append(verts.size())
		for entry in outline:
			var p: Vector2 = entry[0] + entry[1] * ends * step[0]
			var n: Vector2 = _u * entry[1].x + _v * entry[1].y
			_add(_point(u + p.x, v + p.y, RAISE + step[1] - (RAISE if step[1] == 0.0 else 0.0)), Vector3(n.x * step[2], step[3], n.y * step[2]).normalized(), step[4])
	for r in steps.size() - 1:
		for q in sides:
			var p := (q + 1) % sides
			_tri(rings[r] + q, rings[r] + p, rings[r + 1] + q)
			_tri(rings[r] + p, rings[r + 1] + p, rings[r + 1] + q)
	var top := _add(_point(u, v, RAISE + 0.42), Vector3.UP, LEAF[1].lerp(LEAF[2], 0.35))
	for q in sides: _tri(rings[-1] + q, rings[-1] + (q + 1) % sides, top)
	# Two or three round little bushes on a long island, flowers in loose groups around them.
	small = true
	var along := Vector2(1, 0) if hu > hv else Vector2(0, 1)
	var reach := maxf(hu, hv) - ends
	if not round_one:
		for k in (2 if reach < 1.4 else 3):
			var share: float = lerpf(-0.8, 0.8, k / float(1 if reach < 1.4 else 2))
			var spot := Vector2(u, v) + along * reach * share
			_ball(_point(spot.x, spot.y, 0.46), Vector3(0.3, 0.27, 0.3) * rng.randf_range(0.9, 1.15), LEAF[0], LEAF[2], 8, 4)
	for k in count:
		var spot := Vector2.ZERO
		if round_one:
			var a := TAU * (k + rng.randf_range(-0.2, 0.2)) / count
			spot = Vector2(cos(a), sin(a)) * ends * rng.randf_range(0.56, 0.68)
		else:
			var t := (k + 0.5) / count
			spot = along * reach * lerpf(-1.05, 1.05, t) + Vector2(along.y, along.x) * ends * (0.5 if k % 2 == 0 else -0.5) * rng.randf_range(0.85, 1.1)
		var tint := Color(flowers[0 if k % 3 < 2 else 1])
		_ball(_point(u + spot.x, v + spot.y, 0.47), Vector3(0.105, 0.085, 0.105) * rng.randf_range(0.9, 1.2), tint.darkened(0.08), tint.lightened(0.12), 5, 3)
	small = false

func _ball(middle: Vector3, radii: Vector3, low: Color, high: Color, sides: int, rows: int) -> void:
	var rings := []
	for i in range(1, rows):
		var phi := PI * i / rows
		rings.append(verts.size())
		for q in sides:
			var way := Vector3(sin(phi) * cos(TAU * q / sides), cos(phi), sin(phi) * sin(TAU * q / sides))
			_add(middle + way * radii, (way / radii).normalized(), low.lerp(high, way.y * 0.5 + 0.5))
	var top := _add(middle + Vector3.UP * radii.y, Vector3.UP, high)
	for q in sides: _tri(rings[0] + q, rings[0] + (q + 1) % sides, top)
	for r in rings.size() - 1:
		for q in sides:
			var p := (q + 1) % sides
			_tri(rings[r] + q, rings[r] + p, rings[r + 1] + q)
			_tri(rings[r] + p, rings[r + 1] + p, rings[r + 1] + q)

func _post(foot: Vector3, radius: float, height: float, tint: Color) -> void:
	const SIDES := 8
	small = true
	var low := verts.size()
	for up in [0.0, height]:
		for q in SIDES:
			var way := Vector3(cos(TAU * q / SIDES), 0, sin(TAU * q / SIDES))
			_add(foot + way * radius + Vector3.UP * up, way, tint)
	var rim := verts.size()
	for q in SIDES: _add(verts[low + SIDES + q], Vector3.UP, tint)
	for q in SIDES:
		var p := (q + 1) % SIDES
		_tri(low + q, low + p, low + SIDES + q)
		_tri(low + p, low + SIDES + p, low + SIDES + q)
		if q > 1: _tri(rim, rim + q - 1, rim + q)
	small = false

func _mesh(title: String) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = ids
	var mesh := ArrayMesh.new()
	mesh.resource_name = "Leafy square " + title
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {0.1: far}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	mesh.surface_set_material(0, preload("res://scripts/objects/tree_species.gd").painted())
	return mesh

func _solid(body: StaticBody3D, u: float, v: float, hu: float, hv: float, round_one: bool) -> void:
	var node := CollisionShape3D.new()
	if round_one:
		node.shape = CylinderShape3D.new()
		node.shape.radius = hu
		node.shape.height = 0.4
	else:
		node.shape = BoxShape3D.new()
		var size := (_u * hu + _v * hv).abs() * 2.0
		node.shape.size = Vector3(size.x, 0.4, size.y)
	node.position = _point(u, v, 0.2)
	body.add_child(node)
