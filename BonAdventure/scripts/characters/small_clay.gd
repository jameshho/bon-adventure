extends "res://scripts/characters/giraffe_clay.gd"
## Shared base of the small clay animals designed in the project (cat, rabbit, field mouse; user,
## 24 Dec 2026: "build the model for the cat and also few other alien looking animals"). Each
## species script lists its shapes, its colours (paint()) and its skeleton; this file turns them
## into one soft skin, eyes, a face and the spec for clay_rig.gd. Built once by
## tools/build_small_clay.gd into scenes/animals/<animal>_clay_rigged.scn; nothing here runs in the game.
##
## Uses lion_clay.gd's distance-field mesher and the giraffe's ray helpers. Shapes are written in
## clay units through W(): x toward the tail, y up from the ground, z to the animal's left.
## The whole animal is one field, so ears, legs and tail grow out of the body without joints.
## Output faces -Z, ground at y = 0, SIZE town units to the highest point.

const SIZE := 0.78               # park_animals.gd: the small-animal minimum in town units
const SPLIT_STEP := 0.05         # a colour change over an edge that is worth a finer triangle

var top := 230.0                 # clay units to the highest point (set by the species)
var crease := Color("8a5a3c")    # soft shade where parts meet
var eye_at := Vector2(160, 25)   # height and distance from the middle of the eyes
var eye_from := Vector3(1, 0, 0) # the way an eye is looked for on the skin (left eye; mirrored)
var eye_size := Vector2(12.5, 13.5)
var eye_iris := Color("4a2614")
var eye_pupil := 0.8             # share of the iris
var eye_rim := Color("3b2418")
var mouth_line := Color("6b3a28")


func animal() -> String: return ""
func title() -> String: return ""
## Colour of the skin at clay point p with outward normal n (both in clay axes).
func paint(_p: Vector3, _n: Vector3) -> Color: return Color.WHITE
## Nose, mouth and whiskers, added to `g` in working space.
func face(_g) -> void: pass
## {bones, settings, blend}: bones in clay units, see rig_spec().
func rig() -> Dictionary: return {}


static func W(x: float, y: float, z := 0.0) -> Vector3:
	return Vector3(X0 + x, y, z)


func unit() -> float:
	return SIZE / top


## Clay point -> the finished model's space.
func M(x: float, y: float, z := 0.0) -> Vector3:
	return Vector3(-z, y, x) * unit()


# --- Shapes -------------------------------------------------------------------------------

func ball(c: Vector3, r: Vector3, k := 0.0, basis := Basis()) -> void:
	ell(_body, c, r, Color.WHITE, k, false, basis)


func limb_through(points: Array, radii: Array, k: float, k_next := 5.0) -> void:
	for i in points.size() - 1:
		cone(_body, points[i], points[i + 1], radii[i], radii[i + 1], Color.WHITE, k if i == 0 else k_next)


## A paw with three soft toes, turned toward the head.
func paw(c: Vector3, r: Vector3, k := 6.0, toe := 0.36) -> void:
	ball(c, r, k)
	for t in [-1.0, 0.0, 1.0]:
		ball(c + Vector3(-r.x * (0.74 if t == 0.0 else 0.62), -r.y * 0.12, t * r.z * 0.56), Vector3(r.x * 0.36, r.y * 0.76, r.z * toe), 2.5)


## A flattened cone (pointed ear): from `base` up `tall` with radius ra to rb, `flat` thick
## toward `open`.
func leaf(base: Vector3, open: Vector3, tall: Vector3, length: float, ra: float, rb: float, flat: float, k := 0.0, sub := false) -> Dictionary:
	var up := (tall - open * tall.dot(open)).normalized()
	var frame := Basis(open, up, open.cross(up)).inverse()
	var reach := length + ra + rb
	var field := func(p: Vector3) -> float:
		var q: Vector3 = frame * (p - base)
		q.x /= flat
		var h := clampf(q.y / length, 0.0, 1.0)
		return ((q - Vector3(0, h * length, 0)).length() - lerpf(ra, rb, h)) * sqrt(flat)
	var pr := {"t": "fn", "fn": field, "lo": base - Vector3.ONE * reach, "hi": base + Vector3.ONE * reach, "k": k, "col": Color.WHITE, "crease": false, "paint": false}
	if sub: pr.sub = true
	_body.append(pr)
	return pr


## A smooth line through the points (Catmull-Rom), for tails.
static func smooth(points: Array, steps := 5) -> Array:
	var out := []
	for i in points.size() - 1:
		var before: Vector3 = points[maxi(i - 1, 0)]
		var after: Vector3 = points[mini(i + 2, points.size() - 1)]
		for k in steps:
			out.append((points[i] as Vector3).cubic_interpolate(points[i + 1], before, after, float(k) / steps))
	out.append(points[-1])
	return out


## A tail along `points`: one shape, so it is even all the way, its radius going through `radii`.
func rope(points: Array, radii: Array, k: float) -> void:
	var whole: float = along(points[-1], points)[1]
	var lo := Vector3.INF
	var hi := -lo
	for p: Vector3 in points:
		lo = lo.min(p)
		hi = hi.max(p)
	var field := func(p: Vector3) -> float:
		var near := along(p, points)
		var t: float = near[1] / whole * (radii.size() - 1)
		var i := mini(int(t), radii.size() - 2)
		return near[0] - lerpf(radii[i], radii[i + 1], t - i)
	_body.append({"t": "fn", "fn": field, "lo": lo - Vector3.ONE * radii.max(), "hi": hi + Vector3.ONE * radii.max(), "k": k, "col": Color.WHITE, "crease": false, "paint": false})


## Hollows an ellipsoid out of the shapes so far; returned for paint().
func hollow(c: Vector3, r: Vector3, basis := Basis()) -> Dictionary:
	carve(_body, c, r, Color.WHITE, basis)
	return _body[-1]


# --- Painting -----------------------------------------------------------------------------

## 1 inside, 0 outside, with an edge `soft` wide at d = 0.
static func inside(d: float, soft := 1.6) -> float:
	return clampf(0.5 - d / soft, 0.0, 1.0)


static func egg(p: Vector3, c: Vector3, r: Vector3) -> float:
	var q := p - c
	var k0 := (q / r).length()
	if k0 < 0.0001: return -minf(r.x, minf(r.y, r.z))
	return k0 * (k0 - 1.0) / (q / (r * r)).length()


## Along a chain of points: [distance from the line, length travelled].
static func along(p: Vector3, points: Array) -> Array:
	var best := INF
	var at := 0.0
	var done := 0.0
	for i in points.size() - 1:
		var ab: Vector3 = points[i + 1] - points[i]
		var t := clampf((p - points[i]).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var d: float = p.distance_to(points[i] + ab * t)
		if d < best:
			best = d
			at = done + ab.length() * t
		done += ab.length()
	return [best, at]


func _skin_colour(v: Vector3, n: Vector3) -> Color:
	var c := paint(Vector3(v.z, v.y, -v.x) / S, Vector3(n.z, n.y, -n.x))
	c.a = 1.0
	return c


## The mesh with its colours: painted per vertex, triangles across a painted edge split twice.
func _coloured(mesh: ArrayMesh) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var cols := PackedColorArray()
	for i in verts.size():
		cols.append(_skin_colour(verts[i], norms[i]))
	for pass_i in 2:
		var out := PackedInt32Array()
		var mids := {}
		for t in range(0, idx.size(), 3):
			var v := [idx[t], idx[t + 1], idx[t + 2]]
			var m := [-1, -1, -1]
			for e in 3:
				var a: int = v[e]
				var b: int = v[(e + 1) % 3]
				var gap := absf(cols[a].r - cols[b].r) + absf(cols[a].g - cols[b].g) + absf(cols[a].b - cols[b].b)
				if gap < SPLIT_STEP * 3.0: continue
				var key := (mini(a, b) << 24) | maxi(a, b)
				if not mids.has(key):
					mids[key] = verts.size()
					verts.append((verts[a] + verts[b]) * 0.5)
					norms.append((norms[a] + norms[b]).normalized())
					cols.append(_skin_colour(verts[-1], norms[-1]))
				m[e] = mids[key]
			# Only edges that were split get a new corner, so neighbours always share their edges.
			var ring := []
			for e in 3:
				ring.append(v[e])
				if m[e] >= 0: ring.append(m[e])
			if ring.size() == 6:
				out.append_array(PackedInt32Array([v[0], m[0], m[2], m[0], v[1], m[1], m[2], m[1], v[2], m[0], m[1], m[2]]))
			else:
				var from := 0
				for e in ring.size():
					if ring[e] in m: from = e
				for e in range(1, ring.size() - 1):
					out.append_array(PackedInt32Array([ring[from], ring[(from + e) % ring.size()], ring[(from + e + 1) % ring.size()]]))
		idx = out
	# Soft shade where clay meets clay: how much room the skin has in front of it.
	for i in verts.size():
		var p := Vector3(verts[i].z / S + X0, verts[i].y / S, -verts[i].x / S)
		var n := Vector3(norms[i].z, norms[i].y, -norms[i].x)
		var room := clampf(_field(_body, p + n * 9.0) / 9.0, 0.0, 1.0)
		cols[i] = cols[i].lerp(crease, 0.42 * (1.0 - room))
		cols[i].a = 1.0
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	return _finished(arrays)


## At display size, only the channels the clay needs.
func _finished(arrays: Array) -> ArrayMesh:
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size(): verts[i] *= unit() / S
	var built := []
	built.resize(Mesh.ARRAY_MAX)
	for channel in [Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_INDEX]: built[channel] = arrays[channel]
	built[Mesh.ARRAY_VERTEX] = verts
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, built)
	return out


# --- Face ---------------------------------------------------------------------------------

## The skin seen from straight ahead at height y, z from the middle: [point, normal].
func front(y: float, z: float) -> Array:
	return _hit(W(-260, y, z), Vector3(1, 0, 0))


## [centre, normal, outward, up] of the eye on `side` (+1 the animal's left).
func eye_frame(side: float) -> Array:
	var dir := Vector3(eye_from.x, eye_from.y, eye_from.z * side).normalized()
	var aim := W(-60, eye_at.x, side * eye_at.y)
	var hit := _hit(aim - dir * 160.0, dir)
	var n: Vector3 = hit[1]
	var right := Vector3.UP.cross(n).normalized()
	return [hit[0], n, right * side, n.cross(right).normalized()]


## Round glossy eyes: a dark rim, a warm iris, a big pupil and two lights.
func eyes_mesh() -> ArrayMesh:
	var g := Plaza.Geo.new()
	for side in [-1.0, 1.0]:
		var f := eye_frame(side)
		var s: Vector3 = f[0]
		var n: Vector3 = f[1]
		var out: Vector3 = f[2]
		var up: Vector3 = f[3]
		var frame := Basis(out, up, n)
		var r := eye_size
		g.color = eye_rim
		g.ellipsoid(s + up * r.y * 0.07, Vector3(r.x * 1.1, r.y * 1.1, r.x * 0.2), frame, 24, 8)
		g.color = eye_iris
		g.ellipsoid(s + n * r.x * 0.03, Vector3(r.x, r.y, r.x * 0.3), frame, 24, 10)
		g.color = Color("140a07")
		g.ellipsoid(s + (n * 0.1 + up * 0.02) * r.x, Vector3(r.x * eye_pupil, r.y * eye_pupil, r.x * 0.27), frame, 22, 10)
		g.color = Color("fffdf8")
		g.ellipsoid(s + (out * -0.26 + up * 0.38 + n * 0.335) * r.x, Vector3(0.24, 0.26, 0.05) * r.x, frame, 14, 6)
		g.ellipsoid(s + (out * 0.32 - up * 0.36 + n * 0.32) * r.x, Vector3(0.11, 0.11, 0.035) * r.x, frame, 10, 5)
	return _finished(_to_model(g).surface_get_arrays(0))


## A soft triangle, wide at the top, on the skin at height y.
func nose(g, y: float, r: Vector3, col: Color, sink := 0.0) -> void:
	g.color = col
	var c: Vector3 = front(y, 0.0)[0] + Vector3(sink, 0, 0)
	var first: int = g.verts.size()
	g.ellipsoid(c, r, Basis(), 18, 9)
	for i in range(first, g.verts.size()):
		var q: Vector3 = g.verts[i] - c
		var taper := lerpf(0.35, 1.0, pow((clampf(q.y / r.y, -1.0, 1.0) + 1.0) * 0.5, 0.7))
		g.verts[i] = c + Vector3(q.x, q.y * (0.8 if q.y > 0.0 else 1.0), q.z * taper)


## A line on the skin through [height, z] points, w wide, thinning to the ends.
func line(g, points: Array, w: float, lift := 0.25, ends := 0.5) -> void:
	var path := []
	var widths := []
	for i in points.size():
		var hit := front(points[i][0], points[i][1])
		path.append(hit[0] + hit[1] * lift)
		var t := absf(float(i) / (points.size() - 1) * 2.0 - 1.0)
		var at := w * lerpf(1.0, ends, t * t)
		widths.append(Vector2(at, at))
	g.loft(path, widths, Vector3.UP, 5)


# --- Scene --------------------------------------------------------------------------------

func build_display() -> Node3D:
	_body.clear(); _tints.clear()
	_shape()
	var root := Node3D.new()
	root.name = title() + "ClayDisplay"
	var clay := _material(0.9)
	clay.metallic_specular = 0.3
	var details := Plaza.Geo.new()
	face(details)
	for part in [["Body", _coloured(_mesh(_body, crease, 6.0)), clay], ["Face details", _finished(_to_model(details).surface_get_arrays(0)), clay], ["Eyes", eyes_mesh(), _material(0.18)]]:
		var mi := MeshInstance3D.new()
		mi.name = part[0]
		mi.mesh = part[1]
		mi.material_override = part[2]
		if part[0] == "Eyes": mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		mi.owner = root
	return root


## clay_rig.gd's spec from rig(): bones as [name, parent, pivot, [[a, b, radius], ...]] in clay units.
func rig_spec() -> Dictionary:
	var r := rig()
	var bones := []
	var names := []
	for b in r.bones:
		var shapes := []
		for s in b[3]:
			shapes.append([M(s[0].x, s[0].y, s[0].z), M(s[1].x, s[1].y, s[1].z), s[2] * unit()])
		bones.append({"name": b[0], "parent": b[1], "pivot": M(b[2].x, b[2].y, b[2].z), "shapes": shapes})
		if b[0] != "root": names.append(b[0])
	var eyes := []
	for side in [["LeftEye", 1.0], ["RightEye", -1.0]]:
		var f := eye_frame(side[1])
		var z := normal_to_model(f[1])
		var up := normal_to_model(f[3])
		eyes.append({"name": side[0], "origin": to_model(f[0]) * unit() / S, "basis": Basis(up.cross(z).normalized(), up, z)})
	return {"bones": bones, "blend": r.get("blend", 9.0) * unit(), "parts": {"Body": names, "Face details": "head"},
		"merge": true, "eyes": {"mesh": "Eyes", "bone": "head", "eyes": eyes}}
