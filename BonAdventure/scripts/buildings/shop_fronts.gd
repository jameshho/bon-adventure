extends "res://scripts/buildings/shop_fitout.gd"
## Friendlier outsides for the five big shops (24 Dec 2026, docs/evidence/shop-fronts-20261224), used
## once by each shop's step `calm_front`: one family with the bank, hospital and airport
## (seaside_fronts.gd). Tinted walls, whitewash posts and frames, a rounded sign board, scalloped
## awnings, a small entrance roof on round columns, display windows with a few goods, flower troughs,
## climbing flowers on the side walls. The old pieces are cut out of the merged meshes (sweep()).
## Nothing above the eaves, no solids (docs/evidence/town-checks/check_map_facades.gd), no new words.
## Drawing happens on a wall frame: x along the wall, y up, +z out of it (see wall()).
const Seaside := preload("res://scripts/buildings/seaside.gd")

## All colours in one matt surface, so a front never adds a draw.
class FrontKit extends ShopKit:
	func finish(title: String) -> ArrayMesh:
		for f in [1, 2]:
			var first: int = _v[0].size()
			_v[0].append_array(_v[f])
			_n[0].append_array(_n[f])
			_c[0].append_array(_c[f])
			for i in _i[f]:
				_i[0].append(first + i)
			_v[f] = PackedVector3Array()
			_n[f] = PackedVector3Array()
			_c[f] = PackedColorArray()
			_i[f] = PackedInt32Array()
		return super(title)

var holder: Node3D
var parts: Array[Node]
var snow := Palette.WHITEWASH.to_html(false)
var shade_white := hexm(Palette.WHITEWASH, Palette.STONE, .22)
var leaf_a := hexm(Palette.LEAF_DARK, Palette.LEAF, .12)
var leaf_b := hexm(Palette.LEAF_DARK, Palette.LEAF, .5)
var main_tint := ""
var pale := ""
var wall_tint := ""

func start(the_town: Node3D, facade: String, others: Array, main: String, light: String, wall_colour: String) -> void:
	town = the_town
	to_town = town.global_transform.affine_inverse()
	main_tint = main
	pale = light
	wall_tint = wall_colour
	kit = FrontKit.new()
	parts = [town.get_node(facade)]
	for path in others:
		parts.append(town.get_node(path))
	holder = Node3D.new()
	holder.name = "Shop front"
	parts[0].add_child(holder)
	holder.global_transform = town.global_transform

func draw(title: String, what: Callable) -> void:
	kit.begin()
	what.call()
	print("  ", title, ": ", kit.triangles())
	var view := MeshInstance3D.new()
	view.name = title
	view.mesh = kit.finish(title)
	holder.add_child(view)

## Cuts old pieces: boxes [x0, y0, z0, x1, y1, z1, colours] on the current wall frame.
func cut(zones: Array) -> void:
	var town_zones := []
	for z in zones:
		var box := (frame * AABB(Vector3(z[0], z[1], z[2]), Vector3(z[3] - z[0], z[4] - z[1], z[5] - z[2]))).abs()
		town_zones.append([box.position.x, box.position.y, box.position.z, box.end.x, box.end.y, box.end.z, z[6] if z.size() > 6 else ""])
	sweep(town_zones, parts)

func paint(rules: Dictionary, box := AABB()) -> void:
	var there := (frame * box).abs()
	var n := 0
	for part in parts:
		n += Seaside.paint_merged(town, part, rules, func(corners: PackedVector3Array) -> bool:
			return box.size == Vector3.ZERO or Array(corners).all(func(p): return there.has_point(p)), ["shell", "area", "room"])
	print("  painted corners: ", n)

# ------------------------------------------------------------------------------- the family's parts

## A flat whitewash post on the wall with a coloured foot and a small cap.
func post(x: float, high: float, wide := .44, out := .17, foot := "") -> void:
	plain(Vector3(x, high * .5 + .2, out * .5), Vector3(wide, high - .4, out), snow, M)
	soft(Vector3(x, .3, out * .5 + .03), Vector3(wide + .12, .6, out + .1), main_tint if foot == "" else foot, M, .35)
	soft(Vector3(x, high - .1, out * .5 + .03), Vector3(wide + .12, .2, out + .08), snow, M, .5)

## A square whitewash corner post round the old brown one; `at` in town coordinates.
func corner(at: Vector3, high: float) -> void:
	frame = Transform3D(Basis.IDENTITY, at)
	plain(Vector3(0, high * .5, 0), Vector3(.3, high, .3), snow, M)
	kit.cyl(frame * Vector3(0, .31, 0), Vector3(.56, .62, .56), main_tint, M, Vector3(0, PI / 4, 0), 4, .92)

## The foot of a wall: panels between a coloured skirting and a rounded cap.
func plinth(x0: float, x1: float, high := .62, step := 1.3) -> void:
	_rect(x0, x1, .0, high, .06, shade_white, M)
	_rect(x0, x1, .0, .14, .075, tone(shade_white, stone, .7), M)
	var n := maxi(1, roundi((x1 - x0) / step))
	for k in n:
		raised(lerpf(x0, x1, (k + .5) / n), (high + .14) * .5, .06, (x1 - x0) / n - .16, high - .3, .022, snow)
	plain(Vector3((x0 + x1) * .5, high + .03, .065), Vector3(x1 - x0, .1, .13), snow, M)

func awning(x0: float, x1: float, y1: float, y0: float, z0: float, z1: float, wide := .42) -> void:
	var count := roundi((x1 - x0) / wide)
	if count % 2 == 0: count += 1
	var w := (x1 - x0) / count
	var up := Vector3(0, z1 - z0, y1 - y0).normalized()
	var old := long_ones
	long_ones = false
	for k in count:
		var a := x0 + w * k
		var b := a + w
		var c: String = main_tint if k % 2 == 0 else snow
		_quad([Vector3(a, y1, z0), Vector3(b, y1, z0), Vector3(b, y0, z1), Vector3(a, y0, z1)], up, c, M)
		_quad([Vector3(a, y1 - .02, z0), Vector3(b, y1 - .02, z0), Vector3(b, y0 - .02, z1), Vector3(a, y0 - .02, z1)], -up, tone(c, iron, .18), M)
		for side in [1.0, -1.0]:
			_quad([Vector3(a, y0, z1), Vector3(b, y0, z1), Vector3(b, y0 - .13, z1), Vector3(b - w * .18, y0 - .21, z1), Vector3(a + w * .5, y0 - .24, z1), Vector3(a + w * .18, y0 - .21, z1), Vector3(a, y0 - .13, z1)], Vector3(0, 0, side), c, M)
	for x in [x0, x1]:
		for side in [1.0, -1.0]:
			_quad([Vector3(x, y1, z0), Vector3(x, y0, z1), Vector3(x, y0 - .13, z1), Vector3(x, y0 - .13, z0)], Vector3(side, 0, 0), main_tint, M)
	long_ones = old
	soft(Vector3((x0 + x1) * .5, y1 + .02, z0 + .02), Vector3(x1 - x0 + .1, .1, .1), snow, M, .7)

func pillar(at: Vector3, high: float, foot := "") -> void:
	disc(at + Vector3(0, high * .5, 0), Vector3(.27, high, .27), snow, 10)
	soft(at + Vector3(0, .25, 0), Vector3(.44, .5, .44), main_tint if foot == "" else foot, M, .4)
	soft(at + Vector3(0, high - .08, 0), Vector3(.42, .16, .42), snow, M, .5)

## A rounded entrance roof with a scalloped edge, on two round columns.
func porch(half: float, y: float, z0: float, z1: float, striped := true, thick := .34) -> void:
	var deep := z1 - z0
	soft(Vector3(0, y + thick * .5, (z0 + z1) * .5), Vector3(half * 2, thick, deep), main_tint, M, .4)
	plain(Vector3(0, y - .03, (z0 + z1) * .5 - .04), Vector3(half * 2 - .3, .08, deep - .22), snow, M)
	if striped:
		var count := roundi(half * 2 / .56) | 1
		var w := (half * 2 - .24) / count
		for k in count:
			var a := -half + .12 + w * k
			for side in [1.0, -1.0]:
				_quad([Vector3(a, y, z1 - .04), Vector3(a + w, y, z1 - .04), Vector3(a + w, y - .1, z1 - .04), Vector3(a + w * .82, y - .18, z1 - .04), Vector3(a + w * .5, y - .21, z1 - .04), Vector3(a + w * .18, y - .18, z1 - .04), Vector3(a, y - .1, z1 - .04)], Vector3(0, 0, side), main_tint if k % 2 else snow, M)
	for x in [-1.0, 1.0]:
		pillar(Vector3(x * (half - .3), 0, z1 - .32), y - .04)
		# Two round lamps under the roof.
		lump(Vector3(x * half * .42, y - .13, (z0 + z1) * .5), Vector3(.28, .18, .28), glow)

## A rounded sign board with a whitewash rim: its face at `z`.
func board(half: float, y0: float, y1: float, z: float, tint := "") -> void:
	var c := Vector3(0, (y0 + y1) * .5, 0)
	soft(c + Vector3(0, 0, z - .16), Vector3(half * 2 + .16, y1 - y0 + .14, .2), snow, M, .5)
	soft(c + Vector3(0, 0, z - .1), Vector3(half * 2, y1 - y0 - .02, .2), main_tint if tint == "" else tint, M, .5)

## A long rounded trough full of leaves and flowers.
func trough(x: float, long: float, z: float, blooms: Array, tint := "", deep := .52, high := .5) -> void:
	var pot := clay if tint == "" else tint
	soft(Vector3(x, high * .5, z), Vector3(long, high, deep), pot, M, .35)
	soft(Vector3(x, high - .03, z), Vector3(long + .08, .14, deep + .08), tone(pot, snow, .3), M, .5)
	leaves(x, long - .1, z, high + .1, deep, blooms)

## A round bloom: 12 triangles.
func bloom(c: Vector3, s: Vector3, tint: String) -> void:
	var verts := PackedVector3Array([Vector3(0, .5, 0), Vector3(0, -.5, 0)])
	for k in 6:
		verts.append(Vector3(cos(k * TAU / 6) * .5, 0, sin(k * TAU / 6) * .5))
	var norms := PackedVector3Array()
	var ids := PackedInt32Array()
	for k in 6:
		var mid := (verts[2 + k] + verts[2 + (k + 1) % 6]).normalized()
		kit._face(ids, verts, 0, 2 + k, 2 + (k + 1) % 6, mid + Vector3.UP)
		kit._face(ids, verts, 1, 2 + k, 2 + (k + 1) % 6, mid + Vector3.DOWN)
	for i in verts.size():
		norms.append(frame.basis * verts[i].normalized())
		verts[i] = frame.basis * (verts[i] * s)
	kit._emit(frame * c, Vector3.ZERO, verts, norms, ids, tint, M)

## A smooth clump of leaves: 24 triangles, 14 corners. `tilt` turns it on the wall.
func lump(c: Vector3, s: Vector3, tint: String, tilt := 0.0) -> void:
	var verts := PackedVector3Array([Vector3(0, .5, 0), Vector3(0, -.5, 0)])
	for y in [.2, -.24]:
		for k in 6:
			verts.append(Vector3(cos(k * TAU / 6) * .5, y, sin(k * TAU / 6) * .5))
	var ids := PackedInt32Array()
	for k in 6:
		var n := (k + 1) % 6
		var mid := (verts[2 + k] + verts[2 + n]) * Vector3(1, 0, 1)
		kit._face(ids, verts, 0, 2 + k, 2 + n, mid + Vector3.UP)
		kit._face(ids, verts, 1, 8 + k, 8 + n, mid + Vector3.DOWN)
		kit._face(ids, verts, 2 + k, 2 + n, 8 + n, mid)
		kit._face(ids, verts, 2 + k, 8 + n, 8 + k, mid)
	var norms := PackedVector3Array()
	var spin := frame.basis * Basis(Vector3(0, 0, 1), tilt)
	for i in verts.size():
		norms.append((spin * (verts[i] / s)).normalized())
		verts[i] = spin * (verts[i] * s)
	kit._emit(frame * c, Vector3.ZERO, verts, norms, ids, tint, M)

## One mesh for drawings that differ only by a few centimetres (same name, corners and colours): the
## others stretch it to their own size. Nothing visible moves; the scene file shrinks.
func share_drawings(top: Node) -> void:
	var first := {}
	var shared := 0
	for view: MeshInstance3D in top.find_children("Model", "MeshInstance3D", true, false) + top.find_children("*", "MeshInstance3D", true, false):
		if not view.mesh is ArrayMesh or view.mesh.get_surface_count() != 1 or not view.mesh.resource_name.begins_with("Shop "): continue
		var arrays: Array = view.mesh.surface_get_arrays(0)
		var key := [view.mesh.resource_name, arrays[Mesh.ARRAY_VERTEX].size(), arrays[Mesh.ARRAY_INDEX].size(), hash(arrays[Mesh.ARRAY_COLOR])]
		if not first.has(key):
			first[key] = view.mesh
			continue
		var from: AABB = first[key].get_aabb()
		var to: AABB = view.mesh.get_aabb()
		if view.mesh == first[key] or view.get_child_count() > 0: continue
		var by := to.size / from.size
		if by.x > 1.12 or by.x < .89 or by.y > 1.12 or by.y < .89 or by.z > 1.12 or by.z < .89: continue
		view.transform = view.transform * Transform3D(Basis.from_scale(by), to.position - from.position * by)
		view.mesh = first[key]
		shared += 1
	print("  drawings shared: ", shared)

func leaves(x: float, long: float, z: float, y: float, deep: float, blooms: Array, puffs := 0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = roundi(absf(x) * 100) + 7
	var n := puffs if puffs else roundi(long / .54)
	for k in n:
		var at := Vector3(x - long * .5 + long * (k + .5) / n, y + rng.randf_range(-.02, .05), z + rng.randf_range(-.03, .03))
		lump(at, Vector3(long / n + .2, .42, deep + .04), [leaf_a, leaf_b, leaf_a][k % 3], rng.randf_range(-.15, .15))
	for k in (n + 1):
		var at := Vector3(x - long * .5 + long * (k + .5) / (n + 1), y + rng.randf_range(.12, .22), z + (.17 if k % 2 else -.02) * deep * 2.0 + rng.randf_range(-.03, .03))
		if k % 2: at.y -= .08
		bloom(at, Vector3(.17, .15, .17), blooms[k % blooms.size()])
		
## A display window: a deep whitewash frame round the warm pane, its goods standing on the shelf.
func display(x: float, w: float, y0: float, y1: float, goods: Callable, bars := 0) -> void:
	var out := .5
	var z := .16
	for side in [-1.0, 1.0]:
		soft(Vector3(x + side * w * .5, (y0 + y1) * .5, out * .5 + .02), Vector3(.14, y1 - y0 + .1, out), snow, M, .4)
	soft(Vector3(x, y1, out * .5 + .02), Vector3(w + .14, .14, out), snow, M, .4)
	soft(Vector3(x, y0 - .02, out * .5 + .06), Vector3(w + .3, .16, out + .1), snow, M, .5)
	# The lit back: two soft arches of light.
	for s in [-1.0, 1.0]:
		_dot(Vector3(x + s * w * .24, y0 + (y1 - y0) * .52, z + .032), w * .2, hexm(Palette.SUN, Palette.WHITEWASH, .82), 14)
	for k in bars:
		plain(Vector3(x - w * .5 + w * (k + 1) / (bars + 1), (y0 + y1) * .5, out - .02), Vector3(.05, y1 - y0, .05), snow, M)
	var old := frame
	frame = frame * Transform3D(Basis.IDENTITY, Vector3(x, y0 + .06, .36))
	goods.call()
	frame = old

## The wall outside, one tint, leaving out `holes` [x0, x1, y0, y1].
func skin(x0: float, x1: float, y0: float, y1: float, holes := [], z := .012) -> void:
	var cuts := [x0, x1]
	for h in holes:
		cuts.append_array([h[0], h[1]])
	cuts.sort()
	for k in cuts.size() - 1:
		var a: float = cuts[k]
		var b: float = cuts[k + 1]
		if b - a < .01: continue
		var hole = null
		for h in holes:
			if h[0] < (a + b) * .5 and h[1] > (a + b) * .5: hole = h
		if hole == null:
			_rect(a, b, y0, y1, z, wall_tint, M)
		else:
			_rect(a, b, y0, hole[2], z, wall_tint, M)
			_rect(a, b, hole[3], y1, z, wall_tint, M)

## A framed side window: whitewash frame, sill, and a flower box in the shop's colour.
func side_window(x: float, w: float, y0: float, y1: float, blooms: Array, box := true) -> void:
	for side in [-1.0, 1.0]:
		raised(x + side * (w * .5 + .02), (y0 + y1) * .5, .0, .15, y1 - y0 + .16, .12, snow, .02)
	raised(x, y1 + .02, .0, w + .3, .15, .13, snow, .02)
	rail(x - w * .5 - .18, x + w * .5 + .18, y0 - .03, .12, .0, .2, snow, true)
	if box:
		raised(x, y0 - .25, 0, w - .1, .3, .3, main_tint, .05)
		leaves(x, w - .2, .17, y0 - .05, .28, blooms, 3)

## White lattice with a climbing plant.
func climber(x: float, w: float, high: float, blooms: Array, salt := 0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31 + salt
	var y0 := .8
	for k in 4:
		_rect(x - w * .5 + w * k / 3.0 - .03, x - w * .5 + w * k / 3.0 + .03, .68, high, .05, snow, M)
	for k in 6:
		var y := lerpf(y0, high - .08, k / 5.0)
		_rect(x - w * .5 - .08, x + w * .5 + .08, y - .03, y + .03, .056, snow, M)
	for k in 8:
		var t := k / 7.0
		var at := Vector3(x + sin(k * 2.4 + salt) * w * (.27 - .08 * t), lerpf(.55, high - .1, t), .12)
		var s := rng.randf_range(.5, .72) * (1.0 - .3 * t)
		lump(at, Vector3(s * 1.6, s * 1.45, .34), [leaf_a, leaf_b, leaf_a][k % 3], rng.randf_range(-.6, .6))
		if k > 0:
			for j in 1 + k % 2:
				bloom(at + Vector3(rng.randf_range(-.22, .22), rng.randf_range(-.18, .2), .14), Vector3(.17, .17, .12), blooms[(k + j) % blooms.size()])

## The pane behind a display: a warm lit wall instead of grey glass (glass_window.gd, opaque).
func warm_panes(tint: String) -> void:
	var panes: Array = parts[0].find_children("*", "Node3D", true, false).filter(func(n): return n.get_script() and str(n.get_script().resource_path).ends_with("glass_window.gd"))
	for node in panes:
		node.transparency = 0.0
		node.tint = Color(tint)

## Old sign panels and bands that the new walls and boards cover: their drawing goes, word and pick stay.
func covered(paths: Array) -> void:
	for path in paths:
		var node := town.get_node(path)
		for view: MeshInstance3D in ([node] if node is MeshInstance3D else []) + node.find_children("*", "MeshInstance3D", true, false):
			view.mesh = NOTHING

func flower_boxes_out() -> void:
	for node in parts[0].find_children("Flower*", "Node3D", true, false) + parts[0].find_children("@Node3D@*", "Node3D", true, false):
		if not is_instance_valid(node) or node.is_queued_for_deletion(): continue
		for view: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			if not view.has_meta("baked_merge") and view.mesh is SphereMesh or view.mesh and view.mesh.get_faces().size() > 9000:
				if view.get_children().is_empty():
					view.get_parent().remove_child(view)
					view.queue_free()
				else:
					view.mesh = NOTHING

func lettering(name: String) -> Label3D:
	return parts[0].get_node(name) as Label3D

# ------------------------------------------------------------------------------- goods in the windows

func set_tv(x: float, w: float) -> void:
	soft(Vector3(x, .2 + w * .3, 0), Vector3(w, w * .6, .09), iron, M, .4)
	_rect(x - w * .5 + .05, x + w * .5 - .05, .25, .15 + w * .6, .05, hexm(Palette.accent("sky", 0), Palette.WHITEWASH, .2), M)
	_quad([Vector3(x - w * .5 + .05, .25, .055), Vector3(x + w * .5 - .05, .25, .055), Vector3(x + w * .5 - .05, .15 + w * .3, .055), Vector3(x, .15 + w * .46, .055), Vector3(x - w * .5 + .05, .15 + w * .26, .055)], Vector3(0, 0, 1), sea, M)
	_dot(Vector3(x + w * .22, .1 + w * .5, .055), w * .06, butter, 10)
	disc(Vector3(x, .12, 0), Vector3(.09, .2, .09), iron, 8)
	soft(Vector3(x, .03, 0), Vector3(w * .45, .06, .2), iron, M, .5)

func speaker(x: float, h: float, tint: String) -> void:
	soft(Vector3(x, h * .5, 0), Vector3(h * .55, h, .22), tint, M, .4)
	for k in 2:
		_dot(Vector3(x, h * (.32 + .4 * k), .115), h * (.19 - .06 * k), iron, 12)
		_dot(Vector3(x, h * (.32 + .4 * k), .12), h * (.09 - .03 * k), snow, 10)

func round_ball(at: Vector3, d: float, tint: String, band: String) -> void:
	ball(at + Vector3(0, d * .5, 0), Vector3(d, d, d), tint, 9)
	disc(at + Vector3(0, d * .5, 0), Vector3(d * 1.02, d * .06, d * 1.02), band, 14, 1.0, Vector3(.5, 0, .5))

func dress_form(x: float, tint: String, skirt: String) -> void:
	disc(Vector3(x, .03, 0), Vector3(.36, .05, .3), oak, 10)
	disc(Vector3(x, .4, 0), Vector3(.05, .8, .05), oak, 6)
	turn(Vector3(x, .5, 0), [Vector2(.3, 0), Vector2(.31, .04), Vector2(.14, .55), Vector2(.13, .6)], skirt, 8)
	turn(Vector3(x, 1.08, 0), [Vector2(.13, 0), Vector2(.19, .22), Vector2(.2, .4), Vector2(.12, .52), Vector2(.06, .55), Vector2(.05, .66), Vector2(0, .67)], tint, 8)
	disc(Vector3(x, 1.1, 0), Vector3(.3, .06, .3), brass, 8)

func box_gift(x: float, s: float, tint: String, band: String) -> void:
	soft(Vector3(x, s * .4, .02), Vector3(s, s * .8, .3), tint, M, .3)
	plain(Vector3(x, s * .4, .02), Vector3(s * .2, s * .82, .31), band, M)

func shirt(x: float, y: float, s: float, tint: String, line: String) -> void:
	_quad([Vector3(x - s * .3, y, .0), Vector3(x + s * .3, y, .0), Vector3(x + s * .3, y + s * .8, .0), Vector3(x - s * .3, y + s * .8, .0)], Vector3(0, 0, 1), tint, M)
	for d in [-1.0, 1.0]:
		var p := [Vector3(x + d * s * .3, y + s * .8, 0), Vector3(x + d * s * .58, y + s * .58, 0), Vector3(x + d * s * .46, y + s * .4, 0), Vector3(x + d * s * .3, y + s * .52, 0)]
		_quad(p, Vector3(0, 0, 1), tone(tint, iron, .1), M)
	_rect(x - s * .3, x + s * .3, y + s * .3, y + s * .42, .005, line, M)

# ------------------------------------------------------------------------------- the four smaller shops

## The part three of the shops share. `half` = half the front, `wx`, `ww` = window middle and width.
func small_front(half: float, eaves: float, wx: float, ww: float, blooms: Array, goods: Array, bars: int) -> void:
	var tints := "2a6aa8,3d93d6,24538f,fbf5ea,b97e4a,6b5a44,c9b79c,2f8a3a,52b046,b44a6a,e07a96"
	cut([[-half - .1, -.01, -.06, -2.07, eaves + .02, 1.5, tints], [2.07, -.01, -.06, half + .1, eaves + .02, 1.5, tints], [-2.4, 3.2, .02, 2.4, eaves + .02, 1.6, tints]])
	flower_boxes_out()
	draw("Front walls", func() -> void:
		for s in [-1.0, 1.0]:
			post(s * (half - .23), eaves, .46, .22)
			post(s * 2.17, 3.36 if eaves < 5 else 4.1, .3, .13)
			var a: float = 2.32 if s > 0 else -half + .46
			plinth(a, a + half - .46 - 2.32))
	for s in [-1.0, 1.0]:
		var i := 0 if s < 0 else 1
		draw("Display window %d" % (i + 1), func() -> void:
			display(s * wx, ww, 1.0, 3.3, goods[i], bars)
			awning(s * wx - ww * .5 - .16, s * wx + ww * .5 + .16, 3.78, 3.44, .1, 1.12)
			trough(s * wx, ww - .1, .46 if ww < 3 else .42, blooms, "", .5, .5))

func electronics(the_town: Node3D) -> void:
	start(the_town, "Map facades/ELECTRONICS", ["Buildings/ElectronicsStore"], Palette.COBALT.to_html(false), sky, hexm(Palette.SKY_WALL, Palette.WHITEWASH, .32))
	wall(Vector3(124.87, 0, 137), Vector2(-1, 0))
	var flowers := [snow, butter, hexm(Palette.CORAL_LIGHT, Palette.WHITEWASH, .15)]
	small_front(5.76, 5.3, 3.875, 2.62, flowers, [
		func() -> void:
			set_tv(-.45, 1.3)
			speaker(.62, .62, cobalt)
			round_ball(Vector3(.98, 0, 0), .22, rose, snow),
		func() -> void:
			speaker(-.92, .8, cobalt)
			set_tv(.38, 1.25)
			disc(Vector3(-.45, .16, .05), Vector3(.2, .32, .2), sea, 12)], 0)
	_small_finish()
	draw("Entrance", func() -> void:
		board(4.36, 4.28, 5.22, .42)
		porch(2.3, 3.42, .0, 1.5))
	lettering("Facade lettering").modulate = Palette.WHITEWASH
	low_sides(Vector3(133.03, 0, 137), 7.8, 5.84, 5.24, [-3.42, 3.36], 2.16, [2.08, 3.66], flowers)
	back_wall(Vector3(140.78, 0, 137), Vector2(1, 0), 5.7, 5.24)
	corners([[125.09, 131.07], [140.91, 131.07], [125.09, 142.93], [140.91, 142.93]], 5.31)
	share_drawings(town.get_node("Buildings/ElectronicsStore"))
	covered(["Buildings/ElectronicsStore/ShopSignPanel", "Buildings/ElectronicsStore/Fascia"])

func clothing(the_town: Node3D) -> void:
	start(the_town, "Map facades/CLOTHING", ["Buildings/ClothingStore"], hexm(Palette.accent("rose", 2), Palette.CORAL, .12), rose_light, hexm(Palette.PIG, Palette.WHITEWASH, .5))
	wall(Vector3(-128.97, 0, 164), Vector2(1, 0))
	var flowers := [snow, rose_light, hexm(Palette.accent("rose", 1), Palette.WHITEWASH, .1)]
	small_front(5.6, 5.25, 3.8, 2.46, flowers, [
		func() -> void:
			dress_form(-.55, rose, rose_light)
			dress_form(.3, sea_light, sea)
			box_gift(.92, .42, butter, snow),
		func() -> void:
			box_gift(-.86, .5, sea_light, snow)
			dress_form(-.2, butter, rose)
			dress_form(.65, cobalt, sky)], 0)
	_small_finish()
	var glass: Node3D = town.get_node("Buildings/ClothingStore/Door transom")
	glass.frame_accent = ""
	draw("Entrance", func() -> void:
		board(4.25, 4.24, 5.16, .42)
		_arch_roof(2.2, 3.2, .0, 1.2))
	lettering("Facade lettering").modulate = Palette.WHITEWASH
	low_sides(Vector3(-137.0, 0, 164), 7.6, 5.69, 5.2, [-3.34, 3.34], 2.13, [2.08, 3.66], flowers)
	back_wall(Vector3(-144.68, 0, 164), Vector2(-1, 0), 5.55, 5.2)
	corners([[-129.19, 158.22], [-144.81, 158.22], [-129.19, 169.78], [-144.81, 169.78]], 5.26)
	share_drawings(town.get_node("Buildings/ClothingStore"))
	covered(["Buildings/ClothingStore/ShopSignPanel", "Buildings/ClothingStore/Fascia"])

func sports(the_town: Node3D) -> void:
	start(the_town, "Map facades/SPORTS", ["Buildings/SportsStore"], hexm(Palette.accent("meadow", 2), Palette.INK_SOFT, .08), sage_light, hexm(Palette.accent("meadow", 0), Palette.WHITEWASH, .5))
	wall(Vector3(96, 0, 229.75), Vector2(0, -1))
	var flowers := [snow, butter, hexm(Palette.CORAL_LIGHT, Palette.SUN, .3)]
	small_front(6.85, 4.6, 4.425, 3.7, flowers, [
		func() -> void:
			round_ball(Vector3(-1.35, 0, 0), .62, clay, iron)
			round_ball(Vector3(-.7, 0, .06), .4, snow, cobalt)
			shirt(.15, .72, 1.05, cobalt, snow)
			disc(Vector3(.15, .36, 0), Vector3(.05, .75, .05), oak, 6)
			disc(Vector3(.15, .03, 0), Vector3(.4, .06, .3), oak, 10)
			_board_up(1.15, clay)
			_board_up(1.5, sea),
		func() -> void:
			_board_up(-1.5, butter)
			_board_up(-1.15, cobalt)
			shirt(-.15, .72, 1.05, clay, snow)
			disc(Vector3(-.15, .36, 0), Vector3(.05, .75, .05), oak, 6)
			disc(Vector3(-.15, .03, 0), Vector3(.4, .06, .3), oak, 10)
			round_ball(Vector3(.62, 0, 0), .5, butter, sea)
			round_ball(Vector3(1.3, 0, .02), .66, snow, iron)], 0)
	_small_finish()
	draw("Entrance", func() -> void:
		porch(2.35, 3.5, .0, 1.5)
		rail(-6.75, 6.75, 4.5, .2, .0, .2, snow))
	lettering("Facade lettering").modulate = Palette.WHITEWASH
	for side in [[Vector3(88.91, 0, 242), Vector2(-1, 0)], [Vector3(103.09, 0, 242), Vector2(1, 0)]]:
		long_side(side[0], side[1], 12.0, 4.6, [-6.0, 0.0, 6.0], 1.6, [2.95, 3.65], flowers, [-3.0, 3.0, 9.4])
	back_wall(Vector3(96, 0, 254.09), Vector2(0, 1), 6.95, 4.6)
	corners([[88.97, 229.97], [88.97, 254.03], [103.03, 229.97], [103.03, 254.03]], 4.64)
	hedges(town.get_node("RelocatedSites/Sports"), flowers)
	share_drawings(town.get_node("Buildings/SportsStore"))
	covered(["Buildings/SportsStore/SignBoard_19"])

func furniture(the_town: Node3D) -> void:
	start(the_town, "Map facades/FURNITURE", ["Buildings/FurnitureStore"], hexm(Palette.INK, Palette.INK_SOFT, .3), sea_light, hexm(Palette.MINT, Palette.WHITEWASH, .5))
	wall(Vector3(126, 0, 227.41), Vector2(0, -1))
	var flowers := [snow, butter, rose_light]
	var store := town.get_node("Buildings/FurnitureStore/Interior")
	cut([[-12.2, .05, .06, -10.7, 4.52, .16, ""], [10.7, .05, .06, 12.2, 4.52, .16, ""], [-10.3, -.01, .05, -2.5, .64, .7, ""], [2.5, -.01, .05, 10.3, .64, .7, ""]])
	flower_boxes_out()
	var n := 0
	for node in store.get_children():
		if (node.name.begins_with("Window mullion") or node.name.begins_with("Window sill cap") or node.name.begins_with("Door post") or node.name.begins_with("Door header") or node.name.begins_with("@Node3D")):
			n += Seaside.paint_pieces(node, {"33454d": Palette.WHITEWASH, "16536a": Palette.WHITEWASH} if _low(node) else {})
	print("  shopfront bars painted: ", n)
	draw("Shop front", func() -> void:
		for s in [-1.0, 1.0]:
			post(s * 11.45, 4.4, 1.0, .24)
			awning(s * 6.55 - 4.3, s * 6.55 + 4.3, 4.3, 3.92, .08, 1.0, .72)
			for k in 2:
				trough(s * (4.5 + k * 3.9), 3.5, .4, flowers)
		porch(2.35, 3.72, .0, 1.7)
		wall(Vector3(126, 0, 227.12), Vector2(0, -1))
		soft(Vector3(0, 5.0, .02), Vector3(6.4, .8, .1), snow, M, .5)
		soft(Vector3(0, 5.0, .05), Vector3(6.2, .64, .1), main_tint, M, .5))
	var label: Label3D = town.get_node("Buildings/FurnitureStore/Section88")
	label.global_position = town.to_global(Vector3(126, 5.0, 227.12 - .115))
	label.pixel_size *= 1.35
	for side in [[Vector3(113.91, 0, 240.5), Vector2(-1, 0)], [Vector3(138.09, 0, 240.5), Vector2(1, 0)]]:
		long_side(side[0], side[1], 13.0, 4.55, [-6.5, 0.0, 6.5], 2.0, [3.05, 3.75], flowers, [-3.25, 3.25])
	back_wall(Vector3(126, 0, 253.59), Vector2(0, 1), 12.0, 4.55)
	share_drawings(town.get_node("Buildings/FurnitureStore"))
	corners([[113.78, 227.28], [113.8, 253.72], [138.2, 227.28], [138.2, 253.72]], 4.6)

func _low(node: Node3D) -> bool:
	return absf(town_at(node).z - 227.3) < .5 and town_at(node).y < 3.8

func supermarket(the_town: Node3D) -> void:
	start(the_town, "Map facades/SUPERMARKET", ["RelocatedSites/Supermarket"], Palette.COBALT.to_html(false), sky, hexm(Palette.BUTTER_WALL, Palette.WHITEWASH, .5))
	wall(Vector3(-132.75, 0, 126), Vector2(1, 0))
	var flowers := [snow, butter, hexm(Palette.CORAL_LIGHT, Palette.WHITEWASH, .1)]
	# Posts, canopy board, blue band, yellow line, old sign bars, corner piers, trolley shelter.
	cut([[-3.8, -.01, -.2, 3.8, 4.0, 1.6, "e8b04b,f2e6cf,f6e7cc"], [-13.1, 4.0, .5, 13.1, 5.75, .9, "2a6aa8"], [-13.1, 4.0, .5, 13.1, 4.25, .9, "e8b04b"],
		[-13.1, -.01, -.05, -12.2, 4.12, .3, "f2e6cf"], [12.2, -.01, -.05, 13.1, 4.12, .3, "f2e6cf"], [-13.1, -.01, .0, 13.1, .64, .3, "c9b79c"],
		[4.2, -.01, .3, 9.1, 2.95, 1.9, "33454d,2a6aa8"], [-13.1, 4.2, -.1, 13.1, 5.62, .2, "f2e6cf"]])
	for path in ["Storefront window", "Storefront window 2"]:
		town.get_node("RelocatedSites/Supermarket/" + path).frame_accent = ""
	paint({"2a6aa8": Palette.WHITEWASH}, AABB(Vector3(-3.1, -.1, -.3), Vector3(6.2, 3.5, .5)))
	paint({"e8b04b": Palette.BUTTER_WALL}, AABB(Vector3(-11, 4.3, .7), Vector3(3, 1.4, .3)))
	draw("Shop front", func() -> void:
		for s in [-1.0, 1.0]:
			post(s * 12.65, 4.06, .7, .5)
			awning(s * 8.0 - 4.3, s * 8.0 + 4.3, 4.1, 3.72, .62, 1.62, .72)
			plinth(minf(s * 3.4, s * 12.3), maxf(s * 3.4, s * 12.3), .62, 1.8)
		# The long rounded sign board under the eaves.
		soft(Vector3(0, 4.92, .5), Vector3(25.7, 1.56, .5), snow, M, .35)
		plain(Vector3(0, 4.92, .56), Vector3(25.45, 1.36, .46), main_tint, M)
		porch(3.6, 3.62, .0, 1.46, true, .5)
		# Rods and a frame for the small market sign.
		for x in [1.35, 2.65]:
			plain(Vector3(x, 3.14, .74), Vector3(.03, 1.02, .03), brass, M)
		plain(Vector3(2.0, 2.4, .72), Vector3(1.62, .62, .045), oak, M))
	draw("Trolley shelter", func() -> void:
		for x in [4.45, 8.85]:
			for z in [.5, 1.55]:
				disc(Vector3(x, 1.3, z), Vector3(.1, 2.6, .1), snow, 6)
				plain(Vector3(x, .12, z), Vector3(.2, .24, .2), main_tint, M)
		soft(Vector3(6.65, 2.92, 1.0), Vector3(5.0, .16, 1.5), main_tint, M, .6)
		plain(Vector3(6.65, 2.7, 1.7), Vector3(2.6, .5, .1), snow, M)
		plain(Vector3(6.65, 2.7, 1.735), Vector3(2.46, .38, .1), main_tint, M))
	draw("Fruit stand", func() -> void: _fruit_stand(-4.6, 1.9))
	var label := lettering("Facade lettering")
	label.global_position = town.to_global(Vector3(-131.94, 4.92, 126.0))
	label.modulate = Palette.WHITEWASH
	var entry := lettering("Facade lettering2")
	entry.global_position = town.to_global(Vector3(-132.75 + 1.475, 3.88, 126.0))
	entry.modulate = Palette.WHITEWASH
	entry.set_meta("sign_board", Color(main_tint))
	lettering("Facade lettering3").global_position = town.to_global(Vector3(-132.75 + 1.8, 2.7, 119.35))
	for side in [[Vector3(-146, 0, 112.94), Vector2(0, -1)], [Vector3(-146, 0, 139.06), Vector2(0, 1)]]:
		long_side(side[0], side[1], 13.0, 5.6, [-7.5, 0.0, 7.5], 1.8, [3.9, 4.7], flowers, [-3.75], false)
	wall(Vector3(-159.06, 0, 126), Vector2(-1, 0))
	cut([[-13.2, 3.4, -.03, 13.2, 3.72, .1, "a9d8f5"]])
	paint({"2f8a3a": Palette.WHITEWASH, "2b3338": Color("86aabb")}, AABB(Vector3(-13.2, 2.8, -.1), Vector3(26.4, 2.6, .5)))
	paint({"f2e6cf": Color(wall_tint), "c9b79c": Color(shade_white)}, AABB(Vector3(-13.2, -.1, -.1), Vector3(26.4, 6.0, .5)))
	corners([[-132.82, 112.82], [-159.18, 112.82], [-132.82, 139.18], [-159.18, 139.18]], 5.85)
	hedges(town.get_node("RelocatedSites/Supermarket"), flowers)
	covered(["RelocatedSites/Supermarket/Supermarket sign panel"])
	for path in ["Entrance pot", "Entrance pot2"]:
		redo(town.get_node("RelocatedSites/Supermarket/" + path), "entrance pot", func(s: Vector3) -> void:
			var r := s.x * .5
			turn(Vector3.ZERO, [Vector2(0, 0), Vector2(r * .68, 0), Vector2(r * .9, s.y * .8), Vector2(r, s.y * .82), Vector2(r, s.y), Vector2(0, s.y * .93)], clay, 9))

# ------------------------------------------------------------------------------- shared by the shops

func _small_finish() -> void:
	paint({"f2e6cf": Color(wall_tint)}, AABB(Vector3(-7.1, -.1, -.2), Vector3(14.2, 5.5, .4)))
	var white := {}
	for old in ["2a6aa8", "2f8a3a", "b44a6a"]:
		white[old] = Palette.WHITEWASH
	paint(white, AABB(Vector3(-2.2, -.1, -.6), Vector3(4.4, 4.4, .7)))
	warm_panes("fff7e2")

func corners(spots: Array, high: float) -> void:
	draw("Corner posts", func() -> void:
		for s in spots:
			corner(Vector3(s[0], 0, s[1]), high))

## Long sides with low windows (electronics, clothing): a tint skin round the panes, framed windows
## with flower boxes and a climbing plant between them.
func low_sides(c: Vector3, half_x: float, half_z: float, eaves: float, windows: Array, ww: float, wy: Array, blooms: Array) -> void:
	for s in [-1.0, 1.0]:
		wall(Vector3(c.x, 0, c.z + s * half_z), Vector2(0, s))
		paint({"c9b79c": Color(shade_white)}, AABB(Vector3(-half_x - .3, -.1, -.1), Vector3(half_x * 2 + .6, .8, .5)))
		draw("Side wall", func() -> void:
			var holes := []
			for x in windows:
				holes.append([x * s - ww * .5, x * s + ww * .5, wy[0], wy[1]])
			skin(-half_x, half_x, .6, eaves, holes)
			plain(Vector3(0, .64, .08), Vector3(half_x * 2, .1, .16), snow, M)
			plain(Vector3(0, eaves - .1, .045), Vector3(half_x * 2, .16, .09), snow, M)
			for h in holes:
				side_window((h[0] + h[1]) * .5, ww, wy[0], wy[1], blooms)
			climber(0, 1.7, 3.5, blooms, 3))

## Long sides with high windows (supermarket, sports, furniture): the old frames and stripe go.
func long_side(at: Vector3, facing: Vector2, half: float, eaves: float, windows: Array, ww: float, wy: Array, blooms: Array, climbers: Array, walls_are_boxes := true) -> void:
	wall(at, facing)
	cut([[-half - .3, .4, -.03, half + .3, eaves - .02, .4, "fbf5ea,2f8a3a,16536a,a9d8f5,bfe6a3,b2ecdf"], [-half + .3, .4, -.03, half - .3, eaves - .02, .05, "c9b79c"],
		[-half - .2, -.01, -.12, half + .2, .64, .12, "c9b79c,b97e4a"]])
	paint({"2b3338": Color("86aabb")}, AABB(Vector3(-half, 2.5, -.1), Vector3(half * 2, 2.5, .4)))
	paint({"f2e6cf": Color(wall_tint), "c9b79c": Color(shade_white), "b97e4a": Color(shade_white)}, AABB(Vector3(-half - .3, -.1, -.1), Vector3(half * 2 + .6, eaves + .4, .4)))
	draw("Side wall", func() -> void:
		_rect(-half, half, 0, .62, .06, shade_white, M)
		if walls_are_boxes:
			skin(-half, half, .6, eaves)
		plain(Vector3(0, .64, .08), Vector3(half * 2, .1, .16), snow, M)
		plain(Vector3(0, eaves - .08, .045), Vector3(half * 2, .16, .09), snow, M)
		for x in windows:
			side_window(x, ww, wy[0], wy[1], blooms)
		for x in climbers:
			climber(x, 1.7, minf(3.6, eaves - .8), blooms, roundi(x * 3)))

func back_wall(at: Vector3, facing: Vector2, half: float, eaves: float) -> void:
	wall(at, facing)
	paint({"c9b79c": Color(shade_white), "2b3338": Color("86aabb")}, AABB(Vector3(-half - .3, -.1, -.2), Vector3(half * 2 + .6, eaves + .2, .5)))
	var white := {}
	for old in ["2a6aa8", "2f8a3a", "b44a6a", "16536a"]:
		white[old] = Palette.WHITEWASH
	paint(white, AABB(Vector3(-half, 2.7, -.1), Vector3(half * 2, eaves - 2.7, .4)))
	draw("Back wall", func() -> void: skin(-half, half, .6, eaves))

## A half-barrel entrance roof in stripes on two columns.
func _arch_roof(half: float, y: float, z0: float, z1: float) -> void:
	var rise := .36
	var radius := (half * half + rise * rise) / (2.0 * rise)
	var turn_by := asin(half / radius)
	var deep := z1 - z0
	for k in 9:
		var a := -turn_by + 2.0 * turn_by * (k + .5) / 9
		var at := Vector3(sin(a) * radius, y + rise + cos(a) * radius - radius, (z0 + z1) * .5)
		soft(at, Vector3(2.0 * radius * tan(turn_by / 9) + .03, .15, deep), snow if k % 2 else main_tint, M, .3, Vector3(0, 0, -a))
	# The filled front of the arch.
	var points := []
	for k in 11:
		var a := -turn_by + 2.0 * turn_by * k / 10.0
		points.append(Vector3(sin(a) * (radius - .05), y + rise + cos(a) * (radius - .05) - radius, z1 - .1))
	_quad(points, Vector3(0, 0, 1), pale, M)
	soft(Vector3(0, y - .02, z1 - .1), Vector3(half * 2 - .1, .2, .18), snow, M, .4)
	for x in [-1.0, 1.0]:
		soft(Vector3(x * (half - .12), y - .02, (z0 + z1) * .5), Vector3(.18, .2, deep - .1), snow, M, .4)
		pillar(Vector3(x * (half - .28), 0, z1 - .3), y - .08)
		lump(Vector3(x * half * .42, y - .08, (z0 + z1) * .5), Vector3(.28, .2, .28), glow)

## A surf or snow board standing up.
func _board_up(x: float, tint: String) -> void:
	soft(Vector3(x, .86, -.04), Vector3(.28, 1.7, .06), tint, M, .95)
	_rect(x - .03, x + .03, .3, 1.42, .0, snow, M)

## A stepped wooden stand with fruit under the shop window.
func _fruit_stand(x: float, w: float) -> void:
	for k in 2:
		var y := .3 + k * .32
		var z := .98 - k * .42
		plain(Vector3(x, y * .5, z), Vector3(w, y, .42), oak, M)
		plain(Vector3(x, y + .1, z), Vector3(w + .04, .22, .46), wood, M)
		for j in 3:
			var c := x - w / 3.0 + j * w / 3.0
			var tint: String = [[hexm(Palette.CORAL, Palette.TERRACOTTA, .2), leaf_b, butter], [hexm(Palette.SUN, Palette.CORAL, .45), hexm(Palette.CORAL, Palette.accent("rose", 2), .3), leaf_a]][k][j]
			for i in 4:
				lump(Vector3(c - .13 + (i % 2) * .26 + (.05 if i > 1 else -.04), y + .24 + .03 * (i / 2), z + (.1 if i < 2 else -.08)), Vector3(.28, .26, .24), tone(tint, snow, .08 * (i % 3)))

## The square hedges become low rounded ones in a trough with flowers (own_look, bush_species.gd).
func hedges(from: Node, blooms: Array) -> void:
	var mesh: ArrayMesh = null
	for node in from.get_children():
		if not str(node.name).begins_with("Trimmed hedge"): continue
		if mesh == null:
			frame = Transform3D.IDENTITY
			kit.begin()
			trough(0, node.length - .1, 0, blooms, "", .54, .42)
			mesh = kit.finish("Flower hedge")
		node.own_look = mesh
