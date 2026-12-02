extends SceneTree
## Vehicle part merge check (1 Dec 2026, render_culling.gd merge_vehicle_parts()). For a few parked
## vehicles: a close-up with the merged meshes ("merged"), then the same frame with the original
## parts shown and the merged meshes hidden ("parts"), and the pixel share that differs. Then the
## taxi is boarded and driven forward for two seconds with a screenshot, and its wheels' merged
## meshes are checked to sit under the wheel nodes (so they turn and steer with them).
## Writes "VEH" lines and user://veh_<name>_<merged|parts|drive>.png.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --audio-driver Dummy --path . --resolution 1560x720 --script res://docs/evidence/flight-draws-20261201/vehicles.gd
const NAMES := ["Bus", "Taxi", "Ambulance", "Parked car (electronics)"]
var game: Node

func _initialize(): run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func shot(path: String) -> Image:
	while not DisplayServer.window_can_draw():
		await frames(30)
	await frames(4)
	var image := root.get_texture().get_image()
	image.save_png(path)
	return image

func merged_nodes(vehicle: Node) -> Array:
	return vehicle.find_children("Merged *", "MeshInstance3D", true, false)

func set_merged(vehicle: Node, on: bool) -> void:
	for node: MeshInstance3D in vehicle.find_children("*", "MeshInstance3D", true, false):
		if node.has_meta("leaf_merge"):
			node.visible = on
		elif node.has_meta("render_batched"):
			node.visible = not on

func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(60)
	game.day_night.set_time(14.0 * 60.0)
	game.day_night.pause()
	var town: Node3D = game.apartment
	var player = game.player
	for vehicle_name: String in NAMES:
		var vehicle := town.get_node_or_null("Vehicles/" + vehicle_name) as Node3D
		if vehicle == null:
			print("VEH %s: not found" % vehicle_name)
			continue
		# Stand off the vehicle's side (model Z), looking at it.
		var side: Vector3 = vehicle.global_basis.z.normalized()
		player.global_position = vehicle.global_position + side * 9.0 + Vector3.UP * 0.2
		var look: Vector3 = vehicle.global_position - player.global_position
		player.rotation.y = atan2(-look.x, -look.z)
		player.camera_yaw = player.rotation.y
		player.reset_camera()
		await frames(60)
		var file: String = vehicle_name.replace(" ", "-").replace("(", "").replace(")", "")
		var a := await shot("user://veh_%s_merged.png" % file)
		set_merged(vehicle, false)
		var b := await shot("user://veh_%s_parts.png" % file)
		set_merged(vehicle, true)
		var differ := 0
		var total := 0
		for y in range(0, a.get_height(), 2):
			for x in range(0, a.get_width(), 2):
				total += 1
				var ca := a.get_pixel(x, y)
				var cb := b.get_pixel(x, y)
				if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > 0.06:
					differ += 1
		print("VEH %s: %d merged meshes, %.2f%% of pixels differ between merged and original parts" % [vehicle_name, merged_nodes(vehicle).size(), 100.0 * differ / total])
	var taxi := town.get_node_or_null("Vehicles/Taxi") as Node3D
	if taxi != null:
		var wheels_ok := 0
		var wheels := 0
		for child in taxi.get_children():
			if str(child.get_meta("word_key", "")) == "wheel":
				wheels += 1
				if not child.find_children("Merged wheel", "MeshInstance3D", false, false).is_empty():
					wheels_ok += 1
		print("VEH Taxi: %d of %d wheels have their merged mesh under the wheel node" % [wheels_ok, wheels])
		player.global_position = taxi.boarding_step_point()
		game.toggle_vehicle()
		await frames(150)
		var start: Vector3 = taxi.global_position
		Input.action_press("move_forward")
		await frames(120)
		Input.action_release("move_forward")
		await frames(20)
		await shot("user://veh_Taxi_drive.png")
		print("VEH Taxi drove %.1f m (active vehicle %s)" % [start.distance_to(taxi.global_position), game.active_vehicle.name if game.active_vehicle else "none"])
	print("VEH done")
	quit()
