extends SceneTree
## The school rebuilt on one floor plan (15 Dec 2026; docs/guides/TOWN_DESIGN_BRIEF.md "School
## rebuilt on one floor plan", school.gd step `ground_up`): enters by the front door, checks the
## library room, Rosa, the Library Helper, Lana and the swings, then pictures each space; then
## Alta Cocina from its far corner (closed buildings draw their whole inside) and the supermarket's
## front (glass not see-through). Pictures: user://ground_<view>.png (the isolated HOME).
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 VT_PHONE=1 godot --path . \
##   --audio-driver Dummy --always-on-top --resolution 1560x720 --script res://docs/evidence/school-ground-up-20261215/views.gd
const ModularTown := preload("res://scripts/world/modular_town.gd")
const NearbyUnits := preload("res://scripts/world/nearby_units.gd")
const RenderCulling := preload("res://scripts/world/render_culling.gd")
## School-local to town: Buildings/School sits at town (10, 0, 233.2), unrotated.
const SCHOOL := Vector3(10, 0, 233.2)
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

## A picture from `eye` to `target`, both school-local when `local`, else town.
func shoot(name: String, eye: Vector3, target: Vector3, local := true) -> void:
	if local:
		eye += SCHOOL
		target += SCHOOL
	camera.far = maxf(RenderCulling.view_distance(), eye.distance_to(target) + 60.0)
	camera.global_position = town.to_global(eye)
	camera.look_at(town.to_global(target), Vector3.UP)
	camera.current = true
	await frames(12)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://ground_%s.png" % name)
	printerr("VIEW %s" % name)

func npc(id: String) -> Node3D:
	for node in town.find_children("*", "Node3D", true, false):
		if node.get_meta("npc_id", "") == id:
			return node
	return null

func enter(key: String) -> bool:
	var spec: Dictionary = ModularTown.closed_units()[key].entrances[0]
	var at := Vector3(spec.at[0], spec.at[1], spec.at[2])
	var out := Vector3(spec.facing[0], 0, spec.facing[1])
	main.player.camera.current = true
	main.closed_buildings._zone.place_player(town, at + out * 1.2 + Vector3.UP * 0.1, -out)
	await create_timer(0.6).timeout
	main.use_pressed()
	var ok := await until(func() -> bool: return not main.closed_buildings.busy and loaded(key), 60.0)
	await create_timer(1.0).timeout
	return ok

func leave(key: String) -> bool:
	var spec: Dictionary = ModularTown.closed_units()[key].entrances[0]
	var at := Vector3(spec.at[0], spec.at[1], spec.at[2])
	var out := Vector3(spec.facing[0], 0, spec.facing[1])
	main.player.camera.current = true
	main.closed_buildings._zone.place_player(town, at - out * 1.2 + Vector3.UP * 0.1, out)
	await create_timer(0.6).timeout
	main.use_pressed()
	return await until(func() -> bool: return not main.closed_buildings.busy and not loaded(key), 20.0)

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
	# Outside: the front, the far side, the east side (where the library stood out).
	await shoot("01_front", Vector3(0, 5, -35), Vector3(0, 3, -5))
	await shoot("02_far_side", Vector3(-55, 12, 75), Vector3(5, 3, 25))
	await shoot("03_east_side", Vector3(55, 9, 5), Vector3(20, 3, 25))
	check(await enter("school"), "in the school by the front door")
	var rosa := npc("rosa")
	check(rosa != null, "Rosa is there")
	if rosa != null:
		var r := town.to_local(rosa.global_position) - SCHOOL
		check(r.x > 15.6 and r.x < 27.5 and r.z > 9.0 and r.z < 24.3, "Rosa in the library room at %s (school)" % r.round())
	var board = preload("res://scripts/learning/activity_board.gd").shared()
	check(board.session("library_rosa") != null, "Library Helper is there")
	var lana := npc("lana")
	if lana != null:
		var l := town.to_local(lana.global_position) - SCHOOL
		check(l.x < -1.9 and l.x > -11.88 and l.z > -12 and l.z < 5.68, "Lana in the general classroom at %s (school)" % l.round())
	var swings: Array = town.find_children("Swing", "Node3D", true, false).filter(func(s) -> bool: return s.get_script() != null and "seat" in s)
	check(swings.size() >= 2 and swings.all(func(s) -> bool: return is_instance_valid(s.seat) and s.is_ancestor_of(s.seat)), "%d swings, each with its own seat" % swings.size())
	await shoot("04_hall", Vector3(0, 1.7, -10.7), Vector3(0, 2.0, 8))
	await shoot("05_classroom", Vector3(-2.6, 2.2, 4.8), Vector3(-10, 1.4, -10))
	await shoot("06_science", Vector3(2.6, 2.2, 4.8), Vector3(10, 1.4, -10))
	await shoot("07_computers", Vector3(-13, 2.4, 4.6), Vector3(-26, 1.2, -10))
	await shoot("08_music", Vector3(13, 2.4, 4.6), Vector3(26, 1.2, -10))
	await shoot("09_corridor", Vector3(-26, 2.0, 7.3), Vector3(26, 1.6, 7.3))
	await shoot("10_library_door", Vector3(21.5, 1.8, 6.4), Vector3(21.5, 1.4, 20))
	await shoot("11_library", Vector3(16.6, 2.6, 10), Vector3(26, 1.0, 23))
	await shoot("12_art", Vector3(-14.5, 2.6, 10), Vector3(-26, 1.0, 21))
	await shoot("13_courtyard", Vector3(0, 2.4, 10), Vector3(0, 1.0, 30))
	await shoot("14_canteen", Vector3(-12, 2.6, 33), Vector3(14, 1.0, 43))
	await shoot("15_nurse", Vector3(16.5, 2.4, 25), Vector3(27, 1.0, 32))
	await shoot("16_restrooms", Vector3(16.5, 2.4, 33.2), Vector3(27, 1.0, 43))
	await shoot("17_sports_hall", Vector3(-14.5, 6.0, 23.5), Vector3(-25, 0.5, 58))
	await shoot("18_pool_hall", Vector3(-12.5, 5.0, 45), Vector3(26, 0.5, 58))
	check(await leave("school"), "out of the school")
	# Alta Cocina: its whole inside is drawn, so the far end shows from the door.
	check(await enter("restaurants"), "in Alta Cocina")
	var trimmed := 0
	for part in ModularTown.unit_parts(town, "restaurants"):
		for mesh: GeometryInstance3D in part.find_children("*", "GeometryInstance3D", true, false):
			if mesh.visibility_range_end > 0.0 and mesh.visibility_range_end < RenderCulling.shell_range() and mesh.visibility_range_begin == 0.0 and mesh.get_meta("baked_merge", "") == "":
				trimmed += 1
	check(trimmed == 0, "Alta Cocina: %d inside pieces hidden nearer than the whole-building range" % trimmed)
	await shoot("19_restaurant_from_door", Vector3(-37, 1.7, 40.8), Vector3(-44, 1.2, 20), false)
	await shoot("20_restaurant_far_corner", Vector3(-51, 2.0, 41), Vector3(-23, 1.0, 19), false)
	check(await leave("restaurants"), "out of Alta Cocina")
	# The supermarket's front, shut: no empty shop through the glass.
	var spec: Dictionary = ModularTown.closed_units()["supermarket"].entrances[0]
	var at := Vector3(spec.at[0], spec.at[1], spec.at[2])
	var out := Vector3(spec.facing[0], 0, spec.facing[1])
	await shoot("21_supermarket_front", at + out * 14.0 + out.cross(Vector3.UP) * 6.0 + Vector3.UP * 2.5, at + Vector3.UP * 2.5, false)
	printerr("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)
