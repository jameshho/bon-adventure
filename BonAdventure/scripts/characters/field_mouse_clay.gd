extends "res://scripts/characters/small_clay.gd"
## The clay field mouse (24 Dec 2026): a plump grey-brown pear on tiny pink paws, a pointed
## snout, large round ears and a thin curved tail, cream below. Shapes, colours and bones only;
## small_clay.gd explains the units and does the rest.

const MOUSE_FUR := Color("b59f8e")
const CREAM_CLAY := Color("f8e6cc")
const EAR_ROSE := Color("eda697")
const SKIN_PINK := Color("e9aa9a")
const NOSE_PINK := Color("d9736e")
const FRONT_Z := 18.0
const BACK_Z := 25.0
var _tail_line := smooth([W(58, 34), W(88, 25), W(110, 33), W(119, 55), W(112, 78), W(103, 96), W(108, 113), W(121, 118)])
var _hollows := []


func _init() -> void:
	top = 190.0
	crease = Color("6b4a3c")
	eye_at = Vector2(111, 26)
	eye_from = Vector3(1, 0, -0.35)
	eye_size = Vector2(10.0, 11.0)
	eye_iris = Color("2c1812")
	eye_pupil = 0.88


func animal() -> String: return "field_mouse"
func title() -> String: return "FieldMouse"


func _shape() -> void:
	_hollows.clear()
	for side in [-1.0, 1.0]:
		var open := Vector3(-0.86, 0.12, side * 0.5).normalized()
		var tall := Vector3(0.12, 0.93, side * 0.34)
		tall = (tall - open * tall.dot(open)).normalized()
		var frame := Basis(open, tall, open.cross(tall))
		var c := W(-34, 153, side * 45)
		ball(c, Vector3(9.5, 37, 35), 0.0, frame)
		_hollows.append(hollow(c + open * 9.5 - tall * 1.0, Vector3(7, 28, 26), frame))
	# Head: round behind, running out into a pointed snout.
	ball(W(-48, 107), Vector3(45, 41, 45), 8.0)
	for side in [-1.0, 1.0]:
		ball(W(-58, 95, side * 20), Vector3(34, 26, 27), 12.0)
	limb_through([W(-74, 97), W(-100, 91)], [25.0, 12.0], 16.0)
	# Body: a pear, low and wide at the back.
	limb_through([W(-34, 88), W(-14, 66)], [27.0, 33.0], 12.0)
	ball(W(20, 59), Vector3(56, 47, 44), 16.0)
	for side in [-1.0, 1.0]:
		limb_through([W(-26, 48, side * FRONT_Z), W(-32, 13, side * FRONT_Z)], [13.0, 8.0], 8.0)
		paw(W(-37, 8, side * FRONT_Z), Vector3(14, 7.5, 10.5), 4.0, 0.34)
		ball(W(32, 36, side * BACK_Z), Vector3(30, 29, 19), 10.0)
		paw(W(20, 8, side * (BACK_Z + 2.0)), Vector3(23, 8, 12), 5.0, 0.34)
	rope(_tail_line, [9.0, 6.4, 5.6, 5.0, 4.4, 3.6], 9.0)


func paint(p: Vector3, _n: Vector3) -> Color:
	var cream := inside(egg(p, Vector3(-86, 80, 0), Vector3(38, 17, 24)), 3.0)
	cream = maxf(cream, inside(egg(p, Vector3(-42, 52, 0), Vector3(30, 38, 24)), 4.0))
	cream = maxf(cream, inside(egg(p, Vector3(10, 16, 0), Vector3(62, 22, 30)), 4.0))
	var c := MOUSE_FUR.lerp(CREAM_CLAY, cream)
	c = c.lerp(SKIN_PINK, inside(p.y - 14.5, 4.0))
	var on_tail := along(p + Vector3(X0, 0, 0), _tail_line)
	if on_tail[0] < 12.0 and p.x > 60.0:
		c = c.lerp(SKIN_PINK, clampf((on_tail[1] - 7.0) / 5.0, 0.0, 1.0))
	for h in _hollows:
		c = c.lerp(EAR_ROSE, inside(_dist(h, p + Vector3(X0, 0, 0)) - 0.6, 1.6))
	return c


func face(g) -> void:
	g.color = NOSE_PINK
	g.ellipsoid(front(92.0, 0.0)[0] + Vector3(1.0, 1.0, 0), Vector3(6.0, 5.6, 6.8), Basis(), 18, 9)
	g.color = mouth_line
	for side in [-1.0, 1.0]:
		line(g, [[84.0, 0.0], [82.4, side * 3.0], [82.4, side * 6.0], [84.0, side * 9.0]], 0.7)


func rig() -> Dictionary:
	var V := func(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)
	var bones := [
		["root", "", Vector3.ZERO, []],
		["body", "root", V.call(16, 58), [[V.call(-8, 64), V.call(26, 60), 40.0]]],
		["head", "body", V.call(-28, 90), [[V.call(-48, 106), V.call(-84, 94), 28.0], [V.call(-34, 153, 41), V.call(-34, 153, 45), 34.0], [V.call(-34, 153, -41), V.call(-34, 153, -45), 34.0]]],
		["tail", "body", V.call(68, 32), [[V.call(76, 28), V.call(106, 30), 6.0]]],
		["tail2", "tail", V.call(114, 38), [[V.call(119, 50), V.call(116, 76), 5.0]]],
		["tail3", "tail2", V.call(115, 78), [[V.call(104, 92), V.call(118, 118), 5.0]]],
	]
	for l in [["leg_fl", -29.0, FRONT_Z, 9.0], ["leg_fr", -29.0, -FRONT_Z, 9.0], ["leg_bl", 28.0, BACK_Z, 12.0], ["leg_br", 28.0, -BACK_Z, 12.0]]:
		bones.append([l[0], "root", V.call(l[1], 38, l[2]), [[V.call(l[1], 22, l[2]), V.call(l[1] - 6.0, 8, l[2]), l[3]]]])
	return {"bones": bones, "blend": 6.0, "settings": {
		"leg_phase": PackedFloat32Array([0.0, 0.5, 0.5, 0.0]), "leg_length": 38.0 * unit(), "swing_deg": 26.0, "stride_scale": 1.3,
		"keep_feet_down": true, "foot_reach": 12.0 * unit(), "lift": 5.0 * unit(), "bob": 3.0 * unit(), "roll_deg": 2.0, "nod_deg": 2.0,
		"tail_deg": 9.0, "wag_speed": Vector2(1.6, 5.0), "tail_chain": PackedStringArray(["tail2", "tail3"]), "tail_lag": 0.9,
		"tail_axis": Vector3(0, 0.6, 1), "head_turn_deg": 24.0}}
