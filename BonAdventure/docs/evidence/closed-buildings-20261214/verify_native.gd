extends SceneTree
## The same doors where every building is loaded at start (the native game, no nearby loading): no
## outside copies, a door is a short fade in and out, nothing is freed. Headless.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 godot --headless --path . --script res://docs/evidence/closed-buildings-20261214/verify_native.gd
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	while main.closed_buildings == null or main.closed_buildings._zone == null:
		await process_frame
	var closed: Node = main.closed_buildings
	var failed := 0
	var checks := {"no outside copies": closed.copies.is_empty()}
	var doors: Array = []
	for unit in closed.entrances:
		for i in closed.entrances[unit].size():
			doors.append([unit, i])
	for door in doors:
		var key: String = door[0]
		var gate: Node3D = closed.entrances[key][door[1]]
		var tag := "%s door %d" % [key, door[1] + 1]
		closed._zone.place_player(main.apartment, main.apartment.to_local(gate.to_global(Vector3(0, 0.1, 1.2))), -gate.basis.z)
		for frame in 30: await physics_frame
		for way in ["in", "out"]:
			main.use_pressed()
			await process_frame
			checks["%s: the key starts going %s" % [tag, way]] = closed.busy
			while closed.busy: await process_frame
			var inside: bool = closed.within(key, main.apartment.to_local(main.player.global_position))
			checks["%s: %s" % [tag, way]] = inside == (way == "in") and closed.loaded(key) and main.player.controls_enabled
			if way == "in":
				closed._zone.place_player(main.apartment, main.apartment.to_local(gate.to_global(Vector3(0, 0.1, -1.2))), gate.basis.z)
				for frame in 30: await physics_frame
	for label in checks:
		failed += 0 if checks[label] else 1
		printerr("PASS " if checks[label] else "FAIL ", label)
	printerr("%d checks, %d failed" % [checks.size(), failed])
	quit(failed)
