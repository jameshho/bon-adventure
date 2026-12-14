extends SceneTree
## Rooms with baked light (13 Dec 2026, docs/evidence/shrink-and-light-20261213): for each building
## unit, up to two rooms seen from under one of their ceiling lamps at 2 pm with the clock paused;
## the first is also taken at 10 pm. The player stands at the camera (hidden), so the game decides
## by itself that the view is indoors. Pictures: user://rooms_<tag>_<unit>_<n>.png (isolated HOME).
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_PHONE=1 godot --path . --audio-driver Dummy \
##   --always-on-top --resolution 1560x720 --script res://docs/evidence/shrink-and-light-20261213/rooms.gd -- after [home,bank]
const ModularTown := preload("res://scripts/world/modular_town.gd")
var game: Node
var town: Node3D
var camera: Camera3D
var tag := "run"

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await process_frame

func shoot(name: String) -> void:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < 2500:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://rooms_%s_%s.png" % [tag, name])
	printerr("ROOM %s %s: indoor %.2f, draws %d" % [tag, name, game.day_night.indoor,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])

func run() -> void:
	var args := OS.get_cmdline_user_args()
	tag = args[0] if not args.is_empty() else tag
	var only: Array = [] if args.size() < 2 else Array(args[1].split(","))
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	while game.get("indoor_visibility") == null:
		await process_frame
	await frames(120)
	var tutorial: Node = game.get_node_or_null("Tutorial")
	if tutorial != null:
		tutorial.set("running", false)
	game.day_night.set_time(14.0 * 60.0)
	game.day_night.pause()
	town = game.apartment
	camera = Camera3D.new()
	root.add_child(camera)
	camera.current = true
	var player: CharacterBody3D = game.player
	player.set_physics_process(false)
	player.hide()
	var space := town.get_world_3d().direct_space_state
	var registry := ModularTown.registry()
	for key in registry:
		if not only.is_empty() and not key in only:
			continue
		var spots: Array = []
		for path in registry[key].parts:
			var part := town.get_node_or_null(NodePath(path))
			if part == null:
				continue
			for lamp: OmniLight3D in part.find_children("*", "OmniLight3D", true, false):
				if lamp.owner == null:
					continue
				var query := PhysicsRayQueryParameters3D.create(lamp.global_position, lamp.global_position + Vector3.DOWN * 12.0, player.collision_mask, [player.get_rid()])
				var floor_hit := space.intersect_ray(query)
				if floor_hit.is_empty():
					continue
				var at: Vector3 = floor_hit.position
				if lamp.global_position.y - at.y < 1.8 or spots.any(func(s: Vector3) -> bool: return s.distance_to(at) < 6.0):
					continue
				spots.append(at)
		if spots.is_empty():
			printerr("ROOM no lamp spot in ", key)
		for n in mini(2, spots.size()):
			var at: Vector3 = spots[n * (spots.size() - 1)]
			player.global_position = at + Vector3.UP * 0.05
			var eye := at + Vector3.UP * 1.7
			var best := Vector3.FORWARD
			var longest := -1.0
			for i in 16:
				var way := Vector3(cos(i * PI / 8.0), -0.08, sin(i * PI / 8.0))
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + way * 12.0, player.collision_mask, [player.get_rid()]))
				var reach: float = 0.0 if hit.is_empty() else eye.distance_to(hit.position)
				if reach > longest:
					longest = reach
					best = way
			camera.global_position = eye
			camera.look_at(eye + best)
			await shoot("%s_%d" % [key, n + 1])
			if n == 0:
				game.day_night.set_time(22.0 * 60.0)
				await shoot("%s_%d_night" % [key, n + 1])
				game.day_night.set_time(14.0 * 60.0)
	printerr("ROOM done")
	quit()
