extends SceneTree
## Outdoors round (23 Dec 2026, README.md here): blue street iron, lemon trees, wildflowers and the
## horizon. Copied from road-lines-20261216/capture.gd: fixed cameras at 2 pm with the clock paused; each
## view prints a "VIEW" line with its draw calls and triangles (10-frame mean). plan=1: maps from above.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_PHONE=1 godot --path . --audio-driver Dummy \
##     --resolution 1400x800 --script res://docs/evidence/outdoors-20261223/capture.gd -- prefix=before out=<folder>
const RenderCulling := preload("res://scripts/world/render_culling.gd")
var folder := "res://docs/evidence/outdoors-20261223/"
const EYE := 1.7 / 1.3
## view -> [eye (town x, y, z), target (town)]. The town has +X west and +Z north.
const VIEWS := {
	"beach": [Vector3(12, EYE, 9), Vector3(12, 1.2, -13)],
	"home-street": [Vector3(-22, EYE, 58), Vector3(24, 1.6, 56)],
	"bank-lot": [Vector3(112, EYE, 178), Vector3(124, 1.8, 160)],
	"shops-west": [Vector3(109.5, EYE, 150), Vector3(124, 2.0, 120)],
	"taqueria-lot": [Vector3(-52, EYE, 55), Vector3(-58, 1.8, 40)],
	"police-lot": [Vector3(-118.5, EYE, 100), Vector3(-136, 2.0, 80)],
	"sports-lot": [Vector3(84, EYE, 207), Vector3(118, 2.0, 224)],
	"barn-lawn": [Vector3(92, EYE, 66), Vector3(70, 1.0, 78)],
	"south-west-lawn": [Vector3(60, EYE, 55), Vector3(62, 0.6, 38)],
	"zoo-gate": [Vector3(-78, EYE, 104), Vector3(-78, 1.8, 124)],
	"north-street": [Vector3(30, EYE, 206.5), Vector3(75, 2.5, 214)],
	"farm-lawn": [Vector3(31, EYE, 74.5), Vector3(46, 0.8, 90)],
	"school-lot": [Vector3(4, EYE, 205), Vector3(12, 1.8, 220)],
	"furniture-lot": [Vector3(126, EYE, 212), Vector3(120, 1.6, 226)],
	"shop-gap": [Vector3(120, EYE, 150), Vector3(138, 0.6, 152)],
	"south-east-lawn": [Vector3(-106, EYE, 55), Vector3(-122, 0.6, 44)],
	"bank-front": [Vector3(114, EYE, 122), Vector3(126, 1.6, 114)],
	"alta-cocina": [Vector3(-32, EYE, 56), Vector3(-29, 1.8, 40)],
	"lemon-close": [Vector3(-54.4, EYE, 47.4), Vector3(-56.2, 1.2, 44.2)],
	"high": [Vector3(20, 45, 60), Vector3(20, 38, -20)],
	"home-lawn": [Vector3(36, EYE, 57), Vector3(48, 0.6, 42)],
}
## Straight-down maps: centre (town x, z); each covers 200 x 150 town units at 4:3.
const PLANS := {"plan-ne": Vector2(-85, 225), "plan-nw": Vector2(85, 225), "plan-se": Vector2(-85, 75), "plan-sw": Vector2(85, 75)}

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
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = 150.0 * 1.3
		camera.far = 400.0
		camera.environment = Environment.new()
		camera.environment.background_mode = Environment.BG_COLOR
		camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		camera.environment.ambient_light_color = Color.WHITE
		camera.environment.ambient_light_energy = 0.6
		for x in range(-180, 181, 20):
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
		for view in VIEWS:
			if only != "" and not view.begins_with(only):
				continue
			camera.global_position = town.to_global(VIEWS[view][0])
			camera.look_at(town.to_global(VIEWS[view][1]))
			await shoot(view)
	print("OUTDOOR capture done")
	quit(0)
