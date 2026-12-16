extends SceneTree
## Lists every visible mesh of a unit scene (and its closed-door outside copy) in town
## coordinates, one tab-separated line each: MESH <unit> <path> <min> <max> <colour> <triangles>,
## then TOTAL lines (triangles, meshes). For the exterior audit of 15 Dec 2026
## (docs/evidence/exterior-civic-20261215/NOTES.md).
## godot --headless --path . --script res://docs/evidence/exterior-civic-20261215/audit.gd -- hospital,police
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var units: Array = Array(args[0].split(",")) if not args.is_empty() else ["hospital", "police", "bank", "warehouse", "airport"]
	var list := args.size() > 1 and args[1] == "list"
	for unit in units:
		for path in ([OS.get_environment("VT_AUDIT_DIR") + "/%s.scn" % unit] if OS.get_environment("VT_AUDIT_DIR") != "" else ["res://scenes/town/%s.scn" % unit, "res://scenes/town/outside/%s.scn" % unit]):
			if not ResourceLoader.exists(path):
				continue
			var root: Node = (load(path) as PackedScene).instantiate()
			var stats := [0, 0]
			_walk(root, Transform3D.IDENTITY, unit + ("" if path.find("/outside/") < 0 else "@outside"), root, stats, list)
			print("TOTAL\t%s\t%s\t%d tris\t%d meshes" % [unit, path.get_file() if path.find("/outside/") < 0 else "outside/" + path.get_file(), stats[0], stats[1]])
			root.free()
	quit()

func _tris(mesh: Mesh) -> int:
	var n := 0
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		if arrays.is_empty():
			continue
		var idx = arrays[Mesh.ARRAY_INDEX]
		n += (idx.size() if idx != null and idx.size() > 0 else (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return n

func _colour(mi: MeshInstance3D) -> String:
	var m: Material = mi.material_override
	if m == null and mi.mesh.get_surface_count() > 0:
		m = mi.get_surface_override_material(0)
		if m == null:
			m = mi.mesh.surface_get_material(0)
	if m is BaseMaterial3D:
		return (m as BaseMaterial3D).albedo_color.to_html(false)
	return "-"

func _walk(node: Node, xf: Transform3D, unit: String, root: Node, stats: Array, list: bool) -> void:
	if node is Node3D:
		if not (node as Node3D).visible:
			return
		if node != root:
			xf = xf * (node as Node3D).transform
	if node is Label3D and list:
		var o := xf.origin
		print("LABEL\t%s\t%s\t%.2f,%.2f,%.2f\t%s\t%.4f" % [unit, str(root.get_path_to(node)), o.x, o.y, o.z, (node as Label3D).text.replace("\n", " "), (node as Label3D).pixel_size])
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var mi := node as MeshInstance3D
		var t := _tris(mi.mesh)
		stats[0] += t
		stats[1] += 1
		if list:
			var box := xf * mi.mesh.get_aabb()
			var lo := box.position
			var hi := box.end
			print("MESH\t%s\t%s\t%.2f,%.2f,%.2f\t%.2f,%.2f,%.2f\t%s\t%d" % [unit, str(root.get_path_to(node)), lo.x, lo.y, lo.z, hi.x, hi.y, hi.z, _colour(mi), t])
	elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm := (node as MultiMeshInstance3D).multimesh
		if mm.mesh != null:
			var t := _tris(mm.mesh) * mm.instance_count
			stats[0] += t
			stats[1] += 1
			if list:
				print("MMESH\t%s\t%s\t%d" % [unit, str(root.get_path_to(node)), t])
	for child in node.get_children():
		_walk(child, xf, unit, root, stats, list)
