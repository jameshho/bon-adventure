extends RefCounted
## One family of roofs for the whole town (24 Dec 2026, docs/evidence/soft-roofs-20261223/README.md):
## clay tiles in rows, round ribs down the slope, a rounded ridge and a soft edge, in gentle colours that
## still tell the buildings apart. Everything is plain geometry in one vertex-coloured mesh: no textures,
## no lights, no scripts. Heights, footprints and collisions of the old roofs stay.
##   const Roofs := preload("res://scripts/buildings/soft_roofs.gd")
##   Roofs.tiles(kit, rect, base, rise, tint)   # hipped tile field (rise 0: flat, only shaded like a slope)
##   Roofs.cone(kit, centre, radius, sides, y0, y1, tint, rows)   # towers and pavilions
const Kit := preload("res://scripts/world/soft_kit.gd")
const Palette := preload("res://scripts/core/game_palette.gd")

## Tile rows go down the slope like steps: each row's lower edge stands LIP above the row below.
const LIP := 0.07
const RIB := 0.09

## A hipped tile roof over `rect` (x, z). `rise` is the ridge's height above `base`; with 0 the field is
## flat but its faces take the light of a gentle slope, so a flat slab reads as a tiled roof.
static func tiles(kit: Kit, rect: Rect2, base: float, rise: float, tint: Color, row := 1.3, rib := 1.0) -> void:
	var half := minf(rect.size.x, rect.size.y) * .5
	var rows := maxi(2, roundi(half / row))
	var step := half / rows
	var up := rise / half
	var look := maxf(up, .30)
	var dark := Kit.hex(tint.darkened(.13))
	var centre := Vector3(rect.get_center().x, base, rect.get_center().y)
	for out: Vector3 in [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0)]:
		var along := Vector3(-out.z, 0, out.x)
		var reach := absf(out.x) * rect.size.x * .5 + absf(out.z) * rect.size.y * .5
		var span := absf(along.x) * rect.size.x * .5 + absf(along.z) * rect.size.y * .5
		var normal := (out * look + Vector3.UP).normalized()
		for k in rows:
			var d0 := k * step
			var d1 := (k + 1) * step
			var w0 := span - d0
			var w1 := span - d1
			var low := centre + out * (reach - d0) + Vector3.UP * (d0 * up + LIP)
			var high := centre + out * (reach - d1) + Vector3.UP * (d1 * up)
			var shade: Color = tint.lightened(.035) if k % 2 == 0 else tint.darkened(.035)
			_quad(kit, low - along * w0, low + along * w0, high + along * w1, high - along * w1, normal, Kit.hex(shade))
			_quad(kit, low - along * w0 - Vector3.UP * LIP, low + along * w0 - Vector3.UP * LIP, low + along * w0, low - along * w0, out, dark)
		if rib > 0.0:
			var count := maxi(1, floori(span * 2.0 / rib))
			var gap := span * 2.0 / count
			for i in count:
				var u := -span + gap * (i + .5)
				var length := minf(half, span - absf(u)) - .12
				if length < .4:
					continue
				var a := centre + out * reach + along * u + Vector3.UP * (LIP * .5)
				_ridge(kit, a, a - out * length + Vector3.UP * length * up, along, RIB, RIB * .85, Kit.hex(tint.lightened(.09)), look, out)
	# Hips and ridge under one row of round caps.
	var cap := Kit.hex(tint.darkened(.10))
	var long_x := rect.size.x >= rect.size.y
	var e := Vector3(rect.size.x * .5 - half, 0, 0) if long_x else Vector3(0, 0, rect.size.y * .5 - half)
	var mid := centre + Vector3.UP * (rise + LIP * .5)
	if e.length() > .05:
		_cap(kit, mid - e, mid + e, cap)
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var foot := centre + Vector3(corner.x * rect.size.x * .5, LIP * .5, corner.y * rect.size.y * .5)
		_cap(kit, foot, mid + e * (corner.x if long_x else corner.y), cap)

## A tiled pyramid with `sides` flat faces.
static func cone(kit: Kit, centre: Vector3, radius: float, sides: int, y0: float, y1: float, tint: Color, rows := 4, turn := 0.0) -> void:
	var dark := Kit.hex(tint.darkened(.16))
	for s in sides:
		var a := turn + s * TAU / sides
		var b := turn + (s + 1) * TAU / sides
		var da := Vector3(cos(a), 0, sin(a))
		var db := Vector3(cos(b), 0, sin(b))
		var out := (da + db).normalized()
		var normal := (out * (y1 - y0) + Vector3.UP * radius * cos(PI / sides)).normalized()
		for k in rows:
			var t0 := k / float(rows)
			var t1 := (k + 1) / float(rows)
			var r0 := radius * (1 - t0) + (.05 if k > 0 else 0.0)
			var r1 := radius * (1 - t1)
			var low := centre + Vector3.UP * (lerpf(y0, y1, t0) - (.03 if k > 0 else 0.0))
			var high := centre + Vector3.UP * lerpf(y0, y1, t1)
			var shade: Color = tint.lightened(.05) if k % 2 == 0 else tint.darkened(.04)
			_quad(kit, low + da * r0, low + db * r0, high + db * r1, high + da * r1, normal, Kit.hex(shade))
			if k > 0:
				_quad(kit, low + da * r0, low + db * r0, low + db * (r0 - .07) - Vector3.UP * .04, low + da * (r0 - .07) - Vector3.UP * .04, (out - Vector3.UP).normalized(), dark)
		# The eave: a rounded tile edge and its underside, so the hat has body when seen from below.
		var foot := centre + Vector3.UP * y0
		_quad(kit, foot + da * radius, foot + db * radius, foot + db * (radius - .02) - Vector3.UP * .1, foot + da * (radius - .02) - Vector3.UP * .1, out, dark)
		_quad(kit, foot + da * (radius - .02) - Vector3.UP * .1, foot + db * (radius - .02) - Vector3.UP * .1, foot + db * (radius - .5) - Vector3.UP * .02, foot + da * (radius - .5) - Vector3.UP * .02, Vector3.DOWN, dark)
		_cap(kit, centre + da * (radius - .06) + Vector3.UP * (y0 + .02), centre + Vector3.UP * (y1 + .02), Kit.hex(tint.darkened(.08)), .09)

## A soft rounded board round the edge of a flat roof, inside its footprint.
static func edge(kit: Kit, rect: Rect2, base: float, width := .32, height := .16, tint := Palette.TRIM) -> void:
	var c := rect.get_center()
	for out: Vector3 in [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0)]:
		var along := Vector3(-out.z, 0, out.x)
		var reach := absf(out.x) * rect.size.x * .5 + absf(out.z) * rect.size.y * .5 - width * .5
		var span := absf(along.x) * rect.size.x * .5 + absf(along.z) * rect.size.y * .5 - width * .5
		var at := Vector3(c.x, base, c.y) + out * reach
		_ridge(kit, at - along * span, at + along * span, out, width * .5, height, Kit.hex(tint), 0.0, Vector3.ZERO)

# --- Small things on a large roof ---------------------------------------------------------------

## Skylight: a cream frame with two panes of light sky blue (solid, no transparency). 0.3 high.
static func skylight(kit: Kit, at: Vector3, size := Vector2(2.4, 1.6)) -> void:
	kit.soft_box(at + Vector3.UP * .13, Vector3(size.x, .3, size.y), Kit.hex(Palette.TRIM), Kit.MATTE, Vector3.ZERO, .5)
	for side in [-1, 1]:
		kit.bx(at + Vector3(side * size.x * .235, .285, 0), Vector3(size.x * .4, .04, size.y - .36), Kit.hex(Color("9fcfe0")), Kit.MATTE)

## Whitewashed chimney with a tiled hat.
static func chimney(kit: Kit, at: Vector3, tint: Color, height := 1.3) -> void:
	kit.soft_box(at + Vector3.UP * height * .5, Vector3(.8, height, .8), Kit.hex(Palette.WALL_CREAM), Kit.MATTE, Vector3.ZERO, .3)
	kit.soft_box(at + Vector3.UP * height, Vector3(1.02, .16, 1.02), Kit.hex(Palette.TRIM), Kit.MATTE, Vector3.ZERO, .6)
	for x in [-.22, .22]:
		kit.cyl(at + Vector3(x, height + .26, 0), Vector3(.3, .38, .3), Kit.hex(tint), Kit.MATTE, Vector3.ZERO, 8, .85)

# --- Parts ---------------------------------------------------------------------------------------

static func _cap(kit: Kit, a: Vector3, b: Vector3, tint: String, size := .16) -> void:
	_ridge(kit, a, b, (b - a).cross(Vector3.UP).normalized(), size, size * .8, tint, 0.0, Vector3.ZERO)

## A long low bar with a rounded back (three faces) from a to b, lying on the roof.
static func _ridge(kit: Kit, a: Vector3, b: Vector3, side: Vector3, half: float, height: float, tint: String, look: float, out: Vector3) -> void:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var ids := PackedInt32Array()
	for spec in [[-1.0, 0.0, -1.0, .15], [-.5, 1.0, -.45, 1.0], [.5, 1.0, .45, 1.0], [1.0, 0.0, 1.0, .15]]:
		for p in [a, b]:
			verts.append(p + side * half * spec[0] + Vector3.UP * height * spec[1])
			norms.append((side * spec[2] + Vector3.UP * spec[3] + out * look).normalized())
	for k in 3:
		var o := norms[k * 2] + norms[k * 2 + 2]
		kit._face(ids, verts, k * 2, k * 2 + 1, k * 2 + 3, o)
		kit._face(ids, verts, k * 2, k * 2 + 3, k * 2 + 2, o)
	# The end that faces out over the eave.
	var end := (a - b).normalized()
	var first := verts.size()
	for k in 4:
		verts.append(verts[k * 2])
		norms.append(end)
	kit._face(ids, verts, first, first + 1, first + 2, end)
	kit._face(ids, verts, first, first + 2, first + 3, end)
	kit._emit(Vector3.ZERO, Vector3.ZERO, verts, norms, ids, tint, Kit.MATTE)

static func _quad(kit: Kit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3, tint: String) -> void:
	var verts := PackedVector3Array([a, b, c, d])
	var norms := PackedVector3Array([normal, normal, normal, normal])
	var ids := PackedInt32Array()
	kit._face(ids, verts, 0, 1, 2, normal)
	if not c.is_equal_approx(d):
		kit._face(ids, verts, 0, 2, 3, normal)
	kit._emit(Vector3.ZERO, Vector3.ZERO, verts, norms, ids, tint, Kit.MATTE)
