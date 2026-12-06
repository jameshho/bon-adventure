extends SceneTree
## How many of a unit's drawn materials are copies (5 Dec 2026): every visible surface of the
## "home" and "restaurants" units (unbatched meshes, merged pieces and Unit_<key> batches) by
## material instance, and by a value signature of its properties (identical settings = one).
## Prints "MATERIALS" lines.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 godot --audio-driver Dummy --path . --resolution 1560x720 --script res://docs/evidence/street-draws-20261205/materials.gd
const ModularTown := preload("res://scripts/world/modular_town.gd")

func _initialize(): run.call_deferred()

func signature(m: Material, skip_colour := false) -> String:
	if m == null: return "null"
	if not m is BaseMaterial3D: return "other:%d" % m.get_instance_id()
	var parts: Array = []
	for p in m.get_property_list():
		if p.usage & PROPERTY_USAGE_STORAGE == 0: continue
		var n: String = p.name
		if n in ["resource_name", "resource_path", "resource_local_to_scene", "script", "resource_scene_unique_id"]: continue
		if skip_colour and n == "albedo_color": continue
		var v = m.get(n)
		if v is Resource: v = (v as Resource).resource_path if (v as Resource).resource_path != "" else "res#%d" % v.get_instance_id()
		parts.append("%s=%s" % [n, v])
	return "|".join(parts)

func run():
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 120: await process_frame
	var nearby: Node = game.get_node_or_null("NearbyUnits")
	if nearby != null:
		var ends := Time.get_ticks_msec() + 60000
		while not nearby.settled() and Time.get_ticks_msec() < ends:
			await process_frame
	var town: Node3D = game.apartment
	var units := ModularTown.registry()
	var all_inst := {}
	var all_sig := {}
	for key in ["home", "restaurants"]:
		var nodes: Array = []
		for path in units.get(key, {}).get("parts", []):
			var part := town.get_node_or_null(NodePath(path))
			if part != null: nodes.append_array(part.find_children("*", "GeometryInstance3D", true, false))
		var batches := town.get_node_or_null("StaticRenderBatches/Unit_" + key)
		if batches != null: nodes.append_array(batches.get_children())
		var inst := {}
		var sig := {}
		var colourless := {}
		var textured := 0
		var surfaces := 0
		for node in nodes:
			if not node.is_visible_in_tree(): continue
			var mesh: Mesh = null
			if node is MeshInstance3D: mesh = node.mesh
			elif node is MultiMeshInstance3D and node.multimesh: mesh = node.multimesh.mesh
			if mesh == null: continue
			for s in mesh.get_surface_count():
				var m: Material = node.material_override if node.material_override else mesh.surface_get_material(s)
				surfaces += 1
				inst[m] = true
				var g := signature(m)
				sig[g] = true
				colourless[signature(m, true)] = colourless.get(signature(m, true), 0) + 1
				if m is BaseMaterial3D and m.albedo_texture != null: textured += 1
				all_inst[m] = true
				all_sig[g] = true
		print("MATERIALS %s: %d drawn surfaces, %d material instances, %d distinct by value, %d without the albedo colour, %d textured surfaces" % [key, surfaces, inst.size(), sig.size(), colourless.size(), textured])
		var ks := colourless.keys()
		ks.sort_custom(func(a, b): return colourless[a] > colourless[b])
		for k in ks.slice(0, 6):
			var short: Array = []
			for kv in k.split("|"):
				if kv.begins_with("roughness=") or kv.begins_with("metallic=") or kv.begins_with("albedo_texture=") or kv.begins_with("emission_enabled=") or kv.begins_with("shading_mode=") or kv.begins_with("vertex_color_use_as_albedo=") or kv.begins_with("cull_mode=") or kv.begins_with("specular="):
					short.append(kv)
			print("MATERIALS %s |   %4d surfaces: %s" % [key, colourless[k], " ".join(short)])
	print("MATERIALS both: %d instances, %d distinct by value" % [all_inst.size(), all_sig.size()])
	quit()
