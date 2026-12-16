extends SceneTree
## Prints the hospital's far stand-in (docs/evidence/hospital-far-20261216/NOTES.md): its town box,
## and per 2 m cell row the block heights, to compare with the building's footprint.
##   godot --headless --path . --script res://docs/evidence/hospital-far-20261216/inspect.gd [-- scene=res://scenes/town/outside/hospital.scn]
func _initialize():
	var path := "res://scenes/town/hospital.scn"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("scene="):
			path = arg.substr(6)
	var unit: Node3D = load(path).instantiate()
	root.add_child(unit)
	for far: MeshInstance3D in unit.find_children("Far stand-in", "MeshInstance3D", true, false):
		var to_unit := unit.global_transform.affine_inverse() * far.global_transform
		print("STANDIN %s parent %s" % [far.get_path(), far.get_parent().name])
		print("STANDIN box (unit space) %s" % [to_unit * far.get_aabb()])
		print("STANDIN parent xf %s" % [unit.global_transform.affine_inverse() * (far.get_parent() as Node3D).global_transform])
		var arrays := far.mesh.surface_get_arrays(0)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		print("STANDIN %d quads" % (v.size() / 4))
		var walls := {}
		for i in range(0, v.size(), 4):
			if absf(n[i].x) > 0.5:
				var key := "%s x %.0f %s" % ["+x" if n[i].x > 0 else "-x", (to_unit * v[i]).x, c[i].to_html(false)]
				walls[key] = walls.get(key, 0) + 1
		for key in walls:
			print("STANDIN wall %s: %d" % [key, walls[key]])
		for i in range(0, v.size(), 4):
			if n[i].y > 0.5 and OS.get_cmdline_user_args().has("roofs"):
				var p0 := to_unit * v[i]
				var p2 := to_unit * v[i + 2]
				print("STANDIN roof x %.1f..%.1f z %.1f..%.1f y %.1f colour %s" % [minf(p0.x, p2.x), maxf(p0.x, p2.x), minf(p0.z, p2.z), maxf(p0.z, p2.z), p0.y, c[i].to_html(false)])
	for shell: MeshInstance3D in unit.find_children("Baked shell*", "MeshInstance3D", true, false):
		print("SHELL %s box %s" % [shell.get_path(), unit.global_transform.affine_inverse() * shell.global_transform * shell.get_aabb()])
	quit(0)
