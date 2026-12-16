extends SceneTree
## Exterior views of the civic buildings (15 Dec 2026, docs/evidence/exterior-civic-20261215):
## hospital, police, bank, warehouse and airport. For each: an eye-level view of the front (the
## side named in FRONT) and a 3/4 view from above the front-left corner; with "all" as the second
## argument also the other three sides and corners (for the audit). 2 pm, clock paused. Saved as
## user://civic_<tag>_<unit>_<view>.png in the isolated HOME; "VIEW" lines give the draw calls.
## HOME=<scratch>/home VT_FOCUS=hospital,police,bank,warehouse,airport VT_SPAWN=none godot --path . \
##   --audio-driver Dummy --always-on-top --resolution 1560x720 \
##   --script res://docs/evidence/exterior-civic-20261215/views.gd -- before [all [unit,unit]]
const NearbyUnits := preload("res://scripts/world/nearby_units.gd")
const RenderCulling := preload("res://scripts/world/render_culling.gd")
const UNITS := ["hospital", "police", "bank", "warehouse", "airport"]
## The side each building's main door looks at, in town coordinates (+X west, +Z north).
const FRONT := {"hospital": Vector2(0, -1), "airport": Vector2(0, -1), "police": Vector2(1, 0),
	"bank": Vector2(-1, 0), "warehouse": Vector2(0, -1)}
var game: Node
var town: Node3D
var camera: Camera3D
var tag := "run"

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await process_frame

func shoot(name: String, eye: Vector3, target: Vector3) -> void:
	camera.far = RenderCulling.view_distance()
	camera.global_position = town.to_global(eye)
	camera.look_at(town.to_global(target), Vector3.UP)
	await frames(30)
	await RenderingServer.frame_post_draw
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	root.get_texture().get_image().save_png("user://civic_%s_%s.png" % [tag, name])
	printerr("VIEW %s %s: %d draws" % [tag, name, draws])

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		tag = args[0]
	var every := args.size() > 1 and args[1] == "all"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	while game.get("indoor_visibility") == null:
		await process_frame
	await frames(120)
	game.day_night.set_time(14.0 * 60.0)
	game.day_night.pause()
	town = game.apartment
	var hud: Node = game.get_node_or_null("HUD")
	if hud is CanvasItem:
		hud.visible = false
	for layer in game.find_children("*", "CanvasLayer", true, false):
		layer.visible = false
	camera = Camera3D.new()
	root.add_child(camera)
	camera.current = true
	var boxes: Dictionary = NearbyUnits.data().get("boxes", {})
	var only: Array = UNITS if args.size() < 3 else Array(args[2].split(","))
	for key in only:
		var box: Array = boxes[key][0]
		if key == "hospital":
			box = boxes[key][1]
		var low := Vector2(box[0], box[1])
		var high := Vector2(box[2], box[3])
		var centre := Vector3((low.x + high.x) * 0.5, 0.0, (low.y + high.y) * 0.5)
		var half := Vector3((high.x - low.x) * 0.5, 0.0, (high.y - low.y) * 0.5)
		var front: Vector2 = FRONT[key]
		var sides := [front, Vector2(-front.y, front.x), -front, Vector2(front.y, -front.x)]
		var height := 4.0 if key in ["police", "bank", "warehouse"] else 7.0
		for i in (4 if every else 1):
			var s: Vector2 = sides[i]
			var out := Vector3(s.x, 0, s.y)
			var right := Vector3(-s.y, 0, s.x)
			var reach := absf(out.dot(half)) + 14.0
			var name := "front" if i == 0 else "side%d" % i
			await shoot("%s_%s_eye" % [key, name], centre + out * reach + Vector3.UP * 1.7, centre + Vector3.UP * height * 0.6)
			var corner := centre + out * (absf(out.dot(half)) + 16.0) + right * (absf(right.dot(half)) + 16.0) + Vector3.UP * (height + 10.0)
			await shoot("%s_%s_34" % [key, name], corner, centre + Vector3.UP * height * 0.4)
	printerr("VIEW done")
	quit()
