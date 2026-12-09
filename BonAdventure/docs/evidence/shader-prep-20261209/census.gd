extends SceneTree
## Material census of the town scenes (9 Dec 2026): materials, shader signatures and which
## settings make them differ. Prints only; writes nothing.
const UnitWarmup := preload("res://scripts/world/unit_warmup.gd")

func _init() -> void:
	var all_sigs := {}
	var per_unit := {}
	var classes := {}
	var mats := {}
	var diffs := {}
	var dir := DirAccess.open("res://scenes/town")
	for file in dir.get_files():
		if not file.ends_with(".scn"):
			continue
		var root: Node = (load("res://scenes/town/" + file) as PackedScene).instantiate()
		var sigs := {}
		var nodes := root.find_children("*", "GeometryInstance3D", true, false)
		for node in nodes:
			var list: Array = []
			if node.material_override != null:
				list.append(node.material_override)
			if node is MeshInstance3D and node.mesh != null:
				for s in node.mesh.get_surface_count():
					var m: Material = node.get_surface_override_material(s)
					if m == null: m = node.mesh.surface_get_material(s)
					if m != null: list.append(m)
			elif node is MultiMeshInstance3D and node.multimesh != null and node.multimesh.mesh != null:
				for s in node.multimesh.mesh.get_surface_count():
					var m2: Material = node.multimesh.mesh.surface_get_material(s)
					if m2 != null: list.append(m2)
			if node.material_overlay != null:
				list.append(node.material_overlay)
			for m in list:
				var sig: String = UnitWarmup._signature(m)
				sigs[sig] = true
				all_sigs[sig] = all_sigs.get(sig, 0) + 1
				mats[m.get_instance_id()] = true
				classes[m.get_class()] = classes.get(m.get_class(), 0) + 1
		per_unit[file] = [nodes.size(), sigs.size()]
		root.free()
	for k in per_unit:
		print("%-18s nodes %6d  signatures %4d" % [k, per_unit[k][0], per_unit[k][1]])
	print("distinct materials ", mats.size(), "  distinct signatures ", all_sigs.size())
	print("uses by class ", classes)
	# Which settings vary among StandardMaterial3D signatures.
	var names: PackedStringArray = UnitWarmup._shaping.get("StandardMaterial3D", PackedStringArray())
	var values := {}
	for sig in all_sigs:
		var parts: PackedStringArray = sig.split(" > ")[0].split("|")
		if parts[0] != "StandardMaterial3D": continue
		for i in names.size():
			if not values.has(names[i]): values[names[i]] = {}
			values[names[i]][parts[i + 1]] = values[names[i]].get(parts[i + 1], 0) + 1
	for n in values:
		if values[n].size() > 1:
			print("varies: ", n, " ", values[n])
	var top: Array = all_sigs.keys()
	top.sort_custom(func(a, b): return all_sigs[a] > all_sigs[b])
	for sig in top.slice(0, 5):
		print(all_sigs[sig], " uses")
	for sig in all_sigs:
		if not sig.begins_with("StandardMaterial3D"):
			print("other: ", sig.left(120), "  x", all_sigs[sig])
	quit()
