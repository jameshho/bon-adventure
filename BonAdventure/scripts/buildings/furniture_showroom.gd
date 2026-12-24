extends "res://scripts/buildings/shop_fitout.gd"
## The furniture store as real rooms (23 Dec 2026, docs/evidence/shops-20261223): an oak floor and a
## clean ceiling with beams, a living room round a slatted television wall, a soft bedroom, a library
## wall with a window seat at the far end of the aisle (it was empty) and a lamp department with
## lamps of different shapes. Room: x 114.1..137.9, z 227.6..253.4, floor .03, ceiling 4.54.
const N := Vector2(0, 1)
const SOUTH := Vector2(0, -1)
const W := Vector2(1, 0)
const E := Vector2(-1, 0)
const F := .03

func build(the_town: Node3D, game) -> void:
	open(the_town, game, "Buildings/FurnitureStore", "Buildings/FurnitureStore/Interior", "Showroom rooms", Vector3(114.1, F, 227.6), Vector3(137.9, 4.54, 253.4))
	sweep([
		[114.05, .02, 227.55, 137.95, .3, 253.45, "7a4a22,1f5a47"],   # skirting, door mat
		[114.05, 4.1, 227.55, 137.95, 4.45, 253.45, "2f7d63"],        # green rail
		[114.05, 4.4, 227.55, 137.95, 4.55, 253.45, "fffdf7,fdf4e3"],  # light panels, old ceiling
		[114.05, .031, 227.55, 137.95, .06, 253.45, "-"],               # checker floor
		[114.05, 2.8, 237.8, 121.75, 2.9, 246.85, "2f7d63"],
	])
	_shell()
	_signs()
	_living()
	_bedroom()
	_dining()
	_office()
	_library()
	_lights()
	_front()
	shut()

func _shell() -> void:
	ground("Showroom floor", func() -> void:
		planks(lo.x, hi.x, lo.z, hi.z, F + .024, oak, .85, 5.4)
		frame = Transform3D(Basis.IDENTITY, Vector3(126, F + .026, 228.7))
		_mat(3.3, 1.7, .25, .012, sea)
		_mat(3.0, 1.4, .18, .02, tone(sea, cream, .25)))
	ceiling(cream)
	beams([231.2, 235.5, 239.8, 244.1, 248.4], true)
	piece("Wall boards", func() -> void:
		# Left wall: living room, bedroom, dining room. The slatted wall covers z 230.4..234.7.
		wall(Vector3(lo.x, F, 237.9), W)
		boards(0, 10.3, 1.05, sage_light, tone(cream, sage_light, .35), 4.5)
		wall(Vector3(lo.x, F, 246.6), W)
		boards(0, 8.5, 1.05, rose_light, tone(cream, rose_light, .4), 4.5)
		wall(Vector3(lo.x, F, hi.z), W)
		boards(0, 6.6, 1.05, tone(clay, cream, .62), tone(cream, clay, .1), 4.5)
		wall(Vector3(hi.x, F, 227.6), E)
		boards(0, 8.6, 1.05, tone(clay, cream, .62), tone(cream, clay, .1), 4.5)
		boards(8.6, 17.0, 1.05, tone(sky, cream, .55), tone(cream, sky, .12), 4.5)
		boards(17.0, 25.8, 1.05, tone(butter, cream, .45), tone(cream, butter, .22), 4.5)
		wall(Vector3(hi.x, F, hi.z), SOUTH)
		boards(0, 7.1, 1.05, tone(butter, cream, .45), tone(cream, butter, .22), 4.5)
		boards(16.7, 23.8, 1.05, tone(clay, cream, .62), tone(cream, clay, .1), 4.5)
		boards(7.1, 16.7, 1.05, sage_light, tone(cream, sage_light, .35), 4.5))
	# The three partitions: boarded on both sides with a round wooden top.
	for d in words("divider"):
		redo(d, "divider", func(s: Vector3) -> void:
			var long_x := s.x > s.z
			var w := maxf(s.x, s.z)
			var t := minf(s.x, s.z)
			frame = Transform3D(Basis(Vector3.UP, 0.0 if long_x else PI / 2), Vector3.ZERO)
			plain(Vector3(0, s.y * .5, 0), Vector3(w, s.y - .02, t - .05), cream, M)
			soft(Vector3(0, s.y, 0), Vector3(w + .06, .1, t + .08), worktop, S, .7)
			for side in [0.0, PI]:
				frame = Transform3D(Basis(Vector3.UP, side + (0.0 if long_x else PI / 2)), Basis(Vector3.UP, side + (0.0 if long_x else PI / 2)) * Vector3(0, 0, t * .5 - .025))
				boards(-w * .5, w * .5, 1.02, sage_light if side > 1.0 else rose_light))
	sweep([[114.05, .02, 237.85, 121.75, .3, 243.15, "7a4a22"], [114.05, .02, 246.55, 121.75, .3, 246.8, "7a4a22"]])

func _signs() -> void:
	var tints := {"SALA": sage, "DORMITORIO": rose, "COMEDOR": clay, "OFICINA": tone(cobalt, cream, .15), "ILUMINACIÓN": hexm(Palette.WOOD, Palette.SUN, .25), "LIVING ROOM": sage, "BEDROOM": rose, "DINING": clay, "OFFICE": tone(cobalt, cream, .15), "LIGHTING": hexm(Palette.WOOD, Palette.SUN, .25)}
	var done := {}
	var boards_at := []
	for label: Label3D in room.find_children("*", "Label3D", true, false):
		var at := town_at(label)
		var key := "%s %d" % [label.text, roundi(at.z)]
		if done.has(key) or at.y < 3 or at.y > 3.9:
			continue
		done[key] = true
		var x := (121.3 if at.x < 121.5 else 121.6) if at.x < 126 else 130.7
		var old := sweep([[x - .1, 3.25, at.z - 1.6, x + .1, 4.6, at.z + 1.6]])
		boards_at.append([AABB(Vector3(x, 3.3, old.position.z), Vector3(0, .5, old.size.z)), tints.get(label.text, sage)])
	piece("Signs", func() -> void:
		for b in boards_at:
			sign_board(b[0], b[1]))

# ------------------------------------------------------------------------------- living room

func _seat(s: Vector3, seats: int, tint: String, light: String) -> void:
	# Front -z. Round arms, a low back, one cushion a seat.
	var arm := .24
	var inner := s.x - arm * 2
	plain(Vector3(0, .27, .02), Vector3(s.x - .16, .24, s.z - .2), tone(tint, iron, .08), M)
	for side in [-1.0, 1.0]:
		puff(Vector3(side * (s.x - arm) * .5, .42, .0), Vector3(arm, .52, s.z - .06), tint, M, .95)
		for z in [-1.0, 1.0]:
			disc(Vector3(side * (s.x * .5 - .14), .07, z * (s.z * .5 - .14)), Vector3(.08, .15, .08), wood, 4, 1.3)
	puff(Vector3(0, .68, s.z * .5 - .15), Vector3(s.x - .16, s.y - .4, .3), tint, M, .9)
	var w := inner / seats
	for k in seats:
		var x := -inner * .5 + w * (k + .5)
		soft(Vector3(x, .48, -.06), Vector3(w - .015, .22, s.z - .3), light, M, .85)
		soft(Vector3(x, .8, s.z * .5 - .3), Vector3(w - .03, .4, .16), light, M, .9)

func _round_table(s: Vector3, top: String) -> void:
	var r := minf(s.x, s.z) * .5
	turn(Vector3.ZERO, [Vector2(0, s.y - .05), Vector2(r * .94, s.y - .05), Vector2(r, s.y - .025), Vector2(r * .95, s.y), Vector2(0, s.y)], top, 12)
	for k in 3:
		var a := k * TAU / 3 + .4
		pipe([Vector3(cos(a) * r * .5, s.y - .04, sin(a) * r * .5), Vector3(cos(a) * r * .8, 0, sin(a) * r * .8)], .03, wood, 4)

func _living() -> void:
	for sofa in words("sofa"):
		redo(sofa, "sofa", func(s): _seat(s, 3, sea, sea_light))
	for chair in words("armchair"):
		var main := town_at(chair).x < 121.5
		redo(chair, "armchair" if main else "armchair b", func(s): _seat(s, 1, clay if main else butter, tone(clay if main else butter, cream, .45)))
	for t in words("side table"):
		redo(t, "side table", func(s): _round_table(s, worktop))
	for t in words("coffee table"):
		redo(t, "coffee table", func(s: Vector3) -> void:
			soft(Vector3(0, s.y - .045, 0), Vector3(s.x + .1, .09, s.z), worktop, S, .8)
			soft(Vector3(0, .17, 0), Vector3(s.x - .16, .04, s.z - .3), oak, S, .6)
			for x in [-1.0, 1.0]:
				for z in [-1.0, 1.0]:
					kit.taper_leg(x * (s.x * .5 - .1), z * (s.z * .5 - .15), s.y - .06, .1, wood, S))
	for c in words("cushion"):
		redo(c, "cushion %s" % (town_at(c).z > 232.6), func(s): soft(Vector3(0, s.y * .5, 0), Vector3(maxf(s.x, .15), s.y, maxf(s.z, .15)), butter if town_at(c).z > 232.6 else rose, M, .98))
	for o in words("ottoman"):
		var warm := town_at(o).x > 126
		redo(o, "ottoman %s" % warm, func(s: Vector3) -> void:
			var r := s.x * .5
			turn(Vector3.ZERO, [Vector2(r * .8, .06), Vector2(r * .97, .1), Vector2(r, .2), Vector2(r * .97, .27), Vector2(r * .99, .33), Vector2(r * .9, s.y - .02), Vector2(r * .6, s.y), Vector2(0, s.y)], rose if warm else sage, 16)
			disc(Vector3(0, .04, 0), Vector3(r * 1.5, .08, r * 1.5), wood, 12))
	for t in words("tv stand"):
		redo(t, "tv stand", func(s: Vector3) -> void:
			soft(Vector3(0, s.y * .58, 0), Vector3(s.x, s.y * .72, s.z), worktop, S, .35)
			for k in 3:
				var x := (k - 1) * (s.x - .1) / 3
				raised(x, s.y * .58, s.z * .5 - .005, (s.x - .1) / 3 - .04, s.y * .52, .03, tone(worktop, cream, .45) if k != 1 else iron)
				if k != 1: knob(x - (k - 1) * .22, s.y * .6, s.z * .5 + .024)
			for x in [-1.0, 1.0]:
				for z in [-1.0, 1.0]:
					disc(Vector3(x * (s.x * .5 - .2), s.y * .12, z * (s.z * .5 - .12)), Vector3(.06, s.y * .24, .06), wood, 6, 1.3))
	for t in words("television"):
		redo(t, "television", func(s: Vector3) -> void:
			# Screen towards -z.
			soft(Vector3(0, s.y * .54, 0), Vector3(s.x, s.y * .78, .09), iron, S, .5)
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3(0, s.y * .54, -.048))
			var a := s.x * .5 - .06
			var b := s.y * .39 - .06
			_rect(-a, a, -b, b, .001, hexm(Palette.SKY, Palette.accent("sky", 0), .5))
			_dot(Vector3(a * .5, b * .4, .004), .14, butter)
			_hill(-a, a, -b, b * .1, .007, .4, sea_light)
			_hill(-a, a, -b, -b * .3, .01, 2.2, sage)
			frame = Transform3D.IDENTITY
			soft(Vector3(0, .03, 0), Vector3(s.x * .42, .05, s.z), iron, S, .7)
			plain(Vector3(0, s.y * .1, .02), Vector3(.2, s.y * .2, .05), iron))
	for l in words("floor lamp"):
		var at := town_at(l)
		var kind := 1 if at.x < 126 else (0 if at.z < 247 else (3 if at.z < 250 else 2))
		redo(l, "floor lamp %d" % kind, func(s): floor_lamp(s, kind, [sea, cream, clay, rose][kind]))
	for p in words("plant"):
		redo(p, "plant", func(s): leafy(Vector3.ZERO, s.y, white, 13))
	var kinds := ["hills", "sea", "shapes", "leaf"]
	for p in words("painting"):
		var kind: String = kinds.pop_front()
		redo(p, "painting " + kind, func(s: Vector3) -> void:
			frame = Transform3D(Basis.IDENTITY, Vector3(0, s.y * .5, -s.z * .5))
			art_print(kind, s.x, s.y))
	for b in words("bookshelf"):
		redo(b, "bookshelf", func(s: Vector3) -> void:
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, s.z * .5))
			_bookcase(s.x, s.y, s.z, 4, 3))
	_rugs()
	piece("Television wall", func() -> void:
		wall(Vector3(lo.x, F, 232.7), W)
		_rect(-2.3, 2.3, 0, 2.95, .03, tone(wood, iron, .25))
		for k in 15:
			raised(-2.17 + k * .31, 1.42, .03, .2, 2.8, .07, tone(worktop, wood, .25 * (k % 2)), .03)
		rail(-2.42, 2.42, 3.0, .12, .0, .24, worktop, true)
		for x in [-2.36, 2.36]:
			raised(x, 1.47, .02, .12, 2.94, .14, worktop)
		# A shelf over the television with a few quiet things.
		soft(Vector3(0, 2.45, .2), Vector3(2.7, .06, .28), cream, S, .6)
		turn(Vector3(-1.05, 2.48, .2), [Vector2(.07, 0), Vector2(.13, .1), Vector2(.05, .27), Vector2(.07, .32)], sea, 9)
		turn(Vector3(.95, 2.48, .2), [Vector2(.06, 0), Vector2(.18, .13), Vector2(.15, .13), Vector2(0, .04)], clay, 10)
		books(-.55, .35, 2.48, .2, .24, .18, 4))

func _rugs() -> void:
	var looks := [[sage, cream], [sea, cream], [clay, cream], [cobalt, cream], [rose, cream]]
	for r in words("rug"):
		var at := town_at(r)
		var pick := 0
		if at.z > 238 and at.z < 246 and at.x < 125: pick = 4
		elif at.x < 121.5 and at.z < 238: pick = 0
		elif at.x < 125 and at.z < 238: pick = 1
		elif at.z > 238 and at.x > 126 and at.z < 245: pick = 3
		else: pick = 2
		redo(r, "rug %d" % pick, func(s): rug(s.x, s.z, tone(looks[pick][0], cream, .2), tone(looks[pick][1], looks[pick][0], .12), false, .05))

## A bookcase on the wall frame: round-edged sides and top, a cupboard foot, `rows` shelves of books.
func _bookcase(w: float, h: float, d: float, rows: int, salt: int, tint := "") -> void:
	var body := worktop if tint == "" else tint
	plain(Vector3(0, h * .5, .02), Vector3(w - .06, h - .06, .03), tone(body, iron, .22))
	for x in [-1.0, 1.0]:
		soft(Vector3(x * (w * .5 - .03), h * .5, d * .5), Vector3(.06, h - .03, d - .02), body, S, .5)
	soft(Vector3(0, h - .03, d * .5), Vector3(w, .07, d), body, S, .6)
	plain(Vector3(0, .1, d * .5), Vector3(w - .1, .2, d - .06), body)
	var step := (h - .26) / rows
	for k in rows:
		var y := .2 + step * k
		plain(Vector3(0, y, d * .5), Vector3(w - .1, .035, d - .05), body)
		var cut := .3 + .4 * fmod(k * .618 + salt * .3, 1.0)
		var a := -w * .5 + .09
		var b := w * .5 - .09
		match (k + salt) % 3:
			0: books(a, lerpf(a, b, cut + .15), y + .018, d * .5, step * .78, d * .55, salt * 7 + k)
			1: books(lerpf(a, b, cut), b, y + .018, d * .5, step * .78, d * .55, salt * 7 + k)
			_: books(a, b, y + .018, d * .5, step * .78, d * .55, salt * 7 + k)

# ------------------------------------------------------------------------------- bedroom

func _bedroom() -> void:
	for b in words("bed"):
		redo(b, "bed", func(s: Vector3) -> void:
			# Head at +z. Mattress top stays at .66 above the floor: pillows and blanket lie on it.
			for k in 5:
				soft(Vector3((k - 2) * (s.x - .1) / 5, .86, s.z * .5 - .1), Vector3((s.x - .1) / 5 + .01, 1.24, .2), rose, M, .8)
			soft(Vector3(0, .27, -.06), Vector3(s.x - .04, .24, s.z - .16), worktop, S, .5)
			soft(Vector3(0, .5, -.05), Vector3(s.x - .1, .32, s.z - .24), white, M, .6)
			for x in [-1.0, 1.0]:
				disc(Vector3(x * (s.x * .5 - .2), .08, -s.z * .5 + .3), Vector3(.1, .16, .1), wood, 8, 1.2))
	for b in words("blanket"):
		redo(b, "blanket", func(s: Vector3) -> void:
			var long_x := s.x > s.z
			for k in 3:
				var o := (k - 1) * (minf(s.x, s.z)) / 3
				var size := Vector3(maxf(s.x, s.z) + .12, .13, minf(s.x, s.z) / 3 + .02)
				soft(Vector3(0, .05, o) if long_x else Vector3(o, .05, 0), size if long_x else Vector3(size.z, size.y, size.x), rose_light if k != 1 else tone(rose_light, rose, .25), M, .9))
	for n in words("nightstand"):
		redo(n, "nightstand", func(s: Vector3) -> void:
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
			_chest(s, 1, 2))
	for n in words("dresser"):
		redo(n, "dresser", func(s: Vector3) -> void:
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
			_chest(s, 2, 3))
	for n in words("wardrobe"):
		redo(n, "wardrobe", func(s: Vector3) -> void:
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
			soft(Vector3(0, s.y * .52, 0), Vector3(s.x - .06, s.y * .92, s.z - .08), cream, S, .25)
			soft(Vector3(0, s.y - .06, 0), Vector3(s.x, .12, s.z), worktop, S, .7)
			soft(Vector3(0, .1, 0), Vector3(s.x - .02, .14, s.z - .02), worktop, S, .5)
			for side in [-1.0, 1.0]:
				var w := (s.x - .14) * .5
				var x: float = side * w * .5
				raised(x, s.y * .52, s.z * .5 - .045, w - .03, s.y * .8, .035, rose_light)
				raised(x, s.y * .68, s.z * .5 - .011, w - .2, s.y * .4, .018, cream)
				raised(x, s.y * .28, s.z * .5 - .011, w - .2, s.y * .24, .018, cream)
				knob(side * .07, s.y * .5, s.z * .5 - .01, .06))
	for n in words("mirror"):
		redo(n, "mirror", func(s: Vector3) -> void:
			frame = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -.1), Vector3(0, 0, .04))
			var a := s.x * .5
			_arch(Vector3(0, .1, .0), a - .02, s.y - .1 - a, a - .06, worktop)
			_arch(Vector3(0, .17, .02), a - .1, s.y - .17 - a, a - .14, hexm(Palette.SKY, Palette.accent("sky", 0), .35))
			_quad([Vector3(-a * .5, .5, .03), Vector3(-a * .2, .5, .03), Vector3(a * .35, 1.5, .03), Vector3(a * .05, 1.5, .03)], Vector3(0, 0, 1), white)
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
			for x in [-1.0, 1.0]:
				pipe([Vector3(x * a * .8, 0, .2), Vector3(x * a * .8, s.y * .62, -.05)], .03, wood, 6)
				pipe([Vector3(x * a * .8, 0, -.24), Vector3(x * a * .8, s.y * .62, -.05)], .03, wood, 6))
	piece("Bedroom drapes", func() -> void:
		wall(Vector3(lo.x, F, 242.5), W)
		# A half-round canopy rail with cloth on both sides of the bed head.
		pipe([Vector3(-1.45, 3.2, .06), Vector3(-1.3, 3.2, .42), Vector3(1.3, 3.2, .42), Vector3(1.45, 3.2, .06)], .025, brass, 6)
		for side in [-1.0, 1.0]:
			cloth(side * 1.22 - .24, side * 1.22 + .24, .12, 3.18, .4, white, 4, 1.25)
		for k in 6:
			var a := -1.1 + k * .44
			_quad([Vector3(a - .22, 3.18, .4), Vector3(a + .22, 3.18, .4), Vector3(a + .16, 2.94, .42), Vector3(a, 2.86, .43), Vector3(a - .16, 2.94, .42)], Vector3(0, 0, 1), rose_light if k % 2 == 0 else white, M))

## Drawers on the wall frame's side +z, `cols` x `rows`.
func _chest(s: Vector3, cols: int, rows: int) -> void:
	soft(Vector3(0, s.y * .52, 0), Vector3(s.x - .05, s.y * .82, s.z - .08), worktop, S, .3)
	soft(Vector3(0, s.y - .035, 0), Vector3(s.x, .07, s.z), worktop, S, .7)
	var w := (s.x - .13) / cols
	var h := s.y * .74 / rows
	for i in cols:
		for j in rows:
			var c := Vector3(-(s.x - .13) * .5 + w * (i + .5), s.y * .14 + h * (j + .5) + .02, s.z * .5 - .04)
			raised(c.x, c.y, c.z - .005, w - .03, h - .035, .035, cream)
			knob(c.x, c.y, c.z + .03)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			disc(Vector3(x * (s.x * .5 - .1), s.y * .06, z * (s.z * .5 - .12)), Vector3(.06, s.y * .13, .06), wood, 6, 1.3)

# ------------------------------------------------------------------------------- dining, office

func _dining() -> void:
	for t in words("dining table"):
		redo(t, "dining table", func(s: Vector3) -> void:
			soft(Vector3(0, s.y - .045, 0), Vector3(s.x, .09, s.z), worktop, S, .7)
			plain(Vector3(0, s.y - .13, 0), Vector3(s.x - .3, .1, s.z - .3), wood)
			for x in [-1.0, 1.0]:
				for z in [-1.0, 1.0]:
					kit.taper_leg(x * (s.x * .5 - .17), z * (s.z * .5 - .17), s.y - .09, .13, wood, S))
	for b in words("sideboard"):
		redo(b, "sideboard", func(s: Vector3) -> void:
			soft(Vector3(0, s.y * .54, 0), Vector3(s.x - .04, s.y * .76, s.z - .06), worktop, S, .3)
			soft(Vector3(0, s.y - .035, 0), Vector3(s.x, .07, s.z), worktop, S, .7)
			var w := (s.x - .12) / 4
			for k in 4:
				var x := -(s.x - .12) * .5 + w * (k + .5)
				front(x, s.y * .54, s.z * .5 - .035, w - .03, s.y * .62, tone(sea_light, cream, .35), cream, 1.0 if k % 2 == 0 else -1.0)
			for x in [-1.0, 1.0]:
				for z in [-1.0, 1.0]:
					disc(Vector3(x * (s.x * .5 - .15), s.y * .08, z * (s.z * .5 - .12)), Vector3(.06, s.y * .17, .06), wood, 6, 1.3))

func _office() -> void:
	for c in words("chair"):
		recolour(c, {"3d93d6": tone(cobalt, cream, .3), "a9d8f5": tone(sky, cream, .55)})
	for d in words("desk"):
		redo(d, "desk", func(s: Vector3) -> void:
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
			soft(Vector3(0, s.y - .035, 0), Vector3(s.x, .07, s.z), worktop, S, .7)
			plain(Vector3(0, s.y * .5, -s.z * .5 + .1), Vector3(s.x - .12, s.y - .2, .05), tone(sky, cream, .35))
			frame = Transform3D.IDENTITY
			for k in 3:
				raised((k - 1) * (s.x - .2) / 3, s.y * .5, s.z * .5 - .076, (s.x - .2) / 3 - .06, s.y - .36, .025, tone(sky, cream, .6))
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
			for side in [-1.0, 1.0]:
				plain(Vector3(side * (s.x * .5 - .24), s.y * .5, .03), Vector3(.4, s.y - .2, s.z - .2), cream)
				for k in 3:
					raised(side * (s.x * .5 - .24), s.y * .24 + k * .21, s.z * .5 - .065, .34, .18, .03, tone(sky, cream, .5))
					knob(side * (s.x * .5 - .24), s.y * .24 + k * .21, s.z * .5 - .036))
	for m in words("monitor") + words("computer"):
		var back: bool = str(m.get_meta("word_key")) == "computer"
		redo(m, "monitor %s" % back, func(s: Vector3) -> void:
			frame = Transform3D(Basis(Vector3.UP, PI if back else 0.0), Vector3.ZERO)
			soft(Vector3(0, .02, 0), Vector3(s.x * .42, .035, minf(s.z, .22)), white, S, .7)
			plain(Vector3(0, s.y * .17, -.02), Vector3(.07, s.y * .3, .04), white)
			soft(Vector3(0, s.y * .62, 0), Vector3(s.x, s.y * .74, .07), white, S, .6)
			for f in [0.0, PI]:
				if f > 1.0: continue
				frame = frame * Transform3D(Basis.IDENTITY, Vector3(0, s.y * .62, .037))
				_rect(-s.x * .5 + .045, s.x * .5 - .045, -s.y * .31, s.y * .31, .001, sea)
				_rect(-s.x * .5 + .1, s.x * .06, s.y * .06, s.y * .22, .004, cream)
				_rect(-s.x * .5 + .1, s.x * .26, -s.y * .06, 0, .004, sea_light)
				_rect(-s.x * .5 + .1, s.x * .16, -s.y * .2, -s.y * .14, .004, sea_light))

# ------------------------------------------------------------------------------- library wall

## The end of the aisle, x 121.7..130.3: a window seat under a round-topped window between two tall
## bookcases, all in one sage frame.
func _library() -> void:
	piece("Library wall", func() -> void:
		wall(Vector3(126.0, F, hi.z), SOUTH)
		_rect(-4.2, 4.2, 0, 4.0, .03, sage)
		rail(-4.38, 4.38, 4.02, .2, 0, .72, sage, true)
		rail(-4.28, 4.28, 3.87, .1, 0, .64, tone(sage, cream, .3), true)
		for side in [-1.0, 1.0]:
			var c := frame
			frame = c * Transform3D(Basis.IDENTITY, Vector3(side * 2.95, 0, .03))
			_bookcase(2.35, 3.8, .55, 5, 2 if side < 0 else 5, sage)
			for k in 2:
				front((k - .5) * 1.1, .42, .55, 1.04, .66, sage, tone(sage, cream, .22), 1.0 if k == 0 else -1.0)
			# Wide shelf over the cupboards.
			soft(Vector3(0, .8, .32), Vector3(2.35, .07, .66), worktop, S, .7)
			frame = c
		# Window: wooden arch, sky, far hills, cross bars.
		_arch(Vector3(0, 1.15, .045), 1.42, 1.25, 1.2, white)
		_arch(Vector3(0, 1.27, .06), 1.28, 1.13, 1.07, hexm(Palette.SKY, Palette.accent("sky", 0), .55))
		_dot(Vector3(.55, 2.75, .066), .22, butter)
		for cloud in [[-.6, 2.62, .16], [-.38, 2.68, .2], [-.15, 2.62, .15]]:
			_dot(Vector3(cloud[0], cloud[1], .067), cloud[2], white, 12)
		_hill(-1.27, 1.27, 1.27, 2.0, .072, .5, sea_light)
		_hill(-1.27, 1.27, 1.27, 1.72, .078, 2.4, sage)
		plain(Vector3(0, 2.36, .1), Vector3(.06, 2.2, .05), white)
		plain(Vector3(0, 2.4, .1), Vector3(2.6, .06, .05), white)
		soft(Vector3(0, 1.13, .16), Vector3(3.1, .08, .3), worktop, S, .7)
		# Curtains tied at the sides, on a brass rail.
		pipe([Vector3(-1.72, 3.66, .2), Vector3(1.72, 3.66, .2)], .028, brass, 6)
		for side in [-1.0, 1.0]:
			cloth(side * 1.5 - .22, side * 1.5 + .22, 1.2, 3.64, .2, rose_light, 4, 1.15)
		# Window seat: drawers below, three cushions.
		soft(Vector3(0, .24, .5), Vector3(3.5, .46, .9), sage, S, .25)
		for k in 3:
			raised((k - 1) * 1.14, .25, .95, 1.06, .34, .04, tone(sage, cream, .22))
			knob((k - 1) * 1.14, .27, .99)
		soft(Vector3(0, .54, .5), Vector3(3.46, .16, .92), cream, M, .9)
		for p in [[-1.35, clay, .2], [-.95, butter, -.12], [1.3, sea, -.2]]:
			soft(Vector3(p[0], .82, .28), Vector3(.46, .44, .17), p[1], M, .95, Vector3(-.25, 0, p[2]))
		books(.35, .75, .63, .5, .05, .3, 9))
	piece("Library rug", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(126.0, F + .026, 250.6))
		rug(4.6, 2.5, tone(clay, cream, .2), cream, true))
	piece("Library table", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(126.0, F + .04, 250.5))
		_round_table(Vector3(1.0, .5, 1.0), worktop)
		turn(Vector3(.14, .5, .1), [Vector2(.07, 0), Vector2(.2, .14), Vector2(.17, .14), Vector2(0, .04)], sea_light, 10)
		plain(Vector3(-.22, .52, -.08), Vector3(.3, .04, .22), cobalt)
		plain(Vector3(-.2, .555, -.07), Vector3(.26, .035, .2), butter))
	block(Vector3(121.7, F, 252.7), Vector3(130.3, 2.4, hi.z))
	block(Vector3(124.2, F, 252.4), Vector3(127.8, 1.0, 252.75))
	block(Vector3(125.55, F, 250.05), Vector3(126.45, .5, 250.95))

# ------------------------------------------------------------------------------- lamps

func _lights() -> void:
	var looks := [[0, cream, sea], [1, clay, white], [3, sage, wood], [2, brass, white], [1, rose, cobalt]]
	var k := 0
	for l in words("lamp"):
		var look: Array = looks[k % 5]
		k += 1
		redo(l, "lamp %d %s" % [look[0], look[1]], func(s): table_lamp(s, look[0], look[1], look[2]))
	k = 0
	for l in words("ceiling light"):
		var at := town_at(l)
		var kind := 0
		if at.z > 246 and at.x > 130:
			kind = [1, 2, 0, 3][k % 4]
			k += 1
		redo(l, "ceiling light %d %s" % [kind, at.x < 126], func(s): hung_lamp(s, kind, [clay if at.x < 126 else sea, cream, brass, rose][kind]))
	for d in words("display"):
		var rear := town_at(d).z > 250
		redo(d, "display %s" % rear, func(s: Vector3) -> void:
			frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
			plain(Vector3(0, .05, 0), Vector3(s.x - .12, .1, s.z - .12), tone(sea, iron, .2))
			plain(Vector3(0, s.y * .52, 0), Vector3(s.x - .02, s.y * .84, s.z - .08), sea)
			soft(Vector3(0, s.y - .035, 0), Vector3(s.x + .08, .07, s.z + .06), worktop, S, .7)
			var n := roundi(s.x / .78)
			for side in ([0.0] if rear else [0.0, PI]):
				frame = Transform3D(Basis(Vector3.UP, PI + side), Vector3.ZERO)
				for i in n:
					var w := s.x / n
					var x := -s.x * .5 + w * (i + .5)
					front(x, s.y * .5, s.z * .5 - .045, w - .05, s.y * .7, sea, sea_light, 1.0 if i % 2 == 0 else -1.0))

# ------------------------------------------------------------------------------- the front door

func _front() -> void:
	# Two topiary planters by the door and the flowers in the window boxes.
	for p in words("planter"):
		redo(p, "planter", func(s: Vector3) -> void:
			var a := s.x * .5
			turn(Vector3.ZERO, [Vector2(0, 0), Vector2(a * .62, 0), Vector2(a * .8, .08), Vector2(a * .92, .52), Vector2(a, .58), Vector2(a, .64), Vector2(a * .86, .64), Vector2(0, .58)], cream, 14)
			disc(Vector3(0, .84, 0), Vector3(.08, .5, .08), wood, 6)
			ball(Vector3(0, s.y - .42, 0), Vector3(.86, .84, .86), hexm(Palette.LEAF_DARK, Palette.INK_SOFT, .2), 12)
			ball(Vector3(.1, s.y - .2, .08), Vector3(.5, .42, .5), hexm(Palette.LEAF_DARK, Palette.LEAF, .3), 9)
			for k in 6:
				ball(Vector3(cos(k * 1.05) * .4, .68, sin(k * 1.05) * .4), Vector3(.17, .13, .17), [rose, white, butter][k % 3], 6))
