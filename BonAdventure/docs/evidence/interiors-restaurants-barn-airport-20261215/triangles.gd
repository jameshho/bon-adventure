extends SceneTree
## Triangles, mesh nodes and surfaces (draws) of the five unit scenes and three closed outsides
## touched by the restaurant, barn and airport finish (15 Dec 2026). Headless:
##   godot --headless --path . --script res://docs/evidence/interiors-restaurants-barn-airport-20261215/triangles.gd
## VT_TRIS_DIR=<folder> counts copies of the same files in another folder (e.g. the scenes from
## before the pass, laid out as <folder>/<unit>.scn and <folder>/outside/<unit>.scn).
const FILES := ["restaurants.scn", "outside/restaurants.scn", "burger.scn", "taqueria.scn",
	"outside/taqueria.scn", "barn.scn", "airport.scn", "outside/airport.scn"]

func _initialize() -> void:
	var dir := OS.get_environment("VT_TRIS_DIR")
	if dir == "":
		dir = "res://scenes/town"
	for file in FILES:
		var scene: Node = (load(dir.path_join(file)) as PackedScene).instantiate()
		var tris := 0
		var meshes := 0
		var surfaces := 0
		for node in scene.find_children("*", "MeshInstance3D", true, false):
			var mesh: Mesh = node.mesh
			if mesh == null:
				continue
			meshes += 1
			surfaces += mesh.get_surface_count()
			for s in mesh.get_surface_count():
				var arrays := mesh.surface_get_arrays(s)
				var idx = arrays[Mesh.ARRAY_INDEX]
				tris += (idx.size() if idx != null and idx.size() > 0 else arrays[Mesh.ARRAY_VERTEX].size()) / 3
		print("TRIS %s: %d triangles, %d mesh nodes, %d surfaces, %d nodes" % [file, tris, meshes, surfaces, scene.find_children("*", "", true, false).size()])
		scene.free()
	quit()
