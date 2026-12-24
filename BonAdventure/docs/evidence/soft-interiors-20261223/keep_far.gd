extends SceneTree
## Gives the clothing store and the home the distance models ("Far stand-in") they had before this work:
## tools/shell_bake.gd averages the ceiling's and the floor's colours into their roofs and walls.
## Run after tools/bake_unit.gd -- clothing home, with the folder that holds the earlier scenes:
##   HOME=<scratch>/home godot --headless --path . --script res://docs/evidence/soft-interiors-20261223/keep_far.gd -- <folder> [files]
func _initialize() -> void:
	var from: String = OS.get_cmdline_user_args()[0]
	var files := OS.get_cmdline_user_args().slice(1)
	for file: String in files if not files.is_empty() else PackedStringArray(["clothing.scn", "outside/clothing.scn", "home.scn"]):
		var old: Node = (load(from + "/" + file) as PackedScene).instantiate()
		var path := "res://scenes/town/" + file
		var top: Node = (load(path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
		var count := top.find_children("*", "", true, false).size()
		var was := old.find_children("Far stand-in", "MeshInstance3D", true, false)
		var now := top.find_children("Far stand-in", "MeshInstance3D", true, false)
		assert(was.size() == 1 and now.size() == 1)
		now[0].mesh = was[0].mesh.duplicate()
		now[0].transform = was[0].transform
		var packed := PackedScene.new()
		var error := packed.pack(top)
		if error == OK:
			error = ResourceSaver.save(packed, path)
		print("KEEP FAR %s: %s, %d nodes" % [file, error_string(error), count])
		old.free()
		top.free()
	quit()
