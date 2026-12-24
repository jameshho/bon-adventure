extends "res://scripts/characters/small_clay.gd"
## The clay cat (24 Dec 2026): an orange tabby with soft stripes, a cream muzzle, chest and paws,
## pointed ears with pink inside and a long tail curling up. Shapes, colours and bones only;
## small_clay.gd explains the units and does the rest.

const GINGER := Color("ea9a50")
const TABBY := Color("cc7031")
const CREAM_CLAY := Color("fbe8cc")
const EAR_ROSE := Color("ee9f8e")
const NOSE_PINK := Color("dc7a70")
const WHISKER_CREAM := Color("fff4e2")
const FRONT_Z := 23.0
const BACK_Z := 26.0
var _tail_line := smooth([W(78, 100), W(108, 108), W(132, 130), W(141, 160), W(133, 188), W(114, 201), W(97, 192)])
var _hollows := []


func _init() -> void:
	top = 232.0
	crease = Color("8c4a22")
	eye_at = Vector2(159, 27)
	eye_from = Vector3(1, 0, -0.12)
	eye_size = Vector2(12.0, 13.0)
	eye_iris = Color("93a03c")
	eye_pupil = 0.87


func animal() -> String: return "cat"
func title() -> String: return "Cat"


func _shape() -> void:
	_hollows.clear()
	# Ears first, so their hollows never bite into the head.
	for side in [-1.0, 1.0]:
		var open := Vector3(-0.9, 0.12, side * 0.42).normalized()
		var tall := Vector3(0.05, 0.94, side * 0.3)
		var base := W(-72, 184, side * 36)
		leaf(base, open, tall, 41.0, 25.0, 6.5, 0.48)
		_hollows.append(leaf(base + open * 9.0 + Vector3(0, 3, 0), open, tall, 32.0, 17.5, 3.5, 0.42, 0.0, true))
	# Head: wide and round, full cheeks, a short muzzle of two pads and a chin.
	ball(W(-80, 161), Vector3(52, 46, 62), 7.0)
	for side in [-1.0, 1.0]:
		ball(W(-88, 147, side * 32), Vector3(40, 32, 33), 14.0)
	ball(W(-124, 145), Vector3(16, 14, 20), 12.0)
	for side in [-1.0, 1.0]:
		ball(W(-130, 141, side * 9.5), Vector3(13, 11.5, 13), 5.0)
	ball(W(-123, 131), Vector3(12, 9, 15), 9.0)
	# Body: chest, a softly rounded back, haunches.
	limb_through([W(-62, 138), W(-44, 104)], [34.0, 38.0], 12.0)
	ball(W(-36, 92), Vector3(38, 41, 38), 14.0)
	ball(W(12, 94), Vector3(62, 39, 40), 16.0)
	ball(W(56, 91), Vector3(40, 42, 42), 16.0)
	for side in [-1.0, 1.0]:
		limb_through([W(-40, 80, side * FRONT_Z), W(-42, 44, side * FRONT_Z), W(-42, 18, side * FRONT_Z)], [22.0, 17.5, 16.0], 14.0)
		paw(W(-48, 12, side * FRONT_Z), Vector3(23, 12.5, 18))
		ball(W(58, 74, side * BACK_Z), Vector3(34, 36, 21), 14.0)
		limb_through([W(66, 56, side * BACK_Z), W(70, 36, side * BACK_Z), W(66, 18, side * BACK_Z)], [21.0, 17.5, 16.0], 10.0)
		paw(W(59, 12, side * BACK_Z), Vector3(24, 12.5, 18))
	rope(_tail_line, [15.0, 13.5, 13.0, 13.5, 13.0, 11.5], 16.0)


## A tapering stripe across the back at x, wide on the spine and gone down the side.
func _band(p: Vector3, x: float, wide: float, low: float, high: float, lean := 0.0) -> float:
	var up := clampf((p.y - low) / (high - low), 0.0, 1.0)
	return absf(p.x - x - lean * (1.0 - up)) - wide * sqrt(up) + (0.0 if p.y > low else 4.0)


func paint(p: Vector3, _n: Vector3) -> Color:
	var on_tail := along(p + Vector3(X0, 0, 0), _tail_line)
	var tail: bool = on_tail[0] < 17.0 and on_tail[1] > 16.0
	var z := absf(p.z)
	var dark := 0.0
	if tail:
		for ring in [38.0, 68.0, 98.0, 128.0]:
			dark = maxf(dark, inside(absf(on_tail[1] - ring) - 7.0, 3.0))
		dark = maxf(dark, inside(153.0 - on_tail[1], 3.0))
	elif p.x > -34.0 and p.y > 60.0:
		for s in [[-12.0, 7.5, 84.0], [16.0, 8.0, 78.0], [45.0, 8.0, 82.0], [72.0, 7.0, 88.0]]:
			dark = maxf(dark, inside(_band(p, s[0], s[1], s[2], 130.0, 10.0), 2.5))
	elif p.y > 120.0:
		# Three soft marks on the forehead and two on each cheek.
		if p.x < -52.0:
			dark = inside(z - 4.6 * sqrt(clampf((p.y - 176.0) / 16.0, 0.0, 1.0)) + (0.0 if p.y > 176.0 else 4.0), 2.0)
			dark = maxf(dark, inside(absf(z - 15.0 - (p.y - 180.0) * 0.12) - 4.2 * sqrt(clampf((p.y - 181.0) / 14.0, 0.0, 1.0)) + (0.0 if p.y > 181.0 else 4.0), 2.0))
		for s in [153.0, 138.0]:
			var out := clampf((z - 46.0) / 12.0, 0.0, 1.0)
			dark = maxf(dark, inside(absf(p.y - s - (z - 50.0) * 0.15) - 4.0 * sqrt(out) + (0.0 if z > 46.0 else 4.0), 2.0))
	elif z > 20.0 and p.y > 28.0:
		# Two bands on the outside of each leg.
		for y in [44.0, 60.0]:
			dark = maxf(dark, inside(absf(p.y - y) - 4.0 * sqrt(clampf((z - 27.0) / 9.0, 0.0, 1.0)) + (0.0 if z > 27.0 else 4.0), 2.0))
	var c := GINGER.lerp(TABBY, dark)
	if tail: return c
	# Cream: muzzle and chin, chest, belly, socks.
	var cream := inside(egg(p, Vector3(-130, 138, 0), Vector3(30, 20, 28)), 2.0)
	cream = maxf(cream, inside(egg(p, Vector3(-128, 154, 0), Vector3(24, 17, 10)), 2.0))
	cream = maxf(cream, inside(egg(p, Vector3(-78, 98, 0), Vector3(34, 38, 25)), 3.0))
	cream = maxf(cream, inside(egg(p, Vector3(8, 46, 0), Vector3(66, 20, 24)), 4.0))
	cream = maxf(cream, inside(p.y - 24.0 - 1.5 * sin(p.x * 0.2), 2.5))
	c = c.lerp(CREAM_CLAY, cream)
	for h in _hollows:
		c = c.lerp(EAR_ROSE, inside(_dist(h, p + Vector3(X0, 0, 0)) - 0.6, 1.6))
	return c


func face(g) -> void:
	nose(g, 149.5, Vector3(4.5, 5.0, 7.5), NOSE_PINK, 0.5)
	g.color = mouth_line
	line(g, [[145.0, 0.0], [141.0, 0.0], [137.5, 0.0]], 0.8)
	for side in [-1.0, 1.0]:
		line(g, [[137.5, 0.0], [134.5, side * 4.0], [133.6, side * 9.0], [135.0, side * 14.0], [138.0, side * 18.0]], 0.85)
	g.color = WHISKER_CREAM
	for side in [-1.0, 1.0]:
		for w in [[145.0, 6.0], [139.5, -3.0]]:
			var root: Vector3 = front(w[0], side * 21.0)[0]
			var end := Vector3(5.0, w[1], side * 36.0)
			g.loft([root - end * 0.05, root + end * 0.5 + Vector3(0, 1.5, 0), root + end], [Vector2(0.95, 0.95), Vector2(0.8, 0.8), Vector2(0.35, 0.35)], Vector3.UP, 5)


func rig() -> Dictionary:
	var V := func(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)
	var bones := [
		["root", "", Vector3.ZERO, []],
		["body", "root", V.call(10, 92), [[V.call(-34, 94), V.call(58, 92), 40.0]]],
		["head", "body", V.call(-56, 138), [[V.call(-84, 158), V.call(-80, 160), 54.0], [V.call(-72, 184, 36), V.call(-72, 226, 48), 20.0], [V.call(-72, 184, -36), V.call(-72, 226, -48), 20.0]]],
		["tail", "body", V.call(88, 105), [[V.call(98, 107), V.call(126, 122), 13.0]]],
		["tail2", "tail", V.call(134, 132), [[V.call(139, 146), V.call(141, 164), 13.0]]],
		["tail3", "tail2", V.call(142, 164), [[V.call(134, 187), V.call(100, 194), 13.0]]],
	]
	for l in [["leg_fl", -41.0, FRONT_Z], ["leg_fr", -41.0, -FRONT_Z], ["leg_bl", 64.0, BACK_Z], ["leg_br", 64.0, -BACK_Z]]:
		bones.append([l[0], "root", V.call(l[1], 74, l[2]), [[V.call(l[1], 46, l[2]), V.call(l[1], 14, l[2]), 18.0]]])
	return {"bones": bones, "settings": {
		"leg_phase": PackedFloat32Array([0.25, 0.75, 0.0, 0.5]), "leg_length": 74.0 * unit(), "swing_deg": 22.0,
		"keep_feet_down": true, "foot_reach": 20.0 * unit(), "lift": 9.0 * unit(), "bob": 3.0 * unit(), "roll_deg": 2.0, "nod_deg": 2.0,
		"tail_deg": 9.0, "wag_speed": Vector2(1.4, 3.5), "tail_chain": PackedStringArray(["tail2", "tail3"]), "tail_lag": 0.9,
		"tail_axis": Vector3(0, 0.45, 1), "ear_deg": 0.0, "head_turn_deg": 28.0}}
