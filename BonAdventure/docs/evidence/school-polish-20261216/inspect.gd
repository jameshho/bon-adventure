extends SceneTree
## Static count of what the school's 16 Dec additions draw (school.gd steps library_turn,
## family_board_glass, bus_stop_seat): loads a saved school scene (no town) and lists each added
## piece with a mesh of its own (one draw per surface when in view), and totals by baked_merge.
## godot --headless --path . --script res://docs/evidence/school-polish-20261216/inspect.gd -- [scene]
const NAMES := ["Library carpet", "Library carpet border", "Classroom glass 2 glass", "Mullion", "Window sill",
	"Window head", "Window jamb", "Doorway trim", "Bench seat", "Bench back", "Bench leg", "Shelter back glass",
	"Shelter side glass", "Shelter back rail", "Shelter fascia", "Timetable", "Timetable header", "Floor cushion", "Reading bench"]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var paths: Array = args if not args.is_empty() else ["res://scenes/town/school.scn", "res://scenes/town/outside/school.scn"]
	for path in paths:
		var scene: Node = (load(path) as PackedScene).instantiate()
		var tally := {}
		var own := {}
		for node in scene.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.mesh == null or mi.mesh.get_surface_count() == 0:
				continue
			var kind := String(mi.get_meta("baked_merge", "none"))
			var tris := 0
			for s in mi.mesh.get_surface_count():
				var n: int = mi.mesh.surface_get_array_index_len(s) if mi.mesh is ArrayMesh else 0
				if n <= 0:
					n = mi.mesh.get_faces().size() if s == 0 else 0
				tris += n / 3
			var t: Array = tally.get(kind, [0, 0, 0])
			t[0] += 1
			t[1] += mi.mesh.get_surface_count()
			t[2] += tris
			tally[kind] = t
			# Which added piece does this mesh belong to (itself or an ancestor)?
			var at: Node = mi
			while at != null and at != scene:
				var base := String(at.name).rstrip("0123456789").strip_edges()
				if base in NAMES:
					var key := base
					var o: Array = own.get(key, [0, 0, 0, []])
					o[0] += 1
					o[1] += mi.mesh.get_surface_count()
					o[2] += tris
					o[3].append("%s(%s)" % [mi.mesh.get_class(), mi.material_override.get_class() if mi.material_override else "-"])
					own[key] = o
					break
				at = at.get_parent()
		print("INSPECT ", path)
		for kind in tally:
			print("  baked_merge=%s: %d meshes, %d surfaces, %d triangles" % [kind, tally[kind][0], tally[kind][1], tally[kind][2]])
		for key in NAMES:
			var nodes := scene.find_children(key + "*", "Node3D", true, false).filter(func(n): return String(n.name).rstrip("0123456789").strip_edges() == key and not String(n.get_parent().name).begins_with(key))
			if nodes.is_empty() and not own.has(key):
				continue
			var o: Array = own.get(key, [0, 0, 0, []])
			print("  %s: %d nodes, %d own meshes, %d surfaces, %d tris %s" % [key, nodes.size(), o[0], o[1], o[2], o[3]])
		scene.free()
	quit(0)
