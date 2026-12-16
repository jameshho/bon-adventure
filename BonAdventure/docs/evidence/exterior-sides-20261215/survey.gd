extends SceneTree
## Wall survey for the sides pass (15 Dec 2026, NOTES.md here): for each unit and each side of its
## footprint, where rays from outside meet the wall (the face coordinate along the wall at two
## heights), the wall's top, and the unit's merged shell meshes. Headless:
##   HOME=<scratch>/home VT_FOCUS=<units> VT_SPAWN=none godot --headless --path . \
##     --script res://docs/evidence/exterior-sides-20261215/survey.gd -- unit[,unit]
const Capture := preload("res://docs/evidence/exterior-sides-20261215/capture.gd")
const ModularTown := preload("res://scripts/world/modular_town.gd")

func _initialize(): run.call_deferred()

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	for i in 6:
		await physics_frame
	var town: Node3D = game.apartment
	var space := town.get_world_3d().direct_space_state
	for unit in OS.get_cmdline_user_args()[0].split(","):
		var u: Array = Capture.UNITS[unit]
		for side in [["x", u[0], -1, u[1], u[3]], ["x", u[2], 1, u[1], u[3]], ["z", u[1], -1, u[0], u[2]], ["z", u[3], 1, u[0], u[2]]]:
			var rows := {}
			for y in [0.3, 1.5, 3.4]:
				var line := []
				var a: float = side[3] + 0.4
				while a < side[4]:
					var hit := cast(space, town, side, a, y, 4.0)
					line.append("%.1f:%s" % [a, "-" if hit.is_empty() else "%.2f" % hit.at])
					a += 1.6
				rows[y] = line
			var mid: float = (side[3] + side[4]) * 0.5 + 0.7
			var top := 0.0
			var y := 1.0
			while y < 30.0:
				if not cast(space, town, side, mid, y, 1.5).is_empty():
					top = y
				y += 0.1
			print("WALL %s %s%s%.2f top %.1f" % [unit, "+" if side[2] > 0 else "-", side[0], side[1], top])
			for k in rows:
				print("  y%.1f %s" % [k, " ".join(PackedStringArray(rows[k]))])
		for path in ModularTown.registry()[unit].parts:
			var part := town.get_node_or_null(NodePath(path))
			if part == null:
				continue
			for node in part.find_children("*", "MeshInstance3D", true, false):
				if node.get_meta("baked_merge", "") != "shell" or node.mesh == null:
					continue
				var box: AABB = town.global_transform.affine_inverse() * node.global_transform * node.get_aabb()
				var tris := 0
				for s in node.mesh.get_surface_count():
					tris += node.mesh.surface_get_array_index_len(s) / 3
				print("SHELL %s %s tris %d colour %s box %.1f,%.1f,%.1f .. %.1f,%.1f,%.1f" % [unit, town.get_path_to(node), tris,
					node.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_COLOR != 0, box.position.x, box.position.y, box.position.z, box.end.x, box.end.y, box.end.z])
	quit(0)

func cast(space: PhysicsDirectSpaceState3D, town: Node3D, side: Array, a: float, y: float, reach: float) -> Dictionary:
	var out := Vector3(side[2], 0, 0) if side[0] == "x" else Vector3(0, 0, side[2])
	var on := Vector3(side[1], y, a) if side[0] == "x" else Vector3(a, y, side[1])
	var query := PhysicsRayQueryParameters3D.create(town.to_global(on + out * reach), town.to_global(on - out * reach))
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return {}
	var p: Vector3 = town.to_local(hit.position)
	return {"at": p.x if side[0] == "x" else p.z}
