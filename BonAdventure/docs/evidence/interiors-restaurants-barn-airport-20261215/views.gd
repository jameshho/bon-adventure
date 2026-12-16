extends SceneTree
## Views for the interior and outside-wall finish of Alta Cocina, Pizza and Burger, the taquería,
## the farm barn and the airport terminal with its tower (15 Dec 2026): the same cameras before
## and after, at eye level, plus one picture per building from straight above (an orthographic
## camera under the ceiling, north up, so +X, west, is on the left).
## HOME=<scratch>/home VT_FOCUS=restaurants,burger,taqueria,barn,airport VT_SPAWN=none \
##   VT_VIEWS_TAG=<before|after> godot --path . --audio-driver Dummy \
##   --script res://docs/evidence/interiors-restaurants-barn-airport-20261215/views.gd
## Saves <tag>_<name>.jpg into this folder. VT_VIEWS_ONLY=<prefix,prefix> limits the views;
## VT_VIEWS_SHEETS=<folder outside the project> also saves contact sheets of six views there.
const OUT := "res://docs/evidence/interiors-restaurants-barn-airport-20261215"
const SIZE := Vector2i(960, 600)
## name, eye, look-at (town coordinates: the Apartment's, +X west, +Z north), hour (0 = 11:00)
const VIEWS := [
	# Alta Cocina (dining room x -51.7..-22.3, z 26.2..41.7; kitchen x -51.7..-36, z 18..26)
	["alta_from_door", Vector3(-37, 1.5, 40.9), Vector3(-37, 1.3, 27)],
	["alta_from_east_corner", Vector3(-23.3, 1.9, 27.2), Vector3(-45, 1.0, 40)],
	["alta_from_west_corner", Vector3(-50.6, 1.9, 27.4), Vector3(-28, 1.0, 40)],
	["alta_bar", Vector3(-36, 1.6, 34), Vector3(-28, 1.5, 26)],
	["alta_front_wall", Vector3(-37, 1.7, 28), Vector3(-42, 2.2, 41.7)],
	["alta_kitchen_a", Vector3(-40.3, 1.7, 25.2), Vector3(-49, 1.2, 19)],
	["alta_kitchen_b", Vector3(-50.6, 1.7, 19.3), Vector3(-38, 1.0, 25)],
	# Pizza and Burger (dining x -101..-85, z 32..42; kitchen wing x -85..-71, z 24..42)
	["burger_from_door", Vector3(-89, 1.5, 41.2), Vector3(-93, 1.1, 33)],
	["burger_from_east_corner", Vector3(-100.2, 1.8, 33), Vector3(-80, 1.0, 40)],
	["burger_counter", Vector3(-90, 1.6, 38), Vector3(-78, 1.3, 31)],
	["burger_from_west_corner", Vector3(-72, 1.8, 41), Vector3(-90, 1.0, 33)],
	["burger_kitchen", Vector3(-72.2, 1.8, 25), Vector3(-84, 1.0, 34)],
	# Taquería (x -67.4..-54.6, z 26.1..41.9)
	["taqueria_from_door", Vector3(-61, 1.5, 41.0), Vector3(-61, 1.2, 28)],
	["taqueria_from_east_corner", Vector3(-55.4, 1.8, 27), Vector3(-66, 1.0, 40)],
	["taqueria_from_west_corner", Vector3(-66.6, 1.8, 27), Vector3(-56, 1.0, 40)],
	["taqueria_to_door", Vector3(-61, 1.7, 30.5), Vector3(-61, 1.6, 42)],
	# Farm barn (x 60..72, z 75.5..84.5, door on the north wall) and the hen house
	["barn_to_door", Vector3(66, 1.6, 76.1), Vector3(66, 2.0, 84)],
	["barn_from_east_corner", Vector3(60.8, 1.8, 83.6), Vector3(71, 1.5, 76)],
	["barn_from_west_corner", Vector3(71.2, 1.8, 83.6), Vector3(61, 1.5, 76)],
	["barn_rear_wall", Vector3(66.6, 1.7, 80.8), Vector3(66.6, 1.6, 75)],
	["barn_loft", Vector3(60.9, 4.7, 83.6), Vector3(70, 4.0, 79)],
	["barn_hen_house", Vector3(81.8, 1.6, 74.2), Vector3(88.6, 1.2, 78.6)],
	# Airport terminal (x -113..-79, z 236..254, door on the south wall)
	["terminal_from_door", Vector3(-96, 1.6, 237.4), Vector3(-96, 1.6, 253)],
	["terminal_from_ne_corner", Vector3(-80.2, 2.2, 252.8), Vector3(-104, 1.0, 238)],
	["terminal_from_nw_corner", Vector3(-111.8, 2.2, 252.8), Vector3(-90, 1.0, 238)],
	["terminal_from_se_corner", Vector3(-80.2, 2.0, 237.2), Vector3(-104, 1.2, 252)],
	["terminal_from_sw_corner", Vector3(-111.8, 2.0, 237.2), Vector3(-90, 1.2, 252)],
	["terminal_waiting", Vector3(-96, 1.7, 246), Vector3(-88, 1.0, 241)],
	["terminal_front_wall", Vector3(-96, 1.8, 250), Vector3(-102, 2.5, 236)],
	# Control tower (x -75..-67, z 245..253; cabin floor y 22)
	["tower_ground", Vector3(-74, 1.6, 246), Vector3(-68.5, 1.6, 252)],
	["tower_ground_back", Vector3(-68, 1.6, 252.4), Vector3(-74, 1.4, 246)],
	["tower_lobby_a", Vector3(-71.2, 1.7, 249.4), Vector3(-67.5, 1.0, 245.5)],
	["tower_lobby_b", Vector3(-67.4, 1.7, 249.4), Vector3(-70.5, 1.0, 245.3)],
	["terminal_trolleys", Vector3(-96.5, 1.7, 240.0), Vector3(-92.6, 0.7, 236.6)],
	["tower_cabin_a", Vector3(-74.4, 23.6, 245.6), Vector3(-68, 23.0, 252)],
	["tower_cabin_b", Vector3(-67.6, 23.6, 252.4), Vector3(-74, 23.0, 246)],
	# Outside walls
	["out_alta_rear", Vector3(-30, 5, 6), Vector3(-38, 2, 22), 14],
	["out_alta_east", Vector3(-8, 3, 30), Vector3(-22, 2.5, 33), 14],
	["out_alta_kitchen_corner", Vector3(-28, 3, 14), Vector3(-37, 2, 24), 14],
	["out_alley_alta_taqueria", Vector3(-53.2, 1.6, 47), Vector3(-53.2, 1.8, 26), 14],
	["out_taqueria_rear", Vector3(-61, 4, 14), Vector3(-61, 2, 26), 14],
	["out_alley_taqueria_burger", Vector3(-69.2, 1.6, 47), Vector3(-69.2, 1.8, 24), 14],
	["out_burger_rear", Vector3(-96, 5, 18), Vector3(-88, 2, 30), 14],
	["out_burger_kitchen_rear", Vector3(-72, 4, 12), Vector3(-79, 2, 24), 14],
	["out_burger_east", Vector3(-113, 3, 36), Vector3(-101, 2, 37), 14],
	["out_terminal_rear", Vector3(-96, 7, 276), Vector3(-96, 3, 254), 14],
	["out_terminal_west", Vector3(-128, 5, 252), Vector3(-113, 3, 245), 14],
	["out_terminal_east_tower", Vector3(-70, 5, 228), Vector3(-76, 4, 248), 14],
	["out_tower_rear", Vector3(-62, 6, 268), Vector3(-72, 5, 253), 14],
	["out_barn_rear", Vector3(62, 4, 62), Vector3(66, 3, 75), 14],
	["out_barn_east", Vector3(48, 4, 76), Vector3(60, 3, 80), 14],
	["out_barn_west", Vector3(78, 3, 70), Vector3(72, 3, 79), 14],
]
## name, centre (town x, camera y, town z), depth along Z shown, width / depth of the picture
const PLANS := [
	["alta_plan", Vector3(-37, 5.2, 30), 26.0, 1.3],
	["alta_kitchen_plan", Vector3(-43.9, 4.0, 22.1), 8.6, 1.9],
	["tower_lobby_plan", Vector3(-69.3, 5.0, 247.4), 5.2, 1.0],
	["burger_plan", Vector3(-86, 3.9, 33), 20.0, 1.65],
	["taqueria_plan", Vector3(-61, 4.2, 34), 17.5, 0.85],
	["barn_plan", Vector3(66, 2.8, 80), 10.5, 1.3],
	["terminal_plan", Vector3(-96, 6.3, 245), 19.5, 1.85],
	["tower_cabin_plan", Vector3(-71, 25.6, 249), 16.0, 1.0],
]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var tag := OS.get_environment("VT_VIEWS_TAG")
	if tag == "":
		tag = "after"
	var only := OS.get_environment("VT_VIEWS_ONLY").split(",", false)
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	var town: Node3D = main.get_node("Apartment")
	var ends := Time.get_ticks_msec() + 180000
	while not main.pending_units.is_empty() and Time.get_ticks_msec() < ends:
		await process_frame
	for i in 20:
		await process_frame
	main.day_night.set_time(11.0 * 60.0)
	main.day_night.pause()
	main.player.visible = false
	var view := SubViewport.new()
	view.size = SIZE
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	view.world_3d = root.world_3d
	root.add_child(view)
	var cam := Camera3D.new()
	cam.fov = 70.0
	view.add_child(cam)
	cam.current = true
	var sheets := OS.get_environment("VT_VIEWS_SHEETS")
	var sheet: Image = null
	var on_sheet := 0
	var sheet_no := 0
	var taken := 0
	var hour := 11.0
	for v in VIEWS:
		if not _wanted(v[0], only):
			continue
		var want: float = v[3] if v.size() > 3 else 11.0
		if want != hour:
			hour = want
			main.day_night.set_time(hour * 60.0)
		cam.look_at_from_position(town.to_global(v[1]), town.to_global(v[2]), Vector3.UP)
		for i in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := view.get_texture().get_image()
		image.save_jpg(ProjectSettings.globalize_path("%s/%s_%s.jpg" % [OUT, tag, v[0]]), 0.8)
		taken += 1
		print("view ", v[0])
		if sheets != "":
			if sheet == null:
				sheet = Image.create(SIZE.x * 2, SIZE.y * 3, false, Image.FORMAT_RGB8)
			image.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(image, Rect2i(Vector2i.ZERO, SIZE), Vector2i((on_sheet % 2) * SIZE.x, (on_sheet / 2) * SIZE.y))
			on_sheet += 1
			if on_sheet == 6:
				sheet_no += 1
				sheet.save_jpg("%s/%s_sheet_%d.jpg" % [sheets, tag, sheet_no], 0.8)
				sheet = null
				on_sheet = 0
	if sheet != null:
		sheet_no += 1
		sheet.save_jpg("%s/%s_sheet_%d.jpg" % [sheets, tag, sheet_no], 0.8)
	main.day_night.set_time(11.0 * 60.0)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.05
	cam.far = 40.0
	var north := town.global_basis.z.normalized()
	for p in PLANS:
		if not _wanted(p[0], only):
			continue
		view.size = Vector2i(int(900 * p[3]), 900)
		cam.size = p[2] * town.global_basis.get_scale().x
		var at: Vector3 = p[1]
		cam.look_at_from_position(town.to_global(at), town.to_global(Vector3(at.x, at.y - 10.0, at.z)), north)
		for i in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var top := view.get_texture().get_image()
		top.save_jpg(ProjectSettings.globalize_path("%s/%s_%s.jpg" % [OUT, tag, p[0]]), 0.8)
		if sheets != "":
			top.save_jpg("%s/%s_%s.jpg" % [sheets, tag, p[0]], 0.8)
		taken += 1
		print("plan ", p[0])
	print("INTERIOR VIEWS (%s): %d pictures" % [tag, taken])
	quit(0)

func _wanted(title: String, only: PackedStringArray) -> bool:
	if only.is_empty():
		return true
	for prefix in only:
		if title.begins_with(prefix):
			return true
	return false
