extends SceneTree
## Bakes the minigame picker's pictures (24 Dec 2026): the face of the character each game is with,
## in its work clothes (data/npcs.json 'activity'), as assets/ui/games/<game id>.webp. The two
## games with no character get their machine: the control tower's radar and the electrical box.
## game_launcher.gd shows them. Re-run after a plush, a costume or data/npcs.json changes, then let
## Godot import the files. Needs graphics and an isolated HOME; the town is not loaded:
##   HOME=<scratch>/home godot --path . --audio-driver Dummy --script res://tools/bake_game_faces.gd
const NpcRegistry := preload("res://scripts/characters/npc_registry.gd")
const PlushCostume := preload("res://scripts/characters/plush_costume.gd")
const Portraits := preload("res://scripts/ui/plush_portraits.gd")
const OUT := "res://assets/ui/games/"
const SIZE := 192
## Rendered this many times larger, then scaled down: smooth edges.
const UP := 4
## Tighter framing for heads whose box is wider than the face (whiskers, ears).
const FILL := {"cat": 0.51, "sheep": 0.5, "beagle": 0.52, "pig": 0.56}

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		print("bake_game_faces: needs graphics (run without --headless)")
		quit(1)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var games: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/activities.json")).activities
	for entry in NpcRegistry.all():
		var id := str(entry.get("activity", ""))
		if not games.has(id):
			continue
		var npc: Node3D = load(str(entry.scene)).instantiate()
		var colors: Dictionary = entry.get("colors", {})
		for key in colors:
			npc.set(key, Color(str(colors[key])))
		# The look at work: Bruno and Twinkle are also avatars with their own look.
		var outfit := str(entry.get("work_costume", entry.get("costume", "")))
		await picture(id, npc, Vector3(0, 0.12, -1.0), func() -> AABB:
			if outfit != "":
				PlushCostume.dress(npc, outfit)
			return Portraits.new()._bounds(npc.get_node_or_null("Head") if npc.has_node("Head") else npc), FILL.get(str(entry.scene).get_file().get_slice("_", 0), 0.6))
	var box: Node3D = load("res://scenes/props/electrical_box.tscn").instantiate()
	await picture("electrical_box", box, Vector3(0.45, 0.2, 1.0), func() -> AABB:
		return Portraits.new()._bounds(box), 0.62)
	var airport: Node = load("res://scenes/town/airport.scn").instantiate()
	var radar: Node3D
	for node in airport.find_children("Radar scope", "Node3D", true, false):
		radar = node
	radar.get_parent().remove_child(radar)
	radar.owner = null
	radar.set_script(null)
	radar.transform = Transform3D()
	await picture("radar_patrol", radar, Vector3(0.0, 1.0, 0.95), func() -> AABB:
		# The round screen, not the foot it stands on.
		var whole: AABB = Portraits.new()._bounds(radar)
		return AABB(Vector3(whole.position.x, whole.end.y - 0.3, whole.position.z), Vector3(whole.size.x, 0.1, whole.size.z)), 0.54)
	airport.free()
	quit(0)

## Renders `figure` from direction `from`; `frame` dresses it and returns the box to fill the
## picture with (`fill` of the box's longer side from its middle to the edge).
func picture(id: String, figure: Node3D, from: Vector3, frame: Callable, fill: float) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(SIZE, SIZE) * UP
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	view.add_child(figure)
	var box: AABB = frame.call()
	# plush_portraits.gd's light and lens.
	var environment := Environment.new()
	environment.background_mode = Environment.BG_CLEAR_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color.WHITE
	environment.ambient_light_energy = 0.55
	var world := WorldEnvironment.new()
	world.environment = environment
	view.add_child(world)
	var centre := box.get_center()
	var reach := maxf(box.size.x, box.size.y) * fill + 0.03
	var camera := Camera3D.new()
	camera.fov = 40.0
	view.add_child(camera)
	camera.look_at_from_position(centre + from.normalized() * reach / tan(deg_to_rad(20.0)), centre, Vector3.UP)
	camera.make_current()
	var key := DirectionalLight3D.new()
	view.add_child(key)
	var side := signf(from.z)
	key.look_at_from_position(centre + Vector3(-side, 1.6, 2.0 * side), centre, Vector3.UP)
	key.light_energy = 1.1
	# force_draw(): a covered window may stop drawing.
	for i in 8:
		await process_frame
		RenderingServer.force_draw(false)
	var image := view.get_texture().get_image()
	image.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
	image.save_webp(ProjectSettings.globalize_path(OUT + id + ".webp"), true, 0.9)
	print("picture ", id)
	view.queue_free()
