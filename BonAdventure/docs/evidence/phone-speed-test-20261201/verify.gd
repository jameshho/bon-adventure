extends SceneTree
## Runs the phone speed test (scripts/ui/perf_tour.gd) once natively with nearby loading on, waits
## for its results card, saves a screenshot to user://perf_tour_card.png and checks that the player
## is back at the spot where the tour started and out of the plane. Prints "PASS"/"FAIL" lines.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 VT_PERF_TOUR=1 \
##   /Applications/Godot.app/Contents/MacOS/Godot --path . --audio-driver Dummy --resolution 1560x720 \
##   --script res://docs/evidence/phone-speed-test-20261201/verify.gd

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 30:
		await process_frame
	var start: Vector3 = game.player.global_position
	var tour: Node = null
	var ends := Time.get_ticks_msec() + 300000
	while Time.get_ticks_msec() < ends:
		await process_frame
		tour = game.get_node_or_null("Perf tour")
		if tour != null and tour.get("_card") != null:
			break
	if tour == null or tour.get("_card") == null:
		print("FAIL no results card within 5 min")
		quit(1)
		return
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://perf_tour_card.png")
	var moved: float = game.player.global_position.distance_to(start)
	print("%s player back at the start (%.2f m away)" % ["PASS" if moved < 1.0 else "FAIL", moved])
	print("%s out of the plane" % ("PASS" if not is_instance_valid(game.active_vehicle) else "FAIL"))
	print("%s six views measured" % ("PASS" if tour.rows.size() >= 10 else "FAIL"))
	quit(0)
