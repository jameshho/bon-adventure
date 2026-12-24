extends SceneTree
## Views of Alta Cocina's kitchen with draws and triangles (needs a window; draws off-screen).
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 VT_PHONE=1 godot --path . --audio-driver Dummy --resolution 1280x720 \
##     --script res://docs/evidence/chef-kitchen-20261223/capture.gd -- out=<folder> tag=after [only=k1,k3]
const VIEWS := [
	["k1_door", Vector3(-50.2, 1.65, 25.4), Vector3(-42, 1.1, 20)],
	["k2_long", Vector3(-49.4, 1.65, 20.6), Vector3(-39, 1.0, 21.6)],
	["k3_range", Vector3(-43.5, 1.65, 24.9), Vector3(-43.5, 1.3, 18.3)],
	["k4_oven", Vector3(-41.0, 1.65, 24.6), Vector3(-37.2, 1.1, 19.4)],
	["k5_back", Vector3(-37.0, 1.7, 21.8), Vector3(-51, 1.2, 22.5)],
	["k6_pass", Vector3(-46.5, 1.65, 20.2), Vector3(-41, 1.3, 26)],
	["k7_dining", Vector3(-42.5, 1.7, 30.5), Vector3(-42.5, 1.6, 20)],
	["k8_high", Vector3(-51.2, 3.7, 25.6), Vector3(-41.5, .6, 20.6)],
	["k81_sink", Vector3(-47.2, 1.65, 21.2), Vector3(-47.2, 1.2, 18.3)],
	["k82_pantry", Vector3(-47.6, 1.65, 23.4), Vector3(-51.7, 1.2, 23.2)],
	["k83_north", Vector3(-46.6, 1.65, 21.2), Vector3(-47.4, 1.7, 26)],
	["k84_dresser", Vector3(-39.6, 1.65, 23.6), Vector3(-36, 1.2, 23.4)],
	["k85_island", Vector3(-46.8, 1.65, 24.6), Vector3(-44, .8, 22.4)],
	["k9_alta_in", Vector3(-37, 1.7, 39.5), Vector3(-37, .7, 27)],
]
var out := ""
var tag := "before"
func _initialize(): run.call_deferred()
func frames(n):
	for i in n: await process_frame
func run():
	var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		if a.begins_with("tag="): tag = a.substr(4)
		if a.begins_with("only="): only = a.substr(5).split(",")
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(100)
	var town: Node3D = game.apartment
	var cam := Camera3D.new()
	cam.near = .05; cam.far = 400; cam.fov = 68
	game.add_child(cam)
	game.day_night.pause(); game.day_night.set_time(11 * 60)
	game.hud.hide()
	game.interaction.set_physics_process(false)
	game.player.visible = false
	game.player.set_physics_process(false)
	for v in VIEWS:
		if not only.is_empty() and not Array(only).any(func(p): return v[0].begins_with(p)): continue
		game.player.global_position = town.to_global(v[1]) - Vector3.UP * 1.6
		cam.current = true
		cam.look_at_from_position(town.to_global(v[1]), town.to_global(v[2]))
		await frames(60)
		for i in 6: RenderingServer.force_draw(false)
		var im := root.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		im.save_jpg("%s/%s_%s.jpg" % [out, tag, v[0]], .9)
		print("VIEW %s: draws %d, triangles %d" % [v[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	print("CAPTURE DONE")
	quit()
