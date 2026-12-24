extends RefCounted
## Alta Cocina's kitchen redrawn (23 Dec 2026, user: "this kitchen needs a major upgrade
## aesthetically"; docs/evidence/chef-kitchen-20261223). One step of restaurants.gd calls build().
## Sea-glass cupboards with brass knobs and wooden worktops, a cobalt cooker under a plaster hood
## (the focal point, also seen from the dining room through the pass), a white pizza oven, a farm
## sink, a pantry, a plate dresser and a plain terracotta floor.
## - Every word object, its pick area and every old collider stay where they are: a word object only
##   gets another mesh of the same size. New standing pieces stop only the player (room_finish.gd).
## - The rest is a few merged meshes in vertex colours; the bake folds them into the lit room.
##   The new lamps are baked too (tools/light_bake.gd): no runtime lights.
## Positions are TOWN coordinates (+X west, +Z north). Room: x -51.75..-36, z 18.25..26,
## floor .08, ceiling 4.13; worktops at .98; the pass x -45.5..-39.5, y 1.15..2.45 at z 26.
const Finish := preload("res://scripts/buildings/room_finish.gd")
const Kit := preload("res://scripts/world/soft_kit.gd")
const Palette := preload("res://scripts/core/game_palette.gd")
const FLOOR := .08
const TOP := .98
const S := Kit.SATIN
const M := Kit.MATTE

var town: Node3D
var room: Node3D
var kit
var fin
var swapped := 0
## Wall frame the parts are drawn in: +x along the wall, +y up from the floor, +z into the room.
var frame := Transform3D.IDENTITY

var sea := hexm(Palette.accent("teal", 0).lerp(Palette.STONE, .28), Palette.INK_SOFT, .36)
var sea_light := hexm(Palette.accent("teal", 0).lerp(Palette.WALL_CREAM, .3), Palette.INK_SOFT, .2)
var cream := hexm(Palette.TRIM, Palette.WALL_CREAM, .25)
var white := hexm(Palette.WHITEWASH, Palette.WALL_CREAM, .1)
var worktop := hexm(Palette.WOOD, Palette.CREAM, .38)
var wood := hexm(Palette.WOOD, Palette.CREAM, .12)
var brass := hexm(Palette.WOOD, Palette.SUN, .5)
var copper := hexm(Palette.WOOD, Palette.CORAL, .45)
var iron := hexm(Palette.IRON, Palette.INK_SOFT, .15)
var cobalt := hexm(Palette.COBALT, Palette.INK_SOFT, .22)
var clay := hexm(Palette.TERRACOTTA_LIGHT, Palette.CREAM, .12)
var stone := hexm(Palette.STONE, Palette.TRIM, .3)

static func hexm(a: Color, b: Color, t: float) -> String:
	return a.lerp(b, t).to_html(false)

func build(the_town: Node3D, game) -> void:
	town = the_town
	room = town.get_node("Restaurants/Pizza")
	kit = Kit.new()
	_clear()
	fin = Finish.new(town, game, town.get_node("Restaurants"), "Chef kitchen")
	_floor()
	_walls()
	_south_run()
	_cooker()
	_hood()
	_sink()
	_fridge()
	_oven()
	_island()
	_pantry()
	_dresser()
	_pass()
	_ceiling()
	_food()
	_lamps()
	_drop_hidden()
	print("ALTA COCINA chef kitchen: %d word meshes redrawn; %s" % [swapped, fin.report()])

# --------------------------------------------------------------------------------- helpers

## Old furniture, wall tiles and floor that earlier bakes merged into the room, by their boxes.
func _clear() -> void:
	var zones: Array[AABB] = []
	for z in [
		[-46.4, 1.9, 18.2, -41.0, 4.4, 20.0],       # hood, duct, the window pane behind them
		[-45.6, .975, 18.2, -41.4, 1.25, 19.4],     # burners, pan
		[-48.7, .95, 18.2, -46.5, 2.4, 19.2],       # basin, tap, utensil rail
		[-39.3, .07, 18.2, -35.99, 4.4, 21.4],      # oven mouth, flue, peel
		[-46.4, .97, 22.0, -41.6, 4.4, 23.6],       # board, basil pot, pot rail, pot rack
		[-50.7, .8, 19.5, -50.2, 1.8, 19.8],        # fridge handle
		[-51.76, 1.2, 20.3, -51.1, 2.8, 25.2],      # shelves, jar lids, plates
		[-36.7, 1.5, 21.0, -35.99, 2.9, 25.95],     # jar shelf, picture
		[-49.9, 2.9, 20.9, -48.5, 4.4, 22.3],       # lamps
		[-40.1, 2.9, 20.9, -38.7, 4.4, 22.3],
		[-48.1, 2.6, 25.8, -46.9, 3.8, 26.001],     # clock
		[-45.4, 2.15, 25.5, -39.6, 2.46, 26.1],     # heat lamps
		[-51.76, .07, 25.7, -35.99, 1.3, 26.001],   # wall tiles on the four walls
		[-51.76, .07, 18.2, -35.99, 1.3, 18.45],
		[-51.76, .07, 18.2, -51.5, 1.3, 26.001],
		[-36.25, .07, 18.2, -35.99, 1.3, 26.001],
		[-51.76, .085, 18.2, -35.99, .12, 26.05],   # old floor and its dark joints
	]:
		zones.append(AABB(Vector3(z[0], z[1], z[2]), Vector3(z[3] - z[0], z[4] - z[1], z[5] - z[2])))
	var gone := 0
	for node: MeshInstance3D in room.get_parent().find_children("*", "MeshInstance3D", true, false):
		if node.mesh is ArrayMesh and node.get_meta("baked_merge", "") in ["shell", "area", "room"]:
			gone += _cut(node, zones)
	print("ALTA COCINA old kitchen triangles removed: ", gone)

## Drops the triangles of one merged mesh lying wholly in a zone, but never the room's own walls
## and ceiling (flat in one of its planes). A mesh with nothing left goes.
func _cut(node: MeshInstance3D, zones: Array[AABB]) -> int:
	var to_town: Transform3D = town.global_transform.affine_inverse() * node.global_transform
	var box := to_town * node.get_aabb()
	if not zones.any(func(z): return z.intersects(box)):
		return 0
	var old := node.mesh as ArrayMesh
	var fresh := ArrayMesh.new()
	fresh.resource_name = old.resource_name
	var gone := 0
	for s in old.get_surface_count():
		var arrays := old.surface_get_arrays(s)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var kept := PackedInt32Array()
		for t in range(0, ids.size(), 3):
			var p := [to_town * points[ids[t]], to_town * points[ids[t + 1]], to_town * points[ids[t + 2]]]
			var shell := p.all(func(v): return v.z < 18.305) or p.all(func(v): return v.x < -51.695) or p.all(func(v): return v.x > -36.052) \
				or p.all(func(v): return v.y > 4.12) or p.all(func(v): return v.z > 25.995)
			if not shell and zones.any(func(z): return z.has_point(p[0]) and z.has_point(p[1]) and z.has_point(p[2])):
				gone += 1
			else:
				kept.append_array(ids.slice(t, t + 3))
		if kept.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = kept
		fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		fresh.surface_set_material(fresh.get_surface_count() - 1, old.surface_get_material(s))
		fresh.surface_set_name(fresh.get_surface_count() - 1, old.surface_get_name(s))
	if gone > 0:
		if fresh.get_surface_count() == 0:
			node.get_parent().remove_child(node)
			node.queue_free()
		else:
			node.mesh = fresh
	return gone

func wall(origin: Vector3, facing := Vector2(0, 1)) -> void:
	frame = Transform3D(Basis(Vector3.UP, Finish.yaw_of(facing)), origin)

func turned(r: Vector3) -> Vector3:
	return (frame.basis * Basis.from_euler(r)).get_euler()

func soft(c: Vector3, s: Vector3, tint: String, f := S, bevel := .4, r := Vector3.ZERO) -> void:
	kit.soft_box(frame * c, s, tint, f, turned(r), bevel)

func puff(c: Vector3, s: Vector3, tint: String, f := S, roundness := .6) -> void:
	kit.puff_box(frame * c, s, tint, f, turned(Vector3.ZERO), roundness)

func plain(c: Vector3, s: Vector3, tint: String, f := S) -> void:
	kit.bx(frame * c, s, tint, f, turned(Vector3.ZERO))

func disc(c: Vector3, s: Vector3, tint: String, sides := 12, top := 1.0, r := Vector3.ZERO) -> void:
	kit.cyl(frame * c, s, tint, S, turned(r), sides, top)

func ball(c: Vector3, s: Vector3, tint: String, sides := 8) -> void:
	kit.ball(frame * c, s, tint, S, turned(Vector3.ZERO), sides)

func turn(c: Vector3, profile: Array, tint: String, sides := 14, r := Vector3.ZERO) -> void:
	kit.lathe(frame * c, profile, tint, S, sides, turned(r))

func pipe(points: Array, radius: float, tint: String, sides := 6) -> void:
	kit.tube(points.map(func(p): return frame * p), points.map(func(_p): return radius), tint, S, sides)

## Draws one static piece in town coordinates and hangs it under the holder.
func piece(title: String, draw: Callable) -> void:
	kit.begin()
	draw.call()
	fin.flat(title, kit.finish("Kitchen " + title.to_lower()), Vector3.ZERO)

## A box that stops only the player, as the furniture there looks solid.
func block(a: Vector3, b: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "Kitchen blocker"
	body.collision_layer = Finish.FIGURE_LAYER
	body.collision_mask = 0
	var node := CollisionShape3D.new()
	var cube := BoxShape3D.new()
	cube.size = (b - a).abs()
	node.shape = cube
	fin.root.add_child(body, true)
	body.position = (a + b) * .5
	body.add_child(node)
	body.owner = town
	node.owner = town

## The word object of the kitchen nearest to `at`.
func word_root(word: String, at: Vector3, title := "") -> Node3D:
	for node in room.get_children():
		if node is Node3D and (title == "" or String(node.name) == title) and str(node.get_meta("word_key", "")) == word:
			if (town.global_transform.affine_inverse() * node.global_position).distance_to(at) < .12:
				return node
	push_error("chef kitchen: no %s at %s" % [word, at])
	return null

## Faces pressed against a wall, the floor or the ceiling are never seen, and the bake would leave
## them out of the lit room as extra little meshes: they go before it runs.
func _drop_hidden() -> void:
	for node: MeshInstance3D in fin.root.find_children("*", "MeshInstance3D", false, false):
		var to_town := node.transform
		var fresh := ArrayMesh.new()
		for s in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(s)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var kept := PackedInt32Array()
			for t in range(0, ids.size(), 3):
				var p := [to_town * points[ids[t]], to_town * points[ids[t + 1]], to_town * points[ids[t + 2]]]
				if not (p.all(func(v): return v.z < 18.311) or p.all(func(v): return v.z > 25.99 and v.z < 26.01) or p.all(func(v): return v.x < -51.692)
						or p.all(func(v): return v.x > -36.058) or p.all(func(v): return v.y > 4.115) or p.all(func(v): return v.y < .083)):
					kept.append_array(ids.slice(t, t + 3))
			if kept.is_empty():
				continue
			arrays[Mesh.ARRAY_INDEX] = kept
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			fresh.surface_set_material(fresh.get_surface_count() - 1, node.mesh.surface_get_material(s))
		node.mesh = fresh

## Static furniture that kept a mesh of its own: the node and its body stay, the look moves into a
## piece the bake merges.
func bare(title: String) -> void:
	for view in room.get_node(title).find_children("*", "MeshInstance3D", false, false):
		view.mesh = null

## Gives a word object (or another old node) a new mesh, drawn about the node's own centre; its
## pick area and body stay as they are.
func dress(node: Node3D, mesh: Mesh) -> void:
	if node == null: return
	for view in node.find_children("*", "MeshInstance3D", false, false):
		view.mesh = mesh
		view.material_override = null
		view.global_transform = town.global_transform * Transform3D(Basis.IDENTITY, town.global_transform.affine_inverse() * node.global_position)
		swapped += 1
		return
	push_error("chef kitchen: %s has no mesh" % node.name)

func drawn(title: String, draw: Callable) -> ArrayMesh:
	kit.begin()
	draw.call()
	return kit.finish("Kitchen " + title)

## A cupboard front on the wall frame: framed door with a raised panel and a brass knob.
func door(x: float, y0: float, w: float, h: float, z: float, knob := 1.0) -> void:
	soft(Vector3(x, y0 + h * .5, z), Vector3(w - .035, h - .03, .05), sea, S, .7)
	soft(Vector3(x, y0 + h * .5, z + .02), Vector3(w - .2, h - .2, .04), sea_light, S, .8)
	if knob != 0.0:
		ball(Vector3(x + knob * (w * .5 - .068), y0 + h * .74, z + .055), Vector3(.062, .062, .062), brass, 7)

func drawer(x: float, y0: float, w: float, h: float, z: float) -> void:
	soft(Vector3(x, y0 + h * .5, z), Vector3(w - .035, h - .03, .05), sea, S, .7)
	pipe([Vector3(x - .11, y0 + h * .5, z + .02), Vector3(x - .085, y0 + h * .5, z + .065), Vector3(x + .085, y0 + h * .5, z + .065), Vector3(x + .11, y0 + h * .5, z + .02)], .016, brass, 5)

## A run of cupboards from x0 to x1, `deep` off the wall, with a drawer over each door.
func cupboards(x0: float, x1: float, deep: float, count: int, high := TOP - FLOOR, z0 := 0.0, tops := true) -> void:
	var w := (x1 - x0) / count
	plain(Vector3((x0 + x1) * .5, .05, z0 + deep * .5 - .04), Vector3(x1 - x0 - .06, .1, deep - .12), stone)
	plain(Vector3((x0 + x1) * .5, .09 + (high - .15) * .5, z0 + deep * .5 - .02), Vector3(x1 - x0, high - .15, deep - .06), sea, S)
	for k in count:
		var x := x0 + w * (k + .5)
		if tops:
			drawer(x, high - .27, w, .2, z0 + deep - .045)
			door(x, .1, w, high - .38, z0 + deep - .045, 1.0 if k % 2 == 0 else -1.0)
		else:
			door(x, .1, w, high - .17, z0 + deep - .045, 1.0 if k % 2 == 0 else -1.0)

func slab_top(x0: float, x1: float, deep: float, high := TOP - FLOOR, z0 := 0.0) -> void:
	soft(Vector3((x0 + x1) * .5, high - .035, z0 + deep * .5), Vector3(x1 - x0, .07, deep), worktop, S, .7)

## Glazed tiles over x0..x1, y0..y1 on the wall frame, each a slightly different sea white.
func tiles(x0: float, x1: float, y0: float, y1: float, z: float, tint := .2) -> void:
	var cols := maxi(1, roundi((x1 - x0) / .3))
	var rows := maxi(1, roundi((y1 - y0) / .15))
	var w := (x1 - x0) / cols
	var h := (y1 - y0) / rows
	plain(Vector3((x0 + x1) * .5, (y0 + y1) * .5, z - .012), Vector3(x1 - x0, y1 - y0, .02), hexm(Palette.WALL_CREAM, Palette.STONE, .25))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for j in rows:
		var shift := w * .5 if j % 2 == 1 else 0.0
		for i in cols + (1 if shift > 0.0 else 0):
			var a := maxf(x0, x0 + i * w - shift) + .008
			var b := minf(x1, x0 + (i + 1) * w - shift) - .008
			var tone := hexm(Palette.WHITEWASH, Palette.accent("teal", 0).lerp(Palette.INK_SOFT, .2), rng.randf_range(.04, tint))
			_quad([Vector3(a, y0 + j * h + .008, z), Vector3(b, y0 + j * h + .008, z), Vector3(b, y0 + (j + 1) * h - .008, z), Vector3(a, y0 + (j + 1) * h - .008, z)], Vector3(0, 0, 1), tone)

## Flat convex shape in the wall frame.
func _quad(points: Array, normal: Vector3, tint: String, f := S) -> void:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var ids := PackedInt32Array()
	for p in points:
		verts.append(frame * p)
		norms.append(frame.basis * normal)
	for k in range(1, points.size() - 1):
		kit._face(ids, verts, 0, k, k + 1, frame.basis * normal)
	kit._emit(Vector3.ZERO, Vector3.ZERO, verts, norms, ids, tint, f)

# ---------------------------------------------------------------------------- floor and walls

## Large terracotta tiles with cut corners, one warm tone with a breath of difference.
func _floor() -> void:
	var old: MeshInstance3D = town.get_node("Restaurants/Kitchen finish/Kitchen floor finish")
	kit.begin()
	frame = Transform3D.IDENTITY
	var x0 := -51.75
	var z0 := 18.25
	var cols := 24
	var rows := 12
	var w := 15.75 / cols
	var d := 7.75 / rows
	plain(Vector3(-43.875, .083, 22.125), Vector3(15.75, .006, 7.75), hexm(Palette.SANDY_PAVING, Palette.TERRACOTTA_LIGHT, .28))
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var warm := Palette.TERRACOTTA_LIGHT.lerp(Palette.SANDY_PAVING, .3)
	for i in cols:
		for j in rows:
			var a := x0 + i * w + .014
			var b := x0 + (i + 1) * w - .014
			var c := z0 + j * d + .014
			var e := z0 + (j + 1) * d - .014
			var k := .08
			var y := .09
			_quad([Vector3(a + k, y, c), Vector3(b - k, y, c), Vector3(b, y, c + k), Vector3(b, y, e - k), Vector3(b - k, y, e), Vector3(a + k, y, e), Vector3(a, y, e - k), Vector3(a, y, c + k)],
				Vector3.UP, warm.lerp(Palette.TERRACOTTA if rng.randf() < .5 else Palette.SANDY_PAVING, rng.randf_range(0, .1)).to_html(false), M)
	old.mesh = kit.finish("Kitchen terracotta floor")

## Boarded lower wall in cream with a wooden cap, wherever no furniture stands.
func _walls() -> void:
	var n := Vector2(0, 1)
	var s := Vector2(0, -1)
	var to_west := Vector2(1, 0)
	var to_east := Vector2(-1, 0)
	var cap := Color(worktop)
	var board := Palette.TRIM.lerp(Palette.accent("teal", 0), .3)
	for run in [[-51.7, -49.72, 18.3], [-48.38, -48.3, 18.3]]:
		fin.band("Kitchen wall boards", Vector3(run[0], FLOOR, run[2]), Vector3(run[1], FLOOR, run[2]), n, 1.1, board, null, cap, .3)
	for run in [[19.6, 21.75], [25.05, 26.0]]:
		fin.band("Kitchen wall boards", Vector3(-51.7, FLOOR, run[0]), Vector3(-51.7, FLOOR, run[1]), to_west, 1.1, board, null, cap, .3)
	for run in [[20.9, 22.35], [25.25, 26.0]]:
		fin.band("Kitchen wall boards", Vector3(-36.05, FLOOR, run[0]), Vector3(-36.05, FLOOR, run[1]), to_east, 1.1, board, null, cap, .3)
	for run in [[-51.7, -50.95], [-49.25, -45.62], [-39.38, -36.05]]:
		fin.band("Kitchen wall boards", Vector3(run[0], FLOOR, 26.0), Vector3(run[1], FLOOR, 26.0), s, 1.1, board, null, cap, .3)
	piece("Copper pans", func() -> void:
		wall(Vector3(-47.45, 0, 26.0), s)
		pipe([Vector3(-1.15, 2.2, .1), Vector3(1.15, 2.2, .1)], .022, brass, 6)
		for x in [-1.0, 1.0]:
			pipe([Vector3(x, 2.2, .0), Vector3(x, 2.2, .1)], .022, brass, 5)
		var sizes := [.4, .33, .27, .22]
		for k in 4:
			var x := -.86 + k * .55 + (0.0 if k < 2 else .02)
			_hung_pan(Vector3(x, 2.17, .1), sizes[k]))
	fin.clock(Vector3(-47.45, 3.2, 26.0), s, Color(wood))
	fin.picture("herbs", Vector3(-37.7, 2.15, 26.0), s, Vector2(1.1, .9), Color(wood))

## A copper pan hanging by its handle, seen from below its rim.
func _hung_pan(at: Vector3, across: float) -> void:
	soft(at + Vector3(0, -.17, .02), Vector3(.05, .34, .03), wood, S, .7)
	var c := at + Vector3(0, -.33 - across * .5, .0)
	turn(c, [Vector2(0, 0), Vector2(across * .42, 0), Vector2(across * .5, .05), Vector2(across * .5, .09), Vector2(across * .45, .09), Vector2(across * .4, .035), Vector2(0, .03)], copper, 14, Vector3(PI / 2, 0, 0))

# ------------------------------------------------------------------------------ the south wall

## Worktops beside the cooker, the tiled wall, crockery shelves over the sink, herbs at the window.
func _south_run() -> void:
	piece("Worktops", func() -> void:
		wall(Vector3(0, FLOOR, 18.3))
		cupboards(-46.8, -45.52, .88, 2)
		slab_top(-46.82, -45.51, .92)
		cupboards(-41.48, -38.72, .88, 4)
		slab_top(-41.49, -38.7, .92)
		tiles(-48.3, -45.4, TOP - FLOOR, 1.72, .03)
		tiles(-45.4, -41.6, TOP - FLOOR, 2.42, .03, .34)
		tiles(-41.6, -38.7, TOP - FLOOR, 1.72, .03)
		for run in [[-48.3, -45.4], [-41.6, -38.7]]:
			soft(Vector3((run[0] + run[1]) * .5, 1.75, .05), Vector3(run[1] - run[0], .06, .1), worktop, S, .6)
		# Things on the right worktop: a crock of spoons, three herb pots under the window.
		turn(Vector3(-41.1, .9, .34), [Vector2(0, 0), Vector2(.1, 0), Vector2(.13, .1), Vector2(.115, .26), Vector2(.09, .26), Vector2(.09, .2), Vector2(0, .2)], white, 12)
		for k in 3:
			var lean := (k - 1) * .16
			pipe([Vector3(-41.1 + lean * .25, 1.06, .34), Vector3(-41.1 + lean, 1.42, .32)], .016, wood, 5)
			ball(Vector3(-41.1 + lean * 1.12, 1.47, .32), Vector3(.085, .13, .04), wood, 7)
		for k in 3:
			_herb(Vector3(-40.45 + k * .45, .9, .26), .85 + .12 * (k % 2)))
	piece("Crockery shelves", func() -> void:
		wall(Vector3(-46.95, FLOOR, 18.3))
		for y in [2.02, 2.52]:
			soft(Vector3(0, y, .19), Vector3(2.3, .07, .34), wood, S, .6)
			for x in [-.95, .95]:
				soft(Vector3(x, y - .1, .13), Vector3(.06, .15, .2), brass, S, .6)
		var y := 2.055
		for x in [-.86, -.54]:
			_plates(Vector3(x, y, .2), .28, 5)
		for k in 3:
			_cup(Vector3(-.14 + k * .23, y, .2), [white, cobalt, white][k])
		_bowls(Vector3(.8, y, .2), .32, sea_light)
		y = 2.555
		_jug(Vector3(-.82, y, .2), cobalt)
		_bowls(Vector3(-.35, y, .2), .34, white)
		_pot(Vector3(.2, y, .2), .32, .22, copper)
		_pot(Vector3(.75, y, .2), .28, .2, clay))
	piece("Kitchen window dressing", func() -> void:
		# Pale frosted glass over the old grey pane (x -40.7..-39.3, y 2.1..3.1; it stays for the
		# outside), a frame, bar and sill, and a short curtain.
		wall(Vector3(-40.0, 0, 18.3))
		var glass := hexm(Palette.accent("sky", 0), Palette.CREAM, .4)
		_quad([Vector3(-.7, 2.1, .03), Vector3(.7, 2.1, .03), Vector3(.7, 3.1, .03), Vector3(-.7, 3.1, .03)], Vector3(0, 0, 1), glass)
		for x in [-.52, .14]:
			_quad([Vector3(x, 2.1, .034), Vector3(x + .16, 2.1, .034), Vector3(x + .42, 2.75, .034), Vector3(x + .26, 2.75, .034)], Vector3(0, 0, 1), hexm(Color(glass), Palette.RIM, .45))
		for x in [-.73, .73]:
			soft(Vector3(x, 2.6, .04), Vector3(.1, 1.14, .1), cream, S, .5)
		soft(Vector3(0, 3.13, .04), Vector3(1.56, .1, .1), cream, S, .5)
		soft(Vector3(0, 2.6, .03), Vector3(.05, 1.0, .05), cream, S, .5)
		soft(Vector3(0, 2.05, .1), Vector3(1.7, .08, .24), wood, S, .6)
		pipe([Vector3(-.9, 3.24, .12), Vector3(.9, 3.24, .12)], .022, brass, 6)
		for k in 9:
			var tint: String = [white, sea_light][k % 2]
			soft(Vector3(-.72 + k * .18, 3.03 + (.03 if k % 2 else 0.0), .12), Vector3(.19, .4, .06), tint, M, .9)
		_lemons(Vector3(.0, 2.09, .13)))
	block(Vector3(-46.8, FLOOR, 18.3), Vector3(-45.5, TOP, 19.2))
	block(Vector3(-41.5, FLOOR, 18.3), Vector3(-38.65, TOP, 19.2))

func _herb(at: Vector3, size: float) -> void:
	disc(at + Vector3(0, .08 * size, 0), Vector3(.2, .16, .2) * size, clay, 10, 1.3)
	for k in 4:
		var a := k * TAU / 4 + .5
		ball(at + Vector3(cos(a) * .06, .22 + .03 * (k % 2), sin(a) * .05) * size, Vector3(.15, .17, .15) * size, hexm(Palette.LEAF_DARK, Palette.LEAF, .25 * (k % 3)), 7)

func _plates(at: Vector3, across: float, count: int) -> void:
	for k in count:
		disc(at + Vector3(0, .014 + k * .03, 0), Vector3(across, .022, across), white if k % 2 == 0 else sea_light, 12, 1.0)

func _bowls(at: Vector3, across: float, tint: String) -> void:
	for k in 3:
		var y := k * .05
		var a := across * .5
		turn(at + Vector3(0, y, 0), [Vector2(0, 0), Vector2(a * .5, 0), Vector2(a * .85, .06), Vector2(a, .13), Vector2(a * .92, .13), Vector2(a * .75, .07), Vector2(0, .05)] if k == 2 else [Vector2(a * .5, 0), Vector2(a * .85, .06), Vector2(a, .13), Vector2(a * .92, .13)], tint, 12)

func _cup(at: Vector3, tint: String) -> void:
	disc(at + Vector3(0, .07, 0), Vector3(.115, .14, .115), tint, 10, 1.2)
	pipe([at + Vector3(.05, .11, .03), at + Vector3(.1, .1, .05), at + Vector3(.1, .05, .05), at + Vector3(.05, .035, .03)], .014, tint, 5)

func _jug(at: Vector3, tint: String) -> void:
	turn(at, [Vector2(0, 0), Vector2(.08, 0), Vector2(.125, .09), Vector2(.115, .17), Vector2(.07, .25), Vector2(.09, .32), Vector2(.075, .32), Vector2(.05, .26), Vector2(0, .24)], tint, 12)
	pipe([at + Vector3(.08, .28, 0), at + Vector3(.17, .26, 0), at + Vector3(.17, .15, 0), at + Vector3(.11, .11, 0)], .018, tint, 5)

## A lidded pot with two ears.
func _pot(at: Vector3, across: float, high: float, tint: String) -> void:
	var a := across * .5
	turn(at, [Vector2(0, 0), Vector2(a * .85, 0), Vector2(a, .04), Vector2(a, high), Vector2(a * 1.06, high + .015), Vector2(a * .9, high + .04), Vector2(a * .3, high + .075), Vector2(0, high + .08)], tint, 14)
	ball(at + Vector3(0, high + .1, 0), Vector3(.06, .05, .06), brass, 7)
	for side in [-1.0, 1.0]:
		soft(at + Vector3(side * (a + .025), high * .72, 0), Vector3(.08, .035, .12), tint, S, .8)

func _lemons(at: Vector3) -> void:
	turn(at, [Vector2(0, 0), Vector2(.1, 0), Vector2(.2, .06), Vector2(.24, .13), Vector2(.22, .13), Vector2(0, .07)], cobalt, 14)
	for p in [Vector3(-.09, .13, .04), Vector3(.08, .13, .05), Vector3(0, .13, -.07), Vector3(.0, .2, .01)]:
		ball(at + p, Vector3(.16, .13, .13), hexm(Palette.SUN, Palette.CREAM, .12), 8)

## The cobalt cooker (word "stove", old box 4.0 x .9 x .9 about the root).
func _cooker() -> void:
	var node := word_root("stove", Vector3(-43.5, .53, 18.8), "Range")
	dress(node, drawn("cooker", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.45, -.45))
		plain(Vector3(0, .05, .42), Vector3(3.8, .1, .72), iron, S)
		puff(Vector3(0, .47, .43), Vector3(3.98, .8, .84), cobalt, S, .22)
		soft(Vector3(0, .865, .45), Vector3(4.0, .07, .9), iron, S, .6)
		var light := hexm(Color(cobalt), Palette.accent("sky", 0), .22)
		for x in [-1.27, 1.27]:
			soft(Vector3(x, .38, .84), Vector3(1.24, .5, .06), light, S, .7)
			soft(Vector3(x, .36, .865), Vector3(.86, .26, .04), hexm(Palette.TERRACOTTA, Palette.IRON, .55), S, .7)
			soft(Vector3(x, .3, .872), Vector3(.72, .08, .04), hexm(Palette.TERM, Palette.SUN, .35), S, .9)
			pipe([Vector3(x - .5, .575, .86), Vector3(x - .46, .575, .93), Vector3(x + .46, .575, .93), Vector3(x + .5, .575, .86)], .024, brass, 6)
		for y in [.23, .51]:
			soft(Vector3(0, y, .84), Vector3(1.1, .25, .06), light, S, .7)
			pipe([Vector3(-.2, y, .86), Vector3(-.17, y, .92), Vector3(.17, y, .92), Vector3(.2, y, .86)], .02, brass, 6)
		for k in 8:
			disc(Vector3(-1.61 + k * .46, .725, .87), Vector3(.1, .06, .1), cream, 10, .85, Vector3(PI / 2, 0, 0))
		for x in [-1.5, -.5, .5, 1.5]:
			kit.ring(frame * Vector3(x, .908, .45), Vector3(.46, .03, .46), hexm(Palette.IRON, Palette.STONE, .3), S, Vector3.ZERO, .72, 14)
			disc(Vector3(x, .905, .45), Vector3(.2, .02, .2), hexm(Palette.TERRACOTTA, Palette.IRON, .4), 10)))
	# On the burners (their word roots keep their place): the soup pot, its water, the pan's sauce.
	dress(word_root("pot", Vector3(-42.0, 1.15, 18.8)), drawn("soup pot", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.16, 0))
		turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.2, 0), Vector2(.235, .04), Vector2(.235, .27), Vector2(.25, .3), Vector2(.235, .32), Vector2(.215, .3), Vector2(.21, .2)], copper, 18)
		for side in [-1.0, 1.0]:
			pipe([Vector3(side * .22, .2, -.07), Vector3(side * .3, .22, -.05), Vector3(side * .3, .22, .05), Vector3(side * .22, .2, .07)], .018, brass, 5)))
	piece("Pan", func() -> void:
		wall(Vector3(-44.0, .99, 18.8))
		turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.2, 0), Vector2(.245, .07), Vector2(.255, .09), Vector2(.235, .09), Vector2(.2, .065)], iron, 16)
		soft(Vector3(-.33, .085, .2), Vector3(.34, .04, .055), wood, S, .8, Vector3(0, .55, 0)))

## Plaster hood that flares down to a wooden beam; the cooker's crown.
func _hood() -> void:
	piece("Hood", func() -> void:
		wall(Vector3(-43.5, 0, 18.3))
		var plaster := cream
		# half width, depth, height: a slow curve up to the ceiling
		_flare([Vector3(1.92, 1.02, 2.72), Vector3(1.9, 1.0, 2.8), Vector3(1.66, .88, 2.98), Vector3(1.34, .75, 3.22), Vector3(1.08, .66, 3.52), Vector3(.95, .61, 3.82), Vector3(.92, .6, 4.14)], plaster)
		puff(Vector3(0, 2.6, .53), Vector3(4.06, .24, 1.08), wood, S, .4)
		plain(Vector3(0, 2.476, .5), Vector3(3.7, .012, .9), iron)
		for x in [-1.75, 1.75]:
			soft(Vector3(x, 2.34, .22), Vector3(.2, .34, .36), wood, S, .5)
		# One painted plate on the plaster, a lemon branch in the middle.
		var c := Vector3(0, 3.3, .735)
		var tilt := Vector3(PI / 2 - .3, 0, 0)
		disc(c, Vector3(.56, .05, .56), white, 20, 1.0, tilt)
		disc(c + Vector3(0, .008, .026), Vector3(.47, .012, .47), cobalt, 20, 1.0, tilt)
		disc(c + Vector3(0, .012, .036), Vector3(.39, .012, .39), white, 20, 1.0, tilt)
		for p in [[-.07, -.02], [.075, .01]]:
			ball(c + Vector3(p[0], p[1], .055), Vector3(.125, .1, .05), hexm(Palette.SUN, Palette.TERM, .08), 8)
		for p in [[-.02, .085], [.06, .1], [-.1, .07]]:
			ball(c + Vector3(p[0], p[1], .035), Vector3(.1, .045, .03), hexm(Palette.LEAF_DARK, Palette.LEAF, .2), 7))

## Rings of (half width, depth, height) joined into one smooth plaster shape against the wall.
func _flare(rows: Array, tint: String) -> void:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var ids := PackedInt32Array()
	var ring: Array = []
	for row: Vector3 in rows:
		var r := minf(.26, row.y * .4)
		var line := [Vector3(-row.x, row.z, 0)]
		for k in 5:
			var a := PI + k * PI / 8
			line.append(Vector3(-row.x + r + cos(a) * r, row.z, row.y - r - sin(a) * r))
		for k in 5:
			var a := PI / 2 - k * PI / 8
			line.append(Vector3(row.x - r + cos(a) * r, row.z, row.y - r + sin(a) * r))
		line.append(Vector3(row.x, row.z, 0))
		ring.append(line)
	var n: int = ring[0].size()
	for j in ring.size():
		for i in n:
			var along: Vector3 = ring[j][mini(i + 1, n - 1)] - ring[j][maxi(i - 1, 0)]
			var up: Vector3 = ring[mini(j + 1, ring.size() - 1)][i] - ring[maxi(j - 1, 0)][i]
			var out := along.cross(up).normalized()
			if out.dot(Vector3(ring[j][i].x, 0, ring[j][i].z)) < 0.0: out = -out
			verts.append(frame * ring[j][i])
			norms.append(frame.basis * out)
	for j in ring.size() - 1:
		for i in n - 1:
			var a := j * n + i
			kit._face(ids, verts, a, a + 1, a + n + 1, norms[a] + norms[a + n + 1])
			kit._face(ids, verts, a, a + n + 1, a + n, norms[a] + norms[a + n + 1])
	kit._emit(Vector3.ZERO, Vector3.ZERO, verts, norms, ids, tint, S)

## Farm sink (word "sink", old box 1.6 x .9 x .8 about the root) with its cupboard below.
func _sink() -> void:
	dress(word_root("sink", Vector3(-47.6, .53, 18.7), "Kitchen sink"), drawn("sink", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.45, -.4))
		plain(Vector3(0, .05, .4), Vector3(1.5, .1, .7), stone)
		plain(Vector3(0, .34, .41), Vector3(1.6, .5, .78), sea, S)
		for x in [-.39, .39]:
			door(x, .1, .77, .47, .815, -signf(x))
		# Basin: apron, sides and a bottom one hand down; the worktop runs round it.
		var inner := hexm(Palette.accent("teal", 0).lerp(Palette.STONE, .5), Palette.TRIM, .3)
		var shade := hexm(Color(inner), Palette.INK_SOFT, .18)
		puff(Vector3(0, .73, .84), Vector3(1.16, .34, .12), white, S, .7)
		for x in [-.53, .53]:
			soft(Vector3(x, .8, .46), Vector3(.1, .24, .66), white, S, .6)
		soft(Vector3(0, .8, .17), Vector3(1.16, .24, .08), white, S, .6)
		plain(Vector3(0, .7, .46), Vector3(1.0, .02, .6), inner, S)
		_quad([Vector3(-.47, .7, .215), Vector3(.47, .7, .215), Vector3(.47, .885, .215), Vector3(-.47, .885, .215)], Vector3(0, 0, 1), shade)
		for x in [-.475, .475]:
			_quad([Vector3(x, .7, .2), Vector3(x, .7, .78), Vector3(x, .885, .78), Vector3(x, .885, .2)], Vector3(-signf(x), 0, 0), shade)
		disc(Vector3(0, .715, .46), Vector3(.12, .012, .12), brass, 10)
		for x in [-.69, .69]:
			plain(Vector3(x, .7, .41), Vector3(.22, .3, .8), sea, S)
			soft(Vector3(x, .865, .43), Vector3(.24, .07, .92), worktop, S, .6)
		soft(Vector3(0, .865, .08), Vector3(1.3, .07, .16), worktop, S, .4)
		# Swan-neck tap with two handles.
		pipe([Vector3(0, .88, .1), Vector3(0, 1.2, .1), Vector3(0, 1.32, .16), Vector3(0, 1.34, .26), Vector3(0, 1.27, .35), Vector3(0, 1.2, .36)], .032, brass, 8)
		for x in [-.17, .17]:
			disc(Vector3(x, .93, .1), Vector3(.06, .08, .06), brass, 8)
			ball(Vector3(x, .98, .1), Vector3(.11, .045, .06), white, 7)))

## Rounded cream fridge (word "refrigerator", old box 1.2 x 2.2 x 1.0 about the root).
func _fridge() -> void:
	dress(word_root("refrigerator", Vector3(-50.9, 1.18, 19.05)), drawn("fridge", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -1.1, -.5))
		for x in [-.42, .42]:
			for z in [.18, .8]:
				disc(Vector3(x, .05, z), Vector3(.1, .1, .1), iron, 8)
		puff(Vector3(0, 1.14, .44), Vector3(1.18, 2.1, .86), cream, S, .5)
		puff(Vector3(0, .82, .87), Vector3(1.1, 1.3, .16), white, S, .8)
		puff(Vector3(0, 1.8, .87), Vector3(1.1, .6, .16), white, S, .8)
		for h in [[1.02, .5], [1.72, .3]]:
			var y: float = h[0]
			var l: float = h[1]
			pipe([Vector3(.4, y - l * .5, .93), Vector3(.4, y - l * .4, .985), Vector3(.4, y + l * .4, .985), Vector3(.4, y + l * .5, .93)], .028, brass, 6)
		soft(Vector3(-.3, 1.95, .95), Vector3(.24, .06, .03), cobalt, S, .8)))

## White wood-fired oven in the corner: plaster dome, brick mouth, logs in the base.
func _oven() -> void:
	var brick := hexm(Palette.TERRACOTTA, Palette.TERRACOTTA_LIGHT, .4)
	var brick_light := hexm(Palette.TERRACOTTA_LIGHT, Palette.CREAM, .12)
	var dark := hexm(Palette.OUTLINE, Palette.IRON, .3)
	bare("Pizza oven base")
	piece("Oven base", func() -> void:
		wall(Vector3(-37.55, FLOOR, 19.7))
		puff(Vector3(0, .42, 0), Vector3(2.2, .84, 2.36), cream, S, .3)
		soft(Vector3(0, .855, .0), Vector3(2.26, .1, 2.44), brick, S, .5)
		# Log store: a dark arch with log ends.
		_arch(Vector3(0, .12, 1.184), .56, .28, .3, dark)
		for p in [[-.38, .2], [-.13, .2], [.12, .2], [.37, .2], [-.25, .41], [0, .41], [.25, .41], [-.12, .6], [.13, .6]]:
			disc(Vector3(p[0], p[1], 1.18), Vector3(.22, .09, .22), wood, 9, 1.0, Vector3(PI / 2, 0, 0))
			disc(Vector3(p[0], p[1], 1.228), Vector3(.16, .01, .16), worktop, 9, 1.0, Vector3(PI / 2, 0, 0)))
	dress(word_root("oven", Vector3(-37.55, .98, 19.7)), drawn("oven dome", func() -> void:
		frame = Transform3D.IDENTITY
		var line := []
		for k in 8:
			var a := k * PI / 14
			line.append(Vector2(cos(a) * 1.0, .02 + sin(a) * .8))
		line[7] = Vector2(0, .82)
		turn(Vector3.ZERO, line, white, 24)
		# Mouth: a round brick arch standing out of the dome.
		var steps := 9
		for k in steps:
			var a := PI * (k + .5) / steps
			soft(Vector3(cos(a) * .5, .16 + sin(a) * .42, .92), Vector3(.17, .19, .5), brick if k % 2 == 0 else brick_light, S, .5, Vector3(0, 0, a))
		for x in [-.5, .5]:
			soft(Vector3(x, .09, .92), Vector3(.19, .15, .5), brick, S, .5)
		_arch(Vector3(0, .02, .96), .43, .14, .37, dark)
		_arch(Vector3(0, .02, .965), .33, .06, .24, hexm(Palette.TERM, Palette.OUTLINE, .45))
		soft(Vector3(0, .02, 1.02), Vector3(1.24, .05, .34), stone, S, .6)))
	# The glow keeps its own shining material and becomes flames.
	var fire := room.get_node("Oven fire").find_children("*", "MeshInstance3D", false, false)[0] as MeshInstance3D
	fire.mesh = drawn("oven flames", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.1, .19))
		for p in [[-.15, .2, .1], [0, .32, .13], [.16, .23, .105]]:
			turn(Vector3(p[0], 0, 0), [Vector2(0, 0), Vector2(p[2] * .7, .02), Vector2(p[2], p[1] * .3), Vector2(p[2] * .6, p[1] * .65), Vector2(0, p[1])], brass, 8))
	piece("Oven chimney", func() -> void:
		wall(Vector3(-37.55, 0, 19.35))
		turn(Vector3(0, 1.5, 0), [Vector2(.44, 0), Vector2(.36, .18), Vector2(.3, .4), Vector2(.28, .8), Vector2(.28, 2.64)], white, 16)
		turn(Vector3(0, 2.6, 0), [Vector2(.28, 0), Vector2(.33, .03), Vector2(.33, .11), Vector2(.28, .14)], brick, 16)
		# The baker's shovel hangs on the wall beside it.
		wall(Vector3(-36.05, 0, 21.45), Vector2(-1, 0))
		pipe([Vector3(0, 1.62, .07), Vector3(0, 2.5, .07)], .026, wood, 6)
		puff(Vector3(0, 1.42, .07), Vector3(.42, .5, .05), worktop, S, .8))

## Dark flat arch: half width, straight height, rise, in the plane z of `at`.
func _arch(at: Vector3, half: float, straight: float, rise: float, tint: String) -> void:
	var points := [at + Vector3(-half, 0, 0), at + Vector3(half, 0, 0)]
	for k in 9:
		var a := k * PI / 8
		points.append(at + Vector3(cos(a) * half, straight + sin(a) * rise, 0))
	_quad(points, Vector3(0, 0, 1), tint)

# ---------------------------------------------------------------------- island, west and east

## Prep island (old box 4.2 x .9 x 1.2 about its root): cupboards on the cook's side, a panelled
## front with an open shelf end towards the pass, one thick rounded top.
func _island() -> void:
	bare("Prep island")
	var at := Vector3(-44.0, FLOOR, 22.8)
	piece("Island", func() -> void:
		wall(at)
		plain(Vector3(0, .05, 0), Vector3(3.9, .1, .94), stone)
		for side in [1.0, -1.0]:
			wall(at, Vector2(0, side))
			cupboards(-1.35, 1.35, .56, 3, .9, 0.0, side < 0)
			# Open ends with two shelves, held by round posts.
			for x in [-1.95, 1.95]:
				disc(Vector3(x, .46, .45), Vector3(.11, .76, .11), cream, 10)
		wall(at)
		for side in [-1.0, 1.0]:
			for y in [.12, .47]:
				soft(Vector3(side * 1.68, y, 0), Vector3(.66, .06, 1.04), worktop, S, .5)
			_basket(Vector3(side * 1.68, .15, .22), .46)
			_pot(Vector3(side * 1.68, .15, -.25), .36, .18, copper if side > 0 else clay)
			_bowls(Vector3(side * 1.68, .5, .25), .38, white if side > 0 else sea_light)
			_plates(Vector3(side * 1.68, .5, -.22), .36, 5)
		puff(Vector3(0, .85, 0), Vector3(4.3, .1, 1.3), worktop, S, .7))
	piece("Island boards", func() -> void:
		wall(Vector3(0, TOP, 0))
		puff(Vector3(-44.03, .02, 22.82), Vector3(2.0, .04, .78), wood, S, .8)
		puff(Vector3(-45.53, .02, 22.86), Vector3(.72, .04, .9), white, S, .8)
		disc(Vector3(-42.72, .02, 23.0), Vector3(.5, .04, .3), white, 16, 1.06)
		disc(Vector3(-42.4, .09, 22.5), Vector3(.2, .18, .2), clay, 12, 1.25))

func _basket(at: Vector3, across: float) -> void:
	soft(at + Vector3(0, .11, 0), Vector3(across, .2, across * .8), wood, M, .6)
	soft(at + Vector3(0, .2, 0), Vector3(across + .04, .05, across * .8 + .04), worktop, M, .8)
	for p in [Vector3(-.1, .25, .05), Vector3(.08, .25, -.05), Vector3(.05, .26, .1)]:
		ball(at + p, Vector3(.2, .13, .14), hexm(Palette.WOOD, Palette.SUN, .3), 7)

## Pantry on the end wall by the dining-room door, under the old jars and bottles (their word roots stay).
func _pantry() -> void:
	piece("Pantry", func() -> void:
		wall(Vector3(-51.7, FLOOR, 23.4), Vector2(1, 0))
		cupboards(-1.55, 1.55, .56, 4)
		slab_top(-1.6, 1.6, .6)
		# Back board and shelves: shelf tops at the old heights (1.42 and 2.02).
		plain(Vector3(0, 1.78, .02), Vector3(3.1, 1.76, .04), sea_light, S)
		for x in [-1.56, 1.56]:
			soft(Vector3(x, 1.8, .22), Vector3(.08, 1.84, .44), sea, S, .5)
		for y in [1.31, 1.91]:
			soft(Vector3(0, y, .23), Vector3(3.08, .06, .42), worktop, S, .5)
		puff(Vector3(0, 2.74, .24), Vector3(3.36, .14, .54), sea, S, .6)
		# On the worktop: bread, a flour crock and a bowl of oranges.
		soft(Vector3(-.95, .93, .3), Vector3(.75, .05, .4), wood, S, .6)
		for k in 2:
			_loaf(Vector3(-1.1 + k * .32, 1.0, .3))
		turn(Vector3(.1, .9, .27), [Vector2(0, 0), Vector2(.13, 0), Vector2(.16, .06), Vector2(.16, .22), Vector2(.13, .26), Vector2(0, .29)], white, 14)
		ball(Vector3(.1, 1.2, .27), Vector3(.06, .05, .06), brass, 7)
		turn(Vector3(.95, .9, .29), [Vector2(0, 0), Vector2(.1, 0), Vector2(.22, .08), Vector2(.25, .13), Vector2(.23, .13), Vector2(0, .08)], cobalt, 14)
		for p in [Vector3(-.09, .14, .06), Vector3(.1, .14, .05), Vector3(.0, .14, -.09), Vector3(.01, .22, .01)]:
			ball(Vector3(.95, .9, .29) + p, Vector3(.15, .14, .15), hexm(Palette.TERM, Palette.SUN, .35), 8))
	block(Vector3(-51.75, FLOOR, 21.8), Vector3(-51.1, TOP, 25.0))
	var jar := drawn("pasta jar", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.12, 0))
		_jar(true))
	var body := drawn("pasta in a jar", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.1, 0))
		_jar(false))
	var bottle := drawn("wine bottle", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.15, 0))
		var glass := hexm(Palette.LEAF_DARK, Palette.IRON, .6)
		turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.062, 0), Vector2(.07, .02), Vector2(.07, .17), Vector2(.028, .235), Vector2(.028, .3), Vector2(0, .3)], glass, 10)
		disc(Vector3(0, .1, 0), Vector3(.16, .09, .16), cream, 10)
		disc(Vector3(0, .285, 0), Vector3(.066, .05, .066), hexm(Palette.accent("coral", 2), Palette.IRON, .1), 8))
	dress(word_root("jar", Vector3(-51.45, 1.54, 24.7)), jar)
	for z in [24.7, 24.2, 23.7, 23.2, 22.7, 22.2]:
		dress(word_root("pasta", Vector3(-51.45, 1.52, z)), body)
		dress(word_root("wine", Vector3(-51.45, 2.17, z)), bottle)

## The first jar is two word objects, glass ("jar": here its lid and foot) round pasta.
func _jar(lid_only: bool) -> void:
	if not lid_only:
		turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.09, 0), Vector2(.105, .03), Vector2(.105, .15), Vector2(.08, .185), Vector2(0, .185)], hexm(Palette.SUN, Palette.CREAM, .5), 12)
	if lid_only:
		disc(Vector3(0, .22, 0), Vector3(.19, .07, .19), cobalt, 12)
	else:
		disc(Vector3(0, .205, 0), Vector3(.17, .045, .17), wood, 12)

func _loaf(at: Vector3) -> void:
	kit.ball(frame * at, Vector3(.24, .19, .36), hexm(Palette.WOOD, Palette.SUN, .28), M, turned(Vector3.ZERO), 10)
	for k in 3:
		soft(at + Vector3(0, .085, -.09 + k * .09), Vector3(.11, .02, .022), hexm(Palette.CREAM, Palette.WOOD, .45), M, .8, Vector3(0, .5, 0))

## Plate dresser on the street-side wall: cupboards, plates standing on two shelves.
func _dresser() -> void:
	piece("Dresser", func() -> void:
		wall(Vector3(-36.05, FLOOR, 23.8), Vector2(-1, 0))
		cupboards(-1.35, 1.35, .56, 3)
		slab_top(-1.4, 1.4, .6)
		plain(Vector3(0, 1.72, .02), Vector3(2.7, 1.64, .04), sea_light, S)
		for x in [-1.36, 1.36]:
			soft(Vector3(x, 1.74, .19), Vector3(.08, 1.72, .38), sea, S, .5)
		for y in [1.4, 1.98]:
			soft(Vector3(0, y, .19), Vector3(2.7, .06, .36), worktop, S, .5)
		puff(Vector3(0, 2.62, .2), Vector3(2.96, .14, .48), sea, S, .6)
		for k in 5:
			_show_plate(Vector3(-1.02 + k * .51, 2.01, .1), .42, k % 2 == 0)
		for k in 4:
			_cup(Vector3(-1.1 + k * .24, 1.43, .2), [cobalt, white, sea, white][k])
		_jug(Vector3(.1, 1.43, .19), white)
		_plates(Vector3(.55, 1.43, .2), .32, 6)
		_bowls(Vector3(1.0, 1.43, .2), .32, cobalt)
		# Worktop: a plant pot with big leaves and two bowls ready to serve.
		_herb(Vector3(-1.0, .9, .3), 1.5)
		_bowls(Vector3(.7, .9, .3), .42, sea_light))
	block(Vector3(-36.0, FLOOR, 22.4), Vector3(-36.65, TOP, 25.2))

func _show_plate(at: Vector3, across: float, blue: bool) -> void:
	var tilt := Vector3(PI / 2 - .16, 0, 0)
	var c := at + Vector3(0, across * .5, 0)
	disc(c, Vector3(across, .035, across), white, 16, 1.0, tilt)
	disc(c + Vector3(0, .003, .02), Vector3(across * .8, .01, across * .8), cobalt if blue else sea, 16, 1.0, tilt)
	disc(c + Vector3(0, .005, .027), Vector3(across * .62, .01, across * .62), white, 16, 1.0, tilt)

## Cupboards under the pass and three small copper lamps over it, seen from both rooms.
func _pass() -> void:
	piece("Pass cupboards", func() -> void:
		wall(Vector3(-42.5, FLOOR, 26.0), Vector2(0, -1))
		cupboards(-3.05, 3.05, .4, 7, 1.12, 0.0, false)
		for x in [-1.8, 0.0, 1.8]:
			pipe([Vector3(x, 2.4, .06), Vector3(x, 2.28, .06)], .014, brass, 5)
			turn(Vector3(x, 2.08, .06), [Vector2(.17, 0), Vector2(.155, .08), Vector2(.09, .16), Vector2(.03, .2), Vector2(0, .2)], copper, 14)
			ball(Vector3(x, 2.09, .06), Vector3(.13, .1, .13), hexm(Palette.SUN, Palette.CREAM, .7), 8))
	bare("Pass shelf")
	piece("Pass shelf top", func() -> void:
		wall(Vector3(-42.5, 1.18, 26.05))
		puff(Vector3.ZERO, Vector3(6.24, .07, 1.0), worktop, S, .8))
	block(Vector3(-45.55, FLOOR, 25.58), Vector3(-39.45, 1.15, 26.0))

## Wooden beams and three round lamps over the island.
func _ceiling() -> void:
	piece("Ceiling beams", func() -> void:
		wall(Vector3(0, 0, 22.12))
		for x in [-49.6, -46.7, -40.3, -37.4]:
			soft(Vector3(x, 4.07, 0), Vector3(.24, .2, 7.66), wood, S, .4))
	piece("Island lamps", func() -> void:
		wall(Vector3(-44.0, 0, 22.8))
		for x in [-1.35, 0.0, 1.35]:
			pipe([Vector3(x, 4.16, 0), Vector3(x, 3.2, 0)], .014, brass, 5)
			turn(Vector3(x, 2.88, 0), [Vector2(.3, 0), Vector2(.305, .03), Vector2(.27, .13), Vector2(.17, .24), Vector2(.05, .32), Vector2(0, .34)], sea, 18)
			turn(Vector3(x, 2.88, 0), [Vector2(0, .1), Vector2(.17, .1), Vector2(.28, .012)], cream, 18, Vector3(0, 0, 0))
			ball(Vector3(x, 2.91, 0), Vector3(.19, .17, .19), hexm(Palette.SUN, Palette.CREAM, .72), 10))

## The food on the island: same places, real shapes instead of plain balls and drums.
func _food() -> void:
	var garlic := _fit("garlic", .11)
	for x in [-42.6, -42.72, -42.84]:
		dress(word_root("garlic", Vector3(x, 1.07, 23.0)), garlic)
	var tomato := _fit("tomato", .14)
	for x in [-43.8, -43.94, -44.08]:
		dress(word_root("tomato", Vector3(x, 1.08, 23.05)), tomato)
	var nest := drawn("pasta nest", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.02, 0))
		for k in 3:
			kit.ring(frame * Vector3(.004 * (k - 1), .012 + k * .016, .004 * k), Vector3(.155 - .02 * k, .032, .155 - .02 * k), hexm(Palette.SUN, Palette.CREAM, .5 - .1 * k), S, Vector3(.08 * (k - 1), k, 0), .35, 12))
	for x in [-44.5, -44.68, -44.86]:
		dress(word_root("pasta", Vector3(x, 1.04, 22.65)), nest)
	dress(word_root("cheese", Vector3(-45.5, 1.08, 22.7)), drawn("cheese wheel", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.06, 0))
		var rind := hexm(Palette.WOOD, Palette.SUN, .55)
		turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.17, 0), Vector2(.2, .025), Vector2(.2, .1), Vector2(.17, .125), Vector2(0, .125)], rind, 18)
		disc(Vector3(0, .127, 0), Vector3(.3, .006, .3), hexm(Palette.SUN, Palette.CREAM, .55), 18)))
	dress(word_root("oil", Vector3(-45.6, 1.145, 23.15)), drawn("oil bottle", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.125, 0))
		turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.05, 0), Vector2(.06, .02), Vector2(.06, .13), Vector2(.024, .19), Vector2(.024, .23), Vector2(0, .23)], hexm(Palette.SUN, Palette.LEAF_DARK, .4), 10)
		disc(Vector3(0, .24, 0), Vector3(.045, .035, .045), wood, 8)))
	var leaves := drawn("basil", func() -> void:
		frame = Transform3D.IDENTITY
		for k in 6:
			var a := k * TAU / 6
			kit.ball(Vector3(cos(a) * .035, .02 * (k % 3), sin(a) * .035), Vector3(.095, .05, .07), hexm(Palette.LEAF_DARK, Palette.LEAF, .2 * (k % 3)), S, Vector3(0, -a, .35), 7)
		kit.ball(Vector3(0, .04, 0), Vector3(.08, .06, .08), Palette.LEAF.to_html(false), S, Vector3.ZERO, 7))
	for at in [Vector3(-42.34, 1.22, 22.5), Vector3(-42.4, 1.26, 22.5), Vector3(-42.46, 1.22, 22.5)]:
		dress(word_root("basil", at), leaves)

## A shop good's model grown to `side` across, centred on the origin, in one finish (one draw).
func _fit(kind: String, side: float) -> ArrayMesh:
	var source: ArrayMesh = kit.model(kind)
	var box := source.get_aabb()
	var grow := side / maxf(box.size.x, box.size.z)
	kit.begin()
	for s in source.get_surface_count():
		var arrays := source.surface_get_arrays(s)
		var first: int = kit._v[S].size()
		for p in arrays[Mesh.ARRAY_VERTEX]:
			kit._v[S].append((p - box.get_center()) * grow)
		kit._n[S].append_array(arrays[Mesh.ARRAY_NORMAL])
		kit._c[S].append_array(arrays[Mesh.ARRAY_COLOR])
		for k in arrays[Mesh.ARRAY_INDEX]:
			kit._i[S].append(first + k)
	return kit.finish("Kitchen " + kind)

## Lamps for the light bake only (it hides them afterwards): the cooker and the oven corner.
func _lamps() -> void:
	for spec in [[Vector3(-43.5, 2.3, 21.0), 1.0, 6.0, "ffd498"], [Vector3(-38.0, 2.0, 22.4), .9, 5.0, "ffc58a"]]:
		var lamp := OmniLight3D.new()
		lamp.name = "Chef kitchen lamp"
		fin.root.add_child(lamp, true)
		lamp.owner = town
		lamp.position = spec[0]
		lamp.light_energy = spec[1]
		lamp.omni_range = spec[2] * 1.3
		lamp.light_color = Color(spec[3])
