extends SceneTree
## Outside views of the hospital, airport, bank, police station, warehouse and school with draws and triangles (needs a window; draws off-screen).
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 VT_PHONE=1 godot --path . --audio-driver Dummy --resolution 1280x720 \
##     --script res://docs/evidence/civic-fronts-20261224/capture.gd -- out=<folder> tag=after [only=ho,ba1]
const VIEWS := [
	["ho1_front", Vector3(65, 1.8, 203.0), Vector3(65, 6.0, 221)],
	["ho2_left", Vector3(82, 1.8, 207.0), Vector3(68, 5.0, 221)],
	["ho3_right", Vector3(48, 1.8, 207.0), Vector3(62, 5.0, 221)],
	["ho4_door", Vector3(67.0, 1.7, 213.5), Vector3(64.6, 2.1, 221)],
	["ho5_back", Vector3(84, 1.9, 268.0), Vector3(67, 5.0, 250)],
	["ho7_near", Vector3(69.5, 1.8, 207.5), Vector3(64.6, 6.2, 221)],
	["ho6_in", Vector3(65, 1.7, 226.5), Vector3(65, 1.7, 215)],
	["ai1_front", Vector3(-96, 1.8, 213.0), Vector3(-96, 3.6, 236)],
	["ai2_left", Vector3(-78, 1.8, 222.0), Vector3(-94, 2.8, 236)],
	["ai3_right", Vector3(-116, 1.8, 222.0), Vector3(-100, 2.8, 236)],
	["ai4_door", Vector3(-93.5, 1.7, 227.0), Vector3(-96.6, 2.2, 236)],
	["ai5_back", Vector3(-116, 1.9, 270.0), Vector3(-98, 2.6, 254)],
	["ai6_tower", Vector3(-78, 1.8, 224.0), Vector3(-71, 11.0, 249)],
	["ai7_towerdoor", Vector3(-75.5, 1.7, 237.5), Vector3(-72.5, 2.2, 245)],
	["ai8_in", Vector3(-96, 1.7, 243), Vector3(-96, 1.7, 230)],
	["ba1_front", Vector3(113, 1.8, 108), Vector3(126, 2.8, 108)],
	["ba2_left", Vector3(116, 1.8, 97), Vector3(126, 2.4, 106)],
	["ba3_right", Vector3(116, 1.8, 119), Vector3(126, 2.4, 110)],
	["ba4_door", Vector3(119.4, 1.7, 110), Vector3(126, 2.0, 107.4)],
	["ba5_back", Vector3(160, 1.9, 124), Vector3(144, 2.2, 112)],
	["ba6_in", Vector3(133, 1.7, 108), Vector3(120, 1.7, 108)],
	["po1_front", Vector3(-122, 1.8, 80), Vector3(-138.6, 3.0, 80)],
	["po2_left", Vector3(-126, 1.8, 94), Vector3(-138.6, 2.6, 83)],
	["po3_right", Vector3(-126, 1.8, 66), Vector3(-138.6, 2.6, 77)],
	["po4_door", Vector3(-131, 1.7, 82), Vector3(-138.6, 2.1, 79.4)],
	["po5_back", Vector3(-171, 1.9, 62), Vector3(-158, 2.4, 74)],
	["po6_in", Vector3(-145, 1.7, 80), Vector3(-130, 1.7, 80)],
	["wa1_front", Vector3(-43, 1.8, 200), Vector3(-43, 3.4, 221)],
	["wa2_left", Vector3(-24, 1.8, 209), Vector3(-40, 2.8, 221)],
	["wa3_right", Vector3(-62, 1.8, 209), Vector3(-46, 2.8, 221)],
	["wa4_door", Vector3(-53, 1.7, 212.5), Vector3(-55.8, 2.0, 221)],
	["wa5_back", Vector3(-22, 1.9, 246), Vector3(-36, 2.8, 236)],
	["wa6_in", Vector3(-55.2, 1.7, 226), Vector3(-55.2, 1.7, 215)],
	["sc1_front", Vector3(10, 1.8, 200), Vector3(10, 3.2, 221)],
	["sc2_left", Vector3(28, 1.8, 209), Vector3(14, 2.4, 221)],
	["sc3_right", Vector3(-8, 1.8, 209), Vector3(6, 2.4, 221)],
	["sc4_door", Vector3(12.2, 1.7, 213), Vector3(9.4, 2.0, 221)],
	["sc5_wing", Vector3(43, 1.8, 212), Vector3(30, 2.4, 226)],
	["sc6_wing2", Vector3(-24, 1.8, 212), Vector3(-12, 2.4, 226)],
	["sc8_near", Vector3(6.5, 1.8, 208), Vector3(10.5, 2.8, 221)],
	["sc7_in", Vector3(10, 1.7, 227), Vector3(10, 1.7, 215)],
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
		await frames(30)
		for i in 6: RenderingServer.force_draw(false)
		var im := root.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		im.save_jpg("%s/%s_%s.jpg" % [out, tag, v[0]], .9)
		print("VIEW %s: draws %d, triangles %d" % [v[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	print("CAPTURE DONE")
	quit()
