extends SceneTree
## The leafy squares on the car parks (scripts/buildings/leafy_squares.gd) in the full town: every lot has its tree,
## islands and benches; benches seat you facing the right way; nothing solid stands in the drive, the parking places
## or the way to a door; a walker gets across to each door and to each bench.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . --script res://docs/evidence/leafy-squares-20261224/verify.gd
## With `-- <base.scn from before>` it also compares every word of the base world: only bay lines and bollards may go.
const LOTS: Dictionary = preload("res://scripts/buildings/leafy_squares.gd").LOTS
## Where a lot's cars drive and stand, [u0, v0, u1, v1], and the walks to doors, [u, v] by [u, v].
const DRIVES := {"Sports": [[-9, -1, 1.9, 11.4], [1.9, -1, 9, 4.6]], "Restaurant": [[-16, -1, 10.6, 11.2]], "Restaurant east": [[-10, -1, 16.2, 11.2]],
	"Police": [[-11, -1, 6.4, 9.0]], "Furniture": [[-11, 0, 3.4, 11.4]]}
const WALKS := {"Restaurant": [[9, 6], [11.6, 9.4], [16, 9.6], [16, 12.4]], "Restaurant east": [[0, 4], [8, 9], [8, 12.4]], "Police": [[0, -1], [3.5, 5], [5, 10.6]],
	"East delivery": [[11, -1], [11, 10.5]], "Airport": [[0, -1], [-1, 5], [3, 7], [3, 13]]}
var failures := 0
var checks := 0
func _initialize(): run.call_deferred()
func check(ok: bool, message: String) -> void:
	checks += 1
	if ok: return
	failures += 1
	print("FAIL: ", message)
func words(top: Node) -> Dictionary:
	var found := {}
	for node in top.find_children("*", "", true, false):
		if node.has_meta("word_key"): found[str(top.get_path_to(node)) + " " + str(node.get_meta("word_key"))] = str((node as Node3D).transform.origin.snapped(Vector3.ONE * 0.01)) if node is Node3D else ""
	return found
func run():
	for path in OS.get_cmdline_user_args():
		var old_scene: Node = load(path).instantiate()
		var new_scene: Node = load("res://scenes/town/base.scn").instantiate()
		var old := words(old_scene)
		var now := words(new_scene)
		var gone := {}
		for key in old:
			if now.has(key): check(now[key] == old[key], "moved: " + key)
			else: gone[key] = true
		for key in gone: check(key.contains("Parking bay") or key.contains("Bollard"), "word gone: " + key)
		var added := {}
		for key in now:
			if not old.has(key): added[key.get_slice(" ", key.get_slice_count(" ") - 1)] = added.get(key.get_slice(" ", key.get_slice_count(" ") - 1), 0) + 1
		print("WORDS: %d before, %d now, gone %d, added %s" % [old.size(), now.size(), gone.size(), added])
		old_scene.free()
		new_scene.free()
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 20: await physics_frame
	var town: Node3D = game.apartment
	var holder := town.get_node("OutdoorDressing")
	var seating = game.seating
	var space := town.get_world_3d().direct_space_state
	for title in LOTS:
		var l: Dictionary = LOTS[title]
		var spot := func(u: float, v: float, y := 0.0) -> Vector3: return Vector3(l.at.x + l.u.x * u + l.v.x * v, y, l.at.y + l.u.y * u + l.v.y * v)
		var tree: Node3D = holder.get_node("Square tree " + title)
		check(tree.position.distance_to(spot.call(l.tree[3], l.tree[4], tree.position.y)) < 0.01, "tree in its planter: " + title)
		var solid: StaticBody3D = holder.get_node("Leafy square solids " + title)
		check(solid.get_child_count() == l.islands.size() + 1, "a solid for each island: " + title)
		var own: Array = [solid]
		for bench in l.benches:
			var at: Vector3 = town.to_global(spot.call(bench[0], bench[1], 0.7))
			var way := (Basis(town.global_basis) * Vector3(l.u.x * bench[2] + l.v.x * bench[3], 0, l.u.y * bench[2] + l.v.y * bench[3])).normalized()
			var seats: Array = seating.seats.filter(func(s): return s.point.distance_to(at) < 0.4)
			check(seats.size() == 1, "one seat on the bench %s of %s (%d)" % [bench, title, seats.size()])
			if seats.size() == 1:
				check(seats[0].forward.dot(way) > 0.99, "sits the right way: %s %s" % [title, bench])
				check(absf(seats[0].point.y - at.y) < 0.12, "seat height: %s" % title)
				own.append(seats[0].node)
				# Room to stand in front of the bench.
				check(clear(space, at + way * 0.75 + Vector3.UP * 0.35, 0.3, 1.2), "room before the bench: %s %s" % [title, bench])
		# Drive and parking places: none of the square's solids reaches into them.
		var depth: float = l.paved[0][3]
		for r in DRIVES.get(title, [[-11, -1, 3.3, depth]]):
			var area := AABB(spot.call(r[0], r[1]), Vector3.ZERO).expand(spot.call(r[2], r[3], 3.0))
			for body in own:
				for shape in body.find_children("*", "CollisionShape3D", true, false):
					var box: AABB = town.global_transform.affine_inverse() * shape.global_transform * shape.shape.get_debug_mesh().get_aabb()
					check(not area.intersects(box), "solid in the drive: %s %s" % [title, box])
			var trunk: Vector3 = tree.position
			check(not area.grow(0.3).has_point(Vector3(trunk.x, 1, trunk.z)), "tree in the drive: " + title)
		# A walker's body from the street to the door walk.
		var walk: Array = WALKS.get(title, [[0, -1], [0, depth + 1.0]])
		for i in walk.size() - 1:
			var a := Vector2(walk[i][0], walk[i][1])
			var b := Vector2(walk[i + 1][0], walk[i + 1][1])
			for k in int(a.distance_to(b) / 0.3) + 1:
				var p := a.move_toward(b, k * 0.3)
				check(clear(space, town.to_global(spot.call(p.x, p.y, 1.1)), 0.3, 1.5), "way to the door blocked: %s at %s" % [title, p])
	print("LEAFY SQUARES: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
func clear(space: PhysicsDirectSpaceState3D, at: Vector3, radius: float, height: float) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = CapsuleShape3D.new()
	query.shape.radius = radius
	query.shape.height = height
	query.transform.origin = at
	for hit in space.intersect_shape(query):
		if hit.collider.name != "Player" and not hit.collider is CharacterBody3D:
			print("  touches ", hit.collider.get_parent().name, "/", hit.collider.name)
			return false
	return true
