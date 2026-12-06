extends SceneTree
## Round 3 left the mahjong yard (788 draws, 25 ms) and the zoo (682, 23 ms) slower on the phone
## than the street (724, 17 ms): what besides draw calls costs there? At the speed test's spots
## (scripts/ui/perf_tour.gd placement) it measures script time (Performance TIME_PROCESS and
## TIME_PHYSICS_PROCESS), the viewport's render CPU/GPU time, draws and triangles, then turns off
## processing for one script at a time (the busiest ones) to see what each script costs. Prints
## "COSTS" lines.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 godot --audio-driver Dummy --path . --resolution 1560x720 --script res://docs/evidence/street-draws-20261205/costs.gd
const ModularTown := preload("res://scripts/world/modular_town.gd")
const FRAMES := 90
const BED_SPOT := Vector3(-4.4, 0.0, -9.6)
const BED_LOOK := Vector3(-1.0, 0.0, 0.0)
var game: Node

func _initialize(): run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func place(spot: Vector3, facing: Vector3) -> void:
	var player: CharacterBody3D = game.player
	player.global_position = spot
	player.velocity = Vector3.ZERO
	player.rotation.y = atan2(-facing.x, -facing.z)
	player.camera_yaw = player.rotation.y
	player.reset_camera()

# [process ms, physics ms, render cpu ms, render gpu ms, draws, M tris] averaged over FRAMES.
func sample() -> Array:
	var vp := root.get_viewport_rid()
	var sums := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for i in FRAMES:
		await process_frame
		sums[0] += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		sums[1] += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		sums[2] += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
		sums[3] += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		sums[4] += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		sums[5] += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6
	return sums.map(func(v: float) -> float: return v / FRAMES)

func line(label: String, s: Array) -> String:
	return "%-28s process %.2f  physics %.2f  render cpu %.2f  gpu %.2f | %d draws %.2f M" % [label, s[0], s[1], s[2], s[3], s[4], s[5]]

# Processing nodes by script, busiest kinds first.
func scripts() -> Dictionary:
	var by := {}
	for node in game.find_children("*", "", true, false):
		if not (node.is_processing() or node.is_physics_processing()):
			continue
		var script: Script = node.get_script()
		var key: String = script.resource_path.get_file() if script != null else node.get_class()
		if not by.has(key):
			by[key] = []
		by[key].append(node)
	return by

func spot(label: String) -> void:
	await frames(60)
	var nearby: Node = game.get_node_or_null("NearbyUnits")
	if nearby != null and nearby.has_method("settled"):
		var ends := Time.get_ticks_msec() + 60000
		while not nearby.settled() and Time.get_ticks_msec() < ends:
			await process_frame
	await frames(60)
	var base := await sample()
	print("COSTS ", line(label, base))
	var by := scripts()
	var kinds: Array = by.keys()
	kinds.sort_custom(func(a, b) -> bool: return by[a].size() > by[b].size())
	print("COSTS %s processing nodes: %s" % [label, ", ".join(kinds.slice(0, 25).map(func(k) -> String: return "%s %d" % [k, by[k].size()]))])
	for kind in kinds.slice(0, 25):
		var states: Array = []
		for node in by[kind]:
			states.append([node, node.is_processing(), node.is_physics_processing()])
			node.set_process(false)
			node.set_physics_process(false)
		await frames(5)
		var off := await sample()
		for state in states:
			if is_instance_valid(state[0]):
				state[0].set_process(state[1])
				state[0].set_physics_process(state[2])
		print("COSTS %s   without %-26s saves process %.2f physics %.2f render cpu %.2f" % [label, kind, base[0] - off[0], base[1] - off[1], base[2] - off[2]])

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	while root.get_viewport().disable_3d or game.get("player") == null:
		await process_frame
	await frames(120)
	var town: Node3D = game.apartment
	game.day_night.set_time(14.0 * 60.0)
	game.day_night.pause()
	await spot("street")
	await game.ensure_unit("home")
	var home: Node3D = ModularTown.building(town, "home")
	var table := home.find_child("MahjongTable", true, false) as Node3D
	place(table.global_position + table.global_basis.z * 4.0, -table.global_basis.z)
	await spot("mahjong")
	var zoo := town.get_node_or_null("ParkZoo") as Node3D
	var centre := Vector3.ZERO
	var count := 0
	for animal in zoo.get_children():
		if animal.is_in_group("wandering_animals"):
			centre += animal.global_position
			count += 1
	centre /= count
	var at := centre + Vector3(0, 1.0, -18.0)
	place(at, centre - at)
	await spot("zoo")
	quit(0)
