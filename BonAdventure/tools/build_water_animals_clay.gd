extends SceneTree
## Builds the clay turtle, snake, fish and crab (24 Dec 2026):
##   scenes/animals/<turtle|snake|fish>_clay_rigged.scn + clay_meshes/<animal>_rig/   (clay_animator.gd moves them)
##   scenes/animals/clay_meshes/crab/crab.res                                         (scripts/world/crab.gd draws it)
##   godot --headless --path . --script res://tools/build_water_animals_clay.gd -- [turtle] [snake] [fish] [crab]
## and then their far versions (every time):
##   godot --headless --path . --script res://tools/animal_far.gd -- turtle_rig snake_rig fish_rig crab
## Shapes: tools/clay_sdf.gd. Sizes are the ones shown in the zoo (town units); the models face -Z, the crab +Z.
const Clay := preload("res://tools/clay_sdf.gd")
const Lighten := preload("res://tools/lighten_clay.gd")
const Bake := preload("res://tools/clay_rig_bake.gd")
const ClaySave := preload("res://tools/clay_save.gd")
const MATTE := preload("res://materials/palette/5e7da87a815ff5c3.tres")
const GLOSSY := preload("res://materials/palette/46aa49c502f92b2e.tres")
const TOOL := "tools/build_water_animals_clay.gd"

const EYE_DARK := Color("1c120e")
const EYE_GLOW := Color("6b3c1e")
const EYE_EDGE := Color("f6e9d2")
const BLUSH := Color("f2937f")

func _initialize() -> void:
	var wanted := OS.get_cmdline_user_args()
	var result := OK
	for animal in ["turtle", "snake", "fish", "crab"]:
		if wanted.is_empty() or wanted.has(animal):
			result = maxi(result, call(animal))
	quit(result)

# --- Helpers ------------------------------------------------------------------------------

## The thinned skin with small pieces (lines, spots) laid on it.
func _skin(clay, cell: float, limit: float, height: float, extra: Array) -> Array:
	var full: Array = clay.mesh(cell)
	var light: Array = Lighten.thin(full, limit, height)
	print("  skin %d -> %d triangles" % [full[Mesh.ARRAY_INDEX].size() / 3, light[Mesh.ARRAY_INDEX].size() / 3])
	var parts := [[light, Transform3D.IDENTITY]]
	for piece in extra: parts.append([piece, Transform3D.IDENTITY])
	return Clay.join(parts)

## Where an eye sits: the frame of tools/clay_sdf.gd eye() on the skin that a ray meets.
func _eye_frame(clay, from: Vector3, dir: Vector3, r: Vector3, lean := 0.0, sink := .42) -> Transform3D:
	var hit: Array = clay.hit(from, dir)
	var z: Vector3 = hit[1]
	var x := Vector3.UP.cross(z).normalized()
	var frame := Basis(x, z.cross(x), z) * Basis(Vector3(0, 0, 1), lean)
	return Transform3D(frame, hit[0] - z * r.z * sink)

func _node(title: String, arrays: Array, material: Material, frame := Transform3D.IDENTITY, shadow := true) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, 0)
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = mesh
	node.material_override = material
	node.transform = frame
	if not shadow: node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func _display(title: String, body: Array, clay, eye_from: Vector3, eye_dir: Vector3, eye_r: Vector3, lean := 0.0) -> Node3D:
	var root := Node3D.new()
	root.name = title
	root.add_child(_node("Body", body, MATTE))
	for side in [["LeftEye", -1.0], ["RightEye", 1.0]]:
		var flip := Vector3(side[1], 1, 1)
		root.add_child(_node(side[0], Clay.eye(eye_r, EYE_DARK, EYE_GLOW, EYE_EDGE), GLOSSY, _eye_frame(clay, eye_from * flip, eye_dir * flip, eye_r, lean * side[1]), false))
	return root

func _rig(animal: String, display: Node3D, bones: Array, blend: float, settings: Dictionary) -> Error:
	var names := bones.map(func(b: Dictionary) -> String: return b.name).filter(func(n: String) -> bool: return n != "root")
	var spec := {"bones": bones, "blend": blend, "parts": {"Body": names}, "merge": true, "on_head": ["LeftEye", "RightEye"]}
	var result: Error = Bake.bake(animal, animal.capitalize() + "ClayRigged", display, spec, settings, TOOL)
	display.free()
	return result

static func _near(p: Vector3, c: Vector3, r: float, soft: float) -> float:
	return smoothstep(r + soft, r - soft, p.distance_to(c))

# --- Turtle: 0.78 high --------------------------------------------------------------------

const T_SHELL := Color("8a9a48")
const T_SHELL_LIGHT := Color("a3b05a")
const T_SEAM := Color("5f6f35")
const T_RIM := Color("d3c687")
const T_BELLY := Color("ecdcaa")
const T_SKIN := Color("a9cb86")
const T_SKIN_LIGHT := Color("c6dda2")
const T_NAIL := Color("eee2bd")
const T_MOUTH := Color("4f6b3c")
const T_DOME_AT := Vector3(0, .27, .08)
const T_DOME := Vector3(.345, .385, .40)
var _plates: Array[Vector3] = []

func _shell(p: Vector3) -> Array:
	var q := (p - T_DOME_AT) / T_DOME
	var u := q.normalized() if q.length() > .01 else Vector3.UP
	var first := 9.0
	var second := 9.0
	for site in _plates:
		var d := u.distance_to(site)
		if d < first:
			second = first
			first = d
		elif d < second: second = d
	var gap := second - first
	var seam := smoothstep(.15, .0, gap)
	var d := Clay._one({"t": 0, "c": T_DOME_AT, "r": T_DOME, "inv": Basis()}, p) + seam * seam * .015 - smoothstep(.0, .5, gap) * .008
	# A dome only: closed by the belly plate just under the rim.
	d = maxf(d, .262 - p.y)
	var plate := T_SHELL.lerp(T_SHELL_LIGHT, smoothstep(.62, .1, first))
	return [d, plate.lerp(T_SEAM, smoothstep(.10, .045, gap))]

func turtle() -> Error:
	_plates.clear()
	for e in [[0.0, 44.0], [0.0, 90.0], [180.0, 44.0], [32.0, 17.0], [71.0, 22.0], [109.0, 22.0], [148.0, 17.0]]:
		var az := deg_to_rad(e[0])
		var el := deg_to_rad(e[1])
		for side in ([1.0] if e[0] in [0.0, 180.0] else [1.0, -1.0]):
			_plates.append(Vector3(sin(az) * cos(el) * side, sin(el), -cos(az) * cos(el)))
	var c := Clay.new()
	# Neck, head and a soft muzzle, looking slightly up.
	c.cone(Vector3(0, .30, -.22), Vector3(0, .53, -.45), .115, .105, T_SKIN)
	c.ell(Vector3(0, .625, -.50), Vector3(.158, .148, .165), T_SKIN, .07)
	c.ell(Vector3(0, .600, -.60), Vector3(.112, .085, .095), T_SKIN, .07, Basis(Vector3.RIGHT, .25))
	for s in [-1.0, 1.0]:
		c.ell(Vector3(.085 * s, .575, -.53), Vector3(.075, .062, .08), T_SKIN, .05)
		# Short sturdy legs, turned out a little, with three soft nails.
		for leg in [[Vector3(.235 * s, .24, -.18), Vector3(.30 * s, .085, -.245), -.5], [Vector3(.225 * s, .24, .32), Vector3(.285 * s, .085, .385), -.2]]:
			c.cone(leg[0], leg[1], .10, .098, T_SKIN, .03)
			c.ell(leg[1] + Vector3(.012 * s, -.012, -.02), Vector3(.105, .085, .118), T_SKIN, .03)
			for t in [-1.0, 0.0, 1.0]:
				var turn := Basis(Vector3.UP, float(leg[2]) * s + t * .55)
				c.ell(leg[1] + Vector3(.012 * s, -.055, -.02) + turn * Vector3(0, 0, -.108), Vector3(.025, .024, .026), T_NAIL, .008)
	c.cone(Vector3(0, .22, .42), Vector3(0, .165, .56), .06, .022, T_SKIN, .03)
	# Belly plate, the pale rim and the dome with its plates.
	c.ell(Vector3(0, .235, .08), Vector3(.335, .092, .392), T_BELLY, .02)
	c.ell(Vector3(0, .285, .08), Vector3(.398, .064, .458), T_RIM, .012)
	c.custom(_shell, T_DOME_AT, .43, .022)
	c.cut(Vector3(0, -.5, 0), Vector3(3, .5, 3), T_SKIN, .02)
	c.skin = func(p: Vector3, n: Vector3, col: Color) -> Color:
		# The rim stays pale where a leg or the neck melts into it.
		var out := Vector2(p.x / .398, (p.z - .08) / .458).length()
		if p.y < .335: col = col.lerp(T_RIM, smoothstep(.84, .90, out) * smoothstep(.248, .266, p.y) * smoothstep(1.10, 1.03, out))
		if p.z < -.36 and p.y > .3:
			# Paler throat and muzzle, a blush on the cheeks.
			col = col.lerp(T_SKIN_LIGHT, smoothstep(.15, -.55, n.y) * .9)
			for s in [-1.0, 1.0]: col = col.lerp(BLUSH, _near(p, Vector3(.135 * s, .575, -.555), .030, .022) * .55)
		return col
	var extra := []
	var smile := []
	for i in 13:
		var a := lerpf(-1.0, 1.0, i / 12.0)
		smile.append(c.hit(Vector3(a * .085, .563 + a * a * .026, -.9), Vector3(0, 0, 1))[0])
	extra.append(c.line(smile, .011, T_MOUTH))
	for s in [-1.0, 1.0]: extra.append(c.spot(c.hit(Vector3(.024 * s, .630, -.9), Vector3(0, 0, 1))[0], Vector2(.007, .008), T_MOUTH))
	var body := _skin(c, .0115, .0011, .78, extra)
	var display := _display("TurtleClay", body, c, Vector3(.5, .664, -.93), Vector3(-.40, 0, .38), Vector3(.046, .057, .026))
	var bones := [
		{"name": "root", "parent": "", "pivot": Vector3.ZERO, "shapes": []},
		{"name": "body", "parent": "root", "pivot": Vector3(0, .25, .08), "shapes": [[Vector3(0, .42, -.06), Vector3(0, .42, .22), .30], [Vector3(-.2, .28, .08), Vector3(.2, .28, .08), .20], [Vector3(0, .30, -.2), Vector3(0, .3, .36), .15]]},
		{"name": "head", "parent": "body", "pivot": Vector3(0, .40, -.33), "shapes": [[Vector3(0, .62, -.50), Vector3(0, .60, -.58), .15], [Vector3(0, .5, -.42), Vector3(0, .5, -.42), .10]]},
		{"name": "tail", "parent": "body", "pivot": Vector3(0, .21, .47), "shapes": [[Vector3(0, .19, .51), Vector3(0, .165, .57), .03]]},
	]
	for leg in [["leg_fl", -.30, -.245], ["leg_fr", .30, -.245], ["leg_bl", -.285, .385], ["leg_br", .285, .385]]:
		bones.append({"name": leg[0], "parent": "root", "pivot": Vector3(leg[1] * .85, .25, leg[2] * .85), "shapes": [[Vector3(leg[1], .05, leg[2]), Vector3(leg[1], .11, leg[2]), .10]]})
	return _rig("turtle", display, bones, .022, {"leg_length": .25, "swing_deg": 17.0, "lift": .035, "bob": .006, "roll_deg": 2.2, "sway": .015,
		"breath": .006, "breath_seconds": 4.0, "shift_deg": .6, "head_turn_deg": 22.0, "look_gap": Vector2(3, 8), "nod_deg": 2.0, "tail_deg": 14.0,
		"still_speed": .03, "keep_feet_down": true, "foot_reach": .08, "eat_deg": 26.0})

# --- Snake: 0.975 high --------------------------------------------------------------------

const S_SKIN := Color("8cc063")
const S_PATCH := Color("5d9a4a")
const S_BELLY := Color("eee3ad")
const S_MOUTH := Color("4a7038")
const S_TONGUE := Color("e2707a")
var _path: Array = []
var _far_along := PackedFloat32Array()
const S_THICK := .118

func _snake_radius(t: float) -> float:
	return S_THICK * lerpf(.24, 1.0, pow(smoothstep(0.0, .42, t), .8)) * lerpf(1.0, .80, smoothstep(.78, .97, t))

## The body: the nearest stretch of the path, and the nearest one of another coil melted in a little.
func _coil(p: Vector3) -> Array:
	var best := 9.0
	var at := 0.0
	var other := 9.0
	var dists := PackedFloat32Array()
	dists.resize(_path.size() - 1)
	for i in _path.size() - 1:
		var a: Vector3 = _path[i]
		var ab: Vector3 = _path[i + 1] - a
		var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var along := lerpf(_far_along[i], _far_along[i + 1], t)
		var d := p.distance_to(a + ab * t) - _snake_radius(along)
		dists[i] = d
		if d < best:
			best = d
			at = along
	var there := at
	for i in dists.size():
		if absf(_far_along[i] - at) > .14 and dists[i] < other:
			other = dists[i]
			there = _far_along[i]
	var k := .016
	var h := maxf(k - absf(best - other), 0.0) / k
	return [minf(best, other) - h * h * k * .25, at, there, other - best]

func _path_at(t: float) -> Array:
	for i in _path.size() - 1:
		if _far_along[i + 1] >= t:
			var w := inverse_lerp(_far_along[i], _far_along[i + 1], t)
			return [(_path[i] as Vector3).lerp(_path[i + 1], w), (_path[i + 1] - _path[i]).normalized()]
	return [_path[-1], (_path[-1] - _path[-2]).normalized()]

func _snake_colour(p: Vector3, n: Vector3, t: float) -> Color:
	var here := _path_at(t)
	var along: Vector3 = here[1]
	# The back: up on the coils, and up and behind on the raised neck, which leans forward.
	var back := Vector3.UP.lerp(Vector3(0, .8, .6), smoothstep(.84, .97, t))
	back = (back - along * back.dot(along)).normalized()
	var out: Vector3 = (p - here[0])
	out = (out - along * out.dot(along)).normalized()
	var turn := acos(clampf(out.dot(back), -1.0, 1.0))          # 0 = along the back, PI = the belly
	var col := S_SKIN.lerp(S_BELLY, smoothstep(1.66, 2.02, turn))
	# Soft saddles over the back, rounder toward their ends.
	var every := .0585
	var phase := fposmod(t / every, 1.0) - .5
	if t > .10 and t < .93:
		var size := Vector2(phase * every / .0170, turn / 1.0).length()
		col = col.lerp(S_PATCH, smoothstep(1.16, .84, size))
	return col

func snake() -> Error:
	# Tail out behind on one side, a wide loose ring, a smaller one resting on it, then the neck.
	var points := []
	points.append(Vector3(-.66, .040, .52))
	points.append(Vector3(-.56, .055, .66))
	points.append(Vector3(-.34, .085, .72))
	for i in 8:       # the ring on the ground, from behind round the right side to the front and back
		var a := deg_to_rad(100.0 - i * 45.0)
		points.append(Vector3(cos(a) * .50, .112 + .004 * i, sin(a) * .47 + .10))
	for step in [[95.0, .43, .215], [50.0, .365, .285], [5.0, .335, .318], [-40.0, .325, .328], [-85.0, .31, .335], [-130.0, .295, .345], [-175.0, .27, .365], [-215.0, .235, .405]]:
		var a := deg_to_rad(step[0])
		points.append(Vector3(cos(a) * step[1], step[2], sin(a) * step[1] * .95 + .08))
	points.append(Vector3(-.055, .475, .275))
	points.append(Vector3(.015, .575, .215))
	points.append(Vector3(.015, .685, .085))
	points.append(Vector3(0, .780, -.060))
	points.append(Vector3(0, .835, -.195))
	_path = Clay.smooth_curve(points, 5)
	_far_along.clear()
	var sum := 0.0
	for i in _path.size():
		if i > 0: sum += _path[i].distance_to(_path[i - 1])
		_far_along.append(sum)
	for i in _far_along.size(): _far_along[i] /= sum
	print("  path %.2f long" % sum)
	var c := Clay.new()
	c.custom(func(p: Vector3) -> Array: return [_coil(p)[0], S_SKIN], Vector3(0, .4, .1), 1.05)
	c.ell(Vector3(0, .845, -.235), Vector3(.142, .122, .165), S_SKIN, .06)
	c.ell(Vector3(0, .818, -.350), Vector3(.105, .078, .105), S_SKIN, .07)
	c.cut(Vector3(0, -.5, 0), Vector3(4, .5, 4), S_BELLY, .02)
	c.skin = func(p: Vector3, n: Vector3, _col: Color) -> Color:
		var coil := _coil(p)
		var col := _snake_colour(p, n, coil[1])
		# Where two coils touch, their colours run into each other.
		if coil[3] < .03: col = col.lerp(_snake_colour(p, n, coil[2]), .5 * smoothstep(.03, .0, coil[3]))
		# Head: one plain green, the cream of the throat running up under the chin.
		var head := smoothstep(-.10, -.16, p.z) * smoothstep(.66, .72, p.y)
		if head > 0.0:
			var face := S_SKIN.lerp(S_BELLY, smoothstep(.800, .780, p.y + p.z * .02))
			for s in [-1.0, 1.0]: face = face.lerp(BLUSH, _near(p, Vector3(.118 * s, .822, -.318), .028, .020) * .55)
			col = col.lerp(face, head)
		return col
	var extra := []
	var smile := []
	for i in 15:
		var a := lerpf(-1.0, 1.0, i / 14.0)
		smile.append(c.hit(Vector3(sin(a * 1.35) * .4, .795 + a * a * .022, -.27 - cos(a * 1.35) * .4), Vector3(-sin(a * 1.35), 0, cos(a * 1.35)))[0])
	extra.append(c.line(smile, .011, S_MOUTH))
	for s in [-1.0, 1.0]: extra.append(c.spot(c.hit(Vector3(.028 * s, .848, -.8), Vector3(0, 0, 1))[0], Vector2(.007, .007), S_MOUTH))
	# A small soft tongue with a round fork.
	var tongue := Clay.new()
	tongue.tube([Vector3(0, .793, -.42), Vector3(0, .787, -.475), Vector3(0, .772, -.505)], [.011, .011, .010], S_TONGUE)
	for s in [-1.0, 1.0]: tongue.cone(Vector3(0, .772, -.505), Vector3(.020 * s, .760, -.532), .009, .007, S_TONGUE, .006)
	extra.append(Lighten.thin(tongue.mesh(.005), .003, .975))
	var body := _skin(c, .0125, .0011, .975, extra)
	var display := _display("SnakeClay", body, c, Vector3(.5, .868, -.70), Vector3(-.42, 0, .38), Vector3(.043, .053, .024))
	var bones := [
		{"name": "root", "parent": "", "pivot": Vector3.ZERO, "shapes": []},
		{"name": "body", "parent": "root", "pivot": Vector3(0, .05, .1), "shapes": [[Vector3(-.4, .15, .1), Vector3(.4, .15, .1), .28], [Vector3(-.15, .32, .08), Vector3(.15, .32, .08), .22], [Vector3(-.2, .1, .6), Vector3(-.2, .1, .6), .15]]},
		{"name": "neck1", "parent": "body", "pivot": Vector3(-.03, .49, .27), "shapes": [[Vector3(.015, .575, .215), Vector3(.015, .64, .14), .10]]},
		{"name": "neck2", "parent": "neck1", "pivot": Vector3(.015, .685, .085), "shapes": [[Vector3(.01, .73, .02), Vector3(0, .77, -.05), .09]]},
		{"name": "head", "parent": "neck2", "pivot": Vector3(0, .80, -.12), "shapes": [[Vector3(0, .845, -.22), Vector3(0, .82, -.45), .13]]},
		{"name": "tail", "parent": "body", "pivot": Vector3(-.40, .08, .71), "shapes": [[Vector3(-.52, .06, .69), Vector3(-.56, .055, .66), .05]]},
		{"name": "tail2", "parent": "tail", "pivot": Vector3(-.58, .05, .64), "shapes": [[Vector3(-.63, .045, .57), Vector3(-.66, .04, .52), .04]]},
	]
	return _rig("snake", display, bones, .035, {"legs": PackedStringArray(), "leg_phase": PackedFloat32Array(), "leg_length": .3, "swing_deg": 20.0,
		"bob": .004, "roll_deg": .8, "sway": .02, "twist_deg": 5.0, "breath": .012, "breath_seconds": 4.0, "shift_deg": .3,
		"neck": PackedStringArray(["neck1", "neck2"]), "neck_sway_deg": 5.0, "head_turn_deg": 26.0, "nod_deg": 1.5,
		"tail_deg": 14.0, "wag_speed": Vector2(1.6, 4.0), "still_speed": .04, "eat_deg": 34.0})

# --- Fish: 0.78 high, 1.66 long -----------------------------------------------------------

## Stronger than on land: more than half of the picture is the lagoon water over it.
const F_ORANGE := Color("ff6c08")
const F_BACK := Color("ff5404")
const F_CREAM := Color("f6dcae")
const F_FIN := Color("ee4208")
## ... and lit a little stronger, for the same reason.
const F_BRIGHT := 1.5
const F_MOUTH := Color("8a2c10")

func fish() -> Error:
	var c := Clay.new()
	c.ell(Vector3(0, .350, -.29), Vector3(.255, .295, .43), F_ORANGE)
	c.ell(Vector3(0, .365, .02), Vector3(.180, .235, .38), F_ORANGE, .12)
	c.cone(Vector3(0, .375, .22), Vector3(0, .385, .52), .13, .062, F_ORANGE, .10)
	# Tail fin: two round lobes with a soft notch.
	for s in [-1.0, 1.0]:
		var along := Vector3(0, .72 * s, .70).normalized()
		c.ell(Vector3(0, .385, .52) + along * .165, Vector3(.034, .112, .225), F_FIN, .05, Basis(Vector3.RIGHT, -atan2(along.y, along.z)))
	# Back fin, swept back, and a small one below.
	c.ell(Vector3(0, .610, -.09), Vector3(.036, .160, .265), F_FIN, .05, Basis(Vector3.RIGHT, .30))
	c.ell(Vector3(0, .155, .14), Vector3(.028, .080, .125), F_FIN, .035, Basis(Vector3.RIGHT, -.50))
	# Side fins, spread like little paddles.
	for s in [-1.0, 1.0]:
		var turn := Basis(Vector3.UP, .72 * s) * Basis(Vector3.BACK, -.35 * s)
		c.ell(Vector3(.225 * s, .265, -.20) + turn * Vector3(0, -.02, .125), Vector3(.026, .082, .155), F_FIN, .03, turn)
	c.skin = func(p: Vector3, n: Vector3, col: Color) -> Color:
		var fin: float = clampf(maxf(maxf(smoothstep(.50, .60, p.z), smoothstep(.60, .66, p.y)), maxf(smoothstep(.235, .275, absf(p.x)) * smoothstep(-.30, -.20, p.z), smoothstep(.150, .110, p.y) * smoothstep(.06, .11, p.z))), 0.0, 1.0)
		var body := F_ORANGE.lerp(F_BACK, smoothstep(.45, .60, p.y))
		body = body.lerp(F_CREAM, smoothstep(.320, .245, p.y - .03 * sin(p.z * 3.0)))
		for s in [-1.0, 1.0]: body = body.lerp(Color("ff8a70"), _near(p, Vector3(.185 * s, .335, -.575), .036, .026) * .55)
		# Fins: cream tips and a few soft rays.
		var tip := maxf(smoothstep(.70, .80, p.z), maxf(smoothstep(.70, .765, p.y), smoothstep(.32, .37, absf(p.x))))
		var edge := F_FIN.lerp(F_CREAM, tip)
		return body.lerp(edge, fin)
	var extra := []
	var smile := []
	for i in 11:
		var a := lerpf(-1.0, 1.0, i / 10.0)
		smile.append(c.hit(Vector3(sin(a * .62) * .5, .300 + a * a * .024, -.55 - cos(a * .62) * .5), Vector3(-sin(a * .62), 0, cos(a * .62)))[0])
	extra.append(c.line(smile, .013, F_MOUTH))
	# The edge of the gill cover, behind the eye.
	for s in [-1.0, 1.0]:
		var gill := []
		for i in 9:
			var a := lerpf(-1.0, 1.0, i / 8.0)
			gill.append(c.hit(Vector3(.6 * s, .375 + a * .115, -.375 - a * a * .045), Vector3(-s, 0, 0))[0])
		extra.append(c.line(gill, .012, F_MOUTH, .2))
	var body := _skin(c, .0105, .0015, .78, extra)
	var display := _display("FishClay", body, c, Vector3(.7, .425, -.86), Vector3(-.60, 0, .36), Vector3(.060, .068, .030))
	var bright := MATTE.duplicate() as StandardMaterial3D
	bright.albedo_color = Color(F_BRIGHT, F_BRIGHT, F_BRIGHT)
	(display.get_node("Body") as MeshInstance3D).material_override = bright
	var bones := [
		{"name": "root", "parent": "", "pivot": Vector3.ZERO, "shapes": []},
		{"name": "body", "parent": "root", "pivot": Vector3(0, .36, -.15), "shapes": [[Vector3(0, .36, -.14), Vector3(0, .36, .02), .26], [Vector3(0, .6, -.1), Vector3(0, .65, .05), .12]]},
		{"name": "head", "parent": "body", "pivot": Vector3(0, .36, -.32), "shapes": [[Vector3(0, .35, -.5), Vector3(0, .35, -.55), .22]]},
		{"name": "tail", "parent": "body", "pivot": Vector3(0, .37, .16), "shapes": [[Vector3(0, .38, .32), Vector3(0, .385, .42), .10]]},
		{"name": "tail2", "parent": "tail", "pivot": Vector3(0, .385, .50), "shapes": [[Vector3(0, .5, .68), Vector3(0, .27, .68), .10]]},
		{"name": "ear_l", "parent": "body", "pivot": Vector3(-.225, .265, -.20), "shapes": [[Vector3(-.31, .25, -.10), Vector3(-.36, .24, -.04), .05]]},
		{"name": "ear_r", "parent": "body", "pivot": Vector3(.225, .265, -.20), "shapes": [[Vector3(.31, .25, -.10), Vector3(.36, .24, -.04), .05]]},
	]
	return _rig("fish", display, bones, .05, {"legs": PackedStringArray(), "leg_phase": PackedFloat32Array(), "leg_length": .35, "swing_deg": 22.0,
		"bob": 0.0, "roll_deg": 1.5, "sway": .02, "twist_deg": 4.0, "breath": .006, "breath_seconds": 2.4, "shift_deg": 1.0,
		"head_turn_deg": 9.0, "nod_deg": 0.0, "tail_deg": 17.0, "tail_lag": .9, "wag_speed": Vector2(3.0, 7.0),
		"ear_deg": 16.0, "ear_fan_seconds": 1.5, "still_speed": .06, "eat_deg": 8.0, "chew_deg": 3.0})

# --- Crab: one mesh, eyes included --------------------------------------------------------

const C_SHELL := Color("e8705a")
const C_LEG := Color("dd604c")
const C_TIP := Color("f7cfae")
const C_BELLY := Color("f8d9b4")
const C_CHEEK := Color("f6a58e")
const C_MOUTH := Color("8f3327")
## crab.gd's own size: the old mesh's height and lowest point (the town shows it 2.49 times bigger).
const C_HIGH := .313023
const C_LOW := .010977

func crab() -> Error:
	var c := Clay.new()
	# A wide round shell, a little fuller in front, pale below.
	c.ell(Vector3(0, .37, -.02), Vector3(.50, .225, .355), C_SHELL)
	c.ell(Vector3(0, .40, .08), Vector3(.40, .185, .275), C_SHELL, .08)
	c.ell(Vector3(0, .285, .02), Vector3(.40, .150, .285), C_BELLY, .03)
	for s in [-1.0, 1.0]:
		# Short eye stalks: the eyes sit in soft round tops.
		c.cone(Vector3(.150 * s, .50, .19), Vector3(.165 * s, .66, .235), .055, .050, C_SHELL, .05)
		c.ell(Vector3(.168 * s, .695, .240), Vector3(.088, .090, .080), C_SHELL, .025)
		# Four legs a side: up to the knee, down to a pale tip on the sand.
		for leg in [[.13, .27], [.01, .06], [-.11, -.15], [-.21, -.34]]:
			var hip := Vector3(.36 * s, .30, leg[0])
			var knee := Vector3((.640 - absf(leg[1]) * .22) * s, .350, lerpf(leg[0], leg[1], .62))
			var foot := Vector3((.790 - absf(leg[1]) * .40) * s, .034, leg[1])
			c.cone(hip, knee, .062, .064, C_LEG, .03)
			c.cone(knee, foot, .062, .034, C_LEG, .012)
		# Claws held up beside the face, one a little bigger; the pincers open sideways.
		var big := 1.14 if s > 0.0 else .92
		var wrist := Vector3(.665 * s, .375, .290)
		c.cone(Vector3(.40 * s, .34, .16), wrist, .070, .074, C_LEG, .04)
		var point := Vector3(-.16 * s, .72, .52).normalized()
		var open := Vector3(s, 0, 0)
		open = (open - point * open.dot(point)).normalized()
		var hand := Basis(open, point, open.cross(point))
		var at := wrist + point * .085 * big
		c.ell(at, Vector3(.128, .130, .098) * big, C_SHELL, .03, hand)
		var outer := [Vector3(.055, .06, 0), Vector3(.116, .155, 0), Vector3(.102, .238, 0), Vector3(.040, .292, 0)]
		var inner := [Vector3(-.065, .06, 0), Vector3(-.104, .140, 0), Vector3(-.090, .205, 0), Vector3(-.045, .246, 0)]
		c.tube(outer.map(func(v: Vector3) -> Vector3: return at + hand * v * big), [.066 * big, .052 * big, .039 * big, .021 * big], C_SHELL, .014)
		c.tube(inner.map(func(v: Vector3) -> Vector3: return at + hand * v * big), [.056 * big, .044 * big, .034 * big, .021 * big], C_SHELL, .014)
	c.skin = func(p: Vector3, _n: Vector3, col: Color) -> Color:
		if p.y < .10 and absf(p.x) > .45: col = col.lerp(C_TIP, smoothstep(.10, .06, p.y))
		return col
	var smile := []
	for i in 9:
		var a := lerpf(-1.0, 1.0, i / 8.0)
		smile.append(c.hit(Vector3(a * .105, .405 + a * a * .032, .9), Vector3(0, 0, -1))[0])
	var extra := [c.line(smile, .018, C_MOUTH)]
	for s in [-1.0, 1.0]: extra.append(c.spot(c.hit(Vector3(.205 * s, .415, .9), Vector3(0, 0, -1))[0], Vector2(.040, .032), C_CHEEK, .006))
	var parts := [[_skin(c, .0165, .0056, .78, extra), Transform3D.IDENTITY]]
	var r := Vector3(.057, .066, .034)
	for s in [-1.0, 1.0]:
		parts.append([Clay.eye(r, EYE_DARK, EYE_GLOW, EYE_EDGE, 4, 14), _eye_frame(c, Vector3(.20 * s, .703, .9), Vector3(-.04 * s, 0, -1), r, 0.0, .72)])
	var arrays := Clay.join(parts)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var low := INF
	var high := -INF
	for p in points:
		low = minf(low, p.y)
		high = maxf(high, p.y)
	for i in points.size(): points[i] = (points[i] - Vector3(0, low, 0)) * (C_HIGH / (high - low)) + Vector3(0, C_LOW, 0)
	arrays[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh = ClaySave.light_mesh(mesh)
	mesh.surface_set_material(0, MATTE)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://scenes/animals/clay_meshes/crab"))
	var result := ResourceSaver.save(mesh, "res://scenes/animals/clay_meshes/crab/crab.res", ResourceSaver.FLAG_COMPRESS)
	print("CRAB CLAY: %d triangles, box %s, save %s" % [arrays[Mesh.ARRAY_INDEX].size() / 3, mesh.get_aabb(), error_string(result)])
	return result
