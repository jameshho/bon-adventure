extends SceneTree
## Why the home unit's meshes stay separate draws (5 Dec 2026): after nearby loading settles at
## the street spot, every visible, unbatched MeshInstance3D in the "home" unit gets the first
## reason render_culling._collect()/_batch_unit() left it alone, and the "singleton" ones (passed
## every check but had no twin in their cell) are counted by material, so we can see what a
## per-material mesh merge would save. Prints "REASON" lines.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 godot --audio-driver Dummy --path . --resolution 1560x720 --script res://docs/evidence/street-draws-20261205/reasons.gd
const ModularTown := preload("res://scripts/world/modular_town.gd")

func _initialize(): run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func reason(node: MeshInstance3D, culling, doors: Dictionary, town: Node) -> String:
	var walk: Node = node
	while walk != null and walk != town:
		if culling._dynamic(walk, doors):
			if doors.has(walk): return "door leaf"
			if walk.is_processing() or walk.is_physics_processing(): return "processing ancestor (%s)" % walk.get_script().resource_path.get_file() if walk.get_script() else "processing ancestor"
			if culling._skipped_scene(walk): return "character/animal/vehicle scene"
			if walk.has_meta("keep_own_draw"): return "keep_own_draw"
			if walk.has_meta("swivel"): return "swivel"
			return "dynamic (%s)" % walk.get_class()
		walk = walk.get_parent()
	if node.has_meta("leaf_merge"): return "merged leaf mesh"
	if node.material_overlay != null: return "material_overlay"
	if node.transparency != 0.0: return "transparency"
	if node.skin != null: return "skin"
	for i in node.get_surface_override_material_count():
		if node.get_surface_override_material(i) != null: return "surface override material"
	var lights: Array = culling._lights_touching(node.global_transform * node.get_aabb())
	if lights.size() > culling._max_lights: return "more than %d lights" % culling._max_lights
	return "singleton (no twin in cell)"

func run():
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(120)
	var nearby: Node = game.get_node_or_null("NearbyUnits")
	if nearby != null:
		var ends := Time.get_ticks_msec() + 60000
		while not nearby.settled() and Time.get_ticks_msec() < ends:
			await process_frame
	await frames(30)
	var town: Node3D = game.apartment
	var culling = game.render_culling
	var units := ModularTown.registry()
	for key in ["home", "restaurants"]:
		var tally := {}
		var surfaces := {}
		var materials := {}   # singleton material -> [nodes, surfaces]
		var mesh_kinds := {}
		var total := 0
		for path in units.get(key, {}).get("parts", []):
			var part := town.get_node_or_null(NodePath(path))
			if part == null: continue
			for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
				if not node.is_visible_in_tree() or node.has_meta("render_batched") or node.mesh == null:
					continue
				var why := reason(node, culling, game.doors, town)
				var s := node.mesh.get_surface_count()
				tally[why] = tally.get(why, 0) + 1
				surfaces[why] = surfaces.get(why, 0) + s
				total += s
				if why.begins_with("singleton"):
					for i in s:
						var m: Material = node.material_override if node.material_override != null else node.mesh.surface_get_material(i)
						var name_ := "%s#%d" % [m.resource_path.get_file() if m and m.resource_path != "" else (m.get_class() if m else "none"), m.get_instance_id() if m else 0]
						var row: Array = materials.get_or_add(name_, [0, 0])
						row[0] += 1
					mesh_kinds[node.mesh.get_class()] = mesh_kinds.get(node.mesh.get_class(), 0) + 1
		print("REASON %s: %d surfaces in unbatched visible meshes" % [key, total])
		var whys := tally.keys()
		whys.sort_custom(func(a, b): return surfaces[a] > surfaces[b])
		for why in whys:
			print("REASON %s | %-50s %5d nodes %5d surfaces" % [key, why, tally[why], surfaces[why]])
		print("REASON %s | singleton mesh classes %s" % [key, mesh_kinds])
		print("REASON %s | singleton surfaces use %d distinct materials" % [key, materials.size()])
		var names := materials.keys()
		names.sort_custom(func(a, b): return materials[a][0] > materials[b][0])
		for n in names.slice(0, 15):
			print("REASON %s |   %-50s %4d surfaces" % [key, n, materials[n][0]])
	print("REASON done")
	quit()
