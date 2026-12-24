extends RefCounted
## Paths outside the park, joined up (24 Dec 2026; docs/evidence/soft-outdoors-20261223/README.md):
## every pier, door and gate has a walk to the pavement, the car park drives are straight, and
## strips that led nowhere are gone. Town coordinates (+X west, +Z north).

## New walks: [name, points (x, z), width, top]. Drawn like the other entrance walks.
const WALKS := [
	["Home front walk", [[1.0, 51.9], [1.0, 56.9]], 2.4, .06, false],
	["South pier walk", [[10.0, 12.7], [23.0, 12.7], [28.4, 14.4], [30.0, 20.0], [30.0, 34.0], [30.0, 56.9]], 2.2, .02, true],
	["South pier walk", [[12.0, 11.8], [12.0, 14.1]], 4.0, .03, false],
	["West pier walk", [[110.6, 186.2], [128.0, 186.2], [145.0, 186.2], [152.5, 183.6], [157.0, 176.8], [161.0, 172.8], [164.8, 172.0]], 2.4, .02, true],
	["East pier walk", [[-120.0, 99.4], [-127.0, 99.4], [-133.5, 97.9], [-140.0, 95.0], [-150.0, 94.6], [-158.0, 97.6], [-162.6, 104.2], [-166.6, 108.2], [-171.8, 109.0]], 2.4, .02, true],
	["Airport walk", [[-74.0, 224.6], [-74.0, 242.8]], 2.6, .07, false],
	["Airport walk", [[-72.7, 229.6], [-94.7, 229.6]], 2.6, .062, false],
	["Airport walk", [[-96.0, 228.3], [-96.0, 235.8]], 2.6, .062, false],
	["Farm walk", [[66.0, 109.6], [66.0, 85.0]], 3.0, .14, false],
	["Farm walk", [[67.5, 89.0], [77.4, 89.0]], 1.8, .135, false],
	["Farm walk", [[78.3, 89.9], [78.3, 77.6]], 1.8, .135, false],
]
## What the town map draws for a walk with branches: one line that goes down each and back.
const MAP_LINES := {
	"Airport walk": [[-74.0, 224.6], [-74.0, 229.6], [-96.0, 229.6], [-96.0, 235.8], [-96.0, 229.6], [-74.0, 229.6], [-74.0, 242.8]],
	"Farm walk": [[66.0, 109.6], [66.0, 89.0], [78.3, 89.0], [78.3, 77.6], [78.3, 89.0], [66.0, 89.0], [66.0, 85.0]],
}
const LINK := Rect2(104.8, 214.2, 9.4, 4.4)   # the lane between the sports and furniture car parks
const SPORTS_DRIVE_X := 92.0
const DRIVE_HALF := 3.4
const CORNER := Vector2(87.0, 184.0)          # centre of the ring road's north-west bend
const SPORTS_OPENING := 1.0                    # from this angle the bend is open for the sports drive
## The pavement and kerb in cross-section: radius from the bend's centre and height, outwards.
const PAVEMENT := [[21.4, .06], [21.4, .19], [23.7, .19], [24.3, -.03]]
const KERB := [[21.4, .055], [21.4, .194], [21.64, .194]]

static func build(town: Node3D, game) -> void:
	var paving: Material = (town.get_node("Bank entrance connection") as MeshInstance3D).material_override
	var colour = town.get_node("Bank entrance connection").get_meta("map_color")
	var land = preload("res://scripts/world/natural_town_layout.gd").new()
	land.game = game
	var strips := {}
	for walk in WALKS:
		var line := _line(walk[1])
		if walk[4]:
			line = land.smooth(Array(line))
		if not strips.has(walk[0]):
			strips[walk[0]] = {"points": PackedVector3Array(), "ids": PackedInt32Array(), "line": _line(MAP_LINES[walk[0]]) if MAP_LINES.has(walk[0]) else line, "width": walk[2]}
		_strip(strips[walk[0]], line, walk[2], walk[3])
	for title in strips:
		var view := _view(town, title, strips[title])
		view.material_override = paving
		view.set_meta("map_kind", "ribbon")
		view.set_meta("map_color", colour)
		view.set_meta("map_ribbon_points", strips[title].line)
		view.set_meta("map_ribbon_width", strips[title].width)
	_sports_drive(town)
	_lot_link(town)
	_kerbs(town)
	_merge_kerbs(town)
	for part in [["Loop road sidewalks", PAVEMENT], ["Loop road curbs", KERB]]:
		_close_bend(town.get_node(part[0]), part[1])
	_zoo(town)
	# The first stripe of the hospital's crossing stayed behind when the crossing moved 9 m.
	(town.get_node("Reference crossing") as Node3D).position.x = 65.0
	preload("res://scripts/buildings/road_markings.gd").build(town)
	print("BASE joined_paths: %d walks" % strips.size())

static func _line(spots: Array) -> PackedVector3Array:
	var line := PackedVector3Array()
	for p in spots:
		line.append(Vector3(p[0], 0, p[1]))
	return line

static func _strip(into: Dictionary, line: PackedVector3Array, width: float, top: float) -> void:
	for i in line.size():
		var ahead := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side := Vector3(-ahead.z, 0, ahead.x) * width * .5
		var at := Vector3(line[i].x, top, line[i].z)
		into.points.append_array(PackedVector3Array([at + side, at - side]))
		if i > 0:
			var k: int = into.points.size() - 2
			into.ids.append_array(PackedInt32Array([k - 2, k - 1, k, k - 1, k + 1, k]))

static func _view(parent: Node3D, title: String, from: Dictionary) -> MeshInstance3D:
	var normals: PackedVector3Array = from.get("normals", PackedVector3Array())
	if normals.is_empty():
		normals.resize(from.points.size())
		normals.fill(Vector3.UP)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = from.points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = from.ids
	var view := MeshInstance3D.new()
	view.name = title
	view.mesh = ArrayMesh.new()
	view.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(view, true)
	return view

## Every car park's kerb stones become one mesh (each stone was a draw of its own). They have no
## body, word or click area.
static func _merge_kerbs(town: Node3D) -> void:
	var dressing := town.get_node("OutdoorDressing")
	var lots := []
	for node in town.get_children():
		if node.get_meta("blueprint_parking", false):
			lots.append(node)
	var groups := {}
	var stones := 0
	for node in dressing.get_children():
		if not str(node.name).begins_with("Car park kerb"):
			continue
		assert(node.get_child_count() == 0 and node.get_meta_list().is_empty(), "joined_paths: %s holds something" % node.name)
		var nearest: Node3D = lots[0]
		for lot in lots:
			if lot.position.distance_to(node.position) < nearest.position.distance_to(node.position):
				nearest = lot
		var key := "%s kerb" % nearest.name
		if not groups.has(key):
			groups[key] = {"points": PackedVector3Array(), "normals": PackedVector3Array(), "ids": PackedInt32Array(), "first": node}
		var box: Array = (node.mesh as Mesh).surface_get_arrays(0)
		var first: int = groups[key].points.size()
		for i in box[Mesh.ARRAY_VERTEX].size():
			groups[key].points.append(node.transform * box[Mesh.ARRAY_VERTEX][i])
			groups[key].normals.append(node.transform.basis * box[Mesh.ARRAY_NORMAL][i])
		for i in box[Mesh.ARRAY_INDEX]:
			groups[key].ids.append(first + i)
		stones += 1
	for key in groups:
		var first: MeshInstance3D = groups[key].first
		var view := _view(dressing, key, groups[key])
		view.material_override = first.material_override if first.material_override else first.mesh.surface_get_material(0)
		view.visibility_range_end = first.visibility_range_end
		view.visibility_range_end_margin = first.visibility_range_end_margin
	for node in dressing.get_children():
		if str(node.name).begins_with("Car park kerb"):
			dressing.remove_child(node)
			node.free()
	print("BASE joined_paths: %d kerb stones now %d meshes" % [stones, groups.size()])

## Moves a drive's cross-sections onto a straight line; mesh, collision and map points alike.
static func _straighten(drive: MeshInstance3D, from: Vector3, to: Vector3, half: float) -> void:
	var arrays := drive.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var rows := points.size() / 2
	var ahead := (to - from).normalized()
	var side := Vector3(-ahead.z, 0, ahead.x) * half
	if (points[1] - points[0]).dot(side) > 0.0:
		side = -side
	var line := PackedVector3Array()
	for i in rows:
		var at := from.lerp(to, float(i) / (rows - 1))
		points[i * 2] = at + side
		points[i * 2 + 1] = at - side
		line.append(Vector3(at.x, 0, at.z))
	arrays[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(drive.mesh.surface_get_primitive_type(0), arrays)
	mesh.surface_set_material(0, drive.mesh.surface_get_material(0))
	drive.mesh = mesh
	drive.set_meta("reference_road_points", line)
	drive.set_meta("reference_road_width", half * 2.0)
	_match_body(drive)

static func _match_body(view: MeshInstance3D) -> void:
	for node in view.find_children("*", "CollisionShape3D", true, false):
		var shape := ConcavePolygonShape3D.new()
		shape.backface_collision = (node.shape as ConcavePolygonShape3D).backface_collision
		shape.set_faces(view.mesh.get_faces())
		node.shape = shape

static func _sports_drive(town: Node3D) -> void:
	_straighten(town.get_node("Sports parking drive"), Vector3(SPORTS_DRIVE_X, .085, 204.6), Vector3(SPORTS_DRIVE_X, .085, 214.4), DRIVE_HALF)

## The furniture car park's drive ran at a slant across the lawn into the bend. It now joins the
## sports car park next door by a short straight lane and shares its way out.
static func _lot_link(town: Node3D) -> void:
	var drive := town.get_node("Furniture parking drive") as MeshInstance3D
	var z := LINK.get_center().y
	_straighten(drive, Vector3(LINK.position.x, .095, z), Vector3(LINK.end.x, .095, z), LINK.size.y * .5)
	drive.remove_meta("refined_driveway")

static func _kerbs(town: Node3D) -> void:
	var dressing := town.get_node("OutdoorDressing")
	_span(dressing, "Car park kerb18", 0, [[86.7, SPORTS_DRIVE_X - DRIVE_HALF]])
	_span(dressing, "Car park kerb19", 0, [[SPORTS_DRIVE_X + DRIVE_HALF, 105.3]])
	_span(dressing, "Car park kerb20", 2, [[213.7, LINK.position.y], [LINK.end.y, 226.3]])
	_span(dressing, "Car park kerb17", 2, [[210.5, LINK.position.y], [LINK.end.y, 222.3]])
	_span(dressing, "Car park kerb15", 0, [[113.7, 138.3]])   # where the slanted drive came in
	_span(dressing, "Car park kerb35", 0, [[-83.0, -75.3], [-72.7, -63.7]])
	# Both hedges stood where the lane runs: one moves up its own edge, one to the south edge.
	var near := dressing.get_node("Car park hedge8") as Node3D
	near.position.z = LINK.end.y + .5 + (near.get_meta("nominal_size") as Vector3).x * .5
	var far := dressing.get_node("Car park hedge7") as Node3D
	far.position = Vector3(131.0, 0, 209.05)
	far.rotation = Vector3.ZERO

## Cuts a kerb to the given stretches along one axis (0 = x, 2 = z).
static func _span(dressing: Node, title: String, axis: int, stretches: Array) -> void:
	var first := dressing.get_node(title) as MeshInstance3D
	for i in stretches.size():
		var part := first
		if i > 0:
			part = first.duplicate() as MeshInstance3D
			part.name = title + " beyond"
			dressing.add_child(part, true)
		var box := (first.mesh as BoxMesh).duplicate() as BoxMesh
		var size := box.size
		size[axis] = stretches[i][1] - stretches[i][0]
		box.size = size
		part.mesh = box
		part.position[axis] = (stretches[i][0] + stretches[i][1]) * .5

## Fills the old opening in the bend's pavement: the lowered stretch goes, and the full
## cross-section is swept from one side of it to the other.
static func _close_bend(view: MeshInstance3D, profile: Array) -> void:
	var arrays := view.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var top: float = profile[1][1]
	var low := INF
	var high := -INF
	# The lowered stretch, by its kerb-side edge.
	for p in points:
		var from := Vector2(p.x, p.z) - CORNER
		if from.angle() < SPORTS_OPENING and from.x > 0.0 and from.y > 0.0 and absf(from.length() - 21.4) < .06 and p.y < top - .01 and p.y > profile[0][1] + .002:
			low = minf(low, from.angle())
			high = maxf(high, from.angle())
	var start := low
	var stop := high
	var uv_a := Vector2.INF
	var uv_b := Vector2.INF
	# Out to the nearest full-height rows on both sides.
	var best_a := -INF
	var best_b := INF
	for i in points.size():
		var from := Vector2(points[i].x, points[i].z) - CORNER
		if from.x > 0.0 and from.y > 0.0 and absf(from.length() - 21.4) < .06 and absf(points[i].y - top) < .003:
			var turn := from.angle()
			if turn < low and turn > best_a:
				best_a = turn
				uv_a = uvs[i]
			if turn > high and turn < best_b:
				best_b = turn
				uv_b = uvs[i]
	start = best_a
	stop = best_b
	var kept := PackedInt32Array()
	for i in range(0, ids.size(), 3):
		var inside := true
		for k in 3:
			var p := points[ids[i + k]]
			var from := Vector2(p.x, p.z) - CORNER
			if from.x <= 0.0 or from.y <= 0.0 or from.length() < 21.2 or from.angle() < start - .004 or from.angle() > stop + .004:
				inside = false
		if not inside:
			kept.append_array([ids[i], ids[i + 1], ids[i + 2]])
	var removed := (ids.size() - kept.size()) / 3
	var steps := 16
	for piece in profile.size() - 1:
		var r0: float = profile[piece][0]
		var r1: float = profile[piece + 1][0]
		var y0: float = profile[piece][1]
		var y1: float = profile[piece + 1][1]
		var first := points.size()
		for s in steps + 1:
			var turn := lerpf(start, stop, float(s) / steps)
			var out := Vector3(cos(turn), 0, sin(turn))
			var normal := (Vector3.UP * (r1 - r0) - out * (y1 - y0)).normalized()
			for end in [[r0, y0], [r1, y1]]:
				points.append(Vector3(CORNER.x, end[1], CORNER.y) + out * end[0])
				norms.append(normal)
				uvs.append(Vector2(lerpf(uv_a.x, uv_b.x, float(s) / steps), uv_a.y))
		for s in steps:
			var k := first + s * 2
			kept.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = kept
	for other in Mesh.ARRAY_MAX:
		if other not in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_INDEX]:
			arrays[other] = null
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, view.mesh.surface_get_material(0))
	view.mesh = mesh
	_match_body(view)
	print("BASE joined_paths: %s closed from %.1f to %.1f degrees, %d triangles out" % [view.name, rad_to_deg(start), rad_to_deg(stop), removed])

## The zoo's side arms and the arm behind the plaza ended at closed fences: one walk now leads from
## the gate to the round plaza. The old visitor walk under it keeps only its step outside the gate.
static func _zoo(town: Node3D) -> void:
	var zoo := town.get_node("ParkZoo")
	var cross := zoo.get_node("ZooZones/Zoo cross path")
	cross.get_parent().remove_child(cross)
	cross.free()
	for part in [["ZooZones/Zoo path", 104.0, 126.0], ["Visitor walk", 125.9, 126.7]]:
		var view := zoo.get_node(part[0]) as MeshInstance3D
		var box := (view.mesh as BoxMesh).duplicate() as BoxMesh
		box.size.z = part[2] - part[1]
		view.mesh = box
		view.position.z = (part[1] + part[2]) * .5
