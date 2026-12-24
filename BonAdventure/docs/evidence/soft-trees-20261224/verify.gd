extends SceneTree
## Every oak, maple, birch, pine and hedge of the full town: one drawing each with trunk and crown together, not more
## triangles than before, a lighter far version, one solid trunk, and its words where they were.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . --script res://docs/evidence/soft-trees-20261224/verify.gd
## With `-- <file>` it also writes each plant's words, click boxes and solids there, to compare two versions
## (`-- <file> old`: only that, for the version before).
const BEFORE := {"oak": 1488, "maple": 1320, "birch": 1440, "pine": 1056}
var failures := 0
func _initialize(): run.call_deferred()
func check(ok: bool, message: String) -> void:
	if ok: return
	failures += 1
	print("FAIL: ", message)
func run():
	var args := OS.get_cmdline_user_args()
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 3: await physics_frame
	var town: Node3D = game.apartment
	var counts := {}
	var lines := PackedStringArray()
	for node in town.find_children("*", "Node3D", true, false):
		if not "species" in node or not node.species in ["oak", "maple", "birch", "pine", "hedge"]: continue
		var where := str(town.get_path_to(node))
		counts[node.species] = counts.get(node.species, 0) + 1
		var line := "%s %s" % [where, node.get_meta("word_key")]
		for shape in node.find_children("*", "CollisionShape3D", true, false):
			var s = shape.shape
			var at: Vector3 = node.global_transform.affine_inverse() * shape.global_position
			line += " | %s %s %s" % [shape.get_parent().name, s.size.snapped(Vector3.ONE * .1) if s is BoxShape3D else [s.radius, s.height], at.snapped(Vector3.ONE * .1)]
		lines.append(line)
		if args.size() > 1: continue
		var drawn := node.find_children("*", "MeshInstance3D", true, false)
		check(drawn.size() == 1, "one drawing: %s (%d)" % [where, drawn.size()])
		if node.species == "hedge": continue
		var mesh: ArrayMesh = drawn[0].mesh
		var box: AABB = mesh.get_aabb()
		check(box.position.y < 0.0 and box.end.y > 7.0, "trunk and crown in one: " + where)
		check(mesh.surface_get_array_index_len(0) / 3 <= BEFORE[node.species], "not heavier: " + where)
		check(node.find_children("Body", "StaticBody3D", true, false).size() == 1 and node.has_node("Model/Trunk") and node.get_node("Model/Trunk").get_meta("word_key") == "tree", "solid trunk that says tree: " + where)
	if args.size() > 0:
		lines.sort()
		var file := FileAccess.open(args[0], FileAccess.WRITE)
		file.store_string("\n".join(lines) + "\n")
		file.close()
	print("SOFT TREES: ", counts, ", ", failures, " failures")
	quit()
