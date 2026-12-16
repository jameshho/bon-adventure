extends RefCounted
## One base and one roof edge for the town's outsides (15 Dec 2026, exterior pass;
## docs/guides/BUILDING_DESIGN_BLUEPRINT.md "Exterior pass", docs/evidence/exterior-leisure-20261215).
## Used by steps in a building's own script:
##   var trim := preload("res://scripts/buildings/exterior_trim.gd")
##   trim.plinth(game, parent, [[x0, z0, x1, z1], ...])       # STONE band, top PLINTH_TOP
##   trim.coping(game, parent, [[x0, z0, x1, z1], ...], y)    # TRIM cap on a flat roof's edge
##   trim.plinth_in_shell(town, [root, ...], [[x0, z0, x1, z1], ...])  # straight into the shell
##   trim.edit_shell(town, [root, ...], colour, inside, "remove")  # a merged piece goes
## Rectangles are town coordinates (Apartment space, +X west, +Z north) of the piece's
## footprint. New pieces are plain boxes (Main.box(), no collision): the bake's shell merge
## (tools/shell_bake.gd) folds them into the unit's "Baked shell", so they add no draw calls.
## Since 9 Dec 2026 most outside pieces live only inside those merged meshes, with their colour in
## the vertices; edit_shell() changes them there, triangle by triangle: a triangle is picked when
## it has the colour and all its corners lie inside `inside`.
const Palette := preload("res://scripts/core/game_palette.gd")
## Shared numbers (exterior pass, matching the shop row's "Storefront plinth" and the Mystery
## House plinth): plinth top above the ground, coping cap height.
const PLINTH_TOP := 0.62
const COPING_HEIGHT := 0.18
const SLACK := 0.02

## Stone base band pieces, from the ground to PLINTH_TOP, one per footprint rectangle.
static func plinth(game, parent: Node3D, rects: Array, title := "Exterior plinth") -> void:
	_pieces(game, parent, rects, 0.0, PLINTH_TOP, Palette.STONE, title)

## Trim coping pieces on a flat roof's edge: from `top` (the roof slab's top) up COPING_HEIGHT.
static func coping(game, parent: Node3D, rects: Array, top: float, title := "Roof coping") -> void:
	_pieces(game, parent, rects, top, top + COPING_HEIGHT, Palette.TRIM, title)

static func _pieces(game, parent: Node3D, rects: Array, bottom: float, top: float, colour: Color, title: String) -> void:
	for r in rects:
		var size := Vector3(absf(r[2] - r[0]), top - bottom, absf(r[3] - r[1]))
		var at := Vector3((r[0] + r[2]) * 0.5, (bottom + top) * 0.5, (r[1] + r[3]) * 0.5)
		var piece: Node3D = game.box(title, Vector3.ZERO, size, colour, "", false)
		piece.reparent(parent, false)
		piece.transform = parent.global_transform.affine_inverse() * game.apartment.global_transform * Transform3D(Basis.IDENTITY, at)
		piece.owner = game.apartment

## The stone plinth added straight into the unit's biggest vertex-coloured Baked shell mesh under
## `roots` (five
## faces a piece, no bottom), for walls under deep eaves: the shell merge's sight test
## (tools/shell_bake.gd _seen_from_outside()) would file a separate piece there as interior, and a
## closed building's outside (tools/outside_bake.gd) draws only the shell.
static func plinth_in_shell(town: Node3D, roots: Array, rects: Array) -> int:
	var target: MeshInstance3D = null
	var most := -1
	for root in roots:
		for node in (root as Node).find_children("*", "MeshInstance3D", true, false):
			if node.get_meta("baked_merge", "") != "shell" or not node.mesh is ArrayMesh \
					or node.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_COLOR == 0:
				continue
			var tris := 0
			for s in node.mesh.get_surface_count():
				tris += node.mesh.surface_get_array_index_len(s) / 3
			if tris > most:
				most = tris
				target = node
	if target == null:
		push_error("exterior_trim: no Baked shell under %s" % [roots])
		return 0
	var mesh: ArrayMesh = target.mesh
	var to_local := _to_town(town, target).affine_inverse()
	var surfaces := []
	for s in mesh.get_surface_count():
		surfaces.append([mesh.surface_get_arrays(s), mesh.surface_get_material(s), mesh.surface_get_name(s)])
	var arrays: Array = surfaces[0][0]
	var faces := 0
	for r in rects:
		var low := Vector3(minf(r[0], r[2]), 0.0, minf(r[1], r[3]))
		var high := Vector3(maxf(r[0], r[2]), PLINTH_TOP, maxf(r[1], r[3]))
		faces += _add_box(arrays, to_local, low, high, Palette.STONE)
	mesh.clear_surfaces()
	for entry in surfaces:
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, entry[0])
		mesh.surface_set_material(mesh.get_surface_count() - 1, entry[1])
		mesh.surface_set_name(mesh.get_surface_count() - 1, entry[2])
	return faces

# Five faces of the box low..high (town coordinates; no bottom face) appended to `arrays`.
static func _add_box(arrays: Array, to_local: Transform3D, low: Vector3, high: Vector3, colour: Color) -> int:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var tangents = arrays[Mesh.ARRAY_TANGENT]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var c := (low + high) * 0.5
	var e := (high - low) * 0.5
	# Wind like the mesh's own first triangle (its corners against its normal).
	var i0: int = indices[0]
	var own := (vertices[indices[1]] - vertices[i0]).cross(vertices[indices[2]] - vertices[i0]).dot(normals[i0]) > 0.0
	for n in [Vector3.UP, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		var u: Vector3 = Vector3.RIGHT if absf(n.x) < 0.5 else Vector3.BACK
		var v: Vector3 = n.cross(u)
		var start := vertices.size()
		for corner in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
			var p: Vector3 = c + (n + u * corner[0] + v * corner[1]) * e
			vertices.append(to_local * p)
			normals.append((to_local.basis * n).normalized())
			colours.append(colour)
			if tangents != null:
				var t: Vector3 = (to_local.basis * u).normalized()
				tangents.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
		var a: Vector3 = to_local * (c + (n + u - v) * e) - to_local * (c + (n - u - v) * e)
		var b: Vector3 = to_local * (c + (n + u + v) * e) - to_local * (c + (n - u - v) * e)
		if (a.cross(b).dot(to_local.basis * n) > 0.0) != own:
			indices.append_array(PackedInt32Array([start, start + 2, start + 1, start, start + 3, start + 2]))
		else:
			indices.append_array(PackedInt32Array([start, start + 1, start + 2, start, start + 2, start + 3]))
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_INDEX] = indices
	return 5

## Changes the merged pieces of colour `colour` lying inside `inside` (coordinates of `town`, the
## Apartment) in the merged meshes under the unit's part nodes `roots`: action "remove" drops them, "recolour" paints them `arg` (a Color),
## "set_y" moves their corners with a height between arg[0] and arg[1] to height arg[2] (a band
## raised to the plinth top, a frame standing on a new base).
## Returns how many triangles changed.
static func edit_shell(town: Node3D, roots: Array, colour: Color, inside: AABB, action: String, arg = null) -> int:
	var grown := inside.grow(SLACK)
	var changed := 0
	var nodes := []
	for root in roots:
		nodes.append_array((root as Node).find_children("*", "MeshInstance3D", true, false))
	for node in nodes:
		var mesh := node.mesh as ArrayMesh
		if mesh == null or node.get_meta("baked_merge", "") != "shell":
			continue
		var to_town := _to_town(town, node)
		var surfaces := []
		var touched := false
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			var count := _edit_surface(arrays, to_town, colour, grown, action, arg)
			changed += count
			touched = touched or count > 0
			surfaces.append([arrays, mesh.surface_get_material(s), mesh.surface_get_name(s)])
		if not touched:
			continue
		mesh.clear_surfaces()
		for entry in surfaces:
			if (entry[0][Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
				continue
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, entry[0])
			mesh.surface_set_material(mesh.get_surface_count() - 1, entry[1])
			mesh.surface_set_name(mesh.get_surface_count() - 1, entry[2])
	return changed

static func _edit_surface(arrays: Array, to_town: Transform3D, colour: Color, inside: AABB, action: String, arg) -> int:
	var colours = arrays[Mesh.ARRAY_COLOR]
	var indices = arrays[Mesh.ARRAY_INDEX]
	if colours == null or indices == null or (indices as PackedInt32Array).is_empty():
		return 0
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var to_local := to_town.affine_inverse()
	var kept := PackedInt32Array()
	var done := {}
	var changed := 0
	for t in indices.size() / 3:
		var corners: Array[int] = [indices[t * 3], indices[t * 3 + 1], indices[t * 3 + 2]]
		var hit: bool = _same(colours[corners[0]], colour)
		for index in corners:
			hit = hit and inside.has_point(to_town * vertices[index])
		if not hit:
			kept.append_array(corners)
			continue
		changed += 1
		if action == "remove":
			continue
		kept.append_array(corners)
		for index in corners:
			if done.has(index):
				continue
			done[index] = true
			if action == "recolour":
				colours[index] = arg
			elif action == "set_y":
				var p: Vector3 = to_town * vertices[index]
				if p.y >= arg[0] and p.y <= arg[1]:
					p.y = arg[2]
					vertices[index] = to_local * p
	arrays[Mesh.ARRAY_INDEX] = kept
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_VERTEX] = vertices
	return changed

static func _to_town(town: Node, node: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	while node != null and node != town:
		if node is Node3D:
			t = node.transform * t
		node = node.get_parent()
	return t

static func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < 0.02
