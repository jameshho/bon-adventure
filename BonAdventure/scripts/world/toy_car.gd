extends RefCounted
## Toy cars (user, 22 Dec 2026: "one rounded toy car for the family car, the taxi and the police car";
## the user approves it in the Judgment app before it becomes the normal look). One setting,
## data/toy_cars.json "on"; false gives the old cars back.
##
## Only the look changes. dress() hides the vehicle's own meshes and hangs the rounded ones
## (scenes/props/toy_cars/, made by tools/build_toy_cars.gd) on the same nodes: the body on the
## vehicle, the door on its hinged leaf (vehicle_door.gd), a wheel on each turning wheel. Colliders,
## words, seats, physics, boarding, headlights and the siren keep working on the nodes they know.
## Called by render_culling.gd merge_vehicle_parts(), so a bake never sees it and the scenes keep
## the old cars. All parts share one vertex-colour material.
const FOLDER := "res://scenes/props/toy_cars/"
const SETTING := "res://data/toy_cars.json"
const Doors := preload("res://scripts/world/vehicle_doors.gd")
## Labels that stay: [x, distance from the middle, share of the size]; every other old visual is hidden.
const KEPT_LABELS := {"TaxiTextLeft": [0.0, .133, 1.0], "TaxiTextRight": [0.0, .133, 1.0],
	"LeftPoliceLettering": [.35, .912, .72], "RightPoliceLettering": [.35, .912, .72]}

static var _on := -1
static var _paint: StandardMaterial3D

static func on() -> bool:
	if _on < 0:
		var asked := OS.get_environment("VT_CARS")
		if OS.has_feature("web"):
			asked = str(JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('cars') || ''", true))
		var data = JSON.parse_string(FileAccess.get_file_as_string(SETTING))
		_on = int(asked == "toy" or (asked != "old" and data is Dictionary and bool(data.get("on", false))))
	return _on == 1

## "family", "taxi", "police", or "" for a vehicle that keeps its own model.
static func kind(vehicle: Node) -> String:
	if "Subaru" in str(vehicle.name):
		return "family"
	return {"taxi": "taxi", "police car": "police"}.get(str(vehicle.get_meta("word_key", "")), "")

## Dresses `vehicle` when the setting is on and it is one of the three. True when it did.
static func dress(vehicle: Node3D) -> bool:
	var look := kind(vehicle)
	if look == "" or not on() or vehicle.has_node("Toy body"):
		return false
	var leaf: Node3D = null
	for node in vehicle.find_children("*", "Node3D", true, false):
		if node.get_script() == Doors.Door:
			leaf = node
		if node is Label3D and KEPT_LABELS.has(str(node.name)):
			var keep: Array = KEPT_LABELS[str(node.name)]
			node.position = Vector3(keep[0], node.position.y, signf(node.position.z) * float(keep[1]))
			node.pixel_size *= float(keep[2])
		elif node is GeometryInstance3D:
			node.visible = false
	_part(vehicle, "Toy body", look + "_body")
	if leaf != null:
		_part(leaf, "Toy door", look + "_door")
	for child in vehicle.get_children():
		if str(child.get_meta("word_key", "")) == "wheel" and child is Node3D:
			# The old wheel nodes are turned their own way; this one's axle lies along the car's z.
			var size := Vector3.ONE * (.36 if look == "police" else .34)
			_part(child, "Toy wheel", "wheel").basis = child.basis.inverse() * Basis.from_scale(size)
	# Named and placed for vehicle_headlights.gd and emergency_lights.gd, which find them by name.
	_part(vehicle, "Toy headlights", look + "_front_lights")
	_part(vehicle, "Toy taillights", look + "_rear_lights")
	if look == "police":
		for side in ["red", "blue"]:
			var lens := StandardMaterial3D.new()
			lens.albedo_color = Color(.9, .1, .12) if side == "red" else Color(.06, .32, .96)
			lens.emission_enabled = true
			lens.emission = lens.albedo_color
			lens.emission_energy_multiplier = .15
			_part(vehicle, "Toy beacon " + side, "police_beacon_" + side).material_override = lens
	return true

## The mesh of a part starts at its own origin, stored in its "at" metadata.
static func _part(parent: Node3D, title: String, file: String) -> MeshInstance3D:
	if _paint == null:
		_paint = StandardMaterial3D.new()
		_paint.vertex_color_use_as_albedo = true
		_paint.vertex_color_is_srgb = true
		_paint.roughness = .6
	var part := MeshInstance3D.new()
	part.name = title
	part.mesh = load(FOLDER + file + ".res")
	part.material_override = _paint
	part.position = part.mesh.get_meta("at", Vector3.ZERO)
	parent.add_child(part)
	return part
