extends SceneTree
## Soft furniture check (22 Dec 2026, README.md here): the shared chair and desk and the 16 street
## benches keep their words, clicks and seats with the rounded meshes, stay inside the triangle budget and share
## their meshes; the journal's fruit is drawn from the shop's models.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . --fixed-fps 60 \
##     --script res://docs/evidence/soft-furniture-20261222/verify.gd
const WordPictures := preload("res://scripts/ui/word_pictures.gd")
const Controller := preload("res://scripts/player/interaction_controller.gd")
const BUDGET := 2000
var failures := 0
var checks := 0
var game

func _initialize(): run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: " + label)

func triangles(node: Node) -> int:
	var total := 0
	for view in node.find_children("*", "MeshInstance3D", true, false):
		if view.mesh != null:
			total += view.mesh.get_faces().size() / 3
	return total

## The word object a click along this ray (local to `node`) finds.
func clicked(node: Node3D, from: Vector3, to: Vector3) -> Node3D:
	var ray := PhysicsRayQueryParameters3D.create(node.to_global(from), node.to_global(to))
	ray.collide_with_areas = true
	ray.collision_mask = 0xFFFFFFFF & ~Controller.FIGURE_LAYER
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(ray)
	return Controller.vocabulary_target(hit.collider, game.apartment) if not hit.is_empty() else null

func sits(node: Node3D, label: String) -> void:
	var seat: Dictionary = game.seating.seats.filter(func(s): return s.node == node)[0]
	game.player.global_position = seat.point + seat.forward * 1.1 + Vector3.UP * .15
	for i in 30: await physics_frame
	var focus: Dictionary = game.seating.focused_seat()
	check(focus.get("node") == node, "%s is offered from its front" % label)
	check(game.interaction.activate_focus(), "%s takes E" % label)
	for i in 40: await physics_frame
	check(game.player.seated, "BonBon sits on %s" % label)
	game.seating.stand()
	for i in 40: await physics_frame
	check(not game.player.seated, "BonBon stands up from %s" % label)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 5: await physics_frame
	var town: Node3D = game.apartment

	# Chairs and desks: prefab instances, one shared mesh per part.
	var clicks := {}
	for kind in ["chair", "desk"]:
		var found := []
		var meshes := {}
		for node in town.find_children("*", "Node3D", true, false):
			if node.scene_file_path != "res://scenes/props/vocabulary/%s.tscn" % kind:
				continue
			found.append(node)
			check(node.get_meta("word_key", "") == kind and node.has_node("Interaction") and node.has_node("Footprint"), "%s keeps its word, click area and footprint" % node.name)
			for view in node.find_children("*", "MeshInstance3D", true, false): meshes[view.mesh] = true
			for ray in [[Vector3(0, 2.2, 0), Vector3(0, .3, 0)], [Vector3(.3, .5, -1.0), Vector3(.3, .45, 0)], [Vector3(-.3, .6, 1.0), Vector3(-.3, .55, 0)]]:
				clicks[kind] = clicks.get(kind, 0) + (1 if clicked(node, ray[0], ray[1]) == node else 0)
		check(found.size() == {"chair": 46, "desk": 12}[kind], "%d %ss" % [found.size(), kind])
		check(triangles(found[0]) <= BUDGET, "%s has %d triangles" % [kind, triangles(found[0])])
		check(meshes.size() == {"chair": 2, "desk": 1}[kind], "%ss share %d meshes" % [kind, meshes.size()])
		print("SOFT %s: %d placed, %d triangles, %d meshes, %d of %d clicks find it" % [kind, found.size(), triangles(found[0]), meshes.size(), clicks[kind], found.size() * 3])

	# Street benches: four word boxes each.
	var bench_meshes := {}
	var seats := []
	var parts := 0
	var part_clicks := 0
	for node in town.find_children("Park bench*", "Node3D", true, false):
		parts += 1
		var views: Array = node.find_children("*", "MeshInstance3D", false, false)
		var box: Vector3 = node.find_children("*", "CollisionShape3D", true, false)[0].shape.size
		bench_meshes[views[0].mesh] = true
		check(node.get_meta("word_key", "") == "bench" and views.size() == 1, "%s keeps its word and one mesh" % node.name)
		check(views[0].mesh.get_aabb().size.x <= box.x + .01 and views[0].mesh.get_aabb().size.y <= box.y + .2, "%s's mesh fits its collider" % node.name)
		var hit := clicked(node, Vector3(.0, .0, -1.0 if box.x > 1.0 else -.6), Vector3.ZERO)
		if hit != null and hit.get_meta("word_key", "") == "bench": part_clicks += 1
		if box.is_equal_approx(Vector3(2.0, .13, .55)):
			seats.append(node)
			check(game.seating.seats.filter(func(s): return s.node == node).size() == 1, "%s is a seat" % node.name)
	check(seats.size() == 16 and parts == 64, "%d benches of %d parts" % [seats.size(), parts])
	check(bench_meshes.size() == 3, "benches share %d meshes" % bench_meshes.size())
	print("SOFT bench: %d benches, %d meshes, %d of %d clicks say bench" % [seats.size(), bench_meshes.size(), part_clicks, parts])

	await sits(town.get_node("OutdoorDressing/Park bench33"), "a street bench")
	await sits(town.get_node("Buildings/FurnitureStore/Chair"), "a store chair")
	await sits(town.get_node("Buildings/School/Campus/Wing B/Room 2/Music chair"), "a school chair")

	# Journal fruit.
	for key in WordPictures.SHOP_FRUIT:
		check(game.word_pictures.has_picture(key), "%s has a picture" % key)
		var parts_of: Dictionary = WordPictures.shop_fruit(key)
		var count: int = parts_of.nodes[0].mesh.get_faces().size() / 3
		check(count > 200 and count < 6000, "%s is drawn with %d triangles" % [key, count])
		parts_of.nodes[0].free()
	print("SOFT FURNITURE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
