extends RefCounted
## Mesh builder first written for the Washington monument plaza (8 Nov 2026,
## docs/guides/public-garden/README.md); the plaza itself is saved in scenes/town/base.scn. Used by the
## bathroom fixtures (scripts/world/bath_fixtures.gd) and the clay animals and characters.

## Triangle soup with explicit normals and vertex colours. `tri` orients each triangle from
## its normals (Godot front faces wind clockwise), so builders need not track winding.
class Geo:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var color := Color.WHITE

	func tri(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3) -> void:
		if (b - a).cross(c - a).dot(na + nb + nc) > 0.0:
			var t := b
			b = c
			c = t
			var tn := nb
			nb = nc
			nc = tn
		verts.append(a); verts.append(b); verts.append(c)
		norms.append(na); norms.append(nb); norms.append(nc)
		cols.append(color); cols.append(color); cols.append(color)

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, na: Vector3, nb: Vector3, nc: Vector3, nd: Vector3) -> void:
		tri(a, b, c, na, nb, nc)
		tri(a, c, d, na, nc, nd)

	## Flat-shaded triangle whose normal faces `outward`.
	func flat(a: Vector3, b: Vector3, c: Vector3, outward: Vector3) -> void:
		var n := (b - a).cross(c - a).normalized()
		if n.dot(outward) < 0.0: n = -n
		tri(a, b, c, n, n, n)

	## Tube through `points`; radii[i] = (half width along the side axis, half depth along
	## the up axis); up_hint picks the up axis (Y for bodies, X for legs). Rounded end caps.
	func loft(points: Array, radii: Array, up_hint: Vector3, segs := 12, caps := true) -> void:
		var count := points.size()
		var rings := []
		var normals := []
		for i in count:
			var t: Vector3 = (points[mini(i + 1, count - 1)] - points[maxi(i - 1, 0)]).normalized()
			var side := t.cross(up_hint)
			if side.length() < 0.05: side = t.cross(Vector3.BACK if absf(t.z) < 0.9 else Vector3.RIGHT)
			side = side.normalized()
			var up := side.cross(t).normalized()
			var r: Vector2 = radii[i]
			var ring := []
			var nring := []
			for j in segs:
				var a := TAU * j / segs
				ring.append(points[i] + side * cos(a) * r.x + up * sin(a) * r.y)
				nring.append((side * cos(a) / r.x + up * sin(a) / r.y).normalized())
			rings.append(ring)
			normals.append(nring)
		for i in count - 1:
			for j in segs:
				var k := (j + 1) % segs
				quad(rings[i][j], rings[i + 1][j], rings[i + 1][k], rings[i][k], normals[i][j], normals[i + 1][j], normals[i + 1][k], normals[i][k])
		if not caps: return
		for end in [0, count - 1]:
			var t: Vector3 = (points[mini(end + 1, count - 1)] - points[maxi(end - 1, 0)]).normalized() * (-1.0 if end == 0 else 1.0)
			var r: Vector2 = radii[end]
			var pole: Vector3 = points[end] + t * minf(r.x, r.y) * 0.8
			for j in segs:
				var k := (j + 1) % segs
				tri(rings[end][j], rings[end][k], pole, normals[end][j].lerp(t, 0.5).normalized(), normals[end][k].lerp(t, 0.5).normalized(), t)

	func ellipsoid(center: Vector3, radii: Vector3, basis := Basis(), segs := 12, rows := 7) -> void:
		var grid := []
		var ngrid := []
		for i in rows + 1:
			var phi := PI * i / rows
			var row := []
			var nrow := []
			for j in segs:
				var th := TAU * j / segs
				var unit := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
				row.append(center + basis * (unit * radii))
				nrow.append((basis * (unit / radii)).normalized())
			grid.append(row)
			ngrid.append(nrow)
		for i in rows:
			for j in segs:
				var k := (j + 1) % segs
				if i > 0: tri(grid[i][j], grid[i + 1][j], grid[i][k], ngrid[i][j], ngrid[i + 1][j], ngrid[i][k])
				if i < rows - 1: tri(grid[i][k], grid[i + 1][j], grid[i + 1][k], ngrid[i][k], ngrid[i + 1][j], ngrid[i + 1][k])

	## Surface of revolution about `center`'s vertical axis. profile = Vector2(radius, height)
	## points, traversed with the solid on the left (outer walls upward, inner walls downward).
	## smooth=false gives crisp mouldings (one normal per profile segment).
	func lathe(center: Vector3, profile: Array, segs := 28, smooth := true) -> void:
		var last := profile.size() - 1
		for i in last:
			var p0: Vector2 = profile[i]
			var p1: Vector2 = profile[i + 1]
			if p0.distance_to(p1) < 0.0001: continue
			var d0: Vector2 = (profile[mini(i + 1, last)] - profile[maxi(i - 1, 0)]) if smooth else (p1 - p0)
			var d1: Vector2 = (profile[mini(i + 2, last)] - profile[i]) if smooth else (p1 - p0)
			var n0 := Vector2(d0.y, -d0.x).normalized()
			var n1 := Vector2(d1.y, -d1.x).normalized()
			for j in segs:
				var a0 := TAU * j / segs
				var a1 := TAU * (j + 1) / segs
				var c0 := Vector3(cos(a0), 0, sin(a0))
				var c1 := Vector3(cos(a1), 0, sin(a1))
				quad(center + c0 * p0.x + Vector3.UP * p0.y, center + c0 * p1.x + Vector3.UP * p1.y,
					center + c1 * p1.x + Vector3.UP * p1.y, center + c1 * p0.x + Vector3.UP * p0.y,
					c0 * n0.x + Vector3.UP * n0.y, c0 * n1.x + Vector3.UP * n1.y,
					c1 * n1.x + Vector3.UP * n1.y, c1 * n0.x + Vector3.UP * n0.y)

	## Straight block with a chamfered cross-section `profile` (Vector2(side, up), convex,
	## any winding), extruded `length` along `tangent` from `center`.
	func block(center: Vector3, tangent: Vector3, length: float, profile: Array) -> void:
		var t := tangent.normalized()
		var side := t.cross(Vector3.UP).normalized()
		var half := t * length * 0.5
		var mid := Vector2.ZERO
		for p in profile: mid += p
		mid /= profile.size()
		var ring := []
		for p in profile: ring.append(center + side * p.x + Vector3.UP * p.y)
		for i in ring.size():
			var a: Vector3 = ring[i]
			var b: Vector3 = ring[(i + 1) % ring.size()]
			var edge: Vector2 = (profile[i] + profile[(i + 1) % ring.size()]) * 0.5 - mid
			var out := side * edge.x + Vector3.UP * edge.y
			flat(a - half, b - half, b + half, out)
			flat(a - half, b + half, a + half, out)
		var c := center + side * mid.x + Vector3.UP * mid.y
		for i in ring.size():
			var a: Vector3 = ring[i]
			var b: Vector3 = ring[(i + 1) % ring.size()]
			flat(a + half, b + half, c + half, t)
			flat(a - half, b - half, c - half, -t)

	func commit() -> ArrayMesh:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		arrays[Mesh.ARRAY_COLOR] = cols
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return mesh
