@tool
extends "res://scripts/characters/plush_sculpt.gd"

# Plush sheep, sized to stand beside BonBon. Faces local -Z. The storybook look (22 Dec 2026).
# Soft round puffs of wool: a full cap on the head, a collar under the face and a woolly body,
# around a smooth cream face (assets/ui/avatars/poppy.webp). Colors are picked for the town's
# grading, so on screen they match that picture (plush_sculpt.gd _storybook_mat).

@export var wool_color: Color = Color("fffff4")
@export var face_color: Color = Color("ffe8c8")
@export var sheep_ear_inner_color: Color = Color("fb9f9a")
@export var cheek_color: Color = Color("ffa69c")
@export var sheep_hoof_color: Color = Color("9a7460")
@export var feature_color: Color = Color("51382f")

# Where the wool starts above the face and ends below it, in the middle of the face.
const FRINGE_Y := 1.84
const COLLAR_Y := 1.27

func _build() -> void:
	storybook = true
	body_top = 2.16
	_body_profile = [
		Vector3(0.17, 0.006, 0.006), Vector3(0.22, 0.28, 0.26),
		Vector3(0.32, 0.46, 0.42), Vector3(0.45, 0.58, 0.53),
		Vector3(0.62, 0.64, 0.59), Vector3(0.80, 0.655, 0.60),
		Vector3(1.00, 0.645, 0.59), Vector3(1.20, 0.635, 0.58),
		Vector3(1.40, 0.645, 0.58), Vector3(1.60, 0.635, 0.57),
		Vector3(1.80, 0.60, 0.54), Vector3(1.95, 0.51, 0.46),
		Vector3(2.06, 0.375, 0.34), Vector3(2.13, 0.21, 0.19),
		Vector3(body_top, 0.006, 0.006)
	]
	var wool := _mat(wool_color)
	var skin := _mat(face_color)
	var inner := _soft_mat(sheep_ear_inner_color, 0.5)
	var blush := _mat(cheek_color, true)
	var brown := _soft_mat(feature_color, 0.4)

	_put("Torso/Visual", _puffy_body(_coat_mat(), _wool_puffs(), wool_color, _skin))

	# Ears reach out sideways from under the cap, the pink lining facing forward.
	_put("Head/LeftEar", _round_pad(_ear_ellipse(Vector2(-0.80, 1.72), 0.235, 0.145, 0.22), -0.04, 0.10, wool))
	_put("Head/RightEar", _round_pad(_ear_ellipse(Vector2(0.80, 1.72), 0.235, 0.145, -0.22), -0.04, 0.10, wool))
	_put("Head/LeftEar/Inner", _round_pad(_ear_ellipse(Vector2(-0.80, 1.715), 0.150, 0.082, 0.22), -0.128, 0.024, inner))
	_put("Head/RightEar/Inner", _round_pad(_ear_ellipse(Vector2(0.80, 1.715), 0.150, 0.082, -0.22), -0.128, 0.024, inner))

	_put("Head/LeftCheek", _face_oval(-0.385, 1.485, 0.130, 0.130, 0.004, blush))
	_put("Head/RightCheek", _face_oval(0.385, 1.485, 0.130, 0.130, 0.004, blush))
	_put("Head/LeftEye", _face_oval(-0.225, 1.625, 0.042, 0.054, 0.020, brown))
	_put("Head/RightEye", _face_oval(0.225, 1.625, 0.042, 0.054, 0.020, brown))
	# The art gives her only a small round nose: no muzzle patch and no mouth, like BonBon.
	var nose_z := _front_z(0.0, 1.570)
	_put("Head/Muzzle", _round_pad(_ear_ellipse(Vector2(0.0, 1.570), 0.052, 0.036, 0.0), nose_z - 0.012, 0.034, brown))

	# Cream arms and legs; the feet end in soft brown hooves.
	for side in [-1.0, 1.0]:
		var arm := "Arm/Visual" if side < 0 else "Arm_2/Visual"
		var foot := "Foot" if side < 0 else "Foot_2"
		_put(arm, _round_arm(side, 1.10, 0.95, skin, 0.06))
		_put(foot + "/Visual", _round_foot(side, 0.24, -0.09, 0.30, 0.175, 0.195, _point_mat(face_color, sheep_hoof_color, Vector3(side * 0.24, -0.40, -0.09), 0.49, 0.52)))

# The wool, puff by puff: [angle from the front, height, radius, how far it stands out].
# The cap is placed by hand after the art: a scalloped fringe, full sides over the ears and a
# round top. The collar and body are rows whose neighbours differ, so they never read as a grid.
func _wool_puffs() -> Array:
	var puffs: Array = []
	for puff in [
		# fringe
		[-1.02, 1.93, 0.195, 0.120], [-0.50, 1.965, 0.190, 0.125], [0.04, 1.950, 0.200, 0.130], [0.58, 1.965, 0.190, 0.125], [1.08, 1.93, 0.195, 0.120],
		# sides, above the ears
		[-1.50, 1.88, 0.215, 0.145], [1.54, 1.88, 0.215, 0.145],
		# top
		[-0.75, 2.085, 0.225, 0.165], [0.55, 2.090, 0.235, 0.175], [1.75, 2.080, 0.225, 0.160], [3.05, 2.085, 0.240, 0.165], [-2.00, 2.080, 0.230, 0.160], [0.0, 2.160, 0.240, 0.190],
		# back of the head
		[2.10, 1.92, 0.24, 0.135], [2.75, 1.95, 0.25, 0.135], [-2.88, 1.92, 0.25, 0.135], [-2.12, 1.94, 0.24, 0.135],
		[1.78, 1.64, 0.22, 0.110], [2.42, 1.69, 0.25, 0.125], [3.10, 1.65, 0.26, 0.125], [-2.46, 1.68, 0.25, 0.125], [-1.80, 1.64, 0.22, 0.110],
		[1.72, 1.40, 0.21, 0.110], [2.12, 1.43, 0.23, 0.120], [2.80, 1.39, 0.26, 0.125], [-2.78, 1.41, 0.26, 0.125], [-2.10, 1.40, 0.23, 0.120], [-1.74, 1.40, 0.21, 0.110],
	]:
		puffs.append(_surface_puff(-PI * 0.5 + float(puff[0]), float(puff[1]), float(puff[2]), float(puff[3])))
	# [height, count, turn, radius, how far they stand out]
	for row in [[1.12, 9, 0.0, 0.285, 0.130], [0.83, 8, 0.5, 0.345, 0.110], [0.53, 8, 0.0, 0.335, 0.105], [0.34, 7, 0.5, 0.260, 0.075]]:
		for i in range(int(row[1])):
			var vary := sin(float(i) * 2.4 + float(row[0]) * 9.0)
			var theta := -PI * 0.5 + TAU * (float(i) + float(row[2]) + 0.10 * sin(float(i) * 4.1 + float(row[0]) * 5.0)) / float(row[1])
			puffs.append(_surface_puff(theta, float(row[0]) + 0.03 * vary, float(row[3]) * (1.0 + 0.08 * sin(float(i) * 3.7 + float(row[0]) * 4.0)), float(row[4])))
	return puffs

# Bare skin between the fringe and the collar in front; wool colored everywhere else.
func _skin(point: Vector3) -> Color:
	if point.z < 0.08 and point.y > COLLAR_Y - 0.1 and point.y < FRINGE_Y + 0.1:
		return face_color
	return wool_color
