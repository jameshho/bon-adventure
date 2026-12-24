extends SceneTree
## Street and bird views of every leafy square with draws and triangles: VT_PHONE=1 VT_NEARBY=0, a window (draws off-screen), -- out=<folder> tag=<name> [only=a,b]
var VIEWS := []
var out := ""
var tag := "before"
func _initialize(): run.call_deferred()
func frames(n):
	for i in n: await process_frame
func run():
	var lots: Dictionary = load("res://scripts/buildings/leafy_squares.gd").LOTS
	var at3 = func(l, u, v, y): return Vector3(l.at.x + l.u.x * u + l.v.x * v, y, l.at.y + l.u.y * u + l.v.y * v)
	for n in lots:
		var l = lots[n]
		var k = n.replace(" ", "_").to_lower()
		var m: Array = l.tree
		VIEWS.append([k + "_street", at3.call(l, m[3] - 9.5, m[4] - 9.0, 2.4), at3.call(l, m[3] - 1.0, m[4] + 1.0, 1.2), 11])
		VIEWS.append([k + "_top", at3.call(l, m[3] - 4.0, m[4] - 9.0, 15.0), at3.call(l, m[3] - 4.0, m[4] + 1.0, 0), 11])
	VIEWS.append(["bakery_night", at3.call(lots.Bakery, -2.5, -4.0, 2.4), at3.call(lots.Bakery, 6.0, 6.0, 1.2), 22.5])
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
