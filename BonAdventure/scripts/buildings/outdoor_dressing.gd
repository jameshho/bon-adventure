extends RefCounted
## Outdoor dressing between the buildings (15 Dec 2026; base step `outdoor_dressing`, record
## docs/guides/TOWN_DESIGN_BRIEF.md "Outdoor dressing", views and numbers
## docs/evidence/outdoor-dressing-20261215/NOTES.md). Outside the loop road only: kerbs round the
## car parks, paved forecourts between a lot and its building, bollards, hedges on the lots' side
## edges, planting beds along blank walls, street trees and small tree groups on the empty lawns,
## benches with a bin, and post lamps. Decoration: the only words are the ones the reused prefabs
## already teach (tree species, "tree", hedge, shrub, rose bush, bench).
##
## Everything is a child of the town's `OutdoorDressing` node, in town coordinates (+X west,
## +Z north), built from Main's shared boxes and the species scenes so the runtime batcher
## (render_culling.gd) draws it with the rest of the town. Ground pieces (kerbs, paving, soil),
## hedges, shrubs, bollards and bins have no movement collision; trees keep the species scene's
## trunk cylinder, benches and lamp posts are solid like the existing ones.
##
## Every piece is tested against the keep-clear data collected from the loaded town (_collect()):
## the loop road and everything inside it, drives, lots, entrance walks, the airfield, buildings,
## doors, vehicles and other props. A piece that fails is left out and listed in the bake log.
const Palette := preload("res://scripts/core/game_palette.gd")
const Layout := preload("res://scripts/world/natural_town_layout.gd")
const ModularTown := preload("res://scripts/world/modular_town.gd")
const HOLDER := "OutdoorDressing"
const TreeSpecies := preload("res://scripts/objects/tree_species.gd")
## Draw distances (m). Up to 80 m render_culling shortens a range to 45% and batches in cells of
## a fifth of it: shrubs end at 27 m like the town's others; kerbs, bollards, bins and lamp posts
## keep the 24 m cells.
const TREE_RANGE := 150.0
const PIECE_RANGE := 120.0
const PLANT_RANGE := 60.0
const SMALLEST := {"birch": 0.72, "pine": 0.84, "cypress": 0.9}
const SPECIES := "res://scenes/props/nature/species/%s.tscn"
const SOIL := Color("6b4a2e")          # as the chapel and Mystery House planters
const LAMP_GLASS := Color("ffe6a8")    # as the zoo lamps
## Road centre line to the outer edge of the loop sidewalk (measured: 8.3) plus a little.
const LOOP_BAND := 8.45
## Car parks: [node, outward direction of the pad edge that faces the building].
const LOTS := [
	["Bank parking", Vector2(1, 0)], ["Electronics parking", Vector2(1, 0)], ["Bakery parking", Vector2(1, 0)],
	["Furniture parking", Vector2(0, 1)], ["Sports parking", Vector2(0, 1)], ["Hospital parking", Vector2(0, 1)],
	["School parking", Vector2(0, 1)], ["Warehouse parking", Vector2(0, 1)], ["Airport parking", Vector2(0, 1)],
	["Clothing parking", Vector2(-1, 0)], ["East delivery parking", Vector2(-1, 0)], ["Police parking", Vector2(-1, 0)],
	["Restaurant parking", Vector2(0, -1)],
]
## Side edges that get no hedge: the airport lot's east side is the apron's edge.
const NO_HEDGE := {"Airport parking": [Vector2(-1, 0)]}
## Paved forecourts between a lot's building-side edge and the facade: [x0, z0, x1, z1].
const FORECOURTS := [
	[123.0, 101.0, 125.0, 115.0],      # bank
	[122.0, 130.6, 123.7, 143.4],      # electronics
	[114.0, 222.0, 138.0, 224.6],      # furniture
	[88.8, 226.0, 103.2, 227.2],       # sports
	[52.0, 214.0, 78.0, 218.6],        # hospital
	[-3.0, 216.0, 23.0, 218.2],        # school
	[-127.8, 158.4, -127.0, 169.6],    # clothing
	[-130.0, 127.5, -127.8, 139.5],    # supermarket front, north of the delivery lot
	[-136.8, 73.5, -130.5, 86.5],      # police
	[-96.0, 43.8, -76.0, 51.0],        # Pizza and Burger, between its door and its drive
]
## Bollards on a forecourt's lot edge: [from (x, z), to (x, z), spacing].
const BOLLARDS := [
	[Vector2(123.25, 101.6), Vector2(123.25, 114.4), 2.4], [Vector2(122.25, 131.2), Vector2(122.25, 142.8), 2.4],
	[Vector2(115.0, 222.3), Vector2(137.0, 222.3), 2.75], [Vector2(53.0, 214.3), Vector2(77.0, 214.3), 3.0],
	[Vector2(-2.0, 216.3), Vector2(22.0, 216.3), 3.0], [Vector2(-130.8, 74.4), Vector2(-130.8, 85.6), 2.8],
]
## Planting beds along blank walls: [wall from (x, z), wall to (x, z), outward direction, roses].
const BEDS := [
	[Vector2(126.5, 117.5), Vector2(138.5, 117.5), Vector2(0, 1), true],       # bank, north
	[Vector2(126.5, 100.9), Vector2(138.5, 100.9), Vector2(0, -1), false],     # bank, south
	[Vector2(126.5, 130.85), Vector2(139.5, 130.85), Vector2(0, -1), false],   # electronics, south
	[Vector2(126.5, 143.15), Vector2(139.5, 143.15), Vector2(0, 1), true],     # electronics, north
	[Vector2(127.5, 158.7), Vector2(142.5, 158.7), Vector2(0, -1), true],      # bakery, south
	[Vector2(127.5, 173.3), Vector2(142.5, 173.3), Vector2(0, 1), false],      # bakery, north
	[Vector2(113.3, 229.0), Vector2(113.3, 250.0), Vector2(-1, 0), false],     # furniture, east
	[Vector2(138.7, 229.0), Vector2(138.7, 250.0), Vector2(1, 0), false],      # furniture, west
	[Vector2(88.7, 232.0), Vector2(88.7, 251.0), Vector2(-1, 0), false],       # sports, east
	[Vector2(103.3, 232.0), Vector2(103.3, 251.0), Vector2(1, 0), false],      # sports, west
	[Vector2(55.9, 222.0), Vector2(55.9, 229.5), Vector2(-1, 0), true],        # hospital front block, east
	[Vector2(74.1, 222.0), Vector2(74.1, 230.5), Vector2(1, 0), true],         # hospital front block, west
	[Vector2(-16.5, 220.8), Vector2(-4.5, 220.8), Vector2(0, -1), true],       # school front, east flank
	[Vector2(24.5, 220.8), Vector2(36.5, 220.8), Vector2(0, -1), true],        # school front, west flank
	[Vector2(-26.9, 223.0), Vector2(-26.9, 235.0), Vector2(1, 0), false],      # warehouse, west
	[Vector2(-130.5, 158.0), Vector2(-142.5, 158.0), Vector2(0, -1), false],   # clothing, south
	[Vector2(-130.5, 170.0), Vector2(-142.5, 170.0), Vector2(0, 1), true],     # clothing, north
	[Vector2(-133.5, 139.45), Vector2(-150.5, 139.45), Vector2(0, 1), false],  # supermarket, north
	[Vector2(-141.0, 90.4), Vector2(-155.0, 90.4), Vector2(0, 1), false],      # police, north
	[Vector2(-141.0, 69.6), Vector2(-155.0, 69.6), Vector2(0, -1), false],     # police, south
	[Vector2(-21.8, 27.5), Vector2(-21.8, 40.5), Vector2(1, 0), true],         # Alta Cocina, west (home side)
	[Vector2(-101.5, 36.5), Vector2(-101.5, 43.0), Vector2(-1, 0), false],     # Pizza and Burger, east
]
## Trees: [x, z, species, size (the species scenes are about 7 units tall at 1.0), profile].
const TREES := [
	# West shop row: the street side, between and behind the shops.
	[116.0, 122.5, "maple", 0.62, 0], [116.0, 151.5, "birch", 0.66, 0], [114.6, 181.0, "maple", 0.64, 0], [114.2, 188.5, "birch", 0.62, 2],
	[133.0, 123.6, "oak", 0.66, 0], [142.0, 122.8, "birch", 0.7, 0], [131.0, 150.4, "maple", 0.64, 1], [140.5, 150.0, "oak", 0.62, 2],
	[151.0, 136.0, "oak", 0.74, 1], [130.0, 181.5, "oak", 0.7, 0], [141.0, 184.0, "birch", 0.72, 2], [150.5, 180.0, "maple", 0.66, 0],
	# North-west: furniture and sports.
	[146.0, 197.0, "oak", 0.78, 1], [154.0, 205.0, "pine", 0.74, 0], [141.0, 204.5, "birch", 0.7, 0],
	[108.6, 232.0, "cypress", 0.6, 0], [108.6, 240.0, "cypress", 0.66, 0], [108.6, 248.0, "cypress", 0.6, 0],
	[109.5, 221.5, "birch", 0.64, 0], [145.0, 229.0, "oak", 0.72, 0], [146.5, 241.0, "maple", 0.68, 0], [144.0, 251.0, "birch", 0.7, 2],
	[125.0, 261.0, "pine", 0.8, 0], [98.0, 261.0, "oak", 0.76, 1],
	# North: hospital, school, warehouse.
	[83.0, 212.0, "maple", 0.64, 0], [85.5, 221.5, "birch", 0.66, 0], [38.5, 212.6, "maple", 0.64, 0], [46.0, 212.6, "birch", 0.64, 2],
	[43.5, 223.0, "oak", 0.66, 0], [43.5, 233.0, "birch", 0.7, 0], [43.5, 243.0, "oak", 0.7, 2],
	[-12.5, 212.4, "maple", 0.64, 0], [-22.5, 212.4, "birch", 0.64, 0], [-22.5, 223.0, "birch", 0.66, 2], [-22.5, 232.0, "oak", 0.64, 0],
	[-24.0, 243.0, "oak", 0.74, 1], [-38.0, 247.0, "oak", 0.78, 0], [-47.5, 252.0, "pine", 0.78, 0], [-60.3, 211.4, "birch", 0.62, 0],
	# East shop row: supermarket, clothing, police.
	[-124.2, 131.5, "maple", 0.62, 0], [-124.2, 139.5, "birch", 0.64, 0], [-124.2, 147.5, "maple", 0.62, 1], [-124.2, 99.5, "birch", 0.62, 2],
	[-124.2, 179.0, "maple", 0.64, 0], [-124.0, 186.0, "birch", 0.62, 0], [-136.0, 149.0, "oak", 0.7, 0], [-145.0, 148.0, "birch", 0.7, 2],
	[-137.0, 100.0, "oak", 0.7, 1], [-146.0, 98.0, "maple", 0.66, 0], [-153.0, 103.0, "birch", 0.68, 0],
	[-127.0, 65.5, "maple", 0.66, 0], [-138.0, 62.5, "birch", 0.66, 2],
	# South: restaurants, the south-east lawn, the home street and the south-west lawn.
	[-74.0, 50.2, "cherry_tree", 0.74, 0], [-99.0, 50.2, "cherry_tree", 0.7, 1], [-108.0, 51.5, "birch", 0.66, 0],
	[-112.0, 40.0, "oak", 0.76, 0], [-121.0, 47.5, "maple", 0.68, 0], [-124.0, 36.5, "pine", 0.74, 0], [-134.0, 50.0, "birch", 0.7, 2],
	[-18.0, 50.5, "cherry_tree", 0.74, 2],
	[33.0, 53.6, "birch", 0.64, 0], [45.0, 53.6, "maple", 0.64, 0], [56.0, 53.6, "birch", 0.64, 2], [69.5, 53.6, "maple", 0.64, 0],
	[81.0, 53.6, "birch", 0.64, 0], [93.0, 53.6, "maple", 0.64, 1],
	[44.0, 38.0, "oak", 0.78, 0], [57.0, 30.0, "pine", 0.76, 0], [70.0, 40.5, "oak", 0.74, 1], [84.0, 32.0, "birch", 0.72, 0],
	[96.0, 43.5, "maple", 0.7, 0], [61.0, 45.5, "cherry_tree", 0.72, 0],
	[118.0, 60.0, "oak", 0.72, 0], [128.0, 57.0, "pine", 0.72, 0],
]
## Benches (natural_town_layout.gd bench(), sittable): [x, z, facing (x, z)]; a bin stands beside each.
const BENCHES := [
	[113.3, 124.6, Vector2(-1, 0)], [113.3, 149.4, Vector2(-1, 0)], [41.8, 210.2, Vector2(0, -1)], [81.5, 210.4, Vector2(0, -1)],
	[-17.5, 210.2, Vector2(0, -1)], [-122.3, 135.5, Vector2(1, 0)], [-122.3, 143.5, Vector2(1, 0)], [-122.3, 182.6, Vector2(1, 0)],
	[39.0, 55.1, Vector2(0, 1)], [75.5, 55.1, Vector2(0, 1)], [-78.5, 47.5, Vector2(0, 1)], [-133.6, 76.0, Vector2(1, 0)],
	[65.0, 216.6, Vector2(0, -1)], [-128.9, 131.5, Vector2(1, 0)],
]
## Post lamps away from the lots (each lot gets one at a building-side corner): [x, z].
const LAMPS := [[55.0, 216.4], [75.0, 216.4], [-1.0, 217.4], [21.0, 217.4], [-94.0, 47.4], [-78.0, 50.0], [-18.0, 55.2], [51.0, 55.2], [87.0, 55.2]]
## Open spots the data above must leave alone (town x, z, radius): minigame hosts, the home
## spawn and front walk, the mahjong table.
const KEEP_CLEAR := [
	[61.9, 219.3, 2.6],    # Dr. Li (hospital family game)
	[-51.9, 218.5, 3.0],   # Ramon (Warehouse Worker)
	[-72.8, 223.0, 3.0],   # the taxi driver
	[-3.6, 51.0, 5.5],     # mahjong table and its four players
	[4.5, 50.0, 4.5],      # home spawn point
	[0.2, 48.5, 4.0],      # home front door
	[24.7, 50.9, 2.5],     # home stamp coin
]
## Walked lines of docs/evidence/town-checks/check_building_access.gd and other approaches
## (from, to, half width).
const WALKS := [
	[Vector2(10, 200), Vector2(10, 221), 2.6], [Vector2(-118, 126), Vector2(-133, 126), 2.8],
	[Vector2(118, 166), Vector2(126, 166), 2.6], [Vector2(118, 108), Vector2(126, 108), 2.6],
	[Vector2(65, 206), Vector2(65, 221), 2.6], [Vector2(126, 216), Vector2(126, 226), 2.4],
	[Vector2(96, 220), Vector2(96, 230), 2.4], [Vector2(-89, 42), Vector2(-86, 51), 2.6],
	[Vector2(-37, 41.9), Vector2(-37, 46), 2.6], [Vector2(-61, 42), Vector2(-61, 46), 2.6],
	[Vector2(-129.2, 164), Vector2(-121, 164), 2.6], [Vector2(125.3, 137), Vector2(117, 137), 2.6],
	[Vector2(-138.5, 80), Vector2(-125.5, 80), 2.6], [Vector2(-55.2, 221), Vector2(-55.2, 214), 2.4],
	[Vector2(-96, 236), Vector2(-96, 226), 4.0], [Vector2(-74.05, 245), Vector2(-74.05, 225), 2.4],
	[Vector2(116.2, 82), Vector2(108, 82), 3.2], [Vector2(11, 46), Vector2(11, 60), 4.0],
]

var town: Node3D
var game
var holder: Node3D
var layout
var loop := PackedVector2Array()
var lines: Array = []        # [points (PackedVector2Array), half width, label, airfield]
var rects: Array = []        # [Rect2, label]
var lots := {}               # node name -> Rect2 of the pad
var paved: Array[Rect2] = [] # entrance walks
var forecourts: Array[Rect2] = []
var spots: Array = []        # [Vector2, radius, label]
var counts := {}
var left_out: Array[String] = []
var kerb_material: Material
var paving_material: Material
var units := {}
var _turn := 0.0

static func build(town_root: Node3D, main) -> void:
	var dressing = new()
	dressing.run(town_root, main)

func run(town_root: Node3D, main) -> void:
	town = town_root
	game = main
	if town.has_node(HOLDER):
		push_error("outdoor_dressing: %s is already in the town" % HOLDER)
		return
	holder = Node3D.new()
	holder.name = HOLDER
	town.add_child(holder)
	layout = Layout.new()
	layout.game = game
	kerb_material = (town.get_node("Loop road curbs") as MeshInstance3D).material_override
	paving_material = (town.get_node("Bank entrance connection") as MeshInstance3D).material_override
	_collect()
	for rect in FORECOURTS:
		_forecourt(Rect2(rect[0], rect[1], rect[2] - rect[0], rect[3] - rect[1]))
	for lot in LOTS:
		_lot(lot[0], lot[1])
	for row in BOLLARDS:
		_bollards(row[0], row[1], row[2])
	for bed in BEDS:
		_bed(bed[0], bed[1], bed[2], bed[3])
	for tree in TREES:
		_tree(Vector2(tree[0], tree[1]), tree[2], tree[3], tree[4])
	for bench in BENCHES:
		_bench(Vector2(bench[0], bench[1]), bench[2])
	for lamp in LAMPS:
		_lamp(Vector2(lamp[0], lamp[1]))
	_share_ranges()
	var keys := counts.keys()
	keys.sort()
	print("BASE outdoor_dressing: ", ", ".join(keys.map(func(key): return "%s %d" % [key, counts[key]])))
	for line in left_out:
		print("  left out: ", line)

## One draw distance per kind of piece. render_culling.gd batches only pieces with the same
## range, and its size rule would give every kerb run, tree limb and crown lobe its own (a draw
## call each: measured 620 separate pieces). Plants take theirs through `draw_range`, which also
## hides a whole plant together instead of its small parts first.
func _share_ranges() -> void:
	for node in holder.find_children("*", "", true, false):
		if node.get("draw_range") != null:
			node.set("draw_range", TREE_RANGE if node.get_script() == TreeSpecies else PLANT_RANGE)
		elif node is MeshInstance3D and node.visibility_range_end == 0.0:
			var title := String(node.name)
			if title.begins_with("Park bench") or title.begins_with("Streetlight lamp"):
				continue  # the layout's benches and the lamp heads (day_night.gd) keep their own
			node.visibility_range_end = PIECE_RANGE

func _count(key: String, amount := 1) -> void:
	counts[key] = counts.get(key, 0) + amount

# --- Keep-clear data ---------------------------------------------------------------------------

func _flat(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)

## Mesh bounds of `node` and everything under it, in town coordinates.
func _bounds(node: Node) -> AABB:
	var to_town := town.global_transform.affine_inverse()
	var box := AABB()
	var first := true
	var meshes: Array = node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		meshes.append(node)
	for mesh: MeshInstance3D in meshes:
		if mesh.mesh == null:
			continue
		var piece: AABB = to_town * (mesh.global_transform * mesh.get_aabb())
		box = piece if first else box.merge(piece)
		first = false
	return box

func _rect(box: AABB) -> Rect2:
	return Rect2(box.position.x, box.position.z, box.size.x, box.size.z)

func _collect() -> void:
	# Roads, drives, the runway, taxiway and apron: their centre lines and widths.
	for node in town.get_children():
		if not node.has_meta("reference_road_points") or not node is Node3D:
			continue
		# The points are town coordinates on some nodes and the node's own on moved ones (the
		# runway, the hospital and warehouse drives): the reading that lies on the mesh is right.
		var box := _rect(_bounds(node)).grow(1.0)
		var points := PackedVector2Array()
		var moved := PackedVector2Array()
		for point in node.get_meta("reference_road_points"):
			points.append(_flat(point))
			moved.append(_flat(town.to_local((node as Node3D).to_global(point))))
		if not box.has_point(points[0]) or not box.has_point(points[points.size() - 1]):
			if not box.has_point(moved[0]):
				push_error("outdoor_dressing: %s has road points off its mesh" % node.name)
			points = moved
		var half: float = float(node.get_meta("reference_road_width", 6.0)) * .5
		var title := str(node.name)
		if title == "Curving neighborhood road":
			loop = points
			continue
		lines.append([points, half, title, title.begins_with("Airport ") and not title.contains("parking")])
	if loop.size() < 8:
		push_error("outdoor_dressing: the loop road's centre line was not found")
	# Car park pads and the entrance walks.
	for node in town.get_children():
		var title := str(node.name)
		if node.get_meta("blueprint_parking", false):
			lots[title] = _rect(_pad(node))
		elif title.contains("entrance connection") and node is MeshInstance3D:
			paved.append(_rect(_bounds(node)))
	# Buildings: every part of every unit (facade copies and people are inside those).
	var registry: Dictionary = ModularTown.registry()
	var part_paths := {}
	for key in registry:
		for path in registry[key].parts:
			part_paths[path] = true
			if str(path).begins_with("Map facades/") or str(path).begins_with("People/") or path == "Buildings/School":
				continue
			var part := town.get_node_or_null(NodePath(path))
			if part != null:
				var box := _bounds(part)
				if box.size.x > .5:
					rects.append([_rect(box), "building " + str(path)])
		for entrance in registry[key].get("closed", {}).get("entrances", []):
			spots.append([Vector2(entrance.outside[0], entrance.outside[2]), 3.6, "door of " + key])
			spots.append([Vector2(entrance.at[0], entrance.at[2]), 3.6, "door of " + key])
	# Everything else that stands outdoors: vehicles, people, trees, signs, benches, coins, coast.
	var ground := ["Natural town terrain", "Island beaches", "Coastal shallows", "Surrounding water", "Central Park meadow",
		"Loop road sidewalks", "Loop road curbs", "Curving neighborhood road", "StaticRenderBatches", "TownZones",
		"Tree crown platforms", "Map facades", "PublicGarden", "ParkZoo", "Statue plaza", HOLDER]
	var groups := ["Vehicles", "People", "Trees", "Coast", "StampCoins", "Foundation planting", "Buildings", "RelocatedSites"]
	var pending: Array = []
	for node in town.get_children():
		if str(node.name) in groups:
			pending.append_array(node.get_children())
		elif not str(node.name) in ground and not lots.has(str(node.name)) and not node.has_meta("reference_road_points") \
				and not str(node.name).begins_with("Building outline"):
			pending.append(node)
	for node in pending:
		if not node is Node3D or part_paths.has(str(town.get_path_to(node))):
			continue
		var box := _bounds(node)
		if box.size == Vector3.ZERO or box.position.y > 8.0 or box.size.x > 60.0 or box.size.z > 60.0:
			continue
		var margin := 0.0
		if node.get_parent().name == "Vehicles":
			margin = 12.0 if str(node.name) == "Turboprop" else 2.2
		rects.append([_rect(box).grow(margin), str(town.get_path_to(node))])
	for spot in KEEP_CLEAR:
		spots.append([Vector2(spot[0], spot[1]), spot[2], "kept clear"])
	print("BASE outdoor_dressing: guard has %d road lines, %d lots, %d walks, %d boxes, %d spots; loop %d points" % [
		lines.size(), lots.size(), paved.size(), rects.size(), spots.size(), loop.size()])

func _pad(lot: Node) -> AABB:
	var mesh := lot.get_child(0) as MeshInstance3D
	return town.global_transform.affine_inverse() * (mesh.global_transform * mesh.get_aabb())

func _distance(point: Vector2, points: PackedVector2Array, closed := false) -> float:
	var best := INF
	var last := points.size() if closed else points.size() - 1
	for i in range(last):
		var near := Geometry2D.get_closest_point_to_segment(point, points[i], points[(i + 1) % points.size()])
		best = minf(best, near.distance_to(point))
	return best

## Whether `point` is on the loop road, its sidewalks or anything inside the loop.
func _in_loop(point: Vector2, extra := 0.0) -> bool:
	return Geometry2D.is_point_in_polygon(point, loop) or _distance(point, loop, true) < LOOP_BAND + extra

## "" when a piece of this radius may stand at `point`, else what is in the way. `tall` pieces
## (trees) keep further from the road and the airfield; `low` ones (shrubs, soil) may touch
## buildings.
func _blocked(point: Vector2, radius: float, tall := false, low := false) -> String:
	if _in_loop(point, radius + (1.2 if tall else 0.0)):
		return "the loop road"
	for line in lines:
		var reach: float = line[1] + radius + (0.6 if not line[3] else (16.0 if tall else 7.0))
		if _distance(point, line[0]) < reach:
			return line[2]
		# The runway's approach and climb-out: its centre line carried 90 units past both ends.
		if line[2] == "Airport runway" and tall:
			var a: Vector2 = line[0][0]
			var b: Vector2 = line[0][line[0].size() - 1]
			var along := (b - a).normalized()
			if _distance(point, PackedVector2Array([a - along * 90.0, b + along * 90.0])) < 24.0:
				return "the runway approach"
	for key in lots:
		if (lots[key] as Rect2).grow(radius + 0.2).has_point(point):
			return key
	for rect in paved:
		if rect.grow(radius + 1.2).has_point(point):
			return "an entrance walk"
	if tall or low:
		for rect in forecourts:
			if rect.grow(radius + 0.2).has_point(point):
				return "a forecourt"
	for walk in WALKS:
		if Geometry2D.get_closest_point_to_segment(point, walk[0], walk[1]).distance_to(point) < walk[2] + radius:
			return "a walked approach"
	for spot in spots:
		if (spot[0] as Vector2).distance_to(point) < spot[1] + radius:
			return spot[2]
	for entry in rects:
		var label: String = entry[1]
		if low and label.begins_with("building "):
			continue
		if (entry[0] as Rect2).grow(radius + (1.6 if tall else 0.15)).has_point(point):
			return label
	return ""

func _try(what: String, point: Vector2, radius: float, tall := false, low := false) -> bool:
	var reason := _blocked(point, radius, tall, low)
	if reason != "":
		left_out.append("%s at (%.1f, %.1f): %s" % [what, point.x, point.y, reason])
		_count("left out")
		return false
	return true

# --- Pieces ------------------------------------------------------------------------------------

## A Main box moved under the holder. Main's box() adds it to the town; the bake saves it either way.
func _box(label: String, at: Vector3, size: Vector3, tint: Color, solid := false, turn := 0.0) -> Node3D:
	var node: Node3D = game.box(label, at, size, tint, "", solid)
	node.get_parent().remove_child(node)
	node.rotation.y = turn
	holder.add_child(node, true)
	return node

func _shader_box(label: String, at: Vector3, size: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = game.shared_box_mesh(size)
	node.material_override = material
	node.position = at
	holder.add_child(node, true)

func _round(label: String, kind: String, at: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	if kind == "sphere":
		var ball := SphereMesh.new()
		ball.radius = size.x * .5
		ball.height = size.x
		ball.radial_segments = 12
		ball.rings = 6
		node.mesh = ball
		node.scale = Vector3(1, size.y / size.x, size.z / size.x)
	else:
		var post := CylinderMesh.new()
		post.top_radius = size.x * .5
		post.bottom_radius = size.x * .5
		post.height = size.y
		post.radial_segments = 10
		node.mesh = post
	node.position = at
	node.material_override = game.material_for(tint)
	holder.add_child(node, true)
	return node

func _solid(label: String, at: Vector3, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = at
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	body.add_child(shape)
	holder.add_child(body, true)

func _forecourt(rect: Rect2) -> void:
	forecourts.append(rect)
	var centre := rect.get_center()
	_shader_box("Forecourt paving", Vector3(centre.x, 0.03, centre.y), Vector3(rect.size.x, 0.11, rect.size.y), paving_material)
	_count("forecourts")

## Whether a kerb belongs at `point`, just outside a pad's edge: lawn, not road, drive, walk or wall.
func _kerb_here(point: Vector2, own: String) -> bool:
	if _in_loop(point, -0.1):
		return false
	for line in lines:
		if _distance(point, line[0]) < line[1] + 0.25:
			return false
	for key in lots:
		if key != own and (lots[key] as Rect2).grow(0.05).has_point(point):
			return false
	for rect in paved + forecourts:
		if rect.grow(0.05).has_point(point):
			return false
	for entry in rects:
		if (entry[1] as String).begins_with("building ") and (entry[0] as Rect2).has_point(point):
			return false
	return true

## Kerbs on every lawn edge of the lot, a hedge on each free side edge and a lamp at one
## building-side corner.
func _lot(title: String, building: Vector2) -> void:
	if not lots.has(title):
		push_error("outdoor_dressing: lot %s not found" % title)
		return
	var pad: Rect2 = lots[title]
	var top: float = _pad(town.get_node(title)).end.y
	var corners := [pad.position, Vector2(pad.end.x, pad.position.y), pad.end, Vector2(pad.position.x, pad.end.y)]
	for side in range(4):
		var a: Vector2 = corners[side]
		var b: Vector2 = corners[(side + 1) % 4]
		var length := a.distance_to(b)
		var along := (b - a) / length
		var out := Vector2(along.y, -along.x)
		if out.dot((a + b) * .5 - pad.get_center()) < 0.0:
			out = -out
		# Half-unit cells along the edge; runs of cells with lawn outside become one kerb box.
		var cells := int(ceil(length / 0.5))
		var start := -1
		for i in range(cells + 1):
			var here := i < cells and _kerb_here(a + along * minf((i + .5) * 0.5, length - 0.05) + out * 0.4, title)
			if here and start < 0:
				start = i
			elif not here and start >= 0:
				# End pieces reach past the pad's corner so two edges close on each other.
				var from := start * 0.5 - (0.3 if start == 0 else 0.0)
				var to := minf(i * 0.5, length) + (0.3 if i == cells else 0.0)
				if to - from >= 0.75:
					var mid := a + along * (from + to) * .5 + out * 0.15
					var size := Vector3(to - from, top + 0.12, 0.3) if absf(along.x) > .5 else Vector3(0.3, top + 0.12, to - from)
					_shader_box("Car park kerb", Vector3(mid.x, (top + 0.02) * .5, mid.y), size, kerb_material)
					_count("kerbs")
				start = -1
		# Hedge along a side edge (not the building's or the road's side), kept off drives and walks.
		if absf(out.dot(building)) < .5 and not NO_HEDGE.get(title, []).any(func(side_out: Vector2) -> bool: return side_out.dot(out) > .9):
			var span := minf(length - 2.4, 5.4)
			var mid := (a + b) * .5 + out * 0.95
			# The hospital, school and warehouse pads run under the road: use the part outside the loop.
			var free_from := 0.0
			while free_from < length and _in_loop(a + along * free_from + out * 0.95, 0.8):
				free_from += 0.25
			var free_to := length
			while free_to > 0.0 and _in_loop(a + along * free_to + out * 0.95, 0.8):
				free_to -= 0.25
			if free_to - free_from < length - 0.1:
				span = minf(free_to - free_from - 1.2, 5.4)
				mid = a + along * (free_from + free_to) * .5 + out * 0.95
			if span >= 2.0:
				_hedge(mid, along, span, title)
	# Lamp: the building-side corner on the lot's first side edge, on the lawn beside the hedge.
	var across := Vector2(-building.y, building.x)
	var half := pad.size * .5
	var corner := pad.get_center() + building * (absf(building.x) * half.x + absf(building.y) * half.y - 0.6) \
		+ across * (absf(across.x) * half.x + absf(across.y) * half.y + 0.95)
	_lamp(corner)

func _hedge(mid: Vector2, along: Vector2, length: float, title: String) -> void:
	for i in range(5):
		var sample := mid + along * (i - 2) * length * .25
		var reason := _blocked(sample, 0.45)
		if reason != "":
			left_out.append("hedge of %s at (%.1f, %.1f): %s" % [title, sample.x, sample.y, reason])
			_count("left out")
			return
	var hedge: Node3D = load(SPECIES % "hedge").instantiate()
	hedge.name = "Car park hedge"
	hedge.set("length", snappedf(length, 0.1))
	hedge.set("profile", 0)
	hedge.position = Vector3(mid.x, 0, mid.y)
	hedge.rotation.y = 0.0 if absf(along.x) > .5 else PI * .5
	holder.add_child(hedge, true)
	_count("hedges")

func _bollards(from: Vector2, to: Vector2, spacing: float) -> void:
	var count := maxi(1, int(round(from.distance_to(to) / spacing)))
	for i in range(count + 1):
		var at := from.lerp(to, float(i) / count)
		var in_walk := false
		for rect in paved:
			if rect.grow(0.55).has_point(at):
				in_walk = true
		for walk in WALKS:
			if Geometry2D.get_closest_point_to_segment(at, walk[0], walk[1]).distance_to(at) < 2.0:
				in_walk = true
		for spot in spots:
			if (spot[0] as Vector2).distance_to(at) < 2.0:
				in_walk = true
		if in_walk:
			continue
		_round("Bollard", "cylinder", Vector3(at.x, 0.4, at.y), Vector3(0.22, 0.7, 0.22), Palette.STONE)
		_round("Bollard cap", "sphere", Vector3(at.x, 0.76, at.y), Vector3(0.26, 0.14, 0.26), Palette.TRIM)
		_count("bollards")

## Soil strip along a wall with clipped shrubs and yews in turn; `roses` adds a rose bush at each end.
func _bed(from: Vector2, to: Vector2, out: Vector2, roses: bool) -> void:
	var length := from.distance_to(to)
	var along := (to - from) / length
	var centre := (from + to) * .5 + out * 0.8
	for i in range(5):
		var sample := from.lerp(to, i / 4.0) + out * 0.8
		var reason := _blocked(sample, 0.7, false, true)
		if reason != "":
			left_out.append("planting bed at (%.1f, %.1f): %s" % [sample.x, sample.y, reason])
			_count("left out")
			return
	var size := Vector3(length, 0.1, 1.5) if absf(along.x) > .5 else Vector3(1.5, 0.1, length)
	_box("Planting bed soil", Vector3(centre.x, 0.02, centre.y), size, SOIL)
	_count("planting beds")
	var count := maxi(2, int(round(length / 2.4)))
	for i in range(count):
		var at := from + along * (length * (i + .5) / count) + out * 0.8
		var end := i == 0 or i == count - 1
		var plant: Node3D = load(SPECIES % ("rose_bush" if roses and end else "shrub")).instantiate()
		plant.name = "Bed rose bush" if roses and end else "Bed shrub"
		plant.set("profile", (i % 3) if roses and end else (3 if i % 2 == 1 else 1))
		plant.position = Vector3(at.x, 0.05, at.y)
		plant.rotation.y = i * 2.4
		holder.add_child(plant, true)
		_count("rose bushes" if roses and end else "shrubs")

func _tree(at: Vector2, species: String, size: float, profile: int) -> void:
	if not _try(species, at, 1.2, true):
		return
	var tree: Node3D = load(SPECIES % species).instantiate()
	tree.name = "LandscapeTree"
	tree.set("profile", profile)
	tree.position = Vector3(at.x, 0, at.y)
	# Not smaller than the species' floor: below it the crown lobes fall under render_culling's
	# small-prop size and vanish at about 30 m while the trunk still shows.
	tree.scale = Vector3.ONE * maxf(size, float(SMALLEST.get(species, 0.6)))
	# Golden-angle turns, as the garden's trees.
	_turn += 2.39996
	tree.rotation.y = fmod(_turn, TAU)
	holder.add_child(tree, true)
	_count("trees")

func _bench(at: Vector2, facing: Vector2) -> void:
	if not _try("bench", at, 1.1):
		return
	var before := town.get_child_count()
	layout.bench(Vector3(at.x, 0, at.y), atan2(-facing.x, -facing.y))
	for node in town.get_children().slice(before):
		town.remove_child(node)
		holder.add_child(node, true)
	_count("benches")
	# A bin at the bench's left end.
	var side := Vector2(-facing.y, facing.x)
	var bin := at + side * 1.55
	if _blocked(bin, 0.35) == "":
		_round("Litter bin", "cylinder", Vector3(bin.x, 0.42, bin.y), Vector3(0.5, 0.84, 0.5), Palette.accent("teal", 1))
		_round("Litter bin rim", "cylinder", Vector3(bin.x, 0.87, bin.y), Vector3(0.56, 0.07, 0.56), Palette.IRON)
		_count("bins")

## Post lamp: the zoo lamps' shape in the palette's iron; the globe is named like the street
## lamps so day_night.gd lights it at night.
func _lamp(at: Vector2) -> void:
	if not _try("lamp", at, 0.25):
		return
	_round("Post lamp post", "cylinder", Vector3(at.x, 1.4, at.y), Vector3(0.14, 2.8, 0.14), Palette.IRON)
	_box("Post lamp cap", Vector3(at.x, 3.02, at.y), Vector3(0.36, 0.08, 0.36), Palette.IRON)
	_round("Streetlight lamp", "sphere", Vector3(at.x, 2.82, at.y), Vector3(0.34, 0.38, 0.34), LAMP_GLASS)
	_solid("Post lamp solid", Vector3(at.x, 1.4, at.y), 0.1, 2.8)
	_count("lamps")

# --- Sidewalk planting (16 Dec 2026) -----------------------------------------------------------

## Base step `sidewalk_planting` (user, 16 Dec 2026: "maybe some bushes", without slowing the
## game). Low planting groups on the lawn just past the loop road's outer sidewalk, one group per
## STREET_GROUP of road at most, two of every three a clipped hedge between two domed shrubs, the
## third a yew between two loose shrubs. A scan in half-unit steps slides each group to the next
## spot where it passes the same keep-clear test as the rest of the dressing (drives, lots, walks,
## doors, buildings, vehicles, the earlier dressing), trying the other kind and then a pair of
## shrubs before moving on. No collision (as every
## hedge and shrub here), only the existing words hedge and shrub, and the two greens and the
## plant draw distance of the beds and car park hedges, so the groups batch with them.
const STREET_GROUP := 16.0
const STREET_OFFSET := 9.4   # from the road's centre line: 0.95 past the sidewalk's outer edge
const STREET_HEDGE := 4.2

static func plant_sidewalks(town_root: Node3D, main) -> void:
	var dressing = new()
	dressing.street(town_root, main)

func street(town_root: Node3D, main) -> void:
	town = town_root
	game = main
	holder = town.get_node(HOLDER)
	_collect()
	for rect in FORECOURTS:
		forecourts.append(Rect2(rect[0], rect[1], rect[2] - rect[0], rect[3] - rect[1]))
	# The earlier dressing stands in the way too (_collect() skips its holder); kerbs are ground.
	for node in holder.get_children():
		if node is Node3D and not str(node.name).begins_with("Car park kerb"):
			var box := _bounds(node)
			if box.size != Vector3.ZERO:
				rects.append([_rect(box).grow(0.3), "dressing " + str(node.name)])
	var along := PackedFloat32Array([0.0])
	for i in range(loop.size()):
		along.append(along[i] + loop[i].distance_to(loop[(i + 1) % loop.size()]))
	var total := along[along.size() - 1]
	var reasons := {}
	var segment := 0
	var placed := 0
	var s := 0.0
	var since := STREET_GROUP  # road since the last group
	var kind := 0
	while s < total - 0.5:
		while along[segment + 1] < s:
			segment += 1
		var a := loop[segment]
		var b := loop[(segment + 1) % loop.size()]
		var tangent := (b - a).normalized()
		var point := a.lerp(b, (s - along[segment]) / maxf(along[segment + 1] - along[segment], 0.001))
		var out := Vector2(tangent.y, -tangent.x)
		if Geometry2D.is_point_in_polygon(point + out * STREET_OFFSET, loop):
			out = -out
		var centre := point + out * STREET_OFFSET
		if since < STREET_GROUP:
			s += 0.5
			since += 0.5
			continue
		# Slide along the road to the next spot where a group fits: hedge, yew cluster, pair.
		var reason := _street_group(centre, tangent, out, kind % 3 == 2)
		if reason != "":
			reason = _street_group(centre, tangent, out, kind % 3 != 2)
		if reason != "":
			reason = _street_pair(centre, tangent)
		if reason == "":
			placed += 1
			kind += 1
			since = 0.0
		elif fmod(s, 4.0) < 0.25:
			reasons[reason] = reasons.get(reason, 0) + 1
		s += 0.5
		since += 0.5
	var keys := counts.keys()
	keys.sort()
	print("BASE sidewalk_planting: %d groups along %.0f units of road; " % [placed, total],
		", ".join(keys.map(func(key): return "%s %d" % [key, counts[key]])))
	print("  blocked (samples every 4 units): ", reasons)

## Hedge between two domes, or (cluster) a yew between two loose shrubs. "" when placed.
func _street_group(centre: Vector2, tangent: Vector2, out: Vector2, cluster: bool) -> String:
	var reach := 2.3 if cluster else STREET_HEDGE * .5 + 0.55
	# A hedge is 0.6 deep: its middle samples test that; the shrubs at the ends test their width.
	for i in range(7):
		var reason := _blocked(centre + tangent * reach * (i - 3) / 3.0, 0.7 if cluster or i == 0 or i == 6 else 0.45)
		if reason != "":
			return reason
	if cluster:
		_street_plant("shrub", centre + out * 0.35, 3, 0.0)
		for side in [-1.0, 1.0]:
			_street_plant("shrub", centre + tangent * side * 1.25 - out * 0.1, 0, side)
		return ""
	var hedge: Node3D = load(SPECIES % "hedge").instantiate()
	hedge.name = "Street hedge"
	hedge.set("length", STREET_HEDGE)
	hedge.set("profile", 0)
	hedge.set("draw_range", PLANT_RANGE)
	hedge.position = Vector3(centre.x, 0, centre.y)
	hedge.rotation.y = atan2(-tangent.y, tangent.x)
	holder.add_child(hedge, true)
	_count("hedges")
	for side in [-1.0, 1.0]:
		_street_plant("shrub", centre + tangent * side * (STREET_HEDGE * .5 + 0.6), 1, side)
	return ""

## The fallback: two domed shrubs either side of the group's middle.
func _street_pair(centre: Vector2, tangent: Vector2) -> String:
	for side in [-1.0, 1.0]:
		var reason := _blocked(centre + tangent * side * 0.75, 0.7)
		if reason != "":
			return reason
	for side in [-1.0, 1.0]:
		_street_plant("shrub", centre + tangent * side * 0.75, 1, side)
	return ""

func _street_plant(species: String, at: Vector2, profile: int, turn: float) -> void:
	var plant: Node3D = load(SPECIES % species).instantiate()
	plant.name = "Street yew" if profile == 3 else "Street shrub"
	plant.set("profile", profile)
	plant.set("draw_range", PLANT_RANGE)
	plant.position = Vector3(at.x, 0, at.y)
	plant.rotation.y = 1.2 + turn * 0.9
	holder.add_child(plant, true)
	_count("yews" if profile == 3 else "shrubs")
