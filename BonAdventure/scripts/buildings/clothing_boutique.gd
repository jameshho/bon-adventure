extends "res://scripts/buildings/shop_fitout.gd"
## The clothes shop as a boutique (23 Dec 2026, docs/evidence/shops-20261223): velvet-curtained fitting
## rooms under a scalloped canopy at the end of the aisle, a rose panelled wall, a pale oak floor with a
## runner, long tables on turned legs and globe lamps. Every garment, shoe and hat is untouched ("Clothes
## you can recognise" was declined). Room: x -144.3..-129.49, z 158.5..169.5, floor .10, ceiling 5.23.
const F := .1
const N := Vector2(0, 1)
const SOUTH := Vector2(0, -1)
const W := Vector2(1, 0)
const E := Vector2(-1, 0)
const TABLES := [[-143.0, -130.6, 160.7, 161.9], [-141.5, -130.6, 166.1, 167.3]]
const SHELVES := [[-138.72, -135.27, 158.72, 1.0], [-138.72, -135.27, 168.77, -1.0], [-132.12, -130.07, 168.77, -1.0]]
const PODIUMS := [[-140.35, 159.18], [-133.65, 159.18], [-140.35, 168.82], [-133.65, 168.82]]
var velvet := hexm(Palette.accent("rose", 2), Palette.WALL_CREAM, .18)
var blush := hexm(Palette.PIG, Palette.WALL_CREAM, .3)

func build(the_town: Node3D, game) -> void:
	open(the_town, game, "Buildings/ClothingStore", "Buildings/ClothingStore/Interior", "Boutique", Vector3(-144.3, F, 158.5), Vector3(-129.49, 5.23, 169.5))
	var zones := [
		[-144.6, .085, 158.6, -129.5, .13, 169.4, "f3d98a,c9b79c,e0614f"],             # floor, joints, mat
		[-144.6, .09, 158.6, -129.5, 1.95, 158.79, "b97e4a,b97f4a,fdf4e3"],           # side wainscots
		[-144.6, .09, 169.21, -129.5, 1.95, 169.4, "b97e4a,b97f4a,fdf4e3"],
		[-129.6, .09, 158.7, -129.5, .32, 169.3, "b97e4a,b97f4a,9c6b33"],
		[-144.7, 5.2, 158.1, -129.3, 5.236, 169.9, "f2e6cf"],                          # ceiling
		[-142.0, 4.6, 162.7, -132.2, 4.85, 165.3, "b97e4a,fdf4e3"],                   # lamp trays
		[-144.45, 1.05, 158.7, -144.1, 4.55, 169.3, "f9c6cf,c5a16d,a9d8f5,e0614f"],  # rear wall, its flat windows
		[-144.4, .6, 162.2, -144.2, 2.4, 165.8, "dff3f4"],                             # cabin mirrors
		[-143.0, 2.5, 161.9, -142.8, 3.1, 166.1, ""],                                  # fitting-room sign
		[-142.3, 3.0, 166.4, -142.2, 5.23, 168.4, ""],                                 # hanging signs
		[-138.1, 3.55, 161.2, -135.5, 5.23, 161.4, ""], [-137.3, 3.55, 166.6, -134.7, 5.23, 166.8, ""], [-140.7, 3.55, 163.9, -138.1, 5.23, 164.1, ""],
		[-138.1, 2.55, 158.6, -135.9, 3.2, 158.9, "e0614f"], [-138.1, 2.55, 169.1, -135.9, 3.2, 169.4, "e0614f"], [-132.2, 2.55, 169.1, -130.0, 3.2, 169.4, "e0614f"],
		[-140.3, .09, 163.5, -138.5, 1.16, 164.5, "b97f4a,f2e6cf"],                   # centre case
		[-142.7, 1.18, 166.2, -141.8, 1.26, 168.6, "f2e6cf"], [-141.95, .3, 166.4, -141.8, 1.1, 168.4, "e0614f"],
		[-144.35, .98, 166.2, -143.7, 1.05, 168.9, "f2e6cf"],
		[-130.4, .1, 159.4, -129.8, .62, 160.0, "b97e4a"], [-130.4, .1, 168.0, -129.8, .62, 168.6, "b97e4a"],
		[-130.6, .1, 160.4, -129.6, .32, 161.4, "f2e6cf"], [-130.6, .1, 166.6, -129.6, .32, 167.6, "f2e6cf"],
	]
	for t in TABLES:
		zones.append([t[0] - .05, .09, t[2] - .05, t[1] + .05, 1.02, t[3] + .05, "d9a560,b97f4a"])
	for s in SHELVES:
		zones.append([s[0] - .02, .09, s[2] - .06, s[1] + .02, 2.45, s[2] + .56, "f2e6cf,d9a560,b97f4a"])
	for p in PODIUMS:
		zones.append([p[0] - 1.0, .1, p[1] - .5, p[0] + 1.0, .95, p[1] + .5, "f2e6cf,e0614f"])
	sweep(zones)
	_shell()
	_fitting_rooms()
	_tables()
	_counter()
	_signs()
	shut()

func _shell() -> void:
	ground("Boutique floor", func() -> void:
		planks(-144.5, hi.x, lo.z, hi.z, F + .015, hexm(Palette.WOOD, Palette.CREAM, .62), .7, 4.2, false)
		# A runner from the door to the display case, a round rug before the fitting rooms.
		frame = Transform3D(Basis.IDENTITY, Vector3(-134.4, F + .02, 164))
		rug(8.0, 2.5, rose, cream)
		frame = Transform3D(Basis.IDENTITY, Vector3(-141.65, F + .02, 164))
		rug(2.3, 3.5, rose, cream, true))
	ceiling(cream)
	piece("Boutique walls", func() -> void:
		var paint := ""
		for side in [[N, lo.z + .02, lo.x], [SOUTH, hi.z - .02, hi.x]]:
			wall(Vector3(side[2], F, side[1]), side[0])
			boards(0, hi.x - lo.x, 1.62, blush, paint)
		wall(Vector3(hi.x, F, hi.z), E)
		boards(0, 3.7, 1.62, blush, paint)
		boards(7.3, 11.0, 1.62, blush, paint)
		# Rear wall: rose, with cream mouldings.
		wall(Vector3(lo.x, F, hi.z), W)
		boards(0, 11, 1.62, blush, blush, 5.12, .6)
		rail(0, 11, 5.03, .2, 0, .16, white)
		for x in [2.25, 8.75]:
			for e in [[0, 1.05, 2.3, .06], [0, -1.05, 2.3, .06], [1.12, 0, .06, 2.04], [-1.12, 0, .06, 2.04]]:
				raised(x + e[0], 3.2 + e[1], .006, e[2], e[3], .035, white, .02)
		for side in [[N, lo.z], [SOUTH, hi.z]]:
			wall(Vector3(lo.x if side[0] == N else hi.x, F, side[1]), side[0])
			rail(0, hi.x - lo.x, 5.06, .15, 0, .22, white)
		wall(Vector3(hi.x, F, lo.z), E)
		rail(0, 11, 5.06, .15, 0, .16, white)
		# White frames and a scalloped blind on the four side windows.
		for side in [[N, lo.z], [SOUTH, hi.z]]:
			for x in [-140.345, -133.655]:
				wall(Vector3(x, 0, side[1]), side[0])
				for e in [[-1.13, 2.87, .14, 1.8], [1.13, 2.87, .14, 1.8], [0, 3.74, 2.4, .14]]:
					raised(e[0], e[1], 0, e[2], e[3], .07, white, .03)
				rail(-1.25, 1.25, 2.05, .08, 0, .2, white, true)
				_scallops(-1.05, 1.05, 3.66, .42, .1, 6, rose, white))
	piece("Globe lamps", func() -> void:
		for x in [-137.0, -141.32]:
			frame = Transform3D(Basis.IDENTITY, Vector3(x, 4.69, 164))
			_globes())
	for l in words("ceiling light") + town.get_node("Buildings/ClothingStore/InteriorDetails").get_children().filter(func(n): return str(n.get_meta("word_key", "")) == "ceiling light"):
		var place: Transform3D = l.transform   # it is the word itself: its place and click body stay
		redo(l, "globes", func(s: Vector3) -> void:
			frame = Transform3D(Basis(Vector3.UP, 0.0 if s.z > s.x else PI / 2), Vector3(0, .01, 0))
			_globes())
		l.transform = place

## Three globes on a brass bar along z.
func _globes() -> void:
	plain(Vector3(0, .32, 0), Vector3(.045, .045, 2.2), brass)
	for z in [-.95, 0.0, .95]:
		disc(Vector3(0, .24, z), Vector3(.12, .13, .12), brass, 7, .7)
		ball(Vector3(0, .02, z), Vector3(.4, .4, .4), glow, 10)
	for z in [-.6, .6]:
		disc(Vector3(0, .43, z), Vector3(.025, .2, .025), brass, 4)

## A blind with a wavy lower edge in two tones on the wall frame.
func _scallops(x0: float, x1: float, y1: float, deep: float, z: float, count: int, a: String, b: String) -> void:
	var w := (x1 - x0) / count
	for k in count:
		var x := x0 + w * (k + .5)
		var h := w * .5
		var points := [Vector3(x - h, y1, z), Vector3(x + h, y1, z), Vector3(x + h, y1 - deep + h * .7, z)]
		for i in range(1, 6):
			var t := i * PI / 6
			points.append(Vector3(x + cos(t) * h, y1 - deep + h * .7 - sin(t) * h * .7, z))
		points.append(Vector3(x - h, y1 - deep + h * .7, z))
		_quad(points, Vector3(0, 0, 1), a if k % 2 == 0 else b, M)

# ------------------------------------------------------------------------------- fitting rooms

func _fitting_rooms() -> void:
	for n in room.get_children():
		var at := town_at(n) if n is Node3D else Vector3.ZERO
		if n is Node3D and str(n.get_meta("word_key", "")) == "" and not views(n).is_empty() and not str(n.name).begins_with("Fitting cabin"):
			var box := shape_of(n)
			if absf(box.size.y - 2.59) < .05 and at.x < -143:
				strip(n)
	for k in 3:
		var cabin := room.get_node("Fitting cabin %d" % (k + 1))
		var tint: String = [velvet, rose, velvet][k]
		redo(cabin.get_node("Cabin curtain"), "curtain %s" % tint, func(s: Vector3) -> void:
			var w := maxf(s.x, s.z)
			for face in [0.0, PI]:
				frame = Transform3D(Basis(Vector3.UP, face + (0.0 if s.x > s.z else PI / 2)), Vector3.ZERO)
				cloth(-w * .5, w * .5, 0, s.y, .012, tint, 4))
		redo(cabin.get_node("Cabin pouf"), "pouf", func(s: Vector3) -> void:
			var r := s.x * .5
			turn(Vector3.ZERO, [Vector2(r * .8, .05), Vector2(r, .12), Vector2(r * .98, s.y * .7), Vector2(r * .8, s.y - .02), Vector2(r * .5, s.y), Vector2(0, s.y)], rose, 12)
			disc(Vector3(0, .03, 0), Vector3(r * 1.5, .06, r * 1.5), brass, 10))
	piece("Fitting rooms", func() -> void:
		wall(Vector3(lo.x, F, 164), W)   # x runs towards -Z; the cabins' fronts are 1.35..1.4 out
		for x in [-1.95, -.65, .65, 1.95]:
			var thick := .1
			for side in [-1.0, 1.0]:
				var c := frame
				frame = c * Transform3D(Basis(Vector3.UP, side * PI / 2), Vector3(x + side * thick * .5, 0, .68))
				_rect(-.68, .68, 0, 2.62, 0, cream)
				raised(0, 1.75, 0, 1.0, 1.4, .02, tone(cream, rose, .12))
				raised(0, .55, 0, 1.0, .8, .02, tone(cream, rose, .12))
				frame = c
			# A turned post with a brass ball at the front.
			soft(Vector3(x, 1.34, 1.38), Vector3(.17, 2.68, .14), white, S, .7)
			soft(Vector3(x, .12, 1.38), Vector3(.23, .24, .2), white, S, .5)
		for k in 3:
			var x := (k - 1) * 1.3
			# Arched mirror with a wooden rim, two little lights.
			_arch(Vector3(x, .45, .03), .47, 1.35, .47, brass)
			_arch(Vector3(x, .5, .04), .41, 1.3, .42, hexm(Palette.SKY, Palette.WHITEWASH, .3))
			_quad([Vector3(x - .22, .75, .047), Vector3(x - .1, .75, .047), Vector3(x + .2, 1.75, .047), Vector3(x + .08, 1.75, .047)], Vector3(0, 0, 1), white)
		# Curtain rail, canopy: a cream cornice with the sign, striped scallops under it.
		pipe([Vector3(-1.95, 2.42, 1.35), Vector3(1.95, 2.42, 1.35)], .022, brass, 6)
		rail(-2.2, 2.2, 3.12, .14, 0, 1.62, white, true)
		rail(-2.08, 2.08, 2.84, .46, 0, 1.44, velvet, true)
		_scallops(-2.08, 2.08, 2.63, .3, 1.445, 12, rose, white)
		for x in [-2.0, 2.0]:
			ball(Vector3(x, 3.27, 1.4), Vector3(.17, .17, .17), brass, 8))
	# The sign's letters stand on the canopy's front.
	var label: Label3D = room.get_node("FITTING ROOMS sign")
	label.global_position = town.global_transform * Vector3(lo.x + 1.46, F + 2.85, 164)

# ------------------------------------------------------------------------------- tables, shelves

func _tables() -> void:
	piece("Long tables", func() -> void:
		for t in TABLES:
			var length: float = t[1] - t[0]
			var mid := Vector3((t[0] + t[1]) * .5, 0, (t[2] + t[3]) * .5)
			var half: float = (t[3] - t[2]) * .5
			for side in [0.0, PI]:
				frame = Transform3D(Basis(Vector3.UP, side), mid)
				var a := length * .5
				# Half of the top, its edge; half of the shelf below; the plinth.
				_quad([Vector3(-a, 1.01, 0), Vector3(a, 1.01, 0), Vector3(a, 1.01, half - .03), Vector3(-a, 1.01, half - .03)], Vector3.UP, worktop)
				rail(-a, a, .965, .09, half - .13, .13, worktop, true)
				_quad([Vector3(-a + .1, .48, 0), Vector3(a - .1, .48, 0), Vector3(a - .1, .48, half - .1), Vector3(-a + .1, .48, half - .1)], Vector3.UP, tone(worktop, cream, .5))
				rail(-a + .05, a - .05, .45, .06, half - .14, .08, worktop)
				rail(-a + .15, a - .15, .2, .2, half - .3, .12, white)
				for k in 7:
					var x := lerpf(-a + .12, a - .12, k / 6.0)
					turn(Vector3(x, F, half - .1), [Vector2(.035, 0), Vector2(.05, .1), Vector2(.036, .36), Vector2(.055, .42), Vector2(.036, .5), Vector2(.05, .84)], white, 6)
				_rect(-half, half, 0, 0, 0, white))
	piece("Boutique shelves", func() -> void:
		for s in SHELVES:
			var size := Vector3(s[1] - s[0], 2.33, .51)
			frame = Transform3D(Basis(Vector3.UP, PI if s[3] > 0 else 0.0), Vector3((s[0] + s[1]) * .5, F, s[2] + .255))
			unit(size, [.43, .93, 1.43, 1.93], white, blush, worktop))
	piece("Podiums", func() -> void:
		for p in PODIUMS:
			frame = Transform3D(Basis.IDENTITY, Vector3(p[0], F, p[1]))
			soft(Vector3(0, .4, 0), Vector3(1.86, .8, .9), white, S, .15)
			soft(Vector3(0, .81, 0), Vector3(1.94, .06, .96), rose, S, .7)
			var c := frame
			frame = c * Transform3D(Basis(Vector3.UP, 0.0 if p[1] < 164 else PI), Vector3.ZERO)
			for k in 3:
				raised((k - 1) * .6, .4, .45, .54, .6, .02, blush)
		for z in [160.9, 167.1]:
			frame = Transform3D(Basis.IDENTITY, Vector3(-130.1, F, z))
			soft(Vector3(0, .1, 0), Vector3(.94, .2, .94), rose, S, .5)
		for z in [159.7, 168.3]:
			turn(Vector3(-130.1, F, z), [Vector2(.17, 0), Vector2(.24, .06), Vector2(.28, .42), Vector2(.3, .5), Vector2(.25, .5), Vector2(0, .46)], white, 12)
		# Display case: cream panels and a wooden rim under the glass.
		frame = Transform3D(Basis.IDENTITY, Vector3(-139.4, F, 164))
		soft(Vector3(0, .5, 0), Vector3(1.66, .98, .86), white, S, .12)
		soft(Vector3(0, 1.02, 0), Vector3(1.8, .06, 1.0), worktop, S, .7)
		for side in 4:
			frame = Transform3D(Basis(Vector3.UP, side * PI / 2), Vector3(-139.4, F, 164))
			var wide := 1.66 if side % 2 == 0 else .86
			var out := .43 if side % 2 == 0 else .83
			for k in (2 if side % 2 == 0 else 1):
				var n := 2 if side % 2 == 0 else 1
				raised((k - (n - 1) * .5) * wide / n, .5, out, wide / n - .1, .76, .02, blush))
	for p in room.get_children():
		if p is Node3D and views(p).size() == 1 and (views(p)[0] as MeshInstance3D).mesh != null and (shape_of(p).size as Vector3).distance_to(Vector3(.6, .6, .6)) < .12 and town_at(p).y > .8 and town_at(p).y < .92 and str(p.get_meta("word_key", "")) == "":
			var at := town_at(p)
			strip(p)
			piece("Pot plant %.0f" % (at.z * 10), func() -> void: leafy(Vector3(at.x, .56, at.z), .85, "", 13))
	for p in words("plant"):
		redo(p, "plant", func(s): leafy(Vector3.ZERO, maxf(s.y, .9), "", 13))

func _counter() -> void:
	redo(room.get_node("Checkout counter"), "counter", func(s: Vector3) -> void:
		var along := maxf(s.x, s.z)
		plain(Vector3(0, .05, 0), Vector3(along - .1, .1, .56), velvet)
		plain(Vector3(0, .58, 0), Vector3(along - .02, 1.0, .66), white)
		soft(Vector3(0, s.y + .015, 0), Vector3(along + .1, .07, .84), worktop, S, .7)
		frame = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
		for k in 4:
			raised((k - 1.5) * along / 4, .58, .33, along / 4 - .07, .82, .025, blush)
			knob((k - 1.5) * along / 4, .58, .352, .09))
	piece("Back cupboard", func() -> void:
		var old := strip(room.get_node("Back counter"))
		wall(Vector3(old.at.x - .23, F, old.at.z), W)
		plain(Vector3(0, .46, .23), Vector3(2.4, .86, .44), white)
		for k in 4:
			front((k - 1.5) * .6, .45, .45, .56, .74, white, blush, 1.0 if k % 2 == 0 else -1.0)
		soft(Vector3(0, .91, .24), Vector3(2.5, .06, .52), worktop, S, .7))

func _signs() -> void:
	redo(town.get_node("RelocatedSites/Clothing/Fitting Room plaque"), "plaque", func(s: Vector3) -> void:
		soft(Vector3(0, s.y * .5, 0), Vector3(s.x, s.y, s.z - .004), white, S, .7))
	redo(town.get_node("Buildings/ClothingStore/RoomPlaque"), "room plaque", func(s: Vector3) -> void:
		var along := maxf(s.x, s.z)
		frame = Transform3D(Basis(Vector3.UP, 0.0 if s.x > s.z else PI / 2), Vector3.ZERO)
		plain(Vector3(0, s.y * .5, 0), Vector3(along, s.y, .056), rose)
		for y in [0.0, s.y]:
			plain(Vector3(0, y, 0), Vector3(along + .1, .05, .085), oak))
	piece("Boutique signs", func() -> void:
		for label: Label3D in room.find_children("*", "Label3D", true, false):
			var at := town_at(label)
			var side := (to_town.basis * label.global_basis * Vector3(0, 0, 1)).normalized()
			if label.name == "FITTING ROOMS sign":
				continue
			if at.y > 3.55 and side.z > .5:
				sign_board(AABB(Vector3(at.x - (1.75 if label.text.length() > 12 else 1.2), at.y - .27, at.z - .045), Vector3(3.5 if label.text.length() > 12 else 2.4, .5, 0)), rose)
			elif at.y > 3.2 and absf(side.x) > .5:
				sign_board(AABB(Vector3(at.x - .045, at.y - .25, at.z - 1.0), Vector3(0, .5, 2.0)), velvet)
			elif at.y < 3.2 and at.y > 2.5:
				wall_sign(label, velvet if absf(side.x) > .5 else rose, .1))
