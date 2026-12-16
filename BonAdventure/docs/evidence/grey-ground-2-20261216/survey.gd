extends SceneTree
## Ground-height survey (16 Dec 2026, docs/evidence/grey-ground-2-20261216/NOTES.md), geometry
## only, no rendering:
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . \
##     --script res://docs/evidence/grey-ground-2-20261216/survey.gd -- <out-prefix>
## Rasterises every visible upward face near the ground (town y -0.2..0.45) into a 0.25 m grid in
## town coordinates (+X west, +Z north) and keeps the topmost face per cell. Writes
## <out-prefix>.png (top height as grey levels; red = a seam where the topmost surface steps by
## 3 mm to 12 cm between neighbouring cells; magenta = two different meshes within 3 mm of each
## other on top, a z-fight risk; west is left, north is up) and <out-prefix>.tsv (seams grouped by
## the pair of top meshes, with their heights, length and extent). Writes nothing else.
const CELL := .25
const X0 := -175.0
const X1 := 165.0
const Z0 := -15.0
const Z1 := 315.0
const YMIN := -.2
const YMAX := .45

var town: Node3D
var w: int
var h: int
var top: PackedFloat32Array
var owner_ix: PackedInt32Array
var fight: PackedByteArray
var owners: Array = []
var fight_pairs := {}
var unit_roots := {}

func _initialize(): run.call_deferred()

func run() -> void:
	var prefix: String = OS.get_cmdline_user_args()[0]
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.player.set_physics_process(false)
	game.interaction.set_physics_process(false)
	for i in 4:
		await process_frame
	town = game.apartment
	var reg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/buildings.json"))
	for unit in reg.units:
		for part in reg.units[unit].parts:
			var n := town.get_node_or_null(NodePath(part))
			if n:
				unit_roots[n] = unit
	w = int((X1 - X0) / CELL)
	h = int((Z1 - Z0) / CELL)
	top.resize(w * h)
	top.fill(-99.0)
	owner_ix.resize(w * h)
	owner_ix.fill(-1)
	fight.resize(w * h)
	fight.fill(0)
	var t0 := Time.get_ticks_msec()
	collect(town)
	print("SURVEY rasterised %d meshes in %d ms" % [owners.size(), Time.get_ticks_msec() - t0])
	write_outputs(prefix)
	print("SURVEY done")
	quit()

func unit_of(node: Node) -> String:
	var n := node
	while n != null and n != town:
		if unit_roots.has(n):
			return unit_roots[n]
		n = n.get_parent()
	return "base"

func collect(node: Node) -> void:
	if node.name == "StaticRenderBatches":
		return
	for child in node.get_children():
		collect(child)
	if not node is MeshInstance3D:
		return
	var mi := node as MeshInstance3D
	if mi.mesh == null or str(mi.get_meta("baked_merge", "")) == "far":
		return
	var shown := mi.is_visible_in_tree() or (mi.has_meta("render_batched")
		and (mi.get_parent() as Node3D).is_visible_in_tree())
	if not shown or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
		return
	var xf: Transform3D = town.global_transform.affine_inverse() * mi.global_transform
	# Cheap reject: the mesh's box must reach the ground band.
	var bb: AABB = xf * mi.mesh.get_aabb()
	if bb.position.y > YMAX or bb.end.y < YMIN:
		return
	var ix := -1
	for s in mi.mesh.get_surface_count():
		var arr: Array = mi.mesh.surface_get_arrays(s)
		if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
			continue
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx = arr[Mesh.ARRAY_INDEX]
		var n: int = idx.size() if idx != null and idx.size() > 0 else verts.size()
		var norms = arr[Mesh.ARRAY_NORMAL]
		var nb := xf.basis.inverse().transposed()
		var tv := PackedVector3Array()
		tv.resize(verts.size())
		for i in verts.size():
			tv[i] = xf * verts[i]
		for t in range(0, n - 2, 3):
			var ia := t
			var ib := t + 1
			var ic := t + 2
			if idx != null and idx.size() > 0:
				ia = idx[t]; ib = idx[t + 1]; ic = idx[t + 2]
			var a := tv[ia]
			var b := tv[ib]
			var c := tv[ic]
			var nrm := (b - a).cross(c - a)
			if nrm.length() < 1e-6 or absf(nrm.normalized().y) < .97:
				continue
			# Keep only faces that look up (by the mesh's own normal), so box bottoms are skipped.
			if norms != null and norms.size() > ia and (nb * norms[ia]).normalized().y < .9:
				continue
			if a.y < YMIN or a.y > YMAX or b.y < YMIN or b.y > YMAX or c.y < YMIN or c.y > YMAX:
				continue
			if ix < 0:
				ix = owners.size()
				owners.append([str(town.get_path_to(mi)), unit_of(mi)])
			raster(a, b, c, ix)

func raster(a: Vector3, b: Vector3, c: Vector3, ix: int) -> void:
	var minx := minf(a.x, minf(b.x, c.x))
	var maxx := maxf(a.x, maxf(b.x, c.x))
	var minz := minf(a.z, minf(b.z, c.z))
	var maxz := maxf(a.z, maxf(b.z, c.z))
	var c0 := maxi(0, int(floor((X1 - maxx) / CELL)))
	var c1 := mini(w - 1, int(floor((X1 - minx) / CELL)))
	var r0 := maxi(0, int(floor((Z1 - maxz) / CELL)))
	var r1 := mini(h - 1, int(floor((Z1 - minz) / CELL)))
	if c0 > c1 or r0 > r1:
		return
	var d := (b.x - a.x) * (c.z - a.z) - (c.x - a.x) * (b.z - a.z)
	if absf(d) < 1e-9:
		return
	for r in range(r0, r1 + 1):
		var pz := Z1 - (r + .5) * CELL
		for col in range(c0, c1 + 1):
			var px := X1 - (col + .5) * CELL
			var u := ((b.x - px) * (c.z - pz) - (c.x - px) * (b.z - pz)) / d
			var v := ((c.x - px) * (a.z - pz) - (a.x - px) * (c.z - pz)) / d
			var wgt := 1.0 - u - v
			if u < -1e-4 or v < -1e-4 or wgt < -1e-4:
				continue
			var y := u * a.y + v * b.y + wgt * c.y
			var k := r * w + col
			var cur := top[k]
			if absf(y - cur) < .003 and owner_ix[k] != ix and owner_ix[k] >= 0:
				fight[k] = 1
				var key := "%d|%d" % [mini(ix, owner_ix[k]), maxi(ix, owner_ix[k])]
				if not fight_pairs.has(key):
					fight_pairs[key] = [0, px, px, pz, pz, y]
				var fp: Array = fight_pairs[key]
				fp[0] += 1
				fp[1] = minf(fp[1], px); fp[2] = maxf(fp[2], px)
				fp[3] = minf(fp[3], pz); fp[4] = maxf(fp[4], pz)
				if y > cur:
					top[k] = y
				continue
			if y > cur:
				top[k] = y
				owner_ix[k] = ix
				fight[k] = 0

func write_outputs(prefix: String) -> void:
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	var seams := {}
	for r in h:
		for col in w:
			var k := r * w + col
			var y := top[k]
			if y < -50.0:
				img.set_pixel(col, r, Color(0, 0, .25))
				continue
			var g := clampf((y - YMIN) / (YMAX - YMIN), 0.0, 1.0)
			var px := Color(g, g, g)
			if fight[k]:
				px = Color(1, 0, 1)
			for nb in [k + 1, k + w]:
				if (nb == k + 1 and col == w - 1) or nb >= w * h:
					continue
				var y2 := top[nb]
				if y2 < -50.0:
					continue
				var dy := absf(y - y2)
				if dy >= .003 and dy <= .12 and owner_ix[k] != owner_ix[nb]:
					px = Color(1, 0, 0)
					var ka := mini(owner_ix[k], owner_ix[nb])
					var kb := maxi(owner_ix[k], owner_ix[nb])
					var key := "%d|%d|%.3f|%.3f" % [ka, kb, top[k] if owner_ix[k] == ka else y2, y2 if owner_ix[k] == ka else top[k]]
					var x := X1 - (col + .5) * CELL
					var z := Z1 - (r + .5) * CELL
					if not seams.has(key):
						seams[key] = [0, x, x, z, z]
					var s: Array = seams[key]
					s[0] += 1
					s[1] = minf(s[1], x); s[2] = maxf(s[2], x)
					s[3] = minf(s[3], z); s[4] = maxf(s[4], z)
			img.set_pixel(col, r, px)
	img.save_png(prefix + ".png")
	var rows := []
	for key in seams:
		var p: PackedStringArray = key.split("|")
		rows.append([seams[key][0], p, seams[key]])
	rows.sort_custom(func(x, y): return x[0] > y[0])
	var out := FileAccess.open(prefix + ".tsv", FileAccess.WRITE)
	out.store_line("cells\tunit_a\ttop_a\tnode_a\tunit_b\ttop_b\tnode_b\tx_min\tx_max\tz_min\tz_max")
	for row in rows:
		var p: PackedStringArray = row[1]
		var oa: Array = owners[int(p[0])]
		var ob: Array = owners[int(p[1])]
		var s: Array = row[2]
		out.store_line("%d\t%s\t%s\t%s\t%s\t%s\t%s\t%.1f\t%.1f\t%.1f\t%.1f" % [row[0], oa[1], p[2], oa[0], ob[1], p[3], ob[0], s[1], s[2], s[3], s[4]])
	out.store_line("# z-fight pairs (two meshes' top faces within 3 mm): cells, unit_a, node_a, unit_b, node_b, y, x_min, x_max, z_min, z_max")
	for key in fight_pairs:
		var p: PackedStringArray = key.split("|")
		var f: Array = fight_pairs[key]
		var oa: Array = owners[int(p[0])]
		var ob: Array = owners[int(p[1])]
		out.store_line("#F\t%d\t%s\t%s\t%s\t%s\t%.3f\t%.1f\t%.1f\t%.1f\t%.1f" % [f[0], oa[1], oa[0], ob[1], ob[0], f[5], f[1], f[2], f[3], f[4]])
