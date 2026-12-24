extends "res://scripts/buildings/eat_rooms.gd"
## The taquería redrawn (23 Dec 2026, docs/evidence/eat-20261223): butter-cream walls, a sea-green
## kitchen wall and a quiet clay floor instead of loud orange on orange. One step of taqueria.gd
## (`soft_taqueria`). Focal point: the arched taco bar with its tiled band under the menu.
## Inside x -67.36..-54.64, z 26.15..41.85, ceiling 4.94; the kitchen wall is z 26.15.
var coral := hexm(Palette.accent("coral", 1), Palette.WALL_CREAM, .22)
var sun := hexm(Palette.SUN, Palette.WALL_CREAM, .35)
var butter := hexm(Palette.WALL_CREAM, Palette.SUN, .16)
var leaf := hexm(Palette.LEAF_DARK, Palette.LEAF, .3)

func build(the_town: Node3D, game) -> void:
	var site: Node3D = the_town.get_node("TaqueriaSite")
	open(the_town, game, site.get_node("Cafe/Taqueria"), site, "Soft taqueria", zone(-67.36, -54.64, .08, 4.94, 26.15, 41.85), [site, the_town.get_node("Map facades/TAQUERÍA")])
	_clear_old()
	_walls()
	_bar()
	_back()
	_party()
	_tables(game)
	_front()
	close()

func _clear_old() -> void:
	var all := zone(-67.45, -54.55, .04, 5.0, 26.05, 41.95)
	cut([
		[["d9661c", "d98a5b"], [zone(-67.6, -54.4, .05, .13, 25.9, 42.1)]],
		[["2a6aa8", "fbf5ea", "e8b23a"], [zone(-67.45, -67.2, .05, 1.45, 26, 42), zone(-54.8, -54.55, .05, 1.45, 26, 42), zone(-67.45, -54.55, .05, 1.45, 41.7, 41.95)]],
		[["b8463a"], [zone(-67.45, -67.2, .3, 1.1, 26, 42), zone(-54.8, -54.55, .3, 1.1, 26, 42)]],
		[["2a6aa8", "b8463a", "e8b23a"], [zone(-63.8, -56.4, .4, 1, 29.1, 29.25)]],
		[["7a4a22"], [zone(-63.8, -56.4, 1.05, 1.16, 28.3, 29.3), zone(-62.3, -57.3, 2.2, 4.3, 26.1, 26.3)]],
		[["2f8a3a", "2fa39a", "7a4fc9", "e63b6e", "f2a531", "f7cf3f"], [zone(-67.3, -54.7, 3.7, 4.3, 30.5, 41), zone(-62, -60, 2.2, 4.7, 34.9, 35.5), zone(-58.1, -56.5, .55, .95, 31, 41), zone(-65.5, -63.9, .55, .95, 31, 41), zone(-67.45, -67.2, 1.6, 3.4, 30.8, 32.9), zone(-67.45, -67.2, 2, 3.2, 36.7, 38.5), zone(-54.8, -54.55, 2, 3.2, 36.7, 38.5)]],
		[["b8463a"], [zone(-67.45, -67.2, 1.6, 3.4, 30.8, 32.9)]],
		[["c9b79c"], [zone(-67.4, -54.6, 4.15, 4.4, 30.7, 41)]],
		[["4a2e1c", "3a2413"], [zone(-55, -54.55, 2, 4, 30, 31)]],
		[["c9d0d6"], [zone(-65.6, -63.4, 1.5, 1.8, 26.2, 27.1)]],
		[["4f7a3a"], [all]],
		[["b8463a"], [zone(-64, -58, .05, .8, 40.7, 41.5), zone(-63.3, -63, 1, 1.4, 28.6, 29)]],
	])
	repaint({
		"e8924a": butter, "2a9d8f": sea_light, "7a4a22": worktop, "2b2b2b": brass, "f2a531": cream,
		"3a8f9e": sea, "b2ecdf": sea_light, "e0614f": coral, "ffc2b5": hexm(Color(coral), Color(cream), .5),
		"f7cf3f": sun, "fbe7a1": hexm(Color(sun), Color(cream), .5),
	}, all)
	repaint({"a3b9a5": butter}, zone(-67.5, -54.5, 0, 5.1, 41.7, 41.99))
	bare_in(all, ["e63b6f"])

## Tiled lower wall: white tiles, a band of blue and clay diamonds, rounded clay cap and foot.
func _low(a: Vector2, b: Vector2, facing: Vector2) -> void:
	var length := a.distance_to(b)
	wall(Vector3((a.x + b.x) * .5, .08, (a.y + b.y) * .5), facing)
	_quad([Vector3(-length * .5, 0, .02), Vector3(length * .5, 0, .02), Vector3(length * .5, 1.16, .02), Vector3(-length * .5, 1.16, .02)], Vector3(0, 0, 1), white)
	soft(Vector3(0, .08, .03), Vector3(length, .16, .06), clay, S, .5)
	soft(Vector3(0, 1.17, .04), Vector3(length, .09, .11), clay, S, .7)
	_diamonds(-length * .5, length * .5, .93, .13, .026)

func _diamonds(x0: float, x1: float, y: float, r: float, z: float) -> void:
	var n := maxi(1, roundi((x1 - x0) / .42))
	var w := (x1 - x0) / n
	for k in n:
		var c := Vector3(x0 + (k + .5) * w, y, z)
		_quad([c + Vector3(-r, 0, 0), c + Vector3(0, -r, 0), c + Vector3(r, 0, 0), c + Vector3(0, r, 0)], Vector3(0, 0, 1), cobalt if k % 2 == 0 else clay)

func _walls() -> void:
	var tile := Palette.SANDY_PAVING.lerp(Palette.TERRACOTTA_LIGHT, .3)
	tile_floor("Taqueria floor", -67.4, -54.6, 26.1, 41.9, .1, .98, tile, Palette.TERRACOTTA_LIGHT, Palette.STONE.lerp(Palette.TERRACOTTA_LIGHT, .15), .1, .16)
	piece("Taqueria lower walls", func() -> void:
		_low(Vector2(-67.36, 26.2), Vector2(-67.36, 41.85), Vector2(1, 0))
		_low(Vector2(-54.64, 26.2), Vector2(-54.64, 41.85), Vector2(-1, 0))
		_low(Vector2(-67.36, 41.85), Vector2(-62.75, 41.85), Vector2(0, -1))
		_low(Vector2(-59.25, 41.85), Vector2(-54.64, 41.85), Vector2(0, -1)))
	piece("Taqueria door casing", func() -> void:
		wall(Vector3(-61, .08, 41.85), Vector2(0, -1))
		_quad([Vector3(-1.75, 3.0, .04), Vector3(1.75, 3.0, .04), Vector3(1.75, 4.9, .04), Vector3(-1.75, 4.9, .04)], Vector3(0, 0, 1), butter)
		for x in [-1.84, 1.84]:
			soft(Vector3(x, 1.5, .05), Vector3(.24, 3.0, .14), worktop, S, .5)
		puff(Vector3(0, 3.06, .06), Vector3(4.1, .24, .2), worktop, S, .5)
		for p in [[0, .95, cobalt], [-1.05, .7, clay], [1.05, .7, clay]]:
			wall_plate(Vector3(p[0], 3.95 if p[0] == 0 else 3.75, 0), p[1], p[2], leaf if p[0] == 0 else ""))
	# A woven blanket with a fringe, in the room's own colours.
	piece("Taqueria blanket", func() -> void:
		wall(Vector3(-67.36, 2.55, 31.8), Vector2(1, 0))
		pipe([Vector3(-1.15, .86, .08), Vector3(1.15, .86, .08)], .03, brass, 6)
		var x := -1.0
		for band in [[.3, sea], [.1, cream], [.2, coral], [.1, sun], [.6, cream], [.1, sun], [.2, coral], [.1, cream], [.3, sea]]:
			soft(Vector3(x + band[0] * .5, .06, .05), Vector3(band[0], 1.6, .05), band[1], S, .2)
			x += band[0]
		for k in 3:
			var c := Vector3(0, -.36 + k * .42, .079)
			_quad([c + Vector3(-.2, 0, 0), c + Vector3(0, -.17, 0), c + Vector3(.2, 0, 0), c + Vector3(0, .17, 0)], Vector3(0, 0, 1), sea)
		for k in 12:
			soft(Vector3(-.92 + k * .167, -.82, .05), Vector3(.05, .16, .03), cream, S, .5))
	var number := 0
	for node in words("painting", zone(-67.5, -54.5, 2, 3.2, 37, 38)):
		var left: bool = (town.global_transform.affine_inverse() * node.global_position).x < -61
		dress(node, drawn("desert picture %d" % number, func() -> void:
			frame = Transform3D(Basis(Vector3.UP, PI / 2 if left else -PI / 2), Vector3.ZERO)
			_desert(1.7, 1.2, left)))
		number += 1

## Hills, a big soft sun and a cactus in a rounded frame.
func _desert(w: float, h: float, evening: bool) -> void:
	puff(Vector3(0, 0, .02), Vector3(w + .16, h + .16, .1), worktop, S, .7)
	var sky := hexm(Color(coral), Color(cream), .55) if evening else hexm(Color(sea_light), Color(cream), .45)
	_quad([Vector3(-w * .5, -h * .5, .075), Vector3(w * .5, -h * .5, .075), Vector3(w * .5, h * .5, .075), Vector3(-w * .5, h * .5, .075)], Vector3(0, 0, 1), sky)
	disc(Vector3(w * .18, h * .1, .076), Vector3(.5, .01, .5), sun, 18, 1.0, Vector3(PI / 2, 0, 0))
	for hill in [[-.2, .34, .45, .084, clay], [.22, .22, .42, .088, hexm(Color(clay), Color(coral), .5)]]:
		var ring := [Vector3(-w * .5, -h * .5, hill[3]), Vector3(w * .5, -h * .5, hill[3])]
		for k in 13:
			var t := 1.0 - k / 12.0
			var d: float = (t - .5 - hill[0]) / hill[2]
			ring.append(Vector3((t - .5) * w, -h * .5 + h * hill[1] * (.35 + .65 * exp(-d * d * 3.0)), hill[3]))
		_quad(ring, Vector3(0, 0, 1), hill[4])
	soft(Vector3(-w * .25, -h * .14, .1), Vector3(.12, .5, .04), leaf, S, .9)
	for s in [-1.0, 1.0]:
		soft(Vector3(-w * .25 + s * .1, -h * .14 - .02 * s, .1), Vector3(.14, .06, .04), leaf, S, .9)
		soft(Vector3(-w * .25 + s * .15, -h * .06 - .02 * s, .1), Vector3(.07, .2, .04), leaf, S, .9)

## White bar with arched clay bays, a tiled band and a wooden top.
func _bar() -> void:
	dress(words("counter", zone(-64, -56, 0, 1, 28, 29.5))[0], drawn("taco bar", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.5, 0))
		plain(Vector3(0, .05, 0), Vector3(6.8, .1, .58), clay)
		puff(Vector3(0, .53, 0), Vector3(7.0, .92, .7), white, S, .25)
		var bay := hexm(Color(clay), Color(cream), .25)
		for k in 7:
			_arch(Vector3(-2.94 + k * .98, .13, .352), .38, .2, .26, bay)
			_arch(Vector3(-2.94 + k * .98, .13, .356), .3, .18, .2, sea_light)
		_quad([Vector3(-3.44, .67, .353), Vector3(3.44, .67, .353), Vector3(3.44, .95, .353), Vector3(-3.44, .95, .353)], Vector3(0, 0, 1), cream)
		_diamonds(-3.4, 3.4, .81, .115, .357)))
	piece("Taco bar top", func() -> void:
		wall(Vector3(-60.1, 1.11, 28.82))
		soft(Vector3.ZERO, Vector3(7.24, .08, .92), worktop, S, .7))
	var cactus := drawn("little cactus", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.36, 0))
		pot(Vector3.ZERO, .22, .2, clay, 12)
		_cactus(Vector3(0, .17, 0), .34, .13))
	dress(words("cactus", zone(-64, -62.5, 1.3, 2, 28, 29.5))[0], cactus)
	var tall := drawn("tall cactus", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -1.05, 0))
		pot(Vector3.ZERO, .62, .5, clay, 16)
		_cactus(Vector3(0, .44, 0), 1.22, .3)
		for p in [[-.12, 1.68, .1], [.08, 1.72, .06], [.33, 1.2, .02]]:
			ball(Vector3(p[0], p[1], p[2]), Vector3(.13, .1, .13), coral, 7))
	for node in words("cactus", zone(-64, -58, .8, 1.5, 40.6, 41.6)):
		dress(node, tall)

func _cactus(at: Vector3, high: float, wide: float) -> void:
	puff(at + Vector3(0, high * .5, 0), Vector3(wide, high, wide), leaf, S, .95)
	for s in [-1.0, 1.0]:
		var y := high * (.42 if s < 0 else .32)
		pipe([at + Vector3(s * wide * .3, y, 0), at + Vector3(s * wide * .95, y + wide * .05, 0), at + Vector3(s * wide * 1.1, y + wide * .35, 0), at + Vector3(s * wide * 1.1, y + high * .28, 0)], wide * .24, leaf, 7)
		ball(at + Vector3(s * wide * 1.1, y + high * .28, 0), Vector3(wide * .48, wide * .48, wide * .48), leaf, 7)

## The kitchen wall: cupboards, tiles, a framed menu, drinks jars with brass taps.
func _back() -> void:
	dress(words("counter", zone(-64, -58, 0, 1, 26, 27.2))[0], drawn("taqueria cupboards", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.475, -.4))
		cupboards(-5.48, 5.48, .78, 10, .95, 0.0, false)
		puff(Vector3(0, .93, .41), Vector3(11.1, .09, .88), worktop, S, .6)))
	piece("Taqueria tiles", func() -> void:
		wall(Vector3(-61, 0, 26.16))
		tiles(-6.3, 6.3, 1.06, 2.0, .02, .16)
		soft(Vector3(0, 2.02, .04), Vector3(12.6, .07, .1), clay, S, .6)
		# The drinks sign's board.
		puff(Vector3(-3.52, 2.25, .02), Vector3(2.5, .46, .09), worktop, S, .7))
	dress(words("menu", bounds)[0], drawn("taqueria menu", func() -> void:
		frame = Transform3D.IDENTITY
		puff(Vector3(0, 0, -.015), Vector3(4.9, 1.94, .09), worktop, S, .7)
		puff(Vector3(0, 0, .01), Vector3(4.66, 1.72, .07), hexm(Palette.INK, Palette.IRON, .45), S, .6)
		for s in [-1.0, 1.0]:
			_cactus(Vector3(s * 1.95, -.62, .05), .72, .19)))
	for title in ["AGUAS FRESCAS label", "MENU label", "TACOS · BURRITOS label"]:
		var text := room.get_node_or_null(title)
		if text != null:
			text.global_position += town.global_basis * Vector3(0, 0, .035)
	for node in words("jar", bounds):
		var tone: String = _tones(node.find_children("*", "MeshInstance3D", true, false)[0])[0]
		dress(node, drawn("jar " + tone, func() -> void:
			frame = Transform3D(Basis.IDENTITY, Vector3(0, -.28, 0))
			turn(Vector3.ZERO, [Vector2(0, 0), Vector2(.17, 0), Vector2(.21, .05), Vector2(.215, .4), Vector2(.17, .5), Vector2(.13, .54)], tone, 16)
			turn(Vector3(0, .53, 0), [Vector2(.13, 0), Vector2(.17, 0), Vector2(.17, .05), Vector2(.05, .09), Vector2(.045, .13), Vector2(0, .14)], worktop, 16)
			soft(Vector3(0, .3, .205), Vector3(.2, .14, .03), cream, S, .8)
			pipe([Vector3(0, .1, .2), Vector3(0, .1, .27), Vector3(0, .05, .28)], .018, brass, 6)))
	dress(words("guitar", bounds)[0], drawn("guitar", func() -> void:
		frame = Transform3D(Basis(Vector3.UP, -PI / 2), Vector3.ZERO)
		var body := hexm(Palette.WOOD, Palette.SUN, .22)
		var dark := hexm(Palette.WOOD_DARK, Palette.WOOD, .25)
		var up := Vector3(PI / 2, 0, 0)
		disc(Vector3(0, -.16, .0), Vector3(.52, .1, .5), body, 18, 1.0, up)
		disc(Vector3(0, .12, .0), Vector3(.38, .1, .4), body, 18, 1.0, up)
		disc(Vector3(0, .03, .052), Vector3(.17, .012, .17), dark, 14, 1.0, up)
		soft(Vector3(0, .58, .05), Vector3(.075, .92, .04), dark, S, .5)
		soft(Vector3(0, 1.1, .05), Vector3(.13, .22, .05), worktop, S, .6)
		soft(Vector3(0, -.24, .06), Vector3(.2, .035, .03), dark, S, .6)
		for x in [-.02, .0, .02]:
			plain(Vector3(x, .4, .074), Vector3(.006, 1.26, .004), cream)))

## Papel picado on a drooping string, a star piñata and woven lamps, all in four calm colours.
func _party() -> void:
	piece("Papel picado", func() -> void:
		wall(Vector3.ZERO)
		var tones := [coral, sea_light, cream, sun]
		for row in 3:
			var z: float = [39.0, 34.2, 30.8][row]
			var line := []
			for k in 13:
				var t := k / 12.0
				line.append(Vector3(-67.3 + t * 12.6, 4.5 - .42 * sin(fmod(t * 2.0, 1.0) * PI) if k < 12 else 4.5, z))
			for k in 12:
				var a: Vector3 = line[k]
				var b: Vector3 = line[k + 1]
				_quad([a, b, b + Vector3(0, .018, 0), a + Vector3(0, .018, 0)], Vector3(0, 0, 1), cream)
				_quad([a, b, b + Vector3(0, .018, 0), a + Vector3(0, .018, 0)], Vector3(0, 0, -1), cream)
				var tone: String = tones[(k + row) % 4]
				var p := a.lerp(b, .1)
				var q := a.lerp(b, .9)
				var ring := [p, q, q + Vector3(0, -.36, 0)]
				for j in range(1, 4):
					ring.append(q.lerp(p, j / 4.0) + Vector3(0, -.46 if j % 2 == 1 else -.38, 0))
				ring.append(p + Vector3(0, -.36, 0))
				_quad(ring, Vector3(0, 0, 1), tone)
				_quad(ring, Vector3(0, 0, -1), tone)
				# The cut-out flower, seen from both sides.
				var c := p.lerp(q, .5) + Vector3(0, -.19, 0)
				for side in [1.0, -1.0]:
					_quad([c + Vector3(-.15, 0, side * .006), c + Vector3(0, -.11, side * .006), c + Vector3(.15, 0, side * .006), c + Vector3(0, .11, side * .006)], Vector3(0, 0, side), butter))
	var bands := [coral, sun, sea_light, cream]
	dress(word_at(zone(-61.5, -60.5, 3.0, 4.2, 34.7, 35.7)), drawn("star pinata", func() -> void:
		frame = Transform3D.IDENTITY
		ball(Vector3.ZERO, Vector3(.78, .78, .78), coral, 14)
		for k in 7:
			var a := k * TAU / 7 + PI / 2
			var dir := Vector3(cos(a), sin(a), 0)
			var r := Vector3(0, 0, a - PI / 2)
			for j in 3:
				var w0: float = [.36, .25, .14][j]
				var w1: float = [.25, .14, .02][j]
				turn(dir * (.3 + j * .17), [Vector2(w0 * .5, 0), Vector2(w1 * .5, .17)], bands[(j + 1) % 4], 9, r)
			for j in 2:
				soft(dir * (.86 + j * .05) + Vector3(0, -.07 - j * .03, 0), Vector3(.035, .16, .035), bands[(k + j) % 4], S, .5)))
	var shade := drawn("woven lamp", func() -> void:
		frame = Transform3D.IDENTITY
		var straw := hexm(Palette.WOOD, Palette.SUN, .45)
		var light := hexm(Palette.WOOD, Palette.CREAM, .6)
		turn(Vector3(0, -.17, 0), [Vector2(.35, 0), Vector2(.35, .05)], light, 16)
		turn(Vector3(0, -.12, 0), [Vector2(.35, 0), Vector2(.31, .11)], straw, 16)
		turn(Vector3(0, -.01, 0), [Vector2(.31, 0), Vector2(.23, .1)], light, 16)
		turn(Vector3(0, .09, 0), [Vector2(.23, 0), Vector2(.09, .09), Vector2(0, .1)], straw, 16)
		turn(Vector3(0, -.165, 0), [Vector2(0, .1), Vector2(.33, 0)], hexm(Palette.SUN, Palette.CREAM, .75), 16)
		ball(Vector3(0, -.12, 0), Vector3(.18, .18, .18), hexm(Palette.SUN, Palette.CREAM, .8), 8))
	for node in words("lamp", bounds):
		dress(node, shade)

func _tables(game) -> void:
	var tones := [coral, sea_light, sun]
	var cloths := []
	for tone in tones:
		cloths.append(drawn("table cloth " + tone, func() -> void:
			frame = Transform3D.IDENTITY
			puff(Vector3(0, -.13, 0), Vector3(1.27, .28, 1.27), tone, S, .35)
			puff(Vector3(0, .004, 0), Vector3(1.0, .02, 1.0), cream, S, .4)
			# A scalloped hem.
			for side in 4:
				var turnto := Basis(Vector3.UP, side * PI / 2)
				for k in 5:
					var c := Vector3(-.46 + k * .23, -.26, .636)
					var ring := []
					for j in 6:
						var a := PI + j * PI / 5
						ring.append(turnto * (c + Vector3(cos(a) * .11, sin(a) * .07, 0)))
					_quad(ring, turnto * Vector3(0, 0, 1), cream)))
	for node in words("tablecloth", bounds):
		var at: Vector3 = town.global_transform.affine_inverse() * node.global_position
		dress(node, cloths[clampi(roundi((40 - at.z) / 3.5), 0, 2)])
	var soft_tones := {
		"3a8f9e": sea, "b2ecdf": sea_light, "e0614f": coral, "ffc2b5": hexm(Color(coral), Color(cream), .5),
		"f7cf3f": sun, "fbe7a1": hexm(Color(sun), Color(cream), .5), "7a4a22": worktop,
	}
	var seats := []
	for node in words("chair", bounds):
		seats.append_array(node.find_children("*", "MeshInstance3D", true, false))
	tint(seats, soft_tones)
	var calm := {"7a4fc9": cream, "e63b6f": cream, "e8d23a": cream, "2fa39a": cream, "3c9a4f": cream, "f2a531": cream}
	for node in words("napkin", bounds):
		for view in node.find_children("*", "MeshInstance3D", true, false):
			if calm.has(_tones(view)[0]):
				view.material_override = game.material_for(Color(coral if _tones(view)[0] in ["e8d23a", "3c9a4f", "2fa39a"] else sea))
	bare_in(bounds, ["7a4a22"])
	piece("Taqueria table legs", func() -> void:
		wall(Vector3.ZERO)
		for x in [-57.3, -64.7]:
			for z in [39.4, 35.9, 32.5]:
				table_leg(Vector3(x, .1, z), .72, worktop, .34, 10))

## Rounded awnings over both windows, a clay arch round the door.
func _front() -> void:
	cut([[["b44a6a", "f2e6cf"], [zone(-68, -62.4, 2.85, 3.6, 42.4, 44.4), zone(-59.6, -54, 2.85, 3.6, 42.4, 44.4)]]])
	outside("Taqueria porch", func() -> void:
		for x in [-57.05, -64.95]:
			wall(Vector3(x, 0, 42.45))
			awning(Vector3.ZERO, 2.12, 2.98, .5, 1.5, coral, cream)
		wall(Vector3(-61, 0, 42.13))
		for x in [-1.86, 1.86]:
			soft(Vector3(x, 1.6, .06), Vector3(.3, 3.2, .2), clay, S, .5)
			disc(Vector3(x * 1.13, 2.5, .22), Vector3(.17, .1, .17), brass, 10, 1.0, Vector3(PI / 2, 0, 0))
		puff(Vector3(0, 3.3, .08), Vector3(4.2, .28, .26), clay, S, .5)
		wall(Vector3(-61, 3.3, 42.35))
		_diamonds(-1.9, 1.9, 0, .1, .005))
