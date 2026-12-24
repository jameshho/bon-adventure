extends Node3D
## Storybook clouds, and stars at night (Judgment looks round, 23 Dec 2026). The town's own cloud puffs
## stand 100 m and more away, so a phone (80 m view in fog) had an empty sky, and nights had no stars anywhere.
## Mountains across the sea since the outdoors round of the same day (docs/evidence/outdoors-20261223/README.md).
## Three small meshes that shaders/sky_decor.gdshader keeps around the camera: two draws by day, three at night.
## No script per frame, light, shadow, collision or see-through layer. day_night.gd owns the colours.
const SHADER := preload("res://shaders/sky_decor.gdshader")
## Each cloud: compass angle and height above the horizon (degrees), size (share of the distance).
const CLOUDS := [[12, 17, .15], [52, 25, .10], [95, 15, .13], [138, 23, .16], [176, 16, .11], [214, 27, .13], [252, 15, .15], [291, 22, .10], [330, 14, .12]]
## The puffs of one cloud: across, up, radius (in cloud sizes). A flat row below, a hump on top.
const PUFFS := [[-.78, .20, .20], [-.42, .30, .30], [.02, .42, .42], [.46, .29, .29], [.80, .18, .18]]
const CORNERS := 16
const STARS := 130
## Two ridges all around: share of the distance, highest top (degrees), haze at the top (0 to 1), and a start that
## makes them differ. Where a ridge falls below the horizon the sea stays open.
const RIDGES := [[.995, 7.5, .5, 1.7], [.975, 4.6, .12, 4.1]]
const RIDGE_STEPS := 90
## The fog's own colour, bluer and darker, so the mountains follow every hour.
const MOUNTAIN := Color(.66, .84, .90)

var clouds: MeshInstance3D
var stars: MeshInstance3D
var mountains: MeshInstance3D

func _init() -> void:
	name = "Sky decor"
	clouds = _view("Sky clouds", _cloud_mesh(), 0.0)
	stars = _view("Stars", _star_mesh(), .3)
	stars.visible = false
	mountains = _view("Mountains", _mountain_mesh(), 0.0)

## One write per change of the hour: cloud colour, the sky behind them, how dark it is (0 to 1) and the haze at the horizon.
func paint(cloud: Color, sky: Color, night: float, haze: Color) -> void:
	mountains.material_override.set_shader_parameter("light", haze)
	mountains.material_override.set_shader_parameter("shade", haze * MOUNTAIN)
	clouds.material_override.set_shader_parameter("light", cloud)
	clouds.material_override.set_shader_parameter("shade", cloud.lerp(sky, .4))
	stars.visible = night > .7
	if stars.visible:
		stars.material_override.set_shader_parameter("light", sky.lerp(Color("fff6da"), smoothstep(.7, 1.0, night)))
		stars.material_override.set_shader_parameter("shade", sky.lerp(Color("bcd0ff"), smoothstep(.7, 1.0, night)))

## `far`: the camera's far limit in metres.
func set_reach(far: float) -> void:
	for view in [clouds, stars, mountains]:
		view.material_override.set_shader_parameter("reach", far * .92)

func _view(title: String, mesh: ArrayMesh, twinkle: float) -> MeshInstance3D:
	var view := MeshInstance3D.new()
	view.name = title
	view.mesh = mesh
	view.material_override = ShaderMaterial.new()
	view.material_override.shader = SHADER
	view.material_override.set_shader_parameter("twinkle", twinkle)
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The mesh stands wherever the camera is: never culled by its stored place.
	view.custom_aabb = AABB(Vector3.ONE * -4000, Vector3.ONE * 8000)
	add_child(view)
	return view

static func _direction(compass: float, height: float) -> Vector3:
	var a := deg_to_rad(compass)
	var h := deg_to_rad(height)
	return Vector3(sin(a) * cos(h), sin(h), cos(a) * cos(h))

## Flat discs that face the camera, shaded by height so a cloud reads as one soft shape with a flat foot.
static func _cloud_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for cloud in CLOUDS:
		var middle := _direction(cloud[0], cloud[1])
		var right := Vector3.UP.cross(middle).normalized()
		var up := middle.cross(right)
		var rim := func(puff: Array, k: int) -> Vector2:
			var a := TAU * k / CORNERS
			return Vector2(puff[0] + cos(a) * puff[2], maxf(puff[1] + sin(a) * puff[2], 0.0))
		for puff in PUFFS:
			for k in range(1, CORNERS - 1):
				for at: Vector2 in [rim.call(puff, 0), rim.call(puff, k), rim.call(puff, k + 1)]:
					tool.set_color(Color(smoothstep(0.0, .5, at.y), 0, 0))
					tool.set_normal(-middle)
					tool.add_vertex(middle + (right * at.x + up * at.y) * float(cloud[2]))
	return tool.commit()

## Rounded hills in two bands, each fading into the haze at its foot.
static func _mountain_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ridge in RIDGES:
		var top := func(k: int) -> float:
			var a := TAU * k / RIDGE_STEPS
			var hills := .5 + .22 * sin(a * 3.0 + ridge[3]) + .16 * sin(a * 7.0 + ridge[3] * 2.0) + .08 * sin(a * 13.0 + ridge[3] * 3.0)
			return float(ridge[1]) * hills
		for k in RIDGE_STEPS:
			var next := (k + 1) % RIDGE_STEPS
			if top.call(k) < .2 and top.call(next) < .2:
				continue
			var corners := []
			for side in [[k, false], [k, true], [next, true], [next, false]]:
				var height: float = maxf(top.call(side[0]), 0.0) if side[1] else -1.2
				corners.append([_direction(360.0 * side[0] / RIDGE_STEPS, height) * float(ridge[0]), float(ridge[2]) if side[1] else 1.0])
			for i in [0, 1, 2, 0, 2, 3]:
				tool.set_color(Color(corners[i][1], 0, 0))
				tool.set_normal(Vector3.UP)
				tool.add_vertex(corners[i][0])
	return tool.commit()

static func _star_mesh() -> ArrayMesh:
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in STARS:
		var middle := _direction(random.randf() * 360.0, rad_to_deg(asin(random.randf_range(.14, .97))))
		var right := Vector3.UP.cross(middle).normalized()
		var up := middle.cross(right)
		var size := .0034 + .0040 * pow(random.randf(), 3.0)
		var tint := Color(random.randf(), random.randf(), 0)
		for corner in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.UP, Vector2.DOWN, Vector2.LEFT]:
			tool.set_color(tint)
			tool.set_normal(middle)
			tool.add_vertex(middle + (right * corner.x + up * corner.y) * size)
	return tool.commit()
