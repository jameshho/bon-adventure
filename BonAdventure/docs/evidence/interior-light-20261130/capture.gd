extends SceneTree
## Indoor fill at the user's four screenshot spots (30 Nov 2026; scripts/world/day_night.gd
## _fit_room()). Needs a window; writes sheet.png into this folder (overwrites it).
## Rows: hospital stairs (looking up the first flight), chapel nave from the door, chapel door
## from above the aisle (the garden outside must stay night), pizzeria counter and kitchen.
## Columns: 21:00, 23:00, 12:00. The player is parked (hidden) under the camera, so the fill is
## measured from there. Isolated HOME (README):
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --audio-driver Dummy --path . --resolution 1200x900 --script res://docs/evidence/interior-light-20261130/capture.gd
const FOLDER := "res://docs/evidence/interior-light-20261130/"
const TILE := Vector2i(480, 360)

var game
var camera: Camera3D

func _initialize(): run.call_deferred()

func frame_image() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func settle(frames: int) -> void:
	for i in range(frames):
		await process_frame

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 40: await process_frame
	var cycle = game.day_night
	cycle.pause()
	var town: Node3D = game.apartment
	var chapel := town.get_node("RelocatedSites/Chapel") as Node3D
	var burger := town.get_node("Restaurants/Burger") as Node3D
	game.player.set_physics_process(false)
	game.player.visible = false
	game.interaction.set_physics_process(false)
	game.hud.hide()
	camera = Camera3D.new()
	camera.near = 0.05
	game.add_child(camera)
	camera.current = true
	# [label, site, eye, target, player (site), fov]
	var views := [
		["hospital stairs", game, Vector3(73.0, 3.4, 303.5), Vector3(88.0, 5.0, 303.5), Vector3(74.0, 0.0, 296.0), 70.0],
		["chapel nave", chapel, Vector3(43.2, 2.4, 70.2), Vector3(51.0, 1.6, 81.0), Vector3(46.5, 0.1, 70.5), 72.0],
		["chapel door", chapel, Vector3(46.5, 4.6, 76.0), Vector3(46.5, 1.2, 69.0), Vector3(46.5, 0.1, 74.0), 72.0],
		["pizzeria counter", burger, Vector3(-2.0, 2.6, -6.0), Vector3(-8.0, 1.4, 3.0), Vector3(5.0, 0.1, -3.0), 72.0],
	]
	var out := Image.create(TILE.x * 3, TILE.y * views.size(), false, Image.FORMAT_RGB8)
	for r in views.size():
		var view: Array = views[r]
		var site: Node3D = view[1]
		# The player walks in where the user's fill went wrong; the camera then looks around.
		game.player.global_position = site.to_global(view[4])
		await settle(30)
		camera.fov = view[5]
		camera.global_position = site.to_global(view[2])
		camera.look_at(site.to_global(view[3]))
		for c in 3:
			cycle.set_time([21.0, 23.0, 12.0][c] * 60.0)
			await settle(70)
			var img: Image = await frame_image()
			img.convert(Image.FORMAT_RGB8)
			img.resize(TILE.x, TILE.y, Image.INTERPOLATE_BILINEAR)
			out.blit_rect(img, Rect2i(Vector2i.ZERO, TILE), Vector2i(c * TILE.x, r * TILE.y))
			var boxes := []
			for probe in cycle.room_probes:
				if probe.visible:
					boxes.append("%s %s" % [probe.global_position.snapped(Vector3.ONE * 0.1), probe.size.snapped(Vector3.ONE * 0.1)])
			print("CAPTURE %s %02d:00 indoor %.2f, fill boxes %s" % [view[0], [21, 23, 12][c], cycle.indoor, boxes])
	out.save_png(FOLDER + "sheet.png")
	print("CAPTURE done")
	quit()
