extends RefCounted
## The park inside the ring road as Boston's Public Garden (user, 23 Dec 2026: "the whole park should
## feel like boston public garden. and adjust the trails and fountains to fit it").
## Plan and sources: docs/evidence/boston-garden-20261223/README.md. Base step `boston_garden`
## (base.gd). Town coordinates: +X west, +Z north.
##
## - One walk network: every route in ROUTES has the same width (the axis a little wider). The routes
##   are joined into one shape, its inner corners rounded, then laid on the saved lawn relief triangle
##   by triangle, so nothing floats, overlaps or ends in a point. verify.gd in the evidence folder
##   fails on a loose end, a part that is not joined to the rest and two walks side by side.
## - Everything that stands still (paving, granite edging, bed stones, lamps, chains, fence, gates) is
##   merged by colour in the vertices into one mesh per CELL square: one draw each.
## - Flowers are MultiMeshes of small meshes (baked_multimesh.gd), one set per ZONES entry.
## - Which statue stands on the plaza is one line in scenes/landmarks/washington.tscn (no bake needed).
const Plaza := preload("res://scripts/buildings/monument_plaza.gd")
const Geo := preload("res://scripts/buildings/monument_plaza.gd").Geo
const Palette := preload("res://scripts/core/game_palette.gd")

const STATUE_AT := Vector2(53, 139)
const FOUNTAINS := [Vector2(79, 127.5), Vector2(79, 150.5)]
const EAST_CIRCLE := Vector2(-78.5, 139)
const WALK := 3.0
const AXIS := 4.0
## Walk centrelines (town x, z), drawn as smooth curves through these points:
## name -> [points, width, straight].
const ROUTES := {
	"Arlington gate walk": [[[95.0, 139], [63.0, 139]], AXIS, true],
	"Bridge promenade": [[[43.0, 139], [1.9, 139]], AXIS, true],
	"Charles gate walk": [[[-41.9, 139], [-104.0, 139]], AXIS, true],
	"North fountain gate arm": [[[91.0, 139], [88.0, 142.6], [84.6, 147.4], [79, 150.5]], WALK, false],
	"South fountain gate arm": [[[91.0, 139], [88.0, 135.4], [84.6, 130.6], [79, 127.5]], WALK, false],
	"North fountain statue arm": [[[79, 150.5], [72.5, 151.6], [66.0, 150.4], [60.4, 147.3]], WALK, false],
	"South fountain statue arm": [[[79, 127.5], [72.5, 126.4], [66.0, 127.6], [60.4, 130.7]], WALK, false],
	"North cross walk": [[[53, 149.6], [53, 165.6]], WALK, true],
	"South cross walk": [[[53, 128.4], [53, 111.9]], WALK, true],
	"Lawn cross walk": [[[28, 163.6], [28, 108.6]], WALK, true],
	"North garden walk": [[[95.0, 166], [89, 164.6], [79.4, 162.2], [70, 162.7], [62, 164.7], [53, 165.6], [40, 165.6], [28, 163.6], [18.5, 160.2], [10.0, 155.5]], WALK, false],
	"North fountain garden link": [[[79, 150.5], [79.4, 162.2]], WALK, true],
	"South garden walk": [[[79, 127.5], [77.2, 121.4], [72.2, 116.2], [66.0, 113.4], [53, 111.9], [40, 111.0], [28, 108.6], [17.5, 105.0], [9.8, 103.6]], WALK, false],
	"Playground link": [[[62, 164.7], [62, 172.1]], WALK, true],
	"Farm link": [[[66, 113.4], [66, 109.6]], WALK, true],
	"School gate walk": [[[10, 192.0], [10.4, 184.5], [8.0, 177.0], [2.9, 170.4]], WALK, false],
	"North lawn walk": [[[10.4, 184.5], [20.5, 179.6], [30.0, 172.8], [38.5, 165.7]], WALK, false],
	"Home gate walk": [[[0, 73.0], [-0.4, 79.5], [-3.6, 85.8], [-9.0, 91.0]], WALK, false],
	"Picnic lawn walk": [[[-2.0, 83.4], [4.5, 87.2], [12.5, 87.0], [20.5, 88.6], [26.0, 97.0], [28, 108.6]], WALK, false],
	"Restaurant gate walk": [[[-45, 73.0], [-45.2, 81], [-43.0, 90], [-39.3, 98.9]], WALK, false],
	"Northeast garden walk": [[[-79, 192.0], [-78.0, 188.7], [-71.5, 186.2], [-63.5, 181.5], [-57.4, 173.0], [-55.4, 160], [-58.2, 148.5], [-59.0, 139]], WALK, false],
	"Zoo walk": [[[-78, 126.6], [-78.5, 139]], WALK, true],
	"Chapel walk": [[[-78.5, 139], [-77.2, 148], [-77.2, 158], [-79.0, 168.7]], WALK, false],
	"Gazebo link": [[[-90.5, 139], [-93.4, 142.4], [-95.0, 148.3]], WALK, false],
	"Swan boat landing walk": [[[-50.3, 127], [-47.2, 127]], WALK, true],
}
## The only places where a walk may end, and what it meets there. verify.gd checks each one.
const ENDS := {
	"ring road, Arlington gate": [95.0, 139], "ring road, west crossing": [95.0, 166], "ring road, school crossing": [10, 192.0],
	"ring road, chapel crossing": [-79, 192.0], "ring road, home crossing": [0, 73.0], "ring road, restaurant crossing": [-45, 73.0],
	"ring road, east gate": [-104.0, 139], "bridge, west end": [1.9, 139], "bridge, east end": [-41.9, 139], "playground": [62, 172.1],
	"farm gate": [66, 109.6], "zoo gate": [-78, 126.6], "chapel door": [-79, 168.7], "gazebo": [-95, 148.3], "swan boat dock": [-47.2, 127]}
const RING := 11.2
const RING_WIDTH := 3.2
const FOUNTAIN_PLACE := 4.7
const PAVING_LIFT := 0.045
const EDGE_LIFT := 0.1
const LAWN_LIFT := 0.014
const CELL := 105.0

const C_WALK := Color("cbb7a2")       # rosy asphalt, light enough for the storybook town
const C_WALK_WORN := Color("d6c4b0")
const C_EDGE := Color("ece2d2")       # granite edging
const C_BAND := Color("ddd3c6")       # granite setts across the walks
const C_GRANITE := Color("d9d2c8")
const C_GRANITE_DARK := Color("b9b0a6")
const C_BED := Color("5b8a45")        # leaves under the flowers
const C_BED_DARK := Color("4a7540")
const C_BRONZE := Color("6a5a3c")

# Flower colours: white, blush, rose, coral, butter, lavender (seasonal bedding in calm drifts).
const F_WHITE := Color("fff6ea")
const F_BLUSH := Color("f9c0cc")
const F_ROSE := Color("ec7f9d")
const F_CORAL := Color("ee6c58")
const F_BUTTER := Color("fbd35f")
const F_LILAC := Color("a78ad8")
## Bedding schemes from the edge inward: [from this distance off the edge, kind, colours, size].
const SCHEMES := {
	"entrance": [[0.0, "mound", [F_WHITE], 1.0], [0.62, "tulip", [F_ROSE, F_BLUSH], 1.25], [1.4, "tulip", [F_CORAL], 1.4], [2.1, "tulip", [F_BUTTER], 1.5]],
	"ring": [[0.0, "mound", [F_BUTTER], 0.95], [0.38, "spike", [F_LILAC], 1.15]],
	"promenade": [[0.0, "mound", [F_WHITE], 0.95], [0.36, "tulip", [F_ROSE, F_BLUSH], 1.25]],
	"cross": [[0.0, "mound", [F_WHITE], 0.95], [0.36, "tulip", [F_CORAL, F_BUTTER], 1.25]],
	"statue": [[0.0, "mound", [F_WHITE, F_BLUSH], 0.9]],
	"circle": [[0.0, "mound", [F_WHITE], 1.0], [0.6, "tulip", [F_ROSE], 1.25], [1.2, "tulip", [F_LILAC], 1.35], [1.9, "tulip", [F_BUTTER], 1.5]],
}
const ZONES := {"Entrance": 62.0, "Lawns": 0.0, "East": -1000.0}   # zone -> lowest x

## Trees that stood in a new walk or in a view, moved with their crown platform: name -> [x, z].
const TREE_MOVES := {
	"Garden grove tree17": [-15.0, 82.5], "Garden grove tree": [18.0, 175.0], "Garden specimen tree12": [24.5, 169.6],
	"Garden grove tree7": [-65.0, 131.6], "Garden grove tree12": [-68.6, 150.4], "Garden grove tree16": [17.4, 156.0],
	"Garden specimen tree3": [22.0, 154.6], "Garden specimen tree10": [82.6, 116.2], "Garden grove tree8": [40.5, 119.0],
	"Garden specimen tree2": [20.4, 121.6], "Garden grove tree5": [18.0, 114.6], "Garden grove tree4": [-66.5, 175.6],
	"Garden grove tree11": [16.2, 150.4],
	# The big willows at the water's edge: either side of the bridge as seen from the statue, and by the dock.
	"Weeping willow": [3.9, 148.6], "Weeping willow2": [-45.2, 117.8], "Weeping willow3": [-32.4, 174.6],
}
## New specimen trees: species, x, z, scale, profile, turn.
const NEW_TREES := [
	["oak", 88.0, 157.6, 1.25, 1, 0.4], ["oak", 88.0, 120.4, 1.25, 2, 2.1],
	["cherry_tree", 89.6, 149.6, 0.95, 0, 1.0], ["cherry_tree", 89.6, 128.4, 0.95, 1, 2.6],
	["oak", 40.5, 159.0, 1.1, 0, 1.7], ["maple", 88.6, 172.5, 1.15, 1, 0.3],
	["maple", 35.5, 103.6, 1.1, 2, 2.0], ["cherry_tree", 16.2, 127.6, 0.95, 2, 0.2],
	["cherry_tree", -54.6, 144.6, 0.95, 0, 0.9], ["oak", -66.5, 163.5, 1.2, 1, 0.5],
	["cherry_tree", -86.8, 147.0, 0.95, 0, 2.2],
	["oak", -76.0, 78.8, 1.1, 0, 1.2], ["maple", -91.0, 79.0, 1.1, 1, 2.0],
	["birch", -31.0, 82.0, 1.1, 1, 0.8], ["oak", -25.5, 85.0, 1.1, 0, 1.9],
]
## New willows: x, z. All willows are one mesh, turned so that they lean over the water.
const NEW_WILLOWS := [[-1.7, 129.4], [8.0, 114.2], [-39.6, 160.8]]
const WILLOW_SCALE := {"Weeping willow": 1.05, "Weeping willow2": 0.95, "Weeping willow4": 1.05}
## Clipped yews (the 28 "Promenade topiary" word shrubs), mirrored about the axis: x, distance from z 139.
const YEWS_AXIS := [[38.4, 4.2], [32.4, 4.2], [23.6, 4.2], [17.6, 4.2], [92.6, 4.6]]
## ... and beside the cross walks: x, z.
const YEWS_CROSS := [[56.0, 154.4], [50.0, 154.4], [56.0, 159.0], [50.0, 159.0], [56.0, 123.6], [50.0, 123.6], [56.0, 119.0], [50.0, 119.0],
	[31.0, 122.6], [25.0, 122.6], [31.0, 128.8], [25.0, 128.8], [31.0, 149.2], [25.0, 149.2], [31.0, 155.4], [25.0, 155.4],
	[-70.6, 142.9], [-70.6, 135.1]]
const YEW_SCALE := 1.3
## Benches: x, z, and the point they look at. The first five are the old garden benches.
const BENCHES := [[7.75, 106.3, 0, 106.3], [-44.8, 168.0, -44.8, 160], [-52.8, 120.0, -46, 120], [34.6, 135.9, 34.6, 139], [34.6, 142.1, 34.6, 139],
	[19.8, 142.1, 19.8, 139], [19.8, 135.9, 19.8, 139], [82.9, 155.0, 79, 150.5], [82.9, 123.0, 79, 127.5],
	[-64.5, 142.1, -64.5, 139], [-64.5, 135.9, -64.5, 139], [13.7, 122.0, 5, 122],
	[66.6, 153.2, 53, 139], [66.6, 124.8, 53, 139]]      # the statue from its front right (and mirrored)

var town: Node3D
var garden: Node3D
var game
var heights := {}
var outer := PackedVector2Array()           # the walk network ...
var lawns: Array[PackedVector2Array] = []   # ... and the lawns it encloses
var cells := {}                             # Vector2i -> Geo
var flowers := {}                           # zone -> kind -> [[Transform3D, Color], ...]
var globes := {}                            # zone -> Geo
var curves := {}                            # route -> PackedVector2Array
var taken: Array = []                       # [centre, radius] kept free
var solids: Array = []                      # [Shape3D, Transform3D] of lamps, posts and fence
var rng := RandomNumberGenerator.new()

func build(town_root: Node3D, main) -> void:
	town = town_root
	game = main
	garden = town.get_node("PublicGarden")
	rng.seed = 20261223
	_read_ground()
	var names: Array = garden.get_meta("walking_path_names")
	var old: PackedVector3Array = PackedVector3Array(garden.get_meta("walking_paths")[names.find("Lagoon walk")])
	var loop := PackedVector2Array()
	for p in old:
		if loop.is_empty() or loop[-1].distance_to(Vector2(p.x, p.z)) > 1.2: loop.append(Vector2(p.x, p.z))
	if loop[0].distance_to(loop[-1]) < 1.0: loop.remove_at(loop.size() - 1)
	plan(loop)
	var gone := _clear()
	_trees()
	_yews()
	_benches()
	var faces := _pave()
	_bands()
	_mow()
	for bed in beds():
		_plant(bed[0], bed[1])
	_fountains()
	_gates()
	_lamps()
	_chains()
	for z in [143.6, 134.4]: _hoops(offset(lawn_at(74, z), -0.42))
	_hoops(circle(EAST_CIRCLE, 2.86, 40))
	var planted := _set_flowers()
	_finish(faces)
	print("BASE boston_garden: %d old pieces gone, %d walks, %d lawns, %d flowers, %d lamps and posts, %d mesh cells" % [gone, curves.size(), lawns.size(), planted, solids.size(), cells.size()])

# ------------------------------------------------------------------------------- the plan (no scene)

static func smooth(points: Array, straight: bool) -> PackedVector2Array:
	var p: Array = points.map(func(q): return Vector2(q[0], q[1]))
	var out := PackedVector2Array()
	for i in p.size() - 1:
		var a: Vector2 = p[maxi(i - 1, 0)]
		var b: Vector2 = p[i]
		var c: Vector2 = p[i + 1]
		var d: Vector2 = p[mini(i + 2, p.size() - 1)]
		var steps := maxi(1, int(b.distance_to(c) / 0.9))
		for k in steps:
			var t := float(k) / steps
			out.append(b.lerp(c, t) if straight else b.cubic_interpolate(c, a, d, t))
	out.append(p[-1])
	return out

static func circle(at: Vector2, radius: float, count := 64) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in count:
		out.append(at + Vector2.from_angle(TAU * i / count) * radius)
	return out

static func signed_area(shape: PackedVector2Array) -> float:
	var sum := 0.0
	for i in shape.size(): sum += shape[i].cross(shape[(i + 1) % shape.size()])
	return sum * 0.5

## Points no closer than `least`, without the last one meeting the first.
static func thin(shape: PackedVector2Array, least := 0.25) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in shape:
		if out.is_empty() or out[-1].distance_to(p) > least: out.append(p)
	while out.size() > 3 and out[0].distance_to(out[-1]) < least: out.remove_at(out.size() - 1)
	return out

## The largest piece of `shape` grown (or shrunk) by `by`, with round corners.
static func offset(shape: PackedVector2Array, by: float) -> PackedVector2Array:
	var best := PackedVector2Array()
	for piece in Geometry2D.offset_polygon(shape, by, Geometry2D.JOIN_ROUND):
		if not Geometry2D.is_polygon_clockwise(piece) and (best.is_empty() or absf(signed_area(piece)) > absf(signed_area(best))): best = piece
	return best

func _join(shape: PackedVector2Array, title: String) -> void:
	if Geometry2D.is_polygon_clockwise(shape): shape.reverse()
	if outer.is_empty():
		outer = shape
		return
	var kept: Array[PackedVector2Array] = []
	for lawn in lawns:
		for piece in Geometry2D.clip_polygons(lawn, shape):
			assert(not Geometry2D.is_polygon_clockwise(piece), "boston_garden: %s lies loose in a lawn" % title)
			kept.append(piece)
	var found := 0
	for piece in Geometry2D.merge_polygons(outer, shape):
		if Geometry2D.is_polygon_clockwise(piece):
			piece.reverse()
			kept.append(piece)
		else:
			outer = piece
			found += 1
	assert(found == 1, "boston_garden: %s does not touch the walks before it" % title)
	lawns = kept

static func width_of(title: String) -> float:
	return ROUTES[title][1] if ROUTES.has(title) else (RING_WIDTH if title == "Statue ring" else WALK)

func plan(lagoon_walk: PackedVector2Array) -> void:
	for title in ROUTES:
		curves[title] = smooth(ROUTES[title][0], ROUTES[title][2])
	# The walks to a fountain end on the paving round its basin.
	for title in ROUTES:
		var line: PackedVector2Array = curves[title]
		for at in FOUNTAINS:
			while line[0].distance_to(at) < 3.4: line.remove_at(0)
			while line[-1].distance_to(at) < 3.4: line.remove_at(line.size() - 1)
		curves[title] = line
	curves["Statue ring"] = circle(STATUE_AT, RING, 72)
	curves["Lagoon walk"] = lagoon_walk
	curves["South fountain place"] = circle(FOUNTAINS[0], 3.5, 40)
	curves["North fountain place"] = circle(FOUNTAINS[1], 3.5, 40)
	curves["East flower circle"] = circle(EAST_CIRCLE, 4.6, 48)
	for title in curves:
		if not ROUTES.has(title): curves[title].append(curves[title][0])
	# Joined in an order in which each piece touches what is there.
	var order: Array = ["Bridge promenade", "Statue ring", "Arlington gate walk", "North fountain gate arm", "South fountain gate arm", "North fountain statue arm",
		"South fountain statue arm", "Lagoon walk", "North garden walk", "South garden walk", "Swan boat landing walk", "School gate walk", "Home gate walk", "Restaurant gate walk"]
	order.append("East flower circle")
	# The bridge is no paving, so the east bank hangs on the lagoon walk.
	order.insert(order.size() - 1, "Charles gate walk")
	for title in ROUTES:
		if not title in order: order.append(title)
	for title in order:
		var line: PackedVector2Array = curves[title]
		var wide := width_of(title)
		if line[0].distance_to(line[-1]) < 0.01:   # a loop: two halves with a short overlap
			var half := line.size() / 2
			for part in [line.slice(0, half + 2), line.slice(half, line.size()) + line.slice(1, 3)]:
				_join(_ribbon(part, wide), title)
		else:
			_join(_ribbon(line, wide), title)
	for at in FOUNTAINS: _join(circle(at, FOUNTAIN_PLACE), "a fountain place")
	# Round the corners where walks meet.
	outer = soften(thin(offset(offset(outer, 2.0), -2.0)))
	# The square ends at roads and gates, which the rounding nibbles at.
	for title in ROUTES:
		var line: PackedVector2Array = curves[title]
		for end in [[line[0], line[1]], [line[-1], line[-2]]]:
			if not ENDS.values().any(func(e): return end[0].distance_to(Vector2(e[0], e[1])) < 0.05): continue
			for piece in Geometry2D.merge_polygons(outer, _ribbon(PackedVector2Array([end[0], end[0] + (end[1] - end[0]).normalized() * 0.8]), width_of(title))):
				if not Geometry2D.is_polygon_clockwise(piece): outer = piece
	outer = thin(outer, 0.05)
	var rounded: Array[PackedVector2Array] = []
	for lawn in lawns:
		var inner := offset(lawn, -1.3)
		if inner.size() < 3 or signed_area(inner) < 1.5: continue      # a sliver between walks is paved
		rounded.append(soften(thin(offset(inner, 1.3))))
	lawns = rounded

## Cuts every visible corner twice into a curve; the square ends at gates and roads stay.
static func soften(shape: PackedVector2Array) -> PackedVector2Array:
	for turn in 2:
		var out := PackedVector2Array()
		for i in shape.size():
			var p := shape[i]
			var a := shape[i - 1] - p
			var b := shape[(i + 1) % shape.size()] - p
			if absf((-a).angle_to(b)) < deg_to_rad(7.0) or ENDS.values().any(func(e): return p.distance_to(Vector2(e[0], e[1])) < 2.3):
				out.append(p)
				continue
			out.append(p + a.normalized() * minf(a.length() * 0.28, 0.7))
			out.append(p + b.normalized() * minf(b.length() * 0.28, 0.7))
		shape = out
	return thin(shape, 0.12)

static func _ribbon(line: PackedVector2Array, wide: float) -> PackedVector2Array:
	var made := Geometry2D.offset_polyline(line, wide * 0.5, Geometry2D.JOIN_ROUND, Geometry2D.END_BUTT)
	assert(made.size() == 1, "boston_garden: a walk crosses itself")
	return made[0]

## The lawn that holds this point.
func lawn_at(x: float, z: float) -> PackedVector2Array:
	for lawn in lawns:
		if Geometry2D.is_point_in_polygon(Vector2(x, z), lawn): return lawn
	assert(false, "boston_garden: no lawn at %s, %s" % [x, z])
	return PackedVector2Array()

static func strip(a: Vector2, b: Vector2, half: float) -> PackedVector2Array:
	return thin(Geometry2D.offset_polyline(PackedVector2Array([a, b]), half, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)[0], 0.2)

## Every flower bed: [outline, scheme].
func beds() -> Array:
	var out := []
	for z in [143.6, 134.4]:
		out.append([thin(offset(offset(lawn_at(74, z), -2.0), 0.8), 0.3), "entrance"])
	for side in [1.0, -1.0]:
		var arc := PackedVector2Array()
		for i in 17:
			arc.append(STATUE_AT + Vector2.from_angle(deg_to_rad(lerpf(110.0, 157.0, i / 16.0)) * side) * 14.6)
		out.append([thin(Geometry2D.offset_polyline(arc, 0.75, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)[0], 0.2), "ring"])
		for x in [[32.0, 37.0], [16.6, 24.2]]:
			out.append([strip(Vector2(x[0], 139 + 6.9 * side), Vector2(x[1], 139 + 6.9 * side), 0.72), "promenade"])
		for x in [48.0, 58.0]:
			out.append([strip(Vector2(x, 139 + 16.8 * side), Vector2(x, 139 + 22.6 * side), 0.72), "cross"])
		out.append([strip(STATUE_AT + Vector2(-2.3, 3.25 * side), STATUE_AT + Vector2(2.3, 3.25 * side), 0.42), "statue"])
	out.append([circle(EAST_CIRCLE, 2.4, 32), "circle"])
	return out

# ------------------------------------------------------------------------------- ground

func _read_ground() -> void:
	var lawn: MeshInstance3D = garden.get_node("Rolling park ground")
	for v in lawn.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var key := Vector2i(roundi(v.x), roundi(v.z))
		heights[key] = maxf(heights.get(key, 0.0), v.y)

## Height of the drawn lawn: flat triangles, each cell cut from (x + 1, z) to (x, z + 1).
func ground(p: Vector2) -> float:
	var x := floori(p.x)
	var z := floori(p.y)
	var fx := p.x - x
	var fz := p.y - z
	var a: float = heights.get(Vector2i(x, z), 0.012)
	var b: float = heights.get(Vector2i(x + 1, z), 0.012)
	var c: float = heights.get(Vector2i(x, z + 1), 0.012)
	var d: float = heights.get(Vector2i(x + 1, z + 1), 0.012)
	if fx + fz <= 1.0: return a + (b - a) * fx + (c - a) * fz
	return d + (c - d) * (1.0 - fx) + (b - d) * (1.0 - fz)

func on(p: Vector2, lift := 0.0) -> Vector3:
	return Vector3(p.x, ground(p) + lift, p.y)

func geo_at(p: Vector2) -> Geo:
	var key := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	if not cells.has(key): cells[key] = Geo.new()
	return cells[key]

static func zone_at(p: Vector2) -> String:
	for zone in ZONES:
		if p.x >= ZONES[zone]: return zone
	return "East"

## Calls paint(a, b, c, cell) for every flat piece of `shape` minus `holes`.
func drape(shape: PackedVector2Array, holes: Array, paint: Callable) -> void:
	var box := Rect2(shape[0], Vector2.ZERO)
	for p in shape: box = box.expand(p)
	const TILE := 4
	for tx in range(floori(box.position.x / TILE), ceili(box.end.x / TILE)):
		for tz in range(floori(box.position.y / TILE), ceili(box.end.y / TILE)):
			var at := Vector2(tx, tz) * TILE
			var tile := PackedVector2Array([at, at + Vector2(TILE, 0), at + Vector2(TILE, TILE), at + Vector2(0, TILE)])
			var parts: Array = Geometry2D.intersect_polygons(shape, tile)
			for hole in holes:
				var left := []
				for part in parts:
					for piece in Geometry2D.clip_polygons(part, hole):
						assert(not Geometry2D.is_polygon_clockwise(piece), "boston_garden: a hole inside one tile")
						left.append(piece)
				parts = left
				if parts.is_empty(): break
			for part in parts:
				for x in range(tx * TILE, tx * TILE + TILE):
					for z in range(tz * TILE, tz * TILE + TILE):
						var o := Vector2(x, z)
						for face in [PackedVector2Array([o, o + Vector2(1, 0), o + Vector2(0, 1)]), PackedVector2Array([o + Vector2(1, 0), o + Vector2(1, 1), o + Vector2(0, 1)])]:
							for piece in Geometry2D.intersect_polygons(part, face):
								var ids := Geometry2D.triangulate_polygon(piece)
								for i in range(0, ids.size(), 3):
									paint.call(piece[ids[i]], piece[ids[i + 1]], piece[ids[i + 2]], Vector2i(x, z))

static func up_tri(g: Geo, a: Vector3, b: Vector3, c: Vector3) -> void:
	if (b - a).cross(c - a).length() < 0.00001: return
	g.flat(a, b, c, Vector3.UP)

# ------------------------------------------------------------------------------- walks

func _pave() -> PackedVector3Array:
	var faces := PackedVector3Array()
	var solid := []      # a lambda copies packed arrays, so collect in an Array
	drape(outer, lawns, func(a: Vector2, b: Vector2, c: Vector2, cell: Vector2i) -> void:
		var g := geo_at(Vector2(cell) + Vector2(0.5, 0.5))
		g.color = C_WALK.lerp(C_WALK_WORN, 0.5 + 0.5 * sin(cell.x * 0.31) * cos(cell.y * 0.27))
		up_tri(g, on(a, PAVING_LIFT), on(b, PAVING_LIFT), on(c, PAVING_LIFT))
		for p in [a, b, c]: solid.append(on(p, PAVING_LIFT)))
	for p in solid: faces.append(p)
	_edging(outer, -1.0)
	for lawn in lawns: _edging(lawn, 1.0)
	return faces

## Granite stones along a walk's edge: a soft-shouldered kerb, a few centimetres high, on the lawn side.
func _edging(shape: PackedVector2Array, inward: float) -> void:
	var line := PackedVector2Array()
	for i in shape.size():
		var a := shape[i]
		var b := shape[(i + 1) % shape.size()]
		var steps := maxi(1, ceili(a.distance_to(b)))
		for k in steps: line.append(a.lerp(b, float(k) / steps))
	var sides := PackedVector2Array()
	for i in line.size():
		var t := (line[(i + 1) % line.size()] - line[i - 1]).normalized()
		sides.append(Vector2(-t.y, t.x) * inward)      # towards the lawn (counter-clockwise shapes)
	for i in line.size():
		var j := (i + 1) % line.size()
		if _across_end(line[i], line[j]): continue
		var g := geo_at((line[i] + line[j]) * 0.5)
		g.color = C_EDGE
		var rows := []
		for k in [i, j]:
			var p := line[k]
			var s := sides[k]
			rows.append([on(p, PAVING_LIFT - 0.02), on(p + s * 0.05, EDGE_LIFT), on(p + s * 0.19, EDGE_LIFT), on(p + s * 0.25, -0.03)])
		var out3 := Vector3(sides[i].x, 0, sides[i].y)
		for k in 3:
			var n: Vector3 = [(-out3 + Vector3.UP).normalized(), Vector3.UP, (out3 + Vector3.UP).normalized()][k]
			g.quad(rows[0][k], rows[1][k], rows[1][k + 1], rows[0][k + 1], n, n, n, n)

## True for the short edge that closes a walk where it meets the road, the bridge or a gate.
func _across_end(a: Vector2, b: Vector2) -> bool:
	var mid := (a + b) * 0.5
	for place in ENDS:
		var at := Vector2(ENDS[place][0], ENDS[place][1])
		if mid.distance_to(at) > 2.1: continue
		for title in ROUTES:
			var line: PackedVector2Array = curves[title]
			for pair in [[line[0], line[1]], [line[-1], line[-2]]]:
				if pair[0].distance_to(at) < 0.05:
					return absf((b - a).normalized().dot((pair[1] - pair[0]).normalized())) < 0.5 and absf((mid - at).dot((pair[1] - pair[0]).normalized())) < 0.4
	return false

## Granite setts across a walk: a band between two points.
func _sett_band(a: Vector2, b: Vector2, wide := 0.6) -> void:
	var half := (b - a).normalized().orthogonal() * wide * 0.5
	drape(PackedVector2Array([a - half, b - half, b + half, a + half]), [], func(p: Vector2, q: Vector2, r: Vector2, cell: Vector2i) -> void:
		var g := geo_at(Vector2(cell) + Vector2(0.5, 0.5))
		g.color = C_BAND
		up_tri(g, on(p, PAVING_LIFT + 0.012), on(q, PAVING_LIFT + 0.012), on(r, PAVING_LIFT + 0.012)))

func _bands() -> void:
	for x in [93.4, 65.6, 40.0, 31.0, 25.0, 13.0, -52.6, -70.8, -86.2]:
		_sett_band(Vector2(x, 137.02), Vector2(x, 140.98))
	for z in [152.4, 162.0, 125.6, 115.6]: _sett_band(Vector2(51.52, z), Vector2(54.48, z))
	for z in [143.0, 135.0, 160.0, 112.4]: _sett_band(Vector2(26.52, z), Vector2(29.48, z))

## Clipped lawns between the formal walks: the town's grass in a calmer green, mown in stripes.
func _mow() -> void:
	var tones := [Geo.new(), Geo.new()]
	for lawn in lawns:
		var middle := Vector2.ZERO
		for p in lawn: middle += p
		middle /= lawn.size()
		if middle.x < 13 or middle.x > 90 or middle.y < 112 or middle.y > 166: continue
		drape(lawn, [], func(a: Vector2, b: Vector2, c: Vector2, cell: Vector2i) -> void:
			up_tri(tones[posmod(floori(cell.y / 2.0), 2)], on(a, LAWN_LIFT), on(b, LAWN_LIFT), on(c, LAWN_LIFT)))
	for i in 2:
		var view := MeshInstance3D.new()
		view.name = ["Clipped lawn", "Clipped lawn stripes"][i]
		view.mesh = tones[i].commit()
		view.material_override = load(["res://shaders/grass_clipped.tres", "res://shaders/grass_clipped_light.tres"][i])
		view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		garden.add_child(view, true)

# ------------------------------------------------------------------------------- beds

static func edge_distance(p: Vector2, shape: PackedVector2Array) -> float:
	var near := INF
	for i in shape.size():
		near = minf(near, p.distance_to(Geometry2D.get_closest_point_to_segment(p, shape[i], shape[(i + 1) % shape.size()])))
	return near

static func mound(d: float) -> float:
	return 0.06 + 0.34 * (1.0 - exp(-d * 1.1))

func _plant(shape: PackedVector2Array, scheme: String) -> void:
	# Low granite stones round the bed.
	var g := geo_at(shape[0])
	var ring := []
	for i in shape.size():
		var a := (shape[i] - shape[i - 1]).normalized()
		var b := (shape[(i + 1) % shape.size()] - shape[i]).normalized()
		var n := (a + b).normalized().orthogonal()
		if Geometry2D.is_point_in_polygon(shape[i] + n * 0.03, shape): n = -n
		ring.append([on(shape[i], 0.02), on(shape[i], 0.13), on(shape[i] + n * 0.14, 0.13), on(shape[i] + n * 0.2, -0.02), Vector3(n.x, 0, n.y)])
	g.color = C_EDGE
	for i in ring.size():
		var a: Array = ring[i]
		var b: Array = ring[(i + 1) % ring.size()]
		for k in 3:
			var na: Vector3 = [(-a[4] + Vector3.UP * 0.4).normalized(), Vector3.UP, (a[4] + Vector3.UP * 0.8).normalized()][k]
			var nb: Vector3 = [(-b[4] + Vector3.UP * 0.4).normalized(), Vector3.UP, (b[4] + Vector3.UP * 0.8).normalized()][k]
			g.quad(a[k], b[k], b[k + 1], a[k + 1], na, nb, nb, na)
	# A cushion of leaves, higher towards the middle.
	var box := Rect2(shape[0], Vector2.ZERO)
	for p in shape: box = box.expand(p)
	const STEP := 0.7
	for x in ceili(box.size.x / STEP):
		for z in ceili(box.size.y / STEP):
			var o := box.position + Vector2(x, z) * STEP
			var tile := PackedVector2Array([o, o + Vector2(STEP, 0), o + Vector2(STEP, STEP), o + Vector2(0, STEP)])
			for piece in Geometry2D.intersect_polygons(shape, tile):
				var ids := Geometry2D.triangulate_polygon(piece)
				for i in range(0, ids.size(), 3):
					var c := []
					for k in 3:
						var p: Vector2 = piece[ids[i + k]]
						c.append(on(p, mound(edge_distance(p, shape))))
					g.color = C_BED.lerp(C_BED_DARK, rng.randf())
					up_tri(g, c[0], c[1], c[2])
	# Flowers in bands from the edge inward, set in a jittered triangle grid.
	var bands: Array = SCHEMES[scheme]
	var gap := 0.37 if scheme in ["entrance", "circle"] else 0.36
	var zone := zone_at((shape[0] + shape[shape.size() / 2]) * 0.5)
	for row in ceili(box.size.y / (gap * 0.87)) + 1:
		for col in ceili(box.size.x / gap) + 1:
			var p := box.position + Vector2((col + (0.5 if row % 2 else 0.0)) * gap, row * gap * 0.87)
			p += Vector2(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.05, 0.05))
			if not Geometry2D.is_point_in_polygon(p, shape): continue
			var d := edge_distance(p, shape)
			if d < 0.12: continue
			var band: Array = bands[0]
			for b in bands:
				if d >= b[0]: band = b
			var tints: Array = band[2]
			# Two colours of one band stand in soft drifts, not as confetti.
			var tint: Color = tints[0] if tints.size() == 1 or sin(p.x * 1.1 + p.y * 0.7) > 0.0 else tints[1]
			tint = tint.lerp(Color.WHITE, rng.randf_range(0.0, 0.12))
			var size: float = band[3] * rng.randf_range(0.9, 1.1)
			var turn := Basis.from_euler(Vector3(rng.randf_range(-0.1, 0.1), rng.randf_range(0, TAU), rng.randf_range(-0.1, 0.1)))
			_flower(zone, band[1], Transform3D(turn * Basis.from_scale(Vector3.ONE * size), on(p, mound(d) - 0.02)), tint)

func _flower(zone: String, kind: String, pose: Transform3D, tint: Color) -> void:
	if not flowers.has(zone): flowers[zone] = {}
	if not flowers[zone].has(kind): flowers[zone][kind] = []
	flowers[zone][kind].append([pose, tint])

static func flower_mesh(kind: String) -> ArrayMesh:
	var g := Geo.new()
	match kind:
		"tulip":     # a full cup, 15 cm across
			g.lathe(Vector3(0, 0.26, 0), [Vector2(0.025, 0.0), Vector2(0.075, 0.035), Vector2(0.088, 0.09), Vector2(0.06, 0.17)], 7)
			g.lathe(Vector3(0, 0.26, 0), [Vector2(0.06, 0.17), Vector2(0.0, 0.1)], 7)
		"mound":     # six small open flowers with a yellow heart
			for i in 6:
				var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 5.0) * (0.13 if i < 5 else 0.0)
				var lean := (Vector3.UP + out * 4.0).normalized()
				var side := lean.cross(Vector3.RIGHT).normalized()
				var heart := out + Vector3.UP * (0.12 if i < 5 else 0.17)
				g.color = Color.WHITE
				for k in 5:
					var p := side.rotated(lean, TAU * (k + i * 0.3) / 5.0)
					var q := side.rotated(lean, TAU * (k + 0.5 + i * 0.3) / 5.0)
					var r := side.rotated(lean, TAU * (k - 0.5 + i * 0.3) / 5.0)
					var tip := heart + p * 0.082 - lean * 0.012
					g.tri(heart, heart + q * 0.05, tip, lean, lean, (lean + p * 0.4).normalized())
					g.tri(heart, heart + r * 0.05, tip, lean, lean, (lean + p * 0.4).normalized())
				g.color = Color(1.0, 0.82, 0.42)
				for k in 5:
					g.tri(heart + lean * 0.02, heart + lean * 0.004 + side.rotated(lean, TAU * k / 5.0) * 0.024, heart + lean * 0.004 + side.rotated(lean, TAU * (k + 1) / 5.0) * 0.024, lean, lean, lean)
		"spike":
			g.lathe(Vector3(0, 0.1, 0), [Vector2(0.05, 0.0), Vector2(0.085, 0.08), Vector2(0.05, 0.28), Vector2(0.0, 0.4)], 5)
		"leaves":    # a stem and three blades
			g.color = Plaza.LEAF
			for i in 3:
				var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 3.0)
				var side := out.cross(Vector3.UP) * 0.045
				var n := (out + Vector3.UP).normalized()
				var tip := out * 0.13 + Vector3.UP * 0.25
				g.flat(-side, side, tip, n)
				g.flat(-side, side, tip, -n)
			g.color = Plaza.STEM
			for i in 3:
				var a := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 3.0)
				var b := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 1) / 3.0)
				var up := Vector3.UP * 0.27
				g.quad(a * 0.014, b * 0.014, b * 0.014 + up, a * 0.014 + up, a, b, b, a)
	return g.commit()

func _set_flowers() -> int:
	var total := 0
	var petal := Plaza.material(Color.WHITE, 0.6)
	var leaf := Plaza.material(Color.WHITE, 0.8)
	for zone in flowers:
		var stems := []
		for kind in flowers[zone]:
			var items: Array = flowers[zone][kind]
			total += items.size()
			_multi("%s bedding %s" % [zone, kind], flower_mesh(kind), items, true, petal)
			if kind != "mound": stems.append_array(items)
		if not stems.is_empty(): _multi("%s bedding leaves" % zone, flower_mesh("leaves"), stems, false, leaf)
	return total

func _multi(title: String, mesh: ArrayMesh, items: Array, colored: bool, mat: Material) -> void:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = colored
	many.mesh = mesh
	many.instance_count = items.size()
	var data := PackedFloat32Array()
	var bounds := AABB(items[0][0].origin, Vector3.ZERO)
	for item in items:
		var t: Transform3D = item[0]
		var b := t.basis
		data.append_array([b.x.x, b.y.x, b.z.x, t.origin.x, b.x.y, b.y.y, b.z.y, t.origin.y, b.x.z, b.y.z, b.z.z, t.origin.z])
		if colored: data.append_array([item[1].r, item[1].g, item[1].b, 1.0])
		bounds = bounds.expand(t.origin)
	var node := MultiMeshInstance3D.new()
	node.set_script(preload("res://scripts/objects/baked_multimesh.gd"))
	node.set("instance_buffer", data)
	node.name = title
	node.multimesh = many
	node.custom_aabb = bounds.grow(0.8)
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = 62.0
	node.set_meta("range_trimmed", true)      # render_culling.gd would halve it
	garden.add_child(node, true)

# ------------------------------------------------------------------------------- iron and granite

func _solid(shape: Shape3D, at: Vector3, turn := 0.0) -> void:
	solids.append([shape, Transform3D(Basis(Vector3.UP, turn), at)])

## Period lamp: a post on a stepped foot, a collar and an acorn globe that glows at night.
func _lamp(p: Vector2) -> void:
	assert(not _on_walk(p), "boston_garden: a lamp on a walk at %s" % p)
	var g := geo_at(p)
	var o := on(p)
	g.color = Palette.COBALT
	g.lathe(o, [Vector2(0.2, -0.05), Vector2(0.2, 0.14), Vector2(0.13, 0.22), Vector2(0.11, 0.5), Vector2(0.06, 0.6), Vector2(0.045, 2.35), Vector2(0.11, 2.46), Vector2(0.14, 2.56), Vector2(0.0, 2.58)], 7)
	g.lathe(o + Vector3.UP * 3.02, [Vector2(0.13, 0.0), Vector2(0.05, 0.1), Vector2(0.03, 0.2), Vector2(0.0, 0.22)], 7)
	var zone := zone_at(p)
	if not globes.has(zone): globes[zone] = Geo.new()
	globes[zone].lathe(o + Vector3.UP * 2.56, [Vector2(0.1, 0.0), Vector2(0.2, 0.12), Vector2(0.21, 0.24), Vector2(0.15, 0.4), Vector2(0.08, 0.48)], 9)
	var post := CylinderShape3D.new()
	post.radius = 0.12
	post.height = 2.6
	_solid(post, o + Vector3.UP * 1.3)
	taken.append([p, 0.8])

func _lamps() -> void:
	for side in [1.0, -1.0]:
		for x in [82.4, 71.6, 36.5, 21.7, 14.4, -54.0, -67.4, -87.0, -98.6]:
			_lamp(Vector2(x, 139 + 2.75 * side))
		for angle in [76.0, 104.0]:
			_lamp(STATUE_AT + Vector2.from_angle(deg_to_rad(angle * side)) * 13.5)
	# Informal walks: one lamp every 20 or so, on alternating sides.
	for title in ["North garden walk", "South garden walk", "Lagoon walk", "Northeast garden walk", "School gate walk", "Home gate walk", "Picnic lawn walk", "Restaurant gate walk", "Chapel walk", "North lawn walk"]:
		var line: PackedVector2Array = curves[title]
		var walked := 0.0
		var next := 8.0
		var side := 1.0
		for i in range(1, line.size() - 1):
			walked += line[i].distance_to(line[i - 1])
			if walked < next: continue
			var t := (line[i + 1] - line[i - 1]).normalized()
			for s in [side, -side]:
				var p: Vector2 = line[i] + t.orthogonal() * (WALK * 0.5 + 0.62) * s
				if not _free(p, 0.5): continue
				_lamp(p)
				next = walked + 21.0
				side = -s
				break

## Off the walks, the water and everything planted or standing.
func _free(p: Vector2, room: float) -> bool:
	if _on_walk(p) or edge_distance(p, outer) < room: return false
	for lawn in lawns:
		if edge_distance(p, lawn) < room: return false
	if Geometry2D.is_point_in_polygon(p, garden.get_meta("lagoon_polygon")): return false
	for spot in taken:
		if p.distance_to(spot[0]) < spot[1] + room: return false
	return true

func _on_walk(p: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(p, outer) and not lawns.any(func(l): return Geometry2D.is_point_in_polygon(p, l))

static func _rod(g: Geo, a: Vector3, b: Vector3, r: float, segs := 3) -> void:
	g.loft([a, b], [Vector2(r, r), Vector2(r, r)], Vector3.UP if absf((b - a).normalized().y) < 0.9 else Vector3.RIGHT, segs, false)

## Low posts with a hanging chain along both sides of the bridge promenade, open at benches and lamps.
func _chains() -> void:
	for side in [1.0, -1.0]:
		for run in [[39.6, 36.6], [32.9, 30.6], [25.4, 21.4], [18.2, 14.6]]:
			var count := maxi(1, roundi((run[0] - run[1]) / 1.5))
			var last := Vector3.ZERO
			for i in count + 1:
				var p := Vector2(lerpf(run[0], run[1], float(i) / count), 139 + 2.42 * side)
				var g := geo_at(p)
				g.color = Palette.IRON
				var o := on(p)
				g.lathe(o, [Vector2(0.05, -0.05), Vector2(0.045, 0.5), Vector2(0.075, 0.54), Vector2(0.075, 0.6), Vector2(0.0, 0.67)], 6)
				var top := o + Vector3.UP * 0.5
				if i > 0:
					var before := last
					for k in range(1, 5):
						var t := k / 4.0
						var at := last.lerp(top, t) + Vector3.DOWN * 0.18 * 4.0 * t * (1.0 - t)
						_rod(g, before, at, 0.018)
						before = at
				last = top

## Low cast-iron hoops along a lawn's edge.
func _hoops(shape: PackedVector2Array) -> void:
	var length := 0.0
	for i in shape.size(): length += shape[i].distance_to(shape[(i + 1) % shape.size()])
	var count := roundi(length / 0.66)
	var points := PackedVector2Array()
	var walked := 0.0
	for i in shape.size():
		var a := shape[i]
		var b := shape[(i + 1) % shape.size()]
		var d := a.distance_to(b)
		while points.size() < count and points.size() * length / count <= walked + d:
			points.append(a.lerp(b, (points.size() * length / count - walked) / maxf(d, 0.0001)))
		walked += d
	for i in points.size():
		var a := points[i]
		var b := points[(i + 1) % points.size()]
		var over := (b - a) * 0.12
		var g := geo_at(a)
		g.color = Palette.IRON
		var line := [on(a - over, -0.02), on(a - over, 0.17), on(a.lerp(b, 0.25), 0.27), on(a.lerp(b, 0.75), 0.27), on(b + over, 0.17), on(b + over, -0.02)]
		var radii := []
		for k in line.size(): radii.append(Vector2(0.017, 0.017))
		g.loft(line, radii, Vector3(b.x - a.x, 0, b.y - a.y).cross(Vector3.UP).normalized(), 3, false)

## Iron fence between two points: rails, pickets with small tips, a stouter post every 2.4.
func _fence(a: Vector2, b: Vector2) -> void:
	var bays := maxi(1, roundi(a.distance_to(b) / 2.4))
	for i in bays:
		var p := a.lerp(b, float(i) / bays)
		var q := a.lerp(b, float(i + 1) / bays)
		var g := geo_at((p + q) * 0.5)
		g.color = Palette.IRON
		for h in [0.18, 0.98]: _rod(g, on(p, h), on(q, h), 0.028, 4)
		for k in 7:
			var at := p.lerp(q, (k + 0.5) / 7.0)
			g.loft([on(at, 0.1), on(at, 1.08), on(at, 1.24)], [Vector2(0.016, 0.016), Vector2(0.02, 0.02), Vector2(0.002, 0.002)], Vector3.RIGHT, 3, false)
		if i > 0:
			g.lathe(on(p), [Vector2(0.06, -0.05), Vector2(0.055, 1.14), Vector2(0.09, 1.2), Vector2(0.06, 1.3), Vector2(0.0, 1.36)], 6)
		var box := BoxShape3D.new()
		box.size = Vector3(p.distance_to(q), 1.5, 0.12)
		_solid(box, on((p + q) * 0.5, 0.7), -(b - a).angle())

## A granite gate post with a cap and a ball; `tall` ones flank the main gates.
func _gate_post(p: Vector2, tall: bool) -> void:
	assert(not _on_walk(p), "boston_garden: a gate post on a walk at %s" % p)
	var g := geo_at(p)
	var h := 2.5 if tall else 1.6
	var r := 0.4 if tall else 0.28
	var o := on(p)
	for part in [[r * 1.25, -0.05, 0.32, C_GRANITE_DARK], [r, 0.3, h, C_GRANITE], [r * 1.28, h - 0.02, h + 0.2, C_EDGE]]:
		g.color = part[3]
		Plaza._bevel_box(g, o + Vector3.UP * (part[1] + part[2]) * 0.5, Vector3(part[0], (part[2] - part[1]) * 0.5, part[0]), 0.055)
		var c := []
		for q in [[1, 1], [-1, 1], [-1, -1], [1, -1]]: c.append(o + Vector3(q[0] * part[0], part[1], q[1] * part[0]))
		g.quad(c[0], c[1], c[2], c[3], Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN)
	g.color = C_GRANITE
	g.lathe(o + Vector3.UP * (h + 0.18), [Vector2(r * 0.55, 0.0), Vector2(r * 0.4, 0.08), Vector2(r * 0.72, r * 0.6), Vector2(r * 0.62, r * 1.15), Vector2(0.0, r * 1.5)], 10)
	var box := BoxShape3D.new()
	box.size = Vector3(r * 2.4, h, r * 2.4)
	_solid(box, o + Vector3.UP * h * 0.5)
	taken.append([p, 0.6])

func _gates() -> void:
	# Arlington Street side: the whole west edge between the farm and the corner.
	for part in [[112.4, 135.8], [142.2, 163.2], [168.6, 188.6]]: _fence(Vector2(94.1, part[0]), Vector2(94.1, part[1]))
	for z in [135.8, 142.2]: _gate_post(Vector2(94.1, z), true)
	for z in [163.2, 168.6, 112.4, 188.6]: _gate_post(Vector2(94.1, z), false)
	# The other gates: two posts with a short length of fence on each side.
	for gate in [[10.0, 190.9, true], [0.0, 74.1, true], [-45.0, 74.1, true], [-79.0, 190.9, true], [-103.0, 139.0, false]]:
		for side in [1.0, -1.0]:
			var along := Vector2(side, 0) if gate[2] else Vector2(0, side)
			var at := Vector2(gate[0], gate[1])
			var near := 2.4 if gate[2] else 3.1
			_gate_post(at + along * near, not gate[2])
			_fence(at + along * near, at + along * (near + 4.8))
			_gate_post(at + along * (near + 4.8), false)

# ------------------------------------------------------------------------------- fountains

## Low granite basin (4.6 across, it was 9), a small shell bowl on a baluster and a bronze swan or fish:
## one mesh for stone and bronze, one for the water, one for the thin jets. Own designs, no copies.
func _fountains() -> void:
	var number := 0
	for fountain in garden.get_children():
		if not String(fountain.name).begins_with("Monument fountain"): continue
		var water_look: Material = (fountain.get_node("Fountain water").get_child(0) as MeshInstance3D).material_override
		var jets: Material = (fountain.get_node("Falling water curtain") as MeshInstance3D).material_override
		for child in fountain.get_children(): Plaza.remove(child)
		var at: Vector2 = FOUNTAINS[0] if fountain.position.z < 139 else FOUNTAINS[1]
		fountain.position = Vector3(at.x, _level(at), at.y)
		var g := Geo.new()
		for part in [
			[[Vector2(3.05, -0.25), Vector2(3.05, 0.09), Vector2(2.95, 0.115), Vector2(2.3, 0.115)], C_BAND, 40, false],                  # sett ring
			[[Vector2(2.36, 0.1), Vector2(2.34, 0.2), Vector2(2.2, 0.28), Vector2(2.2, 0.42), Vector2(2.28, 0.47), Vector2(2.27, 0.54),
				Vector2(2.17, 0.58), Vector2(1.92, 0.58), Vector2(1.84, 0.53), Vector2(1.82, 0.38)], C_GRANITE, 40, true],               # basin with a rounded coping
			[[Vector2(0.44, 0.3), Vector2(0.44, 0.46), Vector2(0.32, 0.54), Vector2(0.17, 0.62), Vector2(0.2, 0.78), Vector2(0.15, 0.95), Vector2(0.13, 1.02),
				Vector2(0.3, 1.09), Vector2(0.62, 1.2), Vector2(0.7, 1.28), Vector2(0.68, 1.33), Vector2(0.6, 1.31), Vector2(0.24, 1.24), Vector2(0.22, 1.42), Vector2(0.0, 1.46)], C_EDGE, 20, true]]:
			g.color = part[1]
			g.lathe(Vector3.ZERO, part[0], part[2], part[3])
		g.color = C_BRONZE
		if number == 0: _bronze_swan(g, Vector3(0, 1.45, 0))
		else: _bronze_fish(g, Vector3(0, 1.45, 0))
		var stone := Plaza.add_mesh(fountain, "Rounded granite rim", g, Plaza.material(Color.WHITE, 0.9), false)
		var pools := Geo.new()
		for pool in [[1.86, 0.42], [0.62, 1.295]]:
			var up: Vector3 = Vector3.UP * pool[1]
			for i in 28:
				pools.flat(up, up + Vector3(cos(TAU * i / 28), 0, sin(TAU * i / 28)) * pool[0], up + Vector3(cos(TAU * (i + 1) / 28), 0, sin(TAU * (i + 1) / 28)) * pool[0], Vector3.UP)
		var water := Node3D.new()
		water.name = "Fountain water"
		fountain.add_child(water)
		Plaza.add_mesh(water, "Fountain pools", pools, water_look, false)
		var streams := Geo.new()
		for i in 10:
			var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 10.0)
			var line := []
			var wide := []
			for k in 6:
				var s := k / 5.0
				line.append(out * (0.66 + 0.55 * pow(s, 0.75)) + Vector3.UP * (1.33 + 0.12 * s - 1.03 * s * s))
				wide.append(Vector2(0.026, 0.02))
			streams.loft(line, wide, Vector3.UP, 5, false)
		Plaza.add_mesh(fountain, "Falling water curtain", streams, jets, false)
		for part in [["Basin floor", 1.85, 0.3, 0.15], ["Fountain foot", 0.44, 0.5, 0.25], ["Fountain baluster", 0.25, 0.7, 0.75], ["Fountain bowl", 0.7, 0.25, 1.22]]:
			var body := StaticBody3D.new()
			body.name = part[0]
			body.position.y = part[3]
			var shape := CollisionShape3D.new()
			var cylinder := CylinderShape3D.new()
			cylinder.radius = part[1]
			cylinder.height = part[2]
			shape.shape = cylinder
			body.add_child(shape)
			fountain.add_child(body)
		var wall := StaticBody3D.new()
		wall.name = "Granite rim solid"
		stone.add_child(wall)
		for i in 16:
			var shape := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(0.44, 0.62, 0.92)
			shape.shape = box
			shape.transform = Transform3D(Basis(Vector3.UP, TAU * i / 16.0), Vector3(2.08, 0.27, 0).rotated(Vector3.UP, TAU * i / 16.0))
			wall.add_child(shape)
		taken.append([at, 3.2])
		number += 1
	assert(number == 2, "boston_garden: two fountains expected")

func _level(at: Vector2) -> float:
	var top := 0.0
	for p in circle(at, 2.6, 16): top = maxf(top, ground(p))
	return top - 0.03

## A swan with half-lifted wings. Origin on its stone.
static func _bronze_swan(g: Geo, o: Vector3) -> void:
	g.ellipsoid(o + Vector3(0, 0.16, 0), Vector3(0.3, 0.15, 0.17), Basis(Vector3.BACK, 0.12), 12, 7)
	g.loft([o + Vector3(-0.2, 0.2, 0), o + Vector3(-0.36, 0.3, 0)], [Vector2(0.09, 0.05), Vector2(0.02, 0.012)], Vector3.UP, 7)
	g.loft([o + Vector3(0.2, 0.2, 0), o + Vector3(0.32, 0.34, 0), o + Vector3(0.28, 0.5, 0), o + Vector3(0.24, 0.62, 0), o + Vector3(0.3, 0.72, 0), o + Vector3(0.38, 0.7, 0)],
		[Vector2(0.09, 0.09), Vector2(0.06, 0.06), Vector2(0.045, 0.045), Vector2(0.042, 0.042), Vector2(0.048, 0.048), Vector2(0.05, 0.045)], Vector3.BACK, 8)
	g.loft([o + Vector3(0.4, 0.69, 0), o + Vector3(0.5, 0.65, 0)], [Vector2(0.03, 0.022), Vector2(0.008, 0.006)], Vector3.UP, 6)
	for s in [1.0, -1.0]:
		g.loft([o + Vector3(0.12, 0.24, 0.14 * s), o + Vector3(-0.05, 0.38, 0.22 * s), o + Vector3(-0.3, 0.46, 0.2 * s)],
			[Vector2(0.05, 0.1), Vector2(0.035, 0.13), Vector2(0.01, 0.03)], Vector3.UP, 8)

## A leaping fish, tail up. Origin on its stone.
static func _bronze_fish(g: Geo, o: Vector3) -> void:
	g.loft([o + Vector3(0.24, 0.08, 0), o + Vector3(0.14, 0.12, 0), o + Vector3(0.0, 0.24, 0), o + Vector3(-0.06, 0.42, 0), o + Vector3(0.0, 0.6, 0), o + Vector3(0.08, 0.7, 0)],
		[Vector2(0.05, 0.05), Vector2(0.1, 0.11), Vector2(0.12, 0.15), Vector2(0.09, 0.11), Vector2(0.045, 0.055), Vector2(0.025, 0.03)], Vector3.BACK, 10)
	for s in [1.0, -1.0]:
		g.loft([o + Vector3(0.07, 0.68, 0), o + Vector3(0.16, 0.82, 0.12 * s), o + Vector3(0.18, 0.9, 0.2 * s)], [Vector2(0.03, 0.03), Vector2(0.03, 0.07), Vector2(0.008, 0.015)], Vector3.RIGHT, 6)
		g.loft([o + Vector3(0.02, 0.2, 0.1 * s), o + Vector3(-0.02, 0.14, 0.24 * s)], [Vector2(0.05, 0.02), Vector2(0.03, 0.008)], Vector3.UP, 6)
		g.ellipsoid(o + Vector3(0.19, 0.15, 0.085 * s), Vector3(0.022, 0.022, 0.016), Basis(), 6, 4)
	g.loft([o + Vector3(-0.1, 0.24, 0), o + Vector3(-0.2, 0.36, 0), o + Vector3(-0.14, 0.52, 0)], [Vector2(0.02, 0.03), Vector2(0.014, 0.05), Vector2(0.01, 0.01)], Vector3.BACK, 6)

# ------------------------------------------------------------------------------- moving what is there

const REMOVED := ["Monument border bed", "Entrance tapered flower bed", "Garden chain post", "Garden chain post cap", "Garden chain",
	"Tulip bed curb", "Tulip bed soil", "Lens bed tulips leaves", "Lens bed tulips blooms", "Border tulips leaves", "Border tulips blooms",
	"Statue garden lantern", "Statue garden globe"]

func _clear() -> int:
	var number := RegEx.create_from_string("\\d+$")
	var old := []
	var walk_names: Array = garden.get_meta("walking_path_names")
	for node in garden.get_children():
		var title := number.sub(str(node.name), "")
		if title in REMOVED or title.trim_suffix(" edging") in walk_names: old.append(node)
		# The four promenade lamps never got a name: a post and its globe beside the axis.
		elif str(node.name).begins_with("@") and node is Node3D and absf(absf(node.position.z - 139.0) - 3.0) < 0.05 and node.position.x > 20: old.append(node)
	for node in old: Plaza.remove(node)
	Plaza.remove(town.get_node("Statue plaza"))
	return old.size() + 1

func _is_tree(node: Node) -> bool:
	return ["Garden specimen", "Garden grove", "Weeping"].any(func(t): return str(node.name).begins_with(t))

func _trees() -> void:
	var platforms := town.get_node("Tree crown platforms")
	for title in TREE_MOVES:
		var tree: Node3D = garden.get_node(title)
		var to := Vector2(TREE_MOVES[title][0], TREE_MOVES[title][1])
		var shift := on(to, -0.03) - tree.position
		tree.position += shift
		if platforms.has_node(title + " crown"): (platforms.get_node(title + " crown") as Node3D).position += shift
	var count := 13
	for spec: Array in NEW_TREES:
		count += 1
		var tree: Node3D = load("res://scenes/props/nature/species/%s.tscn" % spec[0]).instantiate()
		tree.name = "Garden specimen tree%d" % count
		tree.set("profile", spec[4])
		tree.set("draw_range", 95.0)      # the whole tree at once, and same parts share a draw
		tree.scale = Vector3.ONE * spec[3]
		tree.rotation.y = spec[5]
		tree.position = on(Vector2(spec[1], spec[2]), -0.03)
		garden.add_child(tree)
	for i in NEW_WILLOWS.size():
		var tree: Node3D = load("res://scenes/props/nature/species/weeping_willow.tscn").instantiate()
		tree.name = "Weeping willow%d" % (i + 4)
		tree.position = on(Vector2(NEW_WILLOWS[i][0], NEW_WILLOWS[i][1]), -0.03)
		garden.add_child(tree)
	var lagoon: PackedVector2Array = garden.get_meta("lagoon_polygon")
	for node in garden.get_children():
		if not _is_tree(node): continue
		var p := Vector2(node.position.x, node.position.z)
		assert(not _on_walk(p) or p.distance_to(Vector2(-16, 161)) < 1, "boston_garden: %s stands on a walk" % node.name)
		if str(node.name).begins_with("Weeping"):
			# The mesh leans towards its +X: turn that to the nearest water.
			assert(not Geometry2D.is_point_in_polygon(p, lagoon), "boston_garden: %s stands in the water" % node.name)
			var near := Vector2.INF
			for i in lagoon.size():
				var q := Geometry2D.get_closest_point_to_segment(p, lagoon[i], lagoon[(i + 1) % lagoon.size()])
				if p.distance_to(q) < p.distance_to(near): near = q
			node.rotation = Vector3(0, -(near - p).angle(), 0)
			node.scale = Vector3.ONE * WILLOW_SCALE.get(str(node.name), 1.0)
		taken.append([p, 1.0])

func _yews() -> void:
	var spots: Array = []
	for y in YEWS_AXIS:
		for side in [1.0, -1.0]: spots.append(Vector2(y[0], 139 + y[1] * side))
	for y in YEWS_CROSS: spots.append(Vector2(y[0], y[1]))
	var yews := garden.get_children().filter(func(n): return str(n.name).begins_with("Promenade topiary"))
	assert(yews.size() == spots.size(), "boston_garden: %d yews for %d places" % [yews.size(), spots.size()])
	for i in yews.size():
		assert(not _on_walk(spots[i]), "boston_garden: a yew on a walk at %s" % spots[i])
		yews[i].position = on(spots[i], -0.02)
		yews[i].scale = Vector3.ONE * YEW_SCALE
		taken.append([spots[i], 1.0])

## The five garden benches keep their nodes, the others are copies; all get the park's wooden slats on
## iron feet. In a bench's own frame the back is at +Z, so the sitter looks along -Z.
func _benches() -> void:
	var kit = preload("res://scripts/world/soft_kit.gd").new()
	var parts := []      # [seat, back, leg, leg] of each old bench; bench 2 is long gone
	for n in [1, 3, 4, 5, 6]:
		var set_of := []
		for part in [["seat", n], ["back", n], ["leg", n * 2 - 1], ["leg", n * 2]]:
			set_of.append(garden.get_node("Garden bench " + part[0] + ("" if part[1] == 1 else str(part[1]))))
		parts.append(set_of)
	for i in range(parts.size(), BENCHES.size()):
		var set_of := []
		for k in 4:
			var copy: Node3D = parts[0][k].duplicate()
			copy.name = "Garden bench %s%d" % [["seat", "back", "leg", "leg"][k], [i + 2, i + 2, i * 2 + 3, i * 2 + 4][k]]
			garden.add_child(copy)
			set_of.append(copy)
		parts.append(set_of)
	for i in BENCHES.size():
		var at := Vector2(BENCHES[i][0], BENCHES[i][1])
		assert(not _on_walk(at), "boston_garden: a bench on a walk at %s" % at)
		var look := (Vector2(BENCHES[i][2], BENCHES[i][3]) - at).normalized()
		var turn := Basis(Vector3.UP, atan2(-look.x, -look.y))
		var foot := on(at)
		for k in 4:
			foot.y = maxf(foot.y, ground(at + Vector2(0.8, 0).rotated(PI * 0.5 * k)))
		for k in 4:
			var node: Node3D = parts[i][k]
			node.transform = Transform3D(turn, foot + turn * [Vector3(0, 0.555, 0), Vector3(0, 0.955, 0.3), Vector3(-0.8, 0.25, 0), Vector3(0.8, 0.25, 0)][k])
			for body in node.find_children("*", "StaticBody3D", false, false): body.set_meta("vocabulary_root_path", body.get_path_to(parts[i][0]))
		kit.dress_bench(parts[i][0], parts[i][1], [parts[i][2], parts[i][3]])
		taken.append([at, 1.4])

# ------------------------------------------------------------------------------- saving

func _finish(faces: PackedVector3Array) -> void:
	var look := Plaza.material(Color.WHITE, 0.9)
	for key in cells:
		var view := Plaza.add_mesh(garden, "Garden walks %d %d" % [key.x, key.y], cells[key], look, false)
		view.set_meta("range_trimmed", true)      # else render_culling.gd hides so large a mesh beyond 40 m
	# The bridge's globes and these share one material, so they also share one glow at night.
	var bridge_globe: Node = garden.get_node("Bridge globe lamp")
	if not bridge_globe is MeshInstance3D: bridge_globe = bridge_globe.find_children("*", "MeshInstance3D", true, false)[0]
	var glass: Material = (bridge_globe as MeshInstance3D).material_override
	assert(glass != null, "boston_garden: the bridge globe has no material")
	for zone in globes:
		Plaza.add_mesh(garden, "Garden lamp globes " + zone, globes[zone], glass, false).add_to_group("night_lights", true)
	var walk_body := StaticBody3D.new()
	walk_body.name = "Garden walks solid"
	garden.add_child(walk_body)
	var shape := CollisionShape3D.new()
	var mesh_shape := ConcavePolygonShape3D.new()
	mesh_shape.set_faces(faces)
	shape.shape = mesh_shape
	walk_body.add_child(shape)
	var iron := StaticBody3D.new()
	iron.name = "Garden iron solid"
	garden.add_child(iron)
	for solid in solids:
		var piece := CollisionShape3D.new()
		piece.shape = solid[0]
		piece.transform = solid[1]
		iron.add_child(piece)
	# The walks for the checks and the small map: centre lines, names and one map ribbon each.
	var lines := []
	for title in curves:
		var line := PackedVector3Array()
		for p in curves[title]: line.append(on(p, PAVING_LIFT))
		lines.append(line)
		var ribbon := MeshInstance3D.new()
		ribbon.name = title
		var dot := Geo.new()
		up_tri(dot, line[0], line[0] + Vector3(0.1, 0, 0), line[0] + Vector3(0, 0, 0.1))
		ribbon.mesh = dot.commit()
		ribbon.material_override = game.material_for(C_WALK)
		ribbon.visible = false
		ribbon.set_meta("map_kind", "ribbon")
		ribbon.set_meta("map_ribbon_points", line)
		ribbon.set_meta("map_ribbon_width", width_of(title))
		garden.add_child(ribbon)
	garden.set_meta("walking_paths", lines)
	garden.set_meta("walking_path_names", curves.keys())
	garden.set_meta("walk_outline", outer)
	garden.set_meta("walk_lawns", lawns)
