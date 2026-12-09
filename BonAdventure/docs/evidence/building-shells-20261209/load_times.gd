extends SceneTree
## Scene load time of every building unit (9 Dec 2026, docs/evidence/building-shells-20261209):
## load() with the cache ignored, then instantiate(), three times each; prints the best of each and
## the scene's mesh and node counts as "LOAD" lines. Writes nothing.
## godot --headless --path . --script res://docs/evidence/building-shells-20261209/load_times.gd
const ModularTown := preload("res://scripts/world/modular_town.gd")

func _initialize() -> void:
	var total_load := 0.0
	var total_make := 0.0
	var keys: Array = ModularTown.registry().keys()
	keys.sort()
	for key in keys:
		var path: String = ModularTown.FOLDER + key + "." + ModularTown.EXTENSION
		var best_load := INF
		var best_make := INF
		var nodes := 0
		var meshes := 0
		for i in 3:
			var start := Time.get_ticks_usec()
			var scene: PackedScene = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
			var loaded := Time.get_ticks_usec()
			var made := scene.instantiate()
			var done := Time.get_ticks_usec()
			best_load = minf(best_load, (loaded - start) / 1000.0)
			best_make = minf(best_make, (done - loaded) / 1000.0)
			nodes = made.find_children("*", "", true, false).size()
			meshes = made.find_children("*", "MeshInstance3D", true, false).size()
			made.free()
		total_load += best_load
		total_make += best_make
		print("LOAD %s: load %.0f ms, instance %.0f ms, %d nodes, %d meshes, %.0f KB" % [key, best_load, best_make, nodes, meshes, FileAccess.get_file_as_bytes(path).size() / 1024.0])
	print("LOAD total: load %.0f ms, instance %.0f ms" % [total_load, total_make])
	quit()
