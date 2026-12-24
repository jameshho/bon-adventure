extends RefCounted
## The drawings of the oak, maple, birch, pine (tree_species.gd) and hedge (bush_species.gd), 24 Dec 2026:
## one mesh per tree, trunk and crown together with the colours in the vertices, shared by every tree of
## the same species and profile, so a tree is one draw and never loses its trunk from afar. Each tree
## mesh also carries a lighter far version (Godot picks it by its size on the screen).
## A crown fills exactly the box the older crown of lobes had (CROWNS): click areas and landing places stay.

const CROWNS := {
	"oak": [AABB(Vector3(-2.99, 3.27, -2.89), Vector3(6.2, 3.93, 5.87)), AABB(Vector3(-3.37, 3.22, -2.94), Vector3(6.88, 3.98, 6.0)), AABB(Vector3(-2.86, 3.24, -2.63), Vector3(5.89, 3.96, 5.14))],
	"maple": [AABB(Vector3(-2.34, 2.9, -2.43), Vector3(4.84, 4.2, 4.72)), AABB(Vector3(-2.37, 2.9, -2.26), Vector3(4.85, 4.2, 4.71)), AABB(Vector3(-2.37, 2.9, -2.44), Vector3(4.86, 4.2, 4.72))],
	"birch": [AABB(Vector3(-1.77, 3.7, -1.57), Vector3(3.51, 3.6, 3.58)), AABB(Vector3(-1.64, 3.67, -1.64), Vector3(3.8, 3.63, 3.45)), AABB(Vector3(-2.03, 3.68, -1.9), Vector3(3.95, 3.62, 3.67))],
	"pine": [AABB(Vector3(-2, 1.45, -2), Vector3(4, 6.8, 4)), AABB(Vector3(-1.7, 1.45, -1.7), Vector3(3.4, 6.8, 3.4)), AABB(Vector3(-2.24, 1.45, -2.24), Vector3(4.48, 6.8, 4.48))],
}
## [underside, middle, top] and, for maples, the colour of some of the puffs.
const LEAVES := {
	"oak": [["619a4d", "7cb859", "a3d171"], ["5a934c", "74b055", "9ac96a"], ["69a154", "86bf60", "acd879"]],
	"maple": [["689e4b", "86b954", "b2cf64"], ["73963f", "9fb74c", "d6c25c", "e0a24c"], ["c47a45", "e09a52", "f0bf6c", "db8149"]],
	"birch": [["6d9f4a", "93c15b", "bcd978"], ["76a84f", "9cc863", "c4de80"], ["86a848", "adc65a", "d3da74"]],
	"pine": [["35684a", "4b875a", "74a970"], ["306145", "437c53", "6a9f69"], ["3d7049", "568f5a", "80b172"]],
}
const BARK := Color("80604a")
static var _trees := {}
static var _hedges := {}

var verts := PackedVector3Array()
var norms := PackedVector3Array()
var cols := PackedColorArray()
var near := PackedInt32Array()
var far := PackedInt32Array()

static func tree(species: String, profile: int) -> ArrayMesh:
	var key := species + str(profile)
	if not _trees.has(key):
		var plant = new()
		plant.call("_" + species, profile, CROWNS[species][profile])
		_trees[key] = plant._commit(0.1)
	return _trees[key]

static func hedge(length: float, profile: int) -> ArrayMesh:
	var key := "%.2f %d" % [length, profile]
	if not _hedges.has(key):
		var plant = new()
		plant._loaf(length, profile)
		_hedges[key] = plant._commit(0.0)
	return _hedges[key]

func _commit(far_error: float) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = near
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {far_error: far} if far_error > 0.0 else {})
	return mesh

func _vertex(at: Vector3, normal: Vector3, tint: Color) -> int:
	verts.append(at); norms.append(normal); cols.append(tint)
	return verts.size() - 1

## Triangle whose front looks along the vertices' normals.
func _tri(into: PackedInt32Array, a: int, b: int, c: int) -> void:
	if (verts[b] - verts[a]).cross(verts[c] - verts[a]).dot(norms[a] + norms[b] + norms[c]) > 0.0:
		into.append_array([a, c, b])
	else:
		into.append_array([a, b, c])

## Rings of `sides` points joined to a skin; the far version keeps the rings in far_rings.
func _skin(rings: Array, sides: int, far_rings: Array, far_step := 1) -> void:
	for r in rings.size() - 1:
		for q in sides:
			var p: int = (q + 1) % sides
			_tri(near, rings[r] + q, rings[r] + p, rings[r + 1] + q)
			_tri(near, rings[r] + p, rings[r + 1] + p, rings[r + 1] + q)
	for i in far_rings.size() - 1:
		var lower: int = rings[far_rings[i]]
		var upper: int = rings[far_rings[i + 1]]
		for q in range(0, sides, far_step):
			var p := (q + far_step) % sides
			_tri(far, lower + q, lower + p, upper + q)
			_tri(far, lower + p, upper + p, upper + q)

## A round limb through points; far_too: part of the far version.
func _limb(points: Array, radii: Array, sides: int, tint: Color, far_too := true, foot_tint := Color.TRANSPARENT) -> void:
	var rings := []
	for i in points.size():
		var along: Vector3 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var side := along.cross(Vector3.BACK).normalized()
		var other := side.cross(along)
		rings.append(verts.size())
		var colour := tint if i > 0 or foot_tint.a == 0.0 else foot_tint
		for q in sides:
			var out := side * cos(TAU * q / sides) + other * sin(TAU * q / sides)
			_vertex(points[i] + out * radii[i], out, colour)
	_skin(rings, sides, [0, 1, points.size() - 1] if far_too and points.size() > 2 else ([0, points.size() - 1] if far_too else []))

## A trunk with a wide foot that goes up into the crown.
func _stem(foot: Vector3, top: Vector3, radius: float, tint: Color) -> void:
	_limb([foot + Vector3.DOWN * 0.12, foot + Vector3.UP * 0.3, foot.lerp(top, 0.45), top],
		[radius * 1.5, radius * 1.08, radius * 0.88, radius * 0.72], 8, tint, true, tint.darkened(0.12))

## A cloud-like crown inside `box`: one skin over a ball of leaves with round puffs around it, `size` big
## (the ball is 1). `n`: steps along an edge of the octahedron it is made from (8 * n * n triangles, even; the
## far version has a quarter).
func _cloud(box: AABB, n: int, puffs: int, size: float, leaves: Array, seed: int, flat := 0.62) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var bumps := []        # [way, distance of its middle, radius, 0..1 for its colour]
	for i in puffs:
		var y := 1.0 - 1.75 * (i + 0.5) / puffs
		var a := i * 2.39996 + rng.randf_range(-0.2, 0.2)
		var out := sqrt(1.0 - y * y)
		bumps.append([Vector3(cos(a) * out, y, sin(a) * out), rng.randf_range(0.7, 0.8), size * rng.randf_range(0.88, 1.12), rng.randf()])
	var under := Color(leaves[0])
	var middle := Color(leaves[1])
	var top := Color(leaves[2])
	var points := PackedVector3Array()
	var puffy := PackedFloat32Array()
	var warm := PackedFloat32Array()
	var tone := PackedFloat32Array()
	var ids := {}
	var bounds := AABB()
	for x in range(-n, n + 1):
		for y in range(-n + absi(x), n - absi(x) + 1):
			for z in ([n - absi(x) - absi(y)] if absi(x) + absi(y) == n else [absi(x) + absi(y) - n, n - absi(x) - absi(y)]):
				# Spread the points evenly over the ball (plain normalising crowds the corners).
				var way := Vector3(sin(x * PI * 0.5 / n), sin(y * PI * 0.5 / n), sin(z * PI * 0.5 / n)).normalized()
				var most := 0.86
				var second := 0.86
				var orange := 0.0
				for bump in bumps:
					var along: float = bump[1] * way.dot(bump[0])
					var inside: float = bump[2] * bump[2] - bump[1] * bump[1] + along * along
					if along <= 0.0 or inside <= 0.0: continue
					var reach := along + sqrt(inside)
					if reach > most:
						second = most
						most = reach
						orange = bump[3]
					elif reach > second: second = reach
				# Where two puffs meet the dip is filled a little: soft, not a cut.
				var melt := maxf(0.0, 0.07 - (most - second)) / 0.07
				most += melt * melt * 0.02
				var at := way * most
				if at.y < 0.0: at.y *= flat
				ids[Vector3i(x, y, z)] = points.size()
				bounds = AABB(at, Vector3.ZERO) if points.is_empty() else bounds.expand(at)
				points.append(at)
				puffy.append(clampf(minf((most - 0.86) / (size * 0.8), (most - second) / 0.2 + 0.25), 0.0, 1.0))
				warm.append(1.0 if orange > 0.55 else 0.0)
				tone.append(orange)
	var base := verts.size()
	for i in points.size():
		var part := (points[i] - bounds.position) / bounds.size
		var tint := under.lerp(middle, smoothstep(0.0, 0.5, part.y)).lerp(top, smoothstep(0.42, 1.0, part.y) * 0.85)
		if leaves.size() > 3: tint = tint.lerp(Color(leaves[3]), warm[i] * smoothstep(0.1, 0.5, puffy[i]) * 0.75)
		tint = tint.darkened(0.2 * (1.0 - smoothstep(0.1, 0.75, puffy[i])) + 0.07 * tone[i])
		_vertex(box.position + part * box.size, points[i].normalized(), tint)
	for step in [1, 2]:
		var into: PackedInt32Array = near if step == 1 else far
		for sx in [1, -1]:
			for sy in [1, -1]:
				for sz in [1, -1]:
					for i in range(0, n, step):
						for j in range(0, n - i, step):
							var k := n - i - j
							var a: int = base + ids[Vector3i(i * sx, j * sy, k * sz)]
							var b: int = base + ids[Vector3i((i + step) * sx, j * sy, (k - step) * sz)]
							var c: int = base + ids[Vector3i(i * sx, (j + step) * sy, (k - step) * sz)]
							_tri(into, a, b, c)
							if k >= 2 * step:
								_tri(into, b, base + ids[Vector3i((i + step) * sx, (j + step) * sy, (k - 2 * step) * sz)], c)
		if step == 1: near = into
		else: far = into
	_smooth(base, near, 0.7)

## Normals from the triangles around each vertex from `base` on, mixed with the round ones it had
## and turned up a little, so the shaded side stays a soft green.
func _smooth(base: int, triangles: PackedInt32Array, share: float) -> void:
	var sums := PackedVector3Array()
	sums.resize(verts.size())
	for i in range(0, triangles.size(), 3):
		if triangles[i] < base: continue
		var face := (verts[triangles[i + 2]] - verts[triangles[i]]).cross(verts[triangles[i + 1]] - verts[triangles[i]])
		for q in 3: sums[triangles[i + q]] += face
	for i in range(base, verts.size()):
		norms[i] = (sums[i].normalized() * share + norms[i] * (1.0 - share) + Vector3.UP * 0.22).normalized()

func _oak(profile: int, box: AABB) -> void:
	var spread: float = [1.0, 1.12, 0.92][profile]
	_stem(Vector3.ZERO, Vector3(0, 4.3, 0), 0.36, BARK)
	_limb([Vector3(0, 2.3, 0), Vector3(-1.5 * spread, 4.1, 0.4)], [0.2, 0.13], 6, BARK, false)
	_limb([Vector3(0, 2.6, 0), Vector3(1.4 * spread, 4.2, -0.5)], [0.18, 0.12], 6, BARK, false)
	_cloud(box, 12, 15, 0.46, LEAVES.oak[profile], 11 + profile, 0.7)

func _maple(profile: int, box: AABB) -> void:
	_stem(Vector3.ZERO, Vector3(0, 3.9, 0), 0.27, BARK)
	_limb([Vector3(0, 2.0, 0), Vector3(-0.95, 3.6, 0.3)], [0.15, 0.1], 5, BARK, false)
	_limb([Vector3(0, 2.2, 0), Vector3(0.9, 3.7, -0.3)], [0.14, 0.09], 5, BARK, false)
	_cloud(box, 12, 12, 0.48, LEAVES.maple[profile], 31 + profile, 0.85)

func _birch(profile: int, box: AABB) -> void:
	var bark := Color("efe9dc")
	var stems := [[Vector3.ZERO, Vector3(0, 5.2, 0), 0.17]] if profile != 1 else [[Vector3.ZERO, Vector3(-0.3, 5.2, 0), 0.17], [Vector3(0.45, 0, 0.2), Vector3(0.95, 4.7, 0.4), 0.14]]
	for stem in stems:
		_stem(stem[0], stem[1], stem[2], bark)
		for i in 7:
			var t := 0.07 + i * 0.1
			var angle := TAU * (floorf(i * 2.6) + 0.5) / 8.0
			_mark((stem[0] as Vector3).lerp(stem[1], t), Vector3(cos(angle), 0, sin(angle)), stem[2] * lerpf(1.06, 0.9, t))
	_cloud(box, 12, 13, 0.44, LEAVES.birch[profile], 51 + profile, 0.9)

## A dark stripe on a birch's bark.
func _mark(at: Vector3, out: Vector3, radius: float) -> void:
	var side := Vector3(-out.z, 0, out.x) * radius * 0.5
	var ids := []
	for corner in [side + Vector3.UP * 0.02, side * 0.7 + Vector3.DOWN * 0.05, -side * 0.8 + Vector3.DOWN * 0.03, -side + Vector3.UP * 0.045]:
		ids.append(_vertex(at + out * (radius * 0.99) + corner, out, Color("55504b")))
	_tri(near, ids[0], ids[1], ids[2])
	_tri(near, ids[0], ids[2], ids[3])

## Five soft skirts of needles, each a little narrower, with a wavy edge, and a round tip.
func _pine(profile: int, box: AABB) -> void:
	const SIDES := 14
	const TIERS := 5
	var leaves: Array = LEAVES.pine[profile]
	_stem(Vector3.ZERO, Vector3(0, 2.3, 0), 0.24, BARK)
	for i in TIERS:
		var t := i / float(TIERS - 1)
		var wide := box.size.x * 0.5 * lerpf(1.0, 0.36, t)
		var foot := lerpf(box.position.y + 0.15, box.end.y - 1.75, t)
		var tall := lerpf(2.2, 1.75, t)
		# [share of the width, share of the height, colour: 0 underside, 1 middle, 2 light edge]
		var shape := [[0.3, 0.16, 0.0], [0.88, 0.0, 0.25], [1.0, 0.07, 1.2], [0.93, 0.17, 1.8], [0.58, 0.44, 1.1], [0.3, 0.78, 0.55]]
		if i == TIERS - 1: shape[5] = [0.13, 0.95, 1.6]
		var base := verts.size()
		var rings := []
		for step in shape:
			rings.append(verts.size())
			for q in SIDES:
				var a := TAU * (q + i * 0.5) / SIDES
				var wave: float = 1.0 + 0.055 * cos(a * 5.0 + i * 1.7) * step[0]
				var level: float = step[2]
				var tint := Color(leaves[0]).lerp(Color(leaves[1]), clampf(level, 0.0, 1.0)).lerp(Color(leaves[2]), clampf(level - 1.0, 0.0, 1.0)).lightened(0.05 * t)
				var out := Vector3(cos(a), 0, sin(a))
				_vertex(out * wide * step[0] * wave + Vector3.UP * (foot + tall * step[1]), (out + Vector3.UP * (-1.2 if level == 0.0 else 0.5)).normalized(), tint)
		_skin(rings, SIDES, [1, 2, 5], 2)
		if i == TIERS - 1:
			var tip := _vertex(Vector3(0, box.end.y, 0), Vector3.UP, Color(leaves[2]).lightened(0.05))
			for q in SIDES: _tri(near, rings[5] + q, rings[5] + (q + 1) % SIDES, tip)
			for q in range(0, SIDES, 2): _tri(far, rings[5] + q, rings[5] + (q + 2) % SIDES, tip)
		_smooth(base, near, 0.75)

## A hedge like a soft loaf: 0.8 high, 0.6 deep, `length` along X, gently uneven along its top and sides.
func _loaf(length: float, profile: int) -> void:
	var greens: Array = [["447a40", "5f9a4b", "8cbe62"], ["4c8242", "68a24e", "95c568"], ["508745", "70a951", "9ecb6d"]][clampi(profile, 0, 2)]
	const HALF := [Vector2(0.27, 0.0), Vector2(0.295, 0.3), Vector2(0.28, 0.58), Vector2(0.19, 0.745), Vector2(0.0, 0.785)]
	var outline := PackedVector2Array()
	for p in HALF: outline.append(p)
	for i in range(HALF.size() - 2, -1, -1): outline.append(Vector2(-HALF[i].x, HALF[i].y))
	var half := length * 0.5
	var places := [[-half, 0.42], [-half + 0.05, 0.74], [-half + 0.2, 0.96]]
	var count := maxi(2, roundi((length - 0.4) / 0.27))
	for i in range(1, count): places.append([lerpf(-half + 0.2, half - 0.2, i / float(count)), 1.0])
	places.append_array([[half - 0.2, 0.96], [half - 0.05, 0.74], [half, 0.42]])
	var sides := outline.size()
	var rings := []
	for i in places.size():
		var at: float = places[i][0]
		var size: float = places[i][1]
		rings.append(verts.size())
		for q in sides:
			var p := outline[q]
			var bulge := 0.93 + 0.13 * absf(sin(at * 3.9 + q * 0.16 + profile))
			var place := Vector3(at, p.y * (1.0 - (1.0 - size) * 0.45) * (1.0 if p.y < 0.01 else lerpf(1.0, bulge, 0.8)), p.x * size * bulge)
			var up := place.y / 0.8
			var tint := Color(greens[0]).lerp(Color(greens[1]), smoothstep(0.0, 0.6, up)).lerp(Color(greens[2]), smoothstep(0.6, 1.0, up) * 0.85)
			tint = tint.darkened(clampf(1.06 - bulge, 0.0, 0.13) * 1.1)
			_vertex(place, Vector3(signf(at) * (0.8 if size < 0.9 else 0.0), p.y * 0.8, p.x * 2.0).normalized(), tint)
	for r in rings.size() - 1:
		for q in sides - 1:
			_tri(near, rings[r] + q, rings[r] + q + 1, rings[r + 1] + q)
			_tri(near, rings[r] + q + 1, rings[r + 1] + q + 1, rings[r + 1] + q)
	for end in [0, rings.size() - 1]:
		var x: float = places[end][0]
		var middle := _vertex(Vector3(x + signf(x) * 0.02, 0.0, 0), Vector3(signf(x), 0, 0), Color(greens[1]).darkened(0.05))
		for q in sides - 1: _tri(near, rings[end] + q, rings[end] + q + 1, middle)
	_smooth(0, near, 0.75)
