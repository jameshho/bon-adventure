extends SceneTree
## CPU per script (1 Dec 2026, improvement plan PERF-01 follow-up; P3-01, ANIM-06).
## Loads the full town like docs/evidence/perf-baseline-20261125/probe.gd, then for three views
## (street at spawn, the zoo facing the animals, the home bedroom; 2 pm, clock paused, vsync and
## frame cap off) runs Godot's own GDScript profiler (the "scripts" profiler of the local
## debugger, so the run needs -d) over exactly 300 frames after a 240-frame settle. Disabling the
## profiler prints an "ACCUMULATED" block (every GDScript function: total and self seconds and
## call count) after this probe's "CPU view <name>" line; parse.py turns the log into tables.
## Self time is wall time inside the function, excluding other GDScript functions it calls but
## including engine calls it makes. A function that awaits counts its suspended time too, so
## coroutines (this probe's own `run`) are excluded in parse.py.
## Writes nothing into the project; screenshots go to the isolated HOME's user://.
## Run (graphics, muted, isolated HOME, full town; `yes c` answers the -d prompt on a script error):
## yes c | HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none /Applications/Godot.app/Contents/MacOS/Godot -d --audio-driver Dummy --path . --resolution 1560x720 --script res://docs/evidence/cpu-profile-20261201/profile.gd > <scratch>/cpu.log 2>&1
## python3 docs/evidence/cpu-profile-20261201/parse.py <scratch>/cpu.log
const ModularTown := preload("res://scripts/world/modular_town.gd")
const BED_SPOT := Vector3(-4.4, 0.0, -9.6)
const BED_LOOK := Vector3(-1.0, 0.0, 0.0)
const FRAMES := 300
var game: Node

func _initialize(): run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func measure(label: String) -> void:
	await frames(240)
	var times := []
	var cam := root.get_camera_3d()
	print("CPU view %s camera at %s" % [label, str(cam.global_position.round()) if cam else "none"])
	EngineDebugger.profiler_enable("scripts", true)
	var started := Time.get_ticks_usec()
	var last := started
	for i in FRAMES:
		await process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
	EngineDebugger.profiler_enable("scripts", false)
	var wall := (Time.get_ticks_usec() - started) / 1e6
	times.sort()
	print("CPU frames %s: %d frames in %.3f s; p50 %.2f ms, p95 %.2f, max %.2f; draws %d" % [label, FRAMES, wall,
		times[FRAMES / 2], times[int(FRAMES * 0.95)], times[FRAMES - 1],
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://cpu_%s.png" % label)

func run():
	if not EngineDebugger.has_profiler("scripts"):
		print("CPU error: run with -d (the local debugger's scripts profiler)")
		quit(1)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(40)
	if not "day_night" in game:
		# main.gd failed to compile (e.g. a worktree that was never imported): stop before the
		# -d prompt repeats a runtime error every frame (1 Dec 2026, first run).
		print("CPU error: Main did not load; import the project first (--headless --import)")
		quit(1)
		return
	print("CPU conditions: window %s, godot %s, %s" % [root.get_visible_rect().size,
		Engine.get_version_info().string, RenderingServer.get_video_adapter_name()])
	game.day_night.set_time(14.0 * 60.0)
	game.day_night.pause()
	var player = game.player
	var town: Node3D = game.apartment
	await measure("street")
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
			player.global_position = centre + Vector3(0, 1.0, -18.0)
			var look: Vector3 = centre - player.global_position
			player.rotation.y = atan2(-look.x, -look.z)
			player.camera_yaw = player.rotation.y
			player.reset_camera()
			print("CPU zoo animals: %d" % count)
			await measure("zoo")
	var home: Node3D = ModularTown.building(town, "home")
	player.global_position = home.to_global(BED_SPOT + Vector3(0, .1, 0))
	var forward: Vector3 = home.global_basis * BED_LOOK
	player.rotation.y = atan2(-forward.x, -forward.z)
	player.camera_yaw = player.rotation.y
	player.reset_camera()
	await measure("bedroom")
	print("CPU done")
	quit()
