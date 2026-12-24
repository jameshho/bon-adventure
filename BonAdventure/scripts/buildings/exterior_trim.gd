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
const SLACK := 0.02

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
