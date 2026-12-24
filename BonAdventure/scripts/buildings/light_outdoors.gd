extends RefCounted
## The outdoors made lighter again (24 Dec 2026, user: no lag; docs/evidence/soft-outdoors-20261223/README.md):
## walks, forecourts and kerbs of one part of town share a draw, the zoo's four pens and two ponds are
## one draw each, piers and parasols have fewer sides, and the flat beach and shallows fewer triangles.
const Kit := preload("res://scripts/world/soft_kit.gd")
const Soft := preload("res://scripts/buildings/soft_outdoors.gd")
const Roofs := preload("res://scripts/buildings/soft_roofs.gd")
const Palette := preload("res://scripts/core/game_palette.gd")
const Joined := preload("res://scripts/buildings/joined_paths.gd")
const EAST_GATE := 139.0                       # z of the park's east gate walk
const LIGHT := Palette.TRIM
const PENS := {"SAVANNA": "d8c987", "FOREST": "8bb068", "BAMBOO GROVE": "a3cb74", "WILDLIFE PLAINS": "b3c978"}
const KEEP := {"Island beaches": .55, "Coastal shallows": .5}   # share of the triangles kept

static func build(town: Node3D) -> void:
	var before := _triangles(town)
	_forecourts(town)
	_road_seam(town)
	_join_paving(town)
	_pens(town)
	_ponds(town)
	_piers(town)
	_picnics(town)
	for title in KEEP:
		_flatten(town.get_node(title), KEEP[title])
	print("BASE light_outdoors: %d triangles before, %d after" % [before, _triangles(town)])

static func _triangles(town: Node3D) -> int:
	var sum := 0
	for view: MeshInstance3D in town.find_children("*", "MeshInstance3D", true, false):
		if view.mesh != null and view.is_visible_in_tree():
			sum += view.mesh.get_faces().size() / 3
	return sum

static func _hang(parent: Node, title: String, points: PackedVector3Array, normals: PackedVector3Array, ids: PackedInt32Array, colours := PackedColorArray()) -> MeshInstance3D:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = ids
	if not colours.is_empty():
		arrays[Mesh.ARRAY_COLOR] = colours
	var view := MeshInstance3D.new()
	view.name = title
	view.mesh = ArrayMesh.new()
	view.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(view, true)
	return view

## Pizza and Burger's forecourt lay over its parking bays and stopped short of the wall: it now runs
## from the wall to the bays (user, 24 Dec 2026: no odd paths). The strip north of the supermarket's
## door led nowhere: it is now a walk from the pavement at the park's east gate to that door, and the
## crossing that ended at the zoo's fence has moved 13 m to the gate.
static func _forecourts(town: Node3D) -> void:
	var pad := town.get_node("OutdoorDressing/Forecourt paving10") as MeshInstance3D
	var box := BoxMesh.new()
	box.size = Vector3(20.0, .11, 7.1)
	pad.mesh = box
	pad.position = Vector3(-86.0, .03, 45.95)
	var strip := town.get_node("OutdoorDressing/Forecourt paving8")
	strip.get_parent().remove_child(strip)
	strip.free()
	var bank := town.get_node("Bank entrance connection") as MeshInstance3D
	var parts := {"points": PackedVector3Array(), "ids": PackedInt32Array()}
	var line := PackedVector3Array([Vector3(-119.4, 0, EAST_GATE), Vector3(-130.1, 0, EAST_GATE)])
	Joined._strip(parts, line, 2.4, .06)
	Joined._strip(parts, PackedVector3Array([Vector3(-128.9, 0, EAST_GATE - 1.2), Vector3(-128.9, 0, 127.5)]), 2.4, .06)
	var walk := Joined._view(town, "Supermarket walk", parts)
	walk.material_override = bank.material_override
	walk.set_meta("map_kind", "ribbon")
	walk.set_meta("map_color", bank.get_meta("map_color"))
	walk.set_meta("map_ribbon_points", PackedVector3Array([line[0], Vector3(-128.9, 0, EAST_GATE), Vector3(-128.9, 0, 127.5)]))
	walk.set_meta("map_ribbon_width", 2.4)
	var moved := 0
	for i in range(64, 73):
		var stripe := town.get_node("Reference crossing%d" % i) as Node3D
		assert(absf(stripe.position.z - 126.0) < .1 and stripe.position.x < -100.0, "light_outdoors: not the zoo crossing")
		stripe.position.z = EAST_GATE
		moved += 1
	# The birch that stood on the new walk moves 2 m.
	for node in town.get_node("OutdoorDressing").get_children():
		if node is Node3D and node.has_meta("word_key") and Vector2(node.position.x + 124.2, node.position.z - EAST_GATE).length() < 2.6:
			print("BASE light_outdoors: %s %s at %s moved off the walk" % [node.name, node.get_meta("word_key"), node.position])
			node.position.z = EAST_GATE + 2.7
	preload("res://scripts/buildings/road_markings.gd").build(town)
	print("BASE light_outdoors: %d stripes now at the east gate" % moved)

## Where the ring road's first and last pieces meet, a wedge of grass showed across half the road: the
## first cross-section now starts on the last one's line.
static func _road_seam(town: Node3D) -> void:
	var moved := 0
	for title in ["Loop road sidewalks", "Loop road curbs", "Curving neighborhood road"]:
		var view := town.get_node(title) as MeshInstance3D
		var old := view.mesh as ArrayMesh
		var mesh := ArrayMesh.new()
		mesh.resource_name = old.resource_name
		for s in old.get_surface_count():
			var arrays := old.surface_get_arrays(s)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for i in points.size():
				if points[i].x > 103.0 and points[i].z > 184.1 and points[i].z < 184.4:
					points[i].z = 184.0
					moved += 1
			arrays[Mesh.ARRAY_VERTEX] = points
			mesh.add_surface_from_arrays(old.surface_get_primitive_type(s), arrays, [], {}, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			mesh.surface_set_material(s, old.surface_get_material(s))
		view.mesh = mesh
	print("BASE light_outdoors: %d corners closed the road's seam" % moved)

# --- Paving --------------------------------------------------------------------------------------

static func _area(at: Vector3) -> String:
	if at.z > 200.0:
		return "north-west" if at.x > 85.0 else ("north" if at.x > -25.0 else "north-east")
	if at.x > 100.0:
		return "west"
	if at.x < -110.0:
		return "east"
	return "south" if at.z < 62.0 else ""

## Every flat piece in the walks' paving or the kerbs' stone, joined by part of town. The entrance walks
## keep their nodes, hidden: the town map reads their lines from them.
static func _join_paving(town: Node3D) -> void:
	var holder := town.get_node("OutdoorDressing")
	var paving: Material = (town.get_node("Bank entrance connection") as MeshInstance3D).material_override
	var stone: Material = (holder.get_node("Bank parking kerb") as MeshInstance3D).material_override
	# Walks away from the car parks: plain colour, so the game merges them with the small things around.
	var plain := StandardMaterial3D.new()
	plain.albedo_color = Color("ece0c6")
	plain.roughness = 1.0
	for title in ["Farm walk", "South pier walk", "Home front walk"]:
		(town.get_node(title) as MeshInstance3D).material_override = plain
	var groups := {}
	var count := 0
	for node in town.get_children() + holder.get_children():
		var view := node as MeshInstance3D
		if view == null or view.mesh == null or not view.material_override in [paving, stone] or view.get_child_count() > 0 or view.has_meta("range_trimmed"):
			continue
		var place: Transform3D = town.global_transform.affine_inverse() * view.global_transform
		var area := _area(place * view.mesh.get_aabb().get_center())
		if area == "":
			continue
		var key := "%s %s" % ["Kerbs" if view.material_override == stone else "Walks", area]
		if not groups.has(key):
			groups[key] = {"points": PackedVector3Array(), "normals": PackedVector3Array(), "ids": PackedInt32Array(), "material": view.material_override}
		var into: Dictionary = groups[key]
		for s in view.mesh.get_surface_count():
			var arrays: Array = view.mesh.surface_get_arrays(s)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var first: int = into.points.size()
			into.points.append_array(place * points)
			if arrays[Mesh.ARRAY_NORMAL] != null:
				for n in arrays[Mesh.ARRAY_NORMAL]:
					into.normals.append((place.basis * n).normalized())
			else:
				for i in points.size():
					into.normals.append(Vector3.UP)
			var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			if ids.is_empty():
				if view.mesh is ArrayMesh and (view.mesh as ArrayMesh).surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLE_STRIP:
					for i in points.size() - 2:
						ids.append_array(PackedInt32Array([i, i + 1, i + 2] if i % 2 == 0 else [i + 1, i, i + 2]))
				else:
					ids = PackedInt32Array(range(points.size()))
			for i in ids:
				into.ids.append(first + i)
		count += 1
		if view.has_meta("map_kind"):
			view.visible = false
		else:
			view.get_parent().remove_child(view)
			view.free()
	for key in groups:
		var into: Dictionary = groups[key]
		var view := _hang(holder, key, into.points, into.normals, into.ids)
		view.material_override = into.material
		# Counted from the middle of the group: gone where its nearest piece is lost in the haze.
		view.visibility_range_end = (70.0 if key.begins_with("Kerbs") else 85.0) + Vector2(view.mesh.get_aabb().size.x, view.mesh.get_aabb().size.z).length() * .5
	print("BASE light_outdoors: %d paving pieces now %d" % [count, groups.size()])

# --- Zoo -----------------------------------------------------------------------------------------

## The four pens as one mesh, tinted by its vertices. The old slabs stay, hidden: they are the animals'
## limits (park_animals.gd ZOO_LAWNS).
static func _pens(town: Node3D) -> void:
	var zoo := town.get_node("ParkZoo")
	var points := PackedVector3Array()
	var colours := PackedColorArray()
	var ids := PackedInt32Array()
	for title: String in PENS:
		var view := zoo.get_node("Zone ground " + title) as MeshInstance3D
		var box: AABB = view.transform * view.mesh.get_aabb()
		var first := points.size()
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			points.append(Vector3(box.position.x + box.size.x * corner.x, box.end.y, box.position.z + box.size.z * corner.y))
			colours.append(Color(PENS[title]))
		ids.append_array(PackedInt32Array([first, first + 1, first + 2, first, first + 2, first + 3]))
		view.visible = false
	var normals := PackedVector3Array()
	normals.resize(points.size())
	normals.fill(Vector3.UP)
	var ground := (load("res://shaders/grass.tres") as ShaderMaterial).duplicate() as ShaderMaterial
	ground.set_shader_parameter("vertex_tint", 1.0)
	_hang(zoo, "Pen ground", points, normals, ids, colours).material_override = ground

static func _ponds(town: Node3D) -> void:
	var zones := town.get_node("ParkZoo/ZooZones") as Node3D
	var kit := Kit.new()
	kit.begin()
	var ponds: Array[MeshInstance3D] = []
	for view: MeshInstance3D in zones.find_children("*", "MeshInstance3D", false, false):
		if view.mesh is ArrayMesh and view.mesh.resource_name == "Zoo pond":
			ponds.append(view)
	assert(ponds.size() == 2, "light_outdoors: %d ponds" % ponds.size())
	for view in ponds:
		for s in view.mesh.get_surface_count():
			Soft._append_coloured(kit, view.mesh, s, ponds[0].transform.affine_inverse() * view.transform)
	ponds[0].mesh = kit.finish("Zoo ponds")
	ponds[1].mesh = null

# --- Coast ---------------------------------------------------------------------------------------

static func _piers(town: Node3D) -> void:
	for title in ["South pier", "West pier", "East pier"]:
		var view: MeshInstance3D = town.get_node(title).find_children("*", "MeshInstance3D", false, false)[0]
		var size := view.mesh.get_aabb().size
		var turn := Vector3(0, PI / 2, 0) if size.x > size.z else Vector3.ZERO
		var yaw := Basis.from_euler(turn)
		var length := maxf(size.x, size.z)
		var width := 4.0
		var wood: Color = Soft.PLANK
		var woods: Array[Color] = [wood, wood.lightened(.08), wood.darkened(.07), wood.lightened(.03)]
		var kit := Kit.new()
		kit.begin()
		var count := roundi(length)
		var step := length / count
		var w := width * .5
		for k in count:
			var middle := -length * .5 + step * (k + .5)
			var a := middle - step * .5 + .03
			var b := middle + step * .5 - .03
			var tint := Kit.hex(woods[(k * 7 + k / 3) % 4])
			Roofs._quad(kit, yaw * Vector3(-w, .09, a), yaw * Vector3(w, .09, a), yaw * Vector3(w, .09, b), yaw * Vector3(-w, .09, b), Vector3.UP, tint)
			for x: float in [-w, w]:
				Roofs._quad(kit, yaw * Vector3(x, .09, a), yaw * Vector3(x, .09, b), yaw * Vector3(x, -.05, b), yaw * Vector3(x, -.05, a), yaw * Vector3(signf(x), 0, 0), tint)
		# The dark beam under the planks also closes the gaps between them.
		kit.bx(Vector3.DOWN * .06, Vector3(width - .1, .16, length), Kit.hex(wood.darkened(.3)), Kit.MATTE, turn)
		for side in [-1, 1]:
			for k in 5:
				var at: Vector3 = yaw * Vector3(side * (w + .16), 0, -length * .5 + .4 + k * (length - .8) / 4.0)
				kit.cyl(at + Vector3.DOWN * .35, Vector3(.3, 1.9, .3), Kit.hex(wood.darkened(.2)), Kit.MATTE, Vector3.ZERO, 6)
				kit.cyl(at + Vector3.UP * .66, Vector3(.36, .16, .36), Kit.hex(Palette.COBALT), Kit.MATTE, Vector3.ZERO, 6, .6)
		view.mesh = kit.finish("Soft pier")

static func _picnics(town: Node3D) -> void:
	var ground := (town.get_node("Island beaches") as MeshInstance3D).mesh.generate_triangle_mesh()
	for title: String in Soft.PICNICS:
		var view := town.find_child(title, true, false) as MeshInstance3D
		var kit := Kit.new()
		kit.begin()
		if title == "Sailing boats":
			var boats := _without(view.mesh, Soft.PICNICS[title])
			for s in boats.get_surface_count():
				Soft._append_coloured(kit, boats, s, Transform3D.IDENTITY)
		for spot in Soft.PICNICS[title]:
			var at: Vector3 = spot[0]
			at.y = ground.intersect_segment(at + Vector3.UP * 4, at - Vector3.UP * 4).position.y - .02
			_picnic(kit, at, spot[1], Soft.CLOTH[spot[2]], spot[3])
		view.mesh = kit.finish(title)

## The mesh without the triangles near the picnic spots.
static func _without(mesh: Mesh, spots: Array) -> ArrayMesh:
	var left := ArrayMesh.new()
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
		var kept := PackedInt32Array()
		for i in range(0, ids.size(), 3):
			var p := points[ids[i]]
			if not spots.any(func(spot: Array) -> bool: return Vector2(p.x - spot[0].x, p.z - spot[0].z).length() < 4.0):
				kept.append_array(PackedInt32Array([ids[i], ids[i + 1], ids[i + 2]]))
		if kept.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = kept
		left.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		left.surface_set_material(left.get_surface_count() - 1, mesh.surface_get_material(s))
	return left

static func _picnic(kit: Kit, at: Vector3, turn: float, tint: Color, extra: String) -> void:
	var yaw := Basis(Vector3.UP, turn)
	var put := func(p: Vector3) -> Vector3: return at + yaw * p
	var lean := Vector3(0, turn, .13)
	var tilt := Basis.from_euler(lean)
	kit.cyl(put.call(Vector3(-.14, 1.15, 0)), Vector3(.1, 2.5, .1), Kit.hex(LIGHT), Kit.MATTE, lean, 5)
	kit.cyl(put.call(Vector3(0, .05, 0)), Vector3(.7, .18, .7), Kit.hex(Color("ecd39c")), Kit.MATTE, Vector3.ZERO, 6, .3)
	var crown: Vector3 = put.call(Vector3(-.3, 2.5, 0))
	var top: Vector3 = crown + tilt * Vector3(0, .02, 0)
	for k in 8:
		var hue: Color = tint if k % 2 == 0 else LIGHT
		var from := Vector3(cos(k * TAU / 8), 0, sin(k * TAU / 8))
		var to := Vector3(cos((k + 1) * TAU / 8), 0, sin((k + 1) * TAU / 8))
		var out := (from + to).normalized()
		var a: Vector3 = crown + tilt * (from * .85 + Vector3.DOWN * .2)
		var b: Vector3 = crown + tilt * (to * .85 + Vector3.DOWN * .2)
		var c: Vector3 = crown + tilt * (to * 1.38 + Vector3.DOWN * .6)
		var d: Vector3 = crown + tilt * (from * 1.38 + Vector3.DOWN * .6)
		Roofs._quad(kit, a, b, top, top, tilt * (out + Vector3.UP * 2.6).normalized(), Kit.hex(hue))
		Roofs._quad(kit, d, c, b, a, tilt * (out + Vector3.UP * 1.3).normalized(), Kit.hex(hue))
		# From below one cloth reaches from the rim to the pole.
		Roofs._quad(kit, d, c, top, top, tilt * (Vector3.DOWN - out * .4).normalized(), Kit.hex(hue.darkened(.14)))
	kit.cyl(crown + Vector3.UP * .06, Vector3(.16, .16, .16), Kit.hex(Palette.COBALT), Kit.MATTE, Vector3.ZERO, 5, .5)
	for side in [-1, 1]:
		var hue: Color = tint if side == 1 else Palette.COBALT.lightened(.25)
		var spin := Vector3(0, turn + side * .06, 0)
		var lay := Basis.from_euler(spin)
		var middle: Vector3 = put.call(Vector3(side * .75 + .1, .05, 1.1))
		kit.bx(middle, Vector3(.95, .05, 1.9), Kit.hex(LIGHT), Kit.MATTE, spin)
		for z: float in [-.6, .6]:
			var c: Vector3 = middle + lay * Vector3(0, .032, z)
			Roofs._quad(kit, c + lay * Vector3(-.475, 0, -.1), c + lay * Vector3(.475, 0, -.1), c + lay * Vector3(.475, 0, .1), c + lay * Vector3(-.475, 0, .1), Vector3.UP, Kit.hex(hue))
	kit.bx(put.call(Vector3(-1.25, .2, .1)), Vector3(.62, .36, .42), Kit.hex(Palette.WOOD), Kit.MATTE, Vector3(0, turn + .3, 0))
	kit.bx(put.call(Vector3(-1.25, .4, .1)), Vector3(.66, .08, .46), Kit.hex(Soft.CORAL), Kit.MATTE, Vector3(0, turn + .3, 0))
	var o: Vector3 = put.call(Vector3(2.1, 0, .2))
	match extra:
		"castle":
			var wet := Kit.hex(Color("dcb67c"))
			kit.bx(o + Vector3.UP * .2, Vector3(.8, .46, .8), wet, Kit.MATTE, Vector3(0, turn, 0))
			for x in [-1, 1]:
				for z in [-1, 1]:
					kit.cyl(o + yaw * Vector3(x * .42, .3, z * .42), Vector3(.34, .7, .34), wet, Kit.MATTE, Vector3.ZERO, 6, .85)
			kit.cyl(o + Vector3(0, .62, 0), Vector3(.05, .5, .05), Kit.hex(Palette.WOOD), Kit.MATTE, Vector3.ZERO, 4)
			kit.prism(o + Vector3(.14, .78, 0), Vector3(.2, .28, .03), Kit.hex(Soft.CORAL), Kit.MATTE, Vector3(0, 0, -PI / 2))
		"ring":
			# Twelve segments, three coral for each cream one: no extra blocks on top.
			for k in 12:
				var from := Vector3(cos(k * TAU / 12), 0, sin(k * TAU / 12))
				var to := Vector3(cos((k + 1) * TAU / 12), 0, sin((k + 1) * TAU / 12))
				var out := (from + to).normalized()
				var hue := Kit.hex(LIGHT if k % 3 == 0 else Soft.CORAL)
				var low := o + Vector3.UP * .04
				var high := o + Vector3.UP * .28
				Roofs._quad(kit, low + from * .56, low + to * .56, high + to * .48, high + from * .48, (out * 2.0 + Vector3.UP).normalized(), hue)
				Roofs._quad(kit, high + from * .48, high + to * .48, high + to * .36, high + from * .36, Vector3.UP, hue)
				Roofs._quad(kit, high + from * .36, high + to * .36, low + to * .28, low + from * .28, (Vector3.UP - out * 2.0).normalized(), hue)
		"board":
			var stand := Vector3(-.16, turn, 0)
			var up := Basis.from_euler(stand)
			kit.ball(o + up * Vector3(0, .95, 0), Vector3(.62, 2.3, .12), Kit.hex(LIGHT), Kit.MATTE, stand, 8)
			kit.bx(o + up * Vector3(0, .95, 0), Vector3(.12, 2.0, .13), Kit.hex(tint), Kit.MATTE, stand)
		"ball":
			for k in 6:
				Soft._ball_slice(kit, o + Vector3.UP * .32, .34, k, 6, Kit.hex([Soft.CORAL, LIGHT, Soft.SKY_BLUE][k % 3]))

## Fewer triangles in a nearly flat ground mesh. Its corners stay as they are (the town map reads them as
## the outline, and the collision has its own copy); only the list of triangles is thinned.
static func _flatten(view: MeshInstance3D, share: float) -> void:
	var made := ArrayMesh.new()
	var from := 0
	var to := 0
	for s in view.mesh.get_surface_count():
		var arrays := view.mesh.surface_get_arrays(s)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
		from += ids.size() / 3
		var firsts := {}
		var joined := PackedInt32Array()
		for i in ids:
			var key := points[i].snapped(Vector3.ONE * .001)
			if not firsts.has(key):
				firsts[key] = i
			joined.append(firsts[key])
		arrays[Mesh.ARRAY_INDEX] = joined
		var plain := ArrayMesh.new()
		plain.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var tool := SurfaceTool.new()
		tool.create_from(plain, 0)
		var thin := tool.generate_lod(.02, int(joined.size() * share))
		if thin.is_empty() or thin.size() >= ids.size():
			thin = ids
		arrays[Mesh.ARRAY_INDEX] = thin
		made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		made.surface_set_material(s, view.mesh.surface_get_material(s))
		to += thin.size() / 3
	view.mesh = made
	print("BASE light_outdoors: %s %d triangles, was %d" % [view.name, to, from])

# --- Park fence ----------------------------------------------------------------------------------

## The park's west fence ran one bay too far, onto the pavement where the ring road bends (24 Dec 2026):
## its last bay is gone and the end post stands where that bay began.
static func fence_corner(town: Node3D) -> void:
	const BAY := 2.5
	const KEEP_TO := 186.1                     # z where the last bay began
	var garden := town.get_node("PublicGarden")
	var cut := 0
	var moved := 0
	for view: MeshInstance3D in garden.find_children("Garden walks*", "MeshInstance3D", true, false):
		var place: Transform3D = town.global_transform.affine_inverse() * view.global_transform
		var reach: AABB = place * view.mesh.get_aabb()
		if reach.end.x < 94.0 or reach.position.x > 94.2 or reach.end.z < 188.0 or reach.position.z > 188.0:
			continue
		var old := view.mesh as ArrayMesh
		var mesh := ArrayMesh.new()
		mesh.resource_name = old.resource_name
		for s in old.get_surface_count():
			var arrays := old.surface_get_arrays(s)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
			var kept := PackedInt32Array()
			for i in range(0, ids.size(), 3):
				var low := INF
				var high := -INF
				var near := true
				for k in 3:
					var p: Vector3 = place * points[ids[i + k]]
					low = minf(low, p.z)
					high = maxf(high, p.z)
					near = near and absf(p.x - 94.1) < .36
				if near and low > KEEP_TO - .1 and high < 188.95 and ((high > KEEP_TO + .12 and low < 188.24) or (low < KEEP_TO + .1 and high > 188.4)):
					cut += 1
				else:
					kept.append_array([ids[i], ids[i + 1], ids[i + 2]])
			for i in points.size():
				var p: Vector3 = place * points[i]
				if absf(p.x - 94.1) < .37 and p.z > 188.24 and p.z < 188.96:
					points[i] = place.affine_inverse() * (p - Vector3(0, 0, BAY))
					moved += 1
			arrays[Mesh.ARRAY_VERTEX] = points
			arrays[Mesh.ARRAY_INDEX] = kept
			mesh.add_surface_from_arrays(old.surface_get_primitive_type(s), arrays, [], {}, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			mesh.surface_set_material(s, old.surface_get_material(s))
		view.mesh = mesh
	var solids := 0
	for shape: CollisionShape3D in garden.get_node("Garden iron solid").find_children("*", "CollisionShape3D", true, false):
		var at: Vector3 = town.global_transform.affine_inverse() * shape.global_position
		if absf(at.x - 94.1) > .05:
			continue
		if absf(at.z - (KEEP_TO + BAY * .5)) < .05:
			shape.get_parent().remove_child(shape)
			shape.free()
			solids += 1
		elif absf(at.z - (KEEP_TO + BAY)) < .05:
			shape.global_position = town.global_transform * (at - Vector3(0, 0, BAY))
			solids += 1
	print("BASE fence_corner: %d triangles gone, %d corners moved, %d solids changed" % [cut, moved, solids])
