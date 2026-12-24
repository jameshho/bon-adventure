extends SceneTree
## Lighter clay animals, same look (user, 22 Dec 2026): thins the part meshes of
## scenes/animals/clay_meshes/<animal>/ where the surface, its painted colours and its shading are so
## even that nobody sees the difference, and leaves the detail (eyes, comb, feather edges) alone.
##   godot --headless --path . --script res://tools/lighten_clay.gd -- <animal>... [--limit 0.0006] [--dry]
## It rewrites the .res files; the prefab and base.scn name them, so no bake is needed. Start from the
## full meshes (tools/build_<animal>_clay.gd makes them again); running it on thinned meshes thins twice.
##
## Method: edge collapse onto an existing vertex with quadric errors in nine dimensions (position,
## colour, normal; Garland and Heckbert). ImporterMesh.generate_lods ignores vertex colours, which moved
## the zebra's stripes (docs/evidence/clay-sizes-20261116/); here a colour edge costs like a dent does.
## The limit is the allowed error as a share of the animal's height.
const MESHES := "res://scenes/animals/clay_meshes/"
const LIMIT := .0006
const FINE_PARTS := ["eye", "face", "beak"]   # seen closest: half the limit
static var colour_weight := .03                    # a colour step of 0.1 counts as a dent of 0.3 % of the height
static var normal_weight := .006
const DIM := 9
const TERMS := 56                             # 45 (upper triangle) + 9 + constant + area

func _initialize() -> void:
	var animals: Array[String] = []
	var limit := LIMIT
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		if args[i] == "--limit":
			i += 1
			limit = float(args[i])
		elif not args[i].begins_with("--"):
			animals.append(args[i])
		i += 1
	for animal in animals:
		_animal(animal, limit, args.has("--dry"))
	quit()

func _animal(animal: String, limit: float, dry: bool) -> void:
	var folder := MESHES + animal + "/"
	var files := Array(DirAccess.get_files_at(folder)).filter(func(f: String) -> bool: return f.ends_with(".res"))
	var height := 0.0
	for f in files:
		height = maxf(height, (load(folder + f) as Mesh).get_aabb().size.y)
	var before := [0, 0]
	var after := [0, 0]
	for f: String in files:
		var path := folder + f
		var mesh: Mesh = load(path)
		var fine := FINE_PARTS.any(func(part: String) -> bool: return f.contains(part))
		var old_size := FileAccess.get_file_as_bytes(path).size()
		var light := ArrayMesh.new()
		var tris := [0, 0]
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			var made := thin(arrays, limit * (.5 if fine else 1.0), height)
			tris[0] += (arrays[Mesh.ARRAY_INDEX].size() if arrays[Mesh.ARRAY_INDEX] != null else arrays[Mesh.ARRAY_VERTEX].size()) / 3
			tris[1] += made[Mesh.ARRAY_INDEX].size() / 3
			light.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, made, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			if mesh.surface_get_material(s) != null:
				light.surface_set_material(s, mesh.surface_get_material(s))
		var new_size := old_size
		if not dry:
			ResourceSaver.save(light, path, ResourceSaver.FLAG_COMPRESS)
			new_size = FileAccess.get_file_as_bytes(path).size()
		print("LIGHTEN %s/%s: %d -> %d triangles, %d -> %d bytes" % [animal, f, tris[0], tris[1], old_size, new_size])
		before[0] += tris[0]; before[1] += old_size
		after[0] += tris[1]; after[1] += new_size
	print("LIGHTEN %s TOTAL: %d -> %d triangles, %d -> %d bytes" % [animal, before[0], after[0], before[1], after[1]])

## The surface `arrays` (triangles) thinned until the next collapse would err more than `limit` × `height`.
## With `kept` (an empty array) it is filled with the triangles as places in the original vertices
## (tools/animal_far.gd).
static func thin(arrays: Array, limit: float, height: float, kept: Array = []) -> Array:
	var raw_points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var raw_normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var has_colour: bool = arrays[Mesh.ARRAY_COLOR] != null
	var raw_colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if has_colour else PackedColorArray()
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(raw_points.size()))
	# Weld equal vertices; vertices that share a place but not their look (a hard edge) stay fixed.
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colours := PackedColorArray()
	var weld := {}
	var places := {}
	var remap := PackedInt32Array()
	var first := PackedInt32Array()
	remap.resize(raw_points.size())
	for i in raw_points.size():
		var place := Vector3i((raw_points[i] / height * 100000.0).round())
		var key := [place, Vector3i((raw_normals[i] * 24.0).round()), raw_colours[i].to_rgba32() if has_colour else 0]
		if not weld.has(key):
			weld[key] = points.size()
			places.get_or_add(place, []).append(points.size())
			points.append(raw_points[i])
			first.append(i)
			normals.append(raw_normals[i])
			if has_colour: colours.append(raw_colours[i])
		remap[i] = weld[key]
	var count := points.size()
	var fixed := PackedByteArray()
	fixed.resize(count)
	for place in places:
		if places[place].size() > 1:
			for v in places[place]: fixed[v] = 1
	var tri := PackedInt32Array()
	for t in range(0, index.size(), 3):
		var a := remap[index[t]]
		var b := remap[index[t + 1]]
		var c := remap[index[t + 2]]
		if a != b and b != c and a != c:
			tri.append(a); tri.append(b); tri.append(c)
	# Every vertex as a point in nine dimensions.
	var x := PackedFloat64Array()
	x.resize(count * DIM)
	for v in count:
		var p := points[v] / height
		var n := normals[v] * normal_weight
		var k := v * DIM
		x[k] = p.x; x[k + 1] = p.y; x[k + 2] = p.z
		x[k + 6] = n.x; x[k + 7] = n.y; x[k + 8] = n.z
		if has_colour:
			x[k + 3] = colours[v].r * colour_weight; x[k + 4] = colours[v].g * colour_weight; x[k + 5] = colours[v].b * colour_weight
	var q := PackedFloat64Array()
	q.resize(count * TERMS)
	for t in range(0, tri.size(), 3):
		_add_triangle(q, x, tri[t], tri[t + 1], tri[t + 2])
	var most := limit * limit
	var alive := PackedByteArray()
	alive.resize(tri.size() / 3)
	alive.fill(1)
	while true:
		# Triangles round each vertex, and open edges (used by one triangle): their ends stay fixed.
		var round_v: Array[PackedInt32Array] = []
		round_v.resize(count)
		var edges := {}
		for t in alive.size():
			if alive[t] == 0: continue
			for j in 3:
				var a := tri[t * 3 + j]
				var b := tri[t * 3 + (j + 1) % 3]
				round_v[a].append(t)
				var e := (mini(a, b) << 24) | maxi(a, b)
				edges[e] = edges.get(e, 0) + 1
		var open := fixed.duplicate()
		for e: int in edges:
			if edges[e] != 2:
				open[e >> 24] = 1
				open[e & 0xffffff] = 1
		var order := PackedInt64Array()
		var pairs := PackedInt64Array()
		for e: int in edges:
			var a := e >> 24
			var b := e & 0xffffff
			var into_b := _error(q, x, a, b) if open[a] == 0 else INF
			var into_a := _error(q, x, b, a) if open[b] == 0 else INF
			var cost := minf(into_a, into_b)
			if cost > most: continue
			order.append((int(cost / most * 1048575.0) << 32) | pairs.size())
			pairs.append(((a << 24) | b) if into_b <= into_a else ((b << 24) | a))
		order.sort()
		var touched := PackedByteArray()
		touched.resize(count)
		var done := 0
		for o in order:
			var pair := pairs[o & 0xffffffff]
			var from := pair >> 24
			var to := pair & 0xffffff
			if touched[from] == 1 or touched[to] == 1: continue
			if not _allowed(points, normals, tri, round_v, from, to): continue
			for t in round_v[from]:
				for j in 3: touched[tri[t * 3 + j]] = 1
				if tri[t * 3] == to or tri[t * 3 + 1] == to or tri[t * 3 + 2] == to:
					alive[t] = 0
				else:
					for j in 3:
						if tri[t * 3 + j] == from: tri[t * 3 + j] = to
			for k in TERMS: q[to * TERMS + k] += q[from * TERMS + k]
			done += 1
		if done == 0: break
	# Pack what is left.
	var seat := {}
	var out_points := PackedVector3Array()
	var out_normals := PackedVector3Array()
	var out_colours := PackedColorArray()
	var out_index := PackedInt32Array()
	for t in alive.size():
		if alive[t] == 0: continue
		for j in 3:
			var v := tri[t * 3 + j]
			kept.append(first[v])
			if not seat.has(v):
				seat[v] = out_points.size()
				out_points.append(points[v])
				out_normals.append(normals[v])
				if has_colour: out_colours.append(colours[v])
			out_index.append(seat[v])
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = out_points
	out[Mesh.ARRAY_NORMAL] = out_normals
	if has_colour: out[Mesh.ARRAY_COLOR] = out_colours
	out[Mesh.ARRAY_INDEX] = out_index
	return out

## Whether `from` may slide onto `to`: the surface stays closed and no triangle turns over.
static func _allowed(points: PackedVector3Array, normals: PackedVector3Array, tri: PackedInt32Array, round_v: Array[PackedInt32Array], from: int, to: int) -> bool:
	var near := {}
	for t in round_v[to]:
		for j in 3: near[tri[t * 3 + j]] = true
	var shared := {}
	for t in round_v[from]:
		for j in 3:
			var v := tri[t * 3 + j]
			if v != from and v != to and near.has(v): shared[v] = true
	if shared.size() != 2: return false
	for t in round_v[from]:
		var a := tri[t * 3]
		var b := tri[t * 3 + 1]
		var c := tri[t * 3 + 2]
		if a == to or b == to or c == to: continue
		var old := (points[b] - points[a]).cross(points[c] - points[a])
		var pa := points[to] if a == from else points[a]
		var pb := points[to] if b == from else points[b]
		var pc := points[to] if c == from else points[c]
		var new := (pb - pa).cross(pc - pa)
		if new.length_squared() < 1e-24 or new.normalized().dot(old.normalized()) < .5: return false
		# No slivers: they shade badly.
		var longest := maxf((pb - pa).length_squared(), maxf((pc - pb).length_squared(), (pa - pc).length_squared()))
		if new.length() < .08 * longest: return false
	return true

static func _add_triangle(q: PackedFloat64Array, x: PackedFloat64Array, a: int, b: int, c: int) -> void:
	var p := x.slice(a * DIM, a * DIM + DIM)
	var e1 := x.slice(b * DIM, b * DIM + DIM)
	var e2 := x.slice(c * DIM, c * DIM + DIM)
	var len1 := 0.0
	for i in DIM:
		e1[i] -= p[i]; e2[i] -= p[i]
		len1 += e1[i] * e1[i]
	len1 = sqrt(len1)
	if len1 < 1e-12: return
	var along := 0.0
	for i in DIM:
		e1[i] /= len1
		along += e1[i] * e2[i]
	var len2 := 0.0
	for i in DIM:
		e2[i] -= along * e1[i]
		len2 += e2[i] * e2[i]
	len2 = sqrt(len2)
	if len2 < 1e-12: return
	var pe1 := 0.0
	var pe2 := 0.0
	var pp := 0.0
	for i in DIM:
		e2[i] /= len2
		pe1 += p[i] * e1[i]; pe2 += p[i] * e2[i]; pp += p[i] * p[i]
	var area := len1 * len2 * .5
	for v in [a, b, c]:
		var k: int = v * TERMS
		for i in DIM:
			for j in range(i, DIM):
				q[k] += area * ((1.0 if i == j else 0.0) - e1[i] * e1[j] - e2[i] * e2[j])
				k += 1
		for i in DIM:
			q[k] += area * (pe1 * e1[i] + pe2 * e2[i] - p[i])
			k += 1
		q[k] += area * (pp - pe1 * pe1 - pe2 * pe2)
		q[k + 1] += area

## Mean squared error of the surface round `from` and `to` when both sit at `to`.
static func _error(q: PackedFloat64Array, x: PackedFloat64Array, from: int, to: int) -> float:
	var f := from * TERMS
	var g := to * TERMS
	var at := to * DIM
	var sum := 0.0
	for i in DIM:
		var xi := x[at + i]
		sum += xi * xi * (q[f] + q[g])
		f += 1; g += 1
		for j in range(i + 1, DIM):
			sum += 2.0 * xi * x[at + j] * (q[f] + q[g])
			f += 1; g += 1
	for i in DIM:
		sum += 2.0 * x[at + i] * (q[f] + q[g])
		f += 1; g += 1
	return absf(sum + q[f] + q[g]) / maxf(q[f + 1] + q[g + 1], 1e-18)
