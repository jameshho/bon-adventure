extends SceneTree
## Views of every school room for the interior finish (step `interior_finish`, 15 Dec 2026): the
## same cameras before and after, at eye level, plus one picture from straight above (a camera
## 3.4 m up looking down, so ceilings and wall tops are not drawn).
## HOME=<scratch>/home VT_FOCUS=school VT_SPAWN=none VT_VIEWS_TAG=<before|after> godot --path . \
##   --audio-driver Dummy --always-on-top --script res://docs/evidence/school-interior-20261215/views.gd
## Saves <tag>_<name>.jpg into this folder. VT_VIEWS_SHEETS=<folder outside the project> also saves
## contact sheets of six views there, for a quick look.
const OUT := "res://docs/evidence/school-interior-20261215"
const SIZE := Vector2i(960, 600)
## name, eye (school-local), look-at (school-local)
const VIEWS := [
	["hall_from_front_door", Vector3(0, 1.6, -11.3), Vector3(0, 1.3, 6)],
	["library_from_east", Vector3(26, 2.2, -11), Vector3(8, 0.5, 4)],
	["library_from_hall_door", Vector3(2.6, 1.6, -6.2), Vector3(20, 1.0, 0)],
	["library_story_corner_sign", Vector3(21, 1.7, 1.5), Vector3(24.5, 2.4, 10)],
	["library_reading_room", Vector3(21.5, 1.8, 7.5), Vector3(21.5, 1.3, 22)],
	["library_reading_room_back", Vector3(21, 2.0, 22), Vector3(14, 0.5, -6)],
	["classroom_from_hall_door", Vector3(-2.6, 1.7, -10.6), Vector3(-9, 1.0, 3)],
	["classroom_from_board", Vector3(-10.6, 1.8, 4.6), Vector3(-4, 1.0, -8)],
	["craft_corner", Vector3(-13, 1.8, 4.6), Vector3(-24, 0.8, -8)],
	["classroom_sign_from_craft_corner", Vector3(-20, 1.6, 1.5), Vector3(-20, 3.0, 5.7)],
	["corridor", Vector3(-26.5, 1.6, 7.3), Vector3(0, 1.4, 7.3)],
	["music_room", Vector3(-14.5, 2.0, 10), Vector3(-24, 0.8, 18)],
	["courtyard_to_nurse", Vector3(2, 1.7, 14), Vector3(15, 2.0, 30)],
	["nurse", Vector3(16.6, 1.8, 25.2), Vector3(25, 0.8, 31)],
	["restrooms", Vector3(16.6, 1.8, 33.6), Vector3(25, 0.8, 42)],
	["canteen", Vector3(-11.5, 1.8, 33.5), Vector3(8, 1.0, 42)],
	["canteen_from_playground", Vector3(0, 1.6, 22), Vector3(0, 1.2, 38)],
	["sports_hall", Vector3(-14.5, 2.0, 24), Vector3(-22, 1.0, 50)],
	["pool_hall", Vector3(-12, 2.2, 45.5), Vector3(14, 0.5, 58)],
	["pool_hall_to_canteen", Vector3(12, 1.8, 58), Vector3(4, 2.0, 44)],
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
