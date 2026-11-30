extends SceneTree
## Indoor fill boxes at the user's four screenshot spots (30 Nov 2026; scripts/world/day_night.gd
## _fit_room()). Headless, writes no files. Prints each building's boxes (building-local corners)
## and whether sample points inside and outside the building are in the fill, from two entry spots
## each (the boxes must not depend on where the player stood). Isolated HOME (README):
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . --script res://docs/evidence/interior-light-20261130/probe.gd
const ModularTown := preload("res://scripts/world/modular_town.gd")
var game
var cycle
var failures := 0

func _initialize(): run.call_deferred()

func check(ok: bool, label: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		failures += 1

func fit_from(site: Node3D, at: Vector3) -> int:
	cycle._fits.clear()
	cycle._last_job_from = Vector3.INF
	for probe in cycle.room_probes:
		probe.set_meta("fitted", false)
	game.player.global_position = site.to_global(at)
	await physics_frame
	await physics_frame
	var t0 := Time.get_ticks_usec()
	var frames := 0
	cycle._fit_room(game.player.get_world_3d().direct_space_state, game.player.global_position + Vector3.UP * 1.6)
	while not cycle._job.is_empty():
		frames += 1
		await process_frame
	var fit: Dictionary = cycle._fits.back() if not cycle._fits.is_empty() else {}
	var text := []
	for box in fit.get("boxes", []):
		var t: Transform3D = box[0]
		var size: Vector3 = box[1]
		var a: Vector3 = site.to_local(t * (size * Vector3(-0.5, 0, -0.5)))
		var b: Vector3 = site.to_local(t * (size * Vector3(0.5, 0, 0.5)))
		text.append("x %.1f..%.1f z %.1f..%.1f" % [minf(a.x, b.x), maxf(a.x, b.x), minf(a.z, b.z), maxf(a.z, b.z)])
	print("FIT from %s: %d frames, %.1f ms of frames, boxes %s" % [at, frames, (Time.get_ticks_usec() - t0) / 1000.0, text])
	return fit.get("boxes", []).size()

func lit(site: Node3D, point: Vector3) -> bool:
	return cycle.in_room_fill(site.to_global(point))

func building(name: String, site: Node3D, entries: Array, inside: Array, outside: Array) -> void:
	for entry in entries:
		await fit_from(site, entry)
		for p in inside:
			check(lit(site, p), "%s from %s: %s is in the fill" % [name, entry, p])
		for p in outside:
			check(not lit(site, p), "%s from %s: %s (outdoors) is not in the fill" % [name, entry, p])

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 30: await process_frame
	cycle = game.day_night
	game.player.set_physics_process(false)
	var town: Node3D = game.apartment
	# Hospital (world coordinates): lobby south of the stairs, the stairs' foot, the pharmacy;
	# inside: the top of the first flight and its landing, the second floor; outside: the street.
	await building("hospital", game, [Vector3(74, 0.0, 296), Vector3(86, 0.0, 312), Vector3(60, 0.0, 303.5)],
		[Vector3(88, 6.5, 303.5), Vector3(91.5, 8.5, 303.5), Vector3(70, 9, 310), Vector3(56, 1.5, 303.5), Vector3(92, 1.5, 312)],
		[Vector3(74, 1.5, 283), Vector3(98, 1.5, 303.5)])
	# Chapel (site coordinates, CX 46.5, walls x 40.2..52.8, z 69..84): aisle by the door, by a wall.
	var chapel := town.get_node("RelocatedSites/Chapel") as Node3D
	await building("chapel", chapel, [Vector3(46.5, 0.1, 70.5), Vector3(42.5, 0.1, 77)],
		[Vector3(41, 1.5, 72), Vector3(52, 1.5, 72), Vector3(41, 1.5, 83), Vector3(52, 3.5, 83), Vector3(46.5, 6, 76)],
		[Vector3(46.5, 1.5, 67), Vector3(55, 1.5, 76), Vector3(38, 1.5, 76)])
	# Pizza and Burger (local): dining room z -8..2, kitchen x -15..-1 z 2..10, open patio x 1..15.
	var burger := town.get_node("Restaurants/Burger") as Node3D
	await building("pizzeria", burger, [Vector3(5, 0.1, -3), Vector3(-8, 0.1, -1)],
		[Vector3(-8, 1.5, 6), Vector3(-14, 1.5, 9), Vector3(12, 1.5, -6), Vector3(-14, 1.5, -7)],
		[Vector3(8, 1.5, 6), Vector3(0, 1.5, -11)])
	var market := ModularTown.building(town, "supermarket")
	await building("supermarket", market, [Vector3(-33.0, 0.1, 44.0)], [], [Vector3(-33.0, 1.7, 22.0)])
	print("PROBE done, %d failures" % failures)
	quit()
