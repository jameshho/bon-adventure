extends Node3D
## A festival that comes for a week and goes by itself (user, 22 Dec 2026: "only build it if it doesn't cost
## too much lag on phone"). First one: Winter evening. Dates, colours and places: data/festivals.json.
##
## Outside its week nothing here is made: day_night.gd reads its usual file and Main keeps `festival` null.
## In its week the town is recoloured once at load (ground, roofs, leaves, windows: materials swapped one for
## one, no extra draws) and three things are added, one draw call each: fir trees, string lights and a little
## snow that the shader moves. No real lights, no shadows, no per-frame script, no collision, nothing saved.
const DATA := "res://data/festivals.json"
const Kit := preload("res://scripts/world/soft_kit.gd")
const SNOW := preload("res://shaders/snow_cover.gdshader")
const SNOWFALL := preload("res://shaders/snowfall.gdshader")
const BULB_GAP := 2.0
## Never snowed on: characters, vehicles, animals and the insides of buildings.
const KEPT := ["People", "Vehicles", "Interior", "LearningDisplays"]

static var _today := "?"

var look: Dictionary
var _swaps := {}
var _flakes: MultiMeshInstance3D

## The festival running now, or "".
static func today() -> String:
	if _today == "?":
		var asked := OS.get_environment("VT_FESTIVAL")
		if OS.has_feature("web"):
			asked = str(JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('festival') || ''", true))
		elif asked == "" and ("--script" in OS.get_cmdline_args() or "-s" in OS.get_cmdline_args()):
			asked = "none" # checks, bakes and pictures always see the plain town
		var date := Time.get_date_dict_from_system()
		_today = pick(all(), asked, "%02d-%02d" % [date.month, date.day])
	return _today

static func all() -> Dictionary:
	var data = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	return data if data is Dictionary else {}

## The festival for a day ("MM-DD"); `asked` (a name, or "none") wins.
static func pick(festivals: Dictionary, asked: String, day: String) -> String:
	if asked != "":
		return asked if festivals.get(asked) is Dictionary else ""
	for title in festivals:
		var one = festivals[title]
		if not one is Dictionary or not one.get("on", false):
			continue
		var first := str(one.from)
		var last := str(one.to)
		if (day >= first and day <= last) if first <= last else (day >= first or day <= last):
			return title
	return ""

## The light file for day_night.gd: the festival's in its week, else `usual`.
static func light(usual: String) -> String:
	var title := today()
	return usual if title == "" else str(all()[title].get("light", usual))

func setup(town: Node3D) -> void:
	look = all()[today()]
	name = "Festival"
	town.add_child(self)
	_trees()
	_strings(town)
	_snowfall()

## Recolours what stands under `root`, after render_culling.gd has made its batches.
func dress(root: Node) -> void:
	var pending: Array = [root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node == self or str(node.name) in KEPT or node.is_in_group("figures") or node.is_in_group("driveable_vehicles"):
			continue
		pending.append_array(node.get_children())
		if not (node is MeshInstance3D or node is MultiMeshInstance3D):
			continue
		if node.material_override != null:
			node.material_override = _swap(node.material_override)
		elif node is MeshInstance3D and node.mesh != null:
			for i in node.mesh.get_surface_count():
				var now: Material = node.get_active_material(i)
				var then := _swap(now)
				if then != now:
					node.set_surface_override_material(i, then)

func _swap(material: Material) -> Material:
	if material == null or _swaps.has(material):
		return _swaps.get(material)
	var result: Material = material
	if material is ShaderMaterial and material.shader != null:
		var file: String = material.shader.resource_path.get_file()
		var paint: Dictionary = look.ground.get(file, {})
		if file == "window_glass.gdshader" and int(material.get_shader_parameter("outside_face")) != 0:
			paint = {"outside_tint": look.window}
		if not paint.is_empty():
			result = material.duplicate()
			for key in paint:
				result.set_shader_parameter(key, Color(str(paint[key])))
			if paint.has("outside_tint"):
				result.set_shader_parameter("outside_reflection", .05)
	elif material is StandardMaterial3D and material.resource_name.begins_with("Window glass"):
		# Glass nobody looks through: a lit room behind it.
		result = material.duplicate()
		result.albedo_color = Color(str(look.window))
		result.vertex_color_use_as_albedo = false
		result.emission_enabled = true
		result.emission = result.albedo_color
		result.emission_energy_multiplier = .45
	elif material is StandardMaterial3D and not material.emission_enabled and not material.uv1_triplanar \
			and material.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and material.shading_mode == BaseMaterial3D.SHADING_MODE_PER_PIXEL \
			and material.cull_mode != BaseMaterial3D.CULL_FRONT and material.next_pass == null and not material.normal_enabled:
		result = ShaderMaterial.new()
		result.shader = _cover(material.cull_mode == BaseMaterial3D.CULL_DISABLED, material.albedo_texture != null)
		if material.albedo_texture != null:
			result.set_shader_parameter("picture", material.albedo_texture)
			result.set_shader_parameter("uv_scale", Vector2(material.uv1_scale.x, material.uv1_scale.y))
			result.set_shader_parameter("uv_offset", Vector2(material.uv1_offset.x, material.uv1_offset.y))
		result.set_shader_parameter("albedo", material.albedo_color)
		result.set_shader_parameter("roughness", material.roughness)
		result.set_shader_parameter("metallic", material.metallic)
		result.set_shader_parameter("specular", material.metallic_specular)
		result.set_shader_parameter("vertex_colours", material.vertex_color_use_as_albedo)
		result.set_shader_parameter("vertex_srgb", material.vertex_color_is_srgb)
		result.set_shader_parameter("snow", Color(str(look.snow)))
	_swaps[material] = result
	# A part added later may share a batch that is already dressed.
	_swaps[result] = result
	return result

## The snow shader, seen from both sides or with a picture only where the old material was.
var _covers := {}
func _cover(two_sided: bool, picture: bool) -> Shader:
	if not two_sided and not picture:
		return SNOW
	var key := [two_sided, picture]
	if not _covers.has(key):
		var code: String = SNOW.code
		if two_sided:
			code = code.replace("cull_back", "cull_disabled").replace("0.75, up.y)", "0.75, abs(up.y))")
		if picture:
			code = code.replace("shader_type spatial;", "shader_type spatial;\n#define PICTURE")
		var shader := Shader.new()
		shader.code = code
		_covers[key] = shader
	return _covers[key]

## day_night.gd tells when the player goes in or comes out: no snow falls or lies in a room.
func set_indoors(inside: bool) -> void:
	if _flakes.visible != inside:
		return
	_flakes.visible = not inside
	RenderingServer.global_shader_parameter_set(&"snow_lies", 0.0 if inside else 1.0)

func _trees() -> void:
	var kit = Kit.new()
	kit.begin()
	kit.cyl(Vector3(0, .25, 0), Vector3(.42, .5, .42), "7a5a43", 0, Vector3.ZERO, 6)
	for i in 4:
		var wide := 2.7 - i * .58
		kit.cyl(Vector3(0, .95 + i * .72, 0), Vector3(wide, 1.05, wide), "4f8a72", 0, Vector3.ZERO, 9, .18)
		kit.cyl(Vector3(0, 1.25 + i * .72, 0), Vector3(wide * .55 + .07, .47, wide * .55 + .07), "edf2ff", 0, Vector3.ZERO, 9, .30)
	kit.ball(Vector3(0, 3.85, 0), Vector3(.42, .42, .42), "ffd58a", 0, Vector3.ZERO, 6)
	var places: Array[Transform3D] = []
	for at in look.trees:
		places.append(Transform3D(Basis(Vector3.UP, places.size() * 1.3), Vector3(at[0], at[1], at[2])))
	_multi("Fir trees", kit.finish("Fir tree"), places)

## Bulbs along each string of the data, between neighbouring street lamps, and round the fir trees.
func _strings(town: Node3D) -> void:
	var into := town.global_transform.affine_inverse()
	var lines: Array = []
	for s in look.strings:
		lines.append([Vector3(s[0][0], s[0][1], s[0][2]), Vector3(s[1][0], s[1][1], s[1][2])])
	var lamps: Array[Vector3] = []
	for lamp: Node3D in town.find_children("Streetlight lamp*", "Node3D", true, false):
		lamps.append(into * lamp.global_position)
	for i in lamps.size():
		var nearest := -1
		for j in range(i + 1, lamps.size()):
			var far := lamps[i].distance_to(lamps[j])
			if far > 4.0 and far < float(look.string_reach) and (nearest < 0 or far < lamps[i].distance_to(lamps[nearest])):
				nearest = j
		if nearest >= 0:
			lines.append([lamps[i] + Vector3.UP * .25, lamps[nearest] + Vector3.UP * .25])
	var places: Array[Transform3D] = []
	for line in lines:
		var length: float = line[0].distance_to(line[1])
		var count := maxi(int(length / BULB_GAP), 2)
		for i in count + 1:
			var t := float(i) / count
			places.append(Transform3D(Basis.IDENTITY, line[0].lerp(line[1], t) + Vector3.DOWN * length * .045 * 4.0 * t * (1.0 - t)))
	for at in look.trees:
		for i in 18:
			var t := i / 18.0
			var a := t * TAU * 2.6
			places.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * .9), Vector3(at[0], at[1] + .75 + t * 2.7, at[2]) + Vector3(cos(a), 0, sin(a)) * (1.32 - t * 1.05)))
	var bulb := _gem(.075)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.vertex_color_use_as_albedo = true
	bulb.surface_set_material(0, glow)
	var strings := _multi("String lights", bulb, places, true)
	for i in places.size():
		strings.multimesh.set_instance_color(i, Color(str(look.bulbs[i % look.bulbs.size()])).srgb_to_linear())

func _snowfall() -> void:
	var flake := _gem(.045)
	var falling := ShaderMaterial.new()
	falling.shader = SNOWFALL
	flake.surface_set_material(0, falling)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = flake
	many.instance_count = int(look.flakes)
	var random := RandomNumberGenerator.new()
	random.seed = 24
	for i in many.instance_count:
		many.set_instance_transform(i, Transform3D.IDENTITY)
		many.set_instance_custom_data(i, Color(random.randf(), random.randf(), random.randf(), random.randf()))
	_flakes = MultiMeshInstance3D.new()
	_flakes.name = "Snowfall"
	_flakes.multimesh = many
	_flakes.custom_aabb = AABB(Vector3.ONE * -4000, Vector3.ONE * 8000)
	_flakes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_flakes)

func _multi(title: String, mesh: Mesh, places: Array[Transform3D], colours := false) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = colours
	many.mesh = mesh
	many.instance_count = places.size()
	for i in places.size():
		many.set_instance_transform(i, places[i])
	var node := MultiMeshInstance3D.new()
	node.name = title
	node.multimesh = many
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

## Eight triangles: small enough on screen to read as round.
static func _gem(radius: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for corner in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]:
		tool.set_normal(corner)
		tool.add_vertex(corner * radius)
	for face in [[2, 4, 0], [2, 1, 4], [2, 5, 1], [2, 0, 5], [3, 0, 4], [3, 4, 1], [3, 1, 5], [3, 5, 0]]:
		for index in face:
			tool.add_index(index)
	return tool.commit()
