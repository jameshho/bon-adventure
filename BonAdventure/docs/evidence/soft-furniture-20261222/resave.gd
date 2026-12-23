extends SceneTree
## Loads the five buildings that place the chair and desk and saves them again (22 Dec 2026, README.md
## here). Nothing in them changes; only leftovers naming parts the prefabs no longer have go, which
## otherwise print "was modified from inside an instance, but it has vanished" at every load.
## tools/bake_unit.gd is not used for this: it also brings in newer character models.
##   HOME=<scratch>/home godot --headless --path . --script res://docs/evidence/soft-furniture-20261222/resave.gd
func _initialize() -> void:
	for unit in ["school", "hospital", "furniture", "home", "bank"]:
		var path := "res://scenes/town/%s.scn" % unit
		var top: Node = (load(path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
		var packed := PackedScene.new()
		var error := packed.pack(top)
		if error == OK:
			error = ResourceSaver.save(packed, path)
		print("RESAVE %s: %s" % [unit, error_string(error)])
		top.free()
	quit()
