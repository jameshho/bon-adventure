extends SceneTree
## Hospital side windows seen from afar (16 Dec 2026, docs/evidence/hospital-far-20261216/NOTES.md).
## Adapted from ../cleanup-pizza-hospital-20261216/capture.gd. For each view: the town as the game
## draws it at 14:00, the camera at the given distance from the window face; a second frame with the
## camera moved 4 cm sideways (z-fighting shows as speckles that change between the two), saved as
## <prefix>-<view>.jpg (the pair side by side, left = A, right = moved). Prints draw calls and
## whether the far stand-in or the near unit is drawn at that camera.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy \
##     --resolution 960x640 --script res://docs/evidence/hospital-far-20261216/capture.gd -- prefix=desk [only=east,front] [dist=45,60]
## VT_PHONE=1 gives the phone ranges (shell hands over at 75 m). standin=1 draws only the
## hospital stand-in, fog off. Distances in the names are town metres (world = town x 1.3).
const FOLDER := "res://docs/evidence/hospital-far-20261216/"
var distances := [15, 30, 45, 60, 90, 130, 160]

var game
var town: Node3D
var camera: Camera3D
var prefix := "view"

func _initialize(): run.call_deferred()

func frame(eye: Vector3, target: Vector3) -> Image:
	camera.global_position = town.to_global(eye)
	camera.look_at(town.to_global(target))
	for i in 14:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img

func far_state(eye: Vector3) -> String:
	var fars := town.find_children("Far stand-in", "GeometryInstance3D", true, false)
	for far: GeometryInstance3D in fars:
		if not String(far.get_path()).contains("Hospital"):
			continue
		var d := far.global_transform * far.get_aabb().get_center()
		var dist := town.to_global(eye).distance_to(d)
		return "stand-in at %.0f m (swap %.0f m): %s" % [dist, far.visibility_range_begin, "FAR BLOCK" if dist > far.visibility_range_begin else "near unit"]
	return "no hospital stand-in"

func shot(name: String, eye: Vector3, target: Vector3) -> void:
	var a := await frame(eye, target)
	var info := "draws %d" % RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var side := (target - eye).cross(Vector3.UP).normalized() * 0.04
	var b := await frame(eye + side, target + side)
	var sheet := Image.create(a.get_width() * 2, a.get_height(), false, Image.FORMAT_RGB8)
	sheet.blit_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i.ZERO)
	sheet.blit_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(a.get_width(), 0))
	sheet.save_jpg(ProjectSettings.globalize_path(FOLDER + "%s-%s.jpg" % [prefix, name]), 0.9)
	print("FAR %s %s: %s, %s" % [prefix, name, info, far_state(eye)])

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	var only := []
	var extra := []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("prefix="):
			prefix = arg.substr(7)
		elif arg.begins_with("only="):
			only = Array(arg.substr(5).split(","))
		elif arg.begins_with("dist="):
			distances = Array(arg.substr(5).split_floats(",")).map(func(x): return int(x))
		elif arg.begins_with("view="):
			extra.append(arg.substr(5))
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 5:
		await process_frame
	var old_far := root.get_viewport().get_camera_3d().far if root.get_viewport().get_camera_3d() else 400.0
	game.player.set_physics_process(false)
	game.player.visible = false
	game.player.global_position = Vector3(0, 400, 0)
	game.interaction.set_physics_process(false)
	town = game.apartment
	camera = Camera3D.new()
	camera.near = 0.05
	camera.far = old_far
	camera.fov = 62.0
	game.add_child(camera)
	camera.current = true
	print("FAR camera far %.0f" % old_far)
	game.day_night.pause()
	game.day_night.set_time(14 * 60)
	game.hud.hide()
	# The side panes (town boxes), as side_windows found them.
	var hospital := town.get_node_or_null("Buildings/Hospital")
	if hospital:
		for g in hospital.find_children("Glass*", "MeshInstance3D", true, false):
			var box: AABB = town.global_transform.affine_inverse() * g.global_transform * (g as MeshInstance3D).get_aabb()
			if box.size.x < 0.2 and box.size.z > 3.0:
				print("FAR pane %s x %.2f z %.2f..%.2f y %.2f..%.2f range %.0f..%.0f parent %s" % [g.name, box.get_center().x, box.position.z, box.end.z, box.position.y, box.end.y, g.visibility_range_begin, g.visibility_range_end, g.visibility_parent])
	# standin=1: the hospital's far stand-in drawn alone at every distance (no fog), to see what
	# shows after the swap.
	if OS.get_cmdline_user_args().has("standin=1"):
		for env: WorldEnvironment in root.find_children("*", "WorldEnvironment", true, false):
			env.environment.fog_enabled = false
		for far: GeometryInstance3D in town.find_children("Far stand-in", "GeometryInstance3D", true, false):
			if String(far.get_path()).contains("Hospital"):
				far.visibility_range_begin = 0.0
				for node in far.get_meta("hlod_linked", []):
					if is_instance_valid(node):
						(node as Node3D).visible = false
				print("FAR stand-in town box %s" % [town.global_transform.affine_inverse() * far.global_transform * far.get_aabb()])
	for spec in extra:
		var parts: PackedStringArray = spec.split(":")
		var e := parts[1].split_floats(",")
		var t := parts[2].split_floats(",")
		await shot(parts[0], Vector3(e[0], e[1], e[2]), Vector3(t[0], t[1], t[2]))
	if extra.is_empty():
		for d in distances:
			# East face (x = 56), square on from the open side, eye at street camera height.
			if only.is_empty() or only.has("east"):
				await shot("east-%d" % d, Vector3(56.0 - d, 3.0, 236.0), Vector3(56.0, 7.0, 237.0))
			# Front-east corner from the front road: east face at a grazing angle.
			if only.is_empty() or only.has("front"):
				await shot("front-%d" % d, Vector3(56.0 - d * 0.5, 3.0, 221.0 - d * 0.87), Vector3(60.0, 7.0, 230.0))
			# Rear-west corner from the back road: west face (x = 74) past the annex.
			if only.is_empty() or only.has("west"):
				await shot("west-%d" % d, Vector3(74.0 + d * 0.3, 3.0, 253.0 + d * 0.95), Vector3(72.0, 7.0, 246.0))
	print("FAR done")
	quit(0)
