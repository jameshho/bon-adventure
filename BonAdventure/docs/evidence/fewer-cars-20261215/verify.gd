extends SceneTree
## Fewer cars (user, 15 Dec 2026, phone lag: "check how many cars are there on the road ... and cut
## it down by half", one of the two school buses, and the regular cars in front of the warehouse
## and on the road beside it; base.gd step fewer_cars). Counts the regular cars (word "car") and
## buses, checks the kept vehicles; with a window, pictures of the warehouse front, the school's
## bus stop and the road, in user:// as cars_<view>.png.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy --always-on-top \
##   --resolution 1280x720 --script res://docs/evidence/fewer-cars-20261215/verify.gd
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	failures += 0 if ok else 1
	printerr(("PASS " if ok else "FAIL ") + label)

func run() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	var town: Node3D = main.get_node("Apartment")
	var ends := Time.get_ticks_msec() + 180000
	while not main.pending_units.is_empty() and Time.get_ticks_msec() < ends:
		await process_frame
	var vehicles: Node3D = town.get_node("Vehicles")
	var cars: Array = []
	var buses: Array = []
	for v in vehicles.get_children():
		var key := str(v.get_meta("word_key", ""))
		if key == "car":
			cars.append(str(v.name))
		elif key == "bus" or key == "school bus":
			buses.append(str(v.name))
	printerr("cars: %s" % [cars])
	printerr("buses: %s" % [buses])
	check(cars.size() == 8, "8 regular cars (was 16): %d" % cars.size())
	check(cars.has("Car"), "the player's car stays")
	check(vehicles.get_node_or_null("Bus") == null and vehicles.get_node_or_null("SchoolBus") != null, "one school bus (SchoolBus) left")
	check(vehicles.get_node_or_null("Truck") != null, "the pickup in front of the warehouse stays")
	for gone in ["Parked car (warehouse)", "Road-side car (north west)"]:
		check(vehicles.get_node_or_null(gone) == null, "%s is gone" % gone)
	for v in ["Ambulance", "PoliceCar", "Taxi", "FireTruck"]:
		if vehicles.get_node_or_null(v) != null:
			printerr("kept special: " + v)
	if DisplayServer.get_name() != "headless":
		main.day_night.set_time(14.0 * 60.0)
		main.day_night.pause()
		var cam := Camera3D.new()
		root.add_child(cam)
		cam.far = 400.0
		for view in [["warehouse", Vector3(-40, 6, 196), Vector3(-42, 1, 213)], ["bus_stop", Vector3(11, 6, 188), Vector3(11, 1, 204)],
				["road", Vector3(-55, 8, 180), Vector3(-55, 1, 205)]]:
			cam.global_position = town.to_global(view[1])
			cam.look_at(town.to_global(view[2]), Vector3.UP)
			cam.current = true
			for i in 30:
				await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://cars_%s.png" % view[0])
	printerr("FEWER CARS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
