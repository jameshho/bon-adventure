extends SceneTree
## Views of the home, school, chapel, Mystery House and barn with draws and triangles (needs a window; draws off-screen).
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 VT_PHONE=1 godot --path . --audio-driver Dummy --resolution 1280x720 \
##     --script res://docs/evidence/homes-looks-20261223/capture.gd -- out=<folder> tag=after [only=home,school_hall] [plan]
## name, node the points are local to ("" = town coordinates), eye, look-at. `plan` adds views from above with the ceiling cut away.
const SCHOOL := "Buildings/School"
const HOUSE := "RelocatedSites/Home"
const VIEWS := [
	["home_kitchen", HOUSE, Vector3(5.2, 1.8, 1), Vector3(14, .9, 10)],
	["home_kitchen2", HOUSE, Vector3(14.6, 1.8, 9.5), Vector3(8, .9, 0)],
	["home_kitchen3", HOUSE, Vector3(8, 1.7, 12), Vector3(13, 1.0, 3)],
	["home_dining", HOUSE, Vector3(14.5, 1.8, 13), Vector3(5, .6, 0)],
	["home_living", HOUSE, Vector3(3.4, 1.8, 14.5), Vector3(-3.5, .6, 2)],
	["home_bath", HOUSE, Vector3(-5.8, 1.7, 9.5), Vector3(-10, .9, 9.0)],
	["home_bath2", HOUSE, Vector3(-10, 1.8, 8.2), Vector3(-6, .7, 10.5)],
	["home_bed", HOUSE, Vector3(-5.8, 1.8, 7), Vector3(-10.5, .6, 14)],
	["home_guest", HOUSE, Vector3(-3.4, 1.8, -8), Vector3(-10.5, .6, -11)],
	["home_east", HOUSE, Vector3(24.8, 1.8, 13), Vector3(16, .6, 0)],
	["home_garage", HOUSE, Vector3(7.2, 1.8, 22), Vector3(22, .8, 18)],
	["home_garage2", HOUSE, Vector3(25, 1.8, 18), Vector3(8, .8, 21)],
	["home_front", "", Vector3(3, 2.0, 60), Vector3(3, 2.2, 46)],
	["school_front", "", Vector3(10, 2.2, 207), Vector3(10, 2.6, 222)],
	["school_hall", SCHOOL, Vector3(0, 1.7, -11.3), Vector3(0, 1.4, 6)],
	["school_library", SCHOOL, Vector3(16.6, 1.8, 10.2), Vector3(24, 1.0, 22)],
	["school_library2", SCHOOL, Vector3(26.6, 1.8, 23.2), Vector3(17, .9, 10)],
	["school_class", SCHOOL, Vector3(-3, 1.8, 4), Vector3(-16, .9, -7)],
	["school_class2", SCHOOL, Vector3(-11, 1.8, -8), Vector3(-5, 1.4, 5)],
	["school_science", SCHOOL, Vector3(3, 1.8, -8), Vector3(10, 1.0, 5)],
	["school_computers", SCHOOL, Vector3(-15, 1.8, 3.5), Vector3(-26, .8, -8)],
	["school_music", SCHOOL, Vector3(15, 1.8, 4), Vector3(26, .9, -8)],
	["school_art", SCHOOL, Vector3(-15, 1.8, 10), Vector3(-26, .9, 20)],
	["school_corridor", SCHOOL, Vector3(-24, 1.8, 7.3), Vector3(10, 1.4, 7.3)],
	["school_canteen", SCHOOL, Vector3(-11, 2.0, 33), Vector3(8, .8, 42)],
	["school_canteen2", SCHOOL, Vector3(9, 1.8, 42.5), Vector3(-9, .9, 33)],
	["school_nurse", SCHOOL, Vector3(16.5, 1.8, 25.5), Vector3(26, .9, 31)],
	["chapel_in", "", Vector3(-79, 1.8, 170.5), Vector3(-79, 1.5, 182)],
	["chapel_back", "", Vector3(-79, 2.2, 181), Vector3(-79, 1.4, 170)],
	["chapel_front", "", Vector3(-79, 2, 158), Vector3(-79, 3, 170)],
	["mystery_hall", "", Vector3(117.6, 2.0, 82), Vector3(130, 1.4, 82)],
	["mystery_mid", "", Vector3(127, 2.1, 75), Vector3(140, 1.4, 88)],
	["mystery_rear", "", Vector3(140, 2.1, 90), Vector3(125, 1.0, 80)],
	["mystery_front", "", Vector3(104, 2.2, 82), Vector3(117, 3, 82)],
	["barn_in", "", Vector3(66, 1.7, 84), Vector3(66, 1.0, 76)],
	["barn_front", "", Vector3(66, 2, 98), Vector3(66, 2.5, 84)],
]
## name, node, centre, height of the cut, width shown
const PLANS := [
	["plan_home", HOUSE, Vector3(7.5, 0, 5.5), 2.9, 40.0],
	["plan_school_front", SCHOOL, Vector3(0, 0, 1), 3.4, 58.0],
	["plan_school_mid", SCHOOL, Vector3(0, 0, 26), 3.4, 58.0],
	["plan_chapel", "", Vector3(-80, 0, 176), 3.4, 26.0],
	["plan_mystery", "", Vector3(131, 0, 82), 4.0, 46.0],
	["plan_mystery_low", "", Vector3(132.5, 0, 82), -3.4, 46.0],
	["plan_barn", "", Vector3(66, 0, 80), 2.6, 40.0],
]
var out := ""
var tag := "before"
func _initialize(): run.call_deferred()
func frames(n):
	for i in n: await process_frame
func run():
	var only := PackedStringArray()
	var plan := false
	var extra := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		if a.begins_with("tag="): tag = a.substr(4)
		if a.begins_with("only="): only = a.substr(5).split(",")
		if a == "plan": plan = true
		# at=name;node;x,y,z;x,y,z : one more view
		if a.begins_with("at="):
			var p := a.substr(3).split(";")
			var e := p[2].split_floats(","); var l := p[3].split_floats(",")
			extra.append([p[0], {"S": SCHOOL, "H": HOUSE}.get(p[1], p[1]), Vector3(e[0], e[1], e[2]), Vector3(l[0], l[1], l[2])])
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(100)
	var town: Node3D = game.apartment
	var cam := Camera3D.new()
	if "endless" in OS.get_cmdline_user_args(): town.get_node("MysteryHouse/EndlessHall").show()
	cam.near = .05; cam.far = 400; cam.fov = 68
	game.add_child(cam)
	game.day_night.pause(); game.day_night.set_time(11 * 60)
	game.hud.hide()
	game.interaction.set_physics_process(false)
	game.player.visible = false
	game.player.set_physics_process(false)
	for v in VIEWS + extra:
		if not extra.has(v) and not only.is_empty() and not Array(only).any(func(p): return v[0].begins_with(p)): continue
		var node: Node3D = town if v[1] == "" else town.get_node(v[1])
		game.player.global_position = node.to_global(v[2]) - Vector3.UP * 1.6
		cam.current = true
		cam.look_at_from_position(node.to_global(v[2]), node.to_global(v[3]))
		await shot(v[0])
	if plan:
		for v in PLANS:
			if not only.is_empty() and not Array(only).any(func(p): return v[0].begins_with(p)): continue
			var node: Node3D = town if v[1] == "" else town.get_node(v[1])
			var at := node.to_global(v[2])
			game.player.global_position = at + Vector3.UP * (.2 if v[3] > 0 else -8.0)
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL
			cam.size = v[4] * 1.3 * 9 / 16
			cam.near = 60.0 - v[3] * 1.3
			cam.global_position = at + Vector3.UP * 60
			# +x of the town to the right of the picture, +z down
			cam.global_basis = Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP)
			await shot(v[0])
	print("CAPTURE DONE")
	quit()
func shot(title):
	await frames(60)
	for i in 6: RenderingServer.force_draw(false)
	var im := root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	im.save_jpg("%s/%s_%s.jpg" % [out, tag, title], .9)
	print("VIEW %s: draws %d, triangles %d" % [title, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
