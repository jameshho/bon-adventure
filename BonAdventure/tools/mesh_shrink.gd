extends RefCounted
## Smaller meshes in a baked town scene (13 Dec 2026, docs/evidence/shrink-and-light-20261213).
## tools/bake_unit.gd runs this on every scene it saves, before tools/mesh_share.gd. For each
## ArrayMesh stored in the scene (not in a prefab or import, no skin or blend shapes):
## - vertices that are the same in every array are stored once (indexed), so the GPU also runs
##   them once;
## - positions are stored in 16 bits (Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES) when the mesh is at most
##   COMPRESS_MAX_SIZE across: a step is then at most 0.6 mm, below every gap between layers.
## Triangles, their order, surfaces, materials, colours and UVs stay as they were. A surface that
## is already indexed and compressed is left alone, so running it again changes nothing.
const MaterialPalette = preload("res://tools/material_palette.gd")
const COMPRESS_MAX_SIZE := 40.0
var counts := {}

func count(key: String, amount := 1) -> void:
	counts[key] = counts.get(key, 0) + amount

func apply(top: Node) -> void:
	var made := {}
	for node in [top] + top.find_children("*", "", true, false):
		var holder: Object = null
		if node is MeshInstance3D and (node as MeshInstance3D).skin == null:
			holder = node
		elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			holder = (node as MultiMeshInstance3D).multimesh
		if holder == null or not holder.get("mesh") is ArrayMesh:
			continue
		var mesh: ArrayMesh = holder.get("mesh")
		if not made.has(mesh):
			made[mesh] = shrunk(mesh)
		if made[mesh] == mesh:
			continue
		# A node keeps its surface materials: setting a mesh clears them.
		var overrides: Array = []
		if node is MeshInstance3D:
			for s in (node as MeshInstance3D).get_surface_override_material_count():
				overrides.append((node as MeshInstance3D).get_surface_override_material(s))
		holder.set("mesh", made[mesh])
		for s in overrides.size():
			if overrides[s] != null:
				(node as MeshInstance3D).set_surface_override_material(s, overrides[s])

## A smaller copy of `mesh`, or `mesh` itself when nothing is gained or it must stay as it is.
func shrunk(mesh: ArrayMesh) -> ArrayMesh:
	if mesh.resource_local_to_scene or not MaterialPalette.town_owned(mesh) or mesh.get_blend_shape_count() > 0 \
			or mesh.get_surface_count() == 0 or mesh.shadow_mesh != null or mesh.get_script() != null:
		return mesh
	var size := mesh.get_aabb().size
	var fits := maxf(size.x, maxf(size.y, size.z)) <= COMPRESS_MAX_SIZE
	var surfaces: Array = []
	var gained := false
	for s in mesh.get_surface_count():
		var format := mesh.surface_get_format(s)
		var arrays := mesh.surface_get_arrays(s)
		if mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES or format & (Mesh.ARRAY_FORMAT_BONES | Mesh.ARRAY_FORMAT_CUSTOM0) \
				or RenderingServer.mesh_get_surface(mesh.get_rid(), s).has("lods"):
			return mesh
		var packed := (format & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES) != 0
		var before := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var after := before
		# Compressed surfaces are not welded again: unpacking and packing would lose precision.
		if not packed:
			arrays = weld(arrays)
			after = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var pack: bool = packed or fits and arrays[Mesh.ARRAY_NORMAL] != null
		if pack != packed or after < before:
			gained = true
		surfaces.append([arrays, pack, before, after])
	if not gained:
		return mesh
	var out := ArrayMesh.new()
	for s in surfaces.size():
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surfaces[s][0], [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES if surfaces[s][1] else 0)
		out.surface_set_material(s, mesh.surface_get_material(s))
		out.surface_set_name(s, mesh.surface_get_name(s))
		count("vertices before", surfaces[s][2])
		count("vertices after", surfaces[s][3])
	out.resource_name = mesh.resource_name
	out.custom_aabb = mesh.custom_aabb
	for meta in mesh.get_meta_list():
		out.set_meta(meta, mesh.get_meta(meta))
	count("meshes shrunk")
	return out

## `arrays` with each distinct vertex once (compared exactly, over every array) and an index list.
static func weld(arrays: Array) -> Array:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var used: Array = []
	for kind in Mesh.ARRAY_INDEX:
		# Tangents are the engine's fill-in unless UVs are there to use them.
		if arrays[kind] != null and not (kind == Mesh.ARRAY_TANGENT and arrays[Mesh.ARRAY_TEX_UV] == null):
			used.append(kind)
	var first := {}
	var keep := PackedInt32Array()
	var place := PackedInt32Array()
	place.resize(vertices.size())
	for i in vertices.size():
		var key: Array = []
		for kind in used:
			if kind == Mesh.ARRAY_TANGENT:
				key.append(Vector4(arrays[kind][i * 4], arrays[kind][i * 4 + 1], arrays[kind][i * 4 + 2], arrays[kind][i * 4 + 3]))
			else:
				key.append(arrays[kind][i])
		var at: int = first.get(key, -1)
		if at < 0:
			at = keep.size()
			first[key] = at
			keep.append(i)
		place[i] = at
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	for kind in used:
		var per := 4 if kind == Mesh.ARRAY_TANGENT else 1
		var source = arrays[kind]
		var target = source.duplicate()
		target.resize(keep.size() * per)
		for i in keep.size():
			for j in per:
				target[i * per + j] = source[keep[i] * per + j]
		out[kind] = target
	var indices := PackedInt32Array()
	if arrays[Mesh.ARRAY_INDEX] != null and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0:
		indices = (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).duplicate()
		for i in indices.size():
			indices[i] = place[indices[i]]
	else:
		indices = place
	out[Mesh.ARRAY_INDEX] = indices
	return out
