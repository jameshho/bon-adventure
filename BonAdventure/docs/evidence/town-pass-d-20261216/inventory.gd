extends SceneTree
## Town pass, group d (base unit), 16 Dec 2026: inventory of the outdoor town (no building units
## loaded) for docs/evidence/town-pass-d-20261216/NOTES.md. Lists
## - SEAT: every seat the seating controller found (town point, facing, label);
## - CAND: every node whose name looks like something to sit on, and whether it is a seat;
## - WORD: every word root: key, place, size, whether it has a pick collider, and from how many
##   of 8 directions (eye height 1.6 m, 3.5 m out) the pointer ray lands on it, else what it hits.
## HOME=<scratch>/home-d VT_FOCUS=base VT_SPAWN=none \
##   godot --headless --path . --script res://docs/evidence/town-pass-d-20261216/inventory.gd
const Controller := preload("res://scripts/player/interaction_controller.gd")
const SEATY := ["bench", "chair", "stool", "seat", "sofa", "picnic", "swing", "pouf", "cushion", "stump", "log", "lounger", "saddle"]
const FIGURE_LAYER := 256

var town: Node3D
var game

func _initialize() -> void: run.call_deferred()

func rel(node: Node) -> String:
	return str(town.get_path_to(node))

func tl(p: Vector3) -> Vector3:
	return town.to_local(p).snappedf(0.01)

func bounds(node: Node) -> AABB:
	var box := AABB()
	var first := true
	var list: Array = node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		list.append(node)
	for mesh: MeshInstance3D in list:
		if mesh.mesh == null or not mesh.is_visible_in_tree():
			continue
		var b: AABB = mesh.global_transform * mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
	if not first:
		return box
	# Runtime batching (render_culling.gd) took the meshes: use the colliders instead.
	var bodies: Array = node.find_children("*", "CollisionShape3D", true, false)
	for shape: CollisionShape3D in bodies:
		if shape.shape == null or shape.disabled:
			continue
		var b: AABB = shape.global_transform * shape.shape.get_debug_mesh().get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box

func town_box(b: AABB) -> String:
	var lo := town.to_local(b.position)
	var hi := town.to_local(b.end)
	var a := Vector3(minf(lo.x, hi.x), minf(lo.y, hi.y), minf(lo.z, hi.z)).snappedf(0.01)
	var c := Vector3(maxf(lo.x, hi.x), maxf(lo.y, hi.y), maxf(lo.z, hi.z)).snappedf(0.01)
	return "%s..%s" % [a, c]

func pickers(node: Node) -> int:
	var n := 0
	var list: Array = node.find_children("*", "CollisionObject3D", true, false)
	if node is CollisionObject3D:
		list.append(node)
	for body: CollisionObject3D in list:
		if body.collision_layer & ~FIGURE_LAYER == 0:
			continue
		for shape in body.find_children("*", "CollisionShape3D", false, false):
			if not shape.disabled and shape.shape != null:
				n += 1
	return n

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 8:
		await physics_frame
	town = game.apartment
	game.player.set_physics_process(false)
	game.player.global_position = Vector3(0, 900, 0)
	var space := town.get_world_3d().direct_space_state
	var seat_nodes := {}
	for s in game.seating.seats:
		seat_nodes[s.node] = true
		var fwd: Vector3 = (town.global_basis.inverse() * s.forward).normalized().snappedf(0.01)
		print("SEAT %s | %s | fwd %s | %s | top y %.2f" % [rel(s.node), tl(s.point), fwd, s.label, town.to_local(s.point).y])
	for node in town.find_children("*", "Node3D", true, false):
		var title := str(node.name).to_lower()
		if not SEATY.any(func(w): return w in title):
			continue
		if node.get_parent() != town and SEATY.any(func(w): return w in str(node.get_parent().name).to_lower()):
			continue  # a part of a seaty parent: the parent is listed
		var is_seat := false
		var at: Node = node
		while at != null and at != town:
			if seat_nodes.has(at):
				is_seat = true
				break
			at = at.get_parent()
		if not is_seat:
			for s in seat_nodes:
				if node.is_ancestor_of(s):
					is_seat = true
					break
		var b := bounds(node)
		print("CAND %s | word %s | seat %s | %s | visible %s" % [rel(node), node.get_meta("word_key", ""), is_seat, town_box(b), node.is_visible_in_tree()])
	var dirs: Array[Vector3] = []
	for i in 8:
		dirs.append(Vector3(cos(i * PI / 4), 0, sin(i * PI / 4)))
	for node in town.find_children("*", "Node3D", true, false):
		var key := str(node.get_meta("word_key", ""))
		if key == "":
			continue
		var b := bounds(node)
		var picks := pickers(node)
		var centre := b.get_center()
		var hits := 0
		var blockers := {}
		for d in dirs:
			var eye := centre + d * (3.5 + maxf(b.size.x, b.size.z) * 0.5)
			eye.y = maxf(centre.y, b.position.y + 0.3) + 0.6
			var q := PhysicsRayQueryParameters3D.create(eye, centre)
			q.collision_mask = 0xFFFFFFFF & ~FIGURE_LAYER
			q.collide_with_areas = true
			var hit := space.intersect_ray(q)
			if hit.is_empty():
				blockers["(nothing)"] = blockers.get("(nothing)", 0) + 1
				continue
			var target = Controller.vocabulary_target(hit.collider, town)
			if target == node:
				hits += 1
			else:
				var what := rel(target) if target != null else rel(hit.collider)
				blockers[what] = blockers.get(what, 0) + 1
		print("WORD %s | %s | %s | picks %d | visible %s | rays %d/8 | %s" % [key, rel(node), town_box(b), picks, node.is_visible_in_tree(), hits, blockers if hits < 8 else ""])
	print("INVENTORY DONE")
	quit()
