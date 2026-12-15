extends SceneTree
## Closed-door buildings (14 Dec 2026; docs/guides/MODULAR_TOWN.md "Closed-door buildings"), with the
## phone's settings natively: every closed-door building shows its full outside without
## being loaded; E at the door loads them behind a loading screen and puts the player inside; E at
## the same door inside puts the player out and frees them. Also: distance never loads them, the
## hospital loads when the player stands on its roof, Dr. Li and the family game are there without it,
## words and collision of the outside, saved-place rays, the guide arrow's way. Pictures:
## user://closed_<view>.png (the isolated HOME).
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 VT_PHONE=1 godot --path . \
##   --audio-driver Dummy --always-on-top --resolution 1560x720 --script res://docs/evidence/closed-buildings-20261214/verify.gd
const NearbyUnits := preload("res://scripts/world/nearby_units.gd")
const ModularTown := preload("res://scripts/world/modular_town.gd")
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

func loaded(key: String) -> bool:
	return (town.get_meta("loaded_units", []) as Array).has(key)

func until(condition: Callable, seconds: float) -> bool:
	var started := Time.get_ticks_msec()
	while not condition.call():
		if Time.get_ticks_msec() - started > seconds * 1000.0:
			return false
		await process_frame
	return true

func stand(at: Vector3, look: Vector3) -> void:
	main.closed_buildings._zone.place_player(town, at, look)

func picture(name: String) -> void:
	await frames(12)
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://closed_%s.png" % name)
	printerr("VIEW %s: %d draws" % [name, draws])

func shoot(name: String, eye: Vector3, target: Vector3) -> void:
	camera.far = RenderCulling.view_distance()
	camera.global_position = town.to_global(eye)
	camera.look_at(town.to_global(target), Vector3.UP)
	camera.current = true
	await picture(name)

func press() -> void:
	main.use_pressed()

func shown(copy: Node3D) -> bool:
	return copy.get_children().any(func(c) -> bool: return c is Node3D and c.visible)

func run() -> void:
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	town = main.get_node("Apartment")
	main.staged_loading = true
	main.initial_units = NearbyUnits.initial_for(Vector2(-120.0, 164.0), town.transform.basis.get_scale().x, ["supermarket"])
	check(not main.initial_units.has("clothing"), "the clothing store is not in the first buildings beside it: %s" % [main.initial_units])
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
	var keys: Array = ModularTown.closed_units().keys()
	check(keys.size() == 6 and closed.copies.size() == 6 and closed.entrances.size() == 6, "six outsides and their doors: %s" % [keys])
	check(town.get_node_or_null("Buildings/DrLi") != null, "Dr. Li stands outside without the hospital")
	var li: Node3D = town.get_node("Buildings/DrLi")
	check(preload("res://scripts/learning/activity_board.gd").shared().session("family_dr_li") != null, "the family game is there without the hospital")

	check(is_instance_valid(town.get_node_or_null("Vehicles/SchoolBus")), "the school bus is there without the school")
	check(town.get_node_or_null("People/LionDriver") != null, "the taxi driver is there without the airport")
	# Every door of every closed building: [unit, number of its entrance].
	var doors: Array = []
	for unit in keys:
		for i in ModularTown.closed_units()[unit].entrances.size():
			doors.append([unit, i])
	for door in doors:
		var key: String = door[0]
		var spec: Dictionary = ModularTown.closed_units()[key].entrances[door[1]]
		var gate: Node3D = closed.entrances[key][door[1]]
		var tag := key if door[1] == 0 else "%s door %d" % [key, door[1] + 1]
		var copy: Node3D = closed.copies[key]
		var at := Vector3(spec.at[0], spec.at[1], spec.at[2])
		var out := Vector3(spec.facing[0], 0, spec.facing[1])
		var side := out.cross(Vector3.UP)
		var outside := Vector3(spec.outside[0], spec.outside[1], spec.outside[2])
		stand(outside, -out)
		await create_timer(3.0).timeout
		check(not loaded(key) and shown(copy), tag + ": next to it, 3 s: not loaded, its outside shown")
		check(main.area_vocabulary.assignments.keys().any(func(t) -> bool: return is_instance_valid(t) and copy.is_ancestor_of(t)), tag + ": words on its outside")
		check(closed.way(town.to_global(outside + out * 20.0), town.to_global(at - out * 4.0)).distance_to(gate.global_position) < 0.1, tag + ": the guide arrow leads to its door")
		await picture(tag + "_1_at_door")
		await shoot(tag + "_2_front", at + out * 16.0 + side * 9.0 + Vector3.UP * 3.5, at + Vector3.UP * 3.0)
		if key == "clothing":
			await shoot(tag + "_3_far", Vector3(-95, 1.7, 180), Vector3(-137, 3, 164))
		else:
			await shoot(tag + "_3_far", at + out * 50.0 + side * 12.0 + Vector3.UP * 6.0, at + Vector3.UP * 3.0)
		main.player.camera.current = true
		await frames(10)
		# In: the E key.
		stand(at + out * 1.2 + Vector3.UP * 0.1, -out)
		await create_timer(0.6).timeout
		await picture(tag + "_1b_prompt")
		var started := Time.get_ticks_msec()
		press()
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://closed_%s_1c_opening.png" % tag)
		check(await until(func() -> bool: return closed.has_node("LoadingScreen"), 3.0), tag + ": a loading screen")
		check(not main.player.controls_enabled, tag + ": no walking meanwhile")
		check(await until(func() -> bool: return not closed.busy, 60.0), tag + ": in after %.1f s" % ((Time.get_ticks_msec() - started) / 1000.0))
		var here := town.to_local(main.player.global_position)
		check(loaded(key) and closed.within(key, here), tag + ": loaded, the player inside at %s" % here.round())
		check(not shown(copy) and not copy.find_children("*", "CollisionObject3D", true, false).any(func(b) -> bool: return b.collision_layer != 0), tag + ": its outside copy is away")
		await create_timer(1.0).timeout
		check(main.player.controls_enabled, tag + ": the player can walk")
		check(absf(town.to_local(main.player.global_position).y - here.y) < 0.6, tag + ": stands on the floor")
		check((town.get_meta("loaded_units") as Array).size() <= NearbyUnits.max_units(), tag + ": within the cap: %s" % [town.get_meta("loaded_units")])
		await picture(tag + "_4_inside")
		main.player.rotation.y += PI
		main.player.camera_yaw += PI
		main.player.reset_camera()
		await picture(tag + "_5_inside_door")
		await create_timer(1.0).timeout
		check(loaded(key), tag + ": stays while the player is inside")
		# Out: the key again, beside the door.
		stand(at - out * 1.2 + Vector3.UP * 0.1, out)
		await create_timer(0.6).timeout
		press()
		await frames(3)
		check(closed.busy, tag + ": the key works inside too")
		check(await until(func() -> bool: return not closed.busy, 10.0), tag + ": out again")
		here = town.to_local(main.player.global_position)
		check(not closed.within(key, here), tag + ": the player outside at %s" % here.round())
		check(not loaded(key) and shown(copy), tag + ": freed, its outside back")
		await create_timer(2.0).timeout
		check(not loaded(key), tag + ": still not loaded 2 s later")
		await picture(tag + "_6_out")

	# The family game starts with the hospital away.
	main.player.camera.current = true
	var family: Node = preload("res://scripts/learning/activity_board.gd").shared().session("family_dr_li")
	stand(town.to_local(li.global_position) + Vector3(0.3, 0.1, -1.6), Vector3(0, 0, 1))
	await frames(5)
	family.open_game()
	await create_timer(3.0).timeout
	check(family.activity_running() and not loaded("hospital"), "the family game runs without the hospital")
	await picture("family_game")
	family.close_game()
	await create_timer(1.5).timeout
	# Dr. Li close up.
	var li_at := town.to_local(li.global_position)
	await shoot("dr_li", li_at + Vector3(0.5, 1.4, -3.0), li_at + Vector3.UP * 0.8)
	main.player.camera.current = true
	# The hospital's roof (its stamp coin): standing there loads it.
	stand(Vector3(63.6, 17.3, 249.5), Vector3(0, 0, 1))
	check(await until(func() -> bool: return loaded("hospital") and not closed.busy, 60.0), "standing on the hospital's roof loads it")
	await create_timer(1.0).timeout
	check(town.to_local(main.player.global_position).y > 15.0, "the player is still on the roof (y %.1f)" % town.to_local(main.player.global_position).y)
	await picture("roof")
	# Far from it without the door (a teleport): freed after the grace time.
	stand(Vector3(56.0, 0.2, 205.0), Vector3(0, 0, 1))
	check(await until(func() -> bool: return not loaded("hospital"), 15.0), "freed when the player is away")
	printerr("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)
