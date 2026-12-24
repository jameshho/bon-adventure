extends SceneTree
## Friends in the cafés (23 Dec 2026, README.md here): views of the three rooms and their street fronts, each with
## draw calls, triangles and the time to draw one frame (median of 60, off-screen, so a covered window is no problem).
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 VT_PHONE=1 godot --path . --audio-driver Dummy --resolution 1280x720 \
##     --script res://docs/evidence/cafe-friends-20261223/capture.gd -- out=<folder> tag=before [only=prefix,prefix]
## name, eye, look-at (town coordinates)
const VIEWS := [
	["bakery_in", Vector3(128.3, 1.7, 166), Vector3(146, .6, 166)],
	["bakery_back", Vector3(146, 1.8, 171), Vector3(128, .6, 161)],
	["bakery_tables", Vector3(139.5, 1.9, 167.4), Vector3(130, .6, 169.8)],
	["bakery_booths", Vector3(135.6, 1.7, 164.6), Vector3(135.6, .8, 160)],
	["bakery_near", Vector3(131.4, 1.6, 164.6), Vector3(128.6, .9, 161.6)],
	["bakery_near2", Vector3(131.6, 1.6, 167.4), Vector3(129, .9, 170.4)],
	["burger_in", Vector3(-89, 1.7, 41.2), Vector3(-93, .8, 33)],
	["burger_back", Vector3(-100.2, 1.8, 33), Vector3(-80, .8, 40)],
	["burger_near", Vector3(-77.4, 1.7, 36.9), Vector3(-77.4, .9, 39.8)],
	["burger_tables", Vector3(-88, 1.7, 37), Vector3(-78, .7, 39)],
	["taqueria_in", Vector3(-61, 1.7, 41), Vector3(-61, .6, 27)],
	["taqueria_back", Vector3(-55.6, 1.8, 28), Vector3(-66, .6, 40)],
	["taqueria_near", Vector3(-60.4, 1.6, 37.7), Vector3(-57.2, .8, 38.4)],
	["street_burger", Vector3(-83, 1.6, 50), Vector3(-80, 1.4, 40)],
	["street_burger_far", Vector3(-86, 2.5, 60), Vector3(-86, 2.5, 40)],
	["street_bakery", Vector3(116, 1.6, 166), Vector3(126, 1.8, 166)],
	["street_taqueria", Vector3(-61, 1.6, 52), Vector3(-61, 1.8, 42)],
]
var out := ""
var tag := "before"

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await process_frame
		RenderingServer.force_draw(false)

func run() -> void:
	var only := PackedStringArray()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="): out = arg.substr(4)
		if arg.begins_with("tag="): tag = arg.substr(4)
		if arg.begins_with("only="): only = arg.substr(5).split(",")
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	while game.get("indoor_visibility") == null:
		await process_frame
	await frames(120)
	var town: Node3D = game.apartment
	var camera := Camera3D.new()
	camera.near = .05
	camera.far = preload("res://scripts/world/render_culling.gd").view_distance()
	camera.fov = 68
	game.add_child(camera)
	game.day_night.pause()
	game.day_night.set_time(14 * 60)
	game.hud.hide()
	game.interaction.set_physics_process(false)
	game.player.visible = false
	game.player.set_physics_process(false)
	for view in VIEWS:
		if not only.is_empty() and not Array(only).any(func(p): return view[0].begins_with(p)):
			continue
		# The hidden player stands under the camera, so the game treats the view as indoors.
		game.player.global_position = town.to_global(view[1]) - Vector3.UP * 1.6
		camera.current = true
		camera.look_at_from_position(town.to_global(view[1]), town.to_global(view[2]))
		await frames(40)
		var times := PackedFloat64Array()
		for i in 60:
			await process_frame
			var start := Time.get_ticks_usec()
			RenderingServer.force_draw(false)
			times.append((Time.get_ticks_usec() - start) / 1000.0)
		times.sort()
		print("VIEW %s %s: %d draws, %d triangles, %.2f ms" % [tag, view[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[30]])
		if out != "":
			root.get_texture().get_image().save_jpg("%s/%s_%s.jpg" % [out, tag, view[0]], .85)
	quit()
