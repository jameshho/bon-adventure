extends SceneTree
## Eye-level views of the school after step open_plan (15 Dec 2026): the library (bottom-left corner
## of the plan), the classroom through its glass, the music room and the open cafeteria.
## HOME=<scratch>/home VT_FOCUS=school VT_SPAWN=none godot --path . --audio-driver Dummy \
##   --always-on-top --script res://docs/evidence/school-open-plan-20261215/views.gd
const OUT := "res://docs/evidence/school-open-plan-20261215"
## name, eye (school-local), look-at (school-local)
const VIEWS := [
	["library_from_hall", Vector3(0.5, 1.6, -6.2), Vector3(20, 1.0, 2)],
	["library_from_east", Vector3(26, 2.2, -11), Vector3(8, 0.5, 4)],
	["library_from_reading_room", Vector3(21, 2.0, 22), Vector3(14, 0.5, -6)],
	["classroom_from_corridor", Vector3(-14, 1.6, 7.6), Vector3(-6, 0.8, -6)],
	["classroom_from_hall", Vector3(1.2, 1.6, -9.5), Vector3(-10, 1.0, -6)],
	["music_room", Vector3(-14.5, 2.0, 10), Vector3(-24, 0.8, 18)],
	["cafeteria_from_playground", Vector3(0, 1.6, 22), Vector3(0, 1.2, 38)],
	["pool_openings", Vector3(-4, 1.6, 36), Vector3(-2, 1.2, 50)],
]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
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
	view.size = Vector2i(1280, 800)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	view.world_3d = root.world_3d
	root.add_child(view)
	var cam := Camera3D.new()
	cam.fov = 70.0
	view.add_child(cam)
	cam.current = true
	for v in VIEWS:
		cam.look_at_from_position(school.to_global(v[1]), school.to_global(v[2]), Vector3.UP)
		for i in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		view.get_texture().get_image().save_jpg(ProjectSettings.globalize_path(OUT + "/" + v[0] + ".jpg"), 0.75)
		print("view ", v[0])
	print("SCHOOL VIEWS: done")
	quit(0)
