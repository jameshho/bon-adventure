extends SceneTree
## Shop exteriors made consistent (15 Dec 2026, docs/evidence/exterior-shops-20261215/NOTES.md):
## the supermarket, electronics, sports, clothing, furniture and bakery units from the street at
## noon, at eye level in front of the door and from a raised three-quarter view, as the native game
## draws them (every unit loaded, static batching on). Needs a window; writes
## <prefix>-<unit>-eye.jpg, <prefix>-<unit>-34.jpg and <prefix>-sheet.jpg into this folder.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy \
##     --always-on-top --resolution 1200x800 \
##     --script res://docs/evidence/exterior-shops-20261215/capture.gd -- prefix=before
const ModularTown := preload("res://scripts/world/modular_town.gd")
const FOLDER := "res://docs/evidence/exterior-shops-20261215/"
const UNITS := ["supermarket", "electronics", "sports", "clothing", "furniture", "bakery"]
const TILE := Vector2i(480, 320)

var game
var camera: Camera3D

func _initialize(): run.call_deferred()

func settle(frames: int) -> void:
	for i in range(frames):
		await process_frame

func frame_image() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

## Door (town coords), outward direction (town x, z) and the building's footprint (town x0 z0 x1 z1).
func layout(town: Node3D, unit: String) -> Dictionary:
	var entry: Dictionary = ModularTown.registry()[unit]
	if entry.has("closed"):
		var door: Dictionary = entry.closed.entrances[0]
		var b: Array = entry.closed.inside[0]
		return {"door": Vector3(door.at[0], 0, door.at[2]), "out": Vector3(door.facing[0], 0, door.facing[1]),
			"size": maxf(b[2] - b[0], b[3] - b[1])}
	# Furniture: store-local front z -14.5, walls x +-12 (scripts/buildings/furniture.gd).
	var store: Node3D = ModularTown.building(town, unit, 1)
	var to_town := town.global_transform.affine_inverse() * store.global_transform
	var door: Vector3 = to_town * Vector3(0, 0, -14.5)
	var out: Vector3 = (to_town.basis * Vector3(0, 0, -1))
	out.y = 0
	return {"door": Vector3(door.x, 0, door.z), "out": out.normalized(), "size": 24.0 * 1.3 / 1.3}

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	var prefix := "view"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("prefix="):
			prefix = arg.substr(7)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await settle(5)
	game.player.set_physics_process(false)
	game.player.visible = false
	game.interaction.set_physics_process(false)
	camera = Camera3D.new()
	camera.near = 0.05
	camera.fov = 62.0
	game.add_child(camera)
	camera.current = true
	game.day_night.pause()
	game.day_night.set_time(12 * 60)
	game.hud.hide()
	var town: Node3D = game.apartment
	var tiles := []
	for unit in UNITS:
		var l := layout(town, unit)
		var xf: Transform3D = town.global_transform
		var size: float = l.size
		# Eye level: a player's eye (1.7 m) on the approach, far enough to see the whole front.
		var views := {
			"eye": [l.out * (size * 0.62 + 4.0), 1.7 / 1.3, 2.2],
			"34": [l.out.rotated(Vector3.UP, 0.75) * (size * 0.95 + 6.0), 8.0, 1.5],
		}
		for view in views:
			var v: Array = views[view]
			var from: Vector3 = l.door + v[0] + Vector3(0, v[1], 0)
			var look: Vector3 = l.door - l.out * (size * 0.25) + Vector3(0, v[2], 0)
			camera.global_position = xf * from
			camera.look_at(xf * look)
			await settle(14)
			var img := await frame_image()
			img.convert(Image.FORMAT_RGB8)
			img.save_jpg(ProjectSettings.globalize_path(FOLDER + "%s-%s-%s.jpg" % [prefix, unit, view]), 0.85)
			img.resize(TILE.x, TILE.y, Image.INTERPOLATE_BILINEAR)
			tiles.append(img)
		print("EXTSHOPS %s door %s out %s" % [unit, l.door, l.out])
	var sheet := Image.create(TILE.x * 2, TILE.y * (tiles.size() / 2), false, Image.FORMAT_RGB8)
	for i in range(tiles.size()):
		sheet.blit_rect(tiles[i], Rect2i(Vector2i.ZERO, TILE), Vector2i((i % 2) * TILE.x, (i / 2) * TILE.y))
	sheet.save_jpg(ProjectSettings.globalize_path(FOLDER + prefix + "-sheet.jpg"), 0.85)
	print("EXTSHOPS done")
	quit(0)
