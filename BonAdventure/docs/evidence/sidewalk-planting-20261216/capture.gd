extends SceneTree
## Hedges and shrubs along the sidewalks (16 Dec 2026, docs/evidence/sidewalk-planting-20261216/NOTES.md),
## copied from the road-lines capture (16 Dec): the same fixed cameras plus five road views,
## before and after the base steps of this pass, at 2 pm with
## the clock paused, as the native game draws them (every unit loaded, static batching on). Walking
## views stand at a player's eye height on the streets; "air" views are raised three-quarter views
## of each district; "plan" views (argument plan=1) are straight-down maps with a 20-unit grid of
## town coordinates. Each view prints a "VIEW" line with its draw calls and triangles (10-frame
## mean). Needs a window; writes <prefix>-<view>.jpg into this folder.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy \
##     --always-on-top --resolution 1400x800 \
##     --script res://docs/evidence/sidewalk-planting-20261216/capture.gd -- prefix=before
## Phone settings for the numbers: add VT_PHONE=1 and prefix=phone-before (pictures=0 skips the files).
const RenderCulling := preload("res://scripts/world/render_culling.gd")
const FOLDER := "res://docs/evidence/sidewalk-planting-20261216/"
const EYE := 1.7 / 1.3
## view -> [eye (town x, y, z), target (town)]. The town has +X west and +Z north.
const VIEWS := {
	# Walking height.
	"walk-shops-west": [Vector3(109.5, EYE, 150), Vector3(124, 2.0, 120)],
	"walk-bakery-lot": [Vector3(112, EYE, 178), Vector3(124, 1.8, 160)],
	"walk-north-street": [Vector3(30, EYE, 206.5), Vector3(75, 2.5, 214)],
	"walk-school-front": [Vector3(-8, EYE, 203), Vector3(12, 2.0, 222)],
	"walk-warehouse-airport": [Vector3(-28, EYE, 206), Vector3(-70, 2.0, 222)],
	"walk-furniture-sports": [Vector3(84, EYE, 207), Vector3(118, 2.0, 224)],
	"walk-east-shops": [Vector3(-118.5, EYE, 140), Vector3(-134, 2.0, 122)],
	"walk-clothing": [Vector3(-116, EYE, 178), Vector3(-131, 2.0, 162)],
	"walk-police": [Vector3(-118.5, EYE, 100), Vector3(-136, 2.0, 80)],
	"walk-restaurants": [Vector3(-22, EYE, 58), Vector3(-62, 2.0, 44)],
	"walk-home-street": [Vector3(30, EYE, 58.5), Vector3(4, 2.0, 46)],
	"walk-burger": [Vector3(-70, EYE, 58), Vector3(-90, 2.0, 42)],
	# Raised three-quarter views.
	"air-west-shops": [Vector3(96, 16, 158), Vector3(126, 0, 132)],
	"air-bakery": [Vector3(98, 16, 186), Vector3(124, 0, 164)],
	"air-north-west": [Vector3(92, 16, 192), Vector3(116, 0, 224)],
	"air-hospital-school": [Vector3(36, 18, 186), Vector3(40, 0, 220)],
	"air-warehouse-airport": [Vector3(-40, 18, 186), Vector3(-62, 0, 222)],
	"air-east-shops": [Vector3(-100, 16, 150), Vector3(-132, 0, 132)],
	"air-clothing": [Vector3(-100, 16, 186), Vector3(-128, 0, 164)],
	"air-police": [Vector3(-100, 16, 104), Vector3(-134, 0, 84)],
	"air-restaurants": [Vector3(-46, 18, 82), Vector3(-56, 0, 44)],
	"air-home": [Vector3(36, 16, 78), Vector3(10, 0, 46)],
	"air-south-west-lawn": [Vector3(60, 18, 84), Vector3(80, 0, 40)],
	"air-mystery-bank": [Vector3(96, 16, 76), Vector3(124, 0, 98)],
	# Road close-ups (16 Dec): a crossing, drive mouths, a straight and the clothing lot edge.
	"road-north-crossing": [Vector3(84, EYE, 198), Vector3(56, 0.0, 200)],
	"road-east-drives": [Vector3(101, EYE, 152), Vector3(104, 0.0, 126)],
	"road-air-east": [Vector3(88, 9, 150), Vector3(104, 0, 132)],
	"road-clothing-edge": [Vector3(-111, EYE, 186), Vector3(-118, 0.0, 160)],
	"road-air-south": [Vector3(24, 9, 64), Vector3(2, 0, 54)],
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
	img.save_jpg(ProjectSettings.globalize_path(FOLDER + "%s-%s.jpg" % [prefix, view]), 0.85)

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	var plan := false
	var gazebo := false
	var only := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("prefix="):
			prefix = arg.substr(7)
		elif arg == "plan=1":
			plan = true
		elif arg == "gazebo=1":
			gazebo = true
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
	game.day_night.set_time(14 * 60)
	game.day_night.pause()
	game.hud.hide()
	town = game.apartment
	camera = Camera3D.new()
	camera.near = 0.05
	camera.fov = 62.0
	game.add_child(camera)
	camera.current = true
	if gazebo:
		# Gazebo roof (the same folder's NOTES.md): cameras relative to the gazebo's centre.
		camera.far = RenderCulling.view_distance()
		var deck: Node3D = town.get_node("RelocatedSites/Gazebo/Gazebo deck").get_child(0)
		var centre: Vector3 = town.to_local(deck.global_position)
		centre.y = 0.0
		print("GAZEBO centre (town) ", centre)
		var shots := {
			"gazebo-walk": [Vector3(8.5, EYE, -6.0), Vector3(0, 2.6, 0)],
			"gazebo-walk-north": [Vector3(-3.0, EYE, 10.0), Vector3(0, 2.8, 0)],
			"gazebo-air": [Vector3(9.0, 8.0, 8.0), Vector3(0, 2.6, 0)],
			"gazebo-eave": [Vector3(5.6, 2.2, 2.4), Vector3(0, 3.6, 0)],
			"gazebo-under": [Vector3(1.4, EYE, -1.2), Vector3(-1.5, 4.2, 1.5)],
		}
		for view in shots:
			camera.global_position = town.to_global(centre + shots[view][0])
			camera.look_at(town.to_global(centre + shots[view][1]))
			await shoot(view)
		print("OUTDOOR capture done")
		quit(0)
		return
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
