extends SceneTree
## Height of what is drawn right under every pot, flower clump and boat, against its own foot (README.md here).
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . --script res://docs/evidence/outdoors-20261223/ground.gd
var town: Node3D
var solids := []
func _initialize(): run.call_deferred()
func under(at: Vector3, up: float, down: float) -> Array:
	var best := [-INF, "nothing"]
	var g := town.to_global(at + Vector3.UP * up)
	var h := town.to_global(at - Vector3.UP * down)
	for e in solids:
		var b: AABB = e[1]
		if g.x < b.position.x or g.x > b.end.x or g.z < b.position.z or g.z > b.end.z or b.position.y > g.y or b.end.y < h.y: continue
		var inv: Transform3D = e[2]
		var hit: Dictionary = e[0].intersect_segment(inv * g, inv * h)
		if hit.is_empty(): continue
		var y: float = town.to_local(inv.affine_inverse() * (hit.position as Vector3)).y
		if y > best[0]: best = [y, e[3]]
	return best
func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	while game.get("indoor_visibility") == null: await process_frame
	for i in 200: await process_frame
	town = game.apartment
	var holder: Node3D = town.get_node("SeasideOutdoors")
	for m in game.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or holder.is_ancestor_of(m) or str(m.name) == "Sailing boats": continue
		var t: TriangleMesh = m.mesh.generate_triangle_mesh()
		if t: solids.append([t, m.global_transform * m.get_aabb(), m.global_transform.affine_inverse(), str(town.get_path_to(m)) + ("" if m.is_visible_in_tree() else " (hidden)")])
	print("solids ", solids.size())
	var trees := 0
	for n in holder.get_children():
		if str(n.name).begins_with("Lemon tree"):
			trees += 1
			var row := []
			for o in [Vector3.ZERO, Vector3(.29,0,0), Vector3(-.29,0,0), Vector3(0,0,.29), Vector3(0,0,-.29)]:
				var u := under(n.position + o, .5, 2.0)
				row.append("%.3f" % u[0])
				if o == Vector3.ZERO: row.append(u[1])
			print("TREE ", n.name, " (%.1f, %.3f, %.1f) ground " % [n.position.x, n.position.y, n.position.z], row)
		elif str(n.name).begins_with("Wildflowers"):
			var d: PackedFloat32Array = n.instance_buffer
			var lo := INF; var hi := -INF; var names := {}
			for i in d.size() / 12:
				var p: Vector3 = Vector3(d[i*12+3], d[i*12+7], d[i*12+11]) + n.position
				var u := under(p, .45, 2.0)
				var gap: float = p.y - u[0]
				lo = min(lo, gap); hi = max(hi, gap); names[u[1]] = names.get(u[1], 0) + 1; if absf(gap + .005) > .002: print("PATCH odd ", p, " ", u)
			print("PATCH ", n.name, " (%.0f, %.0f) gap %.3f .. %.3f " % [n.position.x, n.position.z, lo, hi], names)
	for b in [Vector3(25,-.32,-26), Vector3(5,-.32,-31), Vector3(-10,-.32,-29)]: print("BOAT ", b, " ", under(b, 1.0, 3.0))
	print("trees ", trees)
	quit()
