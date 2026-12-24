extends SceneTree
## Boston garden (23 Dec 2026, README.md here): fixed cameras in the park.
## horizon. Copied from road-lines-20261216/capture.gd: fixed cameras at 2 pm with the clock paused; each
## view prints a "VIEW" line with its draw calls and triangles (10-frame mean). plan=1: maps from above.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_PHONE=1 godot --path . --audio-driver Dummy \
##     --resolution 1400x800 --script res://docs/evidence/boston-garden-20261223/capture.gd -- prefix=before out=<folder>
const RenderCulling := preload("res://scripts/world/render_culling.gd")
var folder := "res://docs/evidence/boston-garden-20261223/"
const EYE := 1.7 / 1.3
## view -> [eye (town x, y, z), target (town)]. The town has +X west and +Z north.
const VIEWS := {
	"gate": [Vector3(97.5, EYE, 139), Vector3(53, 2.6, 139)],
	"gate-high": [Vector3(104, 9, 139), Vector3(60, 1.0, 139)],
	"beds": [Vector3(88, EYE, 136.5), Vector3(70, 0.9, 143)],
	"fountain-n": [Vector3(68, EYE, 146.5), Vector3(77, 0.9, 153)],
	"fountain-s": [Vector3(88.5, EYE, 131), Vector3(77, 0.9, 125)],
	"plaza": [Vector3(66, EYE, 136.5), Vector3(53, 2.4, 139)],
	"tutorial": [Vector3(61.5, EYE, 139), Vector3(53, 2.4, 139)],
	"picnic": [Vector3(63, EYE, 142), Vector3(56, 1.0, 144)],
	"axis-east": [Vector3(44, EYE, 139), Vector3(0, 1.6, 139)],
	"axis-west": [Vector3(5, EYE, 139), Vector3(53, 2.6, 139)],
	"cross-n": [Vector3(53, EYE, 164), Vector3(53, 2.0, 139)],
	"cross-s": [Vector3(53, EYE, 114), Vector3(53, 2.0, 139)],
	"walk-nw": [Vector3(66, EYE, 163.5), Vector3(36, 1.4, 164)],
	"walk-sw": [Vector3(70, EYE, 116), Vector3(36, 1.2, 111)],
	"lagoon-w": [Vector3(9, EYE, 124), Vector3(8, 1.2, 158)],
	"lagoon-s": [Vector3(8, EYE, 97), Vector3(-20, 0.6, 118)],
	"lagoon-e": [Vector3(-50, EYE, 112), Vector3(-34, 1.0, 134)],
	"dock": [Vector3(-54, EYE, 127), Vector3(-38, 0.8, 130)],
	"bridge": [Vector3(-10, 4.2, 139), Vector3(53, 1.0, 139)],
	"north-gate": [Vector3(20, EYE, 191), Vector3(10, 1.0, 160)],
	"south-gate": [Vector3(-22, EYE, 74), Vector3(-14, 1.0, 98)],
	"sw-gate": [Vector3(25, EYE, 74), Vector3(28, 1.2, 112)],
	"east-lawn": [Vector3(-60, EYE, 150), Vector3(-90, 1.4, 160)],
	"east-gate": [Vector3(-104, EYE, 139), Vector3(-66, 1.4, 148)],
	"aerial": [Vector3(112, 42, 100), Vector3(40, 0, 143)],
	"willow-bridge": [Vector3(13, EYE, 142.5), Vector3(-2, 2.4, 146)],
	"willow-dock": [Vector3(-49.6, EYE, 109), Vector3(-43, 2.0, 125)],
	"willow-water": [Vector3(-19, 3.4, 139), Vector3(4, 2.0, 129)],
	"fountain-near": [Vector3(85.6, EYE, 144.6), Vector3(79, 1.0, 150.5)],
	"statue-front-right": [Vector3(63.2, EYE, 148.6), Vector3(53, 4.2, 139)],
	"statue-side": [Vector3(54, EYE, 152.5), Vector3(53.4, 3.6, 139)],
	"statue-bench": [Vector3(66.5, 1.3, 152.0), Vector3(53, 3.4, 139)],
	"flowers": [Vector3(66.2, EYE, 146.8), Vector3(71, 0.4, 144.4)],
}
## Straight-down maps: centre (town x, z); each covers 200 x 150 town units at 4:3.
const PLANS := {"plan": Vector2(-4, 133)}

var game
var town: Node3D
var camera: Camera3D
var prefix := "view"
var pictures := true

func _initialize(): run.call_deferred()

func settle(frames: int) -> void:
	for i in range(frames):
		await process_frame

func shoot(view: String) -> void:
	await settle(30)
	var draws := 0.0
	var triangles := 0.0
	for i in 10:
		await process_frame
		draws += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		triangles += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print("VIEW %s %s: %.0f draws, %.0f triangles" % [prefix, view, draws / 10.0, triangles / 10.0])
	if not pictures:
		return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_jpg(ProjectSettings.globalize_path(folder + "%s-%s.jpg" % [prefix, view]), 0.85)

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	var plan := false
	var only := ""
	var hour := 14.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("prefix="):
			prefix = arg.substr(7)
		elif arg == "plan=1":
			plan = true
		elif arg.begins_with("hour="):
			hour = float(arg.substr(5))
		elif arg.begins_with("out="):
			folder = arg.substr(4) + "/"
		elif arg == "pictures=0":
			pictures = false
		elif arg.begins_with("only="):
			only = arg.substr(5)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	while game.get("indoor_visibility") == null:
		await process_frame
	await settle(120)
	game.player.set_physics_process(false)
	game.player.visible = false
	game.interaction.set_physics_process(false)
	game.day_night.set_time(int(hour * 60))
	game.day_night.pause()
	game.hud.hide()
	town = game.apartment
	camera = Camera3D.new()
	camera.near = 0.05
	camera.fov = 62.0
	game.add_child(camera)
	camera.current = true
	if plan:
		# From above everything is far away: draw it all, whatever its range.
		for node in town.find_children("*", "GeometryInstance3D", true, false): node.visibility_range_end = 0.0
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = 132.0 * 1.3
		camera.far = 400.0
		camera.environment = Environment.new()
		camera.environment.background_mode = Environment.BG_COLOR
		camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		camera.environment.ambient_light_color = Color.WHITE
		camera.environment.ambient_light_energy = 0.6
		for x in (range(-180, 181, 20) if OS.get_environment("LABELS") == "1" else []):
			for z in range(0, 301, 20):
				var label := Label3D.new()
				label.text = "+%d,%d" % [x, z]
				label.font_size = 96
				label.pixel_size = 0.03
				label.modulate = Color.BLACK
				label.outline_modulate = Color.WHITE
				label.outline_size = 24
				label.no_depth_test = true
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
				label.rotation = Vector3(-PI / 2, PI, 0)
				game.add_child(label)
				label.global_position = town.to_global(Vector3(x, 60, z))
		for view in PLANS:
			var c: Vector2 = PLANS[view]
			camera.global_transform = Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)), town.to_global(Vector3(c.x, 150, c.y)))
			await shoot(view)
	else:
		camera.far = RenderCulling.view_distance()
		if prefix.begins_with("clear"):
			game.day_night.set_process(false)
		for view in VIEWS:
			if only != "" and not view in only.split(","):
				continue
			camera.global_position = town.to_global(VIEWS[view][0])
			camera.look_at(town.to_global(VIEWS[view][1]))
			await shoot(view)
	print("OUTDOOR capture done")
	quit(0)
