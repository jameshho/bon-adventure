extends RefCounted
## A small clay sculptor for the builders of the snake, turtle, fish and crab (24 Dec 2026,
## tools/build_water_animals_clay.gd): round shapes that melt into each other (a distance field with
## smooth unions), meshed as one closed skin with painted vertex colours. Model units, y up, ground y 0.
## Reference: docs/guides/ANIMAL_SYSTEM.md "Clay turtle, snake, fish and crab".
##   var clay := ClaySdf.new()
##   clay.ell(centre, radii, colour, blend, basis); clay.cone(a, b, ra, rb, colour, blend)
##   clay.custom(func(p): return [distance, colour], centre, reach, blend)
##   clay.skin = func(p, normal, colour): return colour      # painted after the shapes' own colours
##   var arrays := clay.mesh(cell)
## Then tools/lighten_clay.gd thin() takes out the triangles nobody sees.
const BLOCK := 8

var shapes: Array[Dictionary] = []
var skin := Callable()
var _cell := .01
var _blocks := {}
var _solid := {}                 # blocks deep inside, away from the skin
var _todo: Array[Vector3i] = []
var _made: Array = []
var _most_blend := 0.0

func ell(c: Vector3, r: Vector3, col: Color, k := 0.0, basis := Basis()) -> void:
	_add({"t": 0, "c": c, "r": r, "inv": basis.inverse(), "col": col, "k": k, "reach": maxf(r.x, maxf(r.y, r.z)), "cut": false})

## Takes an ellipsoid away.
func cut(c: Vector3, r: Vector3, col: Color, k := 0.0, basis := Basis()) -> void:
	_add({"t": 0, "c": c, "r": r, "inv": basis.inverse(), "col": col, "k": k, "reach": maxf(r.x, maxf(r.y, r.z)), "cut": true})

func cone(a: Vector3, b: Vector3, ra: float, rb: float, col: Color, k := 0.0) -> void:
	_add({"t": 1, "a": a, "b": b, "ra": ra, "rb": rb, "c": (a + b) * .5, "col": col, "k": k, "reach": a.distance_to(b) * .5 + maxf(ra, rb), "cut": false})

## A round tube through `points` (radius per point); `k` melts it into what is there already.
func tube(points: Array, radii: Array, col: Color, k := 0.0) -> void:
	for i in points.size() - 1:
		cone(points[i], points[i + 1], radii[i], radii[i + 1], col, k)

func custom(field: Callable, c: Vector3, reach: float, k := 0.0) -> void:
	_add({"t": 2, "f": field, "c": c, "col": Color.WHITE, "k": k, "reach": reach, "cut": false})

func _add(s: Dictionary) -> void:
	shapes.append(s)
	_most_blend = maxf(_most_blend, s.k)

static func smooth_curve(points: Array, steps: int) -> Array:
	var out := []
	for i in points.size() - 1:
		var a = points[maxi(i - 1, 0)]
		var b = points[i]
		var c = points[i + 1]
		var d = points[mini(i + 2, points.size() - 1)]
		for s in steps:
			var t := float(s) / steps
			out.append(.5 * ((2.0 * b) + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t))
	out.append(points[-1])
	return out

static func _one(s: Dictionary, p: Vector3) -> float:
	if s.t == 0:
		var q: Vector3 = s.inv * (p - s.c)
		var r: Vector3 = s.r
		var k0 := (q / r).length()
		if k0 < 1e-4: return -minf(r.x, minf(r.y, r.z))
		return k0 * (k0 - 1.0) / (q / (r * r)).length()
	var ab: Vector3 = s.b - s.a
	var t := clampf((p - s.a).dot(ab) / maxf(ab.length_squared(), 1e-12), 0.0, 1.0)
	return p.distance_to(s.a + ab * t) - lerpf(s.ra, s.rb, t)

func field(p: Vector3, list: Array = shapes) -> float:
	var d := 1e3
	for s in list:
		var e: float = s.f.call(p)[0] if s.t == 2 else _one(s, p)
		var k: float = s.k
		if s.cut:
			e = -e
			var h := maxf(k - absf(d - e), 0.0) / k if k > 0.0 else 0.0
			d = maxf(d, e) + h * h * k * .25
		else:
			var h := maxf(k - absf(d - e), 0.0) / k if k > 0.0 else 0.0
			d = minf(d, e) - h * h * k * .25
	return d

func colour(p: Vector3, list: Array = shapes) -> Color:
	var d := 1e3
	var col := Color.WHITE
	for s in list:
		var c: Color = s.col
		var e: float
		if s.t == 2:
			var both: Array = s.f.call(p)
			e = both[0]
			c = both[1]
		else: e = _one(s, p)
		if s.cut: continue
		var k: float = maxf(s.k * .5, _cell * .5)
		col = col.lerp(c, clampf(.5 + .5 * (d - e) / k, 0.0, 1.0))
		k = s.k
		var h := maxf(k - absf(d - e), 0.0) / k if k > 0.0 else 0.0
		d = minf(d, e) - h * h * k * .25
	return col

func normal(p: Vector3, list: Array = shapes, h := 0.0) -> Vector3:
	if h == 0.0: h = _cell * .35
	return Vector3(field(p + Vector3(h, 0, 0), list) - field(p - Vector3(h, 0, 0), list),
		field(p + Vector3(0, h, 0), list) - field(p - Vector3(0, h, 0), list),
		field(p + Vector3(0, 0, h), list) - field(p - Vector3(0, 0, h), list)).normalized()

## Where a ray first meets the skin: [point, normal].
func hit(from: Vector3, dir: Vector3) -> Array:
	var p := from
	dir = dir.normalized()
	for i in 2000:
		var d := field(p)
		if d < 1e-5: break
		p += dir * maxf(d * .6, 1e-5)
	return [p, normal(p, shapes, .002)]

## The nearest point on the skin.
func onto(p: Vector3) -> Vector3:
	for i in 12: p -= normal(p, shapes, .002) * field(p) * .8
	return p

func _nearby(centre: Vector3, reach: float) -> Array:
	return shapes.filter(func(s: Dictionary) -> bool: return centre.distance_to(s.c) < s.reach + reach + _most_blend + _cell * 2.0)

func _block(i: int) -> void:
	var at := _todo[i]
	var half := _cell * BLOCK * .5 * 1.7321
	var centre := (Vector3(at) + Vector3.ONE * .5) * _cell * BLOCK
	var list := _nearby(centre, half)
	if list.is_empty(): return
	var values := PackedFloat32Array()
	values.resize(BLOCK * BLOCK * BLOCK)
	var n := 0
	for x in BLOCK:
		for y in BLOCK:
			for z in BLOCK:
				values[n] = field(Vector3(at * BLOCK + Vector3i(x, y, z)) * _cell, list)
				n += 1
	_made[i] = [values, list]

func _value(v: Vector3i) -> float:
	var b := Vector3i((Vector3(v) / BLOCK).floor())
	var got = _blocks.get(b)
	if got == null: return _solid.get(b, 1.0)
	var o := v - b * BLOCK
	return got[0][(o.x * BLOCK + o.y) * BLOCK + o.z]

## The skin as surface arrays (surface nets, every vertex drawn onto the field).
func mesh(cell: float) -> Array:
	_cell = cell
	var box := AABB(shapes[0].c, Vector3.ZERO)
	for s in shapes:
		if not s.cut: box = box.merge(AABB(s.c - Vector3.ONE * s.reach, Vector3.ONE * s.reach * 2.0))
	box = box.grow(cell * 3.0)
	var size := cell * BLOCK
	var lo := Vector3i((box.position / size).floor())
	var hi := Vector3i((box.end / size).floor())
	_todo.clear()
	_blocks.clear()
	_solid.clear()
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			for z in range(lo.z, hi.z + 1):
				var centre := (Vector3(x, y, z) + Vector3.ONE * .5) * size
				var d := field(centre)
				if absf(d) < size * 1.9: _todo.append(Vector3i(x, y, z))
				elif d < 0.0: _solid[Vector3i(x, y, z)] = -1.0
	_made.clear()
	_made.resize(_todo.size())
	var task := WorkerThreadPool.add_group_task(_block, _todo.size())
	WorkerThreadPool.wait_for_group_task_completion(task)
	for i in _todo.size():
		if _made[i] != null: _blocks[_todo[i]] = _made[i]
	var seat := {}
	var points := PackedVector3Array()
	var lists := []
	var corner: Array[Vector3i] = []
	for i in 8: corner.append(Vector3i(i & 1, (i >> 1) & 1, (i >> 2) & 1))
	const EDGES := [[0, 1], [2, 3], [4, 5], [6, 7], [0, 2], [1, 3], [4, 6], [5, 7], [0, 4], [1, 5], [2, 6], [3, 7]]
	for b: Vector3i in _blocks:
		for x in BLOCK:
			for y in BLOCK:
				for z in BLOCK:
					var at := b * BLOCK + Vector3i(x, y, z)
					var v := PackedFloat32Array()
					var inside := 0
					for c in corner:
						var d := _value(at + c)
						v.append(d)
						inside += int(d < 0.0)
					if inside == 0 or inside == 8: continue
					var sum := Vector3.ZERO
					var count := 0
					for e in EDGES:
						if (v[e[0]] < 0.0) == (v[e[1]] < 0.0): continue
						sum += Vector3(corner[e[0]]).lerp(Vector3(corner[e[1]]), v[e[0]] / (v[e[0]] - v[e[1]]))
						count += 1
					seat[at] = points.size()
					points.append((Vector3(at) + sum / count) * cell)
					lists.append(_blocks[b][1])
	var normals := PackedVector3Array()
	var colours := PackedColorArray()
	for i in points.size():
		var p := points[i]
		for step in 2:
			var move := normal(p, lists[i]) * clampf(field(p, lists[i]), -cell * .5, cell * .5) * .9
			p -= move
		points[i] = p
		var n := normal(p, lists[i])
		normals.append(n)
		var c := colour(p, lists[i])
		if skin.is_valid(): c = skin.call(p, n, c)
		c.a = 1.0
		colours.append(c)
	var index := PackedInt32Array()
	var axes: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, 0, 1)]
	for at: Vector3i in seat:
		var here := _value(at) < 0.0
		for a in 3:
			if (_value(at + axes[a]) < 0.0) == here: continue
			var u := axes[(a + 1) % 3]
			var w := axes[(a + 2) % 3]
			if not (seat.has(at - u) and seat.has(at - w) and seat.has(at - u - w)): continue
			var q := [seat[at], seat[at - u], seat[at - u - w], seat[at - w]]
			if here: q.reverse()
			if points[q[0]].distance_squared_to(points[q[2]]) <= points[q[1]].distance_squared_to(points[q[3]]):
				index.append_array([q[0], q[1], q[2], q[0], q[2], q[3]])
			else:
				index.append_array([q[1], q[2], q[3], q[1], q[3], q[0]])
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = points
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_COLOR] = colours
	out[Mesh.ARRAY_INDEX] = index
	return out

## A soft line laid on the skin (a mouth): a low ridge `wide` across, through `points`.
func line(points: Array, wide: float, col: Color, high := .35) -> Array:
	var mids := []
	var ups := []
	for p in points:
		var q := onto(p)
		mids.append(q)
		ups.append(normal(q, shapes, .002))
	var out := _empty()
	const SIDES := 5
	for i in mids.size():
		var along: Vector3 = (mids[mini(i + 1, mids.size() - 1)] - mids[maxi(i - 1, 0)]).normalized()
		var up: Vector3 = ups[i]
		var side := along.cross(up).normalized()
		var end := .35 if i == 0 or i == mids.size() - 1 else 1.0
		for s in SIDES:
			var a := PI * s / (SIDES - 1)
			var n := (side * cos(a) + up * sin(a)).normalized()
			out[Mesh.ARRAY_VERTEX].append(mids[i] + (side * cos(a) * wide * .5 + up * (sin(a) * wide * high - wide * .1)) * end)
			out[Mesh.ARRAY_NORMAL].append((up * 2.0 + n).normalized())
			out[Mesh.ARRAY_COLOR].append(col)
	for i in mids.size() - 1:
		for s in SIDES - 1:
			var a := i * SIDES + s
			_quad(out, a, a + 1, a + 1 + SIDES, a + SIDES)
	return out

## A small flat round spot on the skin (a nostril, a cheek), its rim `lift` above it.
func spot(at: Vector3, r: Vector2, col: Color, lift := .0004) -> Array:
	var p := onto(at)
	var n := normal(p, shapes, .002)
	var x := Vector3.UP.cross(n).normalized()
	var out := _empty()
	out[Mesh.ARRAY_VERTEX].append(p + n * (r.y * .1 + lift * 1.2))
	out[Mesh.ARRAY_NORMAL].append(n)
	out[Mesh.ARRAY_COLOR].append(col)
	for i in 10:
		var a := TAU * i / 10
		out[Mesh.ARRAY_VERTEX].append(onto(p + (x * cos(a) * r.x + n.cross(x) * sin(a) * r.y)) + n * lift)
		out[Mesh.ARRAY_NORMAL].append(n)
		out[Mesh.ARRAY_COLOR].append(col)
	for i in 10: _tri(out, 0, 1 + i, 1 + (i + 1) % 10)
	return out

## A domed eye in its own frame (x across, y up, z out of the face): near black, a brown glow low down, a
## fine pale edge and two lights. `side` +1 / -1 mirrors the lights so that both eyes look the same way.
static func eye(r: Vector3, dark: Color, glow: Color, edge: Color, rings := 9, segs := 24) -> Array:
	var out := _empty()
	for i in rings + 1:
		var t := float(i) / rings
		if i == rings - 1: t = .93
		elif i == rings: t = 1.0
		else: t = float(i) / (rings - 1) * .9 if i > 0 else 0.0
		for j in segs:
			var a := TAU * j / segs
			var p := Vector3(cos(a) * t * r.x, sin(a) * t * r.y, sqrt(maxf(1.0 - t * t, 0.0)) * r.z)
			out[Mesh.ARRAY_VERTEX].append(p)
			out[Mesh.ARRAY_NORMAL].append((p / (r * r)).normalized() if i < rings else Vector3(cos(a), sin(a), .3).normalized())
			var c := dark.lerp(glow, smoothstep(.25, .95, t) * smoothstep(.35, -.9, sin(a)))
			out[Mesh.ARRAY_COLOR].append(edge if i == rings else c)
	for i in rings:
		for j in segs:
			var a := i * segs + j
			var b := i * segs + (j + 1) % segs
			if i > 0: _tri(out, a, b + segs, b)
			_tri(out, a, a + segs, b + segs)
	for light in [[Vector2(.22, .40), .25], [Vector2(-.28, -.34), .12]]:
		var first: int = out[Mesh.ARRAY_VERTEX].size()
		for j in 13:
			var at: Vector2 = light[0]
			if j > 0: at += Vector2(cos(TAU * j / 12), sin(TAU * j / 12) * r.x / r.y) * float(light[1])
			var p := Vector3(at.x * r.x, at.y * r.y, sqrt(maxf(1.0 - at.length_squared(), 0.0)) * r.z + r.x * .012)
			out[Mesh.ARRAY_VERTEX].append(p)
			out[Mesh.ARRAY_NORMAL].append(Vector3(0, .5, 1).normalized())
			out[Mesh.ARRAY_COLOR].append(Color("fffdf6"))
		for j in 12: _tri(out, first, first + 1 + j, first + 1 + (j + 1) % 12)
	return out

static func _empty() -> Array:
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	out[Mesh.ARRAY_NORMAL] = PackedVector3Array()
	out[Mesh.ARRAY_COLOR] = PackedColorArray()
	out[Mesh.ARRAY_INDEX] = PackedInt32Array()
	return out

## One triangle, turned to face the way its corners' normals point (clockwise, as Godot draws it).
static func _tri(out: Array, a: int, b: int, c: int) -> void:
	var v: PackedVector3Array = out[Mesh.ARRAY_VERTEX]
	if (v[b] - v[a]).cross(v[c] - v[a]).dot(out[Mesh.ARRAY_NORMAL][a] + out[Mesh.ARRAY_NORMAL][b] + out[Mesh.ARRAY_NORMAL][c]) > 0.0:
		out[Mesh.ARRAY_INDEX].append_array([a, c, b])
	else: out[Mesh.ARRAY_INDEX].append_array([a, b, c])

static func _quad(out: Array, a: int, b: int, c: int, d: int) -> void:
	_tri(out, a, b, c)
	_tri(out, a, c, d)

## Several surfaces as one, each moved by its transform: [[arrays, Transform3D], ...].
static func join(parts: Array) -> Array:
	var out := _empty()
	for part in parts:
		var first: int = out[Mesh.ARRAY_VERTEX].size()
		var move: Transform3D = part[1]
		for p in part[0][Mesh.ARRAY_VERTEX]: out[Mesh.ARRAY_VERTEX].append(move * p)
		for n in part[0][Mesh.ARRAY_NORMAL]: out[Mesh.ARRAY_NORMAL].append((move.basis * n).normalized())
		out[Mesh.ARRAY_COLOR].append_array(part[0][Mesh.ARRAY_COLOR])
		for i in part[0][Mesh.ARRAY_INDEX]: out[Mesh.ARRAY_INDEX].append(first + i)
	return out
