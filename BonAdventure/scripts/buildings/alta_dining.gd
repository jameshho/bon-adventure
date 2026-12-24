extends "res://scripts/buildings/eat_rooms.gd"
## Alta Cocina's dining room and front redrawn (23 Dec 2026, user: "all the interiors actually need
## a upgrade for consistency and better looks"; docs/evidence/eat-20261223). One step of
## restaurants.gd (`dining_room_soft`). It takes its colours from the kitchen behind the pass:
## smooth cream walls over sea-green boards, honey beams, cream stone tiles, a sea-green bar with a
## tiled niche as the focal point, tables under cloths, arched windows with slim bars.
## Room: x -51.75..-22.25, z 26.3..41.7, floor .08, ceiling 6.44; the bar x -34.1..-22.9.
const SQUARE_TABLES := [Vector2(-29.2, 36.4), Vector2(-42.0, 38.6), Vector2(-47.9, 38.6), Vector2(-47.9, 33.6), Vector2(-47.9, 29.2)]
const BOOTH_TABLES := [40.3, 37.6, 34.9]
const WINDOWS := [-45.5, -28.5]

var linen := hexm(Palette.WHITEWASH, Palette.WALL_CREAM, .35)
var plum := hexm(Palette.accent("coral", 2), Palette.IRON, .3)
var leaf_glass := hexm(Palette.LEAF_DARK, Palette.IRON, .5)
var honey_glass := hexm(Palette.WOOD, Palette.SUN, .4)
var clear_glass := hexm(Palette.accent("teal", 0), Palette.STONE, .25)

func build(the_town: Node3D, game) -> void:
	var part: Node3D = the_town.get_node("Restaurants")
	room_range = 36.0                    # shut windows, 30 m room: small parts, or every view draws all of it
	room_part = 8.0
	open(the_town, game, part.get_node("Pizza"), part, "Soft dining room", zone(-51.74, -22.26, .08, 6.44, 26.3, 41.72), [part, the_town.get_node("Map facades/FINE DINING")])
	_clear_old(game)
	tile_floor("Dining room floor", -51.75, -22.25, 26.25, 41.75, .09, 1.05, Palette.SANDY_PAVING.lerp(Palette.STONE, .18), Palette.STONE, Palette.STONE.lerp(Palette.accent("teal", 0), .3), .13, .16)
	_walls_and_beams()
	_windows()
	_bar_shelves()
	_bar_counter()
	_tables()
	_booths()
	_host_and_desserts()
	_green()
	_lights()
	_front(game)
	close()

func _clear_old(game) -> void:
	var all := zone(-51.8, -22.2, -.05, 6.46, 26.1, 41.76)
	var bar := zone(-34.4, -22.6, -.05, 6.0, 26.1, 27.1)
	var arms: Array = [zone(-33.6, -32.2, .05, 1.2, 26.1, 32.4), zone(-25.0, -23.6, .05, 1.2, 26.1, 32.4), zone(-33.6, -23.6, .05, 1.2, 31.1, 32.4)]
	var arch: Array = []
	for x in WINDOWS:
		arch.append(zone(x - 2.4, x + 2.4, .5, 6.3, 41.4, 42.3))
	cut([
		["-", [zone(-51.8, -22.2, .05, .12, 26.2, 41.8)]],                 # patterned floor
		[["1f1c19"], [all] + arch],                                         # table feet, booth trim, pots, window bars
		[["4a2f1e"], [all, zone(-34.4, -22.6, -.05, 6.0, 26.1, 27.1)]],     # beams, corner posts, lower walls, door panels
		[[""], [bar]],                                                       # bottles, shelves, light strips
		[["f2e6cf", "c79660", "b97e4a"], arms],                              # counter tops and slats
		[["2b2622"], [all]],                                                 # stool feet
		[["b97e4a"], [zone(-34.4, -22.8, .05, .8, 28.5, 33.2),               # stool posts
			zone(-51.8, -22.2, 1.05, 1.3, 26.1, 41.76),                      # rail on the lower walls
			zone(-46.2, -28.4, 4.3, 6.46, 30, 40),                           # wheel lamps
			zone(-51.8, -22.2, 2.5, 3.3, 26.1, 41.76),                       # wall lamps
			zone(-51.8, -51.5, 2.7, 4.1, 28, 32), zone(-22.4, -22.2, 2.7, 4.1, 35, 39)]],
		[["ffe3a8"], [all]],
		[["f6e7cc"], [zone(-46.2, -28.4, 4.3, 6.46, 30, 40)]],
		[["7a4a22"], [zone(-40.6, -33.4, .1, 3.2, 41.4, 41.76)]],
		[["5a3a22"], [zone(-51, -28, .7, .83, 28, 40), zone(-41.3, -39.9, .07, .2, 30, 31.4)]],
		[["7a6048", "8a9a6a"], [all]],                                       # little trees
		[["fbf5ea"], [zone(-42.3, -38.9, .5, .86, 29, 32.4)]],               # round table's skirt
		[["8aa35a", "a9d8f5", "c9b79c", "2f4f2a"], [zone(-51.8, -51.5, 2.7, 4.1, 28, 36), zone(-22.45, -22.2, 2.7, 4.1, 35, 39)]],
		[["f2e6cf"], [zone(-34.1, -32.5, 1.1, 1.25, 37.2, 38)]],
	])
	# Blotchy plaster becomes one smooth cream; the bake then merges these walls too.
	for node in single(room, all.grow(.1), ["-"]):
		node.material_override = game.material_for(Palette.WALL_CREAM)
	bare_in(all, ["4a2f1e", "5a3a22", "7a4a22", "b97f4a"])
	bare_in(zone(-25.1, -22.2, 0, 1.5, 33.5, 41.7), ["f2e6cf"])
	bare_in(zone(-46.2, -28.4, 4.3, 6, 30, 40), ["ffe3a8"])

func _walls_and_beams() -> void:
	var low := hexm(Color(sea), Color(sea_light), .55)
	piece("Dining wall boards", func() -> void:
		boards(Vector2(-51.7, 26.3), Vector2(-51.7, 41.7), Vector2(1, 0), FLOOR, 1.12, low, worktop, .55)
		boards(Vector2(-22.3, 27.1), Vector2(-22.3, 41.7), Vector2(-1, 0), FLOOR, 1.12, low, worktop, .55)
		boards(Vector2(-51.7, 26.3), Vector2(-50.8, 26.3), Vector2(0, 1), FLOOR, 1.12, low, worktop, .55)
		boards(Vector2(-49.4, 26.3), Vector2(-34.1, 26.3), Vector2(0, 1), FLOOR, 1.12 - .03, low, worktop, .55)
		for run in [[-51.7, -47.9], [-43.1, -38.95], [-35.05, -30.9], [-26.1, -22.3]]:
			boards(Vector2(run[0], 41.7), Vector2(run[1], 41.7), Vector2(0, -1), FLOOR, 1.12, low, worktop, .55)
		for x in WINDOWS:
			boards(Vector2(x - 2.4, 41.7), Vector2(x + 2.4, 41.7), Vector2(0, -1), FLOOR, .44, low, worktop, .55))
	piece("Dining beams", func() -> void:
		wall(Vector3(0, 0, 34.0))
		for k in 8:
			soft(Vector3(-49.9 + k * 3.7, 6.34, 0), Vector3(.3, .26, 15.4), wood, S, .5)
		# A plain cream moulding under the ceiling.
		for z in [26.36, 41.64]:
			wall(Vector3(-37, 0, z))
			soft(Vector3(0, 6.2, 0), Vector3(29.4, .16, .14), cream, S, .7)
		for x in [-51.64, -22.36]:
			wall(Vector3(x, 0, 34))
			soft(Vector3(0, 6.2, 0), Vector3(.14, .16, 15.3), cream, S, .7))
	piece("Door casing", func() -> void:
		wall(Vector3(-37, FLOOR, 41.7), Vector2(0, -1))
		for x in [-1.92, 1.92]:
			soft(Vector3(x, 1.72, .05), Vector3(.26, 3.44, .14), worktop, S, .5)
		puff(Vector3(0, 3.5, .06), Vector3(4.3, .26, .2), worktop, S, .5)
		wall_plate(Vector3(0, 4.75, 0), .95, cobalt, hexm(Palette.LEAF_DARK, Palette.INK_SOFT, .3))
		for side in [-1.0, 1.0]:
			wall_plate(Vector3(side * 1.1, 4.5, 0), .66, sea, hexm(Palette.CORAL, Palette.TERRACOTTA, .4)))
	piece("Dining pictures", func() -> void:
		wall(Vector3(-51.7, 0, 30.0), Vector2(1, 0))
		sea_picture(Vector3(0, 3.4, 0), 1.9, 1.3, worktop)
		wall(Vector3(-22.3, 0, 37.2), Vector2(-1, 0))
		sea_picture(Vector3(0, 3.4, 0), 1.9, 1.3, worktop, true)
		# Painted plates on the long bare wall beside the bar.
		wall(Vector3(-22.3, 0, 31.6), Vector2(-1, 0))
		for p in [[0, 3.35, .95, cobalt], [-.9, 3.75, .6, sea], [.88, 3.72, .64, clay], [-.78, 2.85, .66, clay], [.82, 2.88, .58, cobalt], [.05, 4.25, .56, sea]]:
			wall_plate(Vector3(p[0], p[1], 0), p[2], p[3], hexm(Palette.LEAF_DARK, Palette.INK_SOFT, .3) if p[2] > .9 else ""))
	# The clickable painting: same place, a real little seascape.
	for node in words("painting", zone(-51.9, -51.4, 3, 4, 34, 35)):
		dress(node, drawn("painting", func() -> void:
			frame = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-.04, 0, 0))
			sea_picture(Vector3.ZERO, 1.9, 1.3, worktop, true)))

## Round-topped windows: a cream frame inside and out and one slim set of bars in the glass.
func _windows() -> void:
	for x in WINDOWS:
		outside("Arched window", func() -> void:
			wall(Vector3(x, .6, 0))
			arch_frame(Vector3.ZERO, 1.93, 3.3, .24, 41.6, 41.8, cream, 16, true)
			arch_frame(Vector3.ZERO, 1.93, 3.3, .24, 42.02, 42.2, cream, 16, true)
			var bar := hexm(Color(sea), Palette.INK, .18)
			for k in [-1.0, 0.0, 1.0]:
				var tall := 3.3 + sqrt(maxf(0.0, 1.95 * 1.95 - k * k))
				plain(Vector3(k, tall * .5, 41.92), Vector3(.06, tall, .1), bar)
			for y in [1.1, 2.2, 3.3]:
				plain(Vector3(0, y, 41.92), Vector3(3.9, .07, .11), bar)
			soft(Vector3(0, .0, 41.62), Vector3(4.5, .1, .36), worktop, S, .6)
			soft(Vector3(0, .0, 42.2), Vector3(4.5, .1, .3), cream, S, .6))

## Five bays along the wall: shelves with bottles, glasses and crockery, a tiled niche in the middle.
func _bar_shelves() -> void:
	var from := Vector3(-28.5, FLOOR, 26.3)
	piece("Bar dresser", func() -> void:
		wall(from)
		cupboards(-5.6, 5.6, .7, 10, 1.14, 0.0, false)
		soft(Vector3(0, 1.17, .2), Vector3(11.3, .06, .42), worktop, S, .5)
		_quad([Vector3(-5.6, 1.2, .03), Vector3(5.6, 1.2, .03), Vector3(5.6, 5.55, .03), Vector3(-5.6, 5.55, .03)], Vector3(0, 0, 1), hexm(Color(sea_light), Color(cream), .25))
		for k in 6:
			soft(Vector3(-5.5 + k * 2.2, 3.35, .33), Vector3(.17, 4.35, .6), sea, S, .5)
		for k in 5:
			var x := -4.4 + k * 2.2
			arch_board(Vector3(x, 0, 0), 1.03, 4.72, 5.55, .6, sea, .62)
			if k == 2:
				continue
			for y in [1.92, 2.66, 3.4, 4.14]:
				soft(Vector3(x, y - .03, .3), Vector3(2.05, .06, .5), worktop, S, .5)
		puff(Vector3(0, 5.62, .36), Vector3(11.6, .2, .82), sea, S, .6)
		soft(Vector3(0, 5.5, .64), Vector3(11.3, .06, .08), brass, S, .6)
		tiles(-1.0, 1.0, 1.2, 5.3, .05, .3))
	piece("Bar bottles", func() -> void:
		wall(from)
		var glass := [leaf_glass, honey_glass, plum, clear_glass]
		var levels := [1.2, 1.92, 2.66, 3.4, 4.14]
		for bay in [0, 1, 3, 4]:
			var x: float = -4.4 + bay * 2.2
			for level in 5:
				var y: float = levels[level]
				var what: int = (bay * 2 + level * 3) % 5
				if what in [0, 2, 3]:
					for k in 6:
						# The clickable bottle stands at x 1.72 on this shelf.
						if bay == 3 and level == 3 and absf(x - .82 + k * .33 - 1.72) < .2:
							continue
						bottle(Vector3(x - .82 + k * .33, y, .3), [.46, .54, .5][(k / 2 + level) % 3], glass[(k / 3 + bay + level) % 4], (k + level) % 3 != 0)
				elif what == 1:
					for k in 6:
						_wine_glass(Vector3(x - .78 + k * .31, y, .32))
				else:
					_jug(Vector3(x - .7, y, .3), cobalt if bay < 2 else white)
					_plates(Vector3(x - .2, y, .3), .36, 7)
					_bowls(Vector3(x + .28, y, .3), .36, white if bay < 2 else sea)
					_pot(Vector3(x + .72, y, .3), .3, .2, copper))
	piece("Coffee machine", func() -> void:
		# A round copper espresso machine is the eye of the bar; a lemon plate above it.
		wall(from + Vector3(0, 1.2, .34))
		for x in [-.3, .3]:
			disc(Vector3(x, .04, 0), Vector3(.12, .08, .12), brass, 8)
		soft(Vector3(0, .13, 0), Vector3(1.0, .12, .5), copper, S, .6)
		turn(Vector3(0, .19, 0), [Vector2(.3, 0), Vector2(.3, .06), Vector2(.26, .1), Vector2(.26, .62), Vector2(.31, .66), Vector2(.31, .72), Vector2(.25, .8), Vector2(.1, .92), Vector2(0, .94)], copper, 18)
		for y in [.3, .8]:
			turn(Vector3(0, y, 0), [Vector2(.27, 0), Vector2(.29, .025), Vector2(.27, .05)], brass, 18)
		ball(Vector3(0, 1.17, 0), Vector3(.13, .13, .13), brass, 8)
		for x in [-.17, .17]:
			pipe([Vector3(x, .5, .22), Vector3(x, .48, .34), Vector3(x, .38, .36)], .028, brass, 6)
			_cup(Vector3(x, .19, .34) + Vector3(0, .0, -.12), white)
			pipe([Vector3(x * 1.5, .62, .2), Vector3(x * 2.0, .66, .32)], .022, wood, 6)
		wall(from)
		var c := Vector3(0, 3.55, .06)
		wall_plate(c, 1.25, cobalt)
		for p in [[-.14, -.05, .24], [.15, .0, .26], [.0, -.2, .22]]:
			ball(c + Vector3(p[0], p[1], .05), Vector3(p[2], p[2] * .78, .07), hexm(Palette.SUN, Palette.TERM, .08), 9)
		for p in [[-.06, .16, .5], [.12, .2, -.4], [-.24, .1, .2]]:
			kit.ball(frame * (c + Vector3(p[0], p[1], .045)), Vector3(.22, .09, .05), hexm(Palette.LEAF_DARK, Palette.LEAF, .2), S, turned(Vector3(0, 0, p[2])), 7))
	dress(words("shelf", bounds)[0], drawn("bar shelf", func() -> void:
		frame = Transform3D.IDENTITY
		soft(Vector3(0, 0, .0), Vector3(11.3, .075, .4), worktop, S, .6)))
	for node in words("bottle", bounds):
		dress(node, drawn("bar bottle", func() -> void:
			frame = Transform3D(Basis.IDENTITY, Vector3(0, -.17, 0))
			bottle(Vector3.ZERO, .54, honey_glass)))

func _wine_glass(at: Vector3) -> void:
	kit.lathe(frame * at, [Vector2(.07, 0), Vector2(.012, .02), Vector2(.012, .14), Vector2(.065, .2), Vector2(.075, .27), Vector2(.06, .34)], hexm(Color(clear_glass), Color(white), .55), S, 8)

## The bar: sea-green panels all round, a brass foot rail, one thick rounded wooden top.
func _bar_counter() -> void:
	dress(words("counter", bounds)[0], drawn("bar front", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.5, 0))
		plain(Vector3(0, .49, 0), Vector3(7.5, .98, .86), sea, S)
		for k in 6:
			var x := -3.1 + k * 1.24
			soft(Vector3(x, .53, .43), Vector3(1.12, .72, .06), sea_light, S, .7)
			soft(Vector3(x, .53, .455), Vector3(.84, .46, .05), sea, S, .8)
		soft(Vector3(0, .07, .44), Vector3(7.5, .14, .08), stone, S, .5)))
	piece("Bar sides", func() -> void:
		for side in [-1.0, 1.0]:
			wall(Vector3(-28.6 + side * 4.2, FLOOR, 28.95), Vector2(side, 0))
			plain(Vector3(0, .49, 0), Vector3(5.2, .98, .86), sea, S)
			for k in 3:
				var x: float = (-1.0 + k) * 1.35 - side * .1
				soft(Vector3(x, .53, .43), Vector3(1.2, .72, .06), sea_light, S, .7)
				soft(Vector3(x, .53, .455), Vector3(.92, .46, .05), sea, S, .8)
			soft(Vector3(0, .07, .44), Vector3(5.2, .14, .08), stone, S, .5)
			wall(Vector3(-28.6 + side * 4.2, FLOOR, 31.7))
			turn(Vector3.ZERO, [Vector2(.5, 0), Vector2(.5, .12), Vector2(.46, .14), Vector2(.46, .98)], sea, 20))
	piece("Bar top", func() -> void:
		wall(Vector3(-28.6, 1.115, 31.78))
		soft(Vector3.ZERO, Vector3(8.5, .09, 1.18), worktop, S, .6)
		for side in [-1.0, 1.0]:
			wall(Vector3(-28.6 + side * 4.2, 1.115, 29.0))
			soft(Vector3(side * .05, -.004, 0), Vector3(1.16, .09, 5.4), worktop, S, .6)
			wall(Vector3(-28.6 + side * 4.2, 1.07, 31.72))
			turn(Vector3.ZERO, [Vector2(.56, 0), Vector2(.62, .025), Vector2(.62, .065), Vector2(.58, .092), Vector2(0, .092)], worktop, 22))
	piece("Bar foot rail", func() -> void:
		wall(Vector3(-28.6, FLOOR, 31.7))
		var rail := [Vector3(-4.86, .24, -2.4), Vector3(-4.86, .24, .1), Vector3(-4.7, .24, .5), Vector3(-4.3, .24, .66), Vector3(4.3, .24, .66), Vector3(4.7, .24, .5), Vector3(4.86, .24, .1), Vector3(4.86, .24, -2.4)]
		pipe(rail, .035, brass, 7)
		for x in [-3.7, -1.24, 1.24, 3.7]:
			pipe([Vector3(x, .24, .66), Vector3(x, .24, .44)], .022, brass, 5))
	piece("Bar stool legs", func() -> void:
		for p in [[-26.0, 32.9], [-27.7, 32.9], [-29.4, 32.9], [-31.1, 32.9], [-23.1, 30.8], [-23.1, 28.8], [-34.1, 30.8], [-34.1, 28.8]]:
			wall(Vector3(p[0], FLOOR, p[1]))
			for k in 4:
				var a := PI / 4 + k * PI / 2
				pipe([Vector3(cos(a) * .11, .67, sin(a) * .11), Vector3(cos(a) * .2, .02, sin(a) * .2)], .03, wood, 6)
			kit.ring(frame * Vector3(0, .25, 0), Vector3(.38, .035, .38), brass, S, Vector3.ZERO, .84, 14)
			disc(Vector3(0, .65, 0), Vector3(.42, .04, .42), wood, 14))

func _tables() -> void:
	piece("Table cloths", func() -> void:
		for p: Vector2 in SQUARE_TABLES:
			wall(Vector3(p.x, 0, p.y))
			# Cloth top just under the plates (.86), falling a hand's width.
			soft(Vector3(0, .73, 0), Vector3(1.2, .26, 1.2), linen, M, .3)
			soft(Vector3(0, .635, 0), Vector3(1.222, .05, 1.222), sea, M, .4)
			table_leg(Vector3(0, FLOOR, 0), .56, wood, .36, 14)
		wall(Vector3(-40.6, 0, 30.7))
		table_leg(Vector3(0, FLOOR, 0), .74, wood, .55, 18))
	dress(words("tablecloth", bounds)[0], drawn("round cloth", func() -> void:
		frame = Transform3D(Basis.IDENTITY, Vector3(0, -.87, 0))
		turn(Vector3.ZERO, [Vector2(0, .88), Vector2(1.5, .88), Vector2(1.55, .85), Vector2(1.585, .6), Vector2(1.6, .56)], linen, 28)
		turn(Vector3.ZERO, [Vector2(1.592, .61), Vector2(1.612, .55), Vector2(1.58, .545)], sea, 28)))

func _booths() -> void:
	var top := drawn("booth table", func() -> void:
		frame = Transform3D.IDENTITY
		puff(Vector3(0, -.005, 0), Vector3(2.24, .07, 1.04), worktop, S, .7))
	var tops := words("table", zone(-25, -22, .5, 1, 34, 41))
	for node in tops:
		dress(node, top)
	piece("Booths", func() -> void:
		for z in BOOTH_TABLES:
			for x in [-.62, .62]:
				wall(Vector3(-23.6, FLOOR, z))
				table_leg(Vector3(x, 0, 0), .71, wood, .24, 10)
			if z != 40.3:
				wall(Vector3(-23.6, 0, z))
				puff(Vector3(0, .815, 0), Vector3(2.24, .07, 1.04), worktop, S, .7)
			for side in [-1.0, 1.0]:
				# Seat box, back and rounded end of one bench, its back away from the table.
				wall(Vector3(-23.6, FLOOR, z + side * .84), Vector2(0, -side))
				plain(Vector3(0, .05, 0), Vector3(2.36, .1, .46), stone)
				soft(Vector3(0, .26, -.02), Vector3(2.46, .36, .56), sea, S, .3)
				puff(Vector3(0, .69, -.38), Vector3(2.52, 1.32, .15), sea, S, .8)
				soft(Vector3(0, 1.35, -.38), Vector3(2.56, .07, .2), worktop, S, .7))

func _host_and_desserts() -> void:
	piece("Host desk", func() -> void:
		wall(Vector3(-33.3, FLOOR, 37.6))
		plain(Vector3(0, .05, 0), Vector3(1.16, .1, .44), stone)
		soft(Vector3(0, .57, 0), Vector3(1.26, .98, .52), sea, S, .4)
		soft(Vector3(0, .57, .25), Vector3(1.0, .74, .05), sea_light, S, .7)
		wall_plate(Vector3(0, .6, .27), .46, cobalt)
		puff(Vector3(0, 1.1, 0), Vector3(1.4, .09, .68), worktop, S, .7))
	piece("Dessert counter", func() -> void:
		wall(Vector3(-36.4, FLOOR, 26.65))
		cupboards(-1.0, 1.0, .7, 3, .9, 0.0, false))
	# The menu table by the window in the room's own wood.
	var menu: Node = room.get_node("Menu table/Table")
	var dark := {}
	for view in menu.find_children("*", "MeshInstance3D", true, false):
		for s in view.mesh.get_surface_count():
			for tone in view.mesh.surface_get_arrays(s)[Mesh.ARRAY_COLOR]:
				dark[(tone as Color).to_html(false)] = true
	print("EAT menu table colours: ", dark.keys())
	var map := {}
	for tone: String in dark:
		var c := Color(tone)
		map[tone] = wood if c.get_luminance() < .12 else worktop if c.s > .3 else tone
	tint(menu.find_children("*", "MeshInstance3D", true, false), map)

## Three olive trees in terracotta pots.
func _green() -> void:
	var sage := Palette.LEAF_DARK.lerp(Palette.STONE, .38)
	piece("Olive trees", func() -> void:
		for x in [-34.4, -39.6, -51.0]:
			wall(Vector3(x, FLOOR, 41.0))
			pot(Vector3.ZERO, .66, .56, clay, 16)
			pipe([Vector3(0, .45, 0), Vector3(.03, .9, 0), Vector3(-.03, 1.45, .0)], .05, wood, 7)
			pipe([Vector3(.02, .95, 0), Vector3(.16, 1.45, .02)], .035, wood, 6)
			var k := 0
			for p in [[-.24, 1.5, -.12, .5], [.26, 1.52, -.1, .5], [.0, 1.44, -.26, .46], [-.14, 1.82, .02, .5], [.17, 1.86, -.06, .48], [.0, 2.1, -.04, .42]]:
				ball(Vector3(p[0], p[1], p[2]), Vector3(p[3], p[3] * .82, p[3]), hexm(sage, Palette.LEAF, [.0, .18, .32][k % 3]), 9)
				k += 1
			if x != -34.4:
				ball(Vector3(-.22, 1.6, .0), Vector3(.5, .4, .5), hexm(sage, Palette.LEAF, .1), 9))
	for node in words("plant", zone(-35, -34, 1, 2, 40, 42)):
		dress(node, drawn("olive leaves", func() -> void:
			frame = Transform3D.IDENTITY
			ball(Vector3.ZERO, Vector3(.52, .42, .52), hexm(sage, Palette.LEAF, .1), 9)))

func _lights() -> void:
	piece("Dining lamps", func() -> void:
		for p in [[-40.6, 30.7], [-29.2, 36.4], [-37.0, 37.2], [-45.0, 38.6]]:
			wall(Vector3(p[0], 4.62, p[1]))
			pipe([Vector3(0, 1.8, 0), Vector3(0, .5, 0)], .022, brass, 6)
			turn(Vector3(0, .12, 0), [Vector2(0, 0), Vector2(.08, .03), Vector2(.05, .12), Vector2(.03, .4)], brass, 10)
			for k in 6:
				var a := k * TAU / 6
				var out := Vector3(cos(a), 0, sin(a))
				pipe([Vector3(0, .2, 0), out * .3 + Vector3(0, .07, 0), out * .52 + Vector3(0, .1, 0), out * .56 + Vector3(0, .2, 0)], .02, brass, 5)
				turn(out * .56 + Vector3(0, .2, 0), [Vector2(.05, 0), Vector2(.13, .1), Vector2(.15, .22), Vector2(.13, .22), Vector2(0, .1)], cream, 10)
				ball(out * .56 + Vector3(0, .38, 0), Vector3(.17, .15, .17), hexm(Palette.SUN, Palette.CREAM, .74), 7))
	piece("Dining wall lamps", func() -> void:
		for p in [[-47.05, 26.3, 0, 1], [-38.0, 26.3, 0, 1], [-33.3, 41.7, 0, -1], [-40.7, 41.7, 0, -1], [-51.7, 28.0, 1, 0], [-51.7, 32.2, 1, 0], [-22.3, 38.8, -1, 0], [-22.3, 35.6, -1, 0]]:
			wall(Vector3(p[0], 2.7, p[1]), Vector2(p[2], p[3]))
			wall_lamp(Vector3.ZERO, cream))
	glow(Vector3(-28.5, 2.9, 29.2), 1.0, 6.0)
	glow(Vector3(-24.4, 2.4, 37.6), .7, 5.0)

## The street door: a cream stone arch and a sea-green awning instead of black blocks and boards;
## black pots, chairs and parasols turn terracotta and sea green.
func _front(game) -> void:
	var porch := zone(-41.2, -32.8, -.2, 6.0, 41.95, 43.9)
	cut([
		[["1f1c19"], [zone(-39.3, -34.7, 2.9, 3.6, 42.0, 43.9), zone(-39.3, -34.7, 5.0, 6.0, 42.0, 42.6)]],
		[["4a2f1e"], [porch]],
		[["1f1c19"], [zone(-34.7, -33.9, -.05, .8, 42.3, 43.2), zone(-40.1, -39.3, -.05, .8, 42.3, 43.2)]],
		[["1f1c19", "f2e6cf"], [zone(-49, -25, 2.1, 2.5, 42.3, 44.7)]],
		[["b97e4a"], [zone(-49, -25, 2.25, 2.5, 43.3, 43.7), zone(-39.4, -34.6, 5.0, 5.9, 42.0, 42.5), zone(-39.2, -34.8, .8, 1.6, 42.2, 42.5)]],
	])
	repaint({"1f1c19": hexm(Color(sea), Palette.INK, .12)}, zone(-49.5, -23.4, -.05, 2.3, 42.85, 44.9))
	lighten(zone(-52, -22, -.2, .66, 41.95, 42.45), Color(hexm(Palette.STONE, Palette.TRIM, .1)))
	repaint({"1f1c19": clay}, zone(-49.5, -23.4, .2, .6, 42.24, 42.8))
	for node in single(town.get_node("Map facades/FINE DINING"), zone(-40.2, -33.8, .5, 2, 42.3, 43.2), ["3f6b3a"]):
		node.mesh = null
	for node in single(town.get_node("Map facades/FINE DINING"), zone(-49, -25, 0, 1, 43.3, 43.7), ["1f1c1a"]):
		node.material_override = game.material_for(Color(hexm(Color(sea), Palette.INK, .12)))
	outside("Porch", func() -> void:
		wall(Vector3(-37, 0, 42.0))
		# Stone jambs and lintel round the door, an arch with a keystone over it.
		for x in [-2.0, 2.0]:
			soft(Vector3(x, 1.7, .12), Vector3(.42, 3.4, .26), stone, S, .3)
		arch_board(Vector3.ZERO, 1.8, 3.4, 4.75, .06, cream, .0)
		arch_frame(Vector3(0, 3.5, 0), 1.62, .0, .3, .0, .2, stone, 12)
		soft(Vector3(0, 5.27, .14), Vector3(.34, .46, .26), cream, S, .5)
		# Name board in sea green with a wooden edge.
		puff(Vector3(0, 5.45, .29), Vector3(4.7, .86, .1), worktop, S, .5)
		puff(Vector3(0, 5.45, .33), Vector3(4.46, .64, .08), hexm(Color(sea), Palette.INK, .45), S, .5)
		awning(Vector3.ZERO, 2.2, 3.12, .62, 1.6, sea, cream)
		# Round trees in terracotta pots beside the door.
		for x in [-2.7, 2.7]:
			var at := Vector3(x, 0, .75)
			pot(at, .74, .62, clay, 16)
			pipe([at + Vector3(0, .5, 0), at + Vector3(0, 1.1, 0)], .05, wood, 6)
			for p in [[0, 1.2, 0, .78], [.17, 1.05, .15, .5], [-.18, 1.08, .12, .5], [0, 1.68, 0, .56]]:
				ball(at + Vector3(p[0], p[1], p[2]), Vector3(p[3], p[3] * .9, p[3]), hexm(Palette.LEAF_DARK, Palette.LEAF, .1 + p[2]), 10))
	outside("Parasols", func() -> void:
		for x in [-32.4, -26.7, -41.6, -47.3]:
			wall(Vector3(x, 2.16, 43.5))
			for k in 8:
				var a := k * TAU / 8
				var b := (k + 1) * TAU / 8
				var tone: String = sea if k % 2 == 0 else cream
				var p := Vector3(cos(a) * 1.05, 0, sin(a) * 1.05)
				var q := Vector3(cos(b) * 1.05, 0, sin(b) * 1.05)
				var up := (p + q).normalized() * .5 + Vector3.UP
				_quad([Vector3(0, .46, 0), p, q], up.normalized(), tone)
				_quad([Vector3(0, .4, 0), p, q], -up.normalized(), cream)
				_quad([p, q, q + Vector3(0, -.15, 0), p + Vector3(0, -.15, 0)], (p + q).normalized(), tone)
				_quad([p, q, q + Vector3(0, -.15, 0), p + Vector3(0, -.15, 0)], -(p + q).normalized(), tone)
			ball(Vector3(0, .5, 0), Vector3(.1, .12, .1), brass, 7))
