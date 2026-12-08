extends SceneTree
## Phone lag round 11 (7 Dec 2026): the four fixed looks from three street views and the
## supermarket inside, with or without the phone settings. Needs a window; isolated HOME (README).
##   VT_SHEET=desktop godot --path . --audio-driver Dummy --resolution 1200x900 --script res://docs/evidence/phone-lag-round11-20261207/capture.gd
##   VT_PHONE=1 VT_SHEET=phone ... (with an override.cfg holding
##   rendering/shading/overrides/force_vertex_shading=true to see the phones' vertex shading natively)
## Writes sheet-<VT_SHEET>.png here: rows street, aerial, garden, supermarket; columns the looks.
const ModularTown := preload("res://scripts/world/modular_town.gd")
const RenderCulling := preload("res://scripts/world/render_culling.gd")
const FOLDER := "res://docs/evidence/phone-lag-round11-20261207/"
const TILE := Vector2i(360, 270)

var game
var camera: Camera3D

func _initialize(): run.call_deferred()

func frame_image() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func settle(frames: int) -> void:
	for i in range(frames):
		await process_frame

func aim(site: Node3D, eye: Vector3, target: Vector3, fov: float) -> void:
	camera.fov = fov
	camera.global_position = site.to_global(eye)
	camera.look_at(site.to_global(target))
	game.player.global_position = camera.global_position - Vector3(0, 1.6, 0)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.player.set_physics_process(false)
	game.player.visible = false
	game.interaction.set_physics_process(false)
	camera = Camera3D.new()
	game.add_child(camera)
	camera.current = true
	camera.far = RenderCulling.view_distance()
	var cycle = game.day_night
	cycle.pause()
	game.hud.hide()
	var town: Node3D = game.apartment
	var market := ModularTown.building(town, "supermarket")
	var views := [
		[town, Vector3(0, 2.5, 198), Vector3(0, 2.8, 223), 65.0],
		[town, Vector3(38, 30, 185), Vector3(0, 2, 229), 62.0],
		[town, Vector3(-65, 16, 115), Vector3(-20, 1, 139), 70.0],
		[market, Vector3(-28.3, 2.5, 42), Vector3(-37, 1.5, 48), 76.0],
	]
	var out := Image.create(TILE.x * cycle.looks.size(), TILE.y * views.size(), false, Image.FORMAT_RGB8)
	for r in views.size():
		var view: Array = views[r]
		aim(view[0], view[1], view[2], view[3])
		await settle(20)
		for c in cycle.looks.size():
			cycle.set_time(cycle.looks[c] * 60.0)
			await settle(40 if r == 3 else 4)
			var img: Image = await frame_image()
			img.convert(Image.FORMAT_RGB8)
			img.resize(TILE.x, TILE.y, Image.INTERPOLATE_BILINEAR)
			out.blit_rect(img, Rect2i(Vector2i.ZERO, TILE), Vector2i(c * TILE.x, r * TILE.y))
	var lights := 0
	for light in root.find_children("*", "Light3D", true, false):
		if light.is_visible_in_tree() and not light is DirectionalLight3D:
			lights += 1
	print("ROUND11: phone=%s fps cap %d physics %d Hz far %.0f msaa %d tonemap %d adjust %s visible local lights %d" % [RenderCulling.is_phone(), Engine.max_fps, Engine.physics_ticks_per_second, camera.far, get_root().msaa_3d, cycle.environment.tonemap_mode, cycle.environment.adjustment_enabled, lights])
	out.save_png(FOLDER + "sheet-%s.png" % OS.get_environment("VT_SHEET"))
	quit(0)
