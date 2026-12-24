extends Node
## Day-night cycle (9 Nov 2026; guide: docs/guides/performance/README.md#day-night-cycle--9-november-2026).
## Owns the town's only sun ("Soft daylight", a child of Main so render_culling.gd finds it), the
## WorldEnvironment and its procedural sky, and blends them through the keyframes in
## data/day_night.json (cycle length, colours, sun path, lamp glow).
##
## Cost model (performance first): no extra lights are made. While time runs, everything is
## refreshed together REFRESH_INTERVAL times a second, and only values that changed are written;
## a paused clock writes nothing. At night the same DirectionalLight3D is a dim moon without
## shadows. Lamps glow through one shared emissive material per original lamp material, so a
## whole street turns on with one property write (batched MultiMeshes keep that material).
## Interiors stay warm and readable: a few rays from the player every INDOOR_PROBE_INTERVAL
## seconds tell whether a roof and walls are around, and the "indoor" ambient fill then blends in
## (the moon fades too, so it does not shine through roofs; since 25 Nov 2026 the sun as well, as
## there are no shadows to stop it). The sun's direction and colour and the sky are never changed
## indoors (user, 9 Nov 2026: indoors at night lit the outside like noon).
## The fill is local (user, 10 Nov 2026: the street seen through the hospital door was still lit
## like day while the same street seen outdoors was night): the global ambient always keeps the
## outdoor value, and up to FILL_PROBES ReflectionProbes ("Indoor fill", ambient colour only,
## capture nothing) cover the building around the player (_fit_room()). Pixels inside their
## boxes take the indoor fill and everything outside the walls keeps the time of day's light.
## No light is added, and the probes are hidden outdoors.
## Since 30 Nov 2026 the boxes come from the building's own covered floor plan, measured once per
## building and kept, so every spot inside a building is lit the same whatever door the player
## used (user screenshots: hospital stairs half lit, chapel lit along a 1 m strip of the aisle,
## pizzeria kitchen left in night light; see "The indoor fill" above _fit_room()).
## The renderer allocates the whole reflection atlas for them, so project.godot keeps that atlas
## at FILL_PROBES (2) slots of 16 px, plus one for unit_warmup.gd's warm-up probe (18 Nov 2026: the defaults, 64 slots of 256 px, cost 257 MB
## of GPU memory; see docs/guides/performance/README.md). The Compatibility renderer blends at
## most two probes on one mesh, so FILL_PROBES stays 2.
##
## Use: Main.build_world() calls setup(main); Main._ready() calls bind_town(apartment, player)
## before the render batchers run. The clock (scripts/ui/day_clock.gd) uses set_time(),
## step_hours(), pause(), resume() and the time_changed / paused_changed signals.
## Extend: give any node the group NIGHT_LIGHT_GROUP before bind_town() and its meshes glow at
## night like the streetlights, or SKY_CLOUD_GROUP and its meshes take the clouds' tint.
## The sky decor follows the light too (user, 9 Nov 2026): the baked "Sky sun" disc leaves the
## batched town and sits in the light's direction from the camera (the sun by day, a pale moon by
## night; one transform write per frame), and the cloud puffs share one unshaded material whose
## colour is a keyframe value. Neither adds a light or a draw call. Since 21 Nov 2026 (user: the
## sun looked outdated) the disc is a soft glow (shaders/sky_disc.gdshader) on a camera-facing quad
## just inside the camera's far limit, so all scenery covers it, and it sinks into the haze colour
## at the horizon instead of being cut off by the nearby ground.
## Window glass reflects the hour's sky (P3-20, 25 Nov 2026) through one global shader parameter
## (GLASS_SKY), so every glass material follows with one write and no per-window work.

signal time_changed(minute: int)
signal paused_changed(paused: bool)

const DATA_PATH := "res://data/day_night.json"
const SkyDecor := preload("res://scripts/world/sky_decor.gd")
const WindowLight := preload("res://scripts/world/window_light.gd")
const GameClock := preload("res://scripts/learning/game_clock.gd")
const DAY_MINUTES := 1440.0
## Seconds of real time between lighting refreshes while the clock runs. At the default 48-minute
## day the sun moves about 0.05 degrees per refresh.
const REFRESH_INTERVAL := 0.25
## The sun (and moon) turns in steps of this many game minutes, not with every refresh: each turn
## re-renders the shadow map from a new angle, and small continuous turns made shadow edges
## shimmer (user, 9 Nov 2026: flicker in the background). Five minutes is about 1 degree
## (yaw_per_hour 12), a jump every 10 s at the default 48-minute day (user: 30 minutes on
## 9 Nov 2026, was 20; 48 on 25 Nov 2026). Colours, sky and lamps still blend at every refresh.
## (No sun shadows since 23 Nov 2026; the steps stay.)
const SUN_STEP_MINUTES := 5.0
## The sky colour window glass reflects (materials/glass/window_glass.gdshader; a global shader
## parameter declared in project.godot) and how far from the horizon colour toward the top it is.
const GLASS_SKY := &"glass_sky_colour"
const GLASS_SKY_MIX := 0.3
var _glass_sky := Color(0, 0, 0, 0)
## The light of rooms baked into the buildings (tools/light_bake.gd, 13 Dec 2026), linear.
const ROOM_LIGHT := &"room_light"
var _room_light := Vector3(-1, -1, -1)
## A game can ask for rarer, sliding steps while it holds the player in one view
## (set_sun_steps(); mahjong: about every 30 s with a 1 s slide). Time itself runs the same.
var sun_step_minutes := SUN_STEP_MINUTES
var sun_slide_seconds := 0.0
var _sun_tween: Tween
var _sun_goal := Vector3.ZERO
const INDOOR_PROBE_INTERVAL := 0.25
## Indoor/outdoor ambient blend per second (about 1 s for a full change, so the doorway is soft).
const INDOOR_BLEND_SPEED := 1.0
const INDOOR_RAY_LENGTH := 30.0
## How far the side rays look for walls (the airport hall and supermarket are about 40 m wide).
const INDOOR_WALL_REACH := 40.0
## The indoor fill (_fit_room()): the building's floor plan is measured in cells FILL_CELL
## wide, at most FILL_MAX_CELLS of them within FILL_REACH of the player, FILL_RAYS_PER_FRAME
## rays a frame. It is covered by at most FILL_PROBES boxes, each reaching FILL_HEIGHT above and
## below the player's head. Outer faces are pulled in up to FILL_SNAP to the outer walls (rays at
## the head and FILL_LOW lower, under window sills) and end FILL_OUTSIDE outside the wall line,
## so windows and their surrounds set in the wall keep the fill while the street seen through a
## door keeps the time of day (the wall: FILL_WALL_SHARE of the hits within FILL_WALL_SPREAD,
## _snap_face()). Outdoors the probes are hidden, so the wall's outside never shows the fill. A kept floor plan is used again within
## FILL_REUSE_HEIGHT of the height it was measured at; at most FILL_KEPT are kept.
const FILL_PROBES := 2
const FILL_CELL := 1.0
const FILL_MAX_CELLS := 5000
const FILL_REACH := 70.0
const FILL_RAYS_PER_FRAME := 150
const FILL_HEIGHT := 30.0
const FILL_SNAP := 1.6
const FILL_LOW := 1.0
const FILL_REUSE_HEIGHT := 3.0
const FILL_KEPT := 40
const FILL_WALL_SHARE := 0.3
const FILL_WALL_SPREAD := 0.3
const FILL_OUTSIDE := 0.3
const _FILL_STEPS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## The sun and moon fade indoors (no shadows stop them at the roof; sun since 25 Nov 2026,
## improvement plan GFX-03); this share of their strength is added to the outdoor ambient
## meanwhile, so the street seen through a door is about as bright as when standing in it.
const LIGHT_FILL_SHARE := 0.5
## Lamp heads that glow at night (baked base world): the 19 streetlight heads and the 8 bridge globes.
const LAMP_PATTERNS: Array[String] = ["Streetlight lamp*", "Bridge globe lamp*"]
const LAMP_NAME := "^(Streetlight lamp|Bridge globe lamp)\\d*$"
const NIGHT_LIGHT_GROUP := "night_lights"
## Glowing lamp heads stay visible this far (render_culling would hide them at 60 m).
const LAMP_RANGE := 140.0
## Sky decor in the baked base world: the sun disc and the cloud puffs (word "cloud", platforms).
const SKY_DISC_NAME := "Sky sun"
const CLOUD_PATTERNS: Array[String] = ["Cloud puff*", "Northern sky cloud*"]
const SKY_CLOUD_GROUP := "sky_clouds"
## The sky disc floats this share of the active camera's far limit away (behind every drawn
## object, so scenery always covers it), with a core radius of DISC_RADIUS of that distance
## (about the size the old fixed disc looked from the town centre).
const DISC_SHADER := preload("res://shaders/sky_disc.gdshader")
const DISC_FAR_SHARE := 0.9
const DISC_RADIUS := 0.045
## Core radius as a share of the quad's half size (the rest is halo); halo strength of the sun and
## of the moon.
const DISC_CORE := 0.28
const SUN_GLOW := 0.8
const MOON_GLOW := 0.35
## Near the horizon (sine of the disc's elevation): it fades out between these two heights, and
## its colour sinks this far into the haze colour below DISC_HAZE_TOP.
const DISC_FADE_LOW := -0.04
const DISC_FADE_HIGH := 0.02
const DISC_HAZE_TOP := 0.25
const DISC_HAZE := 0.4
## Distance fog thickens from this share of the view distance to fully opaque at it,
## so the far cut is hidden in the sky-coloured haze (the fog colour follows the time of day).
const VIEW_FOG_BEGIN_SHARE := 0.4
const VIEW_FOG_CURVE := 1.6
## With no view distance (the town map bake): a faint exponential haze.
const HAZE_DENSITY := 0.0005
## The flight sky (25 Nov 2026, improvement plan GFX-04): above the on-foot view distance
## (render_culling.gd VIEW_DISTANCE, 130 m) the view grows with height and the fogged ground met
## the sky in a hard line at the horizon. Over FLIGHT_SKY_RANGE metres of extra view the sky's
## horizon colour turns to the fog colour, its gradient widens (sky_curve from the on-foot SKY_CURVE)
## and the depth fog veils the sky by up to FLIGHT_FOG_SKY. Stepped in FLIGHT_SKY_STEPS, so a climb
## re-renders the sky a few times, not every frame. On foot nothing changes.
const FLIGHT_SKY_FROM := 130.0
const FLIGHT_SKY_RANGE := 150.0
const FLIGHT_SKY_STEPS := 10.0
const SKY_CURVE := 0.15
const FLIGHT_SKY_CURVE := 0.6
const FLIGHT_FOG_SKY := 0.3

## Real minutes for one full game day (data/day_night.json cycle_minutes; user, 25 Nov 2026: 48,
## a little slower than 30, so the HUD clock ticks half an hour every real minute).
var cycle_minutes := 48.0
## Fixed looks (7 Dec 2026, user, phone lag round 11: "change lighting every 15m playing time").
## data/day_night.json "looks" lists hours of the day; with it the clock no longer runs: the town
## holds one look and moves to the next every look_minutes of play (paused time and closed
## tabs do not count), sliding through the keyframes for look_blend_seconds. Between changes the
## lighting is not touched at all. An empty list keeps the old continuous day (cycle_minutes).
var looks: Array[float] = []
var look_minutes := 15.0
var look_blend_seconds := 4.0
var _look_index := 0
var _look_played := 0.0
var _blend_from := 0.0
var _blend_span := 0.0
var _blend_left := 0.0
## The HUD clock shows the time in steps of this many game minutes (user, 25 Nov 2026: a tick
## every 30 minutes instead of a changing minute). The time itself, the light and clock_minute()
## stay continuous; only shown_minute() and the time_changed signal step.
const CLOCK_TICK_MINUTES := 30
## Game time of day in minutes after midnight, 0 <= minutes < 1440.
var minutes := 720.0
var paused := false
var sun: DirectionalLight3D
var environment: Environment
var sky_material: ProceduralSkyMaterial
var lamp_materials: Array[StandardMaterial3D] = []
## The sun/moon disc (moved out of the town) and the clouds' shared tinted material(s).
var sky_disc: MeshInstance3D
## Clouds near and far for every view distance, and the stars (sky_decor.gd).
var sky_decor: SkyDecor
var _windows := Vector2(-1.0, -1.0)
var disc_material: ShaderMaterial
var cloud_materials: Array[StandardMaterial3D] = []
## 0 outdoors, 1 under a roof (blended).
var indoor := 0.0
## The indoor fill: up to FILL_PROBES ReflectionProbes whose boxes cover the building around
## the player; room_probe is the first (checks read it).
var room_probes: Array[ReflectionProbe] = []
var room_probe: ReflectionProbe
## The view distance (set_view_distance()); 0 = unlimited.
var view_distance := 0.0
## 0 on foot, 1 high in the air (the flight sky, FLIGHT_SKY_FROM).
var flight_sky := 0.0

var _keys: Array = []
var _sun_path: Dictionary = {}
var _indoor_color := Color("fff4e4")
var _indoor_energy := 0.54
var _lamp_color := Color("ffd58a")
var _lamp_energy := 2.2
var _outdoor_color := Color.WHITE
var _outdoor_energy := 0.5
var _outdoor_light := Color.WHITE
var _outdoor_light_energy := 0.0
var _night := false
var _lamp_level := -1.0
var _shown_minute := -1
var _since_refresh := 0.0
var _since_probe := 0.0
var _indoor_target := 0.0
## The festival in its week (festival.gd), else null.
var festival
var _player: Node3D
var _ray: PhysicsRayQueryParameters3D
var _fit_ray: PhysicsRayQueryParameters3D
var _disc_dir := Vector3.UP
## Measured buildings, kept for the session: {"head": Vector3, "boxes": Array of [Transform3D, size]}.
var _fits: Array = []
## The floor plan being measured (empty when none): head, basis, queue, next, seen, covered.
var _job: Dictionary = {}
var _last_job_from := Vector3.INF


## Builds the sun, sky and environment under `game` and starts at the shared "now" (game_clock.gd),
## so the HUD clock and the airport board agree at launch.
func setup(game: Node) -> void:
	_load(preload("res://scripts/world/festival.gd").light(DATA_PATH))
	sun = DirectionalLight3D.new()
	sun.name = "Soft daylight"
	# No sun shadows: one graphics setting that runs on a phone (23 Nov 2026, render_culling.gd).
	sun.shadow_enabled = false
	# Not drawn in the sky: a dim sun's halo darkens a sunset sky, and a sky that ignores the
	# light is not re-rendered while the sun moves.
	sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	game.add_child(sun)
	sky_material = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = sky_material
	# Rough materials only see the blurry radiance mips; 64 px keeps sky updates cheap.
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	var world := WorldEnvironment.new()
	environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	# Warm colour fill keeps interiors stable; sky-sourced ambient washes them out.
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.fog_enabled = true
	environment.fog_density = HAZE_DENSITY
	environment.fog_sky_affect = 0.0
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.adjustment_enabled = true
	environment.adjustment_saturation = 1.1
	environment.adjustment_contrast = 1.08
	environment.adjustment_brightness = 0.9
	world.environment = environment
	game.add_child(world)
	sky_decor = SkyDecor.new()
	add_child(sky_decor)
	# Fixed looks: start on the look in force at the shared "now".
	var start := float(GameClock.shared().now)
	set_time(looks[look_at(start)] * 60.0 if not looks.is_empty() else start)


## Gives the lamp heads their glow material and starts the indoor probe. Runs once, before
## garden_rendering.gd and render_culling.gd batch the town (they keep the material).
func bind_town(town: Node3D, player: Node3D) -> void:
	_player = player
	if player is CollisionObject3D:
		_ray = PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.UP, player.collision_mask, [player.get_rid()])
		_fit_ray = PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.UP, player.collision_mask, [player.get_rid()])
		# A ray that starts inside a wall passes out of it (no back faces), so the walls
		# along a side can be found one after another.
		_fit_ray.hit_back_faces = false
		_make_room_probes()
	bind_lamps(town, true)
	_bind_sky(town)
	_lamp_level = -1.0
	_apply()


## The lamp heads under `root` get their glow material (bind_town(); also a unit added later by
## the app's staged loading, 13 Nov 2026, before render_culling.gd batches it). `every_group`:
## every NIGHT_LIGHT_GROUP member, also outside `root` (bind_town()).
func bind_lamps(root: Node, every_group := false) -> void:
	WindowLight.bind(root)
	_windows.x = -1.0
	var name_filter := RegEx.create_from_string(LAMP_NAME)
	var lamps: Array = []
	for pattern in LAMP_PATTERNS:
		for node in root.find_children(pattern, "", true, false):
			if name_filter.search(str(node.name)) != null:
				lamps.append(node)
	for node in get_tree().get_nodes_in_group(NIGHT_LIGHT_GROUP):
		if every_group or root.is_ancestor_of(node):
			lamps.append(node)
	var glow_for := {}
	for lamp in lamps:
		var meshes: Array = lamp.find_children("*", "MeshInstance3D", true, false)
		if lamp is MeshInstance3D:
			meshes.append(lamp)
		for mesh_node: MeshInstance3D in meshes:
			_make_glow(mesh_node, glow_for)
	_lamp_level = -1.0


func _make_glow(mesh_node: MeshInstance3D, glow_for: Dictionary) -> void:
	if mesh_node.mesh == null or mesh_node.mesh.get_surface_count() == 0 or mesh_node.has_meta("night_glow"):
		return
	var base: Material = mesh_node.material_override
	if base == null and mesh_node.mesh.get_surface_count() > 0:
		base = mesh_node.mesh.surface_get_material(0)
	if not glow_for.has(base):
		var glow: StandardMaterial3D = base.duplicate() if base is StandardMaterial3D else StandardMaterial3D.new()
		glow.emission_enabled = true
		glow.emission = _lamp_color
		glow.emission_energy_multiplier = 0.0
		# Batches must draw this very material: a shared copy would never light up (render_culling.gd _tint()).
		glow.set_meta("changes_in_play", true)
		glow_for[base] = glow
		lamp_materials.append(glow)
	mesh_node.material_override = glow_for[base]
	mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if mesh_node.visibility_range_end == 0.0:
		mesh_node.visibility_range_end = LAMP_RANGE
	# garden_rendering.gd leaves these to render_culling.gd, which batches by material.
	mesh_node.set_meta("night_glow", true)


## Takes the baked sun disc out of the town (so the batchers leave it to move) and gives every
## cloud puff one shared copy of its material to tint.
func _bind_sky(town: Node3D) -> void:
	var holder := town.find_child(SKY_DISC_NAME, true, false)
	if holder != null:
		var found: Array = holder.find_children("*", "MeshInstance3D", true, false)
		var disc: MeshInstance3D = holder if holder is MeshInstance3D else (found[0] if not found.is_empty() else null)
		if disc != null and disc.mesh != null:
			# The baked ball becomes a soft glow on a 2 x 2 quad (half size 1).
			var quad := QuadMesh.new()
			quad.size = Vector2(2.0, 2.0)
			disc_material = ShaderMaterial.new()
			disc_material.shader = DISC_SHADER
			disc_material.set_shader_parameter("core", DISC_CORE)
			disc.get_parent().remove_child(disc)
			disc.name = "Sky disc"
			disc.mesh = quad
			disc.material_override = disc_material
			disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			disc.visibility_range_end = 0.0
			add_child(disc)
			sky_disc = disc
		if holder != disc:
			holder.queue_free()
	var clouds: Array = get_tree().get_nodes_in_group(SKY_CLOUD_GROUP)
	for pattern in CLOUD_PATTERNS:
		clouds.append_array(town.find_children(pattern, "", true, false))
	var tint_for := {}
	for cloud in clouds:
		var meshes: Array = cloud.find_children("*", "MeshInstance3D", true, false)
		if cloud is MeshInstance3D:
			meshes.append(cloud)
		for mesh_node: MeshInstance3D in meshes:
			var base: Material = mesh_node.material_override
			if not tint_for.has(base):
				var tint: StandardMaterial3D = base.duplicate() if base is StandardMaterial3D else StandardMaterial3D.new()
				tint_for[base] = tint
				cloud_materials.append(tint)
			mesh_node.material_override = tint_for[base]


func _process(delta: float) -> void:
	if not paused and not looks.is_empty():
		_step_looks(delta)
	elif not paused:
		minutes = fposmod(minutes + delta * DAY_MINUTES / (cycle_minutes * 60.0), DAY_MINUTES)
		_since_refresh += delta
		if _since_refresh >= REFRESH_INTERVAL:
			_since_refresh = 0.0
			_apply()
	_place_disc()
	if not _job.is_empty():
		_measure_step()
	if _ray != null:
		_since_probe += delta
		if _since_probe >= INDOOR_PROBE_INTERVAL:
			_since_probe = 0.0
			_probe_indoor()
		if indoor != _indoor_target:
			indoor = move_toward(indoor, _indoor_target, delta * INDOOR_BLEND_SPEED)
			_apply_fill()
			_light_windows(maxf(_windows.x, 0.0))


## Jumps to a time of day (minutes after midnight, wrapped) and applies it at once.
func set_time(value: float) -> void:
	minutes = fposmod(value, DAY_MINUTES)
	_since_refresh = 0.0
	_blend_left = 0.0
	_look_index = look_at(minutes)
	_apply()


## The look in force at `value` (minutes): the last look at or before it, wrapping at midnight.
func look_at(value: float) -> int:
	var found := looks.size() - 1
	for i in looks.size():
		if looks[i] * 60.0 <= value:
			found = i
	return maxi(found, 0)


## Fixed looks: counts play time, starts the slide to the next look every look_minutes and
## writes the lighting only while sliding.
func _step_looks(delta: float) -> void:
	if _blend_left > 0.0:
		_blend_left = maxf(_blend_left - delta, 0.0)
		var t := 1.0 - _blend_left / maxf(look_blend_seconds, 0.001)
		minutes = fposmod(_blend_from + _blend_span * t, DAY_MINUTES)
		_since_refresh += delta
		if _since_refresh >= REFRESH_INTERVAL or _blend_left == 0.0:
			_since_refresh = 0.0
			_apply()
		return
	_look_played += delta
	if _look_played < look_minutes * 60.0:
		return
	_look_played = 0.0
	_look_index = (look_at(minutes) + 1) % looks.size()
	_blend_from = minutes
	_blend_span = fposmod(looks[_look_index] * 60.0 - minutes, DAY_MINUTES)
	_blend_left = look_blend_seconds
	if _blend_left <= 0.0:
		set_time(looks[_look_index] * 60.0)


## Moves the time by whole hours (the clock's − / + buttons) and pauses the cycle.
func step_hours(hours: int) -> void:
	pause()
	set_time(minutes + hours * 60.0)


## Rarer steps that slide (a game in one view), or back to the normal steps with no arguments.
func set_sun_steps(step_minutes: float = SUN_STEP_MINUTES, slide_seconds: float = 0.0) -> void:
	sun_step_minutes = maxf(step_minutes, 1.0)
	sun_slide_seconds = maxf(slide_seconds, 0.0)
	_apply()


func pause() -> void:
	if not paused:
		paused = true
		paused_changed.emit(true)


func resume() -> void:
	if paused:
		paused = false
		_since_refresh = 0.0
		paused_changed.emit(false)


## How much daylight falls on the town now, 0 (dark) to 1 (the strongest sun of the day's
## keyframes): the sun's current energy over that peak. Lets lit things (e.g. the mahjong tile
## faces) brighten as the light fades without copying the keyframe numbers.
func daylight() -> float:
	if sun == null:
		return 1.0
	var peak := 0.0
	for key in _keys:
		peak = maxf(peak, float(key.sun_energy))
	return clampf(sun.light_energy / peak, 0.0, 1.0) if peak > 0.0 else 1.0


func set_cycle_minutes(value: float) -> void:
	cycle_minutes = maxf(value, 0.1)


## The whole game minute (0-1439), exact (headlights, checks).
func clock_minute() -> int:
	return int(minutes) % int(DAY_MINUTES)


## The minute the HUD clock shows: clock_minute() rounded down to CLOCK_TICK_MINUTES (8:00, 8:30).
func shown_minute() -> int:
	return clock_minute() / CLOCK_TICK_MINUTES * CLOCK_TICK_MINUTES


## Whether the sun is down (the moon is up) at `hour` (0-24).
func is_night(hour: float) -> bool:
	return hour >= float(_sun_path.night_from) or hour < float(_sun_path.night_until)


## The keyframe values blended for `hour` (0-24, wrapping): colours and floats by key name.
func sample(hour: float) -> Dictionary:
	hour = fposmod(hour, 24.0)
	var count := _keys.size()
	var next_index := 0
	while next_index < count and float(_keys[next_index].hour) <= hour:
		next_index += 1
	var a: Dictionary = _keys[(next_index - 1 + count) % count]
	var b: Dictionary = _keys[next_index % count]
	var start := float(a.hour)
	var span := fposmod(float(b.hour) - start, 24.0)
	var t := 0.0 if span <= 0.0 else fposmod(hour - start, 24.0) / span
	var out := {}
	for key in a:
		if key == "hour":
			continue
		out[key] = a[key].lerp(b[key], t) if a[key] is Color else lerpf(a[key], b[key], t)
	return out


## The sun's (or, at night, the moon's) rotation in degrees for `hour`.
func sun_rotation(hour: float) -> Vector3:
	hour = fposmod(hour, 24.0)
	if is_night(hour):
		return Vector3(-float(_sun_path.moon_elevation), float(_sun_path.moon_yaw), 0.0)
	var rise := float(_sun_path.sunrise)
	var t := clampf((hour - rise) / (float(_sun_path.sunset) - rise), 0.0, 1.0)
	var elevation := maxf(float(_sun_path.min_elevation), float(_sun_path.peak_elevation) * sin(PI * t))
	return Vector3(-elevation, float(_sun_path.noon_yaw) + (hour - 12.0) * float(_sun_path.yaw_per_hour), 0.0)


## Where the sky disc sits at `hour`, in degrees like sun_rotation(): the moon at night; by day
## the sun's path without its floor, so the disc sinks below the horizon at dawn and dusk.
func disc_rotation(hour: float) -> Vector3:
	hour = fposmod(hour, 24.0)
	if is_night(hour):
		return sun_rotation(hour)
	var rise := float(_sun_path.sunrise)
	var t := (hour - rise) / (float(_sun_path.sunset) - rise)
	return Vector3(-float(_sun_path.peak_elevation) * sin(PI * t), float(_sun_path.noon_yaw) + (hour - 12.0) * float(_sun_path.yaw_per_hour), 0.0)


## Keeps the disc in the light's direction from the active camera, just inside its far limit, and
## turned to face it. _disc_dir carries the moon's size in its length.
## A hidden disc is only moved when `always` (by _apply(), so it is in place when it shows).
func _place_disc(always := false) -> void:
	if sky_disc == null or not (sky_disc.visible or always):
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var size := _disc_dir.length()
	if size < 0.001:
		return
	var direction := _disc_dir / size
	var distance := camera.far * DISC_FAR_SHARE
	var half_size := distance * DISC_RADIUS / DISC_CORE * size
	var up := Vector3.UP if absf(direction.y) < 0.99 else Vector3.FORWARD
	sky_disc.global_transform = Transform3D(Basis.looking_at(direction, up).scaled(Vector3.ONE * half_size), camera.global_position + direction * distance)


func _apply() -> void:
	if sun == null:
		return
	var hour := minutes / 60.0
	var s := sample(hour)
	_night = is_night(hour)
	var rotation := sun_rotation(floorf(minutes / sun_step_minutes) * sun_step_minutes / 60.0)
	if not sun.rotation_degrees.is_equal_approx(rotation) and not (_sun_tween != null and _sun_tween.is_running() and _sun_goal.is_equal_approx(rotation)):
		if _sun_tween != null:
			_sun_tween.kill()
			_sun_tween = null
		# Slide only for a small step while time runs; a jump of the clock (or the switch
		# between sun and moon) moves at once.
		if sun_slide_seconds > 0.0 and not paused and sun.rotation_degrees.distance_to(rotation) < 20.0:
			_sun_goal = rotation
			_sun_tween = sun.create_tween()
			_sun_tween.tween_property(sun, "rotation_degrees", rotation, sun_slide_seconds).set_trans(Tween.TRANS_SINE)
		else:
			sun.rotation_degrees = rotation
	_outdoor_light = s.sun_color
	_outdoor_light_energy = s.sun_energy
	_write(sky_material, "sky_top_color", s.sky_top)
	_write(sky_material, "sky_horizon_color", s.sky_horizon.lerp(s.fog_color, flight_sky))
	_write(sky_material, "sky_curve", lerpf(SKY_CURVE, FLIGHT_SKY_CURVE, flight_sky))
	_write(environment, "fog_sky_affect", FLIGHT_FOG_SKY * flight_sky)
	# With a view distance, everything past it is sky: below the horizon the sky takes the fog
	# colour, so fogged ground and sea run into it without a seam (user, 23 Nov 2026: a hard line
	# under the horizon when flying high at night, where ground_bottom was darker than the fog).
	var fogged := view_distance > 0.0
	_write(sky_material, "ground_horizon_color", s.fog_color if fogged else s.ground_horizon)
	_write(sky_material, "ground_bottom_color", s.fog_color if fogged else s.ground_bottom)
	_write(environment, "fog_light_color", s.fog_color)
	_outdoor_color = s.ambient_color
	_outdoor_energy = s.ambient_energy
	_apply_fill()
	for material in cloud_materials:
		_write(material, "albedo_color", s.clouds)
	sky_decor.paint(s.clouds, s.sky_horizon.lerp(s.sky_top, .5), s.lamps if s.sun_energy < .25 else 0.0, s.fog_color)
	# Window glass reflects this hour's sky (P3-20, 25 Nov 2026): one global shader parameter
	# for every glass material, written only when it changes. GLASS_SKY_MIX of the way from the
	# horizon to the top gives the old fixed reflection colour at noon.
	var glass_sky: Color = s.sky_horizon.lerp(s.sky_top, GLASS_SKY_MIX)
	if not glass_sky.is_equal_approx(_glass_sky):
		_glass_sky = glass_sky
		RenderingServer.global_shader_parameter_set(GLASS_SKY, glass_sky)
	if sky_disc != null:
		var size: float = clampf(s.moon_size, 0.0, 1.0) if _night else 1.0
		var toward := Basis.from_euler(disc_rotation(hour) * (PI / 180.0)).z
		var fade := smoothstep(DISC_FADE_LOW, DISC_FADE_HIGH, toward.y)
		sky_disc.visible = size > 0.01 and fade > 0.0
		_disc_dir = toward * size
		_write(disc_material, "shader_parameter/disc_color", s.disc)
		_write(disc_material, "shader_parameter/haze_color", s.fog_color)
		_write(disc_material, "shader_parameter/glow", MOON_GLOW if _night else SUN_GLOW)
		_write(disc_material, "shader_parameter/fade", fade)
		_write(disc_material, "shader_parameter/haze", DISC_HAZE * (1.0 - smoothstep(0.0, DISC_HAZE_TOP, toward.y)))
		_place_disc(true)
	var level: float = clampf(s.lamps, 0.0, 1.0)
	if absf(level - _lamp_level) > 0.004:
		_lamp_level = level
		for material in lamp_materials:
			material.emission_energy_multiplier = level * _lamp_energy
	_light_windows(level)
	var minute := shown_minute()
	if minute != _shown_minute:
		_shown_minute = minute
		time_changed.emit(minute)


## Windows follow the lamps (window_light.gd); written only when something changed.
func _light_windows(level: float) -> void:
	var now := Vector2(level, snappedf(indoor, .1))
	if not now.is_equal_approx(_windows):
		_windows = now
		WindowLight.show(now.x, now.y)


## The indoor fill probes: ambient colour only. They capture nothing (cull mask 0) and add no
## reflection, so moving one costs one transform write.
func _make_room_probes() -> void:
	if not room_probes.is_empty():
		return
	for i in FILL_PROBES:
		var probe := ReflectionProbe.new()
		probe.name = "Indoor fill" if i == 0 else "Indoor fill %d" % (i + 1)
		probe.update_mode = ReflectionProbe.UPDATE_ONCE
		probe.cull_mask = 0
		probe.intensity = 0.0
		probe.blend_distance = 0.0
		probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
		probe.visible = false
		probe.set_meta("fitted", false)
		add_child(probe)
		room_probes.append(probe)
	room_probe = room_probes[0]


## Ambient fill. The environment always keeps the outdoor value; the indoor fill probes around
## the player's building blend toward the "indoor" values under a roof. The direct light keeps
## its outdoor colour; the sun or moon fades indoors, where it would otherwise shine through the
## roof, and part of it moves into the outdoor ambient meanwhile.
func _apply_fill() -> void:
	var light_fade := _outdoor_light_energy * indoor
	_write(environment, "ambient_light_color", _outdoor_color)
	_write(environment, "ambient_light_energy", _outdoor_energy + light_fade * LIGHT_FILL_SHARE)
	# Every fill probe gets the same values, so where two boxes meet nothing changes.
	var fill_color := _outdoor_color.lerp(_indoor_color, indoor).srgb_to_linear()
	var fill_energy := lerpf(_outdoor_energy, _indoor_energy, indoor)
	for probe in room_probes:
		var shown: bool = indoor > 0.0 and probe.get_meta("fitted")
		if probe.visible != shown:
			probe.visible = shown
		# The probe takes its colour as given; the environment converts its colour to linear.
		_write(probe, "ambient_color", fill_color)
		_write(probe, "ambient_color_energy", fill_energy)
	# Rooms with baked light (materials/rooms/baked_room.gdshader) take the fill from one global; a
	# room seen from outdoors by day gets part of the sun's light too, so it is not a dark hole.
	var level := fill_energy + (_outdoor_light_energy - light_fade) * LIGHT_FILL_SHARE
	var room := Vector3(fill_color.r, fill_color.g, fill_color.b) * level
	if not room.is_equal_approx(_room_light):
		_room_light = room
		RenderingServer.global_shader_parameter_set(ROOM_LIGHT, room)
	_write(sun, "light_color", _outdoor_light)
	_write(sun, "light_energy", _outdoor_light_energy - light_fade)


## The view distance (render_culling.gd apply_view(); raised while flying, vehicle_controls.gd
## update_flight_view()): depth fog that is opaque at that distance. 0 = no view distance, only a
## faint exponential haze (the town map bake, tools/bake_town_map.gd).
func set_view_distance(distance: float) -> void:
	var switched := (distance > 0.0) != (view_distance > 0.0)
	view_distance = distance
	if sky_decor != null:
		sky_decor.set_reach(distance if distance > 0.0 else 400.0)
	var high := snappedf(clampf((distance - FLIGHT_SKY_FROM) / FLIGHT_SKY_RANGE, 0.0, 1.0), 1.0 / FLIGHT_SKY_STEPS)
	if high != flight_sky:
		flight_sky = high
		switched = true
	if switched and sky_material != null and is_inside_tree():
		_apply() # the sky below the horizon (fog colour or the keyframe's ground colours)
	if environment != null:
		if distance > 0.0:
			environment.fog_mode = Environment.FOG_MODE_DEPTH
			environment.fog_density = 1.0
			environment.fog_depth_begin = distance * VIEW_FOG_BEGIN_SHARE
			environment.fog_depth_end = distance
			environment.fog_depth_curve = VIEW_FOG_CURVE
		else:
			environment.fog_mode = Environment.FOG_MODE_EXPONENTIAL
			environment.fog_density = HAZE_DENSITY
	if sun != null and is_inside_tree():
		_apply_fill()
		_place_disc()


## Indoors = a static roof overhead and static walls on at least 3 of 4 sides, so bridges,
## awnings and porches stay outdoors. Five short rays every INDOOR_PROBE_INTERVAL seconds.
func _probe_indoor() -> void:
	if not is_instance_valid(_player) or not _player.is_inside_tree():
		return
	var space := _player.get_world_3d().direct_space_state
	var from := _player.global_position + Vector3.UP * 1.6
	if not _solid(space, from, from + Vector3.UP * INDOOR_RAY_LENGTH):
		if festival != null:
			festival.set_indoors(false)
		_indoor_target = 0.0
		return
	var walls := 0
	for side in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
		if _solid(space, from, from + side * INDOOR_WALL_REACH):
			walls += 1
	_indoor_target = 1.0 if walls >= 3 else 0.0
	if festival != null:
		festival.set_indoors(_indoor_target > 0.0)
	if _indoor_target > 0.0 and not room_probes.is_empty() and not in_room_fill(from):
		_fit_room(space, from)


## Whether `point` is inside a fitted indoor fill box (0.2 m in from its faces).
func in_room_fill(point: Vector3) -> bool:
	for probe in room_probes:
		if probe.get_meta("fitted") and _in_box(probe.global_transform, probe.size, point, 0.2):
			return true
	return false


static func _in_box(box: Transform3D, size: Vector3, point: Vector3, inset: float) -> bool:
	var local := box.affine_inverse() * point
	var half := size * 0.5 - Vector3.ONE * inset
	return absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z


## The indoor fill (30 Nov 2026). Until then one box was fitted with rays from wherever the player
## first stood indoors, and it depended on that spot: under the chapel's ridge beam its side rays
## met the roof slopes 0.5 m away (a 1 m strip down the aisle), in the hospital lobby it ended
## where its one line through the player met open sky (half the stairs left in night light), and
## the pizzeria's box held the kitchen or not depending on the door used. Now the fill follows the
## building's own shape, the same from every spot inside:
## 1. Floor plan: cells FILL_CELL wide on a grid turned to the nearest wall, flooded out from the
##    player's cell at head height. A cell is covered when a static roof is overhead (_roofed()).
##    Walls do not stop the flood (inner rooms, kitchens and stairwells are under the same roof);
##    open sky does, so the street, yards and open patios stay out.
## 2. Boxes: at most FILL_PROBES. One box around the plan, or two with one straight cut across
##    it, whichever takes in the fewest open cells (an L-shaped building keeps its open corner
##    outdoors). Every covered cell is inside a box.
## 3. Outer faces are pulled in to the outer walls (_snap_face()), so the ground outside a door
##    keeps the time of day's light (a strip FILL_OUTSIDE wide at the threshold takes the fill).
## 4. Height: FILL_HEIGHT above and below the head, so the floors above and below and the
##    stairwells between them share the fill (the boxes only stand on covered ground).
## The plan is measured over a few frames (about 1,400 rays, 10 frames, for the hospital) and kept, so each
## building is measured once a session. Roofed ground outside the walls (a canopy, a covered
## porch) is part of the plan and takes the fill, like light from the doorway.
func _fit_room(space: PhysicsDirectSpaceState3D, from: Vector3) -> void:
	for fit in _fits:
		if absf(fit.head.y - from.y) < FILL_REUSE_HEIGHT:
			for box in fit.boxes:
				if _in_box(box[0], box[1], from, 0.0):
					_show_fit(fit)
					return
	# A spot a fresh plan left outside its boxes (the edge of a canopy) is not measured again.
	if not _job.is_empty() or from.distance_to(_last_job_from) < FILL_CELL:
		return
	_last_job_from = from
	var axis := Vector3.RIGHT
	var nearest := INF
	for side in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
		var hit := _static_hit(space, from, from + side * INDOOR_WALL_REACH)
		if hit.is_empty():
			continue
		var normal: Vector3 = hit.normal * Vector3(1, 0, 1)
		var distance := from.distance_to(hit.position)
		if normal.length() > 0.5 and distance < nearest:
			nearest = distance
			axis = normal.normalized()
	_job = {"head": from, "basis": Basis(axis, Vector3.UP, axis.cross(Vector3.UP)), "queue": [Vector2i.ZERO],
		"next": 0, "seen": {Vector2i.ZERO: true}, "covered": {}}
	_measure_step()


## Floods the floor plan on, at most FILL_RAYS_PER_FRAME cells a frame; fits the boxes when done.
func _measure_step() -> void:
	if not is_instance_valid(_player) or not _player.is_inside_tree():
		_job = {}
		return
	var space := _player.get_world_3d().direct_space_state
	var queue: Array = _job.queue
	var seen: Dictionary = _job.seen
	var covered: Dictionary = _job.covered
	var rays := 0
	while _job.next < queue.size() and rays < FILL_RAYS_PER_FRAME and covered.size() < FILL_MAX_CELLS:
		var cell: Vector2i = queue[_job.next]
		_job.next += 1
		rays += 1
		if not _roofed(space, _cell_point(cell, 0.0)):
			continue
		covered[cell] = true
		for step in _FILL_STEPS:
			var next_cell: Vector2i = cell + step
			if not seen.has(next_cell) and Vector2(next_cell).length() * FILL_CELL <= FILL_REACH:
				seen[next_cell] = true
				queue.append(next_cell)
	if _job.next < queue.size() and covered.size() < FILL_MAX_CELLS:
		return
	var head: Vector3 = _job.head
	var basis: Basis = _job.basis
	var boxes := []
	for rect in _cover(covered):
		# Faces in metres from the head along basis.x (u) and basis.z (v): [+u, -u, +v, -v].
		var lo: Vector2i = rect.lo
		var hi: Vector2i = rect.hi
		var faces := [(hi.x + 0.5) * FILL_CELL, (lo.x - 0.5) * FILL_CELL, (hi.y + 0.5) * FILL_CELL, (lo.y - 0.5) * FILL_CELL]
		var centre := Vector2(faces[0] + faces[1], faces[2] + faces[3]) * 0.5
		for i in 4:
			if not rect.cut[i]:
				faces[i] = _snap_face(space, rect, i, faces[i], centre)
		var size := Vector3(faces[0] - faces[1], FILL_HEIGHT * 2.0, faces[2] - faces[3])
		var middle: Vector3 = head + basis.x * (faces[0] + faces[1]) * 0.5 + basis.z * (faces[2] + faces[3]) * 0.5
		boxes.append([Transform3D(basis, middle), size])
	var fit := {"head": head, "boxes": boxes}
	_fits.append(fit)
	if _fits.size() > FILL_KEPT:
		_fits.pop_front()
	_job = {}
	_show_fit(fit)


## The head-height point at the centre of floor plan cell `cell` (`drop` metres lower).
func _cell_point(cell: Vector2i, drop: float) -> Vector3:
	var basis: Basis = _job.basis
	return _job.head + basis.x * (cell.x * FILL_CELL) + basis.z * (cell.y * FILL_CELL) + Vector3.DOWN * drop


## At most FILL_PROBES cell rectangles covering every covered cell: the plan's bounding rectangle,
## or two from one straight cut, whichever holds the fewest open cells. A plan flooded from one
## cell is connected, so every column and row between its ends holds covered cells.
## Each: {"lo": Vector2i, "hi": Vector2i (inclusive), "cut": [+u, -u, +v, -v] faces on the cut}.
static func _cover(covered: Dictionary) -> Array:
	var lo := Vector2i(1 << 20, 1 << 20)
	var hi := -lo
	for cell: Vector2i in covered:
		lo = Vector2i(mini(lo.x, cell.x), mini(lo.y, cell.y))
		hi = Vector2i(maxi(hi.x, cell.x), maxi(hi.y, cell.y))
	var whole := {"lo": lo, "hi": hi, "cut": [false, false, false, false]}
	if covered.is_empty() or FILL_PROBES < 2:
		return [whole] if not covered.is_empty() else []
	var best := [whole]
	var best_open := (hi.x - lo.x + 1) * (hi.y - lo.y + 1) - covered.size()
	for along in 2:
		# along 0: cuts between columns (u); 1: between rows (v). span[i] = [min, max] of the
		# other coordinate in line i.
		var count := (hi.x - lo.x + 1) if along == 0 else (hi.y - lo.y + 1)
		var span := []
		for i in count:
			span.append([1 << 20, -(1 << 20)])
		for cell: Vector2i in covered:
			var line := (cell.x - lo.x) if along == 0 else (cell.y - lo.y)
			var other := cell.y if along == 0 else cell.x
			span[line][0] = mini(span[line][0], other)
			span[line][1] = maxi(span[line][1], other)
		var before := []
		var low := 1 << 20
		var high := -(1 << 20)
		for i in count:
			low = mini(low, span[i][0])
			high = maxi(high, span[i][1])
			before.append([low, high])
		low = 1 << 20
		high = -(1 << 20)
		var after := []
		after.resize(count)
		for i in range(count - 1, -1, -1):
			low = mini(low, span[i][0])
			high = maxi(high, span[i][1])
			after[i] = [low, high]
		for cut in range(1, count):
			var area: int = cut * (before[cut - 1][1] - before[cut - 1][0] + 1) + (count - cut) * (after[cut][1] - after[cut][0] + 1)
			var open := area - covered.size()
			if open >= best_open:
				continue
			best_open = open
			if along == 0:
				var x := lo.x + cut
				best = [{"lo": Vector2i(lo.x, before[cut - 1][0]), "hi": Vector2i(x - 1, before[cut - 1][1]), "cut": [true, false, false, false]},
					{"lo": Vector2i(x, after[cut][0]), "hi": Vector2i(hi.x, after[cut][1]), "cut": [false, true, false, false]}]
			else:
				var z := lo.y + cut
				best = [{"lo": Vector2i(before[cut - 1][0], lo.y), "hi": Vector2i(before[cut - 1][1], z - 1), "cut": [false, false, true, false]},
					{"lo": Vector2i(after[cut][0], z), "hi": Vector2i(after[cut][1], hi.y), "cut": [false, false, false, true]}]
	return best


## Pulls an outer face (index [+u, -u, +v, -v], at `face` metres from the head) in to the outer
## wall: rays from half a cell outside the face run inward at the head and FILL_LOW lower, every
## second cell along it, at most FILL_SNAP in and never past the box's middle. The wall is the
## outermost line that at least FILL_WALL_SHARE of the hits reach (within FILL_WALL_SPREAD), so a
## few buttresses or planters outside do not count and rays through a door (hitting what stands
## inside) fall behind it; the box ends FILL_OUTSIDE outside it (window surrounds stand a little
## proud of the wall; 30 Nov 2026 render: 5 cm inside it left the chapel's front stained glass and
## fanlight in night light). With no hit the face stays.
func _snap_face(space: PhysicsDirectSpaceState3D, rect: Dictionary, index: int, face: float, centre: Vector2) -> float:
	var basis: Basis = _job.basis
	var head: Vector3 = _job.head
	var sign := 1.0 if index % 2 == 0 else -1.0
	var normal: Vector3 = (basis.x if index < 2 else basis.z) * sign
	var across: Vector3 = basis.z if index < 2 else basis.x
	var middle: float = centre.x if index < 2 else centre.y
	var first: int = rect.lo.y if index < 2 else rect.lo.x
	var last: int = rect.hi.y if index < 2 else rect.hi.x
	var outer := sign * face + 0.5 * FILL_CELL
	var inner := maxf(sign * face - FILL_SNAP, sign * middle)
	var hits: Array[float] = []
	var spots := range(first, last + 1, 2)
	if spots.back() != last:
		spots.append(last)
	for spot in spots:
		for drop in [0.0, FILL_LOW]:
			var base: Vector3 = head + across * (spot * FILL_CELL) + Vector3.DOWN * drop
			var hit := _static_hit(space, base + normal * outer, base + normal * inner)
			if not hit.is_empty():
				hits.append((hit.position - head).dot(normal))
	if hits.is_empty():
		return face
	hits.sort()
	hits.reverse()
	var wall := hits[0]
	for h in hits:
		var near := 0
		for other in hits:
			if other <= h and other >= h - FILL_WALL_SPREAD:
				near += 1
		if near >= FILL_WALL_SHARE * hits.size():
			wall = h
			break
	return sign * minf(wall + FILL_OUTSIDE, sign * face)


## Puts the fill probes on a measured building's boxes (unused probes are left out).
func _show_fit(fit: Dictionary) -> void:
	for i in room_probes.size():
		var probe := room_probes[i]
		var fitted: bool = i < fit.boxes.size()
		if fitted:
			probe.global_transform = fit.boxes[i][0]
			probe.size = fit.boxes[i][1]
		probe.set_meta("fitted", fitted)
	_apply_fill()


func _roofed(space: PhysicsDirectSpaceState3D, point: Vector3) -> bool:
	return not _static_hit(space, point, point + Vector3.UP * INDOOR_RAY_LENGTH).is_empty()


## The first static body between `from` and `to`, looking past vehicles, people and animals.
func _static_hit(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> Dictionary:
	var direction := (to - from).normalized()
	_fit_ray.to = to
	_fit_ray.from = from
	for i in 4:
		var hit := space.intersect_ray(_fit_ray)
		if hit.is_empty() or hit.collider is StaticBody3D:
			return hit
		_fit_ray.from = hit.position + direction * 0.02
	return {}


func _solid(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> bool:
	_ray.from = from
	_ray.to = to
	var hit := space.intersect_ray(_ray)
	return not hit.is_empty() and hit.collider is StaticBody3D


## Writes a property only when it changed (sky and environment writes re-render the sky).
func _write(target: Object, property: StringName, value: Variant) -> void:
	var current: Variant = target.get(property)
	if value is Color and current is Color:
		if (value as Color).is_equal_approx(current):
			return
	elif value is float and current is float:
		if is_equal_approx(value, current):
			return
	target.set(property, value)


func _load(path: String) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	cycle_minutes = float(data.get("cycle_minutes", 48.0))
	looks.clear()
	# Round 11 test (8 Dec 2026): the test page's ?skip=looks keeps the old running clock.
	var skip := ""
	if OS.has_feature("web"):
		skip = str(JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('skip') || ''", true))
	for hour in ([] if "looks" in skip.split(",") else data.get("looks", [])):
		looks.append(float(hour))
	looks.sort()
	look_minutes = float(data.get("look_minutes", 15.0))
	look_blend_seconds = float(data.get("look_blend_seconds", 4.0))
	_sun_path = data.sun
	_indoor_color = Color(str(data.indoor.ambient_color))
	_indoor_energy = float(data.indoor.ambient_energy)
	_lamp_color = Color(str(data.lamp_glow))
	_lamp_energy = float(data.lamp_energy)
	_keys.clear()
	for raw in data.keyframes:
		var key := {}
		for name in raw:
			var value: Variant = raw[name]
			key[name] = Color(value) if value is String else float(value)
		_keys.append(key)
	_keys.sort_custom(func(a, b): return a.hour < b.hour)
