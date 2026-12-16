extends SceneTree
## Sides and backs of the buildings (15 Dec 2026, docs/evidence/cleanup-pizza-hospital-20261216/NOTES.md):
## for each unit the two side walls, the back and the two rear corners at 14:00, as the native
## game draws them (the unit fully loaded). Needs a window. Writes <prefix>-<unit>.jpg (a sheet:
## left side, back, right side on top; rear-left corner, rear-right corner, front approach below)
## into this folder, and prints the draw calls and triangles of each view.
##   HOME=<scratch>/home VT_FOCUS=<units, comma separated> VT_SPAWN=none godot --path . \
##     --audio-driver Dummy --always-on-top --resolution 960x640 \
##     --script res://docs/evidence/cleanup-pizza-hospital-20261216/capture.gd -- prefix=before [units=a,b]
## Extra single views: view=<name>:<ex>,<ey>,<ez>:<tx>,<ty>,<tz> (town coordinates), saved as
## <prefix>-<name>.jpg.
const FOLDER := "res://docs/evidence/cleanup-pizza-hospital-20261216/"
## unit -> [footprint x0, z0, x1, z1 (town), height, outward direction of the front (x, z)]
const UNITS := {
	"home": [-8.0, 22.0, 20.0, 45.0, 7.0, 0, 1],
	"supermarket": [-159.1, 112.9, -133.0, 139.1, 6.2, 1, 0],
	"sports": [88.9, 229.8, 103.1, 254.15, 5.0, 0, -1],
	"clothing": [-144.7, 158.3, -129.3, 169.7, 5.6, 1, 0],
	"electronics": [125.2, 131.1, 140.8, 142.9, 5.7, -1, 0],
	"furniture": [113.9, 227.4, 138.1, 253.65, 5.7, 0, -1],
	"bakery": [126.0, 158.85, 148.1, 173.15, 5.0, -1, 0],
	"bank": [126.2, 101.86, 150.06, 114.14, 6.0, -1, 0],
	"police": [-161.15, 69.86, -138.5, 90.14, 6.0, 1, 0],
	"hospital": [50.3, 220.85, 81.15, 253.25, 18.3, 0, -1],
	"warehouse": [-58.07, 220.76, -27.93, 235.34, 9.0, 0, -1],
	"mystery": [116.0, 70.0, 146.0, 94.0, 8.0, -1, 0],
	"chapel": [-88.5, 168.8, -72.9, 183.4, 8.0, 0, -1],
}
## Sides with a neighbour close by (unit -> side -> clear gap): seen along the wall from the rear
## corner instead of square on.
const ALLEYS := {
	"sports": {"left": 10.7, "right": 7.7},
	"furniture": {"right": 10.7},
	"bank": {"left": 7.8},
	"mystery": {"right": 7.8},
	"hospital": {"left": 7.7},
}
const TILE := Vector2i(640, 427)

var game
var town: Node3D
var camera: Camera3D
var prefix := "view"

func _initialize(): run.call_deferred()

func shot(eye: Vector3, target: Vector3, label: String) -> Image:
	camera.global_position = town.to_global(eye)
	camera.look_at(town.to_global(target))
	for i in 14:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	print("SIDES %s %s: draws %d, triangles %d" % [prefix, label,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	return img

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	var only := []
	var extra := []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("prefix="):
			prefix = arg.substr(7)
		elif arg.begins_with("units="):
			only = Array(arg.substr(6).split(","))
		elif arg.begins_with("view="):
			extra.append(arg.substr(5))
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
	for spec in extra:
		var parts: PackedStringArray = spec.split(":")
		var e := parts[1].split_floats(",")
		var t := parts[2].split_floats(",")
		var img := await shot(Vector3(e[0], e[1], e[2]), Vector3(t[0], t[1], t[2]), parts[0])
		img.save_jpg(ProjectSettings.globalize_path(FOLDER + "%s-%s.jpg" % [prefix, parts[0]]), 0.88)
	for unit in UNITS:
		if (not only.is_empty() and not only.has(unit)) or (only.is_empty() and not extra.is_empty()):
			continue
		var u: Array = UNITS[unit]
		var c := Vector3((u[0] + u[2]) * 0.5, 0, (u[1] + u[3]) * 0.5)
		var half := Vector3((u[2] - u[0]) * 0.5, 0, (u[3] - u[1]) * 0.5)
		var h: float = u[4]
		var out := Vector3(u[5], 0, u[6])
		var left := out.cross(Vector3.UP)   # the building's left for someone facing its front
		var depth: float = absf(half.dot(out.abs()))
		var width: float = absf(half.dot(left.abs()))
		var views := []
		for side in [[left, depth, width, "left"], [-out, width, depth, "back"], [-left, depth, width, "right"]]:
			var d: Vector3 = side[0]
			var away: float = clampf(maxf(side[1] * 1.25, h * 1.25), 9.0, 34.0)
			if ALLEYS.get(unit, {}).has(side[3]):
				var gap: float = ALLEYS[unit][side[3]]
				views.append([c + d * (side[2] + gap * 0.62) - out * (depth + 7.0) + Vector3.UP * 2.6, c + d * side[2] + out * depth * 0.2 + Vector3.UP * minf(h, 6.0) * 0.4, side[3]])
			else:
				views.append([c + d * (side[2] + away) + Vector3.UP * 3.2, c + d * side[2] + Vector3.UP * h * 0.42, side[3]])
		for corner in [[left, "rear-left"], [-left, "rear-right"]]:
			var d: Vector3 = (corner[0] as Vector3) * (width + maxf(width, h) * 0.9 + 5.0) - out * (depth + maxf(depth, h) * 0.9 + 5.0)
			views.append([c + d + Vector3.UP * (h * 0.6 + 4.0), c + Vector3.UP * h * 0.4, corner[1]])
		views.append([c + out * (depth + clampf(maxf(width * 1.25, h * 1.25), 9.0, 34.0)) + left * 2.0 + Vector3.UP * 1.3, c + out * depth + Vector3.UP * h * 0.45, "front"])
		var sheet := Image.create(TILE.x * 3, TILE.y * 2, false, Image.FORMAT_RGB8)
		for i in views.size():
			var img := await shot(views[i][0], views[i][1], "%s %s" % [unit, views[i][2]])
			img.resize(TILE.x, TILE.y, Image.INTERPOLATE_BILINEAR)
			sheet.blit_rect(img, Rect2i(Vector2i.ZERO, TILE), Vector2i((i % 3) * TILE.x, (i / 3) * TILE.y))
		sheet.save_jpg(ProjectSettings.globalize_path(FOLDER + "%s-%s.jpg" % [prefix, unit]), 0.86)
	print("SIDES done")
	quit(0)
