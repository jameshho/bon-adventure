extends SceneTree
## Building views for the shell work (9 Dec 2026, docs/evidence/building-shells-20261209): one
## close-up of every building unit, the clothing and sports stores from the road at 35 and 55 m,
## and one high view over the town, at 2 pm with the clock paused. Each picture is saved as
## user://shells_<tag>_<view>.png (the isolated HOME); the draw calls of each view are printed
## as "VIEW" lines. The camera stands on the side of the building that looks at the map centre
## and sees the building (a ray from it meets the unit first). The clothing and sports stores are
## freed and added again (Main.add_unit(), as nearby loading does on the phone) before their road
## views. An optional second argument lists the units to shoot (e.g. clothing,sports; no aerial).
## Phone settings natively with VT_PHONE=1:
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_PHONE=1 godot --path . --audio-driver Dummy \
##   --resolution 1560x720 --script res://docs/evidence/building-shells-20261209/views.gd -- before
const NearbyUnits := preload("res://scripts/world/nearby_units.gd")
const RenderCulling := preload("res://scripts/world/render_culling.gd")
var game: Node
var town: Node3D
var camera: Camera3D
var tag := "run"

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await process_frame

func ground(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 60.0, at - Vector3.UP * 60.0)
	var hit := town.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y

func unit_parts(key: String) -> Array:
	var parts: Array = []
	for path in preload("res://scripts/world/modular_town.gd").registry()[key].parts:
		var part := town.get_node_or_null(NodePath(path))
		if part != null:
			parts.append(part)
	return parts

func belongs(collider: Object, parts: Array) -> bool:
	return collider is Node and parts.any(func(p: Node) -> bool: return p == collider or p.is_ancestor_of(collider))

func shoot(name: String, eye: Vector3, target: Vector3, far := 0.0) -> void:
	camera.far = far if far > 0.0 else RenderCulling.view_distance()
	camera.global_position = eye
	camera.look_at(target, Vector3.UP)
	await frames(30)
	printerr("VIEW aimed ", name)
	var draws := 0.0
	var shadow := 0.0
	for i in 10:
		await process_frame
		draws += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		shadow += root.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shells_%s_%s.png" % [tag, name])
	printerr("VIEW %s %s: %.0f draws, eye %s, far %.0f, shadow %.0f" % [tag, name, draws / 10.0, eye.round(), camera.far, shadow / 10.0])

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		tag = args[0]
	var only: Array = [] if args.size() < 2 else Array(args[1].split(","))
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	# town_ready can fire before this line runs: wait for the culling and indoor visibility instead.
	while game.get("indoor_visibility") == null:
		await process_frame
	printerr("VIEW town ready")
	Engine.max_fps = 0
	for i in 4:
		await frames(30)
		printerr("VIEW waiting ", i, " frame ", Engine.get_process_frames())
	game.day_night.set_time(14.0 * 60.0)
	game.day_night.pause()
	town = game.apartment
	camera = Camera3D.new()
	root.add_child(camera)
	camera.current = true
	var boxes: Dictionary = NearbyUnits.data().get("boxes", {})
	var centres := {}
	var middle := Vector3.ZERO
	for key in boxes:
		var low := Vector2(INF, INF)
		var high := Vector2(-INF, -INF)
		for box in boxes[key]:
			low = low.min(Vector2(box[0], box[1]))
			high = high.max(Vector2(box[2], box[3]))
		centres[key] = [low, high]
		middle += town.to_global(Vector3((low.x + high.x) * 0.5, 0.0, (low.y + high.y) * 0.5))
	middle /= maxf(1.0, boxes.size())
	var space := town.get_world_3d().direct_space_state
	var keys := boxes.keys()
	keys.sort()
	for key in keys:
		if not only.is_empty() and not key in only:
			continue
		var low: Vector2 = centres[key][0]
		var high: Vector2 = centres[key][1]
		var a := town.to_global(Vector3(low.x, 0.0, low.y))
		var b := town.to_global(Vector3(high.x, 0.0, high.y))
		var centre := (a + b) * 0.5
		centre.y = ground(centre)
		var half := Vector2(absf(b.x - a.x), absf(b.z - a.z)) * 0.5
		var parts := unit_parts(key)
		var sides := [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]
		var to_middle := (middle - centre)
		to_middle.y = 0.0
		sides.sort_custom(func(p: Vector3, q: Vector3) -> bool: return p.dot(to_middle) > q.dot(to_middle))
		var chosen: Vector3 = sides[0]
		for side: Vector3 in sides:
			var reach: float = (half.x if absf(side.x) > 0.5 else half.y) + 8.0
			var eye: Vector3 = centre + side * reach
			eye.y = ground(eye) + 1.7
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, centre + Vector3.UP * 3.0))
			if not hit.is_empty() and belongs(hit.collider, parts):
				chosen = side
				break
		var reach: float = (half.x if absf(chosen.x) > 0.5 else half.y)
		var eye: Vector3 = centre + chosen * (reach + 8.0)
		eye.y = ground(eye) + 1.7
		await shoot(key + "_close", eye, centre + Vector3.UP * 3.0)
		if key in ["clothing", "sports"]:
			# As on the phone, where nearby loading adds a building as the player comes near
			# (Main.add_unit(), RenderCulling.add_parts()), not with the town.
			var tutorial: Node = game.get_node_or_null("Tutorial")
			if tutorial != null:
				tutorial.set("running", false)
			if not game.remove_unit(key):
				printerr("VIEW could not free ", key, ": ", game.unit_pin(key, 0.0))
			await frames(5)
			game.add_unit(key)
			while game.pending_units.has(key):
				await process_frame
			printerr("VIEW re-added ", key)
			for distance in [35.0, 55.0]:
				eye = centre + chosen * (reach + distance)
				eye.y = ground(eye) + 1.7
				await shoot("%s_road_%dm" % [key, int(distance)], eye, centre + Vector3.UP * 4.0)
			# The other three sides from 45 m (whatever stands between).
			for side: Vector3 in sides:
				if side == chosen:
					continue
				var side_reach: float = (half.x if absf(side.x) > 0.5 else half.y) + 45.0
				eye = centre + side * side_reach
				eye.y = ground(eye) + 1.7
				await shoot("%s_side_%s" % [key, str(side).replace(" ", "")], eye, centre + Vector3.UP * 4.0)
	if only.is_empty():
		await shoot("aerial", middle + Vector3(0, 90, 140), middle, 400.0)
	printerr("VIEW done")
	quit()
