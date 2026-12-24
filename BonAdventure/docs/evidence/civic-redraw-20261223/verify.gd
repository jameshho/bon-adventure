extends SceneTree
## Before/after of a saved building scene: every node that is a word object, door, seat, body, area, light,
## character or has a script is still there, in the same place, with the same data; every collision shape is unmoved
## and the same size. Meshes and their colours may change; plain mesh holders may go.
##   godot --headless --path . --script res://docs/evidence/civic-redraw-20261223/verify.gd -- <old.scn> <new.scn> [...more pairs]
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var total := 0
	var bad := 0
	for i in range(0, args.size() - 1, 2):
		var a := grab(args[i])
		var b := grab(args[i + 1])
		var fails := 0
		for k in a:
			if not b.has(k):
				print("FAIL missing ", k); fails += 1
			elif a[k] != b[k]:
				print("FAIL changed ", k, " ", a[k], " -> ", b[k]); fails += 1
		for k in b:
			if not a.has(k): print("new ", k)
		print("%s: %d things compared, %d failures" % [args[i + 1].get_file(), a.size(), fails])
		total += a.size(); bad += fails
	print("CIVIC VERIFY: %d checks; %d failures" % [total, bad])
	quit(1 if bad else 0)

func grab(path: String) -> Dictionary:
	var top: Node = load(path).instantiate()
	var out := {}
	var numbers := RegEx.create_from_string("@[0-9]+")
	for c in top.find_children("*", "", true, false):
		if c.has_meta("baked_merge"): continue
		var metas := {}
		for m in c.get_meta_list():
			metas[m] = str(c.get_meta(m))
		var watched: bool = c is CollisionObject3D or c is CollisionShape3D or c is Label3D or c is Marker3D or c.get_script() != null or not metas.is_empty()
		if not watched: continue
		var t := Transform3D.IDENTITY
		var q: Node = c
		while q != null and q != top:
			if q is Node3D: t = q.transform * t
			q = q.get_parent()
		var shape := ""
		if c is CollisionShape3D and c.shape != null:
			shape = c.shape.get_class() + str(c.shape.get("size")) + str(c.shape.get("radius")) + str(c.shape.get("height"))
		var layers := "%d %d" % [c.collision_layer, c.collision_mask] if c is CollisionObject3D else ""
		# Unnamed nodes get new numbers when a scene is saved again: they are matched by place and data instead.
		var key := str(top.get_path_to(c))
		var found := [str(t.origin.snapped(Vector3.ONE * .001)), str(t.basis.get_euler().snapped(Vector3.ONE * .001)), c.get_class(), str(c.get_script().resource_path) if c.get_script() != null else "", metas, shape, layers, c.text if c is Label3D else ""]
		if key.contains("@"):
			key = numbers.sub(key, "@", true) + " " + str(found)
			var n := 1
			while out.has("%s #%d" % [key, n]): n += 1
			key = "%s #%d" % [key, n]
		out[key] = found
	top.free()
	return out
