extends SceneTree
## Unit cap (6 Dec 2026, flight crash on the phone): nearby_units.gd keeps at most max_units()
## (8) units loaded, frees far units before adding, and at the cap swaps the farthest loaded unit
## for a nearer pending one. Natively with the web path forced (VT_NEARBY=1), headless, no saves:
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 godot --headless --path . --script res://docs/evidence/flight-crash-20261206/verify_cap.gd
## - from the home to the map centre (10 units within 150 m there): never more than 8 loaded,
##   and the 8 are the nearest (within SWAP_MARGIN);
## - the flight's view there (camera far 330 m: every unit within reach): still 8;
## - a jump to the airport (the boarding teleport): never more than 8 on the way, the airport
##   arrives and the far set goes.
const NearbyUnits := preload("res://scripts/world/nearby_units.gd")

var main: Node
var failures := 0
var checks := 0
var most := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + label)

func frames(n: int) -> void:
	for i in n:
		await process_frame
		most = maxi(most, loaded().size())

func loaded() -> Array:
	return main.apartment.get_meta("loaded_units", []) if is_instance_valid(main) else []

func stand(at: Vector2, far := 130.0) -> void:
	main.player.global_position = main.apartment.to_global(Vector3(at.x, 3.0, at.y))
	main.player.velocity = Vector3.ZERO
	main.player.camera.far = far

func box_centre(key: String) -> Vector2:
	var box: Array = NearbyUnits.data().boxes[key][0]
	return Vector2((box[0] + box[2]) * 0.5, (box[1] + box[3]) * 0.5)

func video_mb() -> float:
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0

## Holds the player at `at` until nearby loading settles (or `limit` frames), counting the peak.
func settle_at(nearby: Node, at: Vector2, far: float, limit: int) -> int:
	var waited := 0
	# Let nearby loading check the new spot first (every 0.25 s; headless frames are short).
	var check_after := Time.get_ticks_msec() + 600
	while Time.get_ticks_msec() < check_after:
		stand(at, far)
		await frames(1)
	while waited < limit and not nearby.settled():
		stand(at, far)
		await frames(1)
		waited += 1
	await frames(30)
	return waited

## True when no pending unit is nearer to `at` than a loaded one by more than SWAP_MARGIN.
func nearest_loaded(at: Vector2) -> bool:
	var scale: float = main.apartment.global_basis.get_scale().x
	var farthest_loaded := 0.0
	for key in loaded():
		farthest_loaded = maxf(farthest_loaded, NearbyUnits.distance(key, at))
	for key in main.pending_units:
		if NearbyUnits.distance(key, at) + NearbyUnits.SWAP_MARGIN / scale < farthest_loaded:
			print("  nearer pending: ", key)
			return false
	return true

func run() -> void:
	check(NearbyUnits.enabled() and NearbyUnits.max_units() == NearbyUnits.MAX_UNITS, "nearby loading on, cap %d" % NearbyUnits.max_units())
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var apartment: Node3D = main.get_node("Apartment")
	var first: Array = NearbyUnits.initial_for(box_centre("home"), apartment.transform.basis.get_scale().x, ["home"])
	main.staged_loading = true
	main.initial_units = first
	get_root().add_child(main)
	await main.town_ready
	await frames(10)
	stand(box_centre("home"))
	print("  start: %d units %s, video %.0f MB" % [loaded().size(), loaded(), video_mb()])
	var nearby := NearbyUnits.new()
	nearby.setup(main)
	main.add_child(nearby)
	most = loaded().size()

	var centre := Vector2(-4.0, 135.0)
	var waited := await settle_at(nearby, centre, 130.0, 4000)
	print("  map centre on foot (%d frames): %d units %s, video %.0f MB" % [waited, loaded().size(), loaded(), video_mb()])
	check(most <= 8, "never more than 8 loaded walking there (peak %d)" % most)
	check(loaded().size() == 8, "8 loaded at the centre (10 within 150 m)")
	check(nearest_loaded(centre), "the loaded ones are the nearest")

	waited = await settle_at(nearby, centre, 330.0, 4000)
	print("  map centre, flight view (%d frames): %d units, video %.0f MB" % [waited, loaded().size(), video_mb()])
	check(most <= 8 and loaded().size() == 8, "still 8 with the 100 m flight's view (peak %d)" % most)

	most = loaded().size()
	var airport := box_centre("airport")
	waited = await settle_at(nearby, airport, 130.0, 4000)
	print("  airport (%d frames): %d units %s, video %.0f MB" % [waited, loaded().size(), loaded(), video_mb()])
	check(most <= 8, "never more than 8 on the jump to the airport (peak %d)" % most)
	check(loaded().has("airport"), "the airport arrives")
	check(nearest_loaded(airport), "the loaded ones are the nearest to the airport")
	check(not loaded().has("bank") and not loaded().has("mystery"), "the far east units went")
	nearby.set_process(false)
	print("CAP CHECK %d / %d PASS" % [checks - failures, checks])
	main.queue_free()
	await frames(2)
	quit(1 if failures > 0 else 0)
