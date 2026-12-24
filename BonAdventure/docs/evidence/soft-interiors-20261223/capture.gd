extends SceneTree
## Views of every interior for docs/evidence/soft-interiors-20261223, with draws and triangles.
## The hidden player stands under the camera, so the game treats the view as indoors.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 VT_PHONE=1 godot --path . --audio-driver Dummy --resolution 1280x720 \
##     --script res://docs/evidence/soft-interiors-20261223/capture.gd -- out=<folder> tag=before [only=prefix,prefix]
## name, node the points are local to ("" = town coordinates), eye, look-at
const SCHOOL := "Buildings/School"
const HOUSE := "RelocatedSites/Home"
const VIEWS := [
	["bakery_in", "", Vector3(128.3, 1.7, 166), Vector3(146, .6, 166)],
	["bakery_back", "", Vector3(146, 1.8, 171), Vector3(128, .6, 161)],
	["bakery_side", "", Vector3(127, 1.8, 160), Vector3(140, .4, 171)],
	["taqueria_in", "", Vector3(-61, 1.7, 41), Vector3(-61, .6, 27)],
	["taqueria_back", "", Vector3(-55.6, 1.8, 28), Vector3(-66, .6, 40)],
	["burger_in", "", Vector3(-89, 1.7, 41.2), Vector3(-93, .8, 33)],
	["burger_back", "", Vector3(-100.2, 1.8, 33), Vector3(-80, .8, 40)],
	["burger_counter", "", Vector3(-90, 1.6, 38), Vector3(-78, 1.1, 31)],
	["alta_in", "", Vector3(-37, 1.7, 39.5), Vector3(-37, .7, 27)],
	["alta_corner", "", Vector3(-24, 1.8, 40), Vector3(-48, .6, 28)],
	["alta_kitchen", "", Vector3(-50.6, 1.7, 19.3), Vector3(-38, 1.0, 25)],
	["airport_waiting", "", Vector3(-96, 1.7, 246), Vector3(-88, .8, 241)],
	["airport_gate", "", Vector3(-86.6, 1.6, 248.2), Vector3(-83.4, .6, 252.6)],
	["airport_cafe", "", Vector3(-104, 1.7, 238), Vector3(-108, .5, 245)],
	["airport_hall", "", Vector3(-96, 1.6, 237.4), Vector3(-96, 1.0, 252)],
	["tower_cabin", "", Vector3(-70, 23.4, 249.5), Vector3(-72, 22.5, 244)],
	["bank_lobby", "", Vector3(127.5, 1.6, 108), Vector3(145, .8, 108)],
	["bank_sofas", "", Vector3(133.4, 1.6, 107.6), Vector3(133.4, .5, 112)],
	["bank_back", "", Vector3(136, 1.7, 103.5), Vector3(128, .5, 112)],
	["police_lobby", "", Vector3(-140, 1.6, 81), Vector3(-158, .8, 79)],
	["police_waiting", "", Vector3(-143, 1.6, 78.8), Vector3(-139.75, .4, 75.3)],
	["police_rear", "", Vector3(-150, 1.6, 82.5), Vector3(-158, .7, 86.5)],
	["police_cell", "", Vector3(-155.2, 1.5, 79.2), Vector3(-157.7, .5, 77.6)],
	["furniture_in", "", Vector3(126, 1.7, 229.5), Vector3(126, .6, 252)],
	["furniture_back", "", Vector3(136, 1.8, 251), Vector3(116, .6, 230)],
	["furniture_west", "", Vector3(116, 1.8, 251), Vector3(134, .6, 232)],
	["clothing_in", "", Vector3(-131.6, 1.7, 164), Vector3(-143, .6, 164)],
	["clothing_back", "", Vector3(-143, 1.7, 159.5), Vector3(-131, .6, 168)],
	["electronics_in", "", Vector3(127.6, 1.7, 137), Vector3(140, .6, 137)],
	["sports_in", "", Vector3(96, 1.7, 232.3), Vector3(96, .6, 252)],
	["super_in", "", Vector3(-135.4, 1.7, 126), Vector3(-150, .8, 126)],
	["super_back", "", Vector3(-156, 1.8, 116), Vector3(-137, .8, 136)],
	["hospital_lobby", "", Vector3(65, 1.8, 223.6), Vector3(65, .8, 250)],
	["hospital_waiting", "Buildings/Hospital/Floor1/Room1/Chair2", Vector3(2.2, 1.6, 2.7), Vector3(.4, .55, 0)],
	["hospital_f2", "", Vector3(65, 7.3, 224), Vector3(65, 6.2, 250)],
	["hospital_office", "Buildings/Hospital/Floor3/Room4/Desk", Vector3(2.2, 1.7, -3), Vector3(0, .6, -.6)],
	["warehouse_reception", "", Vector3(-51.5, 1.6, 228.5), Vector3(-56, .6, 232)],
	["mystery_hall", "", Vector3(117.6, 2.0, 82), Vector3(130, 1.2, 82)],
	["mystery_rear", "", Vector3(140, 2.1, 90), Vector3(125, 1.0, 80)],
	["chapel", "", Vector3(-79, 1.8, 170.5), Vector3(-79, 1.2, 182)],
	["barn", "", Vector3(66, 1.7, 84), Vector3(66, 1.0, 76)],
	["school_hall", SCHOOL, Vector3(0, 1.7, -11.3), Vector3(0, 1.4, 6)],
	["school_library", SCHOOL, Vector3(3.2, 1.7, -10.8), Vector3(24, .8, -2)],
	["school_computers", SCHOOL, Vector3(13.5, 1.7, -1), Vector3(22, .8, 6)],
	["school_class", SCHOOL, Vector3(-3, 1.8, 4), Vector3(-16, .9, -7)],
	["school_craft", SCHOOL, Vector3(-15, 1.8, 3.5), Vector3(-26, .8, -8)],
	["school_reading", SCHOOL, Vector3(21.5, 1.8, 10.2), Vector3(21.5, 1.0, 23)],
	["school_music", SCHOOL, Vector3(-15, 1.8, 10), Vector3(-26, .9, 20)],
	["school_canteen", SCHOOL, Vector3(-11, 2.0, 29), Vector3(8, .8, 42)],
	["school_nurse", SCHOOL, Vector3(16.5, 1.8, 25.5), Vector3(26, .9, 31)],
	["home_living", HOUSE, Vector3(3.4, 1.8, 14.5), Vector3(-3.5, .6, 2)],
	["home_living2", HOUSE, Vector3(-4.2, 1.8, -1.5), Vector3(4, .6, 14)],
	["home_kitchen", HOUSE, Vector3(5.2, 1.8, 1), Vector3(14, .7, 10)],
	["home_dining", HOUSE, Vector3(14.5, 1.8, 13), Vector3(5, .6, 0)],
	["home_study", "RelocatedSites/Home/Study chair", Vector3(1.9, 1.6, 2.2), Vector3(-.1, .6, -.6)],
	["home_bed", HOUSE, Vector3(-5.8, 1.8, 7), Vector3(-10.5, .6, 14)],
	["home_bed2", HOUSE, Vector3(-3.4, 1.8, -8), Vector3(-10.5, .6, -11)],
	["home_east", HOUSE, Vector3(24.8, 1.8, 13), Vector3(16, .6, 0)],
	["front_school", "", Vector3(10, 3, 205), Vector3(10, 3, 222)],
	["front_school_far", "", Vector3(24, 6, 190), Vector3(10, 3, 224)],
	["front_bakery", "", Vector3(110, 2.5, 166), Vector3(126, 2.5, 166)],
	["front_taqueria", "", Vector3(-61, 2.5, 58), Vector3(-61, 2.5, 42)],
	["front_burger", "", Vector3(-86, 2.5, 60), Vector3(-86, 2.5, 40)],
	["front_airport", "", Vector3(-96, 4, 212), Vector3(-96, 4, 240)],
	["front_alta", "", Vector3(-37, 2.5, 60), Vector3(-37, 2.5, 42)],
	["front_bank", "", Vector3(108, 2.5, 108), Vector3(126, 2.6, 108)],
	["front_police", "", Vector3(-120, 2.5, 80), Vector3(-139, 2.6, 80)],
	["front_warehouse", "", Vector3(-43, 3, 199), Vector3(-43, 3, 220)],
	["front_home", "", Vector3(3, 3, 66), Vector3(3, 3, 46)],
	["front_furniture", "", Vector3(126, 2.5, 211), Vector3(126, 2.5, 228)],
	["front_clothing", "", Vector3(-114, 2.5, 164), Vector3(-130, 2.5, 164)],
]
var out := ""
var tag := "before"

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func run() -> void:
	var only := PackedStringArray()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="): out = arg.substr(4)
		if arg.begins_with("tag="): tag = arg.substr(4)
		if arg.begins_with("only="): only = arg.substr(5).split(",")
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(120)
	var town: Node3D = game.apartment
	var camera := Camera3D.new()
	camera.near = .05
	camera.far = 400
	camera.fov = 68
	game.add_child(camera)
	game.day_night.pause()
	game.day_night.set_time(11 * 60)
	game.hud.hide()
	game.interaction.set_physics_process(false)
	game.player.visible = false
	game.player.set_physics_process(false)
	for v in VIEWS:
		if not only.is_empty() and not Array(only).any(func(p): return v[0].begins_with(p)): continue
		var node: Node3D = town if v[1] == "" else town.get_node_or_null(v[1])
		if node == null:
			print("VIEW %s: no node %s" % [v[0], v[1]])
			continue
		game.player.global_position = node.to_global(v[2]) - Vector3.UP * 1.6
		camera.current = true
		camera.look_at_from_position(node.to_global(v[2]), node.to_global(v[3]))
		await frames(90)
		# Draws even while another window covers this one; several times, because a building and its
		# far stand-in swap (visibility_parent) one drawn frame after the camera has jumped.
		for i in 6: RenderingServer.force_draw(false)
		var image := root.get_texture().get_image()
		image.convert(Image.FORMAT_RGB8)
		image.save_jpg("%s/%s_%s.jpg" % [out, tag, v[0]], .85)
		print("VIEW %s: draws %d, triangles %d" % [v[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	print("CAPTURE DONE")
	quit()
