extends RefCounted
## A home that welcomes you (user, 22 Dec 2026), used once by the home step `welcome_home`
## (scripts/buildings/home.gd): outside, shutters and flower boxes at every window, closed
## shutters on the blank front wall, a tiled porch, a cobalt base band and a bougainvillea at the
## corner; inside, round sofa, armchairs and stools, a bookshelf, a rug and pictures.
## Coordinates are the site's (+Z the street side, town z = site z + 29).
##
## SHUTTER COLOUR: one line, `albedo_color` in materials/home/shutters.tres:
##   teal    Color(0.227, 0.561, 0.62, 1)    (now)
##   coral   Color(0.878, 0.38, 0.31, 1)
##   meadow  Color(0.322, 0.69, 0.275, 1)
## No bake needed: the shutters keep their
## own draw (meta keep_own_draw) and reads that file.
const Palette := preload("res://scripts/core/game_palette.gd")
const Finish := preload("res://scripts/buildings/room_finish.gd")
const Solids := preload("res://scripts/buildings/roof_solids.gd")
const SHUTTERS := "res://materials/home/shutters.tres"
const FACE := .09                       # wall centre line to wall face
const WINDOW_LOW := 1.73
const WINDOW_HIGH := 4.86
const LEAF_WIDTH := .8
## Every outside window (glass walls to the pool excepted): centre on the wall line, outward side.
const WINDOWS := [
	[Vector2(-11, 0), Vector2(-1, 0)], [Vector2(-11, 9.5), Vector2(-1, 0)], [Vector2(-11, 14), Vector2(-1, 0)], [Vector2(-11, -7.5), Vector2(-1, 0)],
	[Vector2(-6.75, -12), Vector2(0, -1)], [Vector2(-2.5, -9), Vector2(1, 0)], [Vector2(24, -3), Vector2(0, -1)],
	[Vector2(26, 2), Vector2(1, 0)], [Vector2(26, 10.75), Vector2(1, 0)], [Vector2(26, 18.5), Vector2(1, 0)], [Vector2(21, 23), Vector2(0, 1)],
]
## Closed shutters on walls without a window (all on the street side): centre, low and high edge.
const CLOSED := [
	[Vector2(-8.0, 17), 1.9, 4.6], [Vector2(-3.4, 17), 1.9, 4.6], [Vector2(4.6, 17), 1.9, 4.6],
	[Vector2(9.0, 23), 4.0, 6.1], [Vector2(13.0, 23), 4.0, 6.1],
]
## The base band's runs along the outside walls: from, to, outward side. Doors, the garage door
## and the glass walls stay clear.
const BASE_RUNS := [
	[Vector2(-11, -12), Vector2(-11, 17), Vector2(-1, 0)], [Vector2(-11, -12), Vector2(-2.5, -12), Vector2(0, -1)],
	[Vector2(-2.5, -12), Vector2(-2.5, -3), Vector2(1, 0)], [Vector2(16.2, -3), Vector2(26, -3), Vector2(0, -1)],
	[Vector2(26, -3), Vector2(26, 23), Vector2(1, 0)], [Vector2(15.2, 23), Vector2(26, 23), Vector2(0, 1)],
	[Vector2(6, 23), Vector2(6.8, 23), Vector2(0, 1)], [Vector2(6, 17), Vector2(6, 23), Vector2(-1, 0)],
	[Vector2(2.1, 17), Vector2(6, 17), Vector2(0, 1)], [Vector2(-11, 17), Vector2(-.1, 17), Vector2(0, 1)],
]
const OPEN_ENDS := [Vector2(2.1, 17), Vector2(-.1, 17), Vector2(15.2, 23), Vector2(6.8, 23), Vector2(16.2, -3)]
const PORCH := Rect2(-1.4, 17.09, 4.8, 2.2)   # x -1.4..3.4 over the door (x .14..1.86) and the entry path
const PORCH_WALL_Y := 4.55
const PORCH_EDGE_Y := 3.7
const GERANIUMS := ["f04f6a", "ff8f7a", "fff3ea"]
const BLOOMS := ["d6337c", "e0559a", "c22a6b"]

var town: Node3D
var game
var home: Node3D
var kit = preload("res://scripts/world/soft_kit.gd").new()
var holder: Node3D
var random := RandomNumberGenerator.new()

func build(town_root: Node3D, main) -> void:
	town = town_root
	game = main
	home = town.get_node("RelocatedSites/Home")
	random.seed = 2212
	holder = Node3D.new()
	holder.name = "Welcome front"
	home.add_child(holder)
	windows()
	base_band()
	porch()
	bougainvillea()
	front_door()
	seats()
	rooms()
	lighter_leaves()
	print("home_welcome: outside meshes %d" % holder.find_children("*", "MeshInstance3D", true, false).size())

func hex(colour: Color) -> String:
	return colour.to_html(false)

func add(title: String, mesh: Mesh, at := Vector3.ZERO, yaw := 0.0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = mesh
	holder.add_child(node, true)
	node.position = at
	node.rotation.y = yaw
	var tris := 0
	for s in mesh.get_surface_count():
		tris += (mesh as ArrayMesh).surface_get_array_index_len(s) / 3
	print("home_welcome: %s %d triangles" % [title, tris])
	return node

func solid(title: String, low: Vector3, size: Vector3) -> void:
	Solids.add_box(holder, title, holder.global_transform * AABB(low, size))

# ------------------------------------------------------------------------------- outside

## All shutters are one mesh (one draw); the flower boxes and frames are a mesh for each side, which
## the bake merges into the shell.
func windows() -> void:
	var sides := {}
	for entry in WINDOWS:
		sides.get_or_add(entry[1], []).append([entry[0], WINDOW_LOW, WINDOW_HIGH, false])
	for entry in CLOSED:
		sides.get_or_add(Vector2(0, 1), []).append([entry[0], entry[1], entry[2], true])
	kit.begin()
	for out: Vector2 in sides:
		var yaw := atan2(out.x, out.y)
		var turn := Basis(Vector3.UP, yaw)
		for w in sides[out]:
			for side in [-1.0, 1.0]:
				var off: float = side * (LEAF_WIDTH * .5 + .01 if w[3] else 1.1 + .04 + LEAF_WIDTH * .5)
				shutter(_on_wall(w[0], out, turn, off, (w[1] + w[2]) * .5, .05), Vector2(LEAF_WIDTH, w[2] - w[1]), yaw)
	var leaves := add("Shutters", kit.finish("Home shutters"))
	leaves.material_override = load(SHUTTERS)
	leaves.set_meta("keep_own_draw", true)
	for out: Vector2 in sides:
		var yaw := atan2(out.x, out.y)
		var turn := Basis(Vector3.UP, yaw)
		kit.begin()
		for w in sides[out]:
			var length := 1.9 if w[3] else 2.3
			if w[3]:
				kit.bx(_on_wall(w[0], out, turn, 0, w[2] + .07, .05), Vector3(1.9, .14, .12), hex(Palette.TRIM), kit.MATTE, Vector3(0, yaw, 0))
			var middle := _on_wall(w[0], out, turn, 0, w[1] - (.12 if w[3] else .33), .24)
			flower_box(middle, length, yaw, turn)
			var size := (turn * Vector3(length, .6, .4)).abs()
			solid("Flower box", middle - size * .5, size)
		add("Flower boxes", kit.finish("Home flower boxes"))

## A point `along` the wall from `line` (its centre line), `y` up and `reach` out of its face.
func _on_wall(line: Vector2, out: Vector2, turn: Basis, along: float, y: float, reach: float) -> Vector3:
	return Vector3(line.x, y, line.y) + turn * Vector3(along, 0, 0) + Vector3(out.x, 0, out.y) * (FACE + reach)

## A louvred leaf: a board and slats that stand out from it.
func shutter(at: Vector3, size: Vector2, yaw: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	var r := Vector3(0, yaw, 0)
	var white := hex(Color.WHITE)
	kit.bx(at, Vector3(size.x, size.y, .06), white, kit.MATTE, r)
	var slats := 3
	for k in slats:
		var y := -size.y * .5 + size.y * (k + .5) / slats
		kit.bx(at + turn * Vector3(0, y, .045), Vector3(size.x - .16, size.y / slats * .62, .05), white, kit.MATTE, r)

## A clay box of geraniums, `length` long, its middle at `at`.
func flower_box(at: Vector3, length: float, yaw: float, turn: Basis) -> void:
	kit.bx(at, Vector3(length, .34, .38), hex(Palette.TERRACOTTA_LIGHT), kit.MATTE, Vector3(0, yaw, 0))
	var n := int(length / .58)
	for k in n:
		var x := -length * .5 + length * (k + .5) / n
		blob(at + turn * Vector3(x, .24, .02), Vector3(.72, .36, .44), hex(Palette.LEAF_DARK))
		for j in 2:
			blob(at + turn * Vector3(x + random.randf_range(-.24, .24), .38 + random.randf_range(-.05, .06), random.randf_range(-.04, .2)), Vector3.ONE * random.randf_range(.26, .34), GERANIUMS[(k + j) % 3], true)

## A round leaf or flower tuft with smooth normals: 20 triangles, or 8 for a small flower.
func blob(c: Vector3, s: Vector3, tint: String, small := false) -> void:
	const T := 1.618034
	var corners := [Vector3(-1, T, 0), Vector3(1, T, 0), Vector3(-1, -T, 0), Vector3(1, -T, 0), Vector3(0, -1, T), Vector3(0, 1, T), Vector3(0, -1, -T), Vector3(0, 1, -T), Vector3(T, 0, -1), Vector3(T, 0, 1), Vector3(-T, 0, -1), Vector3(-T, 0, 1)]
	var faces := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	if small:
		corners = [Vector3(1, .3, 0), Vector3(-1, .3, 0), Vector3(0, 1, 0), Vector3(0, -1, 0), Vector3(0, .3, 1), Vector3(0, .3, -1)]
		faces = [[2, 4, 0], [2, 1, 4], [2, 5, 1], [2, 0, 5], [3, 0, 4], [3, 4, 1], [3, 1, 5], [3, 5, 0]]
	var points := PackedVector3Array()
	for p: Vector3 in corners:
		points.append(p.normalized())
	var verts := PackedVector3Array()
	for p in points:
		verts.append(p * s * .5)
	var ids := PackedInt32Array()
	for f in faces:
		kit._face(ids, verts, f[0], f[1], f[2], points[f[0]] + points[f[1]] + points[f[2]])
	kit._emit(c, Vector3(0, random.randf() * TAU, 0), verts, points, ids, tint, kit.MATTE)

func base_band() -> void:
	kit.begin()
	for run in BASE_RUNS:
		var a: Vector2 = run[0]
		var b: Vector2 = run[1]
		var out: Vector2 = run[2]
		var way := (b - a).normalized()
		# Runs meet at the outer corners: a corner end is longer by the wall face and the band.
		if not a in OPEN_ENDS: a -= way * .16
		if not b in OPEN_ENDS: b += way * .16
		var middle := (a + b) * .5 + out * (FACE + .04)
		var along := (b - a).abs()
		kit.bx(Vector3(middle.x, .22, middle.y), Vector3(maxf(along.x, .08), .56, maxf(along.y, .08)), hex(Palette.COBALT))
	add("Base band", kit.finish("Home base band"))

## The tall flat canopy on thin posts (Map facades/HOME) makes way for a lower tiled porch.
func porch() -> void:
	var facade := town.get_node("Map facades/HOME")
	for old in facade.get_children():
		facade.remove_child(old)
		old.free()
	var low := PORCH.position
	var middle := low.x + PORCH.size.x * .5
	var drop := PORCH_WALL_Y - PORCH_EDGE_Y
	var slope := Vector2(PORCH.size.y, drop).length()
	var tilt := atan2(drop, PORCH.size.y)
	var centre := Vector3(middle, (PORCH_WALL_Y + PORCH_EDGE_Y) * .5, low.y + PORCH.size.y * .5)
	kit.begin()
	kit.bx(centre, Vector3(PORCH.size.x, .12, slope), hex(Palette.TERRACOTTA), kit.MATTE, Vector3(tilt, 0, 0))
	var rows := 12
	for k in rows:
		var x := low.x + PORCH.size.x * (k + .5) / rows
		kit.cyl(centre + Vector3(x - middle, .07, 0), Vector3(.24, slope + .06, .2), hex(Palette.TERRACOTTA_LIGHT), kit.MATTE, Vector3(PI / 2 + tilt, 0, 0), 6)
	for x in [low.x + .25, low.x + PORCH.size.x - .25]:
		var post := Vector3(x, 0, low.y + PORCH.size.y - .3)
		kit.soft_box(post + Vector3(0, 1.8, 0), Vector3(.26, 3.6, .26), hex(Palette.TRIM), kit.MATTE, Vector3.ZERO, .5)
		kit.soft_box(post + Vector3(0, .25, 0), Vector3(.36, .5, .36), hex(Palette.COBALT), kit.MATTE, Vector3.ZERO, .4)
		kit.bx(Vector3(x, PORCH_EDGE_Y - .12, low.y + PORCH.size.y * .5), Vector3(.16, .2, PORCH.size.y), hex(Palette.TRIM))
		solid("Porch post", post - Vector3(.15, 0, .15), Vector3(.3, 3.6, .3))
	kit.bx(Vector3(middle, PORCH_EDGE_Y - .12, low.y + PORCH.size.y - .3), Vector3(PORCH.size.x - .1, .24, .2), hex(Palette.TRIM))
	# Two pots of geraniums and two lanterns beside the door, inside the posts.
	for side in [-1.0, 1.0]:
		var pot := Vector3(1.0 + side * 1.62, .08, low.y + .4)
		kit.cyl(pot + Vector3(0, .28, 0), Vector3(.62, .56, .62), hex(Palette.TERRACOTTA), kit.MATTE, Vector3(PI, 0, 0), 10, .72)
		blob(pot + Vector3(0, .72, 0), Vector3(.8, .62, .8), hex(Palette.LEAF_DARK))
		for j in 7:
			var a := j * TAU / 7.0
			blob(pot + Vector3(cos(a) * .3, .86 + .1 * (j % 2), sin(a) * .3), Vector3.ONE * .26, GERANIUMS[j % 3], true)
		solid("Porch pot", pot - Vector3(.3, 0, .3), Vector3(.6, .9, .6))
		var lamp := Vector3(1.0 + side * 1.35, 2.35, low.y + .16)
		kit.bx(lamp + Vector3(0, .24, -.04), Vector3(.1, .08, .24), hex(Palette.IRON))
		kit.cyl(lamp + Vector3(0, .17, 0), Vector3(.3, .1, .3), hex(Palette.IRON), kit.MATTE, Vector3.ZERO, 6, .4)
		kit.cyl(lamp, Vector3(.22, .28, .22), "ffe9a8", kit.MATTE, Vector3.ZERO, 6)
		kit.cyl(lamp - Vector3(0, .16, 0), Vector3(.24, .05, .24), hex(Palette.IRON), kit.MATTE, Vector3.ZERO, 6)
	# A striped mat before the door.
	kit.bx(Vector3(1.0, .095, low.y + .75), Vector3(1.6, .03, .9), hex(Palette.TERRACOTTA_LIGHT))
	for k in 3:
		kit.bx(Vector3(1.0, .113, low.y + .5 + k * .25), Vector3(1.4, .008, .08), hex(Palette.WHITEWASH))
	add("Porch", kit.finish("Home porch"))
	var roof := Solids.body_for(BoxMesh.new())
	roof.name = "Porch roof solid"
	(roof.get_child(0) as CollisionShape3D).shape.size = Vector3(PORCH.size.x, .3, slope)
	holder.add_child(roof, true)
	roof.position = centre
	roof.rotation.x = tilt

## Climbs the street corner from the ground to under the eave, fuller towards the top.
func bougainvillea() -> void:
	kit.begin()
	for k in 34:
		var v := (k + .5) / 34.0
		var spread := .2 + .75 * v * v
		var leaf := k % 4 == 0 or v < .15
		blob(Vector3(-10.2 + v * .35 + (spread if k % 2 == 0 else -spread * .6) * random.randf_range(.4, 1.0), .35 + v * 5.6, 17.0 + FACE + random.randf_range(.1, .2)), Vector3(.8, .66, .46) * random.randf_range(.85, 1.1) * (.65 + .5 * v), hex(Palette.LEAF_DARK) if leaf else BLOOMS[k % 3])
	add("Bougainvillea", kit.finish("Home bougainvillea"))

func front_door() -> void:
	var door := home.get_node("Front door frame")
	door.set("leaf_color", Palette.COBALT)
	door.set("frame_color", Palette.WHITEWASH)

# ------------------------------------------------------------------------------- inside

## Sofa, armchairs and island stools: every plain box becomes a cushion of the same size in the
## same place, so words, clicks, colliders and seats stay as they were.
func seats() -> void:
	var made := {}
	var count := 0
	for child in home.get_children():
		var title := String(child.name)
		var chair := child.get_node_or_null("Armchair upholstery") != null
		var stool: bool = str(child.get_meta("word_key", "")) == "chair" and is_equal_approx(child.position.y, .72) and absf(child.position.x - 10.35) < .1
		if title != "Linen sofa" and not chair and not stool:
			continue
		for view: MeshInstance3D in child.find_children("*", "MeshInstance3D", true, false):
			if not view.mesh is BoxMesh:
				continue
			var size: Vector3 = (view.mesh as BoxMesh).size
			var thin: float = size[size.min_axis_index()]
			if thin < .05:
				view.visible = false   # the flat seam on a throw pillow
				continue
			var tint := (view.get_active_material(0) as BaseMaterial3D).albedo_color
			if view.get_parent().name == "ThrowPillow2":
				tint = Palette.CORAL
			var key := [size, tint]
			if not made.has(key):
				kit.begin()
				if thin > .2:
					kit.puff_box(Vector3.ZERO, size, hex(tint), kit.MATTE, Vector3.ZERO, .75 if size.x < 2.0 else .6)
				else:
					kit.soft_box(Vector3.ZERO, size, hex(tint), kit.MATTE, Vector3.ZERO, .75)
				made[key] = kit.finish("Soft seat")
			view.mesh = made[key]
			view.material_override = null
			for s in view.get_surface_override_material_count():
				view.set_surface_override_material(s, null)
			count += 1
	assert(count >= 20, "home_welcome seats: %d parts" % count)
	print("home_welcome: %d seat parts softened, %d meshes" % [count, made.size()])

func rooms() -> void:
	var finish = Finish.new(town, game, home, "Welcome rooms")
	var at := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z + 29.0)
	finish.carpet("Living room rug", at.call(-.2, .035, 4.6), Vector2(4.6, 5.4), Color("f3e3c6"), Palette.COBALT)
	finish.picture("beach", at.call(-4.905, 2.35, 12.15), Vector2(1, 0), Vector2(2.0, 1.4))
	finish.picture("boat", at.call(4.0, 2.4, 16.905), Vector2(0, -1), Vector2(1.7, 1.25))
	finish.picture("fruit", at.call(13.2, 2.6, 13.905), Vector2(0, -1), Vector2(1.5, 1.1))
	finish.picture("peaks", at.call(-5.095, 2.5, 12.3), Vector2(-1, 0), Vector2(1.5, 1.1))
	finish.flat("Bookshelf", _bookshelf(), at.call(8.6, .03, 13.9), PI, Vector3(2.6, 2.1, .5))
	# Seen only from inside: not drawn from the street (world metres).
	var ranged := 0
	for view: MeshInstance3D in home.get_node("Welcome rooms").find_children("*", "MeshInstance3D", true, false):
		view.visibility_range_end = 26.0
		ranged += 1
	print("home_welcome: ", finish.report(), ", ", ranged, " drawn near only")

## A low open bookshelf (2.6 wide, 2.1 high): round corners, books in soft colours, a plant and a shell.
func _bookshelf() -> ArrayMesh:
	kit.begin()
	var wood := hex(Palette.WOOD)
	kit.bx(Vector3(0, 1.05, .04), Vector3(2.5, 2.0, .04), hex(Palette.CREAM_DEEP))
	for y in [.12, .74, 1.36, 2.0]:
		kit.soft_box(Vector3(0, y, .26), Vector3(2.6, .1, .46), wood, kit.MATTE, Vector3.ZERO, .6)
	for x in [-1.25, 0.0, 1.25]:
		kit.soft_box(Vector3(x, 1.05, .26), Vector3(.1, 2.0, .46), wood, kit.MATTE, Vector3.ZERO, .6)
	var tints := [Palette.COBALT, Palette.CORAL, Palette.INK_SOFT, Palette.SUN, Palette.TERRACOTTA_LIGHT, Palette.MINT]
	for bay in 6:
		var y := .17 + .62 * (bay % 3)
		var x := -1.15 if bay < 3 else .1
		for k in 4 + bay % 3:
			var tall := .36 + .05 * ((k + bay) % 3)
			kit.bx(Vector3(x + .09 + k * .15, y + tall * .5, .28), Vector3(.13, tall, .3), hex((tints[(k + bay * 2) % tints.size()] as Color).lerp(Palette.CREAM, .15)))
	kit.cyl(Vector3(.8, 2.18, .26), Vector3(.3, .26, .3), hex(Palette.TERRACOTTA), kit.MATTE, Vector3(PI, 0, 0), 10, .75)
	for k in 4:
		blob(Vector3(.8 + .11 * cos(k * 1.7), 2.42 + .05 * k, .26 + .1 * sin(k * 1.7)), Vector3(.3, .3, .28), hex(Palette.LEAF_DARK))
	kit.ball(Vector3(-.7, 2.13, .28), Vector3(.3, .18, .24), "f9d9c6")
	return kit.finish("Home bookshelf")

## The house's plants are plain balls of 64 x 32 segments (4,224 triangles each; the game trims them
## to 20-32 at the start): 20 x 10 for all looks the same, lets them share their draws and helps pay
## for the new shutters and flowers.
func lighter_leaves() -> void:
	var made := {}
	var count := 0
	for view: MeshInstance3D in home.find_children("*", "MeshInstance3D", true, false):
		var ball := view.mesh as SphereMesh
		if ball == null or ball.radial_segments <= 20:
			continue
		if not made.has(ball):
			var light := ball.duplicate() as SphereMesh
			light.radial_segments = 20
			light.rings = light.radial_segments / 2
			made[ball] = light
		view.mesh = made[ball]
		count += 1
	print("home_welcome: %d plant and other balls, %d meshes lighter" % [count, made.size()])
