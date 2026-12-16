extends SceneTree
## Headless survey (16 Dec 2026, NOTES.md): for each unit, the teal (3a8f9e) shell triangles and the
## window components under its parts, in the loaded town and in its closed outside copy (TEAL lines
## also list the bakery's 779fa2). outside_only: the outside copies alone, without loading the town.
##   VT_FOCUS=<units> godot --headless --path . --script res://docs/evidence/cleanup-shops-2-20261216/survey.gd -- <units>
const Trim := preload("res://scripts/buildings/exterior_trim.gd")
const TEAL := Color("3a8f9e")
## The glazing colours looked for: teal, and the bakery's 779fa2 (teal after palette_snap).
const GLAZING := [Color("3a8f9e"), Color("779fa2")]

func _initialize(): run.call_deferred()

## The vertices a triangle uses (Trim.edit_shell "remove" drops triangles but leaves their vertices).
func used(arrays: Array) -> Array:
	var indices = arrays[Mesh.ARRAY_INDEX]
	if indices == null or (indices as PackedInt32Array).is_empty():
		return range((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	var seen := {}
	for i in indices:
		seen[i] = true
	return seen.keys()


func teal_boxes(top: Node, root: Node) -> Array:
	var out := []
	for node in root.find_children("*", "MeshInstance3D", true, false):
		if not node.mesh is ArrayMesh:
			continue
		var to_town := Trim._to_town(top, node)
		for s in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(s)
			var colours = arrays[Mesh.ARRAY_COLOR]
			if colours == null:
				continue
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var box := AABB()
			var n := 0
			for i in used(arrays):
				if GLAZING.any(func(c): return Trim._same(colours[i], c)):
					var p: Vector3 = to_town * vertices[i]
					box = AABB(p, Vector3.ZERO) if n == 0 else box.expand(p)
					n += 1
			if n:
				out.append("%s [%s] %d verts box %s..%s" % [top.get_path_to(node), node.get_meta("baked_merge", ""), n, box.position, box.end])
	return out

func windows(top: Node, root: Node) -> Array:
	var out := []
	for node in root.find_children("*", "Node3D", true, false):
		var script = node.get_script()
		if script and String(script.resource_path).ends_with("glass_window.gd"):
			out.append("%s at %s %.2fx%.2f see_through=%s tint=%s" % [top.get_path_to(node), Trim._to_town(top, node).origin, node.width, node.height, node.get("see_through"), node.get("tint")])
	return out

## Every node with text (Label3D) within r of (x, z), and the shell colours inside a town box.
func labels_near(town: Node3D, x: float, z: float, r: float) -> void:
	for node in town.find_children("*", "Label3D", true, false):
		var p := Trim._to_town(town, node).origin
		if Vector2(p.x - x, p.z - z).length() < r:
			print("  LABEL %s '%s' at %s" % [town.get_path_to(node), node.text, p])

func nodes_near(town: Node3D, at: Vector3, r: float) -> void:
	for node in town.find_children("*", "Node3D", true, false):
		var p := Trim._to_town(town, node).origin
		if p.distance_to(at) < r:
			var metas := {}
			for key in node.get_meta_list():
				metas[key] = str(node.get_meta(key)).left(60)
			print("  NODE %s (%s) at %s %s" % [town.get_path_to(node), node.get_class(), p, metas])

func colours_in(town: Node3D, box: AABB) -> void:
	var found := {}
	for node in town.find_children("*", "MeshInstance3D", true, false):
		if not node.mesh is ArrayMesh:
			continue
		var to_town := Trim._to_town(town, node)
		for s in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(s)
			var colours = arrays[Mesh.ARRAY_COLOR]
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for i in used(arrays):
				var p: Vector3 = to_town * vertices[i]
				if box.has_point(p):
					var key := "%s %s" % [town.get_path_to(node), colours[i].to_html(false) if colours != null else "-"]
					var b: AABB = found.get(key, AABB(p, Vector3.ZERO))
					found[key] = b.expand(p)
	for key in found:
		print("  COLOUR %s %s..%s" % [key, found[key].position, found[key].end])

func run() -> void:
	var units := []
	var probes := []
	var outside_only := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("labels=") or arg.begins_with("nodes=") or arg.begins_with("colours="):
			probes.append(arg)
		elif arg == "outside_only":
			outside_only = true
		else:
			units.append(arg)
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/buildings.json"))["units"]
	if outside_only:
		for unit in units:
			print("=== OUTSIDE ", unit)
			var outside: Node = load("res://scenes/town/outside/%s.scn" % unit).instantiate()
			for line in teal_boxes(outside, outside):
				print("  OUT TEAL ", line)
			for line in windows(outside, outside):
				print("  OUT WIN ", line)
			outside.free()
		print("SURVEY done")
		quit()
		return
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 5:
		await process_frame
	var town: Node3D = game.apartment
	for unit in units:
		print("=== UNIT ", unit)
		for part in info[unit]["parts"]:
			var node := town.get_node_or_null(part)
			if node == null:
				print("  missing ", part)
				continue
			for line in teal_boxes(town, node):
				print("  TEAL ", line)
			for line in windows(town, node):
				print("  WIN ", line)
		var path := "res://scenes/town/outside/%s.scn" % unit
		if ResourceLoader.exists(path):
			var outside: Node = load(path).instantiate()
			for line in teal_boxes(outside, outside):
				print("  OUT TEAL ", line)
			for line in windows(outside, outside):
				print("  OUT WIN ", line)
			outside.free()
		else:
			print("  no outside scene")
	for probe in probes:
		var v: PackedFloat64Array = probe.split("=")[1].replace(":", ",").split_floats(",")
		print("=== ", probe)
		if probe.begins_with("labels="):
			labels_near(town, v[0], v[1], v[2])
		elif probe.begins_with("nodes="):
			nodes_near(town, Vector3(v[0], v[1], v[2]), v[3])
		else:
			var a := Vector3(v[0], v[1], v[2])
			colours_in(town, AABB(a, Vector3(v[3], v[4], v[5]) - a))
	print("SURVEY done")
	quit(0)
