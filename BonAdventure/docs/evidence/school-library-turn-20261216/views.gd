extends SceneTree
## Views of the turned library, the family board and classroom glass, the school front and the bus
## stop (school.gd steps library_turn, family_board_glass, bus_stop_seat; 16 Dec 2026). Same camera
## code as ../school-interior-20261215/views.gd.
## HOME=<scratch>/home VT_FOCUS=school VT_SPAWN=none VT_VIEWS_TAG=after godot --path . \
##   --audio-driver Dummy --script res://docs/evidence/school-library-turn-20261216/views.gd
const OUT := "res://docs/evidence/school-library-turn-20261216"
const SIZE := Vector2i(960, 600)
## name, eye (school-local), look-at (school-local); +x is west (left when facing the back)
const VIEWS := [
	["hall_from_front_door", Vector3(0, 1.6, -11.3), Vector3(18, 1.0, -1)],
	["library_from_entrance", Vector3(3.2, 1.7, -10.8), Vector3(24, 1.0, -2)],
	["library_desk_and_rosa", Vector3(14, 1.7, -8.5), Vector3(26, 1.2, -4)],
	["library_from_back_left", Vector3(26, 2.2, 1.5), Vector3(6, 0.6, -9)],
	["library_from_above", Vector3(14, 5.6, -11.5), Vector3(19, 0, -2)],
	["computer_lab", Vector3(13.5, 1.7, -1), Vector3(22, 0.9, 6)],
	["reading_room", Vector3(21.5, 1.8, 10.2), Vector3(21.5, 1.2, 23)],
	["reading_room_back", Vector3(21, 2.0, 22.5), Vector3(19, 0.6, 9)],
	["family_board_in_library", Vector3(11, 1.7, 0.5), Vector3(2, 2.3, 0)],
	["classroom_glass_from_hall", Vector3(1.2, 1.7, -8), Vector3(-4, 1.8, 1)],
	["classroom_glass_from_classroom", Vector3(-9, 1.7, -1), Vector3(-2, 2.4, 1)],
	["front_outside_library", Vector3(20, 2.0, -38), Vector3(20, 2.0, -12)],
	["front_outside_wide", Vector3(2, 4.0, -50), Vector3(4, 2.0, -12)],
	["bus_stop", Vector3(-16.5, 1.6, -31.5), Vector3(-20, 0.8, -26.7)],
	["bus_stop_side", Vector3(-24.5, 1.3, -29.5), Vector3(-20, 0.7, -26.7)],
]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var tag := OS.get_environment("VT_VIEWS_TAG")
	if tag == "":
		tag = "after"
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
	var school: Node3D = town.get_node("Buildings/School")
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
	for v in VIEWS:
		cam.look_at_from_position(school.to_global(v[1]), school.to_global(v[2]), Vector3.UP)
		for i in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := view.get_texture().get_image()
		image.save_jpg(ProjectSettings.globalize_path("%s/%s_%s.jpg" % [OUT, tag, v[0]]), 0.8)
		print("view ", v[0])
		if sheets != "":
			if sheet == null:
				sheet = Image.create(SIZE.x * 2, SIZE.y * 3, false, Image.FORMAT_RGB8)
			image.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(image, Rect2i(Vector2i.ZERO, SIZE), Vector2i((on_sheet % 2) * SIZE.x, (on_sheet / 2) * SIZE.y))
			on_sheet += 1
			if on_sheet == 6 or v == VIEWS[-1]:
				sheet_no += 1
				sheet.save_jpg("%s/%s_sheet_%d.jpg" % [sheets, tag, sheet_no], 0.8)
				sheet = null
				on_sheet = 0
	# From above: an orthographic camera below the ceilings, north up (+X, west, on the left).
	view.size = Vector2i(1100, 1460)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = 73.0 * school.global_basis.get_scale().x
	cam.near = 0.05
	cam.far = 30.0
	var north := school.global_basis.z.normalized()
	cam.look_at_from_position(school.to_global(Vector3(0, 3.4, 24.1)), school.to_global(Vector3(0, 0, 24.1)), north)
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	var top := view.get_texture().get_image()
	top.save_jpg(ProjectSettings.globalize_path("%s/%s_plan_top.jpg" % [OUT, tag]), 0.8)
	if sheets != "":
		top.save_jpg("%s/%s_plan_top.jpg" % [sheets, tag], 0.8)
	print("SCHOOL INTERIOR VIEWS (%s): %d views and the plan" % [tag, VIEWS.size()])
	quit(0)
