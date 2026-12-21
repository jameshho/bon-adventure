extends SceneTree
## Every school room, the playground, the front and the plan from above, for the school refresh
## (school.gd step school_refresh, 21 Dec 2026). The "before" pictures lack mural, music_wall and
## library_nook, and their front view stood farther back.
## HOME=<scratch>/home VT_FOCUS=school VT_SPAWN=none VT_VIEWS_TAG=after godot --path . \
##   --audio-driver Dummy --script res://docs/evidence/school-refresh-20261221/views.gd
const OUT := "res://docs/evidence/school-refresh-20261221"
const SIZE := Vector2i(960, 600)
## name, eye (school-local), look-at (school-local); +x is west (left when facing the back)
const VIEWS := [
	["hall", Vector3(0, 1.7, -11.3), Vector3(0, 1.6, 6)],
	["library", Vector3(3.2, 1.7, -10.8), Vector3(24, 1.0, -2)],
	["computers", Vector3(13.5, 1.7, -1), Vector3(22, 0.9, 6)],
	["reading_room", Vector3(21.5, 1.8, 10.2), Vector3(21.5, 1.2, 23)],
	["classroom", Vector3(-3, 1.8, 4), Vector3(-16, 1.0, -7)],
	["craft", Vector3(-15, 1.8, 3.5), Vector3(-26, 0.9, -8)],
	["corridor", Vector3(1, 1.8, 7.3), Vector3(-26, 1.3, 7.3)],
	["corridor_west", Vector3(-1, 1.8, 7.3), Vector3(16, 1.3, 7.3)],
	["music", Vector3(-15, 1.8, 10), Vector3(-26, 1.0, 20)],
	["playground", Vector3(0, 2.2, 10.5), Vector3(0, 1.0, 28)],
	["playground_side", Vector3(-10, 3.2, 12), Vector3(10, 0.6, 24)],
	["canteen", Vector3(-11, 2.0, 29), Vector3(8, 1.0, 42)],
	["canteen_back", Vector3(10, 2.0, 43), Vector3(-6, 1.0, 30)],
	["nurse", Vector3(16.5, 1.8, 25.5), Vector3(26, 1.0, 31)],
	["restrooms", Vector3(16.5, 1.8, 35), Vector3(26, 1.0, 41)],
	["sports", Vector3(-14.5, 2.2, 30), Vector3(-25, 1.4, 50)],
	["pool", Vector3(-10, 2.6, 47), Vector3(12, 0.5, 56)],
	["front", Vector3(3, 3.2, -31), Vector3(0, 3.0, -12)],
	["mural", Vector3(4, 2.2, 14), Vector3(-13, 2.4, 17)],
	["music_wall", Vector3(-21.5, 1.8, 20.5), Vector3(-14, 1.0, 13)],
	["library_nook", Vector3(12.5, 1.9, -11), Vector3(5, .7, -6.5)],
]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var tag := OS.get_environment("VT_VIEWS_TAG")
	if tag == "":
		tag = "after"
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.disable_3d = true   # only the picture view draws
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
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
		for i in 4:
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
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var top := view.get_texture().get_image()
	top.save_jpg(ProjectSettings.globalize_path("%s/%s_plan_top.jpg" % [OUT, tag]), 0.8)
	if sheets != "":
		top.save_jpg("%s/%s_plan_top.jpg" % [sheets, tag], 0.8)
	print("SCHOOL INTERIOR VIEWS (%s): %d views and the plan" % [tag, VIEWS.size()])
	quit(0)
