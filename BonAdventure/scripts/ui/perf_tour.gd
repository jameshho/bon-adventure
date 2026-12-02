extends CanvasLayer
## Phone speed test (1 Dec 2026, improvement plan PERF-01: "web and phone runs not done"). Open
## the web build with ?perf=tour (or run natively with VT_PERF_TOUR=1), choose a profile that
## finished the welcome tutorial and put the phone down: once the town is playable, the tour
## visits the same six fixed views as the desktop probe
## (docs/evidence/perf-baseline-20261125/probe.gd): street at the home spawn, home bedroom,
## mahjong yard, zoo, and flying the plane at 40 m and 100 m, all at 2 pm. At each it waits for
## nearby loading to settle (nearby_units.gd settled(), at most SETTLE_MAX_MS), then times FRAMES
## frames. A results card lists frame time (p50 / p95 / max and frames over 33 ms), draw calls,
## triangles and GPU memory per view, plus the time from opening the page to playable, the page's
## memory and the browser's restarts; Copy puts the text on the clipboard, and the same text is
## printed ("PERF TOUR" lines, the browser console). On the web the frame time is capped by the
## screen's refresh (vsync), unlike the desktop probe. Afterwards the plane is parked again, the
## player goes back where they stood and the clock is put back. Never saved, never shown otherwise.
## perf_readout.gd attach() adds it.

const ModularTown := preload("res://scripts/world/modular_town.gd")
const VehicleControls := preload("res://scripts/core/vehicle_controls.gd")
const BonStyle := preload("res://scripts/ui/bon_style.gd")
const NODE_NAME := "Perf tour"
## The probe's bedroom spot and facing (home model coordinates).
const BED_SPOT := Vector3(-4.4, 0.0, -9.6)
const BED_LOOK := Vector3(-1.0, 0.0, 0.0)
const SETTLE_FRAMES := 240
const SETTLE_MAX_MS := 20000
const FRAMES := 300
const SLOW_MS := 33.4
const DESIGN := Vector2(1100, 800)

var main: Node
var rows: Array[String] = []
var _status: Label
var _card: Control
var _text := ""


## Whether this run asked for the tour: ?perf=tour on the web, VT_PERF_TOUR=1 natively.
static func asked(page_value: String) -> bool:
	return page_value == "tour" or OS.get_environment("VT_PERF_TOUR") == "1"


func _init() -> void:
	name = NODE_NAME
	layer = 101
	process_mode = Node.PROCESS_MODE_ALWAYS


func setup(game: Node) -> void:
	main = game
	_status = Label.new()
	_status.add_theme_color_override("font_color", Color("e8fff4"))
	_status.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_status.add_theme_constant_override("outline_size", 6)
	_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_status)
	_layout()
	run.call_deferred()


func _ready() -> void:
	get_viewport().size_changed.connect(_layout)


func _f() -> float:
	return BonStyle.factor(get_viewport().get_visible_rect().size)


func _layout() -> void:
	if _status == null:
		return
	var f := _f()
	_status.add_theme_font_size_override("font_size", roundi(26 * f))
	_status.position = Vector2(16 * f, get_viewport().get_visible_rect().size.y - 70 * f)


func _say(text: String) -> void:
	_status.text = "Speed test: " + text
	print("PERF TOUR ", text)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _info(what: int) -> float:
	return float(RenderingServer.get_rendering_info(what))


## Milliseconds since the page started loading (web), else since the engine started.
func _since_start_ms() -> float:
	if OS.has_feature("web"):
		return float(JavaScriptBridge.eval("performance.now()", true))
	return float(Time.get_ticks_msec())


func run() -> void:
	# Wait for the town: the loading screen gone (3D drawn again) and no welcome tutorial.
	while get_viewport().disable_3d or not is_instance_valid(main) or main.get("player") == null:
		await get_tree().process_frame
	var playable_ms := _since_start_ms()
	if main.get_node_or_null("Tutorial") != null:
		_say("finish the welcome tutorial first, then reload with ?perf=tour.")
		return
	_say("starting in 3 s. Please don't touch the screen.")
	await get_tree().create_timer(3.0).timeout
	var player: CharacterBody3D = main.player
	var town: Node3D = main.apartment
	var day_night = main.day_night
	var back := {"position": player.global_position, "yaw": player.camera_yaw,
		"minutes": day_night.minutes, "paused": day_night.paused}
	day_night.set_time(14.0 * 60.0)
	day_night.pause()
	var size := get_viewport().get_visible_rect().size
	rows.append("Bon Adventure speed test, %s" % Time.get_datetime_string_from_system(false, true))
	rows.append("%s | %s | %dx%d, 3D x%.2f | Godot %s" % [OS.get_name(), RenderingServer.get_video_adapter_name(),
		size.x, size.y, get_viewport().scaling_3d_scale, Engine.get_version_info().string])
	rows.append("Page open to playable: %.1f s" % (playable_ms / 1000.0))
	rows.append("view: p50 / p95 / max ms, frames > 33 ms | draws, M tris | GPU MB")

	await _measure("street")
	await main.ensure_unit("home")
	var home: Node3D = ModularTown.building(town, "home")
	if home != null:
		_place(home.to_global(BED_SPOT + Vector3(0, 0.1, 0)), home.global_basis * BED_LOOK)
		await _measure("bedroom")
		var table := home.find_child("MahjongTable", true, false) as Node3D
		if table != null:
			_place(table.global_position + table.global_basis.z * 4.0, -table.global_basis.z)
			await _measure("mahjong yard")
	var zoo := town.get_node_or_null("ParkZoo") as Node3D
	if zoo != null:
		var centre := Vector3.ZERO
		var count := 0
		for animal in zoo.get_children():
			if animal.is_in_group("wandering_animals"):
				centre += animal.global_position
				count += 1
		if count > 0:
			centre /= count
			var spot := centre + Vector3(0, 1.0, -18.0)
			_place(spot, centre - spot)
			await _measure("zoo")
	await _fly(town)
	# Back to where the player stood, at the time it was.
	player.global_position = back.position
	player.velocity = Vector3.ZERO
	player.camera_yaw = back.yaw
	player.rotation.y = back.yaw
	player.reset_camera()
	day_night.set_time(back.minutes)
	if not back.paused:
		day_night.resume()
	var ram := OS.get_static_memory_usage() / 1048576.0
	if OS.has_feature("web"):
		ram = float(JavaScriptBridge.eval("(function () { try { return window.bonWasmMemory ? window.bonWasmMemory.buffer.byteLength : 0; } catch (e) { return 0; } })()", true)) / 1048576.0
	rows.append("Memory at the end: GPU %d MB, page %d MB" % [roundi(_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0), roundi(ram)])
	_text = "\n".join(rows)
	print("PERF TOUR RESULTS\n", _text)
	_status.text = ""
	_show_card()


## Stands the player at `spot` facing `facing` (a world direction).
func _place(spot: Vector3, facing: Vector3) -> void:
	var player: CharacterBody3D = main.player
	player.global_position = spot
	player.velocity = Vector3.ZERO
	player.rotation.y = atan2(-facing.x, -facing.z)
	player.camera_yaw = player.rotation.y
	player.reset_camera()


## Flies the plane over the middle of the map at 40 m and 100 m, as the desktop probe does, then
## parks it again (its Reset) and gets out.
func _fly(town: Node3D) -> void:
	var plane = town.get_node_or_null("Vehicles/Turboprop")
	if plane == null or plane.occupied:
		return
	_say("boarding the plane")
	main.player.global_position = plane.boarding_step_point()
	main.player.velocity = Vector3.ZERO
	await get_tree().physics_frame
	if not VehicleControls.board(main, plane) or main.active_vehicle != plane:
		rows.append("flight: could not board the plane")
		return
	for i in 200:
		await get_tree().physics_frame
	var bounds: Rect2 = town.get_meta("reference_map_bounds")
	var map_centre: Vector3 = town.to_global(Vector3(bounds.get_center().x, 0, bounds.get_center().y))
	for height in [40, 100]:
		var start: Vector3 = map_centre + Vector3(0, 0, -120)
		start.y = town.global_position.y + float(height)
		plane.global_transform = Transform3D(Basis.looking_at(Vector3(0, 0, 1), Vector3.UP).scaled(plane.global_basis.get_scale()), start)
		plane.flight_velocity = Vector3(0, 0, plane.CRUISE)
		plane.airspeed = plane.CRUISE
		plane.landed = false
		main.player.reset_camera()
		await _measure("flight %d m" % height, false)
	_say("parking the plane")
	plane.reset_to_start()
	for i in 60:
		await get_tree().physics_frame
	main.toggle_vehicle()
	var ends := Time.get_ticks_msec() + 15000
	while is_instance_valid(main.active_vehicle) and Time.get_ticks_msec() < ends:
		await get_tree().process_frame


## Waits for the view to settle (and, on foot, for nearby loading), then times FRAMES frames.
func _measure(label: String, wait_for_loading := true) -> void:
	_say("%s (settling)" % label)
	await _frames(SETTLE_FRAMES)
	var nearby: Node = main.get_node_or_null("NearbyUnits")
	if wait_for_loading and nearby != null and nearby.has_method("settled"):
		var ends := Time.get_ticks_msec() + SETTLE_MAX_MS
		while not nearby.settled() and Time.get_ticks_msec() < ends:
			await get_tree().process_frame
		await _frames(30)
	_say("%s (measuring)" % label)
	var times: Array[float] = []
	var draws := 0.0
	var tris := 0.0
	var last := Time.get_ticks_usec()
	for i in FRAMES:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		draws += _info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		tris += _info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var slow := times.filter(func(ms: float) -> bool: return ms > SLOW_MS).size()
	times.sort()
	rows.append("%s: %.1f / %.1f / %.0f, %d slow | %d, %.2f | %d" % [label, times[FRAMES / 2],
		times[int(FRAMES * 0.95)], times[FRAMES - 1], slow, roundi(draws / FRAMES), tris / FRAMES / 1e6,
		roundi(_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0)])
	print("PERF TOUR ", rows.back())


func _show_card() -> void:
	var f := _f()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", roundi(14 * f))
	box.add_child(BonStyle.label("Speed test", 40, BonStyle.INK, f))
	var body := BonStyle.label(_text, 19, BonStyle.INK, f, 500, HORIZONTAL_ALIGNMENT_LEFT)
	box.add_child(body)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", roundi(20 * f))
	var copy := BonStyle.button("Copy", "back", "", f, 30.0, Vector2(200, 72))
	copy.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(_text)
		copy.text = "Copied")
	var close := BonStyle.button("Close", "primary", "", f, 30.0, Vector2(200, 72))
	close.pressed.connect(func() -> void: _card.queue_free())
	buttons.add_child(copy)
	buttons.add_child(close)
	box.add_child(buttons)
	var holder := CenterContainer.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(BonStyle.card(box, f, false))
	_card = holder
	add_child(holder)
