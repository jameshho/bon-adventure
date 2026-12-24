extends SceneTree
## Views of the five big shops with draws and triangles (needs a window; draws off-screen).
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 VT_PHONE=1 godot --path . --audio-driver Dummy --resolution 1280x720 \
##     --script res://docs/evidence/shops-20261223/capture.gd -- out=<folder> tag=after [only=el,sp1]
const VIEWS := [
	["su1_door", Vector3(-134.2, 1.7, 126), Vector3(-150, 1.0, 126)],
	["su2_se", Vector3(-134.5, 1.75, 114.5), Vector3(-150, .9, 128)],
	["su3_ne", Vector3(-134.5, 1.75, 137.5), Vector3(-150, .9, 124)],
	["su4_nw", Vector3(-157.5, 1.75, 137.5), Vector3(-142, .9, 124)],
	["su5_sw", Vector3(-157.5, 1.75, 114.5), Vector3(-142, .9, 128)],
	["su6_mid", Vector3(-146, 1.7, 126), Vector3(-158, 1.3, 126)],
	["su7_high", Vector3(-134.5, 4.6, 137.5), Vector3(-148, 0, 123)],
	["su9_front", Vector3(-122, 1.8, 126), Vector3(-134, 2.4, 126)],
	["sp1_door", Vector3(96, 1.7, 231), Vector3(96, 1.0, 245)],
	["sp2_a", Vector3(90, 1.75, 231), Vector3(98, .9, 246)],
	["sp3_b", Vector3(102, 1.75, 231), Vector3(94, .9, 246)],
	["sp4_c", Vector3(90, 1.75, 252.8), Vector3(98, .9, 238)],
	["sp5_d", Vector3(102, 1.75, 252.8), Vector3(94, .9, 238)],
	["sp6_mid", Vector3(96, 1.7, 243), Vector3(96, 1.3, 254)],
	["sp7_high", Vector3(90, 4.2, 231), Vector3(97, 0, 244)],
	["sp9_front", Vector3(96, 1.8, 218), Vector3(96, 2.2, 230)],
	["el1_door", Vector3(126, 1.7, 137), Vector3(138, 1.0, 137)],
	["el2_a", Vector3(126, 1.75, 132), Vector3(136, .9, 139)],
	["el3_b", Vector3(126, 1.75, 142), Vector3(136, .9, 135)],
	["el4_c", Vector3(140, 1.75, 132), Vector3(130, .9, 139)],
	["el5_d", Vector3(140, 1.75, 142), Vector3(130, .9, 135)],
	["el7_high", Vector3(126, 4.4, 132), Vector3(135, 0, 138)],
	["el9_front", Vector3(114, 1.8, 137), Vector3(126, 2.4, 137)],
	["fu1_door", Vector3(126, 1.7, 228.6), Vector3(126, 1.0, 242)],
	["fu2_a", Vector3(115, 1.75, 228.5), Vector3(127, .9, 242)],
	["fu3_b", Vector3(137, 1.75, 228.5), Vector3(125, .9, 242)],
	["fu4_c", Vector3(115, 1.75, 252.5), Vector3(127, .9, 239)],
	["fu5_d", Vector3(137, 1.75, 252.5), Vector3(125, .9, 239)],
	["fu6_mid", Vector3(126, 1.7, 241), Vector3(126, 1.3, 253)],
	["fu7_high", Vector3(115, 4.2, 228.5), Vector3(128, 0, 243)],
	["fu9_front", Vector3(126, 1.8, 214), Vector3(126, 2.4, 227)],
	["cl1_door", Vector3(-130.4, 1.7, 164), Vector3(-142, 1.0, 164)],
	["cl2_a", Vector3(-130.4, 1.75, 159.3), Vector3(-140, .9, 166)],
	["cl3_b", Vector3(-130.4, 1.75, 168.7), Vector3(-140, .9, 162)],
	["cl4_c", Vector3(-143.5, 1.75, 159.3), Vector3(-134, .9, 166)],
	["cl5_d", Vector3(-143.5, 1.75, 168.7), Vector3(-134, .9, 162)],
	["cl7_high", Vector3(-130.4, 4.2, 168.7), Vector3(-139, 0, 162)],
	["cl9_front", Vector3(-118, 1.8, 164), Vector3(-130, 2.4, 164)],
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
