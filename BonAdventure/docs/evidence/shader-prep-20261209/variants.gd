extends SceneTree
## Shader variants of the whole running town (9 Dec 2026): every drawn material and vertex layout
## (unit_warmup.gd signatures) once the full town, its batches and its characters are built.
## Prints only. HOME=<scratch> VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy --script <this>
const UnitWarmup := preload("res://scripts/world/unit_warmup.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_root().add_child(main)
	await main.town_ready
	for i in 240:
		await process_frame
	var seen := {}
	var by_root := {}
	for node in get_root().find_children("*", "GeometryInstance3D", true, false):
		var entries: Array = []
		if node is MultiMeshInstance3D:
			var mm: MultiMesh = node.multimesh
			if mm == null or mm.mesh == null: continue
			for s in mm.mesh.get_surface_count():
				var m: Material = node.material_override if node.material_override != null else mm.mesh.surface_get_material(s)
				entries.append([m, true, mm.mesh, s])
		elif node is MeshInstance3D and node.mesh != null:
			for s in node.mesh.get_surface_count():
				entries.append([node.get_active_material(s), false, node.mesh, s])
				entries.append([node.material_overlay, false, node.mesh, s])
		for e in entries:
			if e[0] == null: continue
			var mesh: Mesh = e[2]
			var layout: String = str(mesh.surface_get_format(e[3])) if mesh is ArrayMesh else mesh.get_class()
			var sig: String = UnitWarmup._signature(e[0]) + "|" + layout + ("|multimesh" if e[1] else "")
			if seen.has(sig): continue
			seen[sig] = true
			var path := str(main.get_path_to(node)).split("/")
			var top := path[0] + "/" + (path[1] if path.size() > 1 else "")
			by_root[top] = by_root.get(top, 0) + 1
	print("VARIANTS total ", seen.size())
	var keys := by_root.keys()
	keys.sort_custom(func(a, b): return by_root[a] > by_root[b])
	for k in keys:
		print("  %4d  %s" % [by_root[k], k])
	var mats := {}
	for sig in seen:
		mats[sig.split("|")[0] + sig.get_slice(" > ", 0).md5_text()] = true
	print("material signatures (no layout) ", mats.size())
	quit()
