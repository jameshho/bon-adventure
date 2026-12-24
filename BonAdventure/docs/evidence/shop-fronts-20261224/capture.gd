extends SceneTree
## Outside views of the five big shops with draws and triangles (needs a window; draws off-screen).
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 VT_PHONE=1 godot --path . --audio-driver Dummy --resolution 1280x720 \
##     --script res://docs/evidence/shop-fronts-20261224/capture.gd -- out=<folder> tag=after [only=el,sp1]
const VIEWS := [
	["su1_front", Vector3(-117.6, 1.8, 126.0), Vector3(-132.6, 2.6, 126.0)],
	["su2_left", Vector3(-123.3, 1.8, 144.0), Vector3(-132.6, 2.2, 130.6)],
	["su3_right", Vector3(-123.3, 1.8, 108.0), Vector3(-132.6, 2.2, 121.5)],
	["su4_door", Vector3(-126.4, 1.7, 128.4), Vector3(-132.6, 1.9, 125.4)],
	["su5_back", Vector3(-169.6, 1.9, 147.0), Vector3(-148.8, 2.0, 131.2)],
	["el1_front", Vector3(113.5, 1.8, 137.0), Vector3(125.0, 2.6, 137.0)],
	["el2_left", Vector3(117.9, 1.8, 126.0), Vector3(125.0, 2.2, 134.9)],
	["el3_right", Vector3(117.9, 1.8, 148.0), Vector3(125.0, 2.2, 139.1)],
	["el4_door", Vector3(118.8, 1.7, 134.6), Vector3(125.0, 1.9, 137.6)],
	["el5_back", Vector3(151.0, 1.9, 123.0), Vector3(134.6, 2.0, 134.6)],
	["sp1_front", Vector3(96.0, 1.8, 217.3), Vector3(96.0, 2.6, 229.8)],
	["sp2_left", Vector3(109.0, 1.8, 222.1), Vector3(98.8, 2.2, 229.8)],
	["sp3_right", Vector3(83.0, 1.8, 222.1), Vector3(93.2, 2.2, 229.8)],
	["sp4_door", Vector3(98.4, 1.7, 223.6), Vector3(95.4, 1.9, 229.8)],
	["sp5_back", Vector3(112.0, 1.9, 264.8), Vector3(99.2, 2.0, 244.8)],
	["fu1_front", Vector3(126.0, 1.8, 213.2), Vector3(126.0, 2.6, 227.2)],
	["fu2_left", Vector3(143.5, 1.8, 218.5), Vector3(130.4, 2.2, 227.2)],
	["fu3_right", Vector3(108.5, 1.8, 218.5), Vector3(121.6, 2.2, 227.2)],
	["fu4_door", Vector3(128.4, 1.7, 221.0), Vector3(125.4, 1.9, 227.2)],
	["fu5_back", Vector3(146.5, 1.9, 264.2), Vector3(131.0, 2.0, 243.4)],
	["cl1_front", Vector3(-117.7, 1.8, 164.0), Vector3(-129.2, 2.6, 164.0)],
	["cl2_left", Vector3(-122.1, 1.8, 175.0), Vector3(-129.2, 2.2, 166.1)],
	["cl3_right", Vector3(-122.1, 1.8, 153.0), Vector3(-129.2, 2.2, 161.9)],
	["cl4_door", Vector3(-123.0, 1.7, 166.4), Vector3(-129.2, 1.9, 163.4)],
	["cl5_back", Vector3(-155.2, 1.9, 178.0), Vector3(-138.8, 2.0, 166.4)],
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
