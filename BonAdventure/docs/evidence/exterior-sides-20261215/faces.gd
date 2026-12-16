extends SceneTree
## Outward faces of each wall in a unit scene (sides pass, 15 Dec 2026): for every side of the
## unit's footprint, the planes holding the most outward-facing triangle area within 0.6 of the
## footprint edge, with their height range and colours. Headless, reads only:
##   godot --headless --path . --script res://docs/evidence/exterior-sides-20261215/faces.gd -- unit[,unit]
const Capture := preload("res://docs/evidence/exterior-sides-20261215/capture.gd")

func _initialize() -> void:
	for unit in OS.get_cmdline_user_args()[0].split(","):
		var u: Array = Capture.UNITS[unit]
		var root: Node3D = (load("res://scenes/town/%s.scn" % unit) as PackedScene).instantiate()
		var sides := [["x", u[0], -1.0], ["x", u[2], 1.0], ["z", u[1], -1.0], ["z", u[3], 1.0]]
		var found := [{}, {}, {}, {}]
		for node in root.find_children("*", "MeshInstance3D", true, false):
			if node.mesh == null or not node.visible or not node.mesh is ArrayMesh:
				continue
			var xf := _to_root(root, node)
			for s in node.mesh.get_surface_count():
				var a: Array = node.mesh.surface_get_arrays(s)
				var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var idx = a[Mesh.ARRAY_INDEX]
				var cols = a[Mesh.ARRAY_COLOR]
				if idx == null:
					continue
				for t in range(0, idx.size() - 2, 3):
					var p0: Vector3 = xf * v[idx[t]]
					var p1: Vector3 = xf * v[idx[t + 1]]
					var p2: Vector3 = xf * v[idx[t + 2]]
					var cross := (p1 - p0).cross(p2 - p0)
					var area := cross.length() * 0.5
					if area < 0.01:
						continue
					for i in 4:
						var side: Array = sides[i]
						var at: float = p0.x if side[0] == "x" else p0.z
						var flat: bool = absf((p1.x if side[0] == "x" else p1.z) - at) < 0.005 and absf((p2.x if side[0] == "x" else p2.z) - at) < 0.005
						if not flat or absf(at - side[1]) > 0.6 or u[0] - 1.0 > p0.x or p0.x > u[2] + 1.0 or u[1] - 1.0 > p0.z or p0.z > u[3] + 1.0:
							continue
						var key := "%.2f" % at
						if not found[i].has(key):
							found[i][key] = {"area": 0.0, "low": INF, "high": -INF, "colours": {}}
						var e: Dictionary = found[i][key]
						e.area += area
						e.low = minf(e.low, minf(p0.y, minf(p1.y, p2.y)))
						e.high = maxf(e.high, maxf(p0.y, maxf(p1.y, p2.y)))
						if cols != null:
							var c := (cols[idx[t]] as Color).to_html(false)
							e.colours[c] = e.colours.get(c, 0.0) + area
		for i in 4:
			var keys: Array = found[i].keys()
			keys.sort_custom(func(a, b): return found[i][a].area > found[i][b].area)
			print("FACE %s %s%s edge %.2f" % [unit, "+" if sides[i][2] > 0 else "-", sides[i][0], sides[i][1]])
			for key in keys.slice(0, 7):
				var e: Dictionary = found[i][key]
				var names: Array = e.colours.keys()
				names.sort_custom(func(a, b): return e.colours[a] > e.colours[b])
				print("   at %s area %.1f y %.2f..%.2f %s" % [key, e.area, e.low, e.high, " ".join(PackedStringArray(names.slice(0, 4)))])
		root.free()
	quit()

func _to_root(root: Node3D, node: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = node
	while n != root:
		xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf
