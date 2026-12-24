extends SceneTree
## Before/after of saved unit scenes: word objects, pick shapes, colliders, seats, lettering, markers,
## characters and scripted nodes keep their place, key and size (automatic @names are not compared).
##   godot --headless --path . --script res://docs/evidence/civic-fronts-20261224/verify.gd -- <folder of old scenes> <unit> ...
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var bad := 0
	for unit in args.slice(1):
		var a := grab("%s/%s.scn" % [args[0], unit])
		var b := grab("res://scenes/town/%s.scn" % unit)
		var lost := 0
		for k in a:
			if int(b.get(k, 0)) != a[k]:
				print("FAIL %s: %s was %d now %d" % [unit, k, a[k], b.get(k, 0)])
				lost += 1
		for k in b:
			if not a.has(k):
				print("new %s: %s" % [unit, k])
				lost += 1
		print("FRONTS VERIFY %s: %d things, %d differences" % [unit, a.size(), lost])
		bad += lost
	quit(1 if bad else 0)

func grab(file: String) -> Dictionary:
	var root: Node = load(file).instantiate()
	var out := {}
	for c: Node3D in root.find_children("*", "Node3D", true, false):
		var what := ""
		if c is CollisionShape3D:
			what = "shape %s %s" % [c.shape.get_class(), size_of(c.shape)]
		elif c is Label3D:
			what = "label " + c.text
		elif c.has_meta("word_key") or c.has_meta("sit_enabled"):
			what = "word %s %s %s" % ["(unnamed)" if str(c.name).begins_with("@") else str(c.name), c.get_meta("word_key", ""), c.get_meta("sit_position", "")]
		elif c is Marker3D or c.get_script() != null:
			what = "node %s" % c.name
		else:
			continue
		var t := Transform3D.IDENTITY
		var q: Node = c
		while q != root:
			t = q.transform * t
			q = q.get_parent()
		var key := "%s at %s turn %s" % [what, t.origin.snapped(Vector3.ONE * .002), t.basis.x.snapped(Vector3.ONE * .01)]
		out[key] = out.get(key, 0) + 1
	root.free()
	return out

func size_of(shape: Shape3D) -> String:
	if shape is ConvexPolygonShape3D:
		return "%d points" % shape.points.size()
	return "%s %s %s" % [shape.get("size"), shape.get("radius"), shape.get("height")]
