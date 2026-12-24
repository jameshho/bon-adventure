extends SceneTree
## Before/after of the four places to eat: every word object, seat, area and collider unmoved, the
## same words, and no word object left without anything to see.
##   godot --headless --path . --script res://docs/evidence/eat-20261223/verify.gd -- <folder with the old scenes>
const UNITS := ["restaurants", "burger", "taqueria", "bakery"]
func _initialize():
	var bad := 0; var checks := 0
	for unit in UNITS:
		var a := grab(OS.get_cmdline_user_args()[0].path_join(unit + ".scn")); var b := grab("res://scenes/town/%s.scn" % unit)
		for k in a:
			checks += 1
			if not b.has(k): print("FAIL missing ", unit, " ", k); bad += 1
			elif a[k] != b[k]: print("FAIL changed ", unit, " ", k, " ", a[k], " -> ", b[k]); bad += 1
		for k in b:
			if not a.has(k): print("new ", unit, " ", k, " ", b[k])
	print("EAT VERIFY: %d checks; %d failures" % [checks, bad]); quit(1 if bad else 0)
func grab(f) -> Dictionary:
	var n = load(f).instantiate(); var out := {}
	for c in n.find_children("*", "Node3D", true, false):
		if not (c is CollisionShape3D or c is Area3D or c.has_meta("word_key") or c.has_meta("sit_enabled")): continue
		var t := Transform3D.IDENTITY; var q = c
		while q != n: t = q.transform * t; q = q.get_parent()
		var metas := {}
		for m in c.get_meta_list(): metas[m] = str(c.get_meta(m))
		var seen := ""
		if c.has_meta("word_key"): seen = str(c.find_children("*", "MeshInstance3D", true, false).any(func(v): return v.mesh != null))
		var box := ""
		if c is CollisionShape3D and c.shape != null: box = str(c.shape.get("size")) + str(c.shape.get("radius")) + str(c.shape.get("height"))
		out[str(n.get_path_to(c))] = [str(t.origin.snapped(Vector3.ONE * .001)), str(t.basis.get_euler().snapped(Vector3.ONE * .001)), metas, seen, box]
	n.free(); return out
