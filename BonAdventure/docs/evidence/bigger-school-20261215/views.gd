extends SceneTree
## Bigger school with the library (14–15 Dec 2026; docs/guides/TOWN_DESIGN_BRIEF.md "Bigger school
## with the library"): enters the school by its front door (closed-door loading), checks the
## library, Rosa and the stamp are inside, then pictures the front block, the sports hall, the
## pool, the library, the old library lot and the moved hospital and warehouse.
## Pictures: user://bigger_<view>.png (the isolated HOME).
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 VT_PHONE=1 godot --path . \
##   --audio-driver Dummy --always-on-top --resolution 1560x720 --script res://docs/evidence/bigger-school-20261215/views.gd
const ModularTown := preload("res://scripts/world/modular_town.gd")
const NearbyUnits := preload("res://scripts/world/nearby_units.gd")
const RenderCulling := preload("res://scripts/world/render_culling.gd")
var main: Node
var town: Node3D
var camera: Camera3D
var failures := 0
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	failures += 0 if ok else 1
	printerr(("PASS " if ok else "FAIL ") + label)

func frames(n: int) -> void:
	for i in n:
		await process_frame

func until(condition: Callable, seconds: float) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if condition.call():
			return true
		await process_frame
	return condition.call()

func loaded(key: String) -> bool:
	return (town.get_meta("loaded_units", []) as Array).has(key)

func shoot(name: String, eye: Vector3, target: Vector3) -> void:
	camera.far = maxf(RenderCulling.view_distance(), eye.distance_to(target) + 60.0)
	camera.global_position = town.to_global(eye)
	camera.look_at(town.to_global(target), Vector3.UP)
	camera.current = true
	await frames(12)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://bigger_%s.png" % name)
	printerr("VIEW %s" % name)

func run() -> void:
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	town = main.get_node("Apartment")
	main.staged_loading = true
	main.initial_units = NearbyUnits.initial_for(Vector2(10.0, 205.0), town.transform.basis.get_scale().x, [])
	root.add_child(main)
	await until(func() -> bool: return main.closed_buildings != null and main.closed_buildings._zone != null, 120.0)
	var nearby := NearbyUnits.new()
	nearby.setup(main)
	main.add_child(nearby)
	main.day_night.set_time(14.0 * 60.0)
	main.day_night.pause()
	camera = Camera3D.new()
	root.add_child(camera)
	var closed: Node = main.closed_buildings
	check(not ModularTown.registry().has("library"), "no library unit any more")
	# Outside first: the front, the old library lot, the hospital and warehouse lots.
	await shoot("1_front", Vector3(10, 5, 198), Vector3(10, 3, 228))
	await shoot("2_old_library_lawn", Vector3(50, 9, 8), Vector3(50, 0, 36))
	await shoot("3_aerial", Vector3(10, 95, 165), Vector3(10, 0, 252))
	await shoot("4_far_side", Vector3(-45, 10, 300), Vector3(15, 4, 265))
	# In by the front door.
	var spec: Dictionary = ModularTown.closed_units()["school"].entrances[0]
	var at := Vector3(spec.at[0], spec.at[1], spec.at[2])
	var out := Vector3(spec.facing[0], 0, spec.facing[1])
	main.player.camera.current = true
	closed._zone.place_player(town, at + out * 1.2 + Vector3.UP * 0.1, -out)
	await create_timer(0.6).timeout
	main.use_pressed()
	check(await until(func() -> bool: return not closed.busy and loaded("school"), 60.0), "in the school")
	await create_timer(1.0).timeout
	var rosa: Node3D = null
	for node in town.find_children("*", "Node3D", true, false):
		if node.get_meta("npc_id", "") == "rosa":
			rosa = node
			break
	check(rosa != null, "Rosa is there")
	if rosa != null:
		var r := town.to_local(rosa.global_position)
		check(r.x > 25.0 and r.x < 38.0 and r.z > 258.0 and r.z < 281.0, "Rosa in the library at %s" % r.round())
	check(preload("res://scripts/learning/activity_board.gd").shared().session("library_rosa") != null, "Library Helper is there")
	await shoot("5_front_hall", Vector3(10, 1.7, 222.5), Vector3(10, 2.2, 238))
	await shoot("6_front_block", Vector3(-1, 2.6, 223), Vector3(21, 1.8, 236))
	await shoot("7_classroom", Vector3(1, 2.2, 236), Vector3(-6, 2.2, 225))
	await shoot("8_sports_hall", Vector3(-15, 6.5, 263), Vector3(25, 0.5, 285))
	await shoot("9_pool", Vector3(-12, 4.5, 288), Vector3(5, 0, 279))
	await shoot("10_library_from_hall", Vector3(14, 3.5, 285), Vector3(31, 2, 268))
	await shoot("11_library_inside", Vector3(31, 1.7, 263), Vector3(31, 1.2, 276))
	printerr("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)
