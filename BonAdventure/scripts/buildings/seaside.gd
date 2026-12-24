extends RefCounted
## Seaside village look (user, 22 Dec 2026: docs/evidence/themes-20261222/README.md, theme B): recolours
## what a town scene already holds, for steps that run at bake time (docs/guides/MODULAR_TOWN.md).
## Rules are {old colour (hex): new Color}; an old colour matches within TOLERANCE per channel (the
## saved 16-bit meshes round colours a little). Nothing found is changed in place: materials and
## meshes are shared, so each gets one recoloured copy.
const TOLERANCE := 0.012

## Colours painted into merged meshes (tools/shell_bake.gd, meta baked_merge) of `kinds` under
## `part`. Only pieces `where` accepts change: it gets each piece's corners in town coordinates
## (a piece = triangles that share corners, so one face of a box). Returns the corners changed.
static func paint_merged(town: Node3D, part: Node, rules: Dictionary, where: Callable, kinds := ["shell"]) -> int:
	var to_town := town.global_transform.affine_inverse()
	var changed := 0
	for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if not node.get_meta("baked_merge", "") in kinds or not node.mesh is ArrayMesh:
			continue
		var mesh := node.mesh as ArrayMesh
		var copy := ArrayMesh.new()
		var touched := 0
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			touched += _paint(arrays, to_town * node.global_transform, rules, where)
			var flags := mesh.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
			copy.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arrays, [], {}, flags)
			copy.surface_set_material(s, mesh.surface_get_material(s))
		if touched == 0:
			continue
		var overrides := []
		for s in node.get_surface_override_material_count():
			overrides.append(node.get_surface_override_material(s))
		node.mesh = copy
		for s in overrides.size():
			node.set_surface_override_material(s, overrides[s])
		changed += touched
	return changed

## Moves the corners of the merged meshes under `part` that lie in `box` (town coordinates): `to` gets a
## corner and returns its new place. Returns the corners moved.
static func move_merged(town: Node3D, part: Node, box: AABB, to: Callable, kinds := ["shell"]) -> int:
	var to_town := town.global_transform.affine_inverse()
	var moved := 0
	for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if not node.get_meta("baked_merge", "") in kinds or not node.mesh is ArrayMesh:
			continue
		var pose := to_town * node.global_transform
		var back := pose.affine_inverse()
		var mesh := node.mesh as ArrayMesh
		var copy := ArrayMesh.new()
		var here := 0
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for i in points.size():
				var at := pose * points[i]
				if box.has_point(at):
					points[i] = back * (to.call(at) as Vector3)
					here += 1
			arrays[Mesh.ARRAY_VERTEX] = points
			copy.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arrays, [], {}, mesh.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			copy.surface_set_material(s, mesh.surface_get_material(s))
		if here > 0:
			var overrides := []
			for s in node.get_surface_override_material_count():
				overrides.append(node.get_surface_override_material(s))
			node.mesh = copy
			for s in overrides.size():
				node.set_surface_override_material(s, overrides[s])
			moved += here
	return moved

static func _paint(arrays: Array, pose: Transform3D, rules: Dictionary, where: Callable) -> int:
	if arrays[Mesh.ARRAY_COLOR] == null:
		return 0
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
	# Pieces: corners joined by triangles (union-find).
	var head := PackedInt32Array(range(points.size()))
	for i in range(0, index.size(), 3):
		var a := _head(head, index[i])
		for j in [index[i + 1], index[i + 2]]:
			head[_head(head, j)] = a
	var pieces := {}
	for i in points.size():
		var h := _head(head, i)
		if not pieces.has(h):
			pieces[h] = []
		pieces[h].append(i)
	var changed := 0
	for h in pieces:
		var target: Variant = pick(colours[h], rules)
		if target == null:
			continue
		var corners := PackedVector3Array()
		for i in pieces[h]:
			corners.append(pose * points[i])
		if where.is_valid() and not where.call(corners):
			continue
		for i in pieces[h]:
			colours[i] = Color(target as Color, colours[i].a)
			changed += 1
	arrays[Mesh.ARRAY_COLOR] = colours
	return changed

static func _head(head: PackedInt32Array, i: int) -> int:
	while head[i] != i:
		head[i] = head[head[i]]
		i = head[i]
	return i

## The new colour for `colour`, or null.
static func pick(colour: Color, rules: Dictionary) -> Variant:
	for old in rules:
		var c := Color(old)
		if absf(c.r - colour.r) < TOLERANCE and absf(c.g - colour.g) < TOLERANCE and absf(c.b - colour.b) < TOLERANCE:
			return rules[old]
	return null

## Plain materials on the meshes under `top` (itself included). Returns the surfaces changed.
static func paint_pieces(top: Node, rules: Dictionary) -> int:
	var copies := {}
	var changed := 0
	for node in [top] + top.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null or mi.has_meta("baked_merge"):
			continue
		if mi.material_override != null:
			var swap: Variant = _copy(mi.material_override, rules, copies)
			if swap != null:
				mi.material_override = swap
				changed += 1
			continue
		for s in mi.mesh.get_surface_count():
			var swap: Variant = _copy(mi.get_active_material(s), rules, copies)
			if swap != null:
				mi.set_surface_override_material(s, swap)
				changed += 1
	return changed

static func _copy(material: Material, rules: Dictionary, copies: Dictionary) -> Variant:
	if copies.has(material):
		return copies[material]
	var made: Variant = null
	if material is BaseMaterial3D:
		var target: Variant = pick((material as BaseMaterial3D).albedo_color, rules)
		if target != null:
			made = material.duplicate()
			made.albedo_color = Color(target as Color, material.albedo_color.a)
	copies[material] = made
	return made

## Ground shaders (road, paving): `rules` is {shader file: {old base colour: new}}, `extra` more
## parameters for every changed material of that file.
static func paint_ground(town: Node3D, rules: Dictionary, extra := {}) -> int:
	var copies := {}
	var changed := 0
	for node: GeometryInstance3D in town.find_children("*", "GeometryInstance3D", true, false):
		var material := node.material_override as ShaderMaterial
		if material == null or material.shader == null:
			continue
		if not copies.has(material):
			copies[material] = null
			var file := material.shader.resource_path.get_file()
			var base = material.get_shader_parameter("base_color")
			var target: Variant = pick(base, rules.get(file, {})) if base is Color else null
			if target != null:
				var copy := material.duplicate() as ShaderMaterial
				copy.set_shader_parameter("base_color", target)
				for key in extra.get(file, {}):
					copy.set_shader_parameter(key, extra[file][key])
				copies[material] = copy
		if copies[material] != null:
			node.material_override = copies[material]
			changed += 1
	return changed
