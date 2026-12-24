extends SceneTree
## Before/after of the five saved scenes: word objects (key, place, turn), pick shapes, colliders, seats, doors,
## lights and scripted nodes all still there and unmoved; new colliders are listed.
##   godot --headless --path . --script res://docs/evidence/homes-looks-20261223/verify.gd -- <folder with the old scenes>
const FILES := ["home.scn", "school.scn", "chapel.scn", "mystery.scn", "barn.scn", "outside/school.scn", "outside/chapel.scn", "outside/mystery.scn"]
func _initialize():
	var bad := 0
	for file: String in FILES:
		var a := grab(OS.get_cmdline_user_args()[0] + "/" + file)
		var b := grab("res://scenes/town/" + file)
		var total := 0
		for kind: String in a:
			var gone := []
			for item in a[kind]:
				total += 1
				if b[kind].has(item) and b[kind][item] >= a[kind][item]: continue
				gone.append(item)
			var fresh: Array = b[kind].keys().filter(func(k): return b[kind][k] > a[kind].get(k, 0))
			for item in gone: print("FAIL %s %s gone or changed: %s" % [file, kind, item])
			bad += gone.size()
			if not fresh.is_empty(): print("  %s new %s: %d %s" % [file, kind, fresh.size(), str(fresh.slice(0, 40)) if kind != "collider" else ""])
			if kind == "collider":
				for item in fresh: print("    ", item)
		print("%s: %d things compared" % [file, total])
	print("HOMES VERIFY: %d failures" % bad)
	quit(1 if bad else 0)
func grab(path: String) -> Dictionary:
	var top: Node = (load(path) as PackedScene).instantiate()
	var out := {"word": {}, "collider": {}, "seat": {}, "door": {}, "light": {}, "script": {}, "label": {}}
	for node in top.find_children("*", "", true, false):
		if not node is Node3D: continue
		var pose := Transform3D.IDENTITY
		var up: Node = node
		while up != top:
			if up is Node3D: pose = up.transform * pose
			up = up.get_parent()
		var at := "%s %s" % [pose.origin.snapped(Vector3.ONE * .002) + Vector3.ZERO, pose.basis.x.snapped(Vector3.ONE * .01) + Vector3.ZERO]
		var kinds := {}
		if node.has_meta("word_key"): kinds["word"] = "%s %s %s" % [top.get_path_to(node) if not str(node.name).begins_with("@") else "", node.get_meta("word_key"), at]
		if node is CollisionShape3D:
			var s: Shape3D = node.shape
			var size := str(s.size.snapped(Vector3.ONE * .002)) if s is BoxShape3D else ("%.3f %.3f" % [s.radius, s.height] if s is CylinderShape3D or s is CapsuleShape3D else ("%.3f" % s.radius if s is SphereShape3D else "%s %d" % [s.get_class() if s else "", s.get_faces().size() if s is ConcavePolygonShape3D else (s.points.size() if s is ConvexPolygonShape3D else 0)]))
			kinds["collider"] = "%s %s %s %s" % [node.get_parent().get_class(), at, size, node.disabled]
		if node.has_meta("sit_enabled"): kinds["seat"] = "%s %s %s %s" % [at, node.get_meta("sit_enabled"), node.get_meta("sit_position", ""), node.get_meta("sit_forward", "")]
		if node.has_meta("door_state") or String(node.name).to_lower().contains("door"): kinds["door"] = "%s %s" % [str(node.name) if not str(node.name).begins_with("@") else "", at]
		if node is Light3D: kinds["light"] = at
		if node.get_script() != null: kinds["script"] = "%s %s" % [node.get_script().resource_path, at]
		if node is Label3D: kinds["label"] = "%s %s" % [node.text, at]
		for kind in kinds:
			if node is MeshInstance3D and kind == "door": continue
			out[kind][kinds[kind]] = out[kind].get(kinds[kind], 0) + 1
	top.free()
	return out
