extends SceneTree
## Second half of the elegant Washington statue: packs the triangles sculpted by
## tools/build_washington_elegant.py into scenes/landmarks/washington_elegant.scn.
## One mesh, two surfaces (painted bronze, painted granite), no textures, no lights.
##   godot --headless --path . --script res://tools/build_washington_elegant.gd -- <folder the .py wrote to>
const SCENE := "res://scenes/landmarks/washington_elegant.scn"
## Solid parts, in statue space: [name, centre, size]. The lowest step fills the old 5.2 m square.
const SOLID := [["Lower step", Vector3(0, .11, 0), Vector3(5.2, .25, 5.2)], ["Upper step", Vector3(0, .34, 0), Vector3(4.88, .22, 3.72)],
	["Pedestal", Vector3(0, 2.0, 0), Vector3(4.6, 3.5, 2.7)], ["Horse and rider", Vector3(0, 6.2, 0), Vector3(3.6, 4.9, 1.5)]]

func _initialize() -> void:
	var folder: String = OS.get_cmdline_user_args()[0]
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("washington.json")))
	var mesh := ArrayMesh.new()
	for part in ["bronze", "stone"]:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = _vectors(folder, part + ".p")
		arrays[Mesh.ARRAY_NORMAL] = _vectors(folder, part + ".n")
		var colors := PackedColorArray()
		for c in _vectors(folder, part + ".c"):
			colors.append(Color(c.x, c.y, c.z))
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = FileAccess.get_file_as_bytes(folder.path_join(part + ".t")).to_int32_array()
		assert(arrays[Mesh.ARRAY_INDEX].size() == int(info[part][1]) * 3)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		var paint := StandardMaterial3D.new()
		paint.resource_name = "Washington " + part
		paint.vertex_color_use_as_albedo = true
		paint.vertex_color_is_srgb = true
		paint.metallic = 0.0
		paint.roughness = .55 if part == "bronze" else .9
		paint.metallic_specular = .22 if part == "bronze" else .2
		mesh.surface_set_name(mesh.get_surface_count() - 1, part)
		mesh.surface_set_material(mesh.get_surface_count() - 1, paint)
	var root := Node3D.new()
	root.name = "WashingtonElegant"
	var figure := MeshInstance3D.new()
	figure.name = "Statue"
	figure.mesh = mesh
	root.add_child(figure)
	var body := StaticBody3D.new()
	body.name = "Body"
	root.add_child(body)
	for s in SOLID:
		var shape := CollisionShape3D.new()
		shape.name = s[0]
		shape.position = s[1]
		var box := BoxShape3D.new()
		box.size = s[2]
		shape.shape = box
		body.add_child(shape)
	for n in root.find_children("*", "", true, false):
		n.owner = root
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SCENE.get_base_dir()))
	var scene := PackedScene.new()
	var result := scene.pack(root)
	if result == OK:
		result = ResourceSaver.save(scene, SCENE, ResourceSaver.FLAG_COMPRESS)
	print("WASHINGTON ELEGANT: bronze %d + stone %d triangles, %d surfaces, box %s, save %s" % [info.bronze[1], info.stone[1], mesh.get_surface_count(), mesh.get_aabb(), error_string(result)])
	root.free()
	quit(result)

func _vectors(folder: String, file: String) -> PackedVector3Array:
	var f := FileAccess.get_file_as_bytes(folder.path_join(file)).to_float32_array()
	var out := PackedVector3Array()
	out.resize(f.size() / 3)
	for i in out.size():
		out[i] = Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2])
	return out
