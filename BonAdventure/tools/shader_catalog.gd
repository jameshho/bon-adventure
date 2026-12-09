extends SceneTree
## Shader catalogue (9 Dec 2026, lag fixes 2: every shader prepared on the loading screen;
## docs/guides/performance/README.md "Every shader prepared while loading"). Loads the whole
## town (every unit, whatever dev_focus.txt says) with its batches and characters, lets it run a
## few seconds, then saves one small stand-in per shader variant drawn anywhere in it
## (unit_warmup.gd variant(): material settings, vertex layout, plain / MultiMesh / MultiMesh
## with instance colours) to data/shader_catalog.res. The loading screen draws the ones the start
## town lacks (unit_warmup.gd warm_catalog()), so a building that arrives later compiles nothing.
## Each stand-in is a copy of the material with its textures swapped for one 1x1 white image
## and a mesh of one triangle in the same vertex layout. ShaderMaterials only when their Shader
## is a file of its own (an embedded copy is another shader at runtime).
## Run again after baking a building or changing materials:
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy --script res://tools/shader_catalog.gd
## (it needs a renderer: not --headless).
const UnitWarmup := preload("res://scripts/world/unit_warmup.gd")
const OUT := "res://data/shader_catalog.res"
const SETTLE_FRAMES := 300

var _white: ImageTexture

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_root().add_child(main)
	await main.town_ready
	for i in SETTLE_FRAMES:
		await process_frame
	var image := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	_white = ImageTexture.create_from_image(image)
	var seen := {}
	var entries: Array = []
	var skipped := {"embedded shader": 0, "layout": 0}
	for node in get_root().find_children("*", "GeometryInstance3D", true, false):
		var found: Array = []
		if node is MultiMeshInstance3D:
			var multimesh: MultiMesh = node.multimesh
			if multimesh == null or multimesh.mesh == null:
				continue
			for s in multimesh.mesh.get_surface_count():
				var material: Material = node.material_override if node.material_override != null else multimesh.mesh.surface_get_material(s)
				found.append([material, 2 if multimesh.use_colors else 1, multimesh.mesh, s])
		elif node is MeshInstance3D and node.mesh != null:
			for s in node.mesh.get_surface_count():
				found.append([node.get_active_material(s), 0, node.mesh, s])
				found.append([node.material_overlay, 0, node.mesh, s])
		for item in found:
			var material: Material = item[0]
			if material == null:
				continue
			var signature := UnitWarmup.variant(material, item[1], item[2], item[3])
			if seen.has(signature):
				continue
			seen[signature] = true
			if not _shared_shader(material):
				skipped["embedded shader"] += 1
				continue
			var mesh := _small_mesh(item[2], item[3])
			if mesh == null:
				skipped.layout += 1
				continue
			var copy := _stand_in(material)
			if UnitWarmup.variant(copy, item[1], mesh, 0) != signature:
				skipped.layout += 1
				continue
			entries.append([copy, item[1], mesh])
	var catalog := Resource.new()
	catalog.set_meta("entries", entries)
	var error := ResourceSaver.save(catalog, OUT, ResourceSaver.FLAG_COMPRESS)
	print("SHADER CATALOG: %d variants, %d saved to %s (error %d), left out %s" % [seen.size(), entries.size(), OUT, error, skipped])
	quit()

## Whether the material's shader (and its next passes') is shared: a built-in material, or a
## ShaderMaterial whose Shader is a file of its own.
func _shared_shader(material: Material) -> bool:
	if material is ShaderMaterial:
		var shader := (material as ShaderMaterial).shader
		if shader == null or shader.resource_path == "" or shader.resource_path.contains("::"):
			return false
	return material.next_pass == null or _shared_shader(material.next_pass)

## A copy of `material` with every texture swapped for the 1x1 white image (next passes too).
func _stand_in(material: Material) -> Material:
	var copy := material.duplicate() as Material
	if copy is ShaderMaterial:
		for property in (copy as ShaderMaterial).shader.get_shader_uniform_list():
			var value: Variant = copy.get_shader_parameter(property.name)
			if value is Texture2D:
				copy.set_shader_parameter(property.name, _white)
	else:
		for property in copy.get_property_list():
			if property.type == TYPE_OBJECT and (property.usage & PROPERTY_USAGE_STORAGE) != 0 \
					and copy.get(property.name) is Texture2D:
				copy.set(property.name, _white)
	if material.next_pass != null:
		copy.next_pass = _stand_in(material.next_pass)
	return copy

## One triangle with the vertex layout of `mesh`'s surface `surface` (a primitive mesh: a new one
## of its class), or null.
func _small_mesh(mesh: Mesh, surface: int) -> Mesh:
	if not mesh is ArrayMesh:
		return ClassDB.instantiate(mesh.get_class()) as Mesh
	var source := mesh as ArrayMesh
	var arrays := source.surface_get_arrays(surface)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if vertices.size() < 3:
		return null
	var corners: Array[int] = [0, 1, 2]
	if arrays[Mesh.ARRAY_INDEX] != null and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() >= 3:
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		corners = [indices[0], indices[1], indices[2]]
	var small: Array = []
	small.resize(Mesh.ARRAY_MAX)
	var count := vertices.size()
	for i in Mesh.ARRAY_MAX:
		var values: Variant = arrays[i]
		if values == null or i == Mesh.ARRAY_INDEX:
			continue
		# Per-vertex arrays may hold several numbers per vertex (tangents 4, bones/weights 4 or 8).
		var per: int = maxi(1, values.size() / count)
		var picked: Variant = values.slice(0, 0)
		for corner in corners:
			picked.append_array(values.slice(corner * per, corner * per + per))
		small[i] = picked
	if arrays[Mesh.ARRAY_INDEX] != null:
		small[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
	var flags := source.surface_get_format(surface) & ~((1 << Mesh.ARRAY_MAX) - 1)
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(source.surface_get_primitive_type(surface), small, [], {}, flags)
	return result
