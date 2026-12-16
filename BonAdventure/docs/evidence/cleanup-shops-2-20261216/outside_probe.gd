extends SceneTree
## Outside-copy probe (16 Dec 2026, NOTES.md): the vertex colours (used triangles only) of a closed
## building's outside copy inside a town box, and the mesh nodes there.
##   godot --headless --path . --script res://docs/evidence/cleanup-shops-2-20261216/outside_probe.gd -- <unit> x0,y0,z0,x1,y1,z1
const Trim := preload("res://scripts/buildings/exterior_trim.gd")

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		print("usage: -- <unit> x0,y0,z0,x1,y1,z1")
		quit(1)
		return
	var v := args[1].split_floats(",")
	var box := AABB(Vector3(v[0], v[1], v[2]), Vector3(v[3] - v[0], v[4] - v[1], v[5] - v[2]))
	var outside: Node3D = load("res://scenes/town/outside/%s.scn" % args[0]).instantiate()
	var found := {}
	for node in outside.find_children("*", "MeshInstance3D", true, false):
		if not node.mesh is ArrayMesh:
			continue
		var to_town := Trim._to_town(outside, node)
		for s in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(s)
			var colours = arrays[Mesh.ARRAY_COLOR]
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices = arrays[Mesh.ARRAY_INDEX]
			var used := range(vertices.size()) if indices == null or (indices as PackedInt32Array).is_empty() else Array(indices)
			for i in used:
				var p: Vector3 = to_town * vertices[i]
				if box.has_point(p):
					var material = node.mesh.surface_get_material(s)
					var key := "%s s%d %s mat=%s" % [outside.get_path_to(node), s, colours[i].to_html(false) if colours != null else "-", material.resource_name if material else "-"]
					found[key] = found.get(key, AABB(p, Vector3.ZERO)).expand(p)
	for key in found:
		print("  %s %s..%s" % [key, found[key].position, found[key].end])
	outside.free()
	print("PROBE done")
	quit()
