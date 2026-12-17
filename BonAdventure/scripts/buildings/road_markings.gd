extends RefCounted
## Painted lines on the loop road (16 Dec 2026, user: "make sure all the roads are lined";
## docs/evidence/road-lines-20261216/NOTES.md). The road ribbon "Curving neighborhood road" (one
## mesh, 463 pairs of edge vertices, 10.8 town units wide) gets UVs, across (x: 0 at the first
## edge, 1 at the second) and along (y: distance in town units). A one-row mask texture, one texel
## per MASK_STEP along the road, says where each line may show: red the first edge line, green
## the centre line, blue the second edge line. `shaders/road.gdshader` paints an even dashed yellow
## centre line and solid white edge lines from them on the road's own material, so nothing new is
## drawn. Lines stop at the zebra crossings, and an edge line stops where the sidewalk beside it
## has a gap (drive mouths and lot frontages). The old separate yellow dashes ("Road center
## marking", 58 boxes about 15 m apart) are removed. Driveways and car parks keep the plain
## asphalt (the shader's `markings` is off there).
const ROAD := "Curving neighborhood road"
const SIDEWALKS := ["Loop road sidewalks", "Loop road curbs"]
const MASK_STEP := 0.25
## Gap round a zebra crossing, before and after its stripes (town units).
const CROSSING_MARGIN := 1.2
## How far past the road's edge a sidewalk must be found for an edge line to show.
const SIDEWALK_PROBE := 1.0
const CELL := 4.0

var town: Node3D
var road: MeshInstance3D
var left := PackedVector2Array()
var right := PackedVector2Array()
var along := PackedFloat32Array()
var length := 0.0
var _cells := {}

func _init(town_node: Node3D) -> void:
	town = town_node
	road = town.get_node(ROAD)
	var vertices: PackedVector3Array = road.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var to_town := _to_town(road)
	for i in range(0, vertices.size() - 1, 2):
		var a: Vector3 = to_town * vertices[i]
		var b: Vector3 = to_town * vertices[i + 1]
		left.append(Vector2(a.x, a.z))
		right.append(Vector2(b.x, b.z))
	along.resize(left.size())
	for i in range(1, left.size()):
		length += centre(i - 1).distance_to(centre(i))
		along[i] = length
	for title in SIDEWALKS:
		_add_faces(town.get_node(title), true)
	# Drives and car parks: the other users of the road's asphalt.
	for node in town.find_children("*", "MeshInstance3D", true, false):
		if node != road and node.mesh != null and _is_asphalt(node):
			_add_faces(node, false)

func centre(i: int) -> Vector2:
	return (left[i] + right[i]) * .5

func width() -> float:
	return left[0].distance_to(right[0])

func _to_town(node: Node3D) -> Transform3D:
	var t := Transform3D()
	var n: Node = node
	while n != town and n != null:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t

func _is_asphalt(node: MeshInstance3D) -> bool:
	var material: Material = node.material_override
	if material == null and node.mesh.get_surface_count() > 0:
		material = node.mesh.surface_get_material(0)
	return material is ShaderMaterial and material.shader != null and material.shader.resource_path.ends_with("road.gdshader")

## Top faces (as seen from above) of a node's meshes, bucketed by CELL: [a, b, c, heights, paving].
func _add_faces(node: Node, paving: bool) -> void:
	for mesh_node in [node] + node.find_children("*", "MeshInstance3D", true, false):
		if not mesh_node is MeshInstance3D or mesh_node.mesh == null:
			continue
		var t := _to_town(mesh_node)
		var faces: PackedVector3Array = mesh_node.mesh.get_faces()
		for f in range(0, faces.size(), 3):
			var a: Vector3 = t * faces[f]
			var b: Vector3 = t * faces[f + 1]
			var c: Vector3 = t * faces[f + 2]
			var tri := [Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z), Vector3(a.y, b.y, c.y), paving]
			if absf((tri[1] - tri[0]).cross(tri[2] - tri[0])) < 1e-5:
				continue
			var lo := Vector2(minf(a.x, minf(b.x, c.x)), minf(a.z, minf(b.z, c.z)))
			var hi := Vector2(maxf(a.x, maxf(b.x, c.x)), maxf(a.z, maxf(b.z, c.z)))
			for cx in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
				for cz in range(floori(lo.y / CELL), floori(hi.y / CELL) + 1):
					var key := Vector2i(cx, cz)
					if not _cells.has(key):
						_cells[key] = []
					_cells[key].append(tri)

## True when the topmost surface at p is the sidewalk's paving (not a drive, car park or nothing).
func on_sidewalk(p: Vector2) -> bool:
	var paving := -INF
	var asphalt := -INF
	for tri in _cells.get(Vector2i(floori(p.x / CELL), floori(p.y / CELL)), []):
		if not Geometry2D.point_is_inside_triangle(p, tri[0], tri[1], tri[2]):
			continue
		var w := _weights(p, tri[0], tri[1], tri[2])
		var h: float = w.x * tri[3].x + w.y * tri[3].y + w.z * tri[3].z
		if tri[4]:
			paving = maxf(paving, h)
		else:
			asphalt = maxf(asphalt, h)
	# A drive laid flush over a dropped kerb (within 5 mm) counts as a gap.
	return paving > asphalt + .005

static func _weights(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> Vector3:
	var d := (b - a).cross(c - a)
	var wb := (p - a).cross(c - a) / d
	var wc := (b - a).cross(p - a) / d
	return Vector3(1.0 - wb - wc, wb, wc)

## The road at distance s: [first edge, second edge, centre, outward normal of the first edge].
func at(s: float) -> Array:
	var i := clampi(along.bsearch(s) - 1, 0, along.size() - 2)
	var span := maxf(along[i + 1] - along[i], 1e-4)
	var f := clampf((s - along[i]) / span, 0.0, 1.0)
	var a := left[i].lerp(left[i + 1], f)
	var b := right[i].lerp(right[i + 1], f)
	return [a, b, (a + b) * .5, (a - b).normalized()]

## Distance along the road of the point nearest p (and how far from the centre line it is).
func project(p: Vector2) -> Vector2:
	var best := Vector2(0, INF)
	for i in range(left.size() - 1):
		var c0 := centre(i)
		var c1 := centre(i + 1)
		var q := Geometry2D.get_closest_point_to_segment(p, c0, c1)
		var d := q.distance_to(p)
		if d < best.y:
			best = Vector2(along[i] + c0.distance_to(q), d)
	return best

## Ranges along the road covered by the zebra crossings' stripes, with the margin.
func crossings() -> Array:
	var spans := []
	for node in town.get_children():
		if not str(node.name).begins_with("Reference crossing") or not node is Node3D:
			continue
		for mesh_node in node.find_children("*", "MeshInstance3D", true, false):
			var t := _to_town(mesh_node)
			var box: AABB = t * mesh_node.mesh.get_aabb()
			var lo := INF
			var hi := -INF
			var near := INF
			for k in 8:
				var corner := box.get_endpoint(k)
				var pr := project(Vector2(corner.x, corner.z))
				lo = minf(lo, pr.x)
				hi = maxf(hi, pr.x)
				near = minf(near, pr.y)
			if near > width() * .5 + 1.0 or hi - lo > 8.0:
				continue
			spans.append(Vector2(lo - CROSSING_MARGIN, hi + CROSSING_MARGIN))
	spans.sort_custom(func(a, b): return a.x < b.x)
	# [from, to, stripes]; a lone stripe left from an old crossing is no crossing.
	var merged := []
	for span in spans:
		if merged.size() > 0 and span.x <= merged[-1][1]:
			merged[-1][1] = maxf(merged[-1][1], span.y)
			merged[-1][2] += 1
		else:
			merged.append([span.x, span.y, 1])
	var result := []
	for m in merged:
		if m[2] >= 3:
			result.append(Vector2(m[0], m[1]))
		else:
			print("BASE road_lines: %d stray stripe(s) at %.1f..%.1f along the road, not a crossing" % [m[2], m[0], m[1]])
	return result

## Runs along the road where no sidewalk lies just past an edge: [edge (0 or 1), from, to].
func sidewalk_gaps() -> Array:
	var gaps := []
	for side in 2:
		var open := -1.0
		var s := 0.0
		while s <= length:
			var r := at(s)
			var edge: Vector2 = r[side]
			var out: Vector2 = r[3] if side == 0 else -r[3]
			var bare := not on_sidewalk(edge + out * SIDEWALK_PROBE)
			if bare and open < 0.0:
				open = s
			elif not bare and open >= 0.0:
				gaps.append([side, open, s])
				open = -1.0
			s += MASK_STEP
		if open >= 0.0:
			gaps.append([side, open, length])
	return gaps

func mask(crossing_spans: Array, gaps: Array) -> Image:
	var count := int(ceil(length / MASK_STEP)) + 1
	var image := Image.create(count, 1, false, Image.FORMAT_RGB8)
	for x in count:
		var s := x * MASK_STEP
		var lines := [1.0, 1.0, 1.0]
		for span in crossing_spans:
			if s >= span.x and s <= span.y:
				lines = [0.0, 0.0, 0.0]
		for gap in gaps:
			if s >= gap[1] - .5 and s <= gap[2] + .5:
				lines[0 if gap[0] == 0 else 2] = 0.0
		image.set_pixel(x, 0, Color(lines[0], lines[1], lines[2]))
	return image

## Writes the UVs into the road mesh and gives it its own marked copy of the road material.
func paint(image: Image) -> void:
	var source: ArrayMesh = road.mesh
	var arrays := source.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs := PackedVector2Array()
	uvs.resize(vertices.size())
	for i in range(0, vertices.size() - 1, 2):
		uvs[i] = Vector2(0.0, along[i / 2])
		uvs[i + 1] = Vector2(1.0, along[i / 2])
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var marked := ArrayMesh.new()
	marked.add_surface_from_arrays(source.surface_get_primitive_type(0), arrays)
	var material: Material = road.material_override if road.material_override else source.surface_get_material(0)
	var copy := material.duplicate() as ShaderMaterial
	copy.set_shader_parameter("markings", true)
	copy.set_shader_parameter("road_width", width())
	copy.set_shader_parameter("mask_length", image.get_width() * MASK_STEP)
	copy.set_shader_parameter("mask_tex", ImageTexture.create_from_image(image))
	marked.surface_set_material(0, copy)
	marked.resource_name = source.resource_name
	road.mesh = marked
	if road.material_override:
		road.material_override = copy

func remove_old_dashes() -> int:
	var removed := 0
	for node in town.get_children():
		if str(node.name).begins_with("Road center marking"):
			town.remove_child(node)
			node.free()
			removed += 1
	return removed

static func build(town_node: Node3D) -> void:
	var r = new(town_node)
	var spans: Array = r.crossings()
	var gaps: Array = r.sidewalk_gaps()
	r.paint(r.mask(spans, gaps))
	var removed: int = r.remove_old_dashes()
	print("BASE road_lines: road %.1f long, %.2f wide; %d crossings; %d sidewalk gaps; %d old dashes removed" % [
		r.length, r.width(), spans.size(), gaps.size(), removed])
	for gap in gaps:
		var a: Array = r.at(gap[1])
		var b: Array = r.at(gap[2])
		print("  gap edge %d: %.1f..%.1f (%.1f long) from %s to %s" % [gap[0], gap[1], gap[2], gap[2] - gap[1], a[gap[0]], b[gap[0]]])
