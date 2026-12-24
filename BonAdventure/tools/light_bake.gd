extends RefCounted
## Room light baked into the buildings (13 Dec 2026, docs/evidence/shrink-and-light-20261213;
## docs/guides/performance/README.md "Baked room light"). tools/shell_bake.gd runs this on every
## unit it bakes, on the unit's merged meshes, before it builds the far stand-in:
## - Triangles inside a room (_indoors(): a solid or drawn roof overhead, solid on at least 7 of 8
##   sides; the flat surface around a piece votes, _in_room()) leave
##   "Baked shell" / "Baked pieces" for one "Baked room" mesh (meta baked_merge = "room") per
##   part, cell, range and layers, all in one unshaded material (materials/rooms/). Long edges are
##   split to SPLIT metres first, so the light can change across a wall or floor.
## - Their light goes into the vertex alpha: the unit's lamps (Godot's own falloff, with a ray to
##   the lamp so walls stop it) and darker corners (short rays). The colour itself stays in rgb,
##   so a later bake works the light out again from the lamps as they are then.
## - The lamps are kept in the scene, hidden (meta "baked_lamp"), so they cost nothing at
##   runtime. Lights that scripts make at runtime (lifts, sirens) are not touched.
## Left lit as before: everything outdoors, textured, metal, glowing or double-sided finishes, and
## whatever the shell merge left out (doors, word props, repeated heavy props).
## VT_LIGHT_BAKE=0 skips it.
const BakeNames := preload("res://tools/bake_names.gd")
const ROOM_MATERIAL := "res://materials/rooms/baked_room.tres"
## The same number as materials/rooms/baked_room.gdshader LIGHT_MAX.
const LIGHT_MAX := 1.3
## Light 1.0 is the plain indoor fill (data/day_night.json indoor.ambient_energy), which everything
## not baked gets. A spot no lamp reaches has this much, so a baked wall matches its neighbours.
const UNLIT := 0.94
## Most light the lamps add (they level off toward it, so nothing burns out).
const LAMP_MOST := 0.34
const SPLIT := 3.0
const CORNER_REACH := 1.2
const CORNER_DARK := 0.28
# Ceilings above this height get no corner shade (see _light()).
const TALL_CEILING := 6.0
const ROOF_REACH := 14.0
const WALL_REACH := 30.0
## Neighbouring pieces of one flat surface decide together (_votes), counted in cells this wide.
const VOTE_CELL := 3.0
var counts := {}
var space: PhysicsDirectSpaceState3D
var town: Node3D
var _lamps: Array = []
var _corner_rays: Array[Vector3] = []
var _indoor_known := {}
var _light_known := {}
var _votes := {}
## Drawn surfaces that can be a roof, [a, b, c] by 2 m ground cell: the home's ceilings have no
## collision (13 Dec 2026).
var _roofs := {}
const ROOF_CELL := 2.0
const ROOF_PIECE := 3.0
var _room_material: Material = load(ROOM_MATERIAL)

func count(key: String, amount := 1) -> void:
	counts[key] = counts.get(key, 0) + amount

func setup(loaded_town: Node3D, physics: PhysicsDirectSpaceState3D) -> void:
	town = loaded_town
	space = physics
	for i in 12:
		var up := 1.0 - (i + 0.5) / 12.0
		var turn := i * 2.399963
		_corner_rays.append(Vector3(cos(turn) * sqrt(1.0 - up * up), up, sin(turn) * sqrt(1.0 - up * up)))

## Bakes the lamps and corners of the unit made of `parts`.
func run(parts: Array, cell_size: float) -> void:
	_lamps.clear()
	_indoor_known.clear()
	_light_known.clear()
	_votes.clear()
	_roofs.clear()
	for part: Node3D in parts:
		var lights := part.find_children("*", "OmniLight3D", true, false)
		for light: OmniLight3D in lights:
			if light.owner == null or light.get_script() != null or not (light.visible or light.has_meta("baked_lamp")):
				continue
			light.set_meta("baked_lamp", true)
			light.visible = false
			_lamps.append([light.global_position, light.omni_range, light.omni_attenuation, light.light_energy])
			count("lamps baked")
	for part: Node3D in parts:
		for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			# Also pieces left out of the merge: the home's ceiling and roof are their own nodes.
			if node.owner == null or node.mesh == null or node.get_meta("baked_merge", "") == "far":
				continue
			var size := (node.global_transform * node.mesh.get_aabb()).size
			if size.x > ROOF_PIECE and size.z > ROOF_PIECE:
				_add_roofs(node)
	for part: Node3D in parts:
		for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			if node.get_meta("baked_merge", "") in ["shell", "area"]:
				_vote(node)
	var rooms := {}
	for part: Node3D in parts:
		var to_part := part.global_transform.affine_inverse()
		for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			if node.get_meta("baked_merge", "") in ["shell", "area", "room"]:
				_take_rooms(node, part, to_part, cell_size, rooms)
	for key in rooms:
		var entry: Dictionary = rooms[key]
		var low := Vector3(INF, INF, INF)
		var high := -low
		for v: Vector3 in entry.vertices:
			low = low.min(v)
			high = high.max(v)
		var centre := (low + high) * 0.5
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = Transform3D(Basis.IDENTITY, -centre) * (entry.vertices as PackedVector3Array)
		# The room shader is unshaded and never reads normals. 16-bit positions need the array, so it
		# is one constant: it packs to almost nothing and lets mesh_shrink.gd share more corners.
		var up := PackedVector3Array()
		up.resize((entry.vertices as PackedVector3Array).size())
		up.fill(Vector3.UP)
		arrays[Mesh.ARRAY_NORMAL] = up
		arrays[Mesh.ARRAY_COLOR] = entry.colours
		var indices := PackedInt32Array(range(entry.vertices.size()))
		arrays[Mesh.ARRAY_INDEX] = indices
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(0, _room_material)
		var piece := MeshInstance3D.new()
		piece.mesh = mesh
		piece.position = centre
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.visibility_range_end = key[2]
		piece.layers = key[3]
		piece.set_meta("baked_merge", "room")
		BakeNames.add(key[0], piece, "Baked room")
		piece.owner = town
		count("baked room meshes")
		count("room triangles", indices.size() / 3)

func _add_roofs(node: MeshInstance3D) -> void:
	var faces := node.global_transform * node.mesh.get_faces()
	for i in range(0, faces.size() - 2, 3):
		var a := faces[i]
		var b := faces[i + 1]
		var c := faces[i + 2]
		var across := (b - a).cross(c - a)
		if absf(across.y) < 0.5 or absf(across.normalized().y) < 0.3:
			continue
		var low := a.min(b).min(c)
		var high := a.max(b).max(c)
		for x in range(floori(low.x / ROOF_CELL), floori(high.x / ROOF_CELL) + 1):
			for z in range(floori(low.z / ROOF_CELL), floori(high.z / ROOF_CELL) + 1):
				var cell := Vector2i(x, z)
				if not _roofs.has(cell):
					_roofs[cell] = []
				_roofs[cell].append([a, b, c])

func _roof_drawn(from: Vector3) -> bool:
	for t: Array in _roofs.get(Vector2i(floori(from.x / ROOF_CELL), floori(from.z / ROOF_CELL)), []):
		if maxf(t[0].y, maxf(t[1].y, t[2].y)) < from.y + 0.5:
			continue
		var hit: Variant = Geometry3D.ray_intersects_triangle(from, Vector3.UP, t[0], t[1], t[2])
		if hit != null and hit.y > from.y + 0.5 and hit.y < from.y + ROOF_REACH:
			return true
	return false

# Counts, per patch of each flat surface, how much of it is indoors.
func _vote(node: MeshInstance3D) -> void:
	var pose := node.global_transform
	for s in node.mesh.get_surface_count():
		if not _plain_finish(node.mesh.surface_get_material(s)):
			continue
		var arrays := node.mesh.surface_get_arrays(s)
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for i in range(0, indices.size() - 2, 3):
			var corners: Array = []
			for j in 3:
				var v := indices[i + j]
				corners.append([pose * arrays[Mesh.ARRAY_VERTEX][v], (pose.basis * arrays[Mesh.ARRAY_NORMAL][v]).normalized(), Color.WHITE, Vector3.ZERO, Vector3.UP])
			for piece: Array in _split(corners):
				var area: float = ((piece[1][0] - piece[0][0]) as Vector3).cross(piece[2][0] - piece[0][0]).length()
				var key := _patch(piece)
				var sum: Vector2 = _votes.get(key, Vector2.ZERO)
				_votes[key] = sum + Vector2(area if _indoors(piece) else 0.0, area)

# [facing, distance of the plane, cell]: the patch of flat surface a piece lies in.
func _patch(piece: Array) -> Array:
	var normal: Vector3 = (piece[0][1] + piece[1][1] + piece[2][1]).normalized()
	var middle: Vector3 = (piece[0][0] + piece[1][0] + piece[2][0]) / 3.0
	var facing := Vector3i((normal * 10.0).round())
	return [facing, roundi(middle.dot(Vector3(facing).normalized()) * 20.0 + 0.23), Vector3i((middle / VOTE_CELL).floor())]

# One ray through a doorway must not leave a single lit triangle in a baked wall (airport and
# warehouse, 13 Dec 2026): the surface around a piece decides, not the piece alone.
func _in_room(piece: Array) -> bool:
	var key := _patch(piece)
	var sum := Vector2.ZERO
	for x in range(-1, 2):
		for y in range(-1, 2):
			for z in range(-1, 2):
				sum += _votes.get([key[0], key[1], key[2] + Vector3i(x, y, z)], Vector2.ZERO)
	return _indoors(piece) if sum.y <= 0.0 else sum.x > sum.y * 0.5

# Moves the room triangles of a merged mesh into `rooms`; what is left stays in the node.
func _take_rooms(node: MeshInstance3D, part: Node3D, to_part: Transform3D, cell_size: float, rooms: Dictionary) -> void:
	var mesh: ArrayMesh = node.mesh
	var pose := node.global_transform
	var local := to_part * pose
	var was_room: bool = node.get_meta("baked_merge") == "room"
	var at := town.global_transform.affine_inverse() * node.global_position
	var size := cell_size if node.visibility_range_end == 0.0 else minf(cell_size, node.visibility_range_end * 0.25)
	var key := [part, Vector2i(floori(at.x / size), floori(at.z / size)), node.visibility_range_end, node.layers]
	var rest := ArrayMesh.new()
	var moved := 0
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var material := mesh.surface_get_material(s)
		if not was_room and not _plain_finish(material):
			rest.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			rest.surface_set_material(rest.get_surface_count() - 1, material)
			count("surfaces left lit (finish)")
			continue
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var left := PackedInt32Array()
		var extra_vertices := PackedVector3Array()
		var extra_normals := PackedVector3Array()
		var extra_colours := PackedColorArray()
		for i in range(0, indices.size() - 2, 3):
			var corners: Array = []
			for j in 3:
				var v := indices[i + j]
				corners.append([pose * vertices[v], (pose.basis * normals[v]).normalized(), colours[v], vertices[v], normals[v]])
			var pieces: Array = [corners] if was_room else _split(corners)
			var inside: Array = []
			var outside: Array = []
			for piece: Array in pieces:
				if was_room or _in_room(piece):
					inside.append(piece)
				else:
					outside.append(piece)
			if not inside.is_empty():
				if not rooms.has(key):
					rooms[key] = {"vertices": PackedVector3Array(), "normals": PackedVector3Array(), "colours": PackedColorArray()}
				var entry: Dictionary = rooms[key]
				for piece: Array in inside:
					var middle: Vector3 = (piece[0][0] + piece[1][0] + piece[2][0]) / 3.0
					for corner: Array in piece:
						entry.vertices.append(local * (corner[3] as Vector3))
						entry.normals.append((local.basis * (corner[4] as Vector3)).normalized())
						var colour: Color = corner[2]
						colour.a = _light(corner[0], corner[1], middle) / LIGHT_MAX
						entry.colours.append(colour)
				moved += inside.size()
			if inside.is_empty():
				left.append_array([indices[i], indices[i + 1], indices[i + 2]])
			else:
				for piece: Array in outside:
					for corner: Array in piece:
						left.append(vertices.size() + extra_vertices.size())
						extra_vertices.append(corner[3])
						extra_normals.append(corner[4])
						extra_colours.append(corner[2])
		if left.is_empty():
			continue
		vertices.append_array(extra_vertices)
		normals.append_array(extra_normals)
		colours.append_array(extra_colours)
		var kept := _only_used(vertices, normals, colours, left)
		rest.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, kept)
		rest.surface_set_material(rest.get_surface_count() - 1, material)
	if moved == 0:
		return
	count("triangles moved to rooms", moved)
	if rest.get_surface_count() == 0:
		node.get_parent().remove_child(node)
		node.free()
	else:
		node.mesh = rest

static func _only_used(vertices: PackedVector3Array, normals: PackedVector3Array, colours: PackedColorArray, indices: PackedInt32Array) -> Array:
	var place := {}
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	for i in indices.size():
		var old := indices[i]
		if not place.has(old):
			place[old] = v.size()
			v.append(vertices[old])
			n.append(normals[old])
			c.append(colours[old])
		indices[i] = place[old]
	out[Mesh.ARRAY_VERTEX] = v
	out[Mesh.ARRAY_NORMAL] = n
	out[Mesh.ARRAY_COLOR] = c
	out[Mesh.ARRAY_INDEX] = indices
	return out

# A shared finish whose whole look is its vertex colour (render_culling.gd _tint()): no texture, glow,
# metal or second side.
static func _plain_finish(material: Material) -> bool:
	if not material is StandardMaterial3D:
		return false
	var base := material as StandardMaterial3D
	if not base.vertex_color_use_as_albedo or not base.vertex_color_is_srgb or base.albedo_color != Color.WHITE \
			or base.emission_enabled or base.metallic > 0.3 or base.cull_mode != BaseMaterial3D.CULL_BACK \
			or base.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED or base.next_pass != null:
		return false
	for i in BaseMaterial3D.TEXTURE_MAX:
		if base.get_texture(i) != null:
			return false
	return true

# Halves every edge longer than SPLIT until none is. An edge is split by its own length alone, so
# two triangles sharing one split it at the same point and no gap opens.
func _split(triangle: Array) -> Array:
	var done: Array = []
	var pending: Array = [triangle]
	while not pending.is_empty():
		var t: Array = pending.pop_back()
		var longest := -1
		var length := SPLIT
		for i in 3:
			var reach: float = (t[i][0] as Vector3).distance_to(t[(i + 1) % 3][0])
			if reach > length + 0.0001:
				length = reach
				longest = i
		if longest < 0:
			done.append(t)
			continue
		var a: Array = t[longest]
		var b: Array = t[(longest + 1) % 3]
		var c: Array = t[(longest + 2) % 3]
		var m := [(a[0] + b[0]) * 0.5, (a[1] + b[1]).normalized(), (a[2] as Color).lerp(b[2], 0.5), (a[3] + b[3]) * 0.5, (a[4] + b[4]).normalized()]
		pending.append([a, m, c])
		pending.append([m, b, c])
	return done

func _hits(from: Vector3, to: Vector3, skip: Array[RID] = []) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = skip
	return not space.intersect_ray(query).is_empty()

# Enclosed: a roof overhead, solid or drawn, and something solid on at least 7 of 8 sides, seen from just off the surface.
func _indoors(triangle: Array) -> bool:
	var normal: Vector3 = (triangle[0][1] + triangle[1][1] + triangle[2][1]).normalized()
	var from: Vector3 = (triangle[0][0] + triangle[1][0] + triangle[2][0]) / 3.0 + normal * 0.08
	var key := [from.snapped(Vector3.ONE * 0.5), normal.snapped(Vector3.ONE * 0.5)]
	if _indoor_known.has(key):
		return _indoor_known[key]
	var inside := _hits(from, from + Vector3.UP * ROOF_REACH) or _roof_drawn(from)
	var open := 0
	if inside:
		for i in 8:
			var way := Vector3(cos(i * PI / 4.0 + 0.2), 0.0, sin(i * PI / 4.0 + 0.2))
			if not _hits(from, from + way * WALL_REACH):
				open += 1
				if open > 1:
					inside = false
					break
	_indoor_known[key] = inside
	return inside

# The light at a room vertex, 1.0 = the plain indoor fill (see the header).
func _light(vertex: Vector3, normal: Vector3, middle: Vector3) -> float:
	var key := [vertex.snapped(Vector3.ONE * 0.02), normal.snapped(Vector3.ONE * 0.1)]
	if _light_known.has(key):
		return _light_known[key]
	# Just off the surface and toward the triangle's middle, so a corner does not start in the next wall.
	var from := vertex + normal * 0.05 + (middle - vertex).limit_length(0.08)
	var skip: Array[RID] = []
	var point := PhysicsPointQueryParameters3D.new()
	point.position = from
	for hit in space.intersect_point(point, 4):
		skip.append(hit.rid)
	var lamp_light := 0.0
	for lamp in _lamps:
		var away: Vector3 = lamp[0] - from
		var distance := away.length()
		if distance >= lamp[1] or distance < 0.01:
			continue
		var facing := maxf((normal.dot(away / distance) + 0.3) / 1.3, 0.0)
		if facing <= 0.0:
			continue
		if distance > 0.6 and _hits(from, lamp[0] - away / distance * 0.5, skip):
			continue
		var fall: float = maxf(1.0 - pow(distance / lamp[1], 4.0), 0.0)
		lamp_light += lamp[3] * fall * fall * pow(maxf(distance, 0.5), -lamp[2]) * facing
	var blocked := 0.0
	var total := 0.0
	var side := normal.cross(Vector3.UP if absf(normal.y) < 0.9 else Vector3.RIGHT).normalized()
	var turn := Basis(side, normal, side.cross(normal))
	for ray in _corner_rays:
		total += ray.y
		if _hits(from, from + turn * ray * CORNER_REACH, skip):
			blocked += ray.y
	var lit := UNLIT + LAMP_MOST * (1.0 - exp(-lamp_light / LAMP_MOST))
	# A high ceiling (the school's 8.5 m sports hall, 15 Dec 2026) is split into 3 m pieces, so its
	# corner shade came out as jagged patches across the whole ceiling: leave it evenly lit.
	if normal.y < -0.9 and from.y > TALL_CEILING:
		blocked = 0.0
	lit = clampf(lit * (1.0 - CORNER_DARK * blocked / total), 0.0, LIGHT_MAX)
	_light_known[key] = lit
	return lit
