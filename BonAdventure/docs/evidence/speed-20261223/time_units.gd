extends SceneTree
## How long a building's leaving and arriving hold up one frame (README.md here). Three rounds per
## building, the quickest counts: the Mac was busy. Works on older versions too (no slow freeing there).
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 VT_PHONE=1 godot --headless --path . --script res://docs/evidence/speed-20261223/time_units.gd
func _initialize() -> void:
	run.call_deferred()

func longest_frame(done: Array) -> float:
	var worst := 0.0
	var last := Time.get_ticks_usec()
	while not done[0]:
		await process_frame
		var now := Time.get_ticks_usec()
		worst = maxf(worst, (now - last) / 1000.0)
		last = now
	return worst

func run() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	while main.closed_buildings == null or main.closed_buildings._zone == null:
		await process_frame
	Engine.max_fps = 0
	var slow: bool = main.get("_leaving") != null
	var sums := [0.0, 0.0, 0.0]
	for key in ["home", "police", "burger", "warehouse", "bank", "barn"]:
		var best := [INF, INF, INF]
		for i in 4:
			if main.pending_units.has(key):
				var done := [false]
				var adding := func() -> void:
					await main.add_unit(key)
					done[0] = true
				adding.call()
				var worst: float = await longest_frame(done)
				if i > 0:
					best[1] = minf(best[1], worst)
			for f in 10: await process_frame
			var a := Time.get_ticks_usec()
			if slow: main.remove_unit(key, 0.0, true)
			else: main.remove_unit(key, 0.0)
			best[0] = minf(best[0], (Time.get_ticks_usec() - a) / 1000.0)
			var after := 0.0
			for f in 40:
				a = Time.get_ticks_usec()
				await process_frame
				after = maxf(after, (Time.get_ticks_usec() - a) / 1000.0)
			best[2] = minf(best[2], after)
		print("UNIT %s: leaving %.1f ms, longest frame after it %.1f ms, arriving: longest frame %.1f ms" % [key, best[0], best[2], best[1]])
		for i in 3: sums[i] += best[i] / 6.0
	print("UNIT average: leaving %.1f, after %.1f, arriving %.1f" % [sums[0], sums[2], sums[1]])
	quit()
