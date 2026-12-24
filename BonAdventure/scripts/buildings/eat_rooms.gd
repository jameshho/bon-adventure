extends "res://scripts/buildings/chef_kitchen.gd"
## Shared parts of the four rooms to eat in, redrawn 23 Dec 2026 (docs/evidence/eat-20261223):
## alta_dining.gd, burger_room.gd, taqueria_room.gd and cafe_room.gd each extend this file and are
## one bake step of their building's own script. It adds to the chef kitchen's drawing helpers:
## - cut(): takes old furniture out of the merged meshes by colour and place;
## - bare_in(): empties old plain boxes (the node, its body and its metadata stay);
## - tint(): gives meshes that stay new colours, copies keep sharing one mesh;
## - furniture used by more than one room (floors, wall boards, plants, tables, lamps, pictures).
## Word objects keep their node, place, pick area and body; they only get another mesh.
## Positions are TOWN coordinates (+X west, +Z north).

## Inner faces of the room: triangles pressed against them are never seen (_drop_hidden()).
var bounds := AABB()
var parts: Array = []
var _tinted := {}
var _floor_open := false

func open(the_town: Node3D, game, the_room: Node3D, holder: Node3D, title: String, inside: AABB, unit_parts: Array) -> void:
	town = the_town
	room = the_room
	bounds = inside
	parts = unit_parts
	kit = Kit.new()
	fin = Finish.new(town, game, holder, title)

func close() -> void:
	_drop_hidden()
	_near_only()
	print("EAT ", fin.root.name, ": ", swapped, " word meshes redrawn; ", fin.report())

## Indoor pieces are drawn up to room_range only and sit at the middle of their part of the room
## (`room_part`), so the bake (tools/light_bake.gd) makes few meshes and a neighbour's room is
## not drawn through the wall.
var room_range := 60.0
var room_part := 16.5                      # longest side of one part

func _near_only() -> void:
	var inside := bounds.grow(.3)
	for node: MeshInstance3D in fin.root.find_children("*", "MeshInstance3D", true, false) + _merged():
		if not node.mesh is ArrayMesh or node.is_in_group(Finish.FLOOR_GROUP):
			continue
		var to_town := town.global_transform.affine_inverse() * node.global_transform
		var box := to_town * node.get_aabb()
		var at := box.get_center()
		if not inside.has_point(at) or (node.has_meta("baked_merge") and not (node.get_meta("baked_merge") == "room" and inside.encloses(box))):
			continue
		for axis in [0, 2]:
			var halves := ceili(bounds.size[axis] / room_part)
			var part := bounds.size[axis] / halves
			at[axis] = bounds.position[axis] + (clampi(floori((at[axis] - bounds.position[axis]) / part), 0, halves - 1) + .5) * part
		var centre: Vector3 = to_town.affine_inverse() * at
		var fresh := ArrayMesh.new()
		fresh.resource_name = node.mesh.resource_name
		for s in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(s)
			arrays[Mesh.ARRAY_VERTEX] = Transform3D(Basis.IDENTITY, -centre) * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			fresh.surface_set_material(s, node.mesh.surface_get_material(s))
		node.mesh = fresh
		node.position += node.basis * centre
		node.visibility_range_end = room_range

static func zone(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> AABB:
	return AABB(Vector3(x0, y0, z0), Vector3(x1 - x0, y1 - y0, z1 - z0))

func _merged() -> Array:
	var found := []
	for part: Node3D in parts:
		for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			if node.mesh is ArrayMesh and node.get_meta("baked_merge", "") in ["shell", "area", "room"]:
				found.append(node)
	return found

## `rules`: [colours ("" = any, "-" = textured), zones, except colours (optional)]. Drops every
## merged triangle of those colours lying wholly in one of the zones.
func cut(rules: Array) -> void:
	var gone := {}
	for node: MeshInstance3D in _merged():
		var to_town: Transform3D = town.global_transform.affine_inverse() * node.global_transform
		var box := (to_town * node.get_aabb()).grow(.02)
		var near := rules.filter(func(rule): return rule[1].any(func(z): return z.intersects(box)))
		if near.is_empty():
			continue
		var old := node.mesh as ArrayMesh
		var fresh := ArrayMesh.new()
		fresh.resource_name = old.resource_name
		var lost := 0
		for s in old.get_surface_count():
			var arrays := old.surface_get_arrays(s)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var tones = arrays[Mesh.ARRAY_COLOR]
			var skin := old.surface_get_material(s)
			var textured: bool = tones == null or (skin is BaseMaterial3D and skin.albedo_texture != null)
			var ids = arrays[Mesh.ARRAY_INDEX]
			if ids == null or ids.is_empty():
				ids = PackedInt32Array(range(points.size()))
			var kept := PackedInt32Array()
			for t in range(0, ids.size(), 3):
				var tone: String = "-" if textured else (tones[ids[t]] as Color).to_html(false)
				var p := [to_town * points[ids[t]], to_town * points[ids[t + 1]], to_town * points[ids[t + 2]]]
				var drop := false
				for rule in near:
					if (("" in rule[0] and tone != "-") or tone in rule[0]) and not (rule.size() > 2 and tone in rule[2]):
						if rule[1].any(func(z): return z.has_point(p[0]) and z.has_point(p[1]) and z.has_point(p[2])):
							drop = true
							break
				if drop:
					lost += 1
					gone[tone] = gone.get(tone, 0) + 1
				else:
					kept.append_array(ids.slice(t, t + 3))
			if kept.is_empty():
				continue
			arrays[Mesh.ARRAY_INDEX] = kept
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			fresh.surface_set_material(fresh.get_surface_count() - 1, skin)
			fresh.surface_set_name(fresh.get_surface_count() - 1, old.surface_get_name(s))
		if lost > 0:
			if fresh.get_surface_count() == 0:
				node.get_parent().remove_child(node)
				node.queue_free()
			else:
				node.mesh = fresh
	print("EAT cut ", fin.root.name, ": ", gone)

## New colours for merged triangles (`map`: old hex -> new hex) lying wholly in `where`.
func repaint(map: Dictionary, where: AABB) -> void:
	for node: MeshInstance3D in _merged():
		var to_town: Transform3D = town.global_transform.affine_inverse() * node.global_transform
		if not where.intersects((to_town * node.get_aabb()).grow(.02)):
			continue
		var old := node.mesh as ArrayMesh
		var fresh := ArrayMesh.new()
		var hit := false
		for s in old.get_surface_count():
			var arrays := old.surface_get_arrays(s)
			var tones = arrays[Mesh.ARRAY_COLOR]
			if tones != null:
				for k in tones.size():
					var key: String = (tones[k] as Color).to_html(false)
					if map.has(key) and where.has_point(to_town * arrays[Mesh.ARRAY_VERTEX][k]):
						tones[k] = Color(Color(map[key]), tones[k].a)
						hit = true
				arrays[Mesh.ARRAY_COLOR] = tones
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			fresh.surface_set_material(s, old.surface_get_material(s))
			fresh.surface_set_name(s, old.surface_get_name(s))
		if hit:
			node.mesh = fresh

## Dark corners left in light merged stone (one black corner made a smear across the whole face).
func lighten(where: AABB, tone: Color) -> void:
	for node: MeshInstance3D in _merged():
		var to_town: Transform3D = town.global_transform.affine_inverse() * node.global_transform
		if not where.intersects(to_town * node.get_aabb()):
			continue
		var old := node.mesh as ArrayMesh
		var fresh := ArrayMesh.new()
		for s in old.get_surface_count():
			var arrays := old.surface_get_arrays(s)
			var tones = arrays[Mesh.ARRAY_COLOR]
			if tones != null:
				for k in tones.size():
					if (tones[k] as Color).get_luminance() < .35 and where.has_point(to_town * arrays[Mesh.ARRAY_VERTEX][k]):
						tones[k] = Color(tone, tones[k].a)
				arrays[Mesh.ARRAY_COLOR] = tones
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			fresh.surface_set_material(s, old.surface_get_material(s))
			fresh.surface_set_name(s, old.surface_get_name(s))
		node.mesh = fresh

func _is_word(node: Node) -> bool:
	while node != null and node != town:
		if node.has_meta("word_key"):
			return true
		node = node.get_parent()
	return false

func _tones(node: MeshInstance3D) -> Array:
	var found := []
	for s in node.mesh.get_surface_count():
		var skin := node.get_active_material(s)
		if skin is BaseMaterial3D:
			found.append("-" if skin.albedo_texture != null else skin.albedo_color.to_html(false))
	return found

## Meshes under `top` that are not merged, whose box centre lies in `where`; `tones` = [] for any.
func single(top: Node, where: AABB, tones: Array, words := false) -> Array:
	var found := []
	for node: MeshInstance3D in top.find_children("*", "MeshInstance3D", true, false):
		if node.mesh == null or node.has_meta("baked_merge") or node.mesh.get_surface_count() == 0 or (_is_word(node) and not words):
			continue
		var box := town.global_transform.affine_inverse() * node.global_transform * node.get_aabb()
		if where.has_point(box.get_center()) and (tones.is_empty() or _tones(node).any(func(t): return t in tones)):
			found.append(node)
	return found

## Old plain pieces lose their look; node, body and metadata stay.
func bare_in(where: AABB, tones := []) -> int:
	var count := 0
	for node in single(room, where, tones):
		node.mesh = null
		count += 1
	return count

## New vertex colours for whole meshes (chairs, menus): copies of one mesh keep sharing one.
func tint(nodes: Array, map: Dictionary) -> void:
	for node: MeshInstance3D in nodes:
		if not node.mesh is ArrayMesh:
			continue
		var key := str(node.mesh.get_instance_id()) + str(map)
		if not _tinted.has(key):
			var fresh := ArrayMesh.new()
			fresh.resource_name = node.mesh.resource_name
			for s in node.mesh.get_surface_count():
				var arrays: Array = node.mesh.surface_get_arrays(s)
				var tones = arrays[Mesh.ARRAY_COLOR]
				if tones != null:
					for k in tones.size():
						var old: String = (tones[k] as Color).to_html(false)
						if map.has(old):
							tones[k] = Color(Color(map[old]), tones[k].a)
					arrays[Mesh.ARRAY_COLOR] = tones
				fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
				fresh.surface_set_material(s, node.mesh.surface_get_material(s))
			_tinted[key] = fresh
		node.mesh = _tinted[key]

## As the kitchen's, for this room's own box.
func _drop_hidden() -> void:
	var a := bounds.position + Vector3.ONE * .012
	var b := bounds.end - Vector3.ONE * .012
	for node: MeshInstance3D in fin.root.find_children("*", "MeshInstance3D", false, false):
		if node.is_in_group(Finish.FLOOR_GROUP) or node.has_meta("outside"):
			continue
		var fresh := ArrayMesh.new()
		for s in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(s)
			var points: PackedVector3Array = node.transform * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var kept := PackedInt32Array()
			for t in range(0, ids.size(), 3):
				var p := points[ids[t]]
				var q := points[ids[t + 1]]
				var r := points[ids[t + 2]]
				var hidden := false
				for k in 3:
					if (p[k] < a[k] and q[k] < a[k] and r[k] < a[k]) or (p[k] > b[k] and q[k] > b[k] and r[k] > b[k]):
						hidden = true
				if not hidden:
					kept.append_array(ids.slice(t, t + 3))
			if kept.is_empty():
				continue
			arrays[Mesh.ARRAY_INDEX] = kept
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			fresh.surface_set_material(fresh.get_surface_count() - 1, node.mesh.surface_get_material(s))
		node.mesh = fresh

## A static piece outside the room (its hidden faces are not looked for).
func outside(title: String, draw: Callable) -> void:
	kit.begin()
	draw.call()
	fin.flat(title, kit.finish("Front " + title.to_lower()), Vector3.ZERO).set_meta("outside", true)

## Word objects of `word` in `where`, each with its own mesh.
func words(word: String, where: AABB) -> Array:
	return room.find_children("*", "Node3D", true, false).filter(func(node): return str(node.get_meta("word_key", "")) == word \
		and where.has_point(town.global_transform.affine_inverse() * node.global_position))

## The one word object standing in `where`, for a word that is not plain English.
func word_at(where: AABB) -> Node3D:
	return room.find_children("*", "Node3D", true, false).filter(func(node): return node.has_meta("word_key") \
		and where.has_point(town.global_transform.affine_inverse() * node.global_position))[0]

# ------------------------------------------------------------------------------------ surfaces

## Square floor tiles about `size` wide with cut corners in one quiet tone, over the old floor.
## An empty `title` leaves the mesh open: the next call adds its rectangle to the same floor.
func tile_floor(title: String, x0: float, x1: float, z0: float, z1: float, y: float, size: float, tone: Color, other: Color, joint: Color, corner := .09, spread := .1) -> void:
	if not _floor_open:
		kit.begin()
	_floor_open = title == ""
	frame = Transform3D.IDENTITY
	var cols := roundi((x1 - x0) / size)
	var rows := roundi((z1 - z0) / size)
	var w := (x1 - x0) / cols
	var d := (z1 - z0) / rows
	_quad([Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)], Vector3.UP, joint.to_html(false), M)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in cols:
		for j in rows:
			var a := x0 + i * w + .014
			var b := x0 + (i + 1) * w - .014
			var c := z0 + j * d + .014
			var e := z0 + (j + 1) * d - .014
			var h := y + .006
			var k := corner
			_quad([Vector3(a + k, h, c), Vector3(b - k, h, c), Vector3(b, h, c + k), Vector3(b, h, e - k), Vector3(b - k, h, e), Vector3(a + k, h, e), Vector3(a, h, e - k), Vector3(a, h, c + k)],
				Vector3.UP, tone.lerp(other, rng.randf_range(0, spread)).to_html(false), M)
	if not _floor_open:
		_lay(title)

## Long wooden boards along x, one tone with a breath of difference.
func board_floor(title: String, x0: float, x1: float, z0: float, z1: float, y: float, wide: float, tone: Color, other: Color, joint: Color, long := 3.4) -> void:
	kit.begin()
	frame = Transform3D.IDENTITY
	_quad([Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)], Vector3.UP, joint.to_html(false), M)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var rows := roundi((z1 - z0) / wide)
	var d := (z1 - z0) / rows
	for j in rows:
		var x := x0 - rng.randf_range(0, long * .8)
		while x < x1:
			var a := maxf(x, x0) + .008
			var b := minf(x + long, x1) - .008
			if b - a > .05:
				_quad([Vector3(a, y + .006, z0 + j * d + .008), Vector3(b, y + .006, z0 + j * d + .008), Vector3(b, y + .006, z0 + (j + 1) * d - .008), Vector3(a, y + .006, z0 + (j + 1) * d - .008)],
					Vector3.UP, tone.lerp(other, rng.randf_range(0, 1)).to_html(false), M)
			x += long
	_lay(title)

func _lay(title: String) -> void:
	var node: MeshInstance3D = fin.flat(title, kit.finish(title), Vector3.ZERO)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group(Finish.FLOOR_GROUP, true)

## Boarded lower wall from `a` to `b` (town x/z, at the wall face): boards, foot rail, rounded cap.
## `step` = width of a board. Draw inside piece().
func boards(a: Vector2, b: Vector2, facing: Vector2, floor_y: float, high: float, tone: String, cap: String, step := .45) -> void:
	var length := a.distance_to(b)
	wall(Vector3((a.x + b.x) * .5, floor_y, (a.y + b.y) * .5), facing)
	_quad([Vector3(-length * .5, 0, .02), Vector3(length * .5, 0, .02), Vector3(length * .5, high, .02), Vector3(-length * .5, high, .02)], Vector3(0, 0, 1), tone)
	var joint := hexm(Color(tone), Palette.INK_SOFT, .22)
	var count := maxi(1, roundi(length / step))
	for k in range(1, count):
		var x := -length * .5 + length * k / count
		_quad([Vector3(x - .008, .1, .024), Vector3(x + .008, .1, .024), Vector3(x + .008, high, .024), Vector3(x - .008, high, .024)], Vector3(0, 0, 1), joint)
	plain(Vector3(0, .06, .025), Vector3(length, .12, .05), tone)
	soft(Vector3(0, high, .04), Vector3(length, .07, .1), cap, S, .6)

## A ring of flat shapes: front face, inner and outer edge of an arch standing on two posts
## (inner half width `half`, straight up to `spring`, `wide` broad), from z0 to z1 of the frame.
func arch_frame(c: Vector3, half: float, spring: float, wide: float, z0: float, z1: float, tint: String, steps := 14, both := false) -> void:
	var line := [Vector2(-1, 0)]
	for k in steps + 1:
		var a := PI - k * PI / steps
		line.append(Vector2(cos(a), sin(a)))
	line.append(Vector2(1, 0))
	var inner := []
	var outer := []
	for k in line.size():
		var foot := k == 0 or k == line.size() - 1
		inner.append(c + Vector3(line[k].x * half, 0.0 if foot else spring + line[k].y * half, 0))
		outer.append(c + Vector3(line[k].x * (half + wide), 0.0 if foot else spring + line[k].y * (half + wide), 0))
	var near := Vector3(0, 0, z1)
	var far := Vector3(0, 0, z0)
	for k in line.size() - 1:
		_quad([inner[k] + near, inner[k + 1] + near, outer[k + 1] + near, outer[k] + near], Vector3(0, 0, 1), tint)
		if both:
			_quad([inner[k] + far, inner[k + 1] + far, outer[k + 1] + far, outer[k] + far], Vector3(0, 0, -1), tint)
		var out: Vector3 = ((outer[k] + outer[k + 1]) - (inner[k] + inner[k + 1])).normalized()
		_quad([outer[k] + near, outer[k + 1] + near, outer[k + 1] + far, outer[k] + far], out, tint)
		_quad([inner[k] + near, inner[k + 1] + near, inner[k + 1] + far, inner[k] + far], -out, tint)

## A flat board with a round-topped opening: fills between the arch and the line `top` above it.
func arch_board(c: Vector3, half: float, spring: float, top: float, z: float, tint: String, rise := -1.0, steps := 12) -> void:
	if rise < 0.0:
		rise = half
	for k in steps:
		var a := PI - k * PI / steps
		var b := PI - (k + 1) * PI / steps
		var p := c + Vector3(cos(a) * half, spring + sin(a) * rise, z)
		var q := c + Vector3(cos(b) * half, spring + sin(b) * rise, z)
		_quad([p, q, Vector3(q.x, c.y + top, q.z), Vector3(p.x, c.y + top, p.z)], Vector3(0, 0, 1), tint)
		_quad([p, q, q + Vector3(0, 0, -.06), p + Vector3(0, 0, -.06)], Vector3(-cos((a + b) * .5), -sin((a + b) * .5), 0), tint)

# ----------------------------------------------------------------------------------- furniture

## A bottle standing at `at`: 72 triangles.
func bottle(at: Vector3, high: float, tint: String, label := true) -> void:
	var r := high * .15
	kit.lathe(frame * at, [Vector2(r, 0), Vector2(r, high * .55), Vector2(r * .42, high * .74), Vector2(r * .42, high), Vector2(0, high)], tint, S, 7)
	if label:
		kit.lathe(frame * at, [Vector2(r * 1.05, high * .17), Vector2(r * 1.05, high * .42)], cream, S, 7)

## Terracotta pot with a rim, `across` wide.
func pot(at: Vector3, across: float, high: float, tint: String, sides := 14) -> void:
	var r := across * .5
	turn(at, [Vector2(r * .68, 0), Vector2(r * .92, high * .8), Vector2(r, high * .82), Vector2(r, high), Vector2(r * .86, high), Vector2(r * .82, high * .88), Vector2(0, high * .88)], tint, sides)

## A bushy plant in a pot, `high` in all.
func bush(at: Vector3, high: float, tint: String, across := .55, sides := 8) -> void:
	pot(at, across, high * .36, tint, sides + 6)
	var c := at + Vector3(0, high * .36, 0)
	var up := high * .64
	for k in 6:
		var a := k * TAU / 6 + .3
		var y := up * (.36 if k % 2 == 0 else .52)
		ball(c + Vector3(cos(a) * across * .36, y, sin(a) * across * .36), Vector3(across * .82, up * .62, across * .82), hexm(Palette.LEAF_DARK, Palette.LEAF, .16 * (k % 3)), sides)
	ball(c + Vector3(0, up * .72, 0), Vector3(across * .86, up * .56, across * .86), hexm(Palette.LEAF_DARK, Palette.LEAF, .45), sides)

## Turned wooden table leg on a round foot, `high` tall.
func table_leg(at: Vector3, high: float, tint: String, foot := .34, sides := 12) -> void:
	turn(at, [Vector2(foot, 0), Vector2(foot, .035), Vector2(foot * .55, .085), Vector2(.065, .15), Vector2(.05, high * .45), Vector2(.085, high * .7), Vector2(.06, high * .84), Vector2(.16, high)], tint, sides)

## Domed hanging lamp, its rim at `at`, its rod up to `top`.
func dome_lamp(at: Vector3, top: float, across: float, shade: String, rod: String, sides := 16) -> void:
	var r := across * .5
	pipe([Vector3(at.x, top, at.z), at + Vector3(0, r * 1.02, 0)], .016, rod, 5)
	turn(at, [Vector2(r, 0), Vector2(r * 1.01, r * .1), Vector2(r * .88, r * .45), Vector2(r * .55, r * .82), Vector2(r * .16, r * 1.02), Vector2(0, r * 1.05)], shade, sides)
	turn(at, [Vector2(0, r * .34), Vector2(r * .6, r * .34), Vector2(r * .94, r * .03)], cream, sides)
	ball(at + Vector3(0, r * .1, 0), Vector3(r * .62, r * .55, r * .62), hexm(Palette.SUN, Palette.CREAM, .72), 6)

## Wall lamp: a brass arm with a small cream shade; `at` on the wall, the frame looks into the room.
func wall_lamp(at: Vector3, shade: String) -> void:
	disc(at + Vector3(0, 0, .02), Vector3(.17, .04, .17), brass, 10, 1.0, Vector3(PI / 2, 0, 0))
	pipe([at + Vector3(0, 0, .03), at + Vector3(0, .02, .16), at + Vector3(0, .12, .19)], .02, brass, 5)
	turn(at + Vector3(0, .1, .19), [Vector2(.15, 0), Vector2(.14, .06), Vector2(.09, .24), Vector2(.07, .25), Vector2(0, .25)], shade, 12)
	ball(at + Vector3(0, .1, .19), Vector3(.16, .1, .16), hexm(Palette.SUN, Palette.CREAM, .7), 7)

## Painted wall plate, flat on the wall.
func wall_plate(at: Vector3, across: float, rim: String, heart := "") -> void:
	var turned_up := Vector3(PI / 2, 0, 0)
	turn(at, [Vector2(across * .3, 0), Vector2(across * .5, .05), Vector2(across * .48, .065), Vector2(across * .32, .03), Vector2(0, .03)], white, 16, turned_up)
	_ring_flat(at + Vector3(0, 0, .058), across * .37, across * .45, rim)
	if heart != "":
		for k in 6:
			var a := k * TAU / 6
			ball(at + Vector3(cos(a) * across * .15, sin(a) * across * .15, .035), Vector3(across * .15, across * .15, .02), heart, 6)
		ball(at + Vector3(0, 0, .035), Vector3(across * .12, across * .12, .03), hexm(Palette.SUN, Palette.CREAM, .2), 6)

func _ring_flat(c: Vector3, r0: float, r1: float, tint: String, steps := 16) -> void:
	for k in steps:
		var a := k * TAU / steps
		var b := (k + 1) * TAU / steps
		_quad([c + Vector3(cos(a) * r0, sin(a) * r0, 0), c + Vector3(cos(b) * r0, sin(b) * r0, 0), c + Vector3(cos(b) * r1, sin(b) * r1, .008), c + Vector3(cos(a) * r1, sin(a) * r1, .008)], Vector3(0, 0, 1), tint)

## Seaside picture with soft hills in a rounded frame, `w` x `h`.
func sea_picture(at: Vector3, w: float, h: float, edge: String, evening := false) -> void:
	soft(at + Vector3(0, 0, .03), Vector3(w, h, .07), edge, S, .6)
	var x := w * .5 - .1
	var y := h * .5 - .1
	var z := at.z + .068
	var at2 := Vector3(at.x, at.y, 0)
	var sky := hexm(Palette.accent("sky", 0), Palette.CREAM, .35) if not evening else hexm(Palette.accent("coral", 0), Palette.CREAM, .4)
	_quad([at2 + Vector3(-x, -y, z), at2 + Vector3(x, -y, z), at2 + Vector3(x, y, z), at2 + Vector3(-x, y, z)], Vector3(0, 0, 1), sky)
	_hill(at2 + Vector3(x * .35, -y * .05, z + .004), x * .22, y * .5, hexm(Palette.SUN, Palette.CREAM, .4), -x, x, at2)
	_hill(at2 + Vector3(-x * .5, -y * .05, z + .008), x * .5, y * .62, hexm(Palette.LEAF, Palette.INK_SOFT, .3), -x, x, at2)
	_quad([at2 + Vector3(-x, -y, z + .012), at2 + Vector3(x, -y, z + .012), at2 + Vector3(x, -y * .05, z + .012), at2 + Vector3(-x, -y * .05, z + .012)], Vector3(0, 0, 1), hexm(Palette.SEA, Palette.CREAM, .3))
	_hill(at2 + Vector3(x * .45, -y, z + .016), x * .55, y * .6, hexm(Palette.SANDY_PAVING, Palette.SUN, .15), -x, x, at2)
	# A small sailing boat.
	var b := at2 + Vector3(-x * .1, -y * .22, z + .02)
	_quad([b + Vector3(-.13, 0, 0), b + Vector3(-.08, -.06, 0), b + Vector3(.08, -.06, 0), b + Vector3(.13, 0, 0)], Vector3(0, 0, 1), hexm(Palette.CORAL, Palette.TERRACOTTA, .4))
	_quad([b + Vector3(-.01, .02, 0), b + Vector3(-.01, .27, 0), b + Vector3(-.11, .02, 0)], Vector3(0, 0, 1), white)
	_quad([b + Vector3(.01, .02, 0), b + Vector3(.01, .23, 0), b + Vector3(.1, .02, 0)], Vector3(0, 0, 1), white)

func _hill(c: Vector3, half: float, high: float, tint: String, x0: float, x1: float, mid: Vector3) -> void:
	var points := []
	for k in 13:
		var a := k * PI / 12
		points.append(Vector3(clampf(c.x + cos(a) * half, mid.x + x0, mid.x + x1), c.y + sin(a) * high, c.z))
	_quad(points, Vector3(0, 0, 1), tint)

## A lamp for the light bake only.
func glow(at: Vector3, energy: float, reach: float, tone := "ffd9a4") -> void:
	var lamp := OmniLight3D.new()
	lamp.name = "Room lamp"
	fin.root.add_child(lamp, true)
	lamp.owner = town
	lamp.position = at
	lamp.light_energy = energy
	lamp.omni_range = reach * 1.3
	lamp.light_color = Color(tone)

## Quarter-round striped awning over a door: `at` = wall foot, frame looking out; `half` wide each
## way, rim at `low`, `deep` out from the wall.
func awning(at: Vector3, half: float, low: float, high: float, deep: float, one: String, two: String, n := 9) -> void:
	for k in n:
		var x0 := at.x - half + k * half * 2.0 / n
		var x1 := x0 + half * 2.0 / n
		var tone: String = one if k % 2 == 0 else two
		for j in 4:
			var a := j * PI / 8
			var b := (j + 1) * PI / 8
			var p := Vector2(at.z + sin(a) * deep, low + cos(a) * high)
			var q := Vector2(at.z + sin(b) * deep, low + cos(b) * high)
			var out := Vector3(0, deep * cos((a + b) * .5), high * sin((a + b) * .5)).normalized()
			_quad([Vector3(x0, p.y, p.x), Vector3(x1, p.y, p.x), Vector3(x1, q.y, q.x), Vector3(x0, q.y, q.x)], out, tone)
			_quad([Vector3(x0, p.y, p.x), Vector3(x1, p.y, p.x), Vector3(x1, q.y, q.x), Vector3(x0, q.y, q.x)], -out, tone)
		var edge := [Vector3(x0, low + .02, at.z + deep + .01), Vector3(x1, low + .02, at.z + deep + .01)]
		for j in 5:
			var a := j * PI / 4
			edge.append(Vector3((x0 + x1) * .5 + cos(a) * (x1 - x0) * .5, low - .14 - sin(a) * .14, at.z + deep + .01))
		_quad(edge, Vector3(0, 0, 1), tone)
		_quad(edge, Vector3(0, 0, -1), tone)

## A round wood-fired oven dome with a brick mouth looking along +z, drawn about its word root
## (`low` = the hearth under the root).
func oven_dome(low: float, r: float, high: float, plaster: String, brick: String, brick_light: String) -> void:
	frame = Transform3D(Basis.IDENTITY, Vector3(0, -low, 0))
	var line := []
	for k in 7:
		var a := k * PI / 12
		line.append(Vector2(cos(a) * r, .02 + sin(a) * high))
	line[6] = Vector2(0, .02 + high)
	turn(Vector3.ZERO, line, plaster, 22)
	var dark := hexm(Palette.OUTLINE, Palette.IRON, .3)
	for k in 9:
		var a := PI * (k + .5) / 9
		soft(Vector3(cos(a) * .52, .16 + sin(a) * .44, r - .12), Vector3(.17, .2, .4), brick if k % 2 == 0 else brick_light, S, .5, Vector3(0, 0, a))
	for x in [-.52, .52]:
		soft(Vector3(x, .09, r - .12), Vector3(.2, .15, .4), brick, S, .5)
	_arch(Vector3(0, .02, r - .02), .45, .14, .39, dark)
	_arch(Vector3(0, .02, r - .015), .35, .06, .26, hexm(Palette.TERM, Palette.OUTLINE, .45))
	for p in [[-.15, .2, .1], [0, .3, .13], [.16, .22, .105]]:
		var c := Vector3(p[0], .03, r - .008)
		_quad([c + Vector3(-p[2], 0, 0), c + Vector3(p[2], 0, 0), c + Vector3(p[2] * .7, p[1] * .5, 0), c + Vector3(0, p[1], 0), c + Vector3(-p[2] * .7, p[1] * .5, 0)], Vector3(0, 0, 1), hexm(Palette.SUN, Palette.TERM, .25))
	soft(Vector3(0, .02, r + .04), Vector3(1.24, .05, .3), stone, S, .6)

## A rounded fridge about its word root, front along +z; `s` = the old box.
func fridge_mesh(s: Vector3, body: String, front: String) -> void:
	frame = Transform3D(Basis.IDENTITY, Vector3(0, -s.y * .5, 0))
	for x in [-s.x * .38, s.x * .38]:
		disc(Vector3(x, .04, s.z * .3), Vector3(.09, .08, .09), iron, 8)
	puff(Vector3(0, s.y * .5 + .03, -.03), Vector3(s.x, s.y - .06, s.z - .06), body, S, .45)
	puff(Vector3(0, s.y * .35, s.z * .5 - .05), Vector3(s.x - .06, s.y * .58, .12), front, S, .8)
	puff(Vector3(0, s.y * .82, s.z * .5 - .05), Vector3(s.x - .06, s.y * .28, .12), front, S, .8)
	for h in [[.48, .4], [.78, .22]]:
		var y: float = s.y * h[0]
		var l: float = h[1]
		pipe([Vector3(s.x * .34, y - l * .5, s.z * .5), Vector3(s.x * .34, y - l * .4, s.z * .5 + .06), Vector3(s.x * .34, y + l * .4, s.z * .5 + .06), Vector3(s.x * .34, y + l * .5, s.z * .5)], .025, brass, 6)

## The leaves of a potted plant drawn about their word root, `s` = the old ball's size.
func leaves(s: Vector3) -> void:
	frame = Transform3D.IDENTITY
	for k in 6:
		var a := k * TAU / 6 + .3
		ball(Vector3(cos(a) * s.x * .27, -s.y * (.2 if k % 2 == 0 else .02), sin(a) * s.z * .27), Vector3(s.x * .56, s.y * .52, s.z * .56), hexm(Palette.LEAF_DARK, Palette.LEAF, .16 * (k % 3)), 8)
	ball(Vector3(0, s.y * .24, 0), Vector3(s.x * .6, s.y * .5, s.z * .6), hexm(Palette.LEAF_DARK, Palette.LEAF, .45), 8)
