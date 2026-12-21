extends SceneTree
## The sculpted sheep on the farm (base step sheep_sculpted_walks, 21 Dec 2026): checks that it
## has the word, the rig, the display height and really walks, and saves farm.jpg (four moments).
##   HOME=<scratch>/home VT_FOCUS=barn VT_SPAWN=none godot --path . --audio-driver Dummy \
##     --script res://docs/evidence/sheep-in-game-20261221/farm.gd
const OUT := "res://docs/evidence/sheep-in-game-20261221/farm.jpg"
const Animals := preload("res://scripts/world/park_animals.gd")
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func check(label: String, ok: bool) -> void:
	failed += int(not ok)
	print("PASS " if ok else "FAIL ", label)

func run() -> void:
	root.disable_3d = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 40:
		await process_frame
	main.day_night.set_time(11.0 * 60.0)
	main.day_night.pause()
	main.player.visible = false
	var zoo: Node3D = main.get_node("Apartment/ParkZoo")
	var sheep: Node3D = zoo.get_node("Sheep")
	var rig := sheep.get_node("ClaySheep")
	var animator := rig.get_node("ClayAnimator")
	var box: AABB = sheep.call("_visible_bounds")
	check("word is sheep", str(sheep.get_meta("word_key")) == "sheep")
	check("rigged and in the blink group", rig.is_in_group("clay_animals") and rig.has_node("Head/LeftEye"))
	check("display height %.3f" % (box.size.y * sheep.scale.y), absf(box.size.y * sheep.scale.y - Animals.display_height("Sheep", zoo.global_basis.get_scale().y)) < .02)
	check("home kept", (sheep.get("home") as Vector3).distance_to(Vector3(76.5, .124, 85.28)) < .1)
	var view := SubViewport.new()
	view.size = Vector2i(960, 600)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	view.world_3d = root.world_3d
	root.add_child(view)
	var cam := Camera3D.new()
	cam.fov = 40.0
	view.add_child(cam)
	cam.current = true
	# Stand the player near by: far animals rest.
	main.player.global_position = sheep.global_position + Vector3(4, .5, 0)
	var sheet := Image.create(1920, 1200, false, Image.FORMAT_RGB8)
	var start := sheep.global_position
	var most := 0.0
	var moved := 0.0
	var shots := 0
	var until := Time.get_ticks_msec() + 30000
	var next := 0
	while Time.get_ticks_msec() < until and (shots < 4 or most < .5):
		await process_frame
		most = maxf(most, animator.walk)
		moved = maxf(moved, start.distance_to(sheep.global_position))
		var due: bool = shots < 2 or animator.walk > .6 or Time.get_ticks_msec() > until - 4000
		if shots < 4 and due and Time.get_ticks_msec() > next:
			var forward := -sheep.global_basis.z.normalized()
			var side := sheep.global_basis.x.normalized()
			# The model is turned round inside its mover: look from every side in turn.
			var from: Vector3 = [forward * 3.6 + side * 1.8, -forward * 3.6 + side * 1.8, side * 4.0, -side * 4.0][shots]
			var mid := sheep.global_position + Vector3(0, .75, 0)
			cam.look_at_from_position(mid + from + Vector3(0, .7, 0), mid)
			for i in 3:
				await process_frame
			await RenderingServer.frame_post_draw
			var image := view.get_texture().get_image()
			image.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(image, Rect2i(0, 0, 960, 600), Vector2i((shots % 2) * 960, (shots / 2) * 600))
			shots += 1
			next = Time.get_ticks_msec() + 700
	check("walks: legs %.2f, moved %.2f m" % [most, moved], most > .5 and moved > .2)
	sheet.save_jpg(ProjectSettings.globalize_path(OUT), .85)
	print("SHEEP FARM: %d failed" % failed)
	quit(failed)
