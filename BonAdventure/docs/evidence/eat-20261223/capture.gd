extends SceneTree
## Views of the four places to eat with draws and triangles (needs a window; draws off-screen).
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 VT_PHONE=1 godot --path . --audio-driver Dummy --resolution 1280x720 \
##     --script res://docs/evidence/eat-20261223/capture.gd -- out=<folder> tag=after [only=k1,k3]
const VIEWS := [
	["a1_door", Vector3(-37, 1.7, 39.8), Vector3(-37, 1.0, 27)],
	["a2_west", Vector3(-24, 1.7, 39.5), Vector3(-46, .9, 29)],
	["a3_east", Vector3(-50.3, 1.7, 39.5), Vector3(-28, .9, 29)],
	["a4_bar", Vector3(-31, 1.7, 34.5), Vector3(-26, 1.1, 27)],
	["a5_front", Vector3(-37, 1.7, 28.5), Vector3(-37, 1.0, 42)],
	["a6_window", Vector3(-45.5, 1.7, 36), Vector3(-45.5, 2.6, 42)],
	["a7_table", Vector3(-44.8, 1.6, 36.2), Vector3(-48, .8, 33.4)],
	["a8_host", Vector3(-34.5, 1.6, 33.6), Vector3(-33.2, .9, 38)],
	["b1_door", Vector3(-89, 1.7, 40.6), Vector3(-86, 1.0, 27)],
	["b2_west", Vector3(-73, 1.7, 40), Vector3(-95, .8, 30)],
	["b3_east", Vector3(-99, 1.7, 40), Vector3(-78, .8, 29)],
	["b4_counter", Vector3(-86, 1.7, 35), Vector3(-86, 1.1, 25)],
	["b5_front", Vector3(-79, 1.7, 34.5), Vector3(-88, 1.3, 42)],
	["b6_kitchen", Vector3(-78, 1.7, 34.2), Vector3(-78, 1.3, 25)],
	["b7_table", Vector3(-81.5, 1.6, 40), Vector3(-78, .7, 36.5)],
	["t1_door", Vector3(-61, 1.7, 40.6), Vector3(-61, 1.0, 27)],
	["t2_west", Vector3(-57.5, 1.7, 35.5), Vector3(-67, 1.0, 31)],
	["t3_east", Vector3(-66, 1.7, 39), Vector3(-55, .9, 30)],
	["t4_counter", Vector3(-61, 1.7, 34), Vector3(-61, 1.1, 26)],
	["t5_front", Vector3(-61, 1.7, 29), Vector3(-61, 1.0, 42)],
	["t6_table", Vector3(-61.2, 1.6, 36), Vector3(-65, .7, 33)],
	["c1_door", Vector3(127.4, 1.7, 166), Vector3(145, 1.0, 166)],
	["c2_a", Vector3(131, 1.7, 164), Vector3(146, .9, 171)],
	["c3_b", Vector3(131, 1.7, 168), Vector3(146, .9, 161)],
	["c4_counter", Vector3(137, 1.7, 166), Vector3(146, 1.1, 166)],
	["c5_front", Vector3(142.2, 1.7, 165), Vector3(126, 1.0, 166)],
	["c6_bench", Vector3(137.5, 1.7, 163.6), Vector3(136.5, 1.0, 159)],
	["c7_booth", Vector3(132.5, 1.7, 167.6), Vector3(129, .6, 172)],
	["c8_case", Vector3(141, 1.6, 169.2), Vector3(145, 1.1, 169.5)],
	["o1_alta", Vector3(-37, 1.7, 49), Vector3(-37, 1.8, 42)],
	["o2_burger", Vector3(-89, 1.7, 49), Vector3(-89, 1.8, 42)],
	["o3_taq", Vector3(-61, 1.7, 49), Vector3(-61, 1.8, 42)],
	["o4_cafe", Vector3(118, 1.7, 166), Vector3(126, 1.8, 166)],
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
