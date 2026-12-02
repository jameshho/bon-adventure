extends SceneTree
## Indoor spikes (1 Dec 2026): why the home bedroom has periodic slow frames (p95 16 ms at p50
## 9 ms) while outdoor views do not. Diagnostic only, changes no gameplay code. In the bedroom
## (the PERF-01 spot, 2 pm, clock paused):
## 1. "log": FRAMES frames with the frame time, process time, render CPU/GPU time and, per frame,
##    which periodic work ran (indoor visibility's 0.25 s check, day/night's 0.25 s indoor probe,
##    main's 0.25 s HUD tick, a fill measure step, a visibility apply step). Prints the slow
##    frames, the gaps between them and the mean frame time with and without each kind of work.
## 2. "ablate": FRAMES frames each with one periodic timer held off (by pushing its private
##    accumulator far below zero), then all of them.
## 3. "direct": each suspect called REPS times on its own, timed with Time.get_ticks_usec().
## Writes nothing into the project; prints "SPIKE" lines.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 godot --audio-driver Dummy --path . --resolution 1560x720 --script res://docs/evidence/indoor-spikes-20261201/diagnose.gd
const ModularTown := preload("res://scripts/world/modular_town.gd")
const VehicleControls := preload("res://scripts/core/vehicle_controls.gd")
const RoomNames := preload("res://scripts/world/room_names.gd")
const BED_SPOT := Vector3(-4.4, 0.0, -9.6)
const BED_LOOK := Vector3(-1.0, 0.0, 0.0)
const FRAMES := 600
const REPS := 40
var game: Node
var iv: Node
var dn: Node
var vp_rid: RID
var nu: Node

func _initialize(): run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func pct(sorted: Array, p: float) -> float:
	return sorted[mini(int(sorted.size() * p), sorted.size() - 1)]

func summary(times: Array) -> String:
	var s := times.duplicate()
	s.sort()
	var total := 0.0
	for t in s: total += t
	return "p50 %.2f p95 %.2f max %.2f mean %.2f" % [pct(s, .5), pct(s, .95), s[-1], total / s.size()]

## Frame log. `hold` names timers held off: "iv", "dn", "hud".
func record(label: String, hold: Array, n := FRAMES) -> Array:
	var rows := []
	var last := Time.get_ticks_usec()
	var prev_iv: float = iv._timer
	var prev_dn: float = dn._since_probe
	var prev_hud: float = game.hud_status_timer
	var prev_nu: float = nu._timer if nu != null else 0.0
	for i in n:
		if "iv" in hold: iv._timer = -1e9
		if "dn" in hold: dn._since_probe = -1e9
		if "hud" in hold: game.hud_status_timer = -1e9
		if "nu" in hold and nu != null: nu._timer = -1e9
		prev_nu = nu._timer if nu != null else 0.0
		var scanning: bool = not iv._jobs.is_empty()
		prev_iv = iv._timer; prev_dn = dn._since_probe; prev_hud = game.hud_status_timer
		var fill_job: bool = not dn._job.is_empty()
		var applying: bool = iv._cursor < iv._chunks.size()
		await process_frame
		var now := Time.get_ticks_usec()
		rows.append({
			"i": i, "ms": (now - last) / 1000.0,
			"proc": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			"cpu": RenderingServer.viewport_get_measured_render_time_cpu(vp_rid),
			"gpu": RenderingServer.viewport_get_measured_render_time_gpu(vp_rid),
			"draws": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			"iv": iv._timer < prev_iv, "dn": dn._since_probe < prev_dn, "hud": game.hud_status_timer < prev_hud,
			"fill": fill_job, "apply": applying, "scan": scanning,
			"nu": nu != null and nu._timer < prev_nu,
		})
		last = now
	var times := rows.map(func(r): return r.ms)
	print("SPIKE %s: %s" % [label, summary(times)])
	return rows

func analyse(rows: Array) -> void:
	var times := rows.map(func(r): return r.ms)
	var s := times.duplicate(); s.sort()
	var p50: float = pct(s, .5)
	var slow := rows.filter(func(r): return r.ms > p50 * 1.5)
	print("SPIKE slow frames (> 1.5 x p50 %.2f): %d of %d" % [p50, slow.size(), rows.size()])
	var gaps := {}
	for k in range(1, slow.size()):
		var g: int = slow[k].i - slow[k - 1].i
		gaps[g] = int(gaps.get(g, 0)) + 1
	var keys := gaps.keys(); keys.sort()
	print("SPIKE gaps between slow frames (frames: count): ", ", ".join(keys.map(func(k): return "%d:%d" % [k, gaps[k]])))
	for r in slow.slice(0, 40):
		print("SPIKE   frame %d %.2f ms | proc %.2f render cpu %.2f gpu %.2f | %d draws | %s" % [r.i, r.ms, r.proc, r.cpu, r.gpu, r.draws,
			" ".join(["iv", "dn", "hud", "nu", "fill", "apply", "scan"].filter(func(k): return r[k]))])
	for key in ["iv", "dn", "hud", "nu", "fill", "apply", "scan"]:
		var on := rows.filter(func(r): return r[key])
		var off := rows.filter(func(r): return not r[key])
		if on.is_empty() or off.is_empty():
			print("SPIKE   %s: on %d frames" % [key, on.size()])
			continue
		var mean := func(a: Array, f: String) -> float:
			var t := 0.0
			for r in a: t += r[f]
			return t / a.size()
		print("SPIKE   %s ran in %d frames: mean %.2f ms (proc %.2f, cpu %.2f, gpu %.2f) vs %.2f (proc %.2f, cpu %.2f, gpu %.2f) | slow share %.0f%% vs %.0f%%" % [
			key, on.size(), mean.call(on, "ms"), mean.call(on, "proc"), mean.call(on, "cpu"), mean.call(on, "gpu"),
			mean.call(off, "ms"), mean.call(off, "proc"), mean.call(off, "cpu"), mean.call(off, "gpu"),
			100.0 * on.filter(func(r): return r.ms > p50 * 1.5).size() / on.size(),
			100.0 * off.filter(func(r): return r.ms > p50 * 1.5).size() / off.size()])

func time_call(label: String, f: Callable) -> void:
	var t := []
	for i in REPS:
		var a := Time.get_ticks_usec()
		f.call()
		t.append((Time.get_ticks_usec() - a) / 1000.0)
	t.sort()
	print("SPIKE direct %s: median %.3f ms, max %.3f ms" % [label, t[t.size() / 2], t[-1]])

## Tour mode (VT_PERF_TOUR=1, with the uncommitted scripts/ui/perf_tour.gd of 1 Dec): the phone
## speed test runs as on 1 Dec (vsync on, HUD and FPS readout shown); this logs the same frames
## each on-foot view measures, with the per-frame flags.
func tour() -> void:
	vp_rid = root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp_rid, true)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(30)
	iv = game.indoor_visibility
	dn = game.day_night
	nu = game.get_node_or_null("NearbyUnits")
	var t: Node = null
	while t == null:
		await process_frame
		t = game.get_node_or_null("Perf tour")
	for view in ["street", "bedroom", "mahjong yard", "zoo"]:
		while t._status == null or not t._status.text.ends_with(": " + view + " (measuring)"):
			await process_frame
		if view == "bedroom":
			print("SPIKE room %s | indoor_visibility hiding %s, %d hidden, %d chunks, %d jobs | fill fits %d, job %s, indoor %.2f" % [
				game.current_room(), iv.is_hiding(), iv.hidden_count(), iv._chunks.size(), iv._jobs.size(), dn._fits.size(), not dn._job.is_empty(), dn.indoor])
		analyse(await record("tour " + view, [], 300))
	while t.get("_card") == null:
		await process_frame
	print("SPIKE tour card:\n", "\n".join(t.rows))
	print("SPIKE done")
	quit()

func run():
	if OS.get_environment("VT_PERF_TOUR") == "1":
		await tour()
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	vp_rid = root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp_rid, true)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(40)
	iv = game.indoor_visibility
	dn = game.day_night
	game.day_night.set_time(14.0 * 60.0)
	game.day_night.pause()
	var player = game.player
	var home: Node3D = ModularTown.building(game.apartment, "home")
	player.global_position = home.to_global(BED_SPOT + Vector3(0, .1, 0))
	var forward: Vector3 = home.global_basis * BED_LOOK
	player.rotation.y = atan2(-forward.x, -forward.z)
	player.camera_yaw = player.rotation.y
	player.reset_camera()
	await frames(300)
	nu = game.get_node_or_null("NearbyUnits")
	print("SPIKE nearby loading %s, %d units loaded, %d pending" % ["on" if nu != null else "off", game._unit_nodes.size(), game.pending_units.size()])
	print("SPIKE room %s | indoor_visibility hiding %s, %d hidden, %d chunks, %d movers, %d jobs | fill fits %d, indoor %.2f" % [
		game.current_room(), iv.is_hiding(), iv.hidden_count(), iv._chunks.size(), iv._movers.size(), iv._jobs.size(), dn._fits.size(), dn.indoor])
	analyse(await record("vsync off, nothing held", []))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	await frames(60)
	analyse(await record("vsync on, nothing held", []))
	await record("vsync on, hold iv check", ["iv"])
	await record("vsync on, hold day/night probe", ["dn"])
	await record("vsync on, hold main HUD tick", ["hud"])
	await record("vsync on, hold nearby check", ["nu"])
	await record("vsync on, hold all four", ["iv", "dn", "hud", "nu"])
	await record("vsync on, again nothing held", [])
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state
	var building: AABB = iv._building_at(player.global_position)
	time_call("indoor_visibility._check", func(): iv._check())
	time_call("  _indoors", func(): iv._indoors(player))
	time_call("  _building_at", func(): iv._building_at(player.global_position))
	time_call("  _near_exit", func(): iv._near_exit(player.global_position, building))
	time_call("  _opening_near", func(): iv._opening_near(player, building))
	time_call("  movers loop", func():
		for chunk in iv._movers:
			chunk.want = not iv._touches(iv._mover_box(chunk))
			iv._apply(chunk))
	time_call("day_night._probe_indoor", func(): dn._probe_indoor())
	time_call("  in_room_fill", func(): dn.in_room_fill(player.global_position + Vector3.UP * 1.6))
	time_call("day_night._apply_fill", func(): dn._apply_fill())
	time_call("main.current_room", func(): game.current_room())
	time_call("VehicleControls.update_home", func(): VehicleControls.update_home(game))
	time_call("achievement_hooks.tick", func(): preload("res://scripts/learning/achievement_hooks.gd").tick(game))
	if nu != null:
		time_call("nearby_units._next_unit", func(): nu._next_unit(nu._last_spot))
	print("SPIKE done")
	quit()
