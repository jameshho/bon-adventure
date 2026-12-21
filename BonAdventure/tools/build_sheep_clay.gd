extends SceneTree
## Builds the farm's clay sheep from the sculpted model of 21 Dec 2026
## (docs/evidence/sheep-sdf-20261221/: sculpt.py, then export_glb.py with "game"):
##   scenes/animals/sheep_clay.tscn          the still display (same node names as before)
##   scenes/animals/sheep_clay_rigged.scn    the walking sheep the zoo uses (clay_animator.gd)
##   godot --headless --path . --script res://tools/build_sheep_clay.gd
## The sculpt is 1 unit = 100 blueprint px with the sheep's left at +x; the game model faces -Z
## with its feet on y = 0 and is SHEEP_HEIGHT tall. The first sheep (24 Nov 2026,
## scripts/characters/sheep_clay.gd) is no longer built; its script stays as the record.
const ClaySave := preload("res://tools/clay_save.gd")
const Bake := preload("res://tools/clay_rig_bake.gd")
const SOURCE := "res://docs/evidence/sheep-sdf-20261221/sheep_game.glb"
const EYE_PICTURE := "res://scenes/animals/clay_meshes/sheep_eye.png"
const SHEEP_HEIGHT := 1.05      # park_animals.gd ANIMAL_HEIGHTS "Sheep"
const SCULPT_TOP := 3.48        # the sculpt's wool top
const K := SHEEP_HEIGHT / SCULPT_TOP
## display node: the sculpt parts joined in it
const PARTS := {"Wool": ["wool"], "Body": ["head", "legs"], "Hooves": ["hooves"], "Ears": ["ears"], "Nose": ["nose"],
	"Face details": ["brows", "lashes", "mouth", "nostrils"]}
const LEGS := ["leg_fl", "leg_fr", "leg_bl", "leg_br"]

## Sculpt point (x = the sheep's left, y toward the tail, z up) -> model space.
static func M(x: float, y: float, z: float) -> Vector3:
	return Vector3(-x, z, y) * K

func _initialize() -> void:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(ProjectSettings.globalize_path(SOURCE), state) != OK:
		quit(1)
		return
	var source := document.generate_scene(state)
	var display := _display(source)
	source.free()
	var result := ClaySave.save(display, "sheep", "res://scenes/animals/sheep_clay.tscn")
	if result == OK:
		result = _rig(display)
	display.free()
	quit(result)

func _display(source: Node) -> Node3D:
	var root := Node3D.new()
	root.name = "SheepClayDisplay"
	root.set_meta("source", "User's Sheep Character Blueprint, sculpted 21 Dec 2026 (docs/evidence/sheep-sdf-20261221)")
	var clay := _material(.86)
	for title: String in PARTS:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part: String in PARTS[title]:
			_add(tool, _source_mesh(source, part), Transform3D.IDENTITY, true)
		tool.index()
		var mi := MeshInstance3D.new()
		mi.name = title
		mi.mesh = tool.commit()
		mi.material_override = _material(.7) if title == "Face details" else clay
		if title == "Face details":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	# Each eye on its own node: x sideways, y up the eye (plush_life.gd blinks along it), z outward.
	var glossy := StandardMaterial3D.new()
	glossy.albedo_texture = load(EYE_PICTURE)
	glossy.roughness = .25
	glossy.metallic_specular = .35
	for side in [["LeftEye", "eye_left", 1.0], ["RightEye", "eye_right", -1.0]]:
		var mesh := _source_mesh(source, side[1])
		var z := Vector3(-.70 * side[2], 0, -.714).normalized()
		var frame := Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP, z), _place(mesh.get_aabb().get_center()))
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		_add(tool, mesh, frame.affine_inverse(), false)
		tool.index()
		var eye := MeshInstance3D.new()
		eye.name = side[0]
		eye.mesh = tool.commit()
		eye.transform = frame
		eye.material_override = glossy
		eye.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(eye)
	var body := StaticBody3D.new()
	body.name = "Footprint"
	var shape := CollisionShape3D.new()
	shape.name = "Shape"
	var box := BoxShape3D.new()
	box.size = Vector3(.75, SHEEP_HEIGHT, 1.1)
	shape.shape = box
	shape.position = Vector3(0, SHEEP_HEIGHT * .5, -.04)
	body.add_child(shape)
	root.add_child(body)
	for node in root.find_children("*", "", true, false):
		node.owner = root
	return root

## A glTF point (x left, y up, z forward) -> model space (turned round, scaled).
static func _place(p: Vector3) -> Vector3:
	return Vector3(-p.x, p.y, -p.z) * K

static func _source_mesh(source: Node, part: String) -> Mesh:
	var node := source.find_child(part, true, false)
	assert(node != null, "build_sheep_clay: no part " + part)
	var mesh = node.mesh
	return mesh.get_mesh() if mesh is ImporterMesh else mesh

static func _add(tool: SurfaceTool, mesh: Mesh, after: Transform3D, coloured: bool) -> void:
	var a := mesh.surface_get_arrays(0)
	var order: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in order:
		var n: Vector3 = a[Mesh.ARRAY_NORMAL][i]
		tool.set_normal(after.basis * Vector3(-n.x, n.y, -n.z))
		if coloured:
			tool.set_color((a[Mesh.ARRAY_COLOR][i] as Color).linear_to_srgb())
		else:
			tool.set_uv(a[Mesh.ARRAY_TEX_UV][i])
		tool.add_vertex(after * _place(a[Mesh.ARRAY_VERTEX][i]))

static func _material(roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = roughness
	return m

func _rig(display: Node3D) -> Error:
	var bones := [
		{"name": "root", "parent": "", "pivot": Vector3.ZERO, "shapes": []},
		{"name": "body", "parent": "root", "pivot": M(0, .1, 1.35), "shapes": [
			[M(0, -.45, 1.30), M(0, .55, 1.35), .85 * K], [M(0, -.75, 1.2), M(0, -.75, 1.2), .6 * K]]},
		{"name": "head", "parent": "body", "pivot": M(0, -.55, 1.95), "shapes": [
			[M(0, -1.2, 2.2), M(0, -.6, 2.75), .72 * K], [M(0, -1.75, 2.0), M(0, -1.75, 2.0), .22 * K]]},
		{"name": "tail", "parent": "body", "pivot": M(0, 1.22, 1.56), "shapes": [[M(0, 1.5, 1.56), M(0, 1.5, 1.56), .3 * K]]},
	]
	var spots := [Vector2(.39, -.65), Vector2(-.39, -.65), Vector2(.39, .57), Vector2(-.39, .57)]
	for k in 4:
		bones.append({"name": LEGS[k], "parent": "root", "pivot": M(spots[k].x, spots[k].y, 1.0),
			"shapes": [[M(spots[k].x, spots[k].y, .1), M(spots[k].x, spots[k].y, .7), .26 * K]]})
	for side in [["ear_l", 1.0], ["ear_r", -1.0]]:
		bones.append({"name": side[0], "parent": "head", "pivot": M(.62 * side[1], -.8, 2.5),
			"shapes": [[M(.8 * side[1], -.72, 2.42), M(1.25 * side[1], -.42, 2.2), .2 * K]]})
	var spec := {
		"bones": bones, "blend": .08 * K,
		"parts": {"Wool": ["body", "head", "tail"], "Body": ["head"] + LEGS, "Ears": ["head", "ear_l", "ear_r"], "Hooves": LEGS, "Nose": "head"},
		"blends": {"Wool": .16 * K},
		"keep": ["Footprint"], "merge": true, "on_head": ["LeftEye", "RightEye", "Face details"],
	}
	var settings := {"leg_length": 1.0 * K, "swing_deg": 20.0, "lift": .09 * K, "bob": .04 * K, "roll_deg": 2.0,
		"head_turn_deg": 20.0, "ear_deg": 9.0, "tail_deg": 9.0}
	return Bake.bake("sheep", "SheepClayRigged", display, spec, settings, "tools/build_sheep_clay.gd")
