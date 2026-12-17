extends SceneTree
## Town pass d (base unit) views (16 Dec 2026, NOTES.md here): single
## views at 14:00 with the whole town loaded. Needs a window.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy \
##     --always-on-top --resolution 1280x800 \
##     --script res://docs/evidence/town-pass-d-20261216/capture.gd -- prefix=before \
##     view=<name>:<ex>,<ey>,<ez>:<tx>,<ty>,<tz> [view=...]   (town coordinates)
## Writes <prefix>-<name>.jpg into this folder.
const FOLDER := "res://docs/evidence/town-pass-d-20261216/"

var game
var town: Node3D
var camera: Camera3D

func _initialize(): run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	var prefix := "view"
	var views := []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("prefix="):
			prefix = arg.substr(7)
		elif arg.begins_with("view="):
			views.append(arg.substr(5))
		elif arg.begins_with("views="):
			for line in FileAccess.get_file_as_string(arg.substr(6)).split("\n"):
				if line.strip_edges() != "" and not line.begins_with("#"):
					views.append(line.strip_edges())
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 5:
		await process_frame
	game.player.set_physics_process(false)
	game.player.visible = false
	game.player.global_position = Vector3(0, 400, 0)
	game.interaction.set_physics_process(false)
	town = game.apartment
	camera = Camera3D.new()
	camera.near = 0.05
	camera.far = 400.0
	camera.fov = 62.0
	game.add_child(camera)
	camera.current = true
	game.day_night.pause()
	game.day_night.set_time(14 * 60)
	game.hud.hide()
	for spec in views:
		var parts: PackedStringArray = spec.split(":")
		var e := parts[1].split_floats(",")
		var t := parts[2].split_floats(",")
		camera.global_position = town.to_global(Vector3(e[0], e[1], e[2]))
		camera.look_at(town.to_global(Vector3(t[0], t[1], t[2])))
		for i in 14:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		if img.get_width() > 960:
			img.resize(960, img.get_height() * 960 / img.get_width(), Image.INTERPOLATE_LANCZOS)
		img.save_jpg(ProjectSettings.globalize_path(FOLDER + "%s-%s.jpg" % [prefix, parts[0]]), 0.85)
		print("CAPTURED %s-%s" % [prefix, parts[0]])
	quit()
