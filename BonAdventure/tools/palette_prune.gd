extends SceneTree
## Lists the palette files (materials/palette/) that no scene, prefab, mesh or script uses any more, which
## is what a bake leaves behind when a building drops a look; `--delete` removes them:
##   godot --headless --path . --script res://tools/palette_prune.gd -- [--delete]
## Run it when no one has a bake waiting to be copied in: a scene baked elsewhere may use a file listed here.
const PALETTE := "res://materials/palette/"
var used := {}

func _initialize() -> void:
	for top in ["res://scenes", "res://materials", "res://shaders", "res://scripts", "res://tools", "res://docs"]:
		walk(top)
	var unused := Array(DirAccess.get_files_at(PALETTE)).filter(func(file): return file.get_extension() == "tres" and not used.has(file))
	var size := 0
	for file in unused:
		size += FileAccess.get_size(PALETTE + file)
		if OS.get_cmdline_user_args().has("--delete"):
			DirAccess.remove_absolute(PALETTE + file)
		else:
			print("  ", file)
	print("PALETTE: %d of %d files used, %d unused (%d bytes)%s" % [used.size(), used.size() + unused.size(), unused.size(), size,
			" deleted" if OS.get_cmdline_user_args().has("--delete") else ""])
	quit()

func walk(folder: String) -> void:
	for name in DirAccess.get_directories_at(folder):
		if not name.begins_with("."):
			walk(folder.path_join(name))
	for file in DirAccess.get_files_at(folder):
		var path := folder.path_join(file)
		if file.get_extension() in ["scn", "tscn", "res", "tres"]:
			for entry in ResourceLoader.get_dependencies(path):
				if entry.contains(PALETTE):
					used[entry.get_file()] = true
		elif file.get_extension() in ["gd", "json"]:
			for part in FileAccess.get_file_as_string(path).split("materials/palette/").slice(1):
				used[part.get_slice("\"", 0)] = true
