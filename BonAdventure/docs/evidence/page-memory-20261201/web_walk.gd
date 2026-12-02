extends Node
## The web half of probe.gd (1 Dec 2026; README.md in this folder): the same town start at the
## home and the same walk, in the web build, then every music track played once. Prints one
## "MEMWALK <json>" line per stop; walk_driver.mjs reads them from headless Chrome's console and
## adds the page's WebAssembly memory and the browser processes' resident sizes. URL options:
## stops=restaurants,school (default ROUTE), wait=<frames to wait for a stop's unit, default 600>,
## settle=<frames after it, default 120>; headless Chrome draws the town slowly, so keep it short.
## docs/* is not exported, so for a scratch export copy this file to
## res://scripts/dev_memwalk_tmp.gd and add at the top of app.gd _ready() (never commit either):
##   if OS.has_feature("web") and str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('memwalk')||''", true)) != "":
##       add_child(load("res://scripts/dev_memwalk_tmp.gd").new()); return
const NearbyUnits := preload("res://scripts/world/nearby_units.gd")
const FarPlushMeshes := preload("res://scripts/characters/far_plush_meshes.gd")
const Sound := preload("res://scripts/core/sound.gd")
const SculptCache := preload("res://scripts/characters/sculpt_cache.gd")
const ROUTE := ["restaurants", "library", "school", "hospital", "police", "bank", "supermarket",
	"sports", "airport", "barn", "chapel", "playground", "mystery", "home"]

var main: Node

func _ready() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func folder_bytes(path: String) -> int:
	var total := 0
	var dir := DirAccess.open(path)
	if dir == null:
		return 0
	for name in dir.get_files():
		var file := FileAccess.open(path.path_join(name), FileAccess.READ)
		if file:
			total += file.get_length()
	for name in dir.get_directories():
		total += folder_bytes(path.path_join(name))
	return total

func report(label: String) -> void:
	await frames(5)
	print("MEMWALK " + JSON.stringify({
		"stage": label,
		"units": (main.apartment.get_meta("loaded_units", []) as Array).size() if main else 0,
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"video_mb": snappedf(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0, 0.1),
		"userfs_mb": snappedf(folder_bytes("user://") / 1048576.0, 0.1),
		# Far plush meshes on the web (sculpt_cache.gd WEB_STRIP_FOLDER, outside user://, 1 Dec 2026).
		"far_files": DirAccess.get_files_at("/tmp/far_meshes/").size() if DirAccess.dir_exists_absolute("/tmp/far_meshes/") else -1,
		"far_mb": snappedf(folder_bytes("/tmp/far_meshes/") / 1048576.0, 0.1),
		"stripped": SculptCache._stripped.size(),
	}))
	await frames(60)   # the driver samples the browser now

func centre(key: String) -> Vector2:
	var box: Array = NearbyUnits.data().boxes[key][0]
	return Vector2((box[0] + box[2]) * 0.5, (box[1] + box[3]) * 0.5)

func stand_at(key: String) -> void:
	var at := centre(key)
	main.player.global_position = main.apartment.to_global(Vector3(at.x, 3.0, at.y))
	main.player.velocity = Vector3.ZERO

func option(name: String, fallback: String) -> String:
	var value: Variant = JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s') || ''" % name, true) if OS.has_feature("web") else ""
	return str(value) if value != null and str(value) != "" else fallback

func run() -> void:
	var route: Array = Array(option("stops", ",".join(ROUTE)).split(","))
	var wait := int(option("wait", "600"))
	var settle := int(option("settle", "120"))
	await frames(30)
	await report("engine")
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var apartment: Node3D = main.get_node("Apartment")
	main.staged_loading = true
	main.initial_units = NearbyUnits.initial_for(centre("home"), apartment.transform.basis.get_scale().x, ["home"])
	get_tree().root.add_child(main)
	await main.town_ready
	stand_at("home")
	await frames(120)
	await report("town at home")
	var nearby := NearbyUnits.new()
	nearby.setup(main)
	main.add_child(nearby)
	var plushes := FarPlushMeshes.new()
	plushes.setup(main)
	main.add_child(plushes)
	for key in route:
		var waited := 0
		while waited < wait:
			stand_at(key)
			await get_tree().process_frame
			waited += 1
			if (main.apartment.get_meta("loaded_units", []) as Array).has(key) and waited > 60:
				break
		await frames(settle)
		await report("at " + key)
	var sound = Sound.shared()
	if sound == null:
		sound = Sound.new()
		add_child(sound)
	for track in sound.track_names():
		sound.play_music(track)
		await frames(120)
	await report("all music played")
	print("MEMWALK done")
