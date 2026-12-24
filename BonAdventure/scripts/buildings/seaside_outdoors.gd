extends "res://scripts/buildings/outdoor_dressing.gd"
## Outdoors round (23 Dec 2026, approved by the user in Judgment; record
## docs/guides/TOWN_DESIGN_BRIEF.md "Seaside outdoors", numbers and pictures
## docs/evidence/outdoors-20261223/README.md). Base steps `blue_street_iron`, `sailing_boats`,
## `car_park_lemons` and `wildflowers`. On the outdoor dressing's keep-clear test (_blocked()): drives,
## lots, walks, doors, buildings, vehicles, people and the earlier dressing. Everything new is
## instanced: a lemon tree is one mesh, a flower patch one MultiMesh (one draw each).
const Kit := preload("res://scripts/world/soft_kit.gd")
const BakedMultimesh := preload("res://scripts/objects/baked_multimesh.gd")
const OUTDOORS := "SeasideOutdoors"

# --- Blue street iron --------------------------------------------------------------------------

## Node name (without its number) -> every dark metal part of the town's lamps, bins and benches.
const IRON_PARTS: Array[String] = ["Streetlight base", "Streetlight pole", "Streetlight arm", "Streetlight hood",
	"Post lamp post", "Post lamp cap", "Zoo lamp post", "Zoo lamp cap", "Zoo arch lantern", "Litter bin", "Litter bin rim",
	"Statue garden lantern", "Bridge lamp post collar", "Bridge globe lamp post", "Garden bench leg"]

static func paint_iron(town_root: Node3D, main) -> void:
	var blue: Material = main.material_for(Palette.COBALT)
	var number := RegEx.create_from_string("\\d+$")
	var painted := {}
	for path in ["", "OutdoorDressing", "PublicGarden", "ParkZoo/ZooZones"]:
		var top: Node = town_root if path == "" else town_root.get_node(path)
		for node in top.get_children():
			for part in ([node] + node.get_children() if str(node.name).begins_with("Streetlight") else [node]):
				var title := number.sub(str(part.name), "")
				if not title in IRON_PARTS:
					continue
				var views: Array = part.find_children("*", "MeshInstance3D", false, false)
				if part is MeshInstance3D:
					views.append(part)
				for view: MeshInstance3D in views:
					view.material_override = blue
				painted[title] = painted.get(title, 0) + 1
	for title in IRON_PARTS:
		assert(painted.has(title), "blue_street_iron: no " + title)
	# The slatted benches carry their colours in the vertices: one new mesh per old one.
	var redone := {}
	var iron := Palette.IRON.to_html(false)
	for view: MeshInstance3D in town_root.find_children("*", "MeshInstance3D", true, false):
		if not str(view.get_parent().name).begins_with("Park bench") or not view.mesh is ArrayMesh:
			continue
		if not redone.has(view.mesh):
			redone[view.mesh] = _recoloured(view.mesh, iron, Palette.COBALT)
		view.mesh = redone[view.mesh]
		painted["Park bench"] = painted.get("Park bench", 0) + 1
	print("BASE blue_street_iron: ", painted)

static func _recoloured(old: ArrayMesh, from: String, to: Color) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	mesh.resource_name = old.resource_name
	for s in old.get_surface_count():
		var arrays := old.surface_get_arrays(s)
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for i in colours.size():
			if colours[i].to_html(false) == from:
				colours[i] = to
		arrays[Mesh.ARRAY_COLOR] = colours
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		mesh.surface_set_material(s, old.surface_get_material(s))
	return mesh

# --- Setup shared by the planting steps ----------------------------------------------------------

func _open(town_root: Node3D, main) -> void:
	town = town_root
	game = main
	holder = town.get_node_or_null(OUTDOORS)
	if holder == null:
		holder = Node3D.new()
		holder.name = OUTDOORS
		town.add_child(holder)
	_collect()
	for rect in FORECOURTS:
		forecourts.append(Rect2(rect[0], rect[1], rect[2] - rect[0], rect[3] - rect[1]))
	for from in [town.get_node(HOLDER), holder]:
		for node in from.get_children():
			var title := str(node.name)
			if not node is Node3D or title.begins_with("Car park kerb") or title.begins_with("Forecourt"):
				continue
			if node.get_script() == TreeSpecies:
				spots.append([Vector2(node.position.x, node.position.z), 0.3, "a tree"])
				continue
			if title.begins_with("Post lamp post"):
				spots.append([Vector2(node.position.x, node.position.z), 1.0, "a lamp"])
			var box := _bounds(node)
			if box.size != Vector3.ZERO:
				rects.append([_rect(box).grow(0.1), "dressing " + title])

## What a pot or a flower can stand on. These lie at different heights (lawn -0.035, meadow 0.005, paving
## 0.085, the park's hills): everything is put on the highest one drawn at its place, a hair into it.
const GROUNDS: Array[String] = ["Natural town terrain", "Central Park meadow", "ParkZoo/LA GRANJA lawn", "PublicGarden/Rolling park ground"]
const SUNK := 0.005
var grounds: Array = []

func _ground(at: Vector2) -> float:
	if grounds.is_empty():
		var views: Array = GROUNDS.map(func(path: String) -> Node: return town.get_node(path))
		views.append_array(town.get_node(HOLDER).get_children().filter(func(n: Node) -> bool: return str(n.name).begins_with("Forecourt paving")))
		for view: MeshInstance3D in views:
			var place := view.transform
			var above := view.get_parent()
			while above != town:
				place = (above as Node3D).transform * place
				above = above.get_parent()
			grounds.append([view.mesh.generate_triangle_mesh(), place])
	var top := -INF
	for entry in grounds:
		var place: Transform3D = entry[1]
		var back := place.affine_inverse()
		var hit: Dictionary = entry[0].intersect_segment(back * Vector3(at.x, 5, at.y), back * Vector3(at.x, -2, at.y))
		if not hit.is_empty():
			top = maxf(top, (place * (hit.position as Vector3)).y)
	assert(is_finite(top), "seaside_outdoors: no ground at %s" % at)
	return top - SUNK

# --- Sailing boats -------------------------------------------------------------------------------

## Three little boats off the south beach, in front of the mountains that sky_decor.gd draws: one mesh.
const BOATS := [[Vector3(25, 0, -26), 1.0, 0.5], [Vector3(5, 0, -31), 1.15, -0.35], [Vector3(-10, 0, -29), 0.9, 0.9]]
const WATER_TOP := -0.6

func boats(town_root: Node3D, main) -> void:
	town = town_root
	game = main
	var kit := Kit.new()
	kit.begin()
	for boat in BOATS:
		var at: Vector3 = boat[0] + Vector3(0, WATER_TOP, 0)
		var size: float = boat[1]
		var turn := Vector3(0, boat[2], 0)
		var side := Basis.from_euler(turn)
		var put := func(offset: Vector3) -> Vector3: return at + side * (offset * size)
		kit.dome(put.call(Vector3(0, .12, 0)), Vector3(3.0, .8, 1.1) * size, Kit.hex(Palette.COBALT), Kit.MATTE, turn + Vector3(PI, 0, 0), 8)
		kit.cyl(put.call(Vector3(0, .5, 0)), Vector3(3.0, .1, 1.1) * size, Kit.hex(Palette.WHITEWASH), Kit.MATTE, turn, 8)
		kit.cyl(put.call(Vector3(-.1, 2.4, 0)), Vector3(.1, 4.0, .1) * size, Kit.hex(Palette.WOOD), Kit.MATTE, turn, 5)
		_sail(kit, put, Vector3(-.2, .9, 0), Vector3(-.2, 4.2, 0), Vector3(-1.5, .9, .15), Palette.WHITEWASH)
		_sail(kit, put, Vector3(.05, .9, 0), Vector3(.0, 3.8, 0), Vector3(1.35, .8, .1), Palette.WHITEWASH)
	var view := MeshInstance3D.new()
	view.name = "Sailing boats"
	view.mesh = kit.finish("Sailing boats")
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	town.add_child(view)
	print("BASE sailing_boats: %d triangles" % _triangles_of(view.mesh))

## A triangular sail seen from both sides.
func _sail(kit, put: Callable, a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	var points := PackedVector3Array([put.call(a), put.call(b), put.call(c)])
	var out := (points[1] - points[0]).cross(points[2] - points[0]).normalized()
	for way in [1.0, -1.0]:
		var ids := PackedInt32Array()
		kit._face(ids, points, 0, 1, 2, out * way)
		kit._emit(Vector3.ZERO, Vector3.ZERO, points, PackedVector3Array([out * way, out * way, out * way]), ids, Kit.hex(tint), Kit.MATTE)

func _triangles_of(mesh: ArrayMesh) -> int:
	var count := 0
	for s in mesh.get_surface_count():
		count += mesh.surface_get_array_index_len(s) / 3
	return count

# --- Lemon trees ---------------------------------------------------------------------------------

## Off the pad's building-side edge, on the lawn or the forecourt; never on the asphalt.
const LEMON_OFFSET := 0.85
const LEMON_RADIUS := 0.5
const LEMON_SPACING := 5.0
## Trees per car park; the long restaurant one gets more.
const LEMON_MOST := 4
const LEMON_MOST_LONG := 6
## Where the buildings' boxes (awnings, terraces) hide free lawn from the test: placed by eye, off the middle of
## each window (check_map_facades.gd looks through there for the shop's name).
const LEMON_EXTRA := {
	"Restaurant parking": [Vector2(-66.1, 44.2), Vector2(-55.7, 44.2)],
	"School parking": [Vector2(5.2, 217.0), Vector2(14.8, 217.0)],
}
## Crown lobes [centre, size], and lemons as [lobe, compass angle, height angle] (degrees) on their skin.
const LOBES := [[Vector3(.24, 1.8, .06), Vector3(1.05, .85, 1.05)], [Vector3(-.28, 1.84, .08), Vector3(1.0, .8, 1.05)], [Vector3(0, 2.12, -.08), Vector3(1.0, .78, 1.0)]]
const LEMONS := [[0, 75.0, -12.0], [0, 20.0, 8.0], [1, 290.0, -8.0], [1, 340.0, 12.0], [2, 170.0, 5.0], [2, 60.0, 25.0]]

func lemon_trees(town_root: Node3D, main) -> void:
	_open(town_root, main)
	# The furniture shop's window: check_map_facades.gd looks through here for the shop's name.
	spots.append([Vector2(133.16, 222.85), 1.2, "the shop window"])
	var mesh := _lemon_mesh()
	var total := 0
	for lot in LOTS:
		var pad: Rect2 = lots[lot[0]]
		var out: Vector2 = lot[1]
		var along := Vector2(absf(out.y), absf(out.x))
		var half := (pad.size * along).length() * .5
		var edge := pad.get_center() + out * ((pad.size * out).length() * .5 + LEMON_OFFSET)
		var most := LEMON_MOST_LONG if half > 18.0 else LEMON_MOST
		var chosen: Array[Vector2] = []
		# From both ends of the edge towards the middle, so the row is about even on both sides.
		for at: Vector2 in LEMON_EXTRA.get(lot[0], []):
			var why := _blocked(at, LEMON_RADIUS, false, true) if lot[0] != "School parking" else ""
			if why == "":
				chosen.append(at)
			else:
				print("  lemon tree left out at %s: %s" % [at, why])
		var reach := half + 0.6
		while reach > 0.4 and chosen.size() < most:
			for side in [1.0, -1.0]:
				var at: Vector2 = edge + along * reach * side
				if chosen.size() < most and chosen.all(func(other: Vector2) -> bool: return other.distance_to(at) >= LEMON_SPACING) \
						and _blocked(at, LEMON_RADIUS) == "":
					chosen.append(at)
			reach -= 0.25
		for at in chosen:
			_lemon_tree(at, mesh, total)
			total += 1
		print("  lemon trees, %s: %s" % [lot[0], chosen])
	print("BASE car_park_lemons: %d trees of %d triangles" % [total, _triangles_of(mesh)])

## Pot, soil, trunk, crown and lemons in one mesh, origin on the ground, 2.5 units tall.
func _lemon_mesh() -> ArrayMesh:
	var kit := Kit.new()
	kit.begin()
	kit.cyl(Vector3(0, .3, 0), Vector3(.58, .6, .58), Kit.hex(Palette.COBALT), Kit.MATTE, Vector3.ZERO, 12, 1.38)
	kit.cyl(Vector3(0, .62, 0), Vector3(.92, .13, .92), Kit.hex(Palette.WHITEWASH), Kit.MATTE, Vector3.ZERO, 12)
	kit.cyl(Vector3(0, .69, 0), Vector3(.72, .02, .72), Kit.hex(SOIL), Kit.MATTE, Vector3.ZERO, 7)
	kit.cyl(Vector3(0, 1.05, 0), Vector3(.17, .85, .17), Kit.hex(Palette.WOOD_DARK), Kit.MATTE, Vector3.ZERO, 6, .75)
	for i in LOBES.size():
		kit.ball(LOBES[i][0], LOBES[i][1], Kit.hex(Palette.LEAF_DARK if i < 2 else Palette.LEAF_DARK.lerp(Palette.LEAF, .45)), Kit.MATTE, Vector3.ZERO, 8)
	# Lemons: two rings of five and a tip at both ends, 20 triangles each.
	var points := PackedVector3Array([Vector3.UP * 1.2])
	for ring in [[.5, 0.0], [-.5, .5]]:
		for k in 5:
			var a := TAU * (k + float(ring[1])) / 5.0
			points.append(Vector3(cos(a) * .87, ring[0], sin(a) * .87))
	points.append(Vector3.DOWN * 1.2)
	var ids := PackedInt32Array()
	for k in 5:
		var n := (k + 1) % 5
		for face in [[0, 1 + k, 1 + n], [1 + k, 1 + n, 6 + k], [1 + n, 6 + n, 6 + k], [11, 6 + k, 6 + n]]:
			kit._face(ids, points, face[0], face[1], face[2], points[face[0]] + points[face[1]] + points[face[2]])
	var shape := PackedVector3Array()
	var normals := PackedVector3Array()
	for point in points:
		shape.append(point * .1)
		normals.append(point.normalized())
	for lemon in LEMONS:
		kit._emit(_lemon_at(lemon), Vector3(.25, 0, .3), shape, normals, ids, Kit.hex(Palette.SUN), Kit.MATTE)
	return kit.finish("Lemon tree")

func _lemon_at(lemon: Array) -> Vector3:
	var a := deg_to_rad(lemon[1])
	var h := deg_to_rad(lemon[2])
	var lobe: Array = LOBES[lemon[0]]
	return lobe[0] + Vector3(sin(a) * cos(h), sin(h), cos(a) * cos(h)) * lobe[1] * .5

## Words: the crown and trunk "tree", each lemon "lemon", the pot "flowerpot".
func _lemon_tree(at: Vector2, mesh: ArrayMesh, index: int) -> void:
	var tree := MeshInstance3D.new()
	tree.name = "Lemon tree"
	tree.mesh = mesh
	tree.position = Vector3(at.x, _ground(at), at.y)
	tree.rotation.y = index * 2.39996
	tree.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tree.visibility_range_end = PIECE_RANGE
	tree.set_meta("word_key", "tree")
	holder.add_child(tree, true)
	_word_area(tree, Vector3(0, 1.85, 0), Vector3(1.25, 1.1, 1.05))
	_word_area(tree, Vector3(0, 1.0, 0), Vector3(.25, .6, .25))
	for lemon in LEMONS:
		var fruit := _word(tree, "Lemon", "lemon", _lemon_at(lemon))
		_word_area(fruit, Vector3.ZERO, Vector3.ONE * .34)
	var pot := _word(tree, "Lemon pot", "flowerpot", Vector3(0, .35, 0))
	var body := StaticBody3D.new()
	body.name = "Solid"
	var shape := CollisionShape3D.new()
	var round_shape := CylinderShape3D.new()
	round_shape.radius = .44
	round_shape.height = .7
	shape.shape = round_shape
	body.add_child(shape)
	pot.add_child(body)

func _word(parent: Node3D, title: String, key: String, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = title
	node.position = at
	node.set_meta("word_key", key)
	parent.add_child(node, true)
	return node

func _word_area(parent: Node3D, at: Vector3, size: Vector3) -> void:
	var area := Area3D.new()
	area.name = "Pick area"
	area.collision_layer = 2
	area.collision_mask = 0
	area.monitoring = false
	area.position = at
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	area.add_child(shape)
	parent.add_child(area, true)

# --- Wildflowers ---------------------------------------------------------------------------------

## render_culling.gd shortens this to 27 m, like the shrubs: a phone never draws more than the few
## patches beside the player.
const FLOWER_RANGE := 60.0
const FLOWER_TINTS := [Color("e8485a"), Color("ffd23f"), Color("fffaf0"), Color("8d6fd6")]
## Patches: [x, z, half width x, half depth z]. Clumps in the way of anything are left out.
const PATCHES := [
	# Beside the farm road and the park's street edge (inside the loop road; no path crosses them).
	[39.0, 82.0, 4.5, 6.0], [38.5, 98.0, 4.5, 5.0], [12.0, 78.0, 6.0, 3.0], [-41.0, 78.5, 4.5, 2.6],
	# South-west lawn, between the home and the Mystery House.
	[43.0, 47.0, 5.0, 4.0], [60.0, 46.5, 6.0, 4.5], [77.0, 47.0, 6.0, 4.0], [94.0, 50.0, 5.0, 3.5], [78.0, 31.0, 6.0, 4.0], [110.0, 57.0, 5.0, 4.5],
	# West: between the bank, electronics and bakery, and behind them.
	[133.0, 122.0, 6.0, 3.0], [151.0, 124.0, 4.5, 5.0], [133.0, 151.0, 6.0, 3.2], [134.0, 180.0, 7.0, 4.0], [128.0, 198.0, 7.0, 4.0],
	# North: around the furniture, sports, hospital, school and warehouse.
	[150.0, 215.0, 5.0, 6.0], [107.0, 256.0, 5.0, 5.0], [83.5, 226.0, 2.8, 4.0], [47.0, 224.0, 4.0, 5.0], [48.0, 246.0, 3.6, 6.0], [-24.0, 228.0, 2.2, 6.0], [-34.0, 250.0, 6.0, 4.0],
	# East: around the clothing store, supermarket and police station, and the south-east lawn.
	[-137.0, 181.0, 6.0, 5.0], [-138.0, 148.5, 6.0, 3.6], [-141.0, 101.0, 6.0, 4.0], [-140.0, 60.0, 6.0, 4.0], [-116.0, 45.0, 6.0, 4.5], [-126.0, 52.0, 4.0, 4.0],
]

func wildflowers(town_root: Node3D, main) -> void:
	_open(town_root, main)
	var mesh := _flower_mesh()
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var patches := 0
	var clumps := 0
	for patch in PATCHES:
		var centre := Vector2(patch[0], patch[1])
		var half := Vector2(patch[2], patch[3])
		var inside := Geometry2D.is_point_in_polygon(centre, loop)
		# Loose drifts: a few middles, thick there and thin at the rim.
		var middles: Array[Vector2] = []
		for i in 5:
			middles.append(centre + Vector2.from_angle(rng.randf() * TAU) * half * sqrt(rng.randf()) * .7)
		var wanted := int(half.x * half.y * PI * .7)
		var points: Array[Vector3] = []
		var reasons := {}
		for i in wanted * 3:
			if points.size() >= wanted:
				break
			var at: Vector2 = middles[rng.randi() % 5] + Vector2(rng.randfn(0, .3), rng.randfn(0, .3)) * half
			if (((at - centre) / half) as Vector2).length() > 1.0 or points.any(func(p: Vector3) -> bool: return Vector2(p.x, p.z).distance_to(at) < .42):
				continue
			var why := _garden_blocked(at) if inside else _blocked(at, .35, false, true)
			if why != "":
				reasons[why] = reasons.get(why, 0) + 1
				continue
			points.append(Vector3(at.x, _ground(at), at.y))
		if points.size() < 12:
			print("  no flowers at %s: only %d clumps fit, %s" % [centre, points.size(), reasons])
			continue
		_patch(points, mesh, rng)
		patches += 1
		clumps += points.size()
	print("BASE wildflowers: %d patches, %d clumps of %d triangles" % [patches, clumps, _triangles_of(mesh)])

## Inside the loop road: off its sidewalk and off the farm's fence.
func _garden_blocked(at: Vector2) -> String:
	if _distance(at, loop, true) < LOOP_BAND + .5:
		return "the loop road"
	for entry in rects:
		if (entry[0] as Rect2).grow(.4).has_point(at):
			return entry[1]
	return ""

func _patch(points: Array[Vector3], mesh: ArrayMesh, rng: RandomNumberGenerator) -> void:
	var middle := Vector3.ZERO
	for point in points:
		middle += point / points.size()
	var data := PackedFloat32Array()
	var bounds := AABB(points[0] - middle, Vector3.ZERO)
	for point in points:
		var b := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(1.0, 1.5))
		var o := point - middle
		data.append_array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z])
		bounds = bounds.expand(o)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mesh
	many.instance_count = points.size()
	var node := MultiMeshInstance3D.new()
	node.set_script(BakedMultimesh)
	node.set("instance_buffer", data)
	node.name = "Wildflowers"
	node.multimesh = many
	node.position = middle
	node.custom_aabb = bounds.grow(.6)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = FLOWER_RANGE
	node.set_meta("word_key", "flower")
	holder.add_child(node, true)
	# One low area teaches "flower" for the whole patch; nothing to bump into.
	_word_area(node, bounds.get_center() + Vector3(0, .22, 0), Vector3(bounds.size.x + .3, bounds.size.y + .44, bounds.size.z + .3))

## A clump: four flowers, one of each colour, a stem of 2 triangles and a six-sided cup each: 40 triangles.
func _flower_mesh() -> ArrayMesh:
	var kit := Kit.new()
	kit.begin()
	var spots_in_clump := [[Vector3(.0, .40, .05), .10], [Vector3(.2, .30, -.1), .085], [Vector3(-.17, .34, -.12), .09], [Vector3(-.08, .25, .22), .08]]
	for k in 4:
		var head: Vector3 = spots_in_clump[k][0]
		var r: float = spots_in_clump[k][1]
		# Stem: two crossed blades that shine like the lawn (normals up).
		for way in [Vector3(.014, 0, 0), Vector3(0, 0, .014)]:
			var foot := Vector3(head.x * .7, 0, head.z * .7)
			var blade := PackedVector3Array([foot - way, foot + way, head])
			kit._emit(Vector3.ZERO, Vector3.ZERO, blade, PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP]), PackedInt32Array([0, 1, 2, 0, 2, 1]), Kit.hex(Palette.LEAF_DARK), Kit.MATTE)
		# Cup: a raised middle inside a six-sided rim, seen from above and from the side.
		var cup := PackedVector3Array([Vector3(0, .045, 0)])
		var normals := PackedVector3Array([Vector3.UP])
		var ids := PackedInt32Array()
		for i in 6:
			var way := Vector3(cos(TAU * i / 6.0), 0, sin(TAU * i / 6.0))
			cup.append(way * r)
			normals.append((way + Vector3.UP * 1.2).normalized())
		for i in 6:
			kit._face(ids, cup, 0, 1 + i, 1 + (i + 1) % 6, Vector3.UP)
		kit._emit(head, Vector3(.18, 0, -.12), cup, normals, ids, Kit.hex(FLOWER_TINTS[k]), Kit.MATTE)
	return kit.finish("Wildflower clump")
