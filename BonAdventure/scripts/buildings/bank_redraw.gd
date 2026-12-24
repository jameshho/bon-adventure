extends RefCounted
## The bank redrawn inside (23 Dec 2026, docs/evidence/civic-redraw-20261223): a pale stone floor with small
## blue inlays, honey-wood lower walls, a teller hall front with columns, arches and a brass coin (the
## focal point from the door), cash machines built into one wooden wall, brass queue posts, glass
## globe lamps, and a brass-and-blue vault. Step `bank_redraw` of bank.gd; tools: civic_kit.gd.
## Hall x 126.64..136.6, z 102.14..113.86, floor .034, ceiling 5.72; teller front at x 136.6,
## z 105.9..109.5; vault and safe-deposit room x 137.9..149.77.
const Civic := preload("res://scripts/buildings/civic_kit.gd")
const Palette := preload("res://scripts/core/game_palette.gd")
const FLOOR := .034

var k
var wood := Civic.mix(Palette.WOOD, Palette.CREAM, .2)
var wood_light := Civic.mix(Palette.WOOD, Palette.CREAM, .42)
var wood_deep := Civic.mix(Palette.WOOD, Palette.BROWN, .3)
var cream := Civic.mix(Palette.TRIM, Palette.WALL_CREAM, .3)
var stone := Civic.mix(Palette.STONE, Palette.TRIM, .45)
var blue := Civic.mix(Palette.COBALT, Palette.WALL_CREAM, .1)
var deep := Civic.mix(Palette.COBALT_DEEP, Palette.INK, .25)
var brass := Civic.mix(Palette.WOOD, Palette.SUN, .55)
var steel := Civic.mix(Palette.STONE, Palette.SKY, .55)

func build(town: Node3D, game) -> void:
	k = Civic.new(town, game, ["RelocatedSites/Bank"], "Bank redraw")
	k.hidden = [[2, 113.855, 1], [2, 102.145, -1], [0, 126.645, -1], [1, .036, -1], [1, 5.715, 1], [0, 149.765, 1]]
	_clear()
	_floors()
	_walls()
	_tellers()
	_reception()
	_machines()
	_queue()
	_lamps()
	_green()
	_vault()
	k.done()

func _clear() -> void:
	k.cut([
		[126.6, .0, 102.1, 141.4, .045, 113.9, ["ffffff"]],            # checkered floor
		[126.6, .0, 102.1, 141.4, .25, 113.9, ["7a4a22"]],             # skirting, counter foot
		[126.6, 4.4, 102.1, 141.4, 4.8, 113.9, ["3d93d6"]],            # wall band
		[126.6, .0, 106.5, 132.1, .06, 109.5],                          # door runner
		[136.5, .8, 105.8, 136.7, 3.45, 109.6],                         # teller band, board, number plates
		[136.9, 1.1, 105.8, 137.1, 2.6, 109.6, ["7a4a22"]],            # teller window posts
		[128.6, .9, 110.4, 129.6, 1.07, 113.4, ["f2e6cf"]],            # reception top and panel
		[129.4, .3, 110.5, 129.6, .9, 113.3],
		[132.3, .0, 105.8, 134.8, 1.2, 106.2], [132.3, .0, 109.3, 134.8, 1.2, 109.7],   # queue posts
		[129.1, 2.3, 103.7, 131.8, 3.0, 103.9],                         # cash machine board
		[128.8, 3.6, 111.6, 129.4, 5.3, 112.2], [133.1, 3.6, 111.5, 133.7, 5.3, 112.2],  # lamps
		[133.7, 3.6, 107.4, 134.3, 5.3, 108.0], [134.3, 3.6, 103.2, 135.0, 5.3, 103.9],
		[130.95, .0, 113.4, 131.75, 1.6, 113.87], [130.1, .0, 113.3, 130.6, 1.6, 113.8], # leaflets, water
		[126.6, .0, 113.1, 127.4, 1.3, 113.87], [126.7, .0, 105.4, 127.3, 1.3, 106.0],   # plants
		[131.9, .0, 113.2, 132.5, .5, 113.75], [134.3, .0, 113.2, 134.9, .5, 113.75],
		[128.3, .0, 102.2, 128.8, .5, 102.8], [136.6, .0, 102.2, 137.2, .5, 102.8],
		[144.2, .2, 106.7, 145.0, 2.8, 109.3, ["2a3137", "fbf5ea"]],   # wall safe back and lip
	])
	k.bare_in([
		[131.8, .3, 113.1, 132.6, 1.3, 113.9], [134.2, .3, 113.1, 135.0, 1.3, 113.9],
		[128.2, .3, 102.1, 128.9, 1.3, 102.9], [136.5, .3, 102.1, 137.3, 1.3, 102.9],
	])

	# Signs and small blue parts follow the counter's blue.
	k.paint([[[126.0, .0, 102.0, 141.4, 5.6, 113.9], {"3d93d6": Palette.COBALT.lerp(Palette.WALL_CREAM, .1), "33454d": Palette.IRON.lerp(Palette.WOOD_DARK, .5)}]])

func _floors() -> void:
	var tile := Palette.TRIM.lerp(Palette.SANDY_PAVING, .55)
	var joint := Palette.STONE.lerp(Palette.SANDY_PAVING, .35)
	k.tiles("Stone floor", [[126.64, 102.14, 136.9, 113.86], [136.9, 102.14, 141.37, 109.67], [141.37, 102.12, 145.0, 109.6], [145.0, 102.12, 149.77, 113.88]],
			FLOOR + .002, .8, tile, joint, Palette.COBALT.lerp(Palette.STONE, .55), "corners", Vector2(0, 108.0))
	k.tiles("Office floor", [[136.9, 109.67, 145.0, 113.88]], FLOOR + .002, .55, Palette.WOOD.lerp(Palette.CREAM, .3), Palette.WOOD.lerp(Palette.BROWN, .15), null, "boards_x")
	for title in ["Vault room floor", "Office annex floor", "Deposit room floor"]:
		k.bare(k.find(title))
	# A quiet runner from the door: blue with one cream line, rounded ends.
	k.piece("Door runner", func() -> void:
		k.wall(Vector3(129.3, FLOOR, 108.0))
		k.plain(Vector3(0, .008, 0), Vector3(5.2, .016, 2.7), blue)
		for z in [-1.18, 1.18]:
			k.face_up(Vector3(0, .019, z), 4.9, .05, cream)
		for x in [-2.43, 2.43]:
			k.face_up(Vector3(x, .019, 0), .05, 2.36, cream))

func _walls() -> void:
	var field := wood_light
	k.piece("Wood lower walls", func() -> void:
		k.wall(Vector3(131.74, FLOOR, 113.855), Vector2(0, -1))
		k.panels(-5.09, 5.09, 1.0, wood, field, wood_deep, 1.15)
		k.wall(Vector3(132.17, FLOOR, 102.145))
		k.panels(-5.53, -3.35, 1.0, wood, field, wood_deep, 1.1)
		k.panels(-.05, 5.53, 1.0, wood, field, wood_deep, 1.1)
		k.wall(Vector3(126.645, FLOOR, 104.2), Vector2(1, 0))
		k.panels(-2.0, 2.05, 1.0, wood, field, wood_deep, 1.0)
		k.wall(Vector3(126.645, FLOOR, 111.8), Vector2(1, 0))
		k.panels(-2.05, 2.0, 1.0, wood, field, wood_deep, 1.0)
		k.wall(Vector3(136.825, FLOOR, 111.8), Vector2(-1, 0))
		k.panels(-2.1, -1.0, 1.0, wood, field, wood_deep, 1.1)
		k.panels(.45, 2.05, 1.0, wood, field, wood_deep, .8)
		k.wall(Vector3(137.695, FLOOR, 104.0), Vector2(-1, 0))
		k.panels(-1.85, -.62, 1.0, wood, field, wood_deep, 1.2)
		k.panels(.92, 1.72, 1.0, wood, field, wood_deep, .8))
	# A cream moulding where the walls used to have a blue stripe.
	k.piece("Wall moulding", func() -> void:
		k.moulding([[Vector3(134.0, 4.55, 113.85), Vector2(0, -1), 14.7], [Vector3(134.0, 4.55, 102.15), Vector2(0, 1), 14.7], [Vector3(141.36, 4.55, 108.0), Vector2(-1, 0), 11.7],
				[Vector3(126.65, 4.55, 104.2), Vector2(1, 0), 4.1], [Vector3(126.65, 4.55, 111.8), Vector2(1, 0), 4.1]], cream, brass))

## Counter with blue panels under four columns and three arches; on top a gable with a brass coin.
func _tellers() -> void:
	k.dress(k.find("Interior/Teller counter"), func() -> void:
		k.wall(Vector3(136.62, .03, 107.7), Vector2(-1, 0))
		k.plain(Vector3(0, .08, -.3), Vector3(3.6, .16, .62), wood_deep)
		k.plain(Vector3(0, .6, -.34), Vector3(3.6, .92, .68), wood)
		for x in [-1.2, 0.0, 1.2]:
			k.soft(Vector3(x, .6, .005), Vector3(.98, .72, .05), wood_light, .8)
			k.soft(Vector3(x, .6, .025), Vector3(.76, .5, .04), blue, .8))
	k.dress(k.find("Interior/Teller counter top"), func() -> void:
		k.wall(Vector3(136.62, .03, 107.7), Vector2(-1, 0))
		k.puff(Vector3(0, 1.09, -.31), Vector3(3.68, .075, .8), cream, .8))
	k.piece("Teller front", func() -> void:
		k.wall(Vector3(136.62, FLOOR, 107.7), Vector2(-1, 0))
		for x in [-1.8, -.6, .6, 1.8]:
			k.column(Vector3(x, 1.1, -.12), 1.42, .075, cream, brass, 10)
			k.soft(Vector3(x, .55, .02), Vector3(.22, 1.08, .14), wood_deep, .5)
		for x in [-1.2, 0.0, 1.2]:
			k.arch(x - .6, x + .6, 2.2, .3, 2.56, -.04, .16, wood)
		# Sign board, the same plane as before, between two mouldings.
		k.plain(Vector3(0, 2.96, -.08), Vector3(3.84, .84, .16), cream)
		k.soft(Vector3(0, 2.53, -.02), Vector3(3.98, .1, .22), wood_deep, .6)
		k.soft(Vector3(0, 3.42, -.03), Vector3(4.06, .14, .34), wood_deep, .6)
		for x in [-1.2, 0.0, 1.2]:
			k.soft(Vector3(x, 2.727, .012), Vector3(.36, .32, .05), blue, .6)
		# Gable with a coin.
		k.quad([Vector3(-1.95, 3.48, .02), Vector3(1.95, 3.48, .02), Vector3(0, 4.22, .02)], Vector3(0, 0, 1), cream)
		for side in [-1.0, 1.0]:
			k.soft(Vector3(side * 1.0, 3.88, -.02), Vector3(2.2, .12, .26), wood_deep, .6, Vector3(0, 0, -side * .361))
		k.disc(Vector3(0, 3.78, .03), Vector3(.46, .05, .46), brass, 18, 1.0, Civic.DISC)
		k.disc(Vector3(0, 3.78, .05), Vector3(.36, .04, .36), wood_light, 18, 1.0, Civic.DISC)
		k.disc(Vector3(0, 3.78, .06), Vector3(.12, .05, .12), brass, 10, 1.0, Civic.DISC))

func _reception() -> void:
	k.dress(k.find("Interior/Reception desk"), func() -> void:
		k.wall(Vector3(129.5, FLOOR, 111.9), Vector2(1, 0))
		k.desk(-1.4, 1.4, 1.03, .8, wood, blue, cream, wood_deep, 3)
		k.wall(Vector3(129.1, FLOOR, 110.5), Vector2(0, -1))
		k.soft(Vector3(0, .54, .0), Vector3(.6, .66, .05), blue, .8))
	k.piece("Leaflet rack", func() -> void:
		k.wall(Vector3(131.35, FLOOR, 113.855), Vector2(0, -1))
		k.soft(Vector3(0, .82, .16), Vector3(.8, 1.56, .3), wood, .3)
		for j in 3:
			k.soft(Vector3(0, .42 + j * .42, .33), Vector3(.7, .1, .09), wood_light, .6)
			for i in 3:
				k.plain(Vector3((i - 1) * .22, .57 + j * .42, .325), Vector3(.17, .27, .025), [blue, Civic.mix(Palette.CORAL, Palette.CREAM, .25), Civic.mix(Palette.accent("teal", 1), Palette.CREAM, .3)][(i + j) % 3], Vector3(-.12, 0, 0)))
	k.piece("Water cooler", func() -> void:
		k.wall(Vector3(130.35, FLOOR, 113.56), Vector2(0, -1))
		k.puff(Vector3(0, .5, 0), Vector3(.44, 1.0, .42), cream, .5)
		k.soft(Vector3(0, .74, .2), Vector3(.28, .26, .06), stone, .6)
		k.soft(Vector3(-.06, .78, .25), Vector3(.05, .06, .07), blue, .6)
		k.soft(Vector3(.06, .78, .25), Vector3(.05, .06, .07), Civic.mix(Palette.CORAL, Palette.CREAM, .1), .6)
		k.turn(Vector3(0, 1.0, 0), [Vector2(.08, 0), Vector2(.17, .06), Vector2(.17, .36), Vector2(.13, .42), Vector2(0, .43)], Civic.mix(Palette.accent("sky", 0), Palette.BLUE_LIGHT, .4), 12))

## Both cash machines stand in one wooden wall with a rounded blue sign board.
func _machines() -> void:
	for suffix in ["", "2"]:
		var x := 129.6 if suffix == "" else 131.3
		k.dress(k.find("ATM" + suffix), func() -> void:
			k.wall(Vector3(x, FLOOR, 103.8))
			k.plain(Vector3(0, 1.14, -.4), Vector3(1.0, 2.28, .76), wood)
			k.soft(Vector3(0, 1.13, -.02), Vector3(.94, 2.2, .06), blue, .7)
			k.soft(Vector3(0, 1.67, .008), Vector3(.76, .66, .06), cream, .6)
			k.face(Vector3(0, 1.67, .043), .62, .53, Civic.mix(Palette.IRON, Palette.INK, .4))
			k.soft(Vector3(0, 1.08, .02), Vector3(.76, .44, .09), cream, .5)
			for r in 3:
				for c in 3:
					k.plain(Vector3(.04 + c * .08, 1.13 - r * .065, .07), Vector3(.055, .04, .014), blue)
			k.soft(Vector3(0, .5, .008), Vector3(.7, .62, .04), Civic.mix(Palette.COBALT, Palette.WALL_CREAM, .22), .7))
	k.piece("Cash machine wall", func() -> void:
		k.wall(Vector3(130.45, FLOOR, 103.8))
		k.plain(Vector3(0, 1.14, -.5), Vector3(.7, 2.28, .9), wood)
		k.soft(Vector3(0, .78, -.04), Vector3(.52, 1.3, .05), wood_light, .8)
		for x in [-1.45, 1.45]:
			k.soft(Vector3(x, 1.17, -.8), Vector3(.2, 2.34, 1.7), wood_deep, .4)
		k.puff(Vector3(0, 2.66, -.83), Vector3(3.2, .7, 1.7), blue, .35)
		k.soft(Vector3(0, 2.31, -.75), Vector3(3.24, .09, 1.66), brass, .7)
		k.soft(Vector3(0, .04, -.3), Vector3(3.0, .08, 1.1), wood_deep, .5)
		# Leaflets fill the middle.
		k.soft(Vector3(0, 1.0, .0), Vector3(.4, .06, .1), wood_deep, .6)
		for i in 2:
			k.plain(Vector3(i * .19 - .095, 1.14, -.004), Vector3(.15, .24, .02), [cream, Civic.mix(Palette.CORAL, Palette.CREAM, .25)][i], Vector3(-.1, 0, 0)))

func _queue() -> void:
	k.piece("Queue posts", func() -> void:
		for z in [106.0, 109.5]:
			for x in [132.5, 134.6]:
				k.wall(Vector3(x, FLOOR, z))
				k.turn(Vector3.ZERO, [Vector2(.17, 0), Vector2(.17, .03), Vector2(.05, .07), Vector2(.032, .1), Vector2(.032, .98), Vector2(.05, 1.0), Vector2(.05, 1.03), Vector2(0, 1.04)], brass, 10)
				k.ball(Vector3(0, 1.07, 0), Vector3(.1, .1, .1), brass, 8))
	for suffix in ["", "2"]:
		var z := 109.5 if suffix == "" else 106.0
		k.dress(k.find("Queue rope" + suffix), func() -> void:
			k.wall(Vector3(133.55, FLOOR, z))
			var points := []
			for i in 9:
				var t := i / 4.0 - 1.0
				points.append(Vector3(t * 1.03, .84 + .13 * t * t, 0))
			k.pipe(points, .038, blue, 6))

func _lamps() -> void:
	k.piece("Glass globe lamps", func() -> void:
		for at in [[129.1, 111.9], [133.4, 111.85], [134.0, 107.7], [134.65, 103.55]]:
			k.globe(Vector3(at[0], 5.72, at[1]), 1.55, brass, .46))
	for suffix in ["", "2"]:
		k.dress(k.find("Bank interior lamp" + suffix), func() -> void:
			k.wall(Vector3(134.0, 4.83, 111.0 if suffix == "" else 105.0))
			k.turn(Vector3(0, -.06, 0), [Vector2(0, 0), Vector2(.24, .02), Vector2(.31, .07), Vector2(.31, .12)], Civic.mix(Palette.SUN, Palette.RIM, .75), 14))

func _green() -> void:
	k.piece("Plants", func() -> void:
		for p in [[126.99, 113.47, 1.25], [127.0, 105.7, 1.15], [132.2, 113.48, 1.1], [134.6, 113.48, 1.1], [128.45, 102.52, 1.15], [136.9, 102.52, 1.25]]:
			k.plant(Vector3(p[0], FLOOR, p[1]), p[2], cream, blue))

## Vault and safe-deposit room: blue frames, brass box doors, a round brass-rimmed safe.
func _vault() -> void:
	var frames := Palette.COBALT_DEEP.lerp(Palette.INK, .25)
	var doors := Palette.WOOD.lerp(Palette.SUN, .35).lerp(Palette.CREAM, .6)
	for side in ["back", "left", "right", "front"]:
		var boxes: Node3D = k.find("Deposit boxes " + side)
		k.recolour(boxes, {"33454d": frames, "c9b79c": Palette.WOOD})
		boxes.get_node("Deposit box doors").material_override = k.game.material_for(doors)
		boxes.get_node("Deposit box plates").material_override = k.game.material_for(frames)
	k.dress(k.find("Deposit table"), func() -> void:
		k.wall(Vector3(146.9, FLOOR, 108.0), Vector2(1, 0))
		k.puff(Vector3(0, .92, 0), Vector3(3.2, .1, 1.4), wood_light, .8)
		k.plain(Vector3(0, .82, 0), Vector3(2.8, .12, 1.05), wood)
		for x in [-1.3, 1.3]:
			for z in [-.5, .5]:
				k.disc(Vector3(x, .4, z), Vector3(.13, .8, .13), wood_deep, 8))
	for n in 3:
		var x := 138.95 + n * .8
		k.dress(k.find("Deposit safe" + ("" if n == 0 else str(n + 1))), func() -> void:
			k.wall(Vector3(x, .05, 105.7), Vector2(0, -1))
			k.soft(Vector3(0, .75, .33), Vector3(.79, 1.5, .66), deep, .15)
			for i in 3:
				for j in 3:
					k.soft(Vector3((i - 1) * .25, .3 + j * .36, .665), Vector3(.22, .32, .05), Civic.mix(doors, doors), .6)
					k.face(Vector3((i - 1) * .25 + .05, .3 + j * .36, .692), .04, .06, deep))
	for shelf in k.parts[0].get_children():
		if shelf.get_node_or_null("Shelf side") != null:
			k.recolour(shelf, {"33454d": frames, "c9b79c": Palette.WOOD.lerp(Palette.CREAM, .3)})
	# The round safe: a blue drum in the wall, a brass-rimmed door that opens as before.
	var drum: Node3D = k.find("Vault safe drum")
	k.bare(drum)
	k.piece("Round safe", func() -> void:
		k.wall(Vector3(145.0, 1.5, 108.0), Vector2(-1, 0))
		k.turn(Vector3.ZERO, [Vector2(1.24, 0), Vector2(1.24, .58), Vector2(1.2, .65), Vector2(1.1, .65), Vector2(1.06, .6), Vector2(1.06, .06), Vector2(0, .06)], deep, 24, Civic.DISC)
		k.turn(Vector3(0, 0, .6), [Vector2(1.25, 0), Vector2(1.27, .03), Vector2(1.25, .07), Vector2(1.18, .075)], brass, 24, Civic.DISC)
		k.plain(Vector3(0, -.95, .33), Vector3(1.1, .04, .5), Civic.mix(Palette.accent("coral", 2), Palette.accent("coral", 2))))
	k.dress(k.find("Vault safe door/Vault door"), func() -> void:
		k.wall(Vector3(144.34, 1.5, 108.0), Vector2(-1, 0))
		k.turn(Vector3.ZERO, [Vector2(0, 0), Vector2(1.13, 0), Vector2(1.16, .04), Vector2(1.13, .1), Vector2(.98, .12)], brass, 24, Civic.DISC)
		k.turn(Vector3(0, 0, .11), [Vector2(1.0, 0), Vector2(.96, .035), Vector2(.7, .035)], steel, 24, Civic.DISC)
		k.turn(Vector3(0, 0, .12), [Vector2(.72, 0), Vector2(.66, .05), Vector2(0, .05)], Civic.mix(Palette.COBALT, Palette.WALL_CREAM, .22), 20, Civic.DISC)
		for y in [-.55, .55]:
			k.soft(Vector3(-1.1, y, .06), Vector3(.24, .3, .16), deep, .5))
	k.dress(k.find("Vault safe door/Vault wheel"), func() -> void:
		k.wall(Vector3(144.12, 1.5, 108.0), Vector2(-1, 0))
		k.kit.ring(k.frame * Vector3.ZERO, Vector3(.74, .07, .74), brass, Civic.S, k.turned(Civic.DISC), .8, 16)
		for a in 3:
			k.soft(Vector3.ZERO, Vector3(.64, .05, .045), brass, .6, Vector3(0, 0, a * PI / 3))
		k.disc(Vector3(0, 0, .01), Vector3(.18, .09, .18), wood_light, 10, .8, Civic.DISC))
	for n in 4:
		var at := Vector3(144.17, 1.5 + sin(deg_to_rad(45.0 + 90.0 * n)) * .82, 108.0 - cos(deg_to_rad(45.0 + 90.0 * n)) * .82)
		k.dress(k.find("Vault safe door/Vault bolt" + ("" if n == 0 else str(n + 1))), func() -> void:
			k.wall(at, Vector2(-1, 0))
			k.disc(Vector3.ZERO, Vector3(.17, .08, .17), brass, 8, .8, Civic.DISC))
	# Manager's office.
	k.dress(k.find("Office cabinet"), func() -> void:
		k.wall(Vector3(140.0, 0.0, 113.07), Vector2(0, -1))
		k.soft(Vector3(0, .98, .37), Vector3(1.7, 1.96, .72), wood, .12)
		k.puff(Vector3(0, 1.97, .38), Vector3(1.78, .08, .8), wood_deep, .8)
		for i in 2:
			for j in 4:
				k.soft(Vector3(-.42 + i * .84, .27 + j * .47, .735), Vector3(.76, .41, .05), wood_light, .7)
				k.soft(Vector3(-.42 + i * .84, .33 + j * .47, .775), Vector3(.2, .045, .045), brass, .7))
	k.dress(k.find("Office files"), func() -> void:
		k.wall(Vector3(139.85, 1.35, 112.3), Vector2(0, -1))
		for i in 6:
			k.soft(Vector3(-.36 + i * .145, .22 + .02 * (i % 2), .02), Vector3(.12, .44, .09), [blue, cream, Civic.mix(Palette.CORAL, Palette.CREAM, .25)][i % 3], .5)
		k.soft(Vector3(0, .02, .03), Vector3(.98, .07, .16), wood_deep, .6))
