extends SceneTree
## Street and park views with draws and triangles (needs a window; draws off-screen). With VT_PHONE=1 VT_NEARBY=0:
##   godot --path . --audio-driver Dummy --resolution 1280x720 --script res://docs/evidence/soft-trees-20261224/capture.gd -- out=<folder> tag=after [only=oak,zoo]
const VIEWS := [
	["oak_near", Vector3(94, 1.8, 163.5), Vector3(88, 5.0, 157.6), 11],
	["oak_far", Vector3(112, 1.8, 196), Vector3(88, 5, 157.6), 11],
	["shops_street", Vector3(110.5, 1.8, 146.5), Vector3(120, 3.0, 120), 11],
	["hedge_near", Vector3(113.2, 1.7, 118.2), Vector3(118.5, 0.6, 121.5), 11],
	["park_maples", Vector3(24, 1.8, 82), Vector3(13, 5, 95), 11],
	["park_birch", Vector3(26, 1.8, 178), Vector3(15, 4.6, 168), 11],
	["zoo_pines", Vector3(-66, 1.8, 95), Vector3(-66, 2.6, 85.8), 11],
	["park_pine", Vector3(-58, 1.8, 147), Vector3(-65, 4.6, 156), 11],
	["library_trees", Vector3(75, 1.8, 61.5), Vector3(58, 3.5, 40), 11],
	["park_wide", Vector3(4, 2.0, 77), Vector3(-6, 5, 110), 11],
	["avenue", Vector3(-119, 1.8, 193), Vector3(-126, 3, 160), 11],
	["school_front", Vector3(-8, 1.8, 207), Vector3(12, 2.5, 222), 11],
	["oak_far_night", Vector3(112, 1.8, 196), Vector3(88, 5, 157.6), 22.5],
	["library_night", Vector3(75, 1.8, 61.5), Vector3(58, 3.5, 40), 22.5],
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
	await frames(60)
	var town: Node3D = game.apartment
	var cam := Camera3D.new()
	cam.near = .05; cam.far = game.player.camera.far; cam.fov = 68
	game.add_child(cam)
	game.day_night.pause()
	game.hud.hide()
	game.interaction.set_physics_process(false)
	game.player.visible = false
	game.player.set_physics_process(false)
	var hour := -1.0
	for v in VIEWS:
		if not only.is_empty() and not Array(only).any(func(p): return v[0].begins_with(p)): continue
		if hour != v[3]: hour = v[3]; game.day_night.set_time(hour * 60)
		game.player.global_position = town.to_global(v[1]) - Vector3.UP * 1.6
		cam.current = true
		cam.look_at_from_position(town.to_global(v[1]), town.to_global(v[2]))
		await frames(25)
		for i in 4: RenderingServer.force_draw(false)
		var im := root.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		im.save_jpg("%s/%s_%s.jpg" % [out, tag, v[0]], .9)
		print("VIEW %s: draws %d, triangles %d" % [v[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	print("CAPTURE DONE")
	quit()
