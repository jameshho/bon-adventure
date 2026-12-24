extends "res://scripts/buildings/shop_fitout.gd"
## The electronics shop (23 Dec 2026, docs/evidence/shops-20261223): the big television hangs in a
## slatted timber home-cinema wall, the appliances stand in a small tiled kitchen, the islands are
## fluted with thick oak tops and the checkered floor is calm oak. Products are untouched.
## Room: x 125.4..140.6, z 131.34..142.65, floor .085, ceiling 5.22.
const F := .085
const N := Vector2(0, 1)
const SOUTH := Vector2(0, -1)
const W := Vector2(1, 0)
const E := Vector2(-1, 0)
## x0, x1, z0, z1, side the riser stands on (-1 = -z).
const ISLANDS := [[128.1, 131.0, 133.85, 134.95, -1.0], [133.0, 135.6, 133.85, 134.95, -1.0], [128.1, 131.0, 139.05, 140.15, 1.0], [133.0, 135.9, 139.05, 140.15, 1.0]]
var mist := hexm(Palette.accent("sky", 1), Palette.WALL_CREAM, .62)
var deep := hexm(Palette.accent("sky", 2), Palette.accent("teal", 2), .35)

func build(the_town: Node3D, game) -> void:
	open(the_town, game, "Buildings/ElectronicsStore", "Buildings/ElectronicsStore/Interior", "Studio", Vector3(125.4, F, 131.34), Vector3(140.6, 5.22, 142.65))
	var cab := "fbf3e2,b97d47,a9d6ed,3d91cf,c9b596"
	var zones := [
		[125.3, .083, 131.3, 140.65, .125, 142.7, "eadcc1,f6e5c5,a9d6ed,3d91cf,2a69a2"],   # checker, aisle carpet, mat
		[125.38, .08, 131.3, 140.65, .22, 131.39, "b97d47"], [125.38, .08, 142.62, 140.65, .22, 142.7, "b97d47"], [140.55, .08, 131.3, 140.65, .22, 142.7, "b97d47"],
		[125.38, 3.8, 131.3, 140.65, 4.1, 131.39, "3d91cf"], [125.38, 3.8, 142.62, 140.65, 4.1, 142.7, "3d91cf"], [140.55, 3.8, 131.3, 140.65, 4.1, 142.7, "3d91cf"], [125.38, 3.8, 131.3, 125.44, 4.1, 142.7, "3d91cf"],
		[125.3, 5.21, 131.3, 140.7, 5.25, 142.7, "fbf3e2"],
		[127.9, 4.3, 133.9, 137.8, 5.3, 140.2, ""],                                       # lamps
		[140.54, .08, 135.35, 140.61, 3.45, 140.45, "a9d6ed"],                              # cinema panel
		[139.9, .08, 135.7, 140.6, .505, 140.1, cab],
		[139.95, .08, 131.35, 140.62, .958, 134.45, cab],
		[140.25, 1.67, 131.4, 140.62, 1.73, 134.4, "b97d47"], [140.25, 2.27, 131.4, 140.62, 2.33, 134.4, "b97d47"],
		[125.45, .08, 142.61, 128.45, 3.5, 142.67, "a9d6ed"], [137.8, .08, 142.61, 140.6, 3.65, 142.67, "2a69a2"],
		[125.6, .08, 141.98, 128.3, .505, 142.65, cab], [128.5, .08, 142.18, 130.7, .505, 142.65, cab],
		[131.6, .08, 142.1, 134.4, .925, 142.65, cab], [137.95, .08, 141.9, 140.4, .825, 142.65, cab],
		[131.5, 1.0, 142.6, 134.5, 2.7, 142.67, "3d91cf,fbf3e2"],                            # pegboard
		[125.45, .08, 131.36, 129.1, .155, 132.5, "c9b596"], [129.2, .08, 131.36, 130.7, 1.005, 132.2, cab],
		[131.45, .08, 131.34, 134.55, 2.05, 131.9, "fbf3e2,c9b596,b97d47"],
	]
	for i in ISLANDS:
		zones.append([i[0] - .05, .08, i[2] - .05, i[1] + .05, .993, i[3] + .05, cab])
		zones.append([i[0] - .05, .98, i[2] - .05, i[1] + .05, 1.245, i[3] + .05, "a9d6ed"])
	sweep(zones)
	_shell()
	_cinema()
	_kitchen()
	_islands()
	_cabinets()
	_signs()
	shut()

func _shell() -> void:
	ground("Studio floor", func() -> void:
		planks(lo.x, hi.x, lo.z, hi.z, F + .008, hexm(Palette.WOOD, Palette.CREAM, .56), .75, 4.6)
		frame = Transform3D(Basis.IDENTITY, Vector3(132.2, F + .012, 137))
		rug(12.6, 2.1, deep, tone(mist, cream, .25))
		frame = Transform3D(Basis.IDENTITY, Vector3(137.35, F + .012, 133.3))
		rug(1.7, 2.7, deep, tone(mist, cream, .25), true))
	ceiling(cream)
	beams([128.4, 132.8, 137.2], false)
	piece("Studio walls", func() -> void:
		wall(Vector3(lo.x, F, lo.z), N)
		boards(9.15, 15.2, 1.05, mist)
		wall(Vector3(hi.x, F, hi.z), SOUTH)
		boards(2.8, 15.2, 1.05, mist)
		wall(Vector3(lo.x, F, 135.1), W)
		boards(0, 3.75, 1.05, mist)
		wall(Vector3(lo.x, F, hi.z), W)
		boards(0, 3.75, 1.05, mist)
		wall(Vector3(hi.x, F, lo.z), E)
		boards(0, 4.0, 1.05, mist, tone(cream, mist, .4), 5.1)
		boards(9.1, 11.3, 1.05, mist, tone(cream, mist, .4), 5.1)
		# A white cornice all round, frames and roller blinds on the side windows.
		for side in [[N, lo.z, lo.x], [SOUTH, hi.z, hi.x]]:
			wall(Vector3(side[2], F, side[1]), side[0])
			rail(0, 15.2, 5.04, .16, 0, .14, white)
			for x in [129.61, 136.39]:
				wall(Vector3(x, 0, side[1]), side[0])
				for e in [[-1.13, 2.87, .12, 1.75], [1.13, 2.87, .12, 1.75], [0, 3.72, 2.4, .12]]:
					raised(e[0], e[1], 0, e[2], e[3], .06, white, .03)
				rail(-1.22, 1.22, 2.05, .08, 0, .15, worktop, true)
				rail(-1.08, 1.08, 3.44, .44, .02, .03, tone(deep, cream, .55), true)
				rail(-1.08, 1.08, 3.21, .035, .02, .045, white, true)
		wall(Vector3(hi.x, F, lo.z), E)
		rail(0, 11.3, 5.04, .16, 0, .14, white))
	piece("Studio lamps", func() -> void:
		for x in [128.4, 132.8, 137.2]:
			for z in [134.4, 139.6]:
				frame = Transform3D(Basis.IDENTITY, Vector3(x, 4.08, z))
				hung_lamp(Vector3(.72, 1.0, .72), 0, deep))

## Fluted timber round the big screen, a warm strip of light, a long rounded media unit.
func _cinema() -> void:
	piece("Cinema wall", func() -> void:
		wall(Vector3(hi.x, F, 137.9), E)
		var dark := hexm(Palette.WOOD_DARK, Palette.WOOD, .35)
		_rect(-2.6, 2.6, 0, 3.5, .012, dark)
		for k in 26:
			var x := -2.5 + k * .2
			var behind := absf(x) < 1.42
			for part in ([[.42, .98], [2.74, 3.42]] if behind else [[.42, 3.42]]):
				raised(x, (part[0] + part[1]) * .5, .012, .15, part[1] - part[0], .03, worktop, .035)
		for x in [-2.68, 2.68]:
			soft(Vector3(x, 1.78, .07), Vector3(.2, 3.56, .16), white, S, .5)
		soft(Vector3(0, 3.58, .1), Vector3(5.72, .16, .24), white, S, .5)
		rail(-2.56, 2.56, 3.46, .05, 0, .1, glow)
		# Media unit: thick oak shell, four fronts, brass knobs, a plinth.
		plain(Vector3(0, .05, .28), Vector3(4.0, .1, .5), dark)
		soft(Vector3(0, .235, .32), Vector3(4.3, .355, .64), white, S, .3)
		for k in 4:
			front((k - 1.5) * 1.05, .235, .635, .98, .27, tone(deep, cream, .12), deep))

func _kitchen() -> void:
	piece("Little kitchen", func() -> void:
		wall(Vector3(lo.x, F, lo.z), N)
		tiles(.08, 5.3, .06, 1.98, .03, .16)
		# Plinth under the big appliances.
		soft(Vector3(1.875, .03, .57), Vector3(3.55, .07, 1.08), worktop, S, .5)
		# Tall end panel, a long shelf with crockery over it all.
		soft(Vector3(5.36, 1.08, .24), Vector3(.1, 2.12, .5), white, S, .5)
		soft(Vector3(2.68, 2.03, .22), Vector3(5.4, .08, .46), worktop, S, .6)
		for x in [.3, 1.5, 2.75, 4.0]:
			raised(x, 1.9, .03, .07, .2, .2, brass, .02)
		# Microwave cupboard.
		_cabinet(3.85, 5.25, .75, .915, 2, sage, sage_light)
		_plates(Vector3(3.55, 2.07, .22), .3, 5)
		_bowls(Vector3(4.05, 2.07, .22), .26, sea_light)
		_bowls(Vector3(4.6, 2.07, .22), .28, clay)
		_jug(Vector3(5.05, 2.07, .22), cream)
		leafy(Vector3(3.05, 2.07, .22), .42, clay, 9))
	piece("Small appliance shelves", func() -> void:
		frame = Transform3D(Basis(Vector3.UP, PI), Vector3(133, F, 131.63))
		unit(Vector3(3.06, 1.94, .52), [.105, .635, 1.235], white, sage_light, worktop)
		frame = Transform3D(Basis.IDENTITY, Vector3(133, F + 1.94, 131.62))
		leafy(Vector3(-1.1, 0, 0), .55, clay, 11)
		_bowls(Vector3(-.35, 0, 0), .34, cobalt)
		_plates(Vector3(.3, 0, 0), .34, 6)
		_jug(Vector3(1.0, 0, 0), cream))

## Cupboards on the wall frame: plinth, body, thick top at `top`, `count` fronts.
func _cabinet(x0: float, x1: float, deep_by: float, top: float, count: int, tint: String, light: String) -> void:
	var mid := (x0 + x1) * .5
	var w := x1 - x0
	plain(Vector3(mid, .05, deep_by * .5 - .03), Vector3(w - .06, .1, deep_by - .06), tone(tint, iron, .3))
	plain(Vector3(mid, (top + .04) * .5, deep_by * .5), Vector3(w, top - .1, deep_by), tone(tint, cream, .1))
	soft(Vector3(mid, top - .03, deep_by * .5 + .015), Vector3(w + .07, .06, deep_by + .05), worktop, S, .7)
	var each := w / count
	var h := top - .19
	for k in count:
		front(x0 + each * (k + .5), .1 + h * .5 + .015, deep_by, each - .05, h, tint, light, (1.0 if k % 2 == 0 else -1.0) if h > .4 else 0.0)

func _islands() -> void:
	piece("Fluted islands", func() -> void:
		for i in ISLANDS:
			var w: float = i[1] - i[0]
			var d: float = i[3] - i[2]
			var c := Vector3((i[0] + i[1]) * .5, F, (i[2] + i[3]) * .5)
			frame = Transform3D(Basis.IDENTITY, c)
			plain(Vector3(0, .06, 0), Vector3(w - .16, .12, d - .16), deep)
			plain(Vector3(0, .48, 0), Vector3(w - .08, .74, d - .08), tone(white, stone, .12))
			soft(Vector3(0, .87, 0), Vector3(w + .1, .07, d + .1), worktop, S, .8)
			soft(Vector3(0, 1.03, i[4] * (d * .5 - .22)), Vector3(w - .3, .25, .36), tone(mist, white, .3), S, .4)
			for side in 4:
				var along := w if side % 2 == 0 else d
				var out := (d if side % 2 == 0 else w) * .5 - .04
				frame = Transform3D(Basis(Vector3.UP, side * PI / 2), c)
				var n := roundi((along - .1) / .2)
				for k in n:
					var x := -along * .5 + .05 + (along - .1) * (k + .5) / n
					_flute(x, (along - .1) / n * .47, .13, .83, out))

## Half a round rib: three faces.
func _flute(x: float, half: float, y0: float, y1: float, z: float) -> void:
	var rows := [Vector2(-half, 0), Vector2(-half * .5, .03), Vector2(half * .5, .03), Vector2(half, 0)]
	for k in 3:
		var a: Vector2 = rows[k]
		var b: Vector2 = rows[k + 1]
		_quad([Vector3(x + a.x, y0, z + a.y), Vector3(x + b.x, y0, z + b.y), Vector3(x + b.x, y1, z + b.y), Vector3(x + a.x, y1, z + a.y)], Vector3((k - 1) * .75, 0, .66).normalized(), white)

func _cabinets() -> void:
	piece("Studio cabinets", func() -> void:
		wall(Vector3(hi.x, F, hi.z), SOUTH)   # x runs towards -X
		_cabinet(12.35, 14.95, .6, .415, 3, sea, sea_light)
		_cabinet(9.95, 12.05, .42, .415, 2, sea, sea_light)
		_cabinet(6.25, 8.95, .48, .835, 4, sea, sea_light)
		_cabinet(.25, 2.6, .68, .735, 3, deep, tone(deep, cream, .18))
		# Television bay: a panel with a rounded top like the game corner's.
		_arch(Vector3(13.65, .42, .012), 1.42, 2.55, .75, tone(sea_light, cream, .25))
		# Pegboard in an oak frame.
		_rect(6.15, 9.05, .97, 2.57, .012, tone(cream, stone, .12))
		for e in [[7.6, .99, 3.0, .07], [7.6, 2.55, 3.0, .07], [6.13, 1.77, .07, 1.6], [9.07, 1.77, .07, 1.6]]:
			raised(e[0], e[1], .01, e[2], e[3], .05, worktop, .015)
		# Game corner: a deep blue arch with a light edge.
		_arch(Vector3(1.4, .0, .012), 1.36, 2.75, .85, worktop)
		_arch(Vector3(1.4, .0, .018), 1.29, 2.75, .78, deep)
		# Behind the till: counter, shelves on brass brackets.
		wall(Vector3(hi.x, F, lo.z), E)
		_cabinet(.04, 3.06, .55, .87, 4, deep, tone(deep, cream, .18))
		for y in [1.615, 2.215]:
			soft(Vector3(1.55, y - .01, .17), Vector3(3.0, .06, .34), worktop, S, .6)
			for x in [.35, 1.55, 2.75]:
				raised(x, y - .1, .01, .05, .14, .22, brass, .015))
	redo(room.get_node("Checkout counter"), "till", func(s: Vector3) -> void:
		var along := maxf(s.x, s.z)
		var d := minf(s.x, s.z)
		var turned_by := 0.0 if s.x > s.z else PI / 2
		frame = Transform3D(Basis(Vector3.UP, turned_by), Vector3.ZERO)
		plain(Vector3(0, .06, 0), Vector3(along - .12, .12, d - .14), deep)
		plain(Vector3(0, s.y * .5 + .03, 0), Vector3(along - .06, s.y - .14, d - .1), tone(white, stone, .12))
		soft(Vector3(0, s.y - .035, 0), Vector3(along + .04, .07, d + .04), worktop, S, .8)
		for side in 4:
			var a := along if side % 2 == 0 else d
			var out := (d - .1 if side % 2 == 0 else along - .06) * .5
			frame = Transform3D(Basis(Vector3.UP, turned_by + side * PI / 2), Vector3.ZERO)
			var n := roundi((a - .1) / .2)
			for k in n:
				_flute(-a * .5 + .05 + (a - .1) * (k + .5) / n, (a - .1) / n * .47, .13, s.y - .08, out))

func _signs() -> void:
	sweep([[125.5, 2.65, 142.5, 128.4, 3.4, 142.65, "2a69a2"], [125.5, 2.6, 131.36, 129.1, 3.35, 131.47, "2a69a2"]])
	piece("Studio signs", func() -> void:
		for label in room.find_children("*", "Label3D", true, false):
			if label.name in ["TELEVISIONS sign", "APPLIANCES sign"]:
				wall_sign(label, deep if str(label.name).begins_with("T") else sage, .06))
