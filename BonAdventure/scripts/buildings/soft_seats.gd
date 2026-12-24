extends RefCounted
## One family of soft furniture for every room (user, 23 Dec 2026: "all the interiors actually need a
## upgrade for consistency and better looks"; docs/evidence/soft-interiors-20261223/). Used once by a
## step in each building's own script. Every seat gets rounded cushions on tapered wooden legs, like
## the shared chair (furniture_props.gd): the back in a family's main colour, the seat in its light one.
## Only the drawing changes: the seat nodes, their words, click areas and colliders stay, and
## each keeps its seat point and direction (written as sit_position and sit_forward). Eight chairs had
## no direction and faced their own back or sideways: they now face away from it.
## Old chairs were partly merged into the room (tools/shell_bake.gd): clear() cuts exactly the
## triangles inside a chair's own box out of the merged meshes, never the floor under it.
const Palette := preload("res://scripts/core/game_palette.gd")
const Seaside := preload("res://scripts/buildings/seaside.gd")
const MERGED := ["shell", "area", "room"]

var town: Node3D
var kit = preload("res://scripts/world/soft_kit.gd").new()
var meshes := {}
var cut := 0
var hidden := 0

func _init(loaded_town: Node3D) -> void:
	town = loaded_town

## Moves the engine's counter for automatic names ("@MeshInstance3D@4475") past every number saved in the
## town. Else the bake's new merged pieces can get the name of a saved one beside them, and one of the two
## is missing from the saved scene (23 Dec 2026: the home's flowers and blue band).
func fresh_names() -> void:
	var top := 0
	for node in town.find_children("@*", "", true, false):
		top = maxi(top, str(node.name).get_slice("@", 2).to_int())
	var holder := Node.new()
	town.add_child(holder)
	var last := 0
	while last <= top:
		var probe := Node.new()
		holder.add_child(probe)
		last = str(probe.name).get_slice("@", 2).to_int()
		probe.free()
	holder.free()
	print("soft_seats: automatic names go on from ", last)

# ------------------------------------------------------------------------------- colours

## [back, seat] of a family.
static func look(family: String) -> Array:
	match family:
		"cream": return [Palette.CREAM_DEEP, Palette.PIG]
		"sun": return [Palette.SUN, Color("fbe7a1")]
		"clay": return [Palette.TERRACOTTA, Palette.TERRACOTTA_LIGHT]
		"diner red": return [Palette.accent("coral", 2), Palette.accent("coral", 1)]
		"diner green": return [Palette.accent("meadow", 2), Palette.accent("meadow", 1)]
		"home": return [Palette.INK_SOFT, Palette.CREAM_DEEP]
	return [Palette.accent(family, 1), Palette.accent(family, 0)]

static func hex(colour: Color) -> String:
	return colour.to_html(false)

func made(key: String, draw: Callable) -> ArrayMesh:
	if not meshes.has(key):
		kit.begin()
		draw.call()
		meshes[key] = kit.finish(key)
	return meshes[key]

# ------------------------------------------------------------------------------- shapes
# Origin on the floor under the middle of the seat, front -Z. `h` = seat top.

func chair(family: String, h: float, width := .5, wood := Palette.WOOD, seat := true) -> ArrayMesh:
	return made("Soft chair %s %.2f %.2f %s %s" % [family, h, width, hex(wood), seat], func() -> void:
		var tints := look(family)
		var w := hex(wood)
		var x := width * .5 - .05
		for sx in [-x, x]:
			for z in [-.17, .18]:
				kit.cyl(Vector3(sx, (h - .1) * .5, z), Vector3(.075, h - .1, .075), w, kit.MATTE, Vector3(PI, 0, 0), 6, .72)
		kit.soft_box(Vector3(0, h - .1, .005), Vector3(width - .01, .05, .45), w, kit.MATTE, Vector3.ZERO, .7)
		for sx in [-x * .7, x * .7]:
			kit.bx(Vector3(sx, h + .08, .205), Vector3(.06, .34, .045), w, kit.MATTE, Vector3(.07, 0, 0))
		kit.puff_box(Vector3(0, h + .375, .225), Vector3(width, .43, .12), hex(tints[0]), kit.MATTE, Vector3(.07, 0, 0), .9)
		if seat: _cushion(width, h, hex(tints[1])))

func cushion(family: String, h: float, width := .5) -> ArrayMesh:
	return made("Soft seat %s %.2f %.2f" % [family, h, width], func() -> void: _cushion(width, h, hex(look(family)[1])))

func _cushion(width: float, h: float, tint: String) -> void:
	kit.puff_box(Vector3(0, h - .05, -.005), Vector3(width, .1, .48), tint, kit.MATTE, Vector3.ZERO, .9)

## Office chair: cushions and arms on one post and a round foot.
func office(family: String, h: float, arms := true) -> ArrayMesh:
	return made("Soft office chair %s %.2f %s" % [family, h, arms], func() -> void:
		var tints := look(family)
		var iron := hex(Palette.IRON)
		kit.cyl(Vector3(0, .035, 0), Vector3(.56, .07, .56), iron, kit.MATTE, Vector3.ZERO, 12, .7)
		kit.cyl(Vector3(0, h * .5, 0), Vector3(.09, h - .1, .09), hex(Palette.STONE), kit.MATTE, Vector3.ZERO, 8)
		kit.puff_box(Vector3(0, h - .06, 0), Vector3(.54, .12, .52), hex(tints[1]), kit.MATTE, Vector3.ZERO, .9)
		kit.soft_box(Vector3(0, h + .1, .245), Vector3(.12, .36, .05), iron, kit.MATTE, Vector3(.05, 0, 0), .6)
		kit.puff_box(Vector3(0, h + .37, .235), Vector3(.5, .52, .13), hex(tints[0]), kit.MATTE, Vector3(.05, 0, 0), .9)
		if arms:
			for x in [-.28, .28]:
				kit.soft_box(Vector3(x, h + .16, .02), Vector3(.06, .05, .36), iron, kit.MATTE, Vector3.ZERO, .8)
				kit.bx(Vector3(x, h + .04, .08), Vector3(.04, .22, .06), iron))

## Waiting-room seat on a beam (origin on the floor, beam and feet are the old ones).
func gate_seat(family: String) -> ArrayMesh:
	return made("Soft gate seat " + family, func() -> void:
		var tints := look(family)
		kit.puff_box(Vector3(0, .445, -.02), Vector3(.54, .11, .5), hex(tints[1]), kit.MATTE, Vector3.ZERO, .9)
		kit.puff_box(Vector3(0, .79, .235), Vector3(.54, .58, .12), hex(tints[0]), kit.MATTE, Vector3(.06, 0, 0), .9)
		kit.soft_box(Vector3(-.295, .61, 0), Vector3(.05, .05, .42), hex(Palette.WOOD), kit.MATTE, Vector3.ZERO, .8))

# ------------------------------------------------------------------------------- finding and clearing

## Town pose of a node without its scale.
func pose(node: Node3D) -> Transform3D:
	var t := town.global_transform.affine_inverse() * node.global_transform
	return Transform3D(t.basis.orthonormalized(), t.origin)

func own_meshes(node: Node) -> Array:
	return node.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.mesh != null)

## Takes the old drawing inside `zones` ([pose, box in that pose]) away: triangles of the merged
## meshes and whole plain pieces (boxes and cylinders). Returns each zone's middle of what lay
## over 20 cm above the pose's origin (the old back), in the pose.
func clear(part: Node3D, zones: Array) -> Array:
	var back := []
	var inverse := []
	var bounds := []
	for z in zones:
		back.append([Vector3.ZERO, 0])
		inverse.append((z[0] as Transform3D).affine_inverse())
		bounds.append((z[0] as Transform3D) * (z[1] as AABB))
	var note := func(i: int, at: Vector3) -> void:
		if at.y > .2:
			back[i][0] += at
			back[i][1] += 1
	for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if node.mesh == null:
			continue
		var to_town := town.global_transform.affine_inverse() * node.global_transform
		var box := to_town * node.get_aabb()
		var near := range(zones.size()).filter(func(i): return (bounds[i] as AABB).intersects(box))
		if near.is_empty():
			continue
		if not node.get_meta("baked_merge", "") in MERGED:
			if not (node.mesh is BoxMesh or node.mesh is CylinderMesh):
				continue
			for i in near:
				var local: AABB = (inverse[i] as Transform3D) * to_town * node.get_aabb()
				if (zones[i][1] as AABB).grow(.004).encloses(local):
					for k in 8: note.call(i, local.get_endpoint(k))
					node.mesh = null
					hidden += 1
					break
			continue
		var old := node.mesh as ArrayMesh
		var copy := ArrayMesh.new()
		var gone := 0
		for s in old.get_surface_count():
			var arrays := old.surface_get_arrays(s)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var kept := PackedInt32Array()
			for t in range(0, index.size(), 3):
				var a := to_town * points[index[t]]
				var hit := -1
				for i in near:
					if not (bounds[i] as AABB).has_point(a):
						continue
					var zone: AABB = zones[i][1]
					var p: Vector3 = inverse[i] * a
					var q: Vector3 = inverse[i] * (to_town * points[index[t + 1]])
					var r: Vector3 = inverse[i] * (to_town * points[index[t + 2]])
					if not (zone.has_point(p) and zone.has_point(q) and zone.has_point(r)):
						continue
					# A floor patch: flat, face up, at the foot of the zone.
					if maxf(p.y, maxf(q.y, r.y)) < zone.position.y + .03 and (to_town.basis * normals[index[t]]).normalized().y > .7:
						continue
					hit = i
					for at in [p, q, r]: note.call(i, at)
					break
				if hit < 0:
					kept.append_array([index[t], index[t + 1], index[t + 2]])
				else:
					gone += 1
			if kept.is_empty():
				continue
			arrays[Mesh.ARRAY_INDEX] = kept
			copy.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			copy.surface_set_material(copy.get_surface_count() - 1, old.surface_get_material(s))
			copy.surface_set_name(copy.get_surface_count() - 1, old.surface_get_name(s))
		if gone > 0:
			node.mesh = copy
			cut += gone
	return back.map(func(b): return b[0] / maxf(b[1], 1))

func put(node: Node3D, mesh: Mesh, at: Transform3D, title := "Soft seat") -> MeshInstance3D:
	var view := MeshInstance3D.new()
	view.name = title
	view.mesh = mesh
	node.add_child(view, true)
	view.global_transform = town.global_transform * at
	return view

## The turn that brings a shape's front (-Z) to `forward` (in the pose).
static func turned(forward: Vector3) -> Basis:
	return Basis(Vector3.UP, atan2(-forward.x, -forward.z))

## Replaces the chairs of the seat nodes `nodes` (origin in the seat, `drop` above the floor).
## `family` picks the colours: func(node, forward in town) -> String. `kind`: chair, office.
func chairs(part: Node3D, nodes: Array, drop: float, family: Callable, width := .5, wood := Palette.WOOD, kind := "chair", reach := .3) -> void:
	assert(not nodes.is_empty(), "soft_seats: no chairs")
	var zones := []
	var tops := []
	var free := []   # false: no seat top of its own, a game's place (Alta Cocina's second customer)
	for node: Node3D in nodes:
		free.append(node.has_meta("sit_position") or not own_meshes(node).is_empty())
		assert(node.scene_file_path == "", "soft_seats: %s is a prefab" % node.name)
		# The old seat top: its sit_position, else its flattest wide own mesh.
		var top := .035
		var at := pose(node)
		if node.has_meta("sit_position"):
			top = (node.get_meta("sit_position") as Vector3).y
		else:
			var widest := 0.0
			for m in own_meshes(node):
				var box: AABB = at.affine_inverse() * town.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
				if box.size.y < .4 and box.size.x * box.size.z > widest:
					widest = box.size.x * box.size.z
					top = box.end.y
		tops.append(top)
		zones.append([at, AABB(Vector3(-reach, -drop - .006, -reach), Vector3(reach * 2, drop + .006 + top + .95, reach * 2))])
	var backs := clear(part, zones)
	for i in nodes.size():
		var node: Node3D = nodes[i]
		var behind: Vector3 = backs[i]
		for m in own_meshes(node):
			if behind == Vector3.ZERO:
				behind = _behind(m, (zones[i][0] as Transform3D).affine_inverse())
			m.mesh = null
		var forward := Vector3(-signf(behind.x), 0, 0) if absf(behind.x) > absf(behind.z) else Vector3(0, 0, -signf(behind.z))
		if node.has_meta("sit_forward"):
			var stored: Vector3 = (node.get_meta("sit_forward") as Vector3).normalized()
			if stored.dot(forward) < .9:
				print("soft_seats: %s back at %s, forward %s" % [node.name, behind.snapped(Vector3.ONE * .01), stored])
			forward = stored
		else:
			assert(behind.length() > .1, "soft_seats: no back at %s" % node.name)
			node.set_meta("sit_forward", forward)
		if free[i]:
			node.set_meta("sit_position", Vector3(0, tops[i], 0) if not node.has_meta("sit_position") else node.get_meta("sit_position"))
			node.set_meta("sit_enabled", true)
		var at: Transform3D = zones[i][0]
		var tint: String = family.call(node, at.basis * forward)
		var h: float = snappedf(drop + tops[i], .01)
		var mesh := office(tint, h, false) if kind == "stool office" else office(tint, h) if kind == "office" else chair(tint, h, width, wood)
		put(node, mesh, at * Transform3D(turned(forward), Vector3(0, -drop, 0)))

## The middle of the corners of `view` over 20 cm above the seat, in the pose `into` leads to.
func _behind(view: MeshInstance3D, into: Transform3D) -> Vector3:
	var sum := Vector3.ZERO
	var count := 0
	for s in view.mesh.get_surface_count():
		for p in view.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
			var at: Vector3 = into * (town.global_transform.affine_inverse() * (view.global_transform * p))
			if at.y > .2:
				sum += at
				count += 1
	return sum / maxf(count, 1)

func done(title: String) -> void:
	var tris := 0
	for key in meshes:
		for s in meshes[key].get_surface_count():
			tris += meshes[key].surface_get_array_index_len(s) / 3
	print("soft_seats %s: %d meshes of %d triangles together, %d old triangles and %d old pieces gone" % [title, meshes.size(), tris, cut, hidden])

static func seats(part: Node, keep: Callable) -> Array:
	return part.find_children("*", "Node3D", true, false).filter(func(n): return (n.get_meta("sit_enabled", false) or str(n.get_meta("word_key", "")) == "chair") and keep.call(n))

func same_height(node: Node3D, y: float) -> bool:
	return absf(pose(node).origin.y - y) < .012

## Plain boxes under `node` become one soft mesh each kind: same sizes, same places.
func soften(node: Node3D, tint: Callable) -> void:
	for view: MeshInstance3D in own_meshes(node):
		if not view.mesh is BoxMesh:
			continue
		var size: Vector3 = (view.mesh as BoxMesh).size
		var thin: float = size[size.min_axis_index()]
		var colour: Color = tint.call(view, size)
		view.mesh = made("Soft part %s %s" % [size, hex(colour)], func() -> void:
			if thin < .1: kit.soft_box(Vector3.ZERO, size, hex(colour), kit.MATTE, Vector3.ZERO, .8)
			else: kit.puff_box(Vector3.ZERO, size, hex(colour), kit.MATTE, Vector3.ZERO, .7))
		view.material_override = null
		for s in view.get_surface_override_material_count():
			view.set_surface_override_material(s, null)

# ------------------------------------------------------------------------------- rooms

func bakery() -> void:
	var part: Node3D = town.get_node("Buildings/BakeryCafe")
	var room := part.get_node("Interior")
	chairs(part, seats(room, func(n): return same_height(n, .49)), .461,
			func(_n, f): return "rose" if absf(f.z) > absf(f.x) else "cream")
	_booths(part, seats(room, func(n): return same_height(n, .51)), Vector2(2.0, .56), .75, "rose", true)
	for top in room.find_children("*", "Node3D", true, false):
		if str(top.get_meta("word_key", "")) == "table":
			soften(top, func(_v, _s): return Palette.TRIM)
	done("bakery")

## Long upholstered benches: new cushions and a padded back. `full`: the old back was one slab
## `tall` high over the cushion's middle (cut away); else a pad is set before the old shell.
func _booths(part: Node3D, nodes: Array, size: Vector2, tall: float, family: String, full: bool) -> void:
	var zones := []
	for node: Node3D in nodes:
		var forward: Vector3 = (node.get_meta("sit_forward") as Vector3).normalized()
		var at := pose(node) * Transform3D(turned(forward), Vector3.ZERO)
		var half := size.x * .5 + .015
		zones.append([at, AABB(Vector3(-half, -.064, -size.y * .5 - .02), Vector3(half * 2, .064 + tall + .1, size.y + .12))
				if full else AABB(Vector3(-half, -.064, -size.y * .5 - .02), Vector3(half * 2, .128, size.y + .04))])
	clear(part, zones)
	for i in nodes.size():
		for m in own_meshes(nodes[i]):
			m.mesh = null
		var node: Node3D = nodes[i]
		if not node.has_meta("sit_position"):
			node.set_meta("sit_position", Vector3(0, .05, 0))
		put(node, made("Soft booth %s %s" % [size, family], func() -> void:
			var tints := look(family)
			kit.puff_box(Vector3.ZERO, Vector3(size.x - .01, .12, size.y), hex(tints[1]), kit.MATTE, Vector3.ZERO, .9)
			if full:
				kit.puff_box(Vector3(0, tall * .5 + .02, size.y * .5 - .02), Vector3(size.x - .01, tall + .08, .17), hex(tints[0]), kit.MATTE, Vector3.ZERO, .85)
			else:
				kit.puff_box(Vector3(0, .37, size.y * .5 + .035), Vector3(size.x - .08, .56, .1), hex(tints[0]), kit.MATTE, Vector3.ZERO, .9)), zones[i][0], "Soft booth")

func taqueria() -> void:
	var part: Node3D = town.get_node("TaqueriaSite")
	var tables := part.find_children("*", "Node3D", true, false).filter(func(n): return str(n.get_meta("word_key", "")) == "table")
	# One colour a table: three calm families instead of six loud ones.
	chairs(part, seats(part, func(n): return same_height(n, .53)), .451, func(n, _f):
		var best := 0
		for i in tables.size():
			if tables[i].global_position.distance_to(n.global_position) < tables[best].global_position.distance_to(n.global_position): best = i
		return ["coral", "teal", "sun"][best % 3], .5, Palette.WOOD_DARK)
	done("taqueria")

func burger() -> void:
	var part: Node3D = town.get_node("BurgerSite/Burger")
	var count := 0
	for node in part.find_children("*", "Node3D", true, false):
		var word := str(node.get_meta("word_key", ""))
		if not word in ["chair", "bench"] or not node.has_node("Model") or not node.has_node("Seat"):
			continue
		var model: MeshInstance3D = node.get_node("Model")
		var seat: MeshInstance3D = node.get_node("Seat")
		if word == "chair":
			var family := "diner green" if _green(model.mesh) else "diner red"
			model.mesh = chair(family, .525, .48, Palette.WOOD, false)
			seat.mesh = cushion(family, .525, .48)
		else:
			model.mesh = made("Soft diner booth", func() -> void:
				kit.bx(Vector3(0, .2, -.02), Vector3(1.3, .4, .46), hex(Palette.accent("coral", 2)))
				kit.puff_box(Vector3(0, .86, .2), Vector3(1.32, .96, .17), hex(Palette.accent("coral", 2)), kit.MATTE, Vector3.ZERO, .85))
			var box := seat.mesh.get_aabb()
			seat.mesh = made("Soft diner booth seat", func() -> void:
				kit.puff_box(Vector3(0, box.end.y - .06, box.get_center().z), Vector3(1.3, .12, box.size.z), hex(Palette.accent("coral", 1)), kit.MATTE, Vector3.ZERO, .9))
		count += 1
	assert(count == 52, "soft_seats burger: %d" % count)
	done("burger")

static func _green(mesh: Mesh) -> bool:
	for s in mesh.get_surface_count():
		for c: Color in mesh.surface_get_arrays(s)[Mesh.ARRAY_COLOR]:
			if c.g > c.r + .15: return true
			if c.r > c.g + .3: return false
	return false

func airport() -> void:
	var part: Node3D = town.get_node("Airport")
	var room := part.get_node("Terminal/Interior")
	chairs(part, seats(room, func(n): return str(n.get_meta("word_key", "")) == "chair"), .461, func(_n, _f): return "sky", .46, Palette.WOOD, "chair", .27)
	for node in seats(room, func(n): return str(n.get_meta("word_key", "")) == "seat"):
		for m in own_meshes(node):
			m.mesh = null
		put(node, gate_seat("sky"), pose(node) * Transform3D(turned(node.get_meta("sit_forward")), Vector3.ZERO))
	done("airport")

func tower() -> void:
	_office_chairs(town.get_node("Airport/ControlTower"), func(_n): return "sky")
	done("control tower")

func _office_chairs(part: Node3D, family: Callable) -> void:
	for node: Node3D in part.find_children("*", "Node3D", true, false):
		if str(node.get_meta("word_key", "")) != "office chair":
			continue
		assert(node.scene_file_path == "")
		var tint: String = family.call(node)
		for m in own_meshes(node):
			m.mesh = null
			if m.get_child_count() == 0 and m.get_meta_list().is_empty(): m.queue_free()
		put(node, office(tint, snappedf((node.get_meta("sit_position") as Vector3).y, .01)), pose(node) * Transform3D(turned(node.get_meta("sit_forward")), Vector3.ZERO))

func furniture() -> void:
	var first := [true]
	_office_chairs(town.get_node("Buildings/FurnitureStore"), func(_n):
		first[0] = not first[0]
		return "coral" if first[0] else "sky")
	done("furniture store")

func alta() -> void:
	var top: Node3D = town.get_node("Restaurants")   # the merged pieces hang here
	var part: Node3D = top.get_node("Pizza")
	chairs(top, seats(part, func(n): return same_height(n, .53)), .451, func(_n, _f): return "clay", .5, Palette.WOOD_DARK)
	_booths(top, seats(part, func(n): return same_height(n, .58)), Vector2(2.34, .52), 0.0, "clay", false)
	for node in seats(part, func(n): return same_height(n, .82)):
		for m in own_meshes(node):
			m.mesh = null
		put(node, made("Soft bar stool", func() -> void:
			kit.ball(Vector3(0, -.02, 0), Vector3(.48, .12, .48), hex(Palette.TERRACOTTA), kit.MATTE, Vector3.ZERO, 14)), pose(node))
	done("alta cocina")

func bank() -> void:
	var part: Node3D = town.get_node("RelocatedSites/Bank")
	chairs(part, seats(part, func(n): return str(n.get_meta("word_key", "")) == "chair" and not n.has_node("Model")), .461, func(_n, _f): return "sky", .56, Palette.WOOD, "chair", .36)
	chairs(part, seats(part, func(n): return String(n.name).begins_with("Teller chair seat")), .481, func(_n, _f): return "sky", .5, Palette.WOOD, "stool office")
	for node in seats(part, func(n): return str(n.get_meta("word_key", "")) == "sofa"):
		soften(node, func(_v, size: Vector3):
			if size.y < .1: return Palette.WOOD
			return Palette.accent("sky", 0) if absf(size.y - .14) < .01 else Palette.accent("sky", 1))
	done("bank")

func police() -> void:
	var part: Node3D = town.get_node("RelocatedSites/Police")
	chairs(part, seats(part, func(n): return str(n.get_meta("word_key", "")) == "chair"), .461, func(_n, _f): return "sky", .54, Palette.WOOD, "chair", .33)
	done("police")

func warehouse() -> void:
	var part: Node3D = town.get_node("Warehouse")
	chairs(part, seats(part, func(n): return str(n.get_meta("word_key", "")) == "chair"), .47, func(_n, _f): return "teal", .54, Palette.WOOD, "chair", .31)
	done("warehouse")

func school() -> void:
	var library: Node3D = town.get_node("RelocatedSites/Library")
	chairs(library, seats(library, func(n): return str(n.get_meta("word_key", "")) == "chair"), .451, func(_n, _f): return "meadow", .56, Palette.WOOD, "chair", .35)
	var canteen: Node3D = town.get_node("Buildings/School/Campus/Canteen")
	var tables := 0
	var benches := 0
	for node: Node3D in canteen.find_children("*", "Node3D", true, false):
		var views := own_meshes(node)
		if views.is_empty() or not views[0].mesh is BoxMesh:
			continue
		var size: Vector3 = views[0].mesh.size
		if str(node.get_meta("word_key", "")) == "table":
			for m in views: m.mesh = null
			put(node, made("Soft canteen table", func() -> void:
				kit.puff_box(Vector3(0, -.01, 0), Vector3(2.6, .08, 1.1), hex(Palette.TRIM), kit.MATTE, Vector3.ZERO, .85)
				kit.soft_box(Vector3(0, -.09, 0), Vector3(2.2, .09, .16), hex(Palette.WOOD), kit.MATTE, Vector3.ZERO, .5)
				for x in [-1.0, 1.0]:
					for z in [-.36, .36]:
						kit.cyl(Vector3(x, -.4, z), Vector3(.12, .7, .12), hex(Palette.WOOD), kit.MATTE, Vector3(PI, 0, 0), 8, .72)), pose(node))
			tables += 1
		elif node.get_meta("sit_enabled", false) and size.is_equal_approx(Vector3(2.4, .46, .35)):
			for m in views: m.mesh = null
			put(node, made("Soft canteen bench", func() -> void:
				kit.puff_box(Vector3(0, .17, 0), Vector3(2.4, .12, .38), hex(Palette.accent("coral", 0)), kit.MATTE, Vector3.ZERO, .9)
				kit.soft_box(Vector3(0, .095, 0), Vector3(2.32, .05, .33), hex(Palette.WOOD), kit.MATTE, Vector3.ZERO, .6)
				for x in [-.98, .98]:
					for z in [-.11, .11]:
						kit.cyl(Vector3(x, -.08, z), Vector3(.09, .32, .09), hex(Palette.WOOD), kit.MATTE, Vector3(PI, 0, 0), 6, .75)), pose(node))
			if not node.has_meta("sit_position"):
				node.set_meta("sit_position", Vector3(0, .23, 0))
			benches += 1
	assert(tables == 8 and benches == 16, "soft_seats canteen: %d tables, %d benches" % [tables, benches])
	done("school")

func home() -> void:
	var part: Node3D = town.get_node("RelocatedSites/Home")
	var dining := part.find_children("*", "Node3D", true, false).filter(func(n): return str(n.get_meta("word_key", "")) == "chair" and same_height(n, .46) and own_meshes(n).size() == 1 and own_meshes(n)[0].mesh is BoxMesh and is_equal_approx(own_meshes(n)[0].mesh.size.y, .18))
	assert(dining.size() == 6, "soft_seats home: %d dining chairs" % dining.size())
	chairs(part, dining, .461, func(_n, _f): return "home", .68, Palette.WOOD, "chair", .4)
	for k in 4:
		var node: Node3D = part.get_node("MahjongTable/Mahjong chair %d" % (k + 1))
		for m in own_meshes(node):
			m.mesh = null
		node.set_meta("sit_enabled", true)
		put(node, chair("coral", snappedf((node.get_meta("sit_position") as Vector3).y, .01), .66), pose(node) * Transform3D(turned(node.get_meta("sit_forward")), Vector3.ZERO))
	done("home")

## The home's strong orange-brown floor in a lighter plain wood (user, 23 Dec 2026); the skirting stays.
const HOME_FLOOR := Color("dcb98c")

func home_floor() -> void:
	fresh_names()
	var low := func(corners) -> bool: return Array(corners).all(func(p): return p.y < .12)
	var corners := 0
	var pieces := 0
	for part: Node3D in [town.get_node("RelocatedSites/Home"), town.get_node("Buildings/HouseStructure")]:
		corners += Seaside.paint_merged(town, part, {"b97e4a": HOME_FLOOR}, low, MERGED)
		for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			if view.mesh == null or view.has_meta("baked_merge"):
				continue
			var box := town.global_transform.affine_inverse() * view.global_transform * view.get_aabb()
			if box.end.y < .12 and box.size.x * box.size.z > 2.0:
				var painted := Seaside.paint_pieces(view, {"b97f4a": HOME_FLOOR})
				pieces += painted
				if painted: print("soft_seats home floor: ", view.get_path(), " ", box)
	print("soft_seats home floor: %d corners, %d pieces" % [corners, pieces])
	assert(corners + pieces > 0)

## The clothing store gets the cream ceiling every other shop has: a thin panel under the flat roof,
## which stays pink outside (the crimson band round the walls stays too), its dark rear wall BonBon's
## pink and its brown counters the town's wood.
func clothing() -> void:
	fresh_names()
	var part: Node3D = town.get_node("Buildings/ClothingStore")
	var roof: MeshInstance3D = part.get_node("FlatRoof/Visual")
	var cream := (roof.get_active_material(0) as BaseMaterial3D).duplicate() as BaseMaterial3D
	cream.albedo_color = Palette.WALL_CREAM
	var under := (town.global_transform.affine_inverse() * roof.global_transform * roof.get_aabb()).position.y
	var panel := BoxMesh.new()
	panel.size = Vector3(15.3, .02, 11.7)   # its edges end inside the walls
	panel.material = cream
	put(part, panel, Transform3D(Basis.IDENTITY, Vector3(-137.0, under - .011, 164.0)), "Ceiling panel")
	var painted := Seaside.paint_merged(town, part, {"6c8278": Palette.PIG, "9c6b33": Palette.WOOD}, Callable(), ["room", "area"])
	print("soft_seats clothing: panel under %.2f, %d corners" % [under, painted])
	assert(painted > 0)
