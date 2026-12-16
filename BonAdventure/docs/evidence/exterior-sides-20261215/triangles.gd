extends SceneTree
## Triangles and mesh nodes of unit scenes and their closed outsides (sides pass, 15 Dec 2026).
##   godot --headless --path . --script res://docs/evidence/exterior-sides-20261215/triangles.gd -- unit[,unit]
func _initialize() -> void:
	for unit in OS.get_cmdline_user_args()[0].split(","):
		for path in ["res://scenes/town/%s.scn" % unit, "res://scenes/town/outside/%s.scn" % unit]:
			if not ResourceLoader.exists(path):
				continue
			var scene: Node = (load(path) as PackedScene).instantiate()
			var tris := 0
			var meshes := 0
			for node in scene.find_children("*", "MeshInstance3D", true, false):
				var mesh: Mesh = node.mesh
				if mesh == null:
					continue
				meshes += 1
				for s in mesh.get_surface_count():
					var arrays := mesh.surface_get_arrays(s)
					var idx = arrays[Mesh.ARRAY_INDEX]
					tris += (idx.size() if idx != null and idx.size() > 0 else arrays[Mesh.ARRAY_VERTEX].size()) / 3
			print("TRIS %s%s: %d triangles, %d mesh nodes, %d nodes" % ["outside/" if path.contains("/outside/") else "", unit, tris, meshes, scene.find_children("*", "", true, false).size()])
			scene.free()
	quit()
