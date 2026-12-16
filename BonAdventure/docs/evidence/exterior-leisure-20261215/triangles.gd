extends SceneTree
## Triangles and mesh nodes of the leisure-group unit scenes and closed outsides (exterior pass,
## 15 Dec 2026). Headless:  godot --headless --path . --script res://docs/evidence/exterior-leisure-20261215/triangles.gd
const FILES := ["res://scenes/town/restaurants.scn", "res://scenes/town/outside/restaurants.scn",
	"res://scenes/town/burger.scn", "res://scenes/town/mystery.scn", "res://scenes/town/outside/mystery.scn",
	"res://scenes/town/home.scn", "res://scenes/town/playground.scn"]

func _initialize() -> void:
	for path in FILES:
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
		for node in scene.find_children("*", "MultiMeshInstance3D", true, false):
			if node.multimesh and node.multimesh.mesh:
				meshes += 1
		print("TRIS %s: %d triangles, %d mesh nodes, %d nodes" % [path.get_file() if not path.contains("outside") else "outside/" + path.get_file(), tris, meshes, scene.find_children("*", "", true, false).size()])
		scene.free()
	quit()
