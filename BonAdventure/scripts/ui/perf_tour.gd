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
## Diagnostic tour (?perf=tour&diag=1 on the web, VT_PERF_DIAG=1 natively; 5 Dec 2026 phone lag
## rounds): at each spot in DIAG_SPOTS the normal view and each variant (DIAG_VARIANTS)
## take turns, DIAG_ROUNDS times, DIAG_FRAMES frames each, so a phone warming up during the run
## slows both sides alike (round 4 measured each variant once, after the normal view, and the
## drift hid the differences). One row per variant: its median frame ms in each round.
## Round 9 variants (6 Dec 2026): which family of scripts makes up the mahjong yard's ~4 ms.
const DIAG_FRAMES := 120
const DIAG_ROUNDS := 3
const DIAG_VARIANTS := ["scripts paused", "people paused", "animals paused", "vehicles paused",
		"games paused", "town paused", "ui paused"]
## The spots diagnosed (round 9, 6 Dec 2026: only the mahjong yard, where round 8 found scripts
## cost about 4 ms on the phone; SCRIPT_GROUPS split them by family).
const DIAG_SPOTS := ["mahjong yard"]
## Other variants _switch_off() knows: "no shadows", "3D x0.4" (round 4), "full mesh detail",
## "3D x0.61" (round 5), "plush hidden", "animals hidden" (round 8).
## "<family> paused" variants: the processing scripts whose file path starts with one of these.
## "town" and "ui" take what the others leave in their folders.
const SCRIPT_GROUPS := {
	"people": ["res://scripts/characters/"],
	"animals": ["res://scripts/world/park_animals", "res://scripts/world/animal", "res://scripts/animals/"],
	"vehicles": ["res://scripts/world/driveable_vehicle", "res://scripts/world/turboprop",
		"res://scripts/world/road_vehicle", "res://scripts/world/vehicle_", "res://scripts/world/swan_boat"],
	"games": ["res://scripts/learning/"],
	"town": ["res://scripts/world/", "res://scripts/core/", "res://scripts/buildings/",
		"res://scripts/objects/", "res://scripts/language/"],
	"ui": ["res://scripts/ui/", "res://scripts/player/"],
}
const SLOW_MS := 33.4
## The heat run (?heat=1 or VT_PERF_HEAT=1; round 10, 6 Dec 2026): the mahjong yard held for
## HEAT_WINDOWS windows of HEAT_SECONDS, one row each (fps, median frame, late frames), to see
## the phone slow down as it warms. ?fps=30 (VT_FPS) caps the frame rate for the whole tour.
const HEAT_WINDOWS := 9
const HEAT_SECONDS := 20.0
const DESIGN := Vector2(1100, 800)

var main: Node
var rows: Array[String] = []
var _status: Label
var _card: Control
var _text := ""
## Progress for the status line (step N of _steps, time since the tour started), so a long
## diagnostic run on a slow phone does not look like a loop (5 Dec 2026, round 5).
var _step := 0
var _steps := 0
var _started_ms := 0
## Memory trail (6 Dec 2026, flight crash: the phone reloads the page during the 100 m flight, so
## the results never arrive): once a second while the tour runs, a "PERF TOUR MEM" line with the
## current step, GPU and page memory, absent units and the view distance. The test page's banner
## keeps those lines in localStorage and shows them after a reload.
var _label := ""
var _peak_gpu := 0.0
var _peak_page := 0.0
var _next_mem_ms := 0
var _done := false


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
	_label = text
	if _steps > 0:
		var seconds := (Time.get_ticks_msec() - _started_ms) / 1000
		text = "step %d of %d, %d:%02d - %s" % [_step, _steps, seconds / 60, seconds % 60, text]
	_status.text = "Speed test: " + text
	print("PERF TOUR ", text)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _process(_delta: float) -> void:
	if _started_ms == 0 or _done or Time.get_ticks_msec() < _next_mem_ms:
		return
	_next_mem_ms = Time.get_ticks_msec() + 1000
	_trail()


func _page_mb() -> float:
	if OS.has_feature("web"):
		return float(JavaScriptBridge.eval("(function () { try { return window.bonWasmMemory ? window.bonWasmMemory.buffer.byteLength : 0; } catch (e) { return 0; } })()", true)) / 1048576.0
	return OS.get_static_memory_usage() / 1048576.0


## One memory trail line (see _label).
func _trail() -> void:
	var gpu := _info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0
	var page := _page_mb()
	_peak_gpu = maxf(_peak_gpu, gpu)
	_peak_page = maxf(_peak_page, page)
	var seconds := (Time.get_ticks_msec() - _started_ms) / 1000
	var camera: Camera3D = main.player.camera if is_instance_valid(main) and main.get("player") != null else null
	var absent: int = (main.get("pending_units") as Array).size() if is_instance_valid(main) else -1
	print("PERF TOUR MEM %d:%02d %s | GPU %d | page %d | absent units %d | view %d m | %.0f fps" % [seconds / 60,
		seconds % 60, _label.get_slice(" - ", _label.get_slice_count(" - ") - 1), roundi(gpu), roundi(page),
		absent, roundi(camera.far) if camera != null else -1, Engine.get_frames_per_second()])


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
	# Six views (four on foot, two in flight), plus each diagnosed spot's conditions times its rounds.
	# ?part=ground (or VT_PERF_PART) skips the flight, ?part=flight measures only the flight
	# (6 Dec 2026: the phone crashed in the flight, so the two halves are tested apart).
	var part := _part()
	_steps = (0 if part == "flight" else 4 + (DIAG_SPOTS.size() * (1 + DIAG_VARIANTS.size()) * DIAG_ROUNDS if _diag_asked() else 0)
		+ (HEAT_WINDOWS if _param("heat", "VT_PERF_HEAT") == "1" else 0)) \
		+ (0 if part == "ground" else 2)
	var cap_before := Engine.max_fps
	var cap := int(_param("fps", "VT_FPS"))
	if cap > 0:
		Engine.max_fps = cap
	_started_ms = Time.get_ticks_msec()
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
	rows.append("Frame cap: %s" % ("%d fps" % cap if cap > 0 else "none (screen rate)"))
	rows.append("view: p50 / p95 / max ms, frames > 33 ms | draws, M tris | GPU MB")

	if part != "flight":
		await _ground(town)
	if part != "ground":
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
	Engine.max_fps = cap_before
	_finish_rows()


## The tour's views on foot: street, bedroom, mahjong yard and zoo (diagnosed spots with ?diag=1).
func _ground(town: Node3D) -> void:
	await _measure("street")
	await _diagnose("street")
	await main.ensure_unit("home")
	var home: Node3D = ModularTown.building(town, "home")
	if home != null:
		_place(home.to_global(BED_SPOT + Vector3(0, 0.1, 0)), home.global_basis * BED_LOOK)
		await _measure("bedroom")
		var table := home.find_child("MahjongTable", true, false) as Node3D
		if table != null:
			_place(table.global_position + table.global_basis.z * 4.0, -table.global_basis.z)
			await _measure("mahjong yard")
			await _diagnose("mahjong yard")
			await _heat("mahjong yard")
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
			await _diagnose("zoo")


func _finish_rows() -> void:
	_trail()
	_done = true
	var ram := _page_mb()
	var took := (Time.get_ticks_msec() - _started_ms) / 1000
	rows.append("Tour took %d:%02d" % [took / 60, took % 60])
	var SculptCache := preload("res://scripts/characters/sculpt_cache.gd")
	rows.append("Plush detail levels %s: %.2f M triangles" % ["on" if SculptCache.lods_on() else "off (lod=0)", SculptCache.lod_triangles / 1e6])
	rows.append("Peak memory: GPU %d MB, page %d MB" % [roundi(_peak_gpu), roundi(_peak_page)])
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


func _part() -> String:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('part') || ''", true))
	return OS.get_environment("VT_PERF_PART")


## A test switch: the URL parameter `name` on the web, else the environment variable `env`.
func _param(name: String, env: String) -> String:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('%s') || ''" % name, true))
	return OS.get_environment(env)


## The heat run (see HEAT_WINDOWS): stays put and adds a row per window. A frame is late when it
## took more than 1.5 frames of the cap (or of 60 fps without one).
func _heat(label: String) -> void:
	if _param("heat", "VT_PERF_HEAT") != "1":
		return
	var budget := 1000.0 / (Engine.max_fps if Engine.max_fps > 0 else 60)
	for window in HEAT_WINDOWS:
		_step += 1
		_say("%s, staying put (%d of %d)" % [label, window + 1, HEAT_WINDOWS])
		var times: Array[float] = []
		var start := Time.get_ticks_usec()
		var last := start
		while last - start < HEAT_SECONDS * 1e6:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append((now - last) / 1000.0)
			last = now
		var late := times.filter(func(ms: float) -> bool: return ms > budget * 1.5).size()
		var seconds := (last - start) / 1e6
		times.sort()
		var at := roundi((window + 1) * HEAT_SECONDS)
		rows.append("  heat %d:%02d: %.0f fps, p50 %.1f / p95 %.1f ms, %d late" % [at / 60, at % 60,
			times.size() / seconds, times[times.size() / 2], times[int(times.size() * 0.95)], late])
		print("PERF TOUR ", rows.back())


func _diag_asked() -> bool:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('diag') || ''", true)) == "1"
	return OS.get_environment("VT_PERF_DIAG") == "1"


## The diagnostic tour's variants at one spot (see DIAG_VARIANTS): each is switched off, measured
## (rows "  <spot> - <variant>") and put back.
func _diagnose(label: String) -> void:
	if not _diag_asked():
		return
	if not DIAG_SPOTS.has(label):
		return
	var names: Array = ["normal"] + DIAG_VARIANTS
	var results := {}
	for name in names:
		results[name] = []
	for round in DIAG_ROUNDS:
		for name in names:
			var undo := _switch_off(name)
			results[name].append(await _measure("%s - %s %d" % [label, name, round + 1], false, DIAG_FRAMES, false))
			undo.call()
	for name in names:
		var runs: Array = results[name]
		var mean := 0.0
		var slow := 0
		for run in runs:
			mean += run.mean / runs.size()
			slow += run.slow
		rows.append("  %s - %s: %s ms (mean %.1f), %d slow | %d, %.2f" % [label, name,
			" / ".join(runs.map(func(run) -> String: return "%.1f" % run.p50)), mean, slow,
			roundi(runs[-1].draws), runs[-1].tris])
		print("PERF TOUR ", rows.back())
	await _frames(30)


## The SCRIPT_GROUPS family of a script file ("" when none): the first family listing a prefix of
## it, the specific families before "town" and "ui".
func _family(path: String) -> String:
	for family in SCRIPT_GROUPS:
		for prefix in SCRIPT_GROUPS[family]:
			if path.begins_with(prefix):
				return family
	return ""


func _switch_off(variant: String) -> Callable:
	var changed: Array = []
	var town: Node = main.apartment
	match variant:
		"plush hidden", "animals hidden":
			for node in town.find_children("*", "Node3D", true, false):
				var path: String = node.scene_file_path
				var hit := (path.ends_with("_plush.tscn") or path.begins_with("res://scenes/characters/")) \
						if variant == "plush hidden" else (path.begins_with("res://scenes/animals/") or node.is_in_group("wandering_animals"))
				if hit and node.visible:
					node.visible = false
					changed.append(node)
			return func() -> void:
				for node in changed:
					if is_instance_valid(node):
						node.visible = true
		"scripts paused", "people paused", "animals paused", "vehicles paused", "games paused", "town paused", "ui paused":
			var family := variant.trim_suffix(" paused")
			for node in main.find_children("*", "", true, false):
				if node == self or node.get_script() == null:
					continue
				if family != "scripts" and _family(node.get_script().resource_path) != family:
					continue
				if node.is_processing() or node.is_physics_processing():
					changed.append([node, node.is_processing(), node.is_physics_processing()])
					node.set_process(false)
					node.set_physics_process(false)
			return func() -> void:
				for entry in changed:
					if is_instance_valid(entry[0]):
						entry[0].set_process(entry[1])
						entry[0].set_physics_process(entry[2])
		"no shadows":
			for light in main.find_children("*", "Light3D", true, false):
				if (light as Light3D).shadow_enabled:
					(light as Light3D).shadow_enabled = false
					changed.append(light)
			return func() -> void:
				for light in changed:
					if is_instance_valid(light):
						light.shadow_enabled = true
		"3D x0.4", "3D x0.61":
			var scale := get_viewport().scaling_3d_scale
			get_viewport().scaling_3d_scale = float(variant.substr(4))
			return func() -> void: get_viewport().scaling_3d_scale = scale
		"full mesh detail":
			# 0 = no detail levels: every mesh at full detail, as before round 5.
			var threshold := get_viewport().mesh_lod_threshold
			get_viewport().mesh_lod_threshold = 0.0
			return func() -> void: get_viewport().mesh_lod_threshold = threshold
	return func() -> void: pass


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
## Returns {p50, mean, slow, draws, tris}; with `record` false only shows it as progress.
func _measure(label: String, wait_for_loading := true, frames := FRAMES, record := true) -> Dictionary:
	_step += 1
	_say("%s (settling)" % label)
	await _frames(SETTLE_FRAMES if frames == FRAMES else 30)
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
	for i in frames:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		draws += _info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		tris += _info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var slow := times.filter(func(ms: float) -> bool: return ms > SLOW_MS).size()
	var total := 0.0
	for ms in times:
		total += ms
	times.sort()
	var result := {"p50": times[frames / 2], "mean": total / frames, "slow": slow,
		"draws": draws / frames, "tris": tris / frames / 1e6}
	if not record:
		_say("%s: %.1f ms" % [label, result.p50])
		return result
	rows.append("%s: %.1f / %.1f / %.0f, %d slow | %d, %.2f | %d" % [label, times[frames / 2],
		times[int(frames * 0.95)], times[frames - 1], slow, roundi(draws / frames), tris / frames / 1e6,
		roundi(_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0)])
	print("PERF TOUR ", rows.back())
	return result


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
