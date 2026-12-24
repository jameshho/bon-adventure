extends "res://scripts/buildings/homes_kit.gd"
## The barn and the hen house redrawn inside (23 Dec 2026, user: "all the interiors actually need a upgrade
## for consistency and better looks"; docs/evidence/homes-looks-20261223). Used once by the barn step
## `soft_rooms`. Town coordinates; the barn floor is .16, the hen house's .15.
const F := .16
var board := Palette.WOOD.lerp(Palette.CREAM, .5)
var board_hex := board.to_html(false)
var groove := board.lerp(Palette.WOOD_DARK, .3).to_html(false)
var oak := hexm(Palette.WOOD, Palette.CREAM, .22)
var oak_dark := hexm(Palette.WOOD, Palette.WOOD_DARK, .35)
var barn_red := hexm(Palette.TERRACOTTA, Palette.CORAL, .25)
var straw := hexm(Palette.SUN, Palette.WOOD, .3)
var straw_light := hexm(Palette.SUN, Palette.CREAM, .45)
var cream_board := Palette.WALL_CREAM.lerp(Palette.WOOD, .1)
var sage := hexm(Palette.accent("meadow", 0).lerp(Palette.STONE, .4), Palette.INK_SOFT, .15)
var sky := hexm(Palette.accent("sky", 0).lerp(Palette.STONE, .2), Palette.INK_SOFT, .2)

func build(the_town: Node3D, main) -> void:
	start(the_town, main, the_town.get_node("RelocatedSites/Barn") if the_town.has_node("RelocatedSites/Barn") else the_town.get_node("Barn"), "Soft barn")
	barn_walls()
	bales()
	tools()
	hen_house()
	slim()
	done("BARN soft rooms")

## Honey boards on the inside; the red stays outside, where it belongs.
func barn_walls() -> void:
	piece("Barn boards", func() -> void:
		for g in [[75.64, 1.0], [84.36, -1.0]]:
			wall(Vector3(66, 0, g[0]), Vector2(0, g[1]))
			flat([Vector2(-5.87, 5.98), Vector2(5.87, 5.98), Vector2(4.24, 8.55), Vector2(0, 10.32), Vector2(-4.24, 8.55)], .012, board_hex)
			for k in range(1, 21):
				var x := -5.87 + 11.74 * k / 21.0
				var high := lerpf(10.32, 8.55, absf(x) / 4.24) if absf(x) < 4.24 else lerpf(8.55, 5.98, (absf(x) - 4.24) / 1.63)
				panel(x - .011, 5.98, x + .011, high, .016, groove)
			plain(Vector3(0, 5.98, .05), Vector3(11.7, .22, .1), oak)
		var walls := [[Vector3(71.87, F, 80), Vector2(-1, 0), 4.37, []], [Vector3(60.13, F, 80), Vector2(1, 0), 4.37, []],
			[Vector3(66, F, 75.63), Vector2(0, 1), 5.87, []], [Vector3(66, F, 84.37), Vector2(0, -1), 5.87, [1.7, 3.84]]]
		for w in walls:
			wall(w[0], w[1])
			var l: float = w[2]
			var top := 5.84
			if w[3].is_empty(): panel(-l, 0, l, top, .012, board_hex)
			else:
				panel(-l, 0, -w[3][0], top, .012, board_hex)
				panel(w[3][0], 0, l, top, .012, board_hex)
				panel(-w[3][0], w[3][1], w[3][0], top, .012, board_hex)
			var n := int(l * 2 / .55)
			for k in range(1, n):
				var x := -l + l * 2 * k / n
				var low: float = 0.0 if w[3].is_empty() or absf(x) > w[3][0] else w[3][1]
				panel(x - .011, low, x + .011, top, .016, groove)
			# A rail and skirting tie the boards together.
			for run in ([[-l, l]] if w[3].is_empty() else [[-l, -w[3][0] - .1], [w[3][0] + .1, l]]):
				plain(Vector3((run[0] + run[1]) * .5, .13, .03), Vector3(run[1] - run[0], .26, .06), oak))

## Bales with rounded edges, two bands of twine and loose straw instead of flat yellow boxes.
func bales() -> void:
	for node in part.find_children("Hay bale*", "Node3D", true, false):
		if String(node.name).begins_with("Hay bales") or views(node).size() < 2: continue
		_bale_at(node)
	var coop_bale := part.find_child("Coop hay bale", true, false) as Node3D
	if coop_bale != null:
		for twine in part.find_children("*", "Node3D", true, false):
			if String(twine.name).begins_with("Coop hay twine"):
				var box := boxed(twine)
				for other in twine.get_parent().get_children():
					if other is Node3D and other != twine and not views(other).is_empty() and boxed(other).size.is_equal_approx(box.size) and boxed(other).position.distance_to(box.position) < .8: strip(other)
				strip(twine)
		_bale_at(coop_bale)
	piece("Loose straw", func() -> void:
		frame = Transform3D.IDENTITY
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for spec in [[Vector3(69.3, F, 78.4), 1.1, 26], [Vector3(61.5, F, 82.9), .9, 20], [Vector3(69.4, 3.0, 77.9), .8, 14]]:
			for k in spec[2]:
				var a := rng.randf() * TAU
				var r: float = sqrt(rng.randf()) * spec[1]
				var at: Vector3 = spec[0] + Vector3(cos(a) * r, .008 + rng.randf() * .012, sin(a) * r * .7)
				var t := rng.randf() * PI
				var d := Vector3(cos(t), 0, sin(t)) * rng.randf_range(.09, .17)
				var side := Vector3(-d.z, 0, d.x).normalized() * .012
				_quad([at - d - side, at + d - side, at + d + side, at - d + side], Vector3.UP, [straw, straw_light][k % 2]))

func _bale_at(node: Node3D) -> void:
	var box := boxed(node)
	var along_x := box.size.x > box.size.z
	var c := box.get_center()
	copy_at(node, "Soft bale", Transform3D(Basis.IDENTITY if along_x else Basis(Vector3.UP, PI * .5), Vector3(c.x, box.position.y + .01, c.z)), func() -> void:
		puff(Vector3(0, .275, 0), Vector3(1.3, .55, .7), straw, S, .32)
		for x in [-.35, .35]: soft(Vector3(x, .275, 0), Vector3(.05, .57, .72), oak_dark, S, .6)
		var rng := RandomNumberGenerator.new()
		rng.seed = 3
		for s in [-1.0, 1.0]:
			for k in 9:
				var x := rng.randf_range(-.55, .55)
				var y := rng.randf_range(.1, .46)
				var d := Vector3(rng.randf_range(.07, .13), rng.randf_range(-.025, .025), 0)
				var z: float = s * .354
				_quad([Vector3(x, y, z) - d, Vector3(x, y - .012, z) + d, Vector3(x, y + .012, z) + d], Vector3(0, 0, s), straw_light)
		for k in 8:
			var x := rng.randf_range(-.5, .5)
			var z := rng.randf_range(-.24, .24)
			_quad([Vector3(x - .1, .554, z), Vector3(x + .1, .554, z - .012), Vector3(x + .1, .554, z + .012)], Vector3.UP, straw_light)
		for s in [-1.0, 1.0]:
			for k in 6:
				var y := .1 + k * .07
				_quad([Vector3(s * .654, y, -.24 + .06 * (k % 3)), Vector3(s * .654, y + .016, .1 + .05 * (k % 2)), Vector3(s * .654, y - .01, .1 + .05 * (k % 2))], Vector3(s, 0, 0), straw_light))

func tools() -> void:
	var barrow := part.find_child("Wheelbarrow", true, false) as Node3D
	if barrow != null: print("  barrow ", retint(barrow, {"e0625e": Color(sage), "c94f4b": Color(sage)}))
	var shelf := part.find_child("Barn shelf", true, false) as Node3D
	if shelf != null:
		redraw(shelf, func() -> void:
			wall(Vector3(63.1, F, 75.65), Vector2(0, 1))
			plain(Vector3(0, .75, .02), Vector3(1.8, 1.48, .03), board_hex)
			for x in [-.89, .89]: soft(Vector3(x, .75, .26), Vector3(.08, 1.5, .5), oak, S, .5)
			for y in [.12, .745]: plain(Vector3(0, y, .26), Vector3(1.74, .06, .5), oak)
			puff(Vector3(0, 1.465, .26), Vector3(1.92, .07, .56), oak, S, .7)
			for k in 3:
				var x := -.56 + k * .56
				soft(Vector3(x, .3, .28), Vector3(.48, .3, .4), hexm(Palette.STONE, Palette.WOOD, .35), S, .6)
				plain(Vector3(x, .36, .485), Vector3(.14, .04, .012), oak_dark)
				panel(x - .1, .22, x + .1, .3, .484, white)
			for k in 4:
				var x := -.62 + k * .3
				disc(Vector3(x, .91, .26), Vector3(.2, .26, .2), [sage, barn_red, sky, straw][k], 9)
				disc(Vector3(x, 1.06, .26), Vector3(.17, .05, .17), oak_dark, 9)
			disc(Vector3(.64, .89, .26), Vector3(.32, .2, .32), barn_red, 10, 1.2))

## Whitewashed boards, sage nest boxes with straw cushions, straw beds instead of flat gold discs.
func hen_house() -> void:
	var coop: Node3D = part.find_child("Coop", true, false)
	piece("Hen house boards", func() -> void:
		var walls := [[Vector3(89.38, .12, 76.4), Vector2(-1, 0), 2.88, []], [Vector3(85.3, .12, 73.52), Vector2(0, 1), 4.08, []],
			[Vector3(85.3, .12, 79.28), Vector2(0, -1), 4.08, []], [Vector3(81.22, .12, 76.4), Vector2(1, 0), 2.88, [-1.2, 1.2, 3.12]]]
		var line_tint := cream_board.lerp(Palette.STONE, .7).to_html(false)
		for g in [[89.37, -1.0], [81.23, 1.0]]:
			wall(Vector3(g[0], 0, 76.4), Vector2(g[1], 0))
			flat([Vector2(-2.88, 3.56), Vector2(2.88, 3.56), Vector2(0, 5.12)], .006, cream_board.to_html(false))
			for k in range(1, 10):
				var x := -2.88 + .576 * k
				panel(x - .009, 3.56, x + .009, 5.12 - absf(x) * 1.56 / 2.88, .008, line_tint)
		for w in walls:
			wall(w[0], w[1])
			var l: float = w[2]
			var tint := cream_board.to_html(false)
			if w[3].is_empty(): panel(-l, 1.2, l, 3.46, .006, tint)
			else:
				panel(-l, .03, -w[3][1], 3.46, .006, tint)
				panel(w[3][1], .03, l, 3.46, .006, tint)
				panel(-w[3][1], w[3][2], w[3][1], 3.46, .006, tint)
			var n := int(l * 2 / .6)
			for k in range(1, n):
				var x := -l + l * 2 * k / n
				if not w[3].is_empty() and absf(x) < w[3][1]: continue
				panel(x - .009, 1.2 if w[3].is_empty() else .03, x + .009, 3.46, .008, line_tint))
	print("  nest boxes ", retint(coop, {"b8463a": Color(sage), "b9463a": Color(sage)}, ["Nest box"]))
	for node in coop.get_children():
		if not node is Node3D or node.get_child_count() == 0: continue
		var box := boxed(node)
		if box.size == Vector3.ZERO: continue
		# Dividers without a name of their own.
		if box.position.x > 88.5 and box.position.y > .7 and box.end.y < 1.6: retint(node, {"b8463a": Color(sage), "b9463a": Color(sage)})
	print("  straw ", retint(part, {"e3c46a": Color(straw_light)}))
	# Loose straw round the beds and a soft edge on every nest.
	piece("Straw edges", func() -> void:
		frame = Transform3D.IDENTITY
		var rng := RandomNumberGenerator.new()
		rng.seed = 9
		for node in part.find_children("*", "Node3D", true, false):
			var title := String(node.name)
			if not (title.begins_with("Coop floor straw") or title.begins_with("@Node3D")) or not node.get_parent() == coop: continue
			var box := boxed(node)
			if box.size.y > .02 or box.size.x < .8: continue
			var c := box.get_center()
			for k in 16:
				var a := TAU * k / 16.0 + rng.randf() * .3
				var at := Vector3(c.x + cos(a) * box.size.x * .48, box.end.y + .006, c.z + sin(a) * box.size.z * .48)
				var t := a + rng.randf_range(-.9, .9)
				var d := Vector3(cos(t), 0, sin(t)) * rng.randf_range(.1, .2)
				var side := Vector3(-d.z, 0, d.x).normalized() * .02
				_quad([at - d * .5 - side, at + d, at - d * .5 + side], Vector3.UP, [straw, straw_light][k % 2]))
	var waterer := {"8fb7c9": Color(sky), "6f9fb5": Color(hexm(Color(sky), Palette.INK_SOFT, .3)), "9aa4ab": Color(barn_red), "5b6670": Color(hexm(Color(barn_red), Palette.WOOD_DARK, .3)), "a8a39a": Color(oak)}
	print("  feeder and water ", retint(coop, waterer, ["Hen waterer", "Hen feeder"]))
	# Some sixty small boxes of the hen house as one mesh; its door stays its own.
	var doors := []
	for node in coop.get_children():
		if String(node.name).to_lower().contains("door") and not node.has_meta("door_state"):
			node.set_meta("door_state", true)
			doors.append(node)
	gather(coop)
	for node in doors: node.remove_meta("door_state")
	for title in ["Egg crate", "Egg table", "Egg sign"]: gather(part.find_child(title, true, false))
	for title in ["Tool rack", "Barn crate", "Barn ladder", "Pendant"]:
		for node in part.find_children(title + "*", "Node3D", true, false):
			if not node is MeshInstance3D and views(node).size() > 3: gather(node)
