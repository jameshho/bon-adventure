extends SceneTree
## The toy look of the family car, the taxi and the police car (scripts/world/toy_car.gd):
##   VT_CARS=toy godot --headless --path . --script res://docs/evidence/toy-cars-20261222/verify.gd
## Without VT_CARS=toy it checks that the setting in data/toy_cars.json decides, and old cars stay whole.
const ToyCar := preload("res://scripts/world/toy_car.gd")
const Lights := preload("res://scripts/world/vehicle_headlights.gd")
const Siren := preload("res://scripts/world/emergency_lights.gd")
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	print("PASS: " if ok else "FAIL: ", message)
	if not ok:
		failures += 1

func seen(node: Node3D) -> Array:
	return node.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.is_visible_in_tree() and m.layers != 0 and m.mesh != null)

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 30:
		await process_frame
	var toy: bool = ToyCar.on()
	print("Toy cars are ", "on" if toy else "off")
	var found := {}
	for car in get_nodes_in_group("driveable_vehicles"):
		var look: String = ToyCar.kind(car)
		if look == "":
			check(not car.has_node("Toy body"), "%s keeps its own model" % car.name)
			continue
		found[look] = car
	check(found.size() == 3, "family car, taxi and police car found %s" % [found.keys()])
	for look in found:
		var car: Node3D = found[look]
		check(car.has_node("Toy body") == toy, "%s: toy look follows the setting" % look)
		if not toy:
			continue
		var was: bool = car.visible
		car.visible = true
		var parent := car.get_parent()
		car.reparent(game)
		var meshes := seen(car)
		check(meshes.all(func(m): return str(m.name).begins_with("Toy ")), "%s: every old mesh is hidden (%d toy parts drawn)" % [look, meshes.size()])
		check(meshes.size() == (10 if look == "police" else 8), "%s: body, door, four wheels, lamps" % look)
		# Wheels stand on the road under their old axles.
		for wheel in car.get_children():
			if str(wheel.get_meta("word_key", "")) != "wheel":
				continue
			var tyre: MeshInstance3D = wheel.get_node("Toy wheel")
			var box: AABB = car.global_transform.affine_inverse() * tyre.global_transform * tyre.get_aabb()
			check(absf(box.position.y) < .03 and box.size.z < .4 and box.size.x > .6, "%s %s stands on the road, upright (y %.3f)" % [look, wheel.name, box.position.y])
		var leaf: Node3D = car.get_node("DriverDoorSwing")
		var door: MeshInstance3D = leaf.get_node("Toy door")
		var shut: Vector3 = door.global_transform * door.get_aabb().get_center()
		leaf.set_open_amount(1.0)
		var open: Vector3 = car.global_transform.affine_inverse() * (door.global_transform * door.get_aabb().get_center())
		check(open.z > (car.global_transform.affine_inverse() * shut).z + .25, "%s: the door swings out" % look)
		leaf.set_open_amount(0.0)
		var lamps = Lights.of(car)
		lamps.set_on(true)
		check(lamps._front.keys().any(func(m): return m.name == "Toy headlights") and lamps._rear.keys().any(func(m): return m.name == "Toy taillights"), "%s: headlights and rear lights glow" % look)
		lamps.set_on(false)
		check(car.get_node("Toy headlights").material_override == car.get_node("Toy body").material_override, "%s: lights off gives the paint back" % look)
		if look == "police":
			var siren = Siren.of(car)
			siren.set_on(true)
			check(siren._beacons.red.keys().any(func(m): return m.name == "Toy beacon red") and siren._beacons.blue.keys().any(func(m): return m.name == "Toy beacon blue"), "police: both beacons flash")
			siren.set_on(false)
		car.reparent(parent)
		car.visible = was
	print("TOY CARS: %d failures" % failures)
	quit(1 if failures else 0)
