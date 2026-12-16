extends SceneTree
## Prints the rail targets' nodes (class, metas, children, bodies) in the baked town.
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("bake_world_only", true)
	root.add_child(game)
	game.set_process(false)
	while game.apartment == null or not game.apartment.has_meta("translated_signs"):
		await process_frame
	var town: Node3D = game.apartment
	print("TOWN ", town.global_transform)
	var patterns := ["Queue post*", "Queue rope*", "Therapy*", "Shelter*", "Bus stop", "Slide", "Pool ladder", "Bike rack*", "DeckRamp*", "HBridge"]
	if OS.get_environment("VT_PATTERNS") != "":
		patterns = Array(OS.get_environment("VT_PATTERNS").split(","))
	for pat in patterns:
		for n in town.find_children(pat, "Node3D", true, false):
			var info := []
			for c in n.get_children():
				info.append("%s:%s" % [c.get_class(), c.name])
			print("NODE ", town.get_path_to(n), " ", n.get_class(), " at ", (n as Node3D).global_position.snappedf(.01), " basis.x ", (n as Node3D).global_basis.x.snappedf(.01), " metas ", n.get_meta_list(), " word ", n.get_meta("word_key", ""), " kids ", info, " aabb ", _aabb(n))
			if OS.get_environment("VT_DEEP") != "":
				for m in n.find_children("*", "MeshInstance3D", true, false):
					print("  MESH ", n.get_path_to(m), " aabb ", _aabb(m), " bodies ", m.find_children("*", "CollisionObject3D", true, false).size())
	quit(0)

## World AABB of the node's own mesh, if it still has one.
func _aabb(n: Node) -> String:
	var mesh := n as MeshInstance3D
	if mesh == null:
		for c in n.get_children():
			if c is MeshInstance3D:
				mesh = c
	if mesh == null or mesh.mesh == null:
		return "-"
	var box: AABB = mesh.global_transform * mesh.mesh.get_aabb()
	return "%s..%s" % [box.position.snappedf(.01), box.end.snappedf(.01)]
