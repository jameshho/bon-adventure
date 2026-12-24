extends SceneTree
## Every seat of the town before and after the soft furniture (23 Dec 2026): same point, direction,
## label, word and clickable shapes.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 godot --headless --path . --audio-driver Dummy \
##     --script res://docs/evidence/soft-interiors-20261223/verify.gd -- write=<file> | against=<file>
## Chairs the player used to sit on the wrong way round or sideways; they now face away from their back.
const TURNED := ["RelocatedSites/Bank/Chair5", "RelocatedSites/Bank/Chair6", "RelocatedSites/Library/Library chair cushion",
		"RelocatedSites/Library/Library chair cushion3", "Airport/Terminal/Interior/Cafe chair", "Airport/Terminal/Interior/@Node3D@16107",
		"Airport/Terminal/Interior/@Node3D@16133", "Airport/Terminal/Interior/@Node3D@16147"]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 90: await process_frame
	var inverse: Transform3D = game.apartment.global_transform.affine_inverse()
	var now := []
	for seat in game.seating.seats:
		var node: Node3D = seat.node
		if not is_instance_valid(node): continue
		game.seating.refresh(seat)
		var p: Vector3 = inverse * seat.point
		var f: Vector3 = seat.forward
		now.append({"path": str(game.apartment.get_path_to(node)), "word": str(node.get_meta("word_key", "")), "label": str(seat.label),
			"p": [p.x, p.y, p.z], "f": [f.x, f.y, f.z], "shapes": node.find_children("*", "CollisionShape3D", true, false).size()})
	var checks := 0
	var failures := 0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("write="):
			FileAccess.open(arg.substr(6), FileAccess.WRITE).store_string(JSON.stringify(now))
		if arg.begins_with("against="):
			var left := now.duplicate()
			for old in JSON.parse_string(FileAccess.get_file_as_string(arg.substr(8))):
				checks += 1
				var at := Vector3(old.p[0], old.p[1], old.p[2])
				var best = null
				for s in left:
					if s.word == old.word and at.distance_to(Vector3(s.p[0], s.p[1], s.p[2])) < .06: best = s; break
				if best == null:
					failures += 1
					print("FAIL missing or moved: ", old)
					continue
				left.erase(best)
				if old.path in TURNED and old.label == best.label and int(old.shapes) == best.shapes:
					print("TURNED: ", old.path)
					continue
				if Vector3(old.f[0], old.f[1], old.f[2]).dot(Vector3(best.f[0], best.f[1], best.f[2])) < .93 or old.label != best.label or int(old.shapes) != best.shapes:
					failures += 1
					print("FAIL changed: ", old, " -> ", best)
			for s in left:
				failures += 1
				print("FAIL new seat: ", s)
	print("SOFT INTERIORS: %d seats; %d checks; %d failures" % [now.size(), checks, failures])
	quit(1 if failures else 0)
