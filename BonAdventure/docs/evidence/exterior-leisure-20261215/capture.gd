extends SceneTree
## Exterior pictures of the leisure group (exterior pass, 15 Dec 2026): Alta Cocina, Pizza and
## Burger, Mystery House, home, playground; for each an eye-level front, a 3/4 front and a 3/4
## rear view, at 14:00, the closed buildings as their always-loaded outside. Pictures:
## user://ext_<tag>_<unit>_<view>.png (the isolated HOME). VT_TAG=before|after.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_TAG=before godot --path . --audio-driver Dummy \
##   --always-on-top --resolution 1560x720 --script res://docs/evidence/exterior-leisure-20261215/capture.gd
const RenderCulling := preload("res://scripts/world/render_culling.gd")
## unit -> [door (town), outward facing, building centre (town)]
const VIEWS := {
	"restaurants": [Vector3(-37, 0, 42), Vector3(0, 0, 1), Vector3(-37, 3, 31)],
	"burger": [Vector3(-89, 0, 42), Vector3(0, 0, 1), Vector3(-86, 2, 36)],
	"mystery": [Vector3(116, 0.6, 82), Vector3(-1, 0, 0), Vector3(131, 4, 82)],
	"home": [Vector3(1, 0, 46), Vector3(0, 0, 1), Vector3(8, 3, 33)],
	"playground": [Vector3(62, 0, 168), Vector3(0, 0, -1), Vector3(64, 1.5, 178)],
}
var main: Node
var town: Node3D
var camera: Camera3D

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await process_frame

func shoot(name: String, eye: Vector3, target: Vector3) -> void:
	camera.global_position = town.to_global(eye)
	camera.look_at(town.to_global(target), Vector3.UP)
	await frames(15)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://ext_%s.png" % name)
	printerr("VIEW %s" % name)

func run() -> void:
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	town = main.get_node("Apartment")
	root.add_child(main)
	var started := Time.get_ticks_msec()
	while main.get("day_night") == null or (main.get("closed_buildings") != null and main.closed_buildings._zone == null):
		await process_frame
		if Time.get_ticks_msec() - started > 180000:
			break
	await create_timer(4.0).timeout
	main.day_night.set_time(14.0 * 60.0)
	main.day_night.pause()
	camera = Camera3D.new()
	root.add_child(camera)
	camera.far = 400.0
	camera.current = true
	var tag := OS.get_environment("VT_TAG")
	var only := OS.get_environment("VT_UNITS")
	for key in VIEWS:
		if only != "" and not only.split(",").has(key):
			continue
		var door: Vector3 = VIEWS[key][0]
		var out: Vector3 = VIEWS[key][1]
		var centre: Vector3 = VIEWS[key][2]
		var side := out.cross(Vector3.UP)
		await shoot("%s_%s_1_eye" % [tag, key], door + out * 14.0 + side * 3.0 + Vector3.UP * 1.7, door + Vector3.UP * 3.0)
		await shoot("%s_%s_2_three_quarter" % [tag, key], door + out * 22.0 + side * 20.0 + Vector3.UP * 11.0, centre)
		await shoot("%s_%s_3_rear" % [tag, key], centre - out * 30.0 - side * 22.0 + Vector3.UP * 13.0, centre)
	quit(0)
