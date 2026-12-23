extends SceneTree
## Compares every stored property, group, meta and connection of the five buildings in two folders, which
## tools/compare_scenes.gd does only in part (no shapes, layers, visibility or order):
##   ST_A=<folder before> ST_B=<folder after> godot --headless --path . --script res://docs/evidence/soft-furniture-20261222/compare_all.gd
var seen := {}
func v(x, d := 0) -> String:
	if x is Node: return "node:" + str(x.name)
	if x is Resource:
		if x.resource_path != "" and not x.resource_path.contains("::"): return x.resource_path
		if seen.has(x): return seen[x]
		seen[x] = "cycle"
		var out: String = x.get_class()
		for p in x.get_property_list():
			if p.usage & PROPERTY_USAGE_STORAGE and not p.name in ["resource_path", "resource_scene_unique_id", "resource_name"]: out += "|" + p.name + "=" + v(x.get(p.name), d + 1)
		seen[x] = out.md5_text()
		return seen[x]
	if x is Array: return str(x.map(func(i): return v(i, d)))
	if x is Dictionary:
		var s := ""
		for k in x: s += str(k) + ":" + v(x[k], d) + ","
		return s
	return var_to_str(x)
func dump(path: String) -> Dictionary:
	seen = {}
	var top: Node = (load(path) as PackedScene).instantiate()
	var out := {}
	for n in [top] + top.find_children("*", "", true, false):
		var e := {"class": n.get_class(), "index": n.get_index() if n != top else 0, "groups": str(n.get_groups()), "from": n.scene_file_path if n != top else "", "owner": str(top.get_path_to(n.owner)) if n.owner else "-"}
		for p in n.get_property_list():
			if p.usage & PROPERTY_USAGE_STORAGE and p.name != "scene_file_path": e["." + p.name] = v(n.get(p.name))
		for m in n.get_meta_list(): e["meta " + m] = v(n.get_meta(m))
		for sig in n.get_signal_list():
			for c in n.get_signal_connection_list(sig.name): e["conn %s %s" % [sig.name, c.callable]] = c.flags
		out[str(top.get_path_to(n))] = e
	top.free()
	return out
func _initialize():
	for u in ["school", "hospital", "furniture", "home", "bank"]:
		var a := dump(OS.get_environment("ST_A") + "/%s.scn" % u)
		var b := dump(OS.get_environment("ST_B") + "/%s.scn" % u)
		var diffs := []
		var facts := 0
		for k in a:
			if not b.has(k): diffs.append("gone " + k); continue
			for f in a[k]:
				facts += 1
				if not b[k].has(f) or b[k][f] != a[k][f]: diffs.append("%s %s: %s -> %s" % [k, f, str(a[k][f]).left(70), str(b[k].get(f)).left(70)])
			for f in b[k]: if not a[k].has(f): diffs.append("new %s %s" % [k, f])
		for k in b: if not a.has(k): diffs.append("new " + k)
		print("DEEP %s: %d nodes vs %d, %d facts, %d differences" % [u, a.size(), b.size(), facts, diffs.size()])
		for l in diffs.slice(0, 8): print("   ~ ", l)
	quit()
