extends RefCounted
## Takes out triangles nobody can ever see (24 Dec 2026, docs/evidence/soft-roofs-20261223/README.md): backs
## of boards against a wall, undersides on a floor, ends inside a post. A triangle goes only when every ray
## from many points on its front meets the back of another solid face of the same merged pieces within REACH.
## Run at bake time (tools/bake_unit.gd), never in the game.
const Roofs := preload("res://scripts/buildings/town_roofs.gd")
const REACH := 2.0
const RAYS := 96
const LIFT := .004
const LOW := .3

## `parts`: the nodes whose merged pieces (meta "baked_merge") are looked at together, in town coordinates.
static func trim(town: Node3D, parts: Array) -> int:
	var to_town := town.global_transform.affine_inverse()
	var views: Array[MeshInstance3D] = []
	var solid := PackedVector3Array()
	for part: Node in parts:
		for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			if not view.has_meta("baked_merge") or not view.mesh is ArrayMesh or view.visibility_range_end > 0.0 or view.visibility_range_begin > 0.0 or not view.is_visible_in_tree():
				continue
			views.append(view)
			for s in view.mesh.get_surface_count():
				if _solid(view, s):
					solid.append_array(_corners(view, s, to_town))
	var tree := TriangleMesh.new()
	if solid.is_empty() or not tree.create_from_faces(solid):
		return 0
	var fan := PackedVector3Array()
	for i in RAYS:
		var y := (i + .5) / RAYS
		var turn := i * 2.399963
		fan.append(Vector3(cos(turn) * sqrt(1 - y * y), y, sin(turn) * sqrt(1 - y * y)))
	var gone := 0
	for view in views:
		var old := view.mesh as ArrayMesh
		var fresh := ArrayMesh.new()
		var out := 0
		for s in old.get_surface_count():
			var arrays := old.surface_get_arrays(s)
			if _solid(view, s) and old.get_blend_shape_count() == 0:
				var p := _corners(view, s, to_town)
				var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(p.size()))
				var keep := PackedInt32Array()
				for i in range(0, ids.size(), 3):
					if _unseen(p[i], p[i + 1], p[i + 2], tree, solid, fan):
						out += 1
					else:
						keep.append_array([ids[i], ids[i + 1], ids[i + 2]])
				arrays = _pack(arrays, keep)
			if arrays[Mesh.ARRAY_INDEX] != null and arrays[Mesh.ARRAY_INDEX].is_empty():
				continue
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			fresh.surface_set_material(fresh.get_surface_count() - 1, old.surface_get_material(s))
		if out > 0 and fresh.get_surface_count() == old.get_surface_count():
			view.mesh = fresh
			gone += out
			print("UNSEEN %s: %d triangles out" % [view.name, out])
	return gone

## Cuts a merged piece in two at `line` on a town axis (0 = x, 2 = z; whole triangles, a crossing one goes to the
## higher half), so the half behind the camera is not drawn. Both halves keep the piece's marks and materials.
static func split(town: Node3D, view: MeshInstance3D, axis: int, line: float) -> void:
	var to_town := town.global_transform.affine_inverse()
	var old := view.mesh as ArrayMesh
	var halves: Array[ArrayMesh] = [ArrayMesh.new(), ArrayMesh.new()]
	for s in old.get_surface_count():
		var arrays := old.surface_get_arrays(s)
		var p := _corners(view, s, to_town)
		var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(p.size()))
		var parts := [PackedInt32Array(), PackedInt32Array()]
		for i in range(0, ids.size(), 3):
			parts[0 if maxf(maxf(p[i][axis], p[i + 1][axis]), p[i + 2][axis]) < line else 1].append_array(PackedInt32Array([ids[i], ids[i + 1], ids[i + 2]]))
		for h in 2:
			if not parts[h].is_empty():
				halves[h].add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _pack(arrays, parts[h]), [], {}, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
				halves[h].surface_set_material(halves[h].get_surface_count() - 1, old.surface_get_material(s))
	if halves[0].get_surface_count() == 0 or halves[1].get_surface_count() == 0:
		return
	var second := view.duplicate() as MeshInstance3D
	view.mesh = halves[0]
	second.mesh = halves[1]
	view.get_parent().add_child(second, true)
	print("UNSEEN %s cut at %s %.1f" % [view.name, "xyz"[axis], line])

## Small merged shell pieces (up to `most` triangles) go into the biggest one of the same material: a draw less each.
static func gather(town: Node3D, part: Node3D, most := 120) -> void:
	var pieces: Array = part.find_children("*", "MeshInstance3D", true, false).filter(func(v: MeshInstance3D) -> bool:
		return v.get_meta("baked_merge", "") == "shell" and v.mesh is ArrayMesh and v.is_visible_in_tree() and v.visibility_range_end == 0.0 and v.get_child_count() == 0)
	var size := func(v: MeshInstance3D) -> int: return v.mesh.get_faces().size() / 3
	pieces.sort_custom(func(a, b): return size.call(a) > size.call(b))
	for small: MeshInstance3D in pieces:
		if size.call(small) > most or small.mesh.get_surface_count() != 1 or not _solid(small, 0):
			continue
		var look := small.get_active_material(0)
		for big: MeshInstance3D in pieces:
			if size.call(big) <= most or big.cast_shadow != small.cast_shadow or big.layers != small.layers:
				continue
			var at := -1
			for s in big.mesh.get_surface_count():
				if big.get_active_material(s) == look:
					at = s
			if at < 0:
				continue
			var joined := ArrayMesh.new()
			for s in big.mesh.get_surface_count():
				var arrays: Array = big.mesh.surface_get_arrays(s)
				if s == at:
					Roofs._append(arrays, small.mesh.surface_get_arrays(0), big.global_transform.affine_inverse() * small.global_transform)
				joined.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, big.mesh.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
				joined.surface_set_material(s, big.mesh.surface_get_material(s))
			print("UNSEEN %s (%d) joins %s" % [small.name, size.call(small), big.name])
			big.mesh = joined
			small.get_parent().remove_child(small)
			small.queue_free()
			break

static func _solid(view: MeshInstance3D, s: int) -> bool:
	var look := view.get_active_material(s) as StandardMaterial3D
	return view.mesh.surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES and look != null \
		and look.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and look.cull_mode == BaseMaterial3D.CULL_BACK

static func _corners(view: MeshInstance3D, s: int, to_town: Transform3D) -> PackedVector3Array:
	var arrays: Array = view.mesh.surface_get_arrays(s)
	var points: PackedVector3Array = (to_town * view.global_transform) * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	if arrays[Mesh.ARRAY_INDEX] == null:
		return points
	var out := PackedVector3Array()
	for i: int in arrays[Mesh.ARRAY_INDEX]:
		out.append(points[i])
	return out

static func _unseen(a: Vector3, b: Vector3, c: Vector3, tree: TriangleMesh, solid: PackedVector3Array, fan: PackedVector3Array) -> bool:
	var normal := (c - a).cross(b - a)
	if normal.length() < 1e-9:
		return true   # no area
	normal = normal.normalized()
	if normal.y < -.99 and a.y < LOW:
		return true   # an underside lower than any camera
	var side := (b - a).normalized()
	var frame := Basis(side, normal, side.cross(normal))
	var n := clampi(ceili(maxf(maxf(a.distance_to(b), b.distance_to(c)), c.distance_to(a)) / .35), 2, 24)
	var middle := (a + b + c) / 3.0
	for i in n + 1:
		for j in n + 1 - i:
			var at := (a + (b - a) * i / n + (c - a) * j / n).lerp(middle, .04) + normal * LIFT
			for ray in fan:
				if not _blocked(at, frame * ray, tree, solid):
					return false
	return true

static func _blocked(at: Vector3, way: Vector3, tree: TriangleMesh, solid: PackedVector3Array) -> bool:
	var from := at
	for step in 6:
		var hit := tree.intersect_ray(from, way)
		if hit.is_empty() or at.distance_to(hit.position) > REACH:
			return false
		var f: int = hit.face_index * 3
		# Seen from its back here = seen from its front by whoever looks this way.
		if (solid[f + 2] - solid[f]).cross(solid[f + 1] - solid[f]).dot(way) > 0.0:
			return true
		from = hit.position + way * .001
	return false

## The same surface with only the triangles `keep` and the corners they use.
static func _pack(arrays: Array, keep: PackedInt32Array) -> Array:
	var count: int = arrays[Mesh.ARRAY_VERTEX].size()
	var place := PackedInt32Array()
	place.resize(count)
	place.fill(-1)
	var used := PackedInt32Array()
	var ids := PackedInt32Array()
	for i in keep:
		if place[i] < 0:
			place[i] = used.size()
			used.append(i)
		ids.append(place[i])
	var out := arrays.duplicate()
	for slot in Mesh.ARRAY_MAX:
		if slot == Mesh.ARRAY_INDEX or arrays[slot] == null:
			continue
		var wide: int = arrays[slot].size() / count
		var kept = arrays[slot].duplicate()
		kept.resize(used.size() * wide)
		for k in used.size():
			for w in wide:
				kept[k * wide + w] = arrays[slot][used[k] * wide + w]
		out[slot] = kept
	out[Mesh.ARRAY_INDEX] = ids
	return out
