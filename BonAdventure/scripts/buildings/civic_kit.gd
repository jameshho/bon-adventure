extends RefCounted
## Redrawing kit for the bank, police station, hospital, warehouse, airport and control tower (23 Dec 2026,
## docs/evidence/civic-redraw-20261223). Used by the last step of those five scripts, only in a bake.
## - cut() / paint(): take out or recolour whole pieces (corners that touch and share a colour) of
##   what earlier bakes merged, chosen by the box they lie in. Walls are bigger than any box given, so
##   they stay.
## - bare() / dress(): static pieces and word objects that kept a mesh of their own. Nodes, words, pick
##   areas and bodies always stay; only the look changes.
## - piece(): new furniture in vertex colours (soft_kit.gd), which the bake folds into the lit room.
## - tiles(): a floor is two triangles with one small drawn tile, so it costs one draw.
## Positions are TOWN coordinates; between wall() and the next wall() parts are drawn in a wall frame:
## +x along the wall, +y up, +z into the room.
const Finish := preload("res://scripts/buildings/room_finish.gd")
const Kit := preload("res://scripts/world/soft_kit.gd")
const Palette := preload("res://scripts/core/game_palette.gd")
const Seaside := preload("res://scripts/buildings/seaside.gd")
const S := Kit.SATIN
const M := Kit.MATTE
const DISC := Vector3(PI / 2, 0, 0)

var town: Node3D
var game
var parts: Array[Node3D] = []
var kit
var fin
var label := ""
var frame := Transform3D.IDENTITY
## Planes nobody sees behind: [axis, value, side] drops new triangles lying on that side of it.
var hidden: Array = []
## Finish of the parts being drawn: word objects take the chairs' matt one, so they merge with them.
var gloss := S
var counts := {}
var _finishes := {}

## `holders` are the unit's part nodes; new pieces go under the first.
func _init(the_town: Node3D, main, holders: Array, title: String) -> void:
	town = the_town
	game = main
	label = title
	for path in holders:
		parts.append(town.get_node(path))
	kit = Kit.new()
	fin = Finish.new(town, game, parts[0], title)

func count(key: String, n := 1) -> void:
	counts[key] = counts.get(key, 0) + n

static func mix(a: Color, b: Color, t := 0.0) -> String:
	return a.lerp(b, t).to_html(false)

func to_town(node: Node3D) -> Transform3D:
	return town.global_transform.affine_inverse() * node.global_transform

static func box(z: Array) -> AABB:
	return AABB(Vector3(z[0], z[1], z[2]), Vector3(z[3] - z[0], z[4] - z[1], z[5] - z[2]))

# ------------------------------------------------------------------------------- old pieces

## Takes merged pieces out: zones [x0, y0, z0, x1, y1, z1] or the same plus an array of colours.
func cut(zones: Array) -> void:
	_change(zones.map(func(z): return [box(z), z[6] if z.size() > 6 else [], null]))

## Recolours merged pieces: rows [zone, {old hex: new Color}].
func paint(rows: Array) -> void:
	var rules := []
	for row in rows:
		for old in row[1]:
			rules.append([box(row[0]), [old], row[1][old]])
	_change(rules)

func _change(rules: Array) -> void:
	for part in parts:
		for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			if node.get_meta("baked_merge", "") in ["shell", "area", "room"] and node.mesh is ArrayMesh:
				_change_node(node, rules)

func _change_node(node: MeshInstance3D, rules: Array) -> void:
	var pose := to_town(node)
	var bounds := pose * node.get_aabb()
	rules = rules.filter(func(r): return r[0].intersects(bounds.grow(.01)))
	if rules.is_empty():
		return
	var old := node.mesh as ArrayMesh
	var fresh := ArrayMesh.new()
	fresh.resource_name = old.resource_name
	var touched := 0
	for s in old.get_surface_count():
		var arrays := old.surface_get_arrays(s)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var tints = arrays[Mesh.ARRAY_COLOR]
		var material := node.get_active_material(s)
		var base := (material as StandardMaterial3D).albedo_color if material is StandardMaterial3D else Color.WHITE
		var at := PackedVector3Array()
		var head := PackedInt32Array()
		var known := {}
		for i in points.size():
			var p := pose * points[i]
			at.append(p)
			var c: Color = tints[i] if tints != null else base
			var key := [p.snapped(Vector3.ONE * .02), Color(c.r, c.g, c.b).to_html(false)]
			head.append(known.get(key, i))
			if not known.has(key):
				known[key] = i
		for t in range(0, ids.size(), 3):
			var a := _head(head, ids[t])
			for j in [1, 2]:
				head[_head(head, ids[t + j])] = a
		var boxes := {}
		for i in ids:
			var h := _head(head, i)
			boxes[h] = (boxes[h] as AABB).expand(at[i]) if boxes.has(h) else AABB(at[i], Vector3.ZERO)
		var fate := {}
		for h in boxes:
			var b: AABB = boxes[h]
			var c: Color = tints[h] if tints != null else base
			for r in rules:
				if r[0].grow(.004).encloses(b) and (r[1].is_empty() or r[1].any(func(hex): return _same(Color(hex), c))):
					fate[h] = r
					break
		var kept := PackedInt32Array()
		var painted := {}
		for t in range(0, ids.size(), 3):
			var rule = fate.get(_head(head, ids[t]))
			if rule != null and rule[2] == null:
				touched += 1
				count("old triangles removed")
				continue
			if rule != null and tints != null:
				for j in 3:
					painted[ids[t + j]] = rule[2]
			kept.append_array(ids.slice(t, t + 3))
		if not painted.is_empty():
			for i in painted:
				tints[i] = Color(painted[i], tints[i].a)
			arrays[Mesh.ARRAY_COLOR] = tints
			touched += 1
			count("corners recoloured", painted.size())
		if kept.is_empty():
			continue
		_add_used(fresh, arrays, kept, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		fresh.surface_set_material(fresh.get_surface_count() - 1, old.surface_get_material(s))
		fresh.surface_set_name(fresh.get_surface_count() - 1, old.surface_get_name(s))
	if touched == 0:
		return
	if fresh.get_surface_count() == 0:
		node.get_parent().remove_child(node)
		node.queue_free()
		return
	var overrides := []
	for s in node.get_surface_override_material_count():
		overrides.append(node.get_surface_override_material(s))
	node.mesh = fresh
	if overrides.size() == fresh.get_surface_count():
		for s in overrides.size():
			node.set_surface_override_material(s, overrides[s])

## Adds a surface with only the corners its triangles still use (smaller file).
static func _add_used(mesh: ArrayMesh, arrays: Array, ids: PackedInt32Array, flags: int) -> void:
	var place := {}
	var order := PackedInt32Array()
	var fresh_ids := PackedInt32Array()
	for i in ids:
		if not place.has(i):
			place[i] = order.size()
			order.append(i)
		fresh_ids.append(place[i])
	var total: int = arrays[Mesh.ARRAY_VERTEX].size()
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	for k in Mesh.ARRAY_MAX:
		if arrays[k] == null or k == Mesh.ARRAY_INDEX:
			continue
		var each: int = arrays[k].size() / total
		var packed = arrays[k].duplicate()
		packed.resize(order.size() * each)
		for n in order.size():
			for e in each:
				packed[n * each + e] = arrays[k][order[n] * each + e]
		out[k] = packed
	out[Mesh.ARRAY_INDEX] = fresh_ids
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, flags)

static func _head(head: PackedInt32Array, i: int) -> int:
	while head[i] != i:
		head[i] = head[head[i]]
		i = head[i]
	return i

static func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < .012 and absf(a.g - b.g) < .012 and absf(a.b - b.b) < .012

## Nodes under the unit's parts by name, or by the place of their mesh ([x, y, z], within `near`).
func find(title: String) -> Node3D:
	for part in parts:
		var node := part.get_node_or_null(title) as Node3D
		if node != null:
			return node
	push_error("%s: no %s" % [label, title])
	return null

## The look goes, the node with its body, word and pick area stays. Child meshes go with it.
func bare(node: Node3D) -> void:
	if node == null: return
	for view: MeshInstance3D in ([node] if node is MeshInstance3D else []) + node.find_children("*", "MeshInstance3D", true, false):
		view.mesh = null
		count("old meshes removed")

## Meshes without a word whose box lies in a zone and whose own look goes (old potted plants, posts).
func bare_in(zones: Array) -> void:
	for part in parts:
		for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			if view.mesh == null or view.has_meta("baked_merge") or _worded(view, part):
				continue
			var b := to_town(view) * view.get_aabb()
			if zones.any(func(z): return box(z).grow(.004).encloses(b)):
				view.mesh = null
				count("old meshes removed")

func _worded(node: Node, part: Node) -> bool:
	while node != null and node != part:
		if node.has_meta("word_key") or node.has_meta("door_state") or node.get_script() != null:
			return true
		node = node.get_parent()
	return false

## One new mesh for a word object, drawn in TOWN coordinates by `draw`; every other mesh in it goes.
func dress(node: Node3D, draw: Callable) -> void:
	if node == null: return
	kit.begin()
	gloss = M
	draw.call()
	gloss = S
	var made: ArrayMesh = kit.finish("%s %s" % [label, node.name])
	var views := node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		views.push_front(node)
	if views.is_empty():
		push_error("%s: %s has no mesh" % [label, node.name])
		return
	var view: MeshInstance3D = views[0]
	for k in range(1, views.size()):
		if views[k].get_child_count() == 0 and views[k].get_script() == null and not views[k].has_meta("word_key"):
			views[k].get_parent().remove_child(views[k])
			views[k].queue_free()
		else:
			views[k].mesh = null
	var like := _like(view)
	# Its corners go into the view's own space, so the node never moves.
	var back := to_town(view).affine_inverse()
	var local := ArrayMesh.new()
	for s in made.get_surface_count():
		var arrays := made.surface_get_arrays(s)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in points.size():
			# Rounded, so objects of one kind come out as one shared mesh (tools/mesh_share.gd).
			points[i] = (back * points[i]).snapped(Vector3.ONE * .001)
			normals[i] = (back.basis * normals[i]).normalized().snapped(Vector3.ONE * .001)
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_NORMAL] = normals
		local.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		local.surface_set_material(s, like if like != null else made.surface_get_material(s))
	local.resource_name = made.resource_name
	_note(node.name, local)
	view.mesh = local
	view.material_override = null
	for s in view.get_surface_override_material_count():
		view.set_surface_override_material(s, null)
	count("objects redrawn")

## The object's own finish with the colours in the vertices, so the game still merges it with its
## neighbours into one draw (render_culling.gd _tint()).
func _like(view: MeshInstance3D) -> Material:
	var own := view.material_override
	if own == null and view.mesh != null and view.mesh.get_surface_count() > 0:
		own = view.get_active_material(0)
	if not own is StandardMaterial3D or own.albedo_texture != null or own.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return null
	var key := "%s %s %s %s" % [own.roughness, own.metallic, own.metallic_specular, own.emission_enabled]
	if not _finishes.has(key):
		var copy: StandardMaterial3D = own.duplicate()
		copy.resource_path = ""
		copy.albedo_color = Color.WHITE
		copy.vertex_color_use_as_albedo = true
		copy.vertex_color_is_srgb = true
		_finishes[key] = copy
	return _finishes[key]

## Another colour for the plain meshes under a node.
func tint(node: Node3D, colour: Color) -> void:
	if node == null: return
	for view: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		view.material_override = game.material_for(colour)

## Plain colours of the separate meshes under a node: {old hex: new Color}.
func recolour(node: Node, rules: Dictionary) -> void:
	if node != null:
		count("pieces recoloured", Seaside.paint_pieces(node, rules))

# ------------------------------------------------------------------------------- new pieces

func wall(origin: Vector3, facing := Vector2(0, 1)) -> void:
	frame = Transform3D(Basis(Vector3.UP, Finish.yaw_of(facing)), origin)

func turned(r := Vector3.ZERO) -> Vector3:
	return (frame.basis * Basis.from_euler(r)).get_euler()

func soft(c: Vector3, s: Vector3, tint_: String, bevel := .4, r := Vector3.ZERO) -> void:
	kit.soft_box(frame * c, s, tint_, gloss, turned(r), bevel)

func puff(c: Vector3, s: Vector3, tint_: String, roundness := .7, r := Vector3.ZERO) -> void:
	kit.puff_box(frame * c, s, tint_, gloss, turned(r), roundness)

func plain(c: Vector3, s: Vector3, tint_: String, r := Vector3.ZERO) -> void:
	kit.bx(frame * c, s, tint_, gloss, turned(r))

## A standing box without what nobody sees: no underside, no top (a worktop covers it), 8 triangles.
func case(c: Vector3, s: Vector3, tint_: String) -> void:
	var h := s * .5
	var ring := [Vector3(-h.x, 0, h.z), Vector3(h.x, 0, h.z), Vector3(h.x, 0, -h.z), Vector3(-h.x, 0, -h.z)]
	for i in 4:
		var a: Vector3 = c + ring[i]
		var b: Vector3 = c + ring[(i + 1) % 4]
		var up := Vector3(0, h.y, 0)
		quad([a - up, b - up, b + up, a + up], [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)][i], tint_)

func disc(c: Vector3, s: Vector3, tint_: String, sides := 12, top := 1.0, r := Vector3.ZERO) -> void:
	kit.cyl(frame * c, s, tint_, gloss, turned(r), sides, top)

func ball(c: Vector3, s: Vector3, tint_: String, sides := 8) -> void:
	kit.ball(frame * c, s, tint_, gloss, turned(), sides)

func turn(c: Vector3, profile: Array, tint_: String, sides := 12, r := Vector3.ZERO) -> void:
	kit.lathe(frame * c, profile, tint_, gloss, sides, turned(r))

func pipe(points: Array, radius: float, tint_: String, sides := 6) -> void:
	kit.tube(points.map(func(p): return frame * p), points.map(func(_p): return radius), tint_, gloss, sides)

## Flat convex shape in the wall frame.
func quad(points: Array, normal: Vector3, tint_: String) -> void:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var ids := PackedInt32Array()
	for p in points:
		verts.append(frame * p)
		norms.append(frame.basis * normal)
	for k in range(1, points.size() - 1):
		kit._face(ids, verts, 0, k, k + 1, frame.basis * normal)
	kit._emit(Vector3.ZERO, Vector3.ZERO, verts, norms, ids, tint_, gloss)

## A flat picture or plate on the wall: a rectangle facing +z.
func face(c: Vector3, w: float, h: float, tint_: String) -> void:
	quad([c + Vector3(-w * .5, -h * .5, 0), c + Vector3(w * .5, -h * .5, 0), c + Vector3(w * .5, h * .5, 0), c + Vector3(-w * .5, h * .5, 0)], Vector3(0, 0, 1), tint_)

## The same lying down, facing up: `w` along x, `d` along z.
func face_up(c: Vector3, w: float, d: float, tint_: String) -> void:
	quad([c + Vector3(-w * .5, 0, -d * .5), c + Vector3(w * .5, 0, -d * .5), c + Vector3(w * .5, 0, d * .5), c + Vector3(-w * .5, 0, d * .5)], Vector3.UP, tint_)

## A flat round plate facing `normal`: a coin, a pin, the light under a lamp.
func round_face(c: Vector3, radius: float, tint_: String, sides := 8, normal := Vector3(0, 0, 1)) -> void:
	var points := []
	for k in sides:
		var a := k * TAU / sides
		points.append(c + (Vector3(cos(a) * radius, 0, sin(a) * radius) if absf(normal.y) > .5 else Vector3(cos(a) * radius, sin(a) * radius, 0)))
	quad(points, normal, tint_)

## A slab with a bevelled front edge, its back and ends against something: drawers, panels, signs. Ten triangles.
func raised(c: Vector3, w: float, h: float, thick: float, tint_: String, bevel := .03) -> void:
	var o := [Vector3(-w * .5, -h * .5, 0), Vector3(w * .5, -h * .5, 0), Vector3(w * .5, h * .5, 0), Vector3(-w * .5, h * .5, 0)]
	var i := []
	for p in o:
		i.append(p - Vector3(signf(p.x) * bevel, signf(p.y) * bevel, 0) + Vector3(0, 0, thick))
	quad(i.map(func(p): return c + p), Vector3(0, 0, 1), tint_)
	for k in 4:
		var j := (k + 1) % 4
		var out: Vector3 = (o[k] + o[j]).normalized()
		quad([c + o[k], c + o[j], c + i[j], c + i[k]], (out + Vector3(0, 0, .8)).normalized(), tint_)

## Draws one static piece and hangs it under the holder; the bake merges it.
func piece(title: String, draw: Callable) -> void:
	kit.begin()
	draw.call()
	var made: ArrayMesh = kit.finish("%s %s" % [label, title.to_lower()])
	var fresh := ArrayMesh.new()
	for s in made.get_surface_count():
		var arrays := made.surface_get_arrays(s)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var kept := PackedInt32Array()
		for t in range(0, ids.size(), 3):
			var a := points[ids[t]]
			var b := points[ids[t + 1]]
			var c := points[ids[t + 2]]
			if not hidden.any(func(h): return (a[h[0]] - h[1]) * h[2] > -.004 and (b[h[0]] - h[1]) * h[2] > -.004 and (c[h[0]] - h[1]) * h[2] > -.004):
				kept.append_array(ids.slice(t, t + 3))
		if kept.is_empty():
			continue
		_add_used(fresh, arrays, kept, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		fresh.surface_set_material(fresh.get_surface_count() - 1, made.surface_get_material(s))
	fin.flat(title, fresh, Vector3.ZERO)
	_note(title, fresh)
	count("new pieces")

## A floor of drawn tiles over zones [x0, z0, x1, z1, height if not y], two triangles each, one draw. `side` = one tile in metres. Styles: "corners" (cut corners
## with a small inlay), "plain" (thin joints), "boards" (planks along z), "boards_x" (along x).
func tiles(title: String, zones: Array, y: float, side: float, colour: Color, joint: Color, inlay = null, style := "plain", anchor := Vector2.ZERO) -> void:
	var image := _tile(colour, joint, inlay if inlay != null else joint, style)
	image.generate_mipmaps()
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.roughness = .85
	material.metallic_specular = .2
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var ids := PackedInt32Array()
	for z in zones:
		var first := points.size()
		var at: float = z[4] if z.size() > 4 else y
		for p in [Vector3(z[0], at, z[1]), Vector3(z[2], at, z[1]), Vector3(z[2], at, z[3]), Vector3(z[0], at, z[3])]:
			points.append(p)
			normals.append(Vector3.UP)
			var uv := Vector2(p.x - anchor.x, p.z - anchor.y) / (side * (2.0 if style.begins_with("boards") else 1.0))
			uvs.append(uv if style != "boards_x" else Vector2(uv.y, uv.x))
		ids.append_array([first, first + 1, first + 2, first, first + 2, first + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = ids
	var mesh := ArrayMesh.new()
	mesh.resource_name = "%s %s" % [label, title.to_lower()]
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	var node: MeshInstance3D = fin.flat(title, mesh, Vector3.ZERO)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group(Finish.FLOOR_GROUP, true)
	count("floors")

## One tile (or four planks), 64 pixels wide: 16 KB in the scene with its mipmaps.
static func _tile(colour: Color, joint: Color, inlay: Color, style: String) -> Image:
	const N := 64
	# Quiet on purpose: the user finds loud patterned floors distracting, so the little corner tile
	# and the joints stay close to the stone.
	if style == "corners":
		inlay = colour.lerp(inlay, .42)
		joint = colour.lerp(joint, .6)
	var image := Image.create(N, N, false, Image.FORMAT_RGB8)
	for px in N:
		for py in N:
			var out := colour
			if style.begins_with("boards"):
				# Planks, each with one butt joint.
				var plank := px / 16
				if px % 16 == 0 or (py + plank * 23) % N == 0:
					out = joint
				else:
					out = colour.lerp(joint, [.0, .14, .05, .2][plank])
			else:
				if px == 0 or px == 63 or py == 0 or py == 63:
					out = joint
				if style == "corners":
					var corner := mini(px, 63 - px) + mini(py, 63 - py)
					if corner < 8:
						out = inlay
					elif corner < 10:
						out = joint
			image.set_pixel(px, py, out)
	return image

# ------------------------------------------------------------------------------- shared furniture

## A long strip on the wall: only its seen faces (front, bevelled top or underside), no ends. The bake
## cuts long faces every metre or two for the lamp light, so each one counts.
func strip(c: Vector3, s: Vector3, tint_: String, from_below := false) -> void:
	var h := s * .5
	var b := minf(h.y, h.z) * .7
	var line := [Vector2(-h.y, -h.z), Vector2(-h.y + b, h.z), Vector2(h.y, h.z)] if from_below else [Vector2(-h.y, h.z), Vector2(h.y - b, h.z), Vector2(h.y, -h.z)]
	for i in line.size() - 1:
		var p: Vector2 = line[i]
		var q: Vector2 = line[i + 1]
		quad([c + Vector3(-h.x, p.x, p.y), c + Vector3(h.x, p.x, p.y), c + Vector3(h.x, q.x, q.y), c + Vector3(-h.x, q.x, q.y)], Vector3(0, p.y - q.y, q.x - p.x).normalized(), tint_)

## Ceiling-side moulding of two strips along a wall run: [point on the wall, facing, length].
func moulding(runs: Array, upper: String, lower: String) -> void:
	for run in runs:
		wall(run[0], run[1])
		strip(Vector3(0, 0, .05), Vector3(run[2], .16, .12), upper, true)
		face(Vector3(0, -.13, .02), run[2], .1, lower)

## Wooden lower wall in the current frame from x0 to x1: skirting, framed panels, a rounded rail.
func panels(x0: float, x1: float, high: float, wood: String, field: String, rail: String, width := 1.0) -> void:
	var n := maxi(1, roundi((x1 - x0) / width))
	var w := (x1 - x0) / n
	var mid := (x0 + x1) * .5
	face(Vector3(mid, high * .5, .024), x1 - x0, high, wood)
	quad([Vector3(x0, .0, .05), Vector3(x1, .0, .05), Vector3(x1, .17, .03), Vector3(x0, .17, .03)], Vector3(0, .2, .97), rail)
	strip(Vector3(mid, high + .02, .035), Vector3(x1 - x0, .07, .09), rail)
	for x in [x0, x1]:
		var out := -1.0 if x == x0 else 1.0
		quad([Vector3(x, 0, 0), Vector3(x, 0, .05), Vector3(x, high + .05, .05), Vector3(x, high + .05, 0)], Vector3(out, 0, 0), rail)
	for k in n:
		face(Vector3(x0 + w * (k + .5), .16 + (high - .16) * .5, .028), w - .16, high - .34, field)

## A desk front in the current frame: a solid body, raised rounded panels, foot and thick worktop.
## `deep` runs back from z 0; the worktop reaches `lip` over the front.
func desk(x0: float, x1: float, high: float, deep: float, body: String, field: String, top: String, foot: String, n := 3, lip := .08) -> void:
	var mid := (x0 + x1) * .5
	var w := (x1 - x0) / n
	case(Vector3(mid, .06, -deep * .5 - .02), Vector3(x1 - x0 - .06, .12, deep - .06), foot)
	case(Vector3(mid, .1 + (high - .16) * .5, -deep * .5), Vector3(x1 - x0, high - .16, deep), body)
	for k in n:
		raised(Vector3(x0 + w * (k + .5), .12 + (high - .18) * .5, .001), w - .14, high - .34, .03, field, .025)
	puff(Vector3(mid, high - .035, -deep * .5 + lip * .5 - .02), Vector3(x1 - x0 + .1, .08, deep + lip + .04), top)

## Round column with foot and head, its foot at `at` in the frame.
func column(at: Vector3, high: float, radius: float, shaft: String, ends: String, sides := 12) -> void:
	turn(at, [Vector2(radius * 1.5, 0), Vector2(radius * 1.5, .07), Vector2(radius * 1.15, .12), Vector2(radius * 1.05, .14)], ends, sides)
	turn(at + Vector3(0, .14, 0), [Vector2(radius, 0), Vector2(radius * .88, high - .28)], shaft, sides)
	turn(at + Vector3(0, high - .14, 0), [Vector2(radius * .95, 0), Vector2(radius * 1.4, .07), Vector2(radius * 1.5, .09), Vector2(radius * 1.5, .14)], ends, sides)

## A wall piece from y0 to y1 with a round-headed opening cut out of its lower edge.
func arch(x0: float, x1: float, spring: float, rise: float, y1: float, z: float, thick: float, tint_: String, steps := 8) -> void:
	var mid := (x0 + x1) * .5
	var half := (x1 - x0) * .5
	for k in steps:
		var a := PI * k / steps
		var b := PI * (k + 1) / steps
		var p := Vector3(mid - cos(a) * half, spring + sin(a) * rise, z)
		var q := Vector3(mid - cos(b) * half, spring + sin(b) * rise, z)
		quad([p, q, Vector3(q.x, y1, z), Vector3(p.x, y1, z)], Vector3(0, 0, 1), tint_)
		var n := Vector3(mid - (p.x + q.x) * .5, spring - (p.y + q.y) * .5, 0).normalized()
		quad([p, q, q - Vector3(0, 0, thick), p - Vector3(0, 0, thick)], n, tint_)

## Potted plant of broad soft leaves; about 110 triangles. `high` = its top.
func plant(at: Vector3, high: float, pot: String, band: String, leaves := 7) -> void:
	wall(at)
	turn(Vector3.ZERO, [Vector2(.15, 0), Vector2(.21, .3), Vector2(.24, .34), Vector2(.23, .4)], pot, 7)
	round_face(Vector3(0, .385, 0), .2, band, 8, Vector3.UP)
	var greens := [mix(Palette.LEAF_DARK, Palette.INK, .22), mix(Palette.LEAF_DARK, Palette.INK, .08), mix(Palette.LEAF_DARK, Palette.LEAF, .3)]
	for k in leaves:
		var a := k * TAU / leaves + at.x
		var lean := .75 if k % 2 == 0 else .4
		var long := (high - .4) * (.95 if k % 2 else .8)
		var dir := Vector3(cos(a) * sin(lean), cos(lean), sin(a) * sin(lean))
		_leaf(Vector3(0, .38, 0), dir, long, .15, greens[k % 3])

## One leaf: a folded kite of four faces on each side.
func _leaf(from: Vector3, dir: Vector3, long: float, half: float, tint_: String) -> void:
	var side := dir.cross(Vector3.UP).normalized() * half
	var up := side.cross(dir).normalized()
	var belly := from + dir * long * .5 + Vector3(0, long * .06, 0)
	var tip := from + dir * long + Vector3(dir.x, -.35, dir.z) * long * .22
	var fold := up * half * .5
	for s in [-1.0, 1.0]:
		var edge: Vector3 = belly + side * s + fold
		for t in [[from, edge, belly], [belly, edge, tip]]:
			var n: Vector3 = (t[1] - t[0]).cross(t[2] - t[0]).normalized()
			if n.dot(up) < 0: n = -n
			quad(t, n, tint_)
			quad(t, -n, tint_)

## Hanging lamp: a cord, a small cap and a warm glass ball. `drop` below the ceiling at `at`.
func globe(at: Vector3, drop: float, metal: String, across := .42) -> void:
	wall(at)
	disc(Vector3(0, -.03, 0), Vector3(.2, .05, .2), metal, 8)
	plain(Vector3(0, -drop * .5, 0), Vector3(.025, drop, .025), metal)
	turn(Vector3(0, -drop - .1, 0), [Vector2(across * .34, 0), Vector2(across * .22, .1), Vector2(.03, .15)], metal, 10)
	ball(Vector3(0, -drop - .09 - across * .42, 0), Vector3(across, across * .92, across), mix(Palette.SUN, Palette.RIM, .78), 10)

## Hanging lamp with a wide enamel shade and a warm disc under it.
func shade(at: Vector3, drop: float, tint_: String, cord: String, across := .62) -> void:
	wall(at)
	plain(Vector3(0, -drop * .5, 0), Vector3(.025, drop, .025), cord)
	var r := across * .5
	turn(Vector3(0, -drop - .26, 0), [Vector2(r, 0), Vector2(r, .03), Vector2(r * .72, .16), Vector2(r * .16, .27)], tint_, 12)
	round_face(Vector3(0, -drop - .25, 0), across * .47, mix(Palette.SUN, Palette.RIM, .75), 12, Vector3.DOWN)

## Flat plate of any convex outline (points x, y), `thick` deep, its face toward +z at `c`.
func plate(c: Vector3, outline: Array, scale: float, thick: float, tint_: String) -> void:
	var front := []
	for p in outline:
		front.append(c + Vector3(p.x * scale, p.y * scale, 0))
	quad(front, Vector3(0, 0, 1), tint_)
	for i in front.size():
		var a: Vector3 = front[i]
		var b: Vector3 = front[(i + 1) % front.size()]
		var back := Vector3(0, 0, thick)
		quad([a, b, b - back, a - back], Vector3(a.x + b.x - 2 * c.x, a.y + b.y - 2 * c.y, 0).normalized(), tint_)

## A police shield `high` tall: rim, blue field, five-pointed star.
func shield(c: Vector3, high: float, rim: String, field: String, star: String) -> void:
	var line := [Vector2(-.42, .42), Vector2(0, .5), Vector2(.42, .42), Vector2(.42, -.02), Vector2(.27, -.32), Vector2(0, -.5), Vector2(-.27, -.32), Vector2(-.42, -.02)]
	plate(c, line, high, .05, rim)
	plate(c + Vector3(0, 0, .012), line, high * .8, .012, field)
	for k in 5:
		var a := k * TAU / 5.0 + PI / 2
		var tip := Vector3(cos(a), sin(a), 0) * high * .24
		var side := Vector3(-sin(a), cos(a), 0) * high * .085
		quad([c + Vector3(0, high * .02, .03) + side, c + Vector3(0, high * .02, .03) + tip, c + Vector3(0, high * .02, .03) - side], Vector3(0, 0, 1), star)
	round_face(c + Vector3(0, high * .02, .029), high * .1, star, 8)

## Triangles of each new mesh (printed with VT_CIVIC=1, to find what to simplify).
func _note(title: String, mesh: ArrayMesh) -> void:
	if OS.get_environment("VT_CIVIC") == "1":
		var n := 0
		for s in mesh.get_surface_count():
			n += mesh.surface_get_array_index_len(s) / 3
		print("  TRI %d %s" % [n, title])

## Prints what was done; call it last.
func done() -> void:
	print("%s: %s" % [label.to_upper(), counts])
