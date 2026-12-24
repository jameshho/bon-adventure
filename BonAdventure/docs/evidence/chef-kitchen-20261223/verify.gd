extends SceneTree
## Before/after of the saved scene: every word object, its pick shapes and every old collider unmoved.
##   godot --headless --path . --script res://docs/evidence/chef-kitchen-20261223/verify.gd -- <old restaurants.scn> res://scenes/town/restaurants.scn
func _initialize():
	var a = grab(OS.get_cmdline_user_args()[0]); var b = grab(OS.get_cmdline_user_args()[1]); var bad := 0
	for k in a:
		if not b.has(k): print("FAIL missing ", k); bad += 1
		elif a[k] != b[k]: print("FAIL changed ", k, a[k], b[k]); bad += 1
	for k in b: if not a.has(k): print("new ", k, " ", b[k])
	print("KITCHEN VERIFY: %d checks; %d failures" % [a.size(), bad]); quit(1 if bad else 0)
func grab(f):
	var n = load(f).instantiate(); var out := {}
	for c in n.find_children("*","Node3D",true,false):
		if not (c is CollisionShape3D or c.has_meta("word_key") or c.has_meta("sit_enabled")): continue
		var t := Transform3D.IDENTITY; var q = c
		while q != n: t = q.transform * t; q = q.get_parent()
		out[str(n.get_path_to(c))] = [str(t.origin.snapped(Vector3.ONE*.001)), str(c.get_meta("word_key","")), str(c.get_meta("sit_position","")), str(c.shape.get("size"))+str(c.shape.get("radius")) if c is CollisionShape3D else ""]
	n.free(); return out
