extends SceneTree
## Lists the pieces inside each unit's merged "Baked shell" meshes (tools/shell_bake.gd): one line
## per run of 12 triangles of one vertex colour (a Main box), in town coordinates:
## PIECE <unit> <mesh path> <colour> <min> <max>. Exterior audit, 15 Dec 2026 (NOTES.md here).
## godot --headless --path . --script res://docs/evidence/exterior-civic-20261215/shell_pieces.gd -- police,bank
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for unit in args[0].split(","):
		for path in ["res://scenes/town/%s.scn" % unit, "res://scenes/town/outside/%s.scn" % unit]:
			if not ResourceLoader.exists(path):
				continue
			var root: Node3D = (load(path) as PackedScene).instantiate()
			for node in root.find_children("*", "MeshInstance3D", true, false):
				if node.get_meta("baked_merge", "") != "shell" or node.mesh == null:
					continue
				var xf := _to_root(root, node)
				for s in node.mesh.get_surface_count():
					var a: Array = node.mesh.surface_get_arrays(s)
					var cols = a[Mesh.ARRAY_COLOR]
					var idx = a[Mesh.ARRAY_INDEX]
					if cols == null or idx == null:
						print("NOCOL\t%s\t%s\t%d" % [unit, root.get_path_to(node), s])
						continue
					var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
					var total: int = idx.size() / 3
					var t := 0
					while t < total:
						var c: Color = cols[idx[t * 3]]
						var run := t
						while run < total and (cols[idx[run * 3]] as Color).is_equal_approx(c):
							run += 1
						for start in range(t, run, 12):
							var box := AABB(xf * v[idx[start * 3]], Vector3.ZERO)
							for k in range(start * 3, mini(start + 12, run) * 3):
								box = box.expand(xf * v[idx[k]])
							print("PIECE\t%s%s\t%s\t%d\t%s\t%.2f,%.2f,%.2f\t%.2f,%.2f,%.2f\t%d" % [unit, "@out" if path.contains("/outside/") else "", root.get_path_to(node), s, c.to_html(false), box.position.x, box.position.y, box.position.z, box.end.x, box.end.y, box.end.z, mini(start + 12, run) - start])
						t = run
			root.free()
	quit()

func _to_root(root: Node3D, node: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = node
	while n != root:
		xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf
