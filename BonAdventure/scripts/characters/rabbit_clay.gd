extends "res://scripts/characters/small_clay.gd"
## The clay rabbit (24 Dec 2026): light fawn with a white muzzle, belly and cotton tail, long
## upright ears with pink inside, round haunches on long feet and small front paws. It hops.
## Shapes, colours and bones only; small_clay.gd explains the units and does the rest.

const FAWN := Color("ecd0ac")
const WHITE_CLAY := Color("fff3e0")
const EAR_ROSE := Color("efa595")
const NOSE_PINK := Color("dd8078")
const FRONT_Z := 17.0
const BACK_Z := 31.0
var _hollows := []


func _init() -> void:
	top = 262.0
	crease = Color("946348")
	eye_at = Vector2(137, 28)
	eye_from = Vector3(1, 0, -0.3)
	eye_size = Vector2(11.0, 12.5)
	eye_iris = Color("5a3220")
	eye_pupil = 0.87


func animal() -> String: return "rabbit"
func title() -> String: return "Rabbit"


func _shape() -> void:
	_hollows.clear()
	for side in [-1.0, 1.0]:
		var open := Vector3(-0.86, 0.0, side * 0.5).normalized()
		var tall := Vector3(0.16, 0.97, side * 0.19)
		tall = (tall - open * tall.dot(open)).normalized()
		var frame := Basis(open, tall, open.cross(tall))
		var c := W(-42, 208, side * 28)
		ball(c, Vector3(11, 54, 19.5), 0.0, frame)
		_hollows.append(hollow(c + open * 10.0 + tall * 1.0, Vector3(7.5, 42, 12.0), frame))
	# Head: a soft egg, full cheeks, a small muzzle.
	ball(W(-60, 135), Vector3(48, 42, 47), 8.0)
	for side in [-1.0, 1.0]:
		ball(W(-72, 121, side * 24), Vector3(34, 27, 28), 12.0)
	ball(W(-100, 122), Vector3(14, 13, 17), 12.0)
	for side in [-1.0, 1.0]:
		ball(W(-106, 118, side * 7.5), Vector3(10.5, 9.5, 10.5), 4.0)
	ball(W(-100, 110), Vector3(10, 7, 11), 7.0)
	# Body: small chest, back arched up over big haunches.
	limb_through([W(-44, 112), W(-26, 82)], [27.0, 33.0], 10.0)
	ball(W(-20, 70), Vector3(35, 36, 33), 12.0)
	ball(W(26, 76), Vector3(58, 49, 43), 18.0)
	for side in [-1.0, 1.0]:
		limb_through([W(-28, 58, side * FRONT_Z), W(-34, 16, side * FRONT_Z)], [17.0, 12.0], 10.0)
		paw(W(-40, 10, side * FRONT_Z), Vector3(18, 10, 13), 5.0)
		ball(W(46, 50, side * BACK_Z), Vector3(38, 38, 21), 10.0)
		paw(W(30, 11, side * (BACK_Z + 2.0)), Vector3(38, 11, 15), 7.0)
	# Cotton tail.
	ball(W(86, 72), Vector3(19, 19, 19), 4.0)
	ball(W(92, 82), Vector3(13, 12, 13), 4.0)


func paint(p: Vector3, _n: Vector3) -> Color:
	var white := inside(egg(p, Vector3(-104, 116, 0), Vector3(30, 19, 26)), 3.0)
	white = maxf(white, inside(egg(p, Vector3(-98, 136, 0), Vector3(28, 26, 8)), 3.0))
	white = maxf(white, inside(egg(p, Vector3(-52, 76, 0), Vector3(32, 34, 22)), 5.0))
	white = maxf(white, inside(egg(p, Vector3(16, 26, 0), Vector3(66, 24, 26)), 5.0))
	white = maxf(white, inside(minf(egg(p, Vector3(88, 73, 0), Vector3(22, 23, 23)), egg(p, Vector3(93, 82, 0), Vector3(17, 16, 17))), 3.0))
	white = maxf(white, inside(p.y - (13.0 if p.x < -8.0 else 9.0), 6.0))
	var c := FAWN.lerp(WHITE_CLAY, white)
	for h in _hollows:
		c = c.lerp(EAR_ROSE, inside(_dist(h, p + Vector3(X0, 0, 0)) - 0.6, 1.6))
	return c


func face(g) -> void:
	nose(g, 126.0, Vector3(4.0, 4.2, 6.0), NOSE_PINK, 0.5)
	g.color = mouth_line
	line(g, [[122.0, 0.0], [118.5, 0.0], [115.0, 0.0]], 0.75)
	for side in [-1.0, 1.0]:
		line(g, [[115.0, 0.0], [112.4, side * 3.2], [111.8, side * 7.0], [113.2, side * 11.0], [115.6, side * 14.0]], 0.75)


func rig() -> Dictionary:
	var V := func(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)
	var bones := [
		["root", "", Vector3.ZERO, []],
		["body", "root", V.call(30, 60), [[V.call(-18, 74), V.call(38, 78), 38.0]]],
		["head", "body", V.call(-38, 112), [[V.call(-62, 132), V.call(-84, 124), 34.0]]],
		["tail", "body", V.call(74, 72), [[V.call(90, 76), V.call(90, 76), 18.0]]],
	]
	for side in [["ear_l", 1.0], ["ear_r", -1.0]]:
		bones.append([side[0], "head", V.call(-48, 166, 20.0 * side[1]), [[V.call(-44, 186, 25.0 * side[1]), V.call(-34, 254, 37.0 * side[1]), 14.0]]])
	for l in [["leg_fl", -31.0, FRONT_Z, 13.0, 50.0], ["leg_fr", -31.0, -FRONT_Z, 13.0, 50.0], ["leg_bl", 44.0, BACK_Z, 16.0, 44.0], ["leg_br", 44.0, -BACK_Z, 16.0, 44.0]]:
		var back: bool = l[1] > 0.0
		var shapes := [[V.call(l[1], 34 if not back else 40, l[2]), V.call(l[1] - 4.0, 11, l[2]), l[3]]]
		if back: shapes.append([V.call(2, 10, l[2]), V.call(56, 10, l[2]), 10.0])
		bones.append([l[0], "root", V.call(l[1], l[4], l[2]), shapes])
	return {"bones": bones, "settings": {
		"leg_phase": PackedFloat32Array([0.62, 0.62, 0.75, 0.75]), "leg_length": 52.0 * unit(), "swing_deg": 24.0, "stride_scale": 1.7,
		"keep_feet_down": true, "foot_reach": 16.0 * unit(), "lift": 5.0 * unit(), "bob": 0.0, "roll_deg": 0.0, "nod_deg": 2.0,
		"hop": 26.0 * unit(), "hop_pitch_deg": 7.0, "tail_deg": 8.0, "wag_speed": Vector2(1.5, 4.0),
		"ear_axis": Vector3.RIGHT, "ear_deg": 5.0, "head_turn_deg": 26.0}}
