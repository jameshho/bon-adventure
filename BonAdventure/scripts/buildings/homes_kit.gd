extends "res://scripts/buildings/chef_kitchen.gd"
## Drawing kit for the home, school, chapel, Mystery House and barn (23 Dec 2026,
## docs/evidence/homes-looks-20261223): Alta Cocina's kitchen parts (cupboards, tiles, crockery) plus what
## rooms need: cut old furniture out of the merged meshes, repaint what stays, give word objects a new mesh.
## Loaded only in a bake. Positions are TOWN coordinates (+X west, +Z north); a wall frame
## (wall()) runs +x along the wall, +y up and +z into the room.
## - Word objects, click areas, colliders, seats and doors stay; only drawings change.
## - Everything else becomes vertex-coloured pieces that the bake merges into the lit room.
const Seaside := preload("res://scripts/buildings/seaside.gd")
const MERGED := ["shell", "area", "room"]

var game
var part: Node3D
var made := {}
var base := Vector3.ZERO          # what is being drawn is centred here
var planes: Array = []            # [axis, value, side]: faces pressed against these walls are left out
var cut := 0
var removed := 0
var drawn_new := 0

func start(the_town: Node3D, main, unit_part: Node3D, title: String) -> void:
	town = the_town
	game = main
	part = unit_part
	room = unit_part
	kit = Kit.new()
	fin = Finish.new(town, main, unit_part, title)

func done(title: String) -> void:
	fuse()
	print("%s: %d word meshes redrawn, %d old triangles cut, %d old meshes removed, %d triangles of new pieces; %s" % [title, swapped, cut, removed, drawn_new, fin.report()])

func at_town(node: Node3D) -> Transform3D:
	return town.global_transform.affine_inverse() * node.global_transform

# ------------------------------------------------------------------------------- taking old things away

## Cuts the triangles that lie wholly in a zone [x0, y0, z0, x1, y1, z1] out of the merged meshes of
## the unit's part (or `where`); `tints` keeps the cut to those old colours.
func clear(zones: Array, tints := [], where: Node = null) -> void:
	var boxes: Array[AABB] = []
	for z in zones:
		boxes.append(AABB(Vector3(z[0], z[1], z[2]), Vector3(z[3] - z[0], z[4] - z[1], z[5] - z[2])).grow(.004))
	for node: MeshInstance3D in (part if where == null else where).find_children("*", "MeshInstance3D", true, false):
		if not (node.mesh is ArrayMesh and node.get_meta("baked_merge", "") in MERGED):
			continue
		var pose := at_town(node)
		var near := boxes.filter(func(b): return b.intersects(pose * node.get_aabb()))
		if near.is_empty():
			continue
		var old := node.mesh as ArrayMesh
		var fresh := ArrayMesh.new()
		fresh.resource_name = old.resource_name
		var gone := 0
		for s in old.get_surface_count():
			var arrays := old.surface_get_arrays(s)
			var points: PackedVector3Array = pose * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
			var kept := PackedInt32Array()
			for t in range(0, ids.size(), 3):
				var hit := false
				if tints.is_empty() or (arrays[Mesh.ARRAY_COLOR] != null and _tint_in(arrays[Mesh.ARRAY_COLOR][ids[t]], tints)):
					for b: AABB in near:
						if b.has_point(points[ids[t]]) and b.has_point(points[ids[t + 1]]) and b.has_point(points[ids[t + 2]]):
							hit = true
							break
				if hit:
					gone += 1
				else:
					kept.append_array(PackedInt32Array([ids[t], ids[t + 1], ids[t + 2]]))
			if kept.is_empty():
				continue
			arrays[Mesh.ARRAY_INDEX] = kept
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			fresh.surface_set_material(fresh.get_surface_count() - 1, old.surface_get_material(s))
		cut += gone
		if gone == 0:
			continue
		if fresh.get_surface_count() == 0:
			node.get_parent().remove_child(node)
			node.queue_free()
		else:
			node.mesh = fresh

func _tint_in(colour: Color, tints: Array) -> bool:
	return tints.any(func(t): return absf(Color(t).r - colour.r) < .012 and absf(Color(t).g - colour.g) < .012 and absf(Color(t).b - colour.b) < .012)

## Repaints merged pieces inside `zone` by {old hex: new Color}; the baked lamp light stays.
func repaint(zone: Array, rules: Dictionary) -> int:
	var box := AABB(Vector3(zone[0], zone[1], zone[2]), Vector3(zone[3] - zone[0], zone[4] - zone[1], zone[5] - zone[2])).grow(.01)
	return Seaside.paint_merged(town, part, rules, func(corners: PackedVector3Array) -> bool:
		return Array(corners).all(func(p): return box.has_point(p)), MERGED)

## The nearest node with this word (and name start) within `reach` of a town position.
func find_word(word: String, at: Vector3, reach := .2, title := "") -> Node3D:
	var best: Node3D = null
	var far := reach
	for node in part.find_children("*", "Node3D", true, false):
		if str(node.get_meta("word_key", "")) != word or not String(node.name).begins_with(title):
			continue
		var d := at_town(node).origin.distance_to(at)
		if d < far:
			far = d
			best = node
	if best == null:
		push_error("homes kit: no %s at %s" % [word, at])
	return best

## The meshes that draw `node` itself: not those of word objects or scripted things inside it.
func views(node: Node) -> Array:
	var out := []
	for child in node.get_children():
		if child.has_meta("word_key") or child.get_script() != null or child.has_meta("door_state"):
			continue
		if child is MeshInstance3D and child.mesh != null:
			out.append(child)
		out.append_array(views(child))
	return out

func strip(node: Node, keep := []) -> void:
	for view: MeshInstance3D in views(node):
		if String(view.name) in keep:
			continue
		removed += 1
		if view.get_child_count() == 0 and view.get_parent() != null:
			view.get_parent().remove_child(view)
			view.queue_free()
		else:
			view.mesh = null

## One new mesh instead of the meshes that drew this object. `pose` is where the mesh is drawn from.
func put(node: Node3D, mesh: ArrayMesh, pose: Transform3D, keep := []) -> void:
	if node == null:
		return
	var old := views(node).filter(func(v): return not String(v.name) in keep)
	if old.is_empty():
		push_error("homes kit: %s has no mesh" % node.name)
		return
	# Click shapes hang under some old meshes: those stay where they are and only lose their drawing.
	var free_views := old.filter(func(v): return v.get_child_count() == 0)
	var view: MeshInstance3D
	if free_views.is_empty():
		view = MeshInstance3D.new()
		node.add_child(view)
		view.name = "Soft model"
		view.layers = old[0].layers
		view.cast_shadow = old[0].cast_shadow
		view.visibility_range_end = old[0].visibility_range_end
	else:
		view = free_views[0]
	for other: MeshInstance3D in old:
		if other == view: continue
		removed += 1
		if other.get_child_count() == 0:
			other.get_parent().remove_child(other)
			other.queue_free()
		else:
			other.mesh = null
	view.mesh = shared_finish(mesh)
	view.material_override = null
	for s in view.get_surface_override_material_count():
		view.set_surface_override_material(s, null)
	view.global_transform = town.global_transform * pose
	swapped += 1

## The town's plain finish (0.82) instead of the kit's own two: the runtime merge then puts these objects
## in the same surface as their neighbours, so a redrawn object costs no draw of its own.
var _finish: StandardMaterial3D

func shared_finish(mesh: ArrayMesh) -> ArrayMesh:
	for s in mesh.get_surface_count():
		var paint := mesh.surface_get_material(s) as StandardMaterial3D
		if paint == null or paint.emission_enabled or paint.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: continue
		if _finish == null:
			_finish = paint.duplicate()
			_finish.resource_name = ""
			_finish.roughness = .82
			_finish.metallic = 0.0
			_finish.metallic_specular = .5
		mesh.surface_set_material(s, _finish)
	return mesh

## Redraws a word object in town coordinates (use wall() inside `draw`).
func redraw(node: Node3D, draw: Callable, keep := []) -> void:
	if node == null: return
	base = at_town(node).origin
	frame = Transform3D(Basis.IDENTITY, -base)
	kit.begin()
	draw.call()
	put(node, kit.finish(String(node.name).validate_node_name()), Transform3D(Basis.IDENTITY, base), keep)
	base = Vector3.ZERO

## One more mesh on an object that `redraw` has drawn: the game measures a bed's lying spot from its separate
## parts (seating_controller.gd bed_seat()), so a headboard and a mattress can't be one mesh.
func also(node: Node3D, title: String, draw: Callable) -> void:
	var first: MeshInstance3D = views(node)[0]
	base = at_town(node).origin
	frame = Transform3D(Basis.IDENTITY, -base)
	kit.begin()
	draw.call()
	var view := MeshInstance3D.new()
	node.add_child(view)
	view.name = title
	view.mesh = shared_finish(kit.finish(title))
	view.transform = at_town(node).affine_inverse() * Transform3D(Basis.IDENTITY, base)
	view.layers = first.layers
	view.cast_shadow = first.cast_shadow
	view.visibility_range_end = first.visibility_range_end
	base = Vector3.ZERO

## Redraws copies of one object from a shared mesh, drawn about the object's own origin and turn
## in town metres (without its scale). Objects with one `key` share the mesh.
func copy(node: Node3D, key: String, draw: Callable, keep := []) -> void:
	if node == null: return
	if not made.has(key):
		frame = Transform3D.IDENTITY
		kit.begin()
		draw.call()
		made[key] = kit.finish(key)
	var pose := at_town(node)
	put(node, made[key], Transform3D(pose.basis.orthonormalized(), pose.origin), keep)

## Swaps finely divided plank floors of one colour inside `zones` [x0, z0, x1, z1] for an even sheet of
## `step` squares at `y`: the same look and soft shading for a few hundred triangles.
func even_floor(colour: String, zones: Array, y := .03, step := 1.0) -> void:
	const FINE := .05
	var filled := {}
	for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if not (node.mesh is ArrayMesh and node.get_meta("baked_merge", "") in MERGED): continue
		var pose := at_town(node)
		for s in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(s)
			if arrays[Mesh.ARRAY_COLOR] == null: continue
			var points: PackedVector3Array = pose * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			for t in range(0, ids.size(), 3):
				var a := points[ids[t]]
				var b := points[ids[t + 1]]
				var c := points[ids[t + 2]]
				if absf(a.y - y) > .012 or absf(b.y - y) > .012 or absf(c.y - y) > .012 or not _tint_in(arrays[Mesh.ARRAY_COLOR][ids[t]], [colour]): continue
				var low := a.min(b).min(c)
				var high := a.max(b).max(c)
				if not zones.any(func(z): return low.x > z[0] - .01 and low.z > z[1] - .01 and high.x < z[2] + .01 and high.z < z[3] + .01): continue
				var pa := Vector2(a.x, a.z)
				var pb := Vector2(b.x, b.z)
				var pc := Vector2(c.x, c.z)
				for i in range(floori(low.x / FINE), ceili(high.x / FINE) + 1):
					for j in range(floori(low.z / FINE), ceili(high.z / FINE) + 1):
						if not filled.has(Vector2i(i, j)) and Geometry2D.point_is_inside_triangle(Vector2(i + .5, j + .5) * FINE, pa, pb, pc):
							filled[Vector2i(i, j)] = true
	# Joints between planks.
	var joints := []
	for cell: Vector2i in filled:
		for way: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			if not filled.has(cell + way) and (filled.has(cell + way * 2) or filled.has(cell + way * 3)): joints.append(cell + way)
	for cell in joints: filled[cell] = true
	clear(zones.map(func(z): return [z[0], y - .035, z[1], z[2], y + .004, z[3]]), [colour])
	# One rectangle a square, or a few where a wall or doorway cuts it.
	var n := roundi(step / FINE)
	var quads := 0
	kit.begin()
	frame = Transform3D.IDENTITY
	var squares := {}
	for cell: Vector2i in filled:
		squares[Vector2i(floori(float(cell.x) / n), floori(float(cell.y) / n))] = true
	for square: Vector2i in squares:
		for i in n:
			for j in n:
				var at: Vector2i = square * n + Vector2i(i, j)
				if not filled.has(at): continue
				var w := 1
				while i + w < n and filled.has(at + Vector2i(w, 0)): w += 1
				var d := 1
				while j + d < n and range(w).all(func(k): return filled.has(at + Vector2i(k, d))): d += 1
				for a in w:
					for b in d: filled.erase(at + Vector2i(a, b))
				if w * d < 3: continue
				var p := Vector2(at) * FINE
				var q := p + Vector2(w, d) * FINE
				_quad([Vector3(p.x, y, p.y), Vector3(q.x, y, p.y), Vector3(q.x, y, q.y), Vector3(p.x, y, q.y)], Vector3.UP, colour)
				quads += 1
	fin.flat("Even floor", kit.finish("Even floor"), Vector3.ZERO)
	drawn_new += quads * 2
	print("  even floor: %d triangles" % (quads * 2))

## Every "Baked room" mesh is a draw of its own, and years of steps left dozens with a handful of triangles.
## The small ones (up to `most` triangles) join the smallest big one of the same parent around them.
func fuse(most := 420) -> void:
	var rooms := []
	for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if view.get_meta("baked_merge", "") != "room" or view.mesh == null or view.mesh.get_surface_count() != 1 or view.get_child_count() > 0: continue
		rooms.append({"view": view, "box": at_town(view) * view.get_aabb(), "tris": view.mesh.surface_get_array_index_len(0) / 3})
	rooms.sort_custom(func(a, b): return a.tris < b.tris)
	var joined := 0
	for small in rooms:
		if small.tris > most or small.view.is_queued_for_deletion(): continue
		var host = null
		for big in rooms:
			if big == small or big.has("gone") or big.tris <= small.tris or big.view.get_parent() != small.view.get_parent(): continue
			if big.view.visibility_range_end != 0.0 and (small.view.visibility_range_end == 0.0 or big.view.visibility_range_end < small.view.visibility_range_end): continue
			if big.view.mesh.surface_get_material(0) != small.view.mesh.surface_get_material(0) or big.view.material_override != small.view.material_override: continue
			if not (big.box as AABB).grow(.6).encloses(small.box): continue
			if host == null or (big.box as AABB).get_volume() < (host.box as AABB).get_volume(): host = big
		if host == null: continue
		var a: Array = host.view.mesh.surface_get_arrays(0)
		var b: Array = small.view.mesh.surface_get_arrays(0)
		if range(Mesh.ARRAY_MAX).any(func(k): return (a[k] == null) != (b[k] == null)): continue
		var move: Transform3D = host.view.global_transform.affine_inverse() * small.view.global_transform
		var turn_by := move.basis.inverse().transposed()
		var first: int = a[Mesh.ARRAY_VERTEX].size()
		for k in Mesh.ARRAY_MAX:
			if a[k] == null: continue
			var extra = b[k]
			if k == Mesh.ARRAY_VERTEX: extra = move * (extra as PackedVector3Array)
			elif k == Mesh.ARRAY_NORMAL:
				var turned_normals := PackedVector3Array()
				for n: Vector3 in extra: turned_normals.append((turn_by * n).normalized())
				extra = turned_normals
			elif k == Mesh.ARRAY_INDEX:
				var moved := PackedInt32Array()
				for id: int in extra: moved.append(id + first)
				extra = moved
			a[k].append_array(extra)
		var old: ArrayMesh = host.view.mesh
		var fresh := ArrayMesh.new()
		fresh.resource_name = old.resource_name
		fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, old.surface_get_format(0) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		fresh.surface_set_material(0, old.surface_get_material(0))
		host.view.mesh = fresh
		host.tris += small.tris
		host.box = (host.box as AABB).merge(small.box)
		small["gone"] = true
		small.view.get_parent().remove_child(small.view)
		small.view.queue_free()
		joined += 1
	print("  fused %d small room meshes of %d" % [joined, rooms.size()])

## Round things drawn with far more sides than anybody can see get fewer: the same shape.
func slim(most := 28) -> void:
	var known := {}
	for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if node.mesh == null or node.mesh is ArrayMesh: continue
		if not known.has(node.mesh): known[node.mesh] = _fewer_sides(node.mesh, most)
		node.mesh = known[node.mesh]

func _fewer_sides(old: Mesh, most := 28) -> Mesh:
	var big := old.get_aabb().size.length()
	var sides := most if big > .9 else (16 if big > .2 else 8)
	if old is CylinderMesh and old.radial_segments > sides:
		var fresh: CylinderMesh = old.duplicate()
		fresh.radial_segments = sides
		fresh.rings = 0
		return fresh
	if old is SphereMesh and old.radial_segments > sides:
		var fresh: SphereMesh = old.duplicate()
		fresh.radial_segments = sides
		fresh.rings = maxi(3, sides / 2 - 1)
		return fresh
	if old is TorusMesh and old.rings > sides:
		var fresh: TorusMesh = old.duplicate()
		fresh.rings = sides
		fresh.ring_segments = 5
		return fresh
	return old

func _plain_colour(view: MeshInstance3D, surface: int) -> Variant:
	var paint: Material = view.material_override
	if paint == null: paint = view.get_active_material(surface)
	if not paint is BaseMaterial3D or paint.emission_enabled or paint.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or paint.albedo_texture != null:
		return null
	return paint

## Draws an object made of many small plain meshes as one mesh (one draw instead of up to forty).
## `tints` {old hex: new Color} repaints it; `rounded` turns its boxes into soft ones. Glass, glowing and
## textured parts, words inside it and scripted things stay as they are.
func gather(node: Node3D, tints := {}, rounded := 0.0, most := 12) -> void:
	if node == null: return
	base = at_town(node).origin
	frame = Transform3D(Basis.IDENTITY, -base)
	kit.begin()
	var used := []
	var stay := []
	for view: MeshInstance3D in views(node):
		if view.mesh.get_surface_count() == 0: continue
		var paints := range(view.mesh.get_surface_count()).map(func(s): return _plain_colour(view, s))
		if paints.has(null) or view.get_meta("baked_merge", "") != "":
			stay.append(String(view.name))
			continue
		used.append(view)
		var pose := frame * at_town(view)
		var box := view.mesh as BoxMesh
		if box != null and rounded > 0.0:
			var hex: String = paints[0].albedo_color.to_html(false)
			var size: Vector3 = box.size * pose.basis.get_scale()
			var sides := [size.x, size.y, size.z]
			sides.sort()
			if sides[1] > .1 and sides[0] > .03:
				kit.soft_box(pose.origin, size, (Color(tints[hex]) if tints.has(hex) else Color(hex)).to_html(false), S, pose.basis.orthonormalized().get_euler(), rounded)
				continue
		var mesh := _fewer_sides(view.mesh, most)
		var turn_by := pose.basis.inverse().transposed()
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			var points: PackedVector3Array = pose * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var norms := PackedVector3Array()
			for n: Vector3 in arrays[Mesh.ARRAY_NORMAL]: norms.append((turn_by * n).normalized())
			var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
			var paint: BaseMaterial3D = paints[mini(s, paints.size() - 1)]
			if not paint.vertex_color_use_as_albedo or arrays[Mesh.ARRAY_COLOR] == null:
				var hex := paint.albedo_color.to_html(false)
				kit._emit(Vector3.ZERO, Vector3.ZERO, points, norms, ids, (Color(tints[hex]).to_html(false) if tints.has(hex) else hex), S)
				continue
			# Already one painted mesh: colour by colour.
			var by := {}
			for t in range(0, ids.size(), 3):
				var hex: String = (arrays[Mesh.ARRAY_COLOR][ids[t]] as Color).to_html(false)
				if not by.has(hex): by[hex] = PackedInt32Array()
				by[hex].append_array(PackedInt32Array([ids[t], ids[t + 1], ids[t + 2]]))
			for hex in by:
				var place := {}
				var p2 := PackedVector3Array()
				var n2 := PackedVector3Array()
				var i2 := PackedInt32Array()
				for id in by[hex]:
					if not place.has(id):
						place[id] = p2.size()
						p2.append(points[id])
						n2.append(norms[id])
					i2.append(place[id])
				kit._emit(Vector3.ZERO, Vector3.ZERO, p2, n2, i2, (Color(tints[hex]).to_html(false) if tints.has(hex) else hex), S)
	if used.size() == 0: return
	put(node, kit.finish(String(node.name).validate_node_name()), Transform3D(Basis.IDENTITY, base), stay)
	base = Vector3.ZERO

## Repaints an own (not merged) vertex-coloured mesh by {old hex: new Color}.
func recolour(view: MeshInstance3D, tints: Dictionary) -> void:
	var old := view.mesh as ArrayMesh
	var fresh := ArrayMesh.new()
	fresh.resource_name = old.resource_name
	for s in old.get_surface_count():
		var arrays := old.surface_get_arrays(s)
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for k in colours.size():
			for hex in tints:
				if _tint_in(colours[k], [hex]):
					colours[k] = Color(tints[hex], colours[k].a)
					break
		arrays[Mesh.ARRAY_COLOR] = colours
		fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		fresh.surface_set_material(s, old.surface_get_material(s))
	view.mesh = fresh

## New colours for single (not merged) plain parts under `top` whose name matches one of `names`
## (empty: all): {old hex: new Color}. Glowing ones keep glowing, in the new colour.
var _retints := {}

func retint(top: Node, rules: Dictionary, names := []) -> int:
	var count := 0
	for view: MeshInstance3D in top.find_children("*", "MeshInstance3D", true, false):
		if view.mesh == null or view.get_meta("baked_merge", "") != "": continue
		if not names.is_empty() and not names.any(func(n): return String(view.name).begins_with(n) or String(view.get_parent().name).begins_with(n)): continue
		for s in view.mesh.get_surface_count():
			var paint := view.get_active_material(s) as StandardMaterial3D
			if view.material_override is StandardMaterial3D: paint = view.material_override
			if paint == null or paint.albedo_texture != null: continue
			for hex in rules:
				if not _tint_in(paint.albedo_color, [hex]): continue
				var key := [paint, hex]
				if not _retints.has(key):
					var fresh: StandardMaterial3D = paint.duplicate()
					fresh.resource_name = ""
					fresh.albedo_color = Color(rules[hex], paint.albedo_color.a)
					if fresh.emission_enabled: fresh.emission = Color(rules[hex])
					_retints[key] = fresh
				if view.material_override == paint: view.material_override = _retints[key]
				elif view.get_surface_override_material(s) != null: view.set_surface_override_material(s, _retints[key])
				else: view.material_override = _retints[key]
				count += 1
				break
	return count

## The town box around the meshes that draw `node`.
func boxed(node: Node) -> AABB:
	var box := AABB()
	for view: MeshInstance3D in views(node):
		if view.mesh.get_surface_count() == 0: continue
		var own := at_town(view) * view.get_aabb()
		box = own if box.size == Vector3.ZERO else box.merge(own)
	return box

## Redraws with one shared mesh at a given pose: draw it once around the origin, floor y 0.
func copy_at(node: Node3D, key: String, pose: Transform3D, draw: Callable) -> void:
	if not made.has(key):
		frame = Transform3D.IDENTITY
		kit.begin()
		draw.call()
		made[key] = kit.finish(key)
	put(node, made[key], pose)

## A flat convex shape in the wall frame.
func flat(points: Array, z: float, tint: String) -> void:
	_quad(points.map(func(p): return Vector3(p.x, p.y, z)), Vector3(0, 0, 1), tint)

func panel(x0: float, y0: float, x1: float, y1: float, z: float, tint: String) -> void:
	flat([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)], z, tint)

## Any flat outline clipped to `inside`, cut into triangles.
func clipped(points: PackedVector2Array, inside: PackedVector2Array, z: float, tint: String) -> void:
	for part_shape in Geometry2D.intersect_polygons(points, inside):
		var ids := Geometry2D.triangulate_polygon(part_shape)
		for t in range(0, ids.size(), 3):
			flat([part_shape[ids[t]], part_shape[ids[t + 1]], part_shape[ids[t + 2]]], z, tint)

## A thin flat line along points.
func line(points: Array, wide: float, z: float, tint: String) -> void:
	for k in points.size() - 1:
		var along: Vector2 = (points[k + 1] - points[k]).normalized() * wide * .5
		var side := Vector2(-along.y, along.x)
		flat([points[k] - along + side, points[k] - along - side, points[k + 1] + along - side, points[k + 1] + along + side], z, tint)

## Round rug: rings of [diameter, hex] from the outside in.
func round_rug(c: Vector3, rings: Array) -> void:
	for k in rings.size():
		var a: float = rings[k][0] * .5
		var y: float = .02 + k * .006
		var ring_points := range(28).map(func(i): return Vector3(cos(i * TAU / 28) * a, 0, sin(i * TAU / 28) * a))
		if k == 0:
			for i in 28:
				_quad([c + ring_points[i], c + ring_points[(i + 1) % 28], c + ring_points[(i + 1) % 28] + Vector3.UP * y, c + ring_points[i] + Vector3.UP * y], ring_points[i].normalized(), rings[k][1])
		_quad(ring_points.map(func(p): return c + p + Vector3.UP * y), Vector3.UP, rings[k][1])

## A work table on tapered legs under a rounded top; `box` is the old one in town coordinates
## (top at box.end.y). Long ones get a middle pair of legs and a drawer cupboard.
func work_table(box: AABB, tint: String, cupboard := true) -> void:
	var long_x := box.size.x >= box.size.z
	var c := box.get_center()
	wall(Vector3(c.x, box.position.y, c.z), Vector2(0, 1) if long_x else Vector2(1, 0))
	var l := maxf(box.size.x, box.size.z)
	var w := minf(box.size.x, box.size.z)
	var h := box.size.y
	puff(Vector3(0, h - .055, 0), Vector3(l, .11, w), oak_top, S, .7)
	plain(Vector3(0, h - .17, 0), Vector3(l - .24, .13, w - .2), tint)
	var pairs := [-l * .5 + .16, l * .5 - .16]
	if l > 5.5: pairs.append(0.0)
	for x in pairs:
		for z in [-w * .5 + .14, w * .5 - .14]:
			disc(Vector3(x, (h - .11) * .5, z), Vector3(.085, h - .11, .085), oak_top, 7, 1.35)
	if cupboard and l > 2.4:
		var x := l * .5 - .86
		plain(Vector3(x, h * .5 + .02, 0), Vector3(1.0, h - .26, w - .22), tint)
		for z in [-1.0, 1.0]:
			for j in 2:
				var high := (h - .34) * .5
				var y := .17 + high * (j + .5)
				kit.soft_box(frame * Vector3(x, y, z * (w * .5 - .1)), Vector3(.92, high - .04, .05), hexm(Color(tint), Palette.WHITEWASH, .3), S, turned(Vector3.ZERO), .7)
				plain(Vector3(x, y, z * (w * .5 - .065)), Vector3(.24, .035, .035), brass)

var oak_top := hexm(Palette.WOOD, Palette.CREAM, .3)

# ------------------------------------------------------------------------------- drawing

func wall(origin: Vector3, facing := Vector2(0, 1)) -> void:
	frame = Transform3D(Basis(Vector3.UP, Finish.yaw_of(facing)), origin - base)

## Lighter versions of the kitchen's shapes: thin rods are plain boxes, flat fronts have no back,
## small round things fewer sides.
func soft(c: Vector3, s: Vector3, tint: String, f := S, bevel := .4, r := Vector3.ZERO) -> void:
	var sides := [s.x, s.y, s.z]
	sides.sort()
	if sides[1] <= .1:
		kit.bx(frame * c, s, tint, S, turned(r))
	elif s.z <= .07 and s.z == sides[0] and r == Vector3.ZERO:
		var h := s * .5
		var b := minf(s.z * .5 * clampf(bevel * 1.4, .3, 1.0), .03)
		var front := [Vector3(-h.x + b, -h.y + b, h.z), Vector3(h.x - b, -h.y + b, h.z), Vector3(h.x - b, h.y - b, h.z), Vector3(-h.x + b, h.y - b, h.z)]
		var rim := [Vector3(-h.x, -h.y, h.z - b), Vector3(h.x, -h.y, h.z - b), Vector3(h.x, h.y, h.z - b), Vector3(-h.x, h.y, h.z - b)]
		_quad(front.map(func(p): return c + p), Vector3(0, 0, 1), tint)
		for k in 4:
			var out: Vector3 = [Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(-1, 0, 0)][k]
			var m := (k + 1) % 4
			_quad([c + rim[k], c + rim[m], c + front[m], c + front[k]], (out + Vector3(0, 0, 1)).normalized(), tint)
			var back := Vector3(0, 0, -s.z + b)
			_quad([c + rim[k] + back, c + rim[m] + back, c + rim[m], c + rim[k]], out, tint)
	else:
		kit.soft_box(frame * c, s, tint, S, turned(r), bevel)

func ball(c: Vector3, s: Vector3, tint: String, sides := 8) -> void:
	var big := maxf(s.x, maxf(s.y, s.z))
	super(c, s, tint, mini(sides, 5 if big < .08 else (6 if big < .16 else 12)))

func disc(c: Vector3, s: Vector3, tint: String, sides := 12, top := 1.0, r := Vector3.ZERO) -> void:
	super(c, s, tint, mini(sides, 7 if maxf(s.x, s.z) < .13 else 24), top, r)

func pipe(points: Array, radius: float, tint: String, sides := 6) -> void:
	super(points, radius, tint, 3 if radius < .02 else mini(sides, 5))

func piece(title: String, draw: Callable) -> void:
	base = Vector3.ZERO
	frame = Transform3D.IDENTITY
	if _together:
		draw.call()
		return
	kit.begin()
	draw.call()
	var mesh: ArrayMesh = _unpressed(kit.finish(title))
	var count := 0
	for k in mesh.get_surface_count():
		count += mesh.surface_get_array_index_len(k) / 3
	drawn_new += count
	print("  piece %s: %d triangles" % [title, count])
	if count > 0:
		fin.flat(title, mesh, Vector3.ZERO)

## Everything `draw` adds with piece() ends up in one mesh: one draw for a whole room's furniture.
var _together := false

func together(title: String, draw: Callable) -> void:
	piece(title, func() -> void:
		_together = true
		draw.call()
		_together = false)

## A piece that belongs to a node that is hidden now and then: it stays that node's own child.
func piece_under(node: Node3D, title: String, draw: Callable) -> void:
	base = Vector3.ZERO
	frame = Transform3D.IDENTITY
	kit.begin()
	draw.call()
	var view := MeshInstance3D.new()
	view.name = title
	view.mesh = shared_finish(_unpressed(kit.finish(title)))
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(view)
	view.global_transform = town.global_transform

## A piece without the faces nobody can see: pressed on the floor or on one of `planes`.
func _unpressed(mesh: ArrayMesh) -> ArrayMesh:
	var fresh := ArrayMesh.new()
	fresh.resource_name = mesh.resource_name
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var kept := PackedInt32Array()
		for t in range(0, ids.size(), 3):
			var a := points[ids[t]]
			var b := points[ids[t + 1]]
			var c := points[ids[t + 2]]
			var hidden := false
			for p in planes:
				var k: int = p[0]
				if (a[k] - p[1]) * p[2] > -.014 and (b[k] - p[1]) * p[2] > -.014 and (c[k] - p[1]) * p[2] > -.014:
					hidden = true
					break
			if not hidden:
				kept.append_array(PackedInt32Array([ids[t], ids[t + 1], ids[t + 2]]))
		if kept.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = kept
		fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		fresh.surface_set_material(fresh.get_surface_count() - 1, mesh.surface_get_material(s))
	return fresh

## The four walls and the floor of a room, for _unpressed().
func room_box(x0: float, x1: float, z0: float, z1: float, floor_y := .03, ceiling := 99.0) -> void:
	planes = [[0, x0, -1.0], [0, x1, 1.0], [2, z0, -1.0], [2, z1, 1.0], [1, floor_y, -1.0], [1, ceiling, 1.0]]

func block(a: Vector3, b: Vector3) -> void:
	super(a, b)
	fin.root.get_child(-1).name = "Room blocker %d" % fin.root.get_child_count()

## Glazed tiles in rows with staggered joints, on the wall frame; quads only.
func glaze(x0: float, x1: float, y0: float, y1: float, z: float, a: Color, b: Color, joint: Color, size := Vector2(.34, .2), most := .5) -> void:
	var cols := maxi(1, roundi((x1 - x0) / size.x))
	var rows := maxi(1, roundi((y1 - y0) / size.y))
	var w := (x1 - x0) / cols
	var h := (y1 - y0) / rows
	_quad([Vector3(x0, y0, z - .008), Vector3(x1, y0, z - .008), Vector3(x1, y1, z - .008), Vector3(x0, y1, z - .008)], Vector3(0, 0, 1), joint.to_html(false))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for j in rows:
		var shift := w * .5 if j % 2 == 1 else 0.0
		for i in cols + (1 if shift > 0.0 else 0):
			var p := maxf(x0, x0 + i * w - shift) + .008
			var q := minf(x1, x0 + (i + 1) * w - shift) - .008
			_quad([Vector3(p, y0 + j * h + .008, z), Vector3(q, y0 + j * h + .008, z), Vector3(q, y0 + (j + 1) * h - .008, z), Vector3(p, y0 + (j + 1) * h - .008, z)], Vector3(0, 0, 1), a.lerp(b, rng.randf_range(0, most)).to_html(false))

## Lower wall between two town points: boards (or `tile`), a skirting and a rounded cap.
func dado(a: Vector2, b: Vector2, floor_y: float, facing: Vector2, high: float, colour: Color, cap: String, tile := false, step := .42) -> void:
	wall(Vector3((a.x + b.x) * .5, floor_y, (a.y + b.y) * .5), facing)
	var half := a.distance_to(b) * .5
	if half < .03: return
	if tile:
		glaze(-half, half, 0, high, .035, Palette.WHITEWASH.lerp(colour, .28), Palette.WHITEWASH.lerp(colour, .75), Palette.WALL_CREAM)
	else:
		var h := colour.to_html(false)
		plain(Vector3(0, high * .5, .012), Vector3(half * 2, high, .024), h)
		var n := maxi(1, roundi(half * 2 / step))
		var dark := colour.lerp(Palette.IRON, .16).to_html(false)
		for k in range(1, n):
			var x := -half + half * 2 * k / n
			_quad([Vector3(x - .009, .26, .026), Vector3(x + .009, .26, .026), Vector3(x + .009, high, .026), Vector3(x - .009, high, .026)], Vector3(0, 0, 1), dark)
		plain(Vector3(0, .13, .025), Vector3(half * 2, .26, .05), cap)
	soft(Vector3(0, high + .02, .035), Vector3(half * 2, .07, .09), cap, S, .6)

## dado() along every wall of a rectangular room; `gaps` are [side, centre, half width] in town
## coordinates, side being "x0", "x1", "z0" or "z1".
func dado_room(x0: float, x1: float, z0: float, z1: float, floor_y: float, high: float, colour: Color, cap: String, gaps := [], tile := false, step := .42) -> void:
	for side in ["x0", "x1", "z0", "z1"]:
		var along_x: bool = side in ["z0", "z1"]
		var runs := [[x0, x1] if along_x else [z0, z1]]
		for gap in gaps:
			if gap[0] != side: continue
			var next := []
			for run in runs:
				if gap[1] + gap[2] <= run[0] or gap[1] - gap[2] >= run[1]:
					next.append(run)
					continue
				if gap[1] - gap[2] > run[0]: next.append([run[0], gap[1] - gap[2]])
				if gap[1] + gap[2] < run[1]: next.append([gap[1] + gap[2], run[1]])
			runs = next
		var facing := {"x0": Vector2(1, 0), "x1": Vector2(-1, 0), "z0": Vector2(0, 1), "z1": Vector2(0, -1)}[side] as Vector2
		var fixed := {"x0": x0, "x1": x1, "z0": z0, "z1": z1}[side] as float
		for run in runs:
			dado(Vector2(run[0], fixed) if along_x else Vector2(fixed, run[0]), Vector2(run[1], fixed) if along_x else Vector2(fixed, run[1]), floor_y, facing, high, colour, cap, tile, step)

## A soft rug: rounded edge, a lighter field and a border line. Centre on the floor.
func soft_rug(c: Vector3, size: Vector2, edge: String, field: String, line := "") -> void:
	soft(c + Vector3(0, .02, 0), Vector3(size.x, .04, size.y), edge, M, .8)
	_quad([c + Vector3(-size.x * .5 + .16, .043, -size.y * .5 + .16), c + Vector3(size.x * .5 - .16, .043, -size.y * .5 + .16), c + Vector3(size.x * .5 - .16, .043, size.y * .5 - .16), c + Vector3(-size.x * .5 + .16, .043, size.y * .5 - .16)], Vector3.UP, field, M)
	if line != "":
		for s in [-1.0, 1.0]:
			_quad([c + Vector3(-size.x * .5 + .34, .046, s * (size.y * .5 - .38) - .03), c + Vector3(size.x * .5 - .34, .046, s * (size.y * .5 - .38) - .03), c + Vector3(size.x * .5 - .34, .046, s * (size.y * .5 - .38) + .03), c + Vector3(-size.x * .5 + .34, .046, s * (size.y * .5 - .38) + .03)], Vector3.UP, line, M)

## A leafy plant in a rounded pot, `h` high.
func leafy(at: Vector3, h: float, pot: String) -> void:
	turn(at, [Vector2(0, 0), Vector2(.17, 0), Vector2(.24, .1), Vector2(.25, .34), Vector2(.21, .36), Vector2(.19, .3), Vector2(0, .3)], pot, 12)
	var greens := [hexm(Palette.LEAF_DARK, Palette.INK_SOFT, .15), hexm(Palette.LEAF_DARK, Palette.LEAF, .35), hexm(Palette.LEAF_DARK, Palette.LEAF, .1)]
	for k in 6:
		var a := k * 2.4
		var tall := h - .2 - .11 * (k % 3) * h
		var out := .13 + .05 * (k % 3)
		pipe([at + Vector3(0, .3, 0), at + Vector3(cos(a) * out, tall, sin(a) * out)], .013, greens[0], 3)
		kit.ball(frame * (at + Vector3(cos(a) * (out + .08), tall, sin(a) * (out + .08))), Vector3(.36, .07, .22), greens[k % 3], S, Vector3(0, -a, .45) + Vector3(0, frame.basis.get_euler().y, 0), 5)

## A pendant with a round shade: cord from the ceiling, shade bottom at `y`.
func hung_lamp(at: Vector3, ceiling: float, shade: String, across := .62) -> void:
	var a := across * .5
	pipe([Vector3(at.x, ceiling, at.z), at + Vector3(0, a * 1.05, 0)], .015, brass, 4)
	turn(at, [Vector2(a, 0), Vector2(a * 1.01, .03), Vector2(a * .88, a * .45), Vector2(a * .55, a * .85), Vector2(a * .16, a * 1.1), Vector2(0, a * 1.13)], shade, 14)
	turn(at, [Vector2(0, a * .35), Vector2(a * .55, a * .35), Vector2(a * .94, .01)], cream, 14)
	ball(at + Vector3(0, a * .12, 0), Vector3(a * .62, a * .55, a * .62), hexm(Palette.SUN, Palette.CREAM, .7), 8)

## A gathered curtain hanging from y1 to y0 between x0 and x1, seen from both sides.
func drape(x0: float, x1: float, y0: float, y1: float, z: float, tint: String, other: String, folds := 5, deep := .05) -> void:
	for k in folds * 2:
		var a := Vector3(lerpf(x0, x1, k / (folds * 2.0)), 0, z + (deep if k % 2 == 0 else -deep))
		var b := Vector3(lerpf(x0, x1, (k + 1) / (folds * 2.0)), 0, z + (-deep if k % 2 == 0 else deep))
		var out := (b - a).cross(Vector3.UP).normalized()
		if out.z < 0: out = -out
		for face in [1.0, -1.0]:
			_quad([a + Vector3.UP * y0, b + Vector3.UP * y0, b + Vector3.UP * y1, a + Vector3.UP * y1], out * face, tint if k % 2 == 0 else other)

## A row of books standing from x0 to x1 (wall frame), backs at `z`.
func books(x0: float, x1: float, y: float, z: float, tints: Array, seed_value := 1, high := .34) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var x := x0
	while x < x1 - .06:
		var w := rng.randf_range(.06, .11)
		var h := high * rng.randf_range(.78, 1.0)
		if rng.randf() < .1:
			x += .1
			continue
		var tint: String = tints[rng.randi() % tints.size()]
		_quad([Vector3(x, y, z), Vector3(x + w - .008, y, z), Vector3(x + w - .008, y + h, z), Vector3(x, y + h, z)], Vector3(0, 0, 1), tint)
		_quad([Vector3(x, y + h, z), Vector3(x + w - .008, y + h, z), Vector3(x + w - .008, y + h, z - .22), Vector3(x, y + h, z - .22)], Vector3.UP, tint)
		_quad([Vector3(x + w - .008, y, z), Vector3(x + w - .008, y, z - .22), Vector3(x + w - .008, y + h, z - .22), Vector3(x + w - .008, y + h, z)], Vector3.RIGHT, tint)
		_quad([Vector3(x, y, z - .22), Vector3(x, y, z), Vector3(x, y + h, z), Vector3(x, y + h, z - .22)], Vector3.LEFT, tint)
		x += w

const BOOK_TINTS := [["5f86a8", "8fb4c4", "d98f78", "e9c98c", "f0e4cc", "7fa58a", "b0617a"]]
