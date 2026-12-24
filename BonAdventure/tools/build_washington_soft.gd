extends SceneTree
## Second half of tools/build_washington_soft.py: packs the sculpted meshes into
## scenes/landmarks/washington_soft.scn (one bronze and one granite mesh, simple box collision).
##   godot --headless --path . --script res://tools/build_washington_soft.gd -- <work folder>
## Origin on the ground under the middle, +X = the way the horse faces: the frame of the town's
## WashingtonStatue node.
const OUT := "res://scenes/landmarks/washington_soft.scn"

func _init() -> void:
	var folder: String = OS.get_cmdline_user_args()[0]
	var top := Node3D.new()
	top.name = "WashingtonSoft"
	_piece(top, folder, "bronze", "Bronze horse and rider", _material(0.45, 0.16))
	_piece(top, folder, "stone", "Granite pedestal", _material(0.88, 0.0))
	var body := StaticBody3D.new()
	body.name = "Body"
	top.add_child(body)
	body.owner = top
	for box in [["Lower step", Vector3(5.2, 0.27, 4.4), 0.135], ["Upper step", Vector3(5.0, 0.22, 3.9), 0.37],
			["Pedestal", Vector3(4.8, 3.22, 3.1), 2.09], ["Figure", Vector3(3.0, 5.0, 1.8), 6.2]]:
		var shape := CollisionShape3D.new()
		shape.name = box[0]
		shape.shape = BoxShape3D.new()
		shape.shape.size = box[1]
		shape.position.y = box[2]
		body.add_child(shape)
		shape.owner = top
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()))
	var packed := PackedScene.new()
	packed.pack(top)
	print("saved ", OUT, " error ", ResourceSaver.save(packed, OUT, ResourceSaver.FLAG_COMPRESS))
	top.free()
	quit()


func _material(rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = rough
	m.metallic = metal
	m.metallic_specular = 0.3
	return m


func _piece(top: Node3D, folder: String, file: String, title: String, mat: Material) -> void:
	var v := FileAccess.get_file_as_bytes("%s/%s.v" % [folder, file]).to_float32_array()
	var n := FileAccess.get_file_as_bytes("%s/%s.n" % [folder, file]).to_float32_array()
	var c := FileAccess.get_file_as_bytes("%s/%s.c" % [folder, file]).to_float32_array()
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colours := PackedColorArray()
	for i in range(0, v.size(), 3):
		points.append(Vector3(v[i], v[i + 1], v[i + 2]))
		normals.append(Vector3(n[i], n[i + 1], n[i + 2]).normalized())
		colours.append(Color(c[i], c[i + 1], c[i + 2]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_INDEX] = FileAccess.get_file_as_bytes("%s/%s.i" % [folder, file]).to_int32_array()
	var mesh := ImporterMesh.new()
	mesh.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, mat, title)
	if file == "bronze":      # the pedestal is light, and its thin mouldings crack in coarser versions
		mesh.generate_lods(25.0, 60.0, [])
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = mesh.get_mesh()
	node.set_meta("tris", arrays[Mesh.ARRAY_INDEX].size() / 3)
	print(title, " triangles ", arrays[Mesh.ARRAY_INDEX].size() / 3, " vertices ", points.size(), " LODs ", mesh.get_surface_lod_count(0))
	top.add_child(node)
	node.owner = top
