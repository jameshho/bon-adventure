extends SceneTree
## Builds the rounded toy cars (scripts/world/toy_car.gd) into scenes/props/toy_cars/*.res:
##   godot --headless --path . --script res://tools/build_toy_cars.gd
## One shape for all three; CARS gives each its length, wheels, door and colours. Car space: -X is
## forward, +Z the driver's side, y 0 the road. Door sizes are those of vehicle_doors.gd spec().
const FOLDER := "res://scenes/props/toy_cars/"
const Kit := preload("res://scripts/world/soft_kit.gd")
const SIDES := 20
const TYRE := "39414a"
const CREAM := "fbf5ea"
const GLASS := "8cc7dd"
const DARK := "3d5566"
# half: half the length; axles: wheel x front, rear; door: hinge x, length, sill y, side z
const CARS := {
	"family": {"half": 1.98, "axles": [-1.24, 1.01], "wheel": .34, "door": [-.62, .91, .47, .85],
		"paint": "2f6fc0", "low": "2558a0", "roof": "fbf5ea", "panel": "3a7bcb", "cabin": .25},
	"taxi": {"half": 1.74, "axles": [-1.09, 1.09], "wheel": .34, "door": [-.89, .905, .50, .84],
		"paint": "fcc536", "low": "e9a522", "roof": "ffd968", "panel": "ffd052", "cabin": 0.0},
	"police": {"half": 1.88, "axles": [-1.12, 1.12], "wheel": .36, "door": [-.88, .885, .58, .86],
		"paint": "2b4a86", "low": "223c70", "roof": "fbf5ea", "panel": "fbf5ea", "cabin": 0.0},
}
const SIDE := .88        # half the body's width
const WAIST := 1.06      # where the windows start
const HEAD := 1.60       # where the roof starts
const ARCH := .52        # clear of the wheel arch
## Along the car: x share of the half length, half width, bottom, top.
const HULL := [[-1.0, .50, .46, .82], [-.975, .66, .39, .92], [-.91, .78, .34, .99], [-.76, .855, .31, 1.05], [-.5, SIDE, .30, 1.09],
	[0, SIDE, .30, 1.12], [.5, SIDE, .30, 1.12], [.78, .855, .31, 1.09], [.92, .78, .34, 1.02], [.98, .66, .39, .94], [1.0, .50, .46, .84]]
## Up the window band: height, front x, rear x, half width.
const CABIN := [[1.02, -.86, 1.06, .76], [1.12, -.85, 1.05, .775], [1.40, -.72, .98, .73], [HEAD + .04, -.60, .90, .68]]
var kit

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FOLDER))
	kit = Kit.new()
	for look in CARS:
		var car: Dictionary = CARS[look]
		kit.begin(); body(look, car); save(look + "_body")
		kit.begin(); door(look, car); save(look + "_door")
		var nose := Vector3(-float(car.half) * .955, .80, 0)
		kit.begin()
		for z in [-.55, .55]:
			kit.ball(Vector3(0, 0, z), Vector3(.17, .34, .34), "fff6d8", 1, Vector3.ZERO, 12)
		save(look + "_front_lights", nose)
		kit.begin()
		for z in [-.58, .58]:
			kit.ball(Vector3(0, 0, z), Vector3(.13, .25, .25), "e2473f", 1, Vector3.ZERO, 10)
		save(look + "_rear_lights", Vector3(float(car.half) * .965, .80, 0))
	for side in [["red", -.29], ["blue", .29]]:
		kit.begin(); kit.puff_box(Vector3.ZERO, Vector3(.30, .19, .46), "ffffff", 1, Vector3.ZERO, .9)
		save("police_beacon_" + side[0], Vector3(-.02, 1.99, side[1]))
	# One wheel of radius 1: both faces the same, so it fits either side.
	kit.begin()
	kit.lathe(Vector3.ZERO, [Vector2(.55, -.40), Vector2(.86, -.36), Vector2(1, -.14), Vector2(1, .14), Vector2(.86, .36), Vector2(.55, .40)],
		TYRE, 0, 16, Vector3(PI / 2, 0, 0))
	for z in [-1.0, 1.0]:
		kit.lathe(Vector3(0, 0, z * .37), [Vector2(.60, 0), Vector2(.50, .09), Vector2(0, .13)], CREAM, 0, 12, Vector3(z * PI / 2, 0, 0))
		# One mark on the cap, so it is seen to turn.
		kit.bx(Vector3(.34, 0, z * .47), Vector3(.24, .12, .05), "9fb0b8", 0)
	save("wheel")
	quit()

func save(title: String, at := Vector3.ZERO) -> void:
	# One surface: the shared material is set by toy_car.gd.
	var parts: ArrayMesh = kit.finish(title)
	var tool := SurfaceTool.new()
	var triangles := 0
	for s in parts.get_surface_count():
		tool.append_from(parts, s, Transform3D.IDENTITY)
		triangles += parts.surface_get_array_index_len(s) / 3
	tool.index()
	var mesh: ArrayMesh = tool.commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	mesh.surface_set_material(0, null)
	mesh.resource_name = title
	mesh.set_meta("at", at)
	ResourceSaver.save(mesh, FOLDER + title + ".res", ResourceSaver.FLAG_COMPRESS)
	print("TOY %s %d triangles, %d bytes, box %s" % [title, triangles, FileAccess.get_file_as_bytes(FOLDER + title + ".res").size(), mesh.get_aabb()])

func body(look: String, car: Dictionary) -> void:
	var l: float = car.half
	var rings := []
	for s in HULL:
		var ring := PackedVector3Array()
		for j in SIDES:
			var a := TAU * j / SIDES
			ring.append(Vector3(s[0] * l, lerpf(s[2], s[3], .5 + .5 * power(sin(a), .55)), s[1] * power(cos(a), .42)))
		rings.append(ring)
	loft(rings, car.paint)
	# Cabin: window band, then a soft roof that overhangs it, and thick pillars.
	var c: float = car.cabin
	loft(CABIN.map(func(r): return oval(r[0], r[1] + c, r[2] + c, r[3])), GLASS)
	loft([oval(HEAD, -.64 + c, .95 + c, .70), oval(HEAD + .06, -.67 + c, .98 + c, .73), oval(HEAD + .15, -.62 + c, .93 + c, .70), oval(HEAD + .22, -.46 + c, .78 + c, .56), oval(HEAD + .25, -.2 + c, .5 + c, .3)], car.roof)
	for z in [-1.0, 1.0]:
		kit.tube([Vector3(-.74 + c, 1.06, z * .66), Vector3(-.65 + c, 1.36, z * .63), Vector3(-.54 + c, HEAD + .04, z * .59)], [.06, .055, .05], car.roof, 0, 6)
		kit.tube([Vector3(.95 + c, 1.06, z * .66), Vector3(.90 + c, 1.36, z * .63), Vector3(.82 + c, HEAD + .04, z * .59)], [.09, .08, .07], car.roof, 0, 6)
		var post: float = float(car.door[0]) + float(car.door[1]) + .05
		kit.tube([Vector3(post, 1.06, z * .765), Vector3(post, 1.36, z * .73), Vector3(post, HEAD + .04, z * .67)], [.05, .05, .05], car.roof, 0, 6)
		for x: float in car.axles:
			# A dark well behind each wheel, under a soft arch.
			kit.cyl(Vector3(x, float(car.wheel) + .06, z * .855), Vector3(.74, .07, .74), TYRE, 0, Vector3(PI / 2, 0, 0), 14)
			var arch := []
			for i in 7:
				var a := deg_to_rad(-8.0 + 32.7 * i)
				arch.append(Vector3(x + cos(a) * .43, float(car.wheel) + .04 + sin(a) * .43, z * .87))
			kit.tube(arch, [.05, .07, .07, .07, .07, .07, .05], car.low, 0, 6)
		# Sill between the wheels.
		var from: float = car.axles[0] + .46
		var to: float = car.axles[1] - .46
		kit.soft_box(Vector3((from + to) * .5, .37, z * .84), Vector3(to - from, .15, .14), car.low, 0, Vector3.ZERO, .9)
		if look != "police":
			kit.soft_box(Vector3(float(car.door[0]) + 1.32, .95, z * (SIDE - .01)), Vector3(.17, .045, .05), CREAM, 0, Vector3.ZERO, .9)
	# The doorway behind the driver's door, and the same door, shut, on the other side.
	slab(low_edges(car), car, false, 1.0, .008, -.02, DARK, Vector3.ZERO, 5, 5)
	slab(window_edges(car, 0.0), car, true, 1.0, .006, -.02, DARK, Vector3.ZERO, 4, 3)
	leaf(look, car, -1.0, Vector3.ZERO)
	# Bumpers, grille, plates.
	for end in [-1.0, 1.0]:
		kit.puff_box(Vector3(end * (l - .02), .47, 0), Vector3(.20, .19, 1.42), CREAM, 0, Vector3.ZERO, .95)
		for z in [-.70, .70]:
			kit.ball(Vector3(end * (l - .10), .47, z), Vector3(.26, .19, .30), CREAM, 0, Vector3.ZERO, 6)
	kit.soft_box(Vector3(-l + .015, .77, 0), Vector3(.10, .17, .58), DARK, 0, Vector3.ZERO, .95)
	kit.soft_box(Vector3(l - .01, .74, 0), Vector3(.05, .15, .40), CREAM, 0, Vector3.ZERO, .6)
	match look:
		"family":   # roof rails
			for z in [-.47, .47]:
				kit.tube([Vector3(-.28 + c, HEAD + .18, z), Vector3(-.2 + c, HEAD + .29, z), Vector3(.55 + c, HEAD + .29, z), Vector3(.63 + c, HEAD + .18, z)], [.035, .035, .035, .035], car.low, 0, 5)
		"taxi":
			kit.soft_box(Vector3(0, 1.905, 0), Vector3(.62, .13, .24), "e9a522", 0, Vector3.ZERO, .7)
			kit.puff_box(Vector3(0, 2.085, 0), Vector3(.92, .30, .25), CREAM, 0, Vector3.ZERO, .5)
			for z in [-1.0, 1.0]:
				checks(car, z, false, Vector3.ZERO)
			checks(car, -1.0, true, Vector3.ZERO)
		"police":
			kit.soft_box(Vector3(-.02, 1.885, 0), Vector3(.36, .09, 1.14), DARK, 0, Vector3.ZERO, .7)
			for z in [-1.0, 1.0]:
				var back: float = car.door[0] + car.door[1] + .03
				slab([[.60, back, .66], [1.0, back, .72]], car, false, z, .02, -.02, CREAM, Vector3.ZERO, 3, 3)
				# The stripe lies on the body: along the front wing and the rear one.
				for run in [[-1.60, -.93], [.76, 1.62]]:
					slab([[.935, run[0], run[1]], [.985, run[0], run[1]]], car, false, z, .012, -.02, "3f8fe0", Vector3.ZERO, 5, 1)

## The driver's door, about its hinge.
func door(look: String, car: Dictionary) -> void:
	var d: Array = car.door
	var hinge := Vector3(d[0], d[2], d[3])
	leaf(look, car, 1.0, hinge)
	if look == "taxi":
		checks(car, 1.0, true, hinge)

func leaf(look: String, car: Dictionary, z: float, hinge: Vector3) -> void:
	var d: Array = car.door
	# Both halves are cut from the car's own sides, so the shut door lies flush in them.
	slab(low_edges(car), car, false, z, .024, -.03, car.panel, hinge, 5, 5)
	slab(window_edges(car, 0.0), car, true, z, .022, -.03, car.roof, hinge, 5, 3)
	slab(window_edges(car, .07), car, true, z, .030, .0, GLASS, hinge, 4, 2)
	var grip: float = d[0] + d[1] - .17
	kit.soft_box(Vector3(grip, .95, (body_z(car, grip, .95) + .035) * z) - hinge, Vector3(.17, .045, .04), CREAM if look != "police" else DARK, 0)
	# Round mirror on a short arm at the window's front corner.
	var at: float = window_edges(car, 0.0)[0][1] + .06
	var out := cabin_z(car, at, 1.12)
	kit.soft_box(Vector3(at, 1.12, (out + .07) * z) - hinge, Vector3(.06, .05, .18), car.low, 0)
	kit.ball(Vector3(at - .02, 1.17, (out + .19) * z) - hinge, Vector3(.12, .19, .20), car.paint, 0, Vector3.ZERO, 8)

## The door's lower half, rows of [height, front x, rear x]: round the wheel arch at the front.
func low_edges(car: Dictionary) -> Array:
	var d: Array = car.door
	var rows := []
	for i in 6:
		var y := lerpf(float(d[2]) - .04, 1.045, i / 5.0)
		var up: float = y - float(car.wheel) - .04
		var arch: float = float(car.axles[0]) + (sqrt(ARCH * ARCH - up * up) if absf(up) < ARCH else -1.0)
		rows.append([y, maxf(float(d[0]) + .01, arch), float(d[0]) + float(d[1]) - .01])
	return rows

## The window half, `inset` in from the frame: its front edge leans with the windscreen.
func window_edges(car: Dictionary, inset: float) -> Array:
	var rear: float = car.door[0] + car.door[1] - .01 - inset
	var rows := []
	for y: float in [1.035 + inset, 1.30, HEAD - inset * .8]:
		var span := cabin_span(car, y)
		rows.append([y, (span.x + span.y) * .5 - (span.y - span.x) * .5 * .86 + inset, rear])
	return rows

## Half width of the body's side at x and height y.
func body_z(car: Dictionary, x: float, y: float) -> float:
	var share := x / float(car.half)
	var k := 1
	while k < HULL.size() - 1 and float(HULL[k][0]) < share:
		k += 1
	var a: Array = HULL[k - 1]
	var b: Array = HULL[k]
	var t := clampf((share - a[0]) / (b[0] - a[0]), 0, 1)
	var low := lerpf(a[2], b[2], t)
	var high := lerpf(a[3], b[3], t)
	var rise := clampf((y - low) / (high - low) * 2.0 - 1.0, -.995, .995)
	return lerpf(a[1], b[1], t) * pow(sqrt(1.0 - pow(pow(absf(rise), 1.0 / .55), 2.0)), .42)

## The cabin's front and rear x at height y (with its shift).
func cabin_span(car: Dictionary, y: float) -> Vector3:
	var k := 1
	while k < CABIN.size() - 1 and float(CABIN[k][0]) < y:
		k += 1
	var a: Array = CABIN[k - 1]
	var b: Array = CABIN[k]
	var t := clampf((y - a[0]) / (b[0] - a[0]), 0, 1)
	return Vector3(lerpf(a[1], b[1], t) + car.cabin, lerpf(a[2], b[2], t) + car.cabin, lerpf(a[3], b[3], t))

func cabin_z(car: Dictionary, x: float, y: float) -> float:
	var span := cabin_span(car, y)
	var share := clampf((x - (span.x + span.y) * .5) / ((span.y - span.x) * .5), -.995, .995)
	return span.z * pow(1.0 - pow(share, 4.0), .25)

## A thin shell on the car's side between `rows` of [height, front x, rear x]: its outside stands `outer`
## off the body or cabin and its inside `inner`, so it is solid when the door is open.
func slab(rows: Array, car: Dictionary, cabin: bool, side: float, outer: float, inner: float, tint: String, hinge: Vector3, columns: int, lines: int) -> void:
	var flat := func(i: int, j: int) -> Vector3:
		var v := float(j) / lines * (rows.size() - 1)
		var k := mini(int(v), rows.size() - 2)
		var row := []
		for n in 3:
			row.append(lerpf(rows[k][n], rows[k + 1][n], v - k))
		var x := lerpf(row[1], row[2], float(i) / columns)
		var z: float = cabin_z(car, x, row[0]) if cabin else body_z(car, x, row[0])
		return Vector3(x, row[0], z * side)
	# Straight out of the surface, also where the side bends over into the bonnet.
	var facing := func(i: int, j: int) -> Vector3:
		var along: Vector3 = flat.call(mini(i + 1, columns), j) - flat.call(maxi(i - 1, 0), j)
		var up: Vector3 = flat.call(i, mini(j + 1, lines)) - flat.call(i, maxi(j - 1, 0))
		var n := along.cross(up).normalized()
		return n if n.z * side > 0 else -n
	var point := func(i: int, j: int, off: float) -> Vector3:
		return flat.call(i, j) + facing.call(i, j) * off - hinge
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var ids := PackedInt32Array()
	for skin in 2:
		var first := verts.size()
		for j in lines + 1:
			for i in columns + 1:
				var p: Vector3 = point.call(i, j, outer if skin == 0 else inner)
				var n: Vector3 = facing.call(i, j)
				verts.append(p)
				norms.append(n if skin == 0 else -n)
		for j in lines:
			for i in columns:
				var k := first + j * (columns + 1) + i
				var out := Vector3(0, 0, side if skin == 0 else -side)
				kit._face(ids, verts, k, k + 1, k + columns + 2, out)
				kit._face(ids, verts, k, k + columns + 2, k + columns + 1, out)
	var rim := []
	for i in columns: rim.append([i, 0, i + 1, 0, Vector3.DOWN])
	for i in columns: rim.append([i, lines, i + 1, lines, Vector3.UP])
	for j in lines: rim.append([0, j, 0, j + 1, Vector3.LEFT])
	for j in lines: rim.append([columns, j, columns, j + 1, Vector3.RIGHT])
	for r in rim:
		var k := verts.size()
		for off in [outer, inner]:
			verts.append(point.call(r[0], r[1], off)); verts.append(point.call(r[2], r[3], off))
			norms.append(r[4]); norms.append(r[4])
		kit._face(ids, verts, k, k + 1, k + 3, r[4])
		kit._face(ids, verts, k, k + 3, k + 2, r[4])
	kit._emit(Vector3.ZERO, Vector3.ZERO, verts, norms, ids, tint, 0)

## The taxi's checked band: the squares on the front door, or those behind it.
func checks(car: Dictionary, z: float, front: bool, hinge: Vector3) -> void:
	var edge: float = car.door[0] + car.door[1]
	for i in 11:
		var x := edge - .085 - .15 * (4 - i)
		if (x < edge) != front or x + .075 > float(car.axles[1]) - .50:
			continue
		for row in 2:
			if (i + row) % 2 == 0:
				var y := .76 + row * .075
				if x - .075 > low_edges(car)[3][1]:
					kit.bx(Vector3(x, y, (body_z(car, x, y) + (.022 if front else .004)) * z) - hinge, Vector3(.15, .075, .03), TYRE, 0)

static func power(value: float, exponent: float) -> float:
	return signf(value) * pow(absf(value), exponent)

## A level rounded rectangle from x0 to x1, `half` wide to each side.
func oval(y: float, x0: float, x1: float, half: float) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for j in SIDES:
		var a := TAU * j / SIDES
		ring.append(Vector3((x0 + x1) * .5 + (x1 - x0) * .5 * power(cos(a), .5), y, half * power(sin(a), .5)))
	return ring

## A smooth closed skin over rings of SIDES points, with flat-fanned ends.
func loft(rings: Array, tint: String) -> void:
	var verts := PackedVector3Array()
	var middle := Vector3.ZERO
	var centres := []
	for ring: PackedVector3Array in rings:
		verts.append_array(ring)
		var centre := Vector3.ZERO
		for p in ring:
			centre += p / SIDES
		centres.append(centre)
		middle += centre / rings.size()
	verts.append(centres[0])
	verts.append(centres[-1])
	var faces := []
	for r in rings.size() - 1:
		for j in SIDES:
			var a := r * SIDES + j
			var b := r * SIDES + (j + 1) % SIDES
			faces.append([a, b, b + SIDES]); faces.append([a, b + SIDES, a + SIDES])
	var last := (rings.size() - 1) * SIDES
	for j in SIDES:
		faces.append([verts.size() - 2, j, (j + 1) % SIDES])
		faces.append([verts.size() - 1, last + j, last + (j + 1) % SIDES])
	var norms := PackedVector3Array()
	norms.resize(verts.size())
	var ids := PackedInt32Array()
	for f in faces:
		var n: Vector3 = (verts[f[1]] - verts[f[0]]).cross(verts[f[2]] - verts[f[0]])
		var out: Vector3 = (verts[f[0]] + verts[f[1]] + verts[f[2]]) / 3.0 - middle
		if n.dot(out) < 0:
			n = -n
		for k in f:
			norms[k] += n
		kit._face(ids, verts, f[0], f[1], f[2], n)
	for k in norms.size():
		norms[k] = norms[k].normalized()
	kit._emit(Vector3.ZERO, Vector3.ZERO, verts, norms, ids, tint, 0)
