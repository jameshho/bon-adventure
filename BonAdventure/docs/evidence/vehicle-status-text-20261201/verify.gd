extends SceneTree
## The HUD vehicle status line ("TURBOPROP • Boarding cockpit...", speed/gear, rotor) clears the
## moment BonBon gets out (1 Dec 2026, VehicleControls.complete_vehicle_exit()). Main's 0.25 s
## status poll is held off during each exit, so only the exit itself can clear the line. Covers a
## car (door walk-out), the helicopter, the plane, and the plane after reset_to_start() (the case
## seen on the phone speed test). Saves after-exit.png here. Graphics and an isolated HOME:
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --audio-driver Dummy --path . --resolution 1280x720 --script res://docs/evidence/vehicle-status-text-20261201/verify.gd
const DIR := "res://docs/evidence/vehicle-status-text-20261201/"
var game: Node
var failures := 0

func _initialize(): run.call_deferred()

func check(label: String, ok: bool, detail := "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else " (" + detail + ")"))
	if not ok: failures += 1

func status_text() -> String:
	return game.hud.flight_label.text if game.hud.flight_label.visible else ""

func board(vehicle: DriveableVehicle) -> bool:
	game.player.global_position = vehicle.boarding_step_point() if vehicle.animated_boarding() else vehicle.to_global(Vector3(-3, .2, 0))
	for i in 10: await physics_frame
	game.board_vehicle(vehicle)
	for i in 300: await physics_frame
	return game.active_vehicle == vehicle

## Gets out with E (toggle_vehicle()) while the poll is held off; the line must be empty as soon
## as active_vehicle is cleared.
func get_out(label: String, vehicle: DriveableVehicle) -> void:
	check(label + ": status shown while aboard", not status_text().is_empty(), status_text().c_escape())
	game.hud_status_timer = -1e9
	var seen := []
	var on_exit := func(_v, _p) -> void: seen.append(status_text())
	vehicle.exit_finished.connect(on_exit) # after Main's own handler (connected at startup)
	game.toggle_vehicle()
	for i in 900:
		if game.active_vehicle == null: break
		await physics_frame
	vehicle.exit_finished.disconnect(on_exit)
	var text: String = seen[0] if not seen.is_empty() else status_text()
	check(label + ": out of the vehicle", game.active_vehicle == null)
	check(label + ": status cleared at exit", text.is_empty(), text.c_escape())
	game.hud_status_timer = 0.0

func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 40: await process_frame
	game.day_night.set_time(11.5 * 60.0)
	var car: DriveableVehicle
	var heli: DriveableVehicle
	var plane: DriveableVehicle
	for v in get_nodes_in_group("driveable_vehicles"):
		if v.fixed_wing: plane = v if plane == null else plane
		elif v.helicopter: heli = v if heli == null else heli
		elif v.animated_boarding() and car == null: car = v
	for pair in [["car", car], ["helicopter", heli], ["plane", plane]]:
		var vehicle: DriveableVehicle = pair[1]
		if vehicle == null:
			check(pair[0] + ": found", false); continue
		if not await board(vehicle):
			check(pair[0] + ": boarded", false); continue
		await get_out(pair[0] + " " + vehicle.name, vehicle)
	# The phone speed test's path: board, reset the plane, then leave it.
	if plane != null and await board(plane):
		plane.reset_to_start()
		for i in 3: await process_frame
		await get_out("plane after reset_to_start", plane)
		game.hud_status_timer = -1e9 # the screenshot shows the exit's own clearing, not the poll
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(DIR + "after-exit.png"))
	print("RESULT ", "PASS" if failures == 0 else "FAIL %d" % failures)
	quit(0 if failures == 0 else 1)
