extends RefCounted
## A Santa hat for every plush character while the winter town is on (user, 24 Dec 2026: "add santa hat to
## the user and all NPCs"). sculpt_cache.gd calls refit() for each plush it builds or dresses, so whoever is
## made later gets one too. Nothing here runs with winter off (festival.gd today()).
##
## No draw call of its own: the hat (about 670 triangles) is merged into the plush's nose, a tiny mesh that never moves
## on the face, with one material for both. It so follows every pose and is culled with the character. The nose
## mesh keeps its old bounds for whoever measures a character (talk camera, "!" height, seats, blockers); only
## the drawing knows the real size (custom_aabb of the node).
## A cap, straw hat or toque under it is hidden, not removed. Lineup suspects get none: their hair is a clue.
## For now only the player wears it (user, 24 Dec 2026: "the NPCs can adjust later"): NPCS turns the others on.
const NPCS := false
const Festival := preload("res://scripts/world/festival.gd")
## As the clothes' colours: the plush shader takes vertex colours as they are.
const RED := Color("cb4c45")
const WHITE := Color("fffaf2")
## Species -> the nose it is merged into; at: the middle of the brim in the character's space; size: half
## width, height, half depth; turn: radians the tip falls to the back instead of to the side (-x), so it lies
## behind ears that stand up.
## "hatted": where it sits when a costume has pressed the hair flat for a cap.
const FIT := {
	"pig_plush": {"nose": "Head/Snout/LeftNostril", "at": Vector3(0, 2.07, 0), "size": Vector3(0.49, 0.48, 0.46), "turn": 0.45},
	"lion_plush": {"nose": "Head/Muzzle/Nose", "at": Vector3(0, 2.23, 0.08), "size": Vector3(0.47, 0.48, 0.44), "turn": .2,
		"hatted": {"at": Vector3(0, 2.15, 0.03), "size": Vector3(0.44, 0.47, 0.44), "turn": .2}},
	"bear_plush": {"nose": "Head/Muzzle/Nose", "at": Vector3(0, 2.075, 0), "size": Vector3(0.44, 0.47, 0.42), "turn": 0.45},
	"cat_plush": {"nose": "Head/Nose", "at": Vector3(0, 2.045, 0), "size": Vector3(0.45, 0.47, 0.43), "turn": 0.5},
	"samoyed_plush": {"nose": "Head/Muzzle/Nose", "at": Vector3(0, 2.08, 0), "size": Vector3(0.42, 0.47, 0.44), "turn": 0.5},
	"sheep_plush": {"nose": "Head/Muzzle", "at": Vector3(0, 2.18, 0), "size": Vector3(0.47, 0.48, 0.47), "turn": .2,
		"hatted": {"at": Vector3(0, 2.06, 0), "size": Vector3(0.45, 0.47, 0.45), "turn": .2}},
	"golden_plush": {"nose": "Head/Muzzle/Nose", "at": Vector3(0, 2.08, 0), "size": Vector3(0.44, 0.47, 0.42), "turn": .2},
	"beagle_plush": {"nose": "Head/Muzzle/Nose", "at": Vector3(0, 2.07, 0), "size": Vector3(0.43, 0.47, 0.41), "turn": .2},
	"crocodile_plush": {"nose": "Head/Snout/Nostrils", "at": Vector3(0, 2.02, 0), "size": Vector3(0.46, 0.5, 0.41), "turn": .2},
}
## The bare nose mesh of a character that wears the hat.
const BARE := "santa_hat_nose"
## Costume pieces that are headgear, by the start of their names (plush_costume.gd).
const HEADGEAR := ["Cap", "Straw"]

## The hat's middle line from the brim to the tip and its radius there, in units of the brim: up, over and
## down one side.
const LINE := [Vector3(0, -.06, 0), Vector3(0, .24, 0), Vector3(-.05, .52, 0), Vector3(-.24, .77, 0),
	Vector3(-.58, .89, .02), Vector3(-.94, .82, .04), Vector3(-1.22, .60, .05)]
const WIDE := [.97, .95, .82, .62, .45, .31, .20]
## Rings per piece of the line, and points per ring.
const RINGS := 2
const SIDES := 16
const BOBBLE := Vector3(-1.32, .38, .05)
## Up a little over the face and down towards the tip.
static var TILT := Basis(Vector3.RIGHT, .05) * Basis(Vector3.BACK, .06)

static var _material: ShaderMaterial
## [points, colours, indices] of the hat, brim radius 1.
static var _shape: Array = []
## Nose mesh id and seat -> [WeakRef of the nose, WeakRef of the nose with its hat].
static var _made := {}

static func on() -> bool:
	return not Engine.is_editor_hint() and Festival.today() == "winter"

## Takes `plush`'s hat off now, so it is measured and dressed bare, and puts it on again when this frame's
## placing and dressing are done.
static func refit(plush: Node3D) -> void:
	if not on() or not (NPCS or is_player(plush)):
		return
	_take_off(plush)
	_put_on.call_deferred(weakref(plush))

## The model of the player (player_controller.gd: Visual/BonBon).
static func is_player(plush: Node3D) -> bool:
	var visual := plush.get_parent()
	return visual != null and visual.get_parent() != null and visual.get_parent().has_method("set_avatar")

static func wears(plush: Node3D) -> bool:
	return plush.has_meta(BARE)

static func _headgear(plush: Node3D) -> Array:
	var costume := plush.get_node_or_null("Costume")
	return [] if costume == null else costume.get_children().filter(func(piece: Node) -> bool:
		return HEADGEAR.any(func(start: String) -> bool: return str(piece.name).begins_with(start)))

static func _species(plush: Node3D) -> String:
	var species := plush.scene_file_path.get_file().get_basename()
	return "pig_plush" if species == "BonBon" else species

static func _take_off(plush: Node3D) -> void:
	if not wears(plush):
		return
	var nose := plush.get_node(NodePath(FIT[_species(plush)].nose)) as MeshInstance3D
	nose.mesh = plush.get_meta(BARE)
	nose.custom_aabb = AABB()
	plush.remove_meta(BARE)
	for piece in _headgear(plush):
		piece.visible = true

static func _put_on(ref: WeakRef) -> void:
	var plush := ref.get_ref() as Node3D
	if plush == null or plush.is_queued_for_deletion() or wears(plush) or plush.has_meta("detective_index"):
		return
	var fit: Dictionary = FIT.get(_species(plush), {})
	var nose := plush.get_node_or_null(NodePath(fit.get("nose", "-"))) as MeshInstance3D
	if nose == null or nose.mesh == null:
		push_warning("santa_hat: no place on " + str(plush.name))
		return
	var under := _headgear(plush)
	if not under.is_empty():
		fit = fit.get("hatted", fit)
	for piece in under:
		piece.visible = false
	var bare := nose.mesh
	plush.set_meta(BARE, bare)
	var to_nose := Transform3D.IDENTITY
	var part: Node3D = nose
	while part != plush:
		to_nose = part.transform * to_nose
		part = part.get_parent()
	to_nose = to_nose.affine_inverse()
	nose.mesh = _with_hat(bare, fit, to_nose)
	nose.custom_aabb = nose.mesh.get_meta("drawn")

static func _with_hat(bare: Mesh, fit: Dictionary, to_nose: Transform3D) -> ArrayMesh:
	var key := [bare.get_instance_id(), fit.at]
	if _made.has(key) and _made[key][0].get_ref() == bare and _made[key][1].get_ref() != null:
		return _made[key][1].get_ref()
	if _shape.is_empty():
		_shape = _hat()
	var skin := bare.surface_get_material(0) as ShaderMaterial
	if _material == null:
		_material = skin.duplicate()
		_material.set_shader_parameter("use_vertex_color", true)
		_material.set_shader_parameter("softness", .5)
	# load(): this file is read with the first plush, long before the town's batches.
	var arrays: Array = load("res://scripts/world/render_culling.gd").surface_arrays(bare, 0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX].duplicate()
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL].duplicate()
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX].duplicate()
	var colours := PackedColorArray()
	colours.resize(points.size())
	colours.fill(skin.get_shader_parameter("tint_color"))
	var first := points.size()
	var turn := TILT * Basis.from_scale(fit.size) * Basis(Vector3.UP, fit.turn)
	var place := to_nose * Transform3D(turn, fit.at)
	points.append_array(place * (_shape[0] as PackedVector3Array))
	colours.append_array(_shape[1])
	normals.resize(points.size())
	var hat: PackedInt32Array = _shape[2]
	for i in range(0, hat.size(), 3):
		var a := first + hat[i]
		var b := first + hat[i + 1]
		var c := first + hat[i + 2]
		indices.append_array(PackedInt32Array([a, b, c]))
		var face := (points[c] - points[a]).cross(points[b] - points[a])
		normals[a] += face
		normals[b] += face
		normals[c] += face
	for i in range(first, points.size()):
		normals[i] = normals[i].normalized()
	var all := []
	all.resize(Mesh.ARRAY_MAX)
	all[Mesh.ARRAY_VERTEX] = points
	all[Mesh.ARRAY_NORMAL] = normals
	all[Mesh.ARRAY_COLOR] = colours
	all[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
	mesh.surface_set_material(0, _material)
	mesh.set_meta("drawn", mesh.get_aabb())
	mesh.custom_aabb = bare.get_aabb()
	_made[key] = [weakref(bare), weakref(mesh)]
	return mesh

## Cone, brim and bobble. Colour alpha is openness (pig_sculpt.gd _storybook_mat): folds lie in shade.
static func _hat() -> Array:
	var points := PackedVector3Array()
	var colours := PackedColorArray()
	var indices := PackedInt32Array()
	# The cone: rings square to the middle line, a little slack in the cloth where it bends.
	var rings := (LINE.size() - 1) * RINGS + 1
	for j in rings:
		var here := _along(j / float(RINGS))
		var along := (_along(j / float(RINGS) + .1) - _along(j / float(RINGS) - .1)).normalized()
		var across := Vector3.BACK.cross(along).normalized()
		var deep := along.cross(across)
		var t := minf(j / float(RINGS), WIDE.size() - 1.001)
		var wide := lerpf(WIDE[int(t)], WIDE[int(t) + 1], t - int(t))
		for i in SIDES:
			var a := TAU * i / SIDES
			points.append(here + (across * cos(a) + deep * sin(a)) * wide * (1.0 + (.03 * sin(a * 3.0 + j) if t > 1.5 else 0.0)))
			colours.append(Color(RED, lerpf(.3, 1.0, smoothstep(0.0, 1.5, t))))
	_join(indices, 0, rings, SIDES, false)
	# The brim: a fluffy ring.
	var first := points.size()
	var round_sides := 24
	var ring := 7
	for j in ring:
		var b := TAU * j / ring
		for i in round_sides:
			var a := TAU * i / round_sides
			var puff := .205 + .026 * sin(a * 7.0 + sin(b) * 1.5) + .014 * sin(a * 11.0 + b * 2.0)
			var reach := .98 + cos(b) * puff
			points.append(Vector3(cos(a) * reach, sin(b) * puff * 1.05, sin(a) * reach))
			colours.append(Color(WHITE, lerpf(.7, 1.0, smoothstep(-.9, .1, sin(b)))))
	_join(indices, first, ring, round_sides, true)
	# The bobble.
	first = points.size()
	for j in 7:
		var b := PI * j / 6.0
		for i in 12:
			var a := TAU * i / 12.0
			var out := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a))
			points.append(BOBBLE + out * (.33 + .02 * sin(a * 4.0 + b * 5.0) * sin(b)))
			colours.append(Color(WHITE, 1.0))
	_join(indices, first, 7, 12, false)
	return [points, colours, indices]

## The middle line at `t` (pieces from the brim), smooth through its points.
static func _along(t: float) -> Vector3:
	var last := LINE.size() - 1
	var i := clampi(int(floorf(t)), 0, last - 1)
	return (LINE[i] as Vector3).cubic_interpolate(LINE[i + 1], LINE[maxi(i - 1, 0)], LINE[mini(i + 2, last)], t - i)

static func _join(indices: PackedInt32Array, first: int, rows: int, sides: int, closed: bool) -> void:
	for j in rows if closed else rows - 1:
		for i in sides:
			var a := first + j * sides + i
			var b := first + j * sides + (i + 1) % sides
			var c := first + (j + 1) % rows * sides + i
			var d := first + (j + 1) % rows * sides + (i + 1) % sides
			indices.append_array(PackedInt32Array([a, b, c, b, d, c]))
