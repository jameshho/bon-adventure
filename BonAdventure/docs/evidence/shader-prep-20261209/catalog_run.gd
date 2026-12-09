extends SceneTree
## Loads the town like the app, runs UnitWarmup.warm_loaded() then warm_catalog(), and prints how
## many catalogue variants were new and how long they took (9 Dec 2026, shader prep).
const UnitWarmup := preload("res://scripts/world/unit_warmup.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 30:
		await process_frame
	var started := Time.get_ticks_msec()
	await UnitWarmup.warm_loaded(game)
	print("CATALOG RUN warm_loaded %d ms, %d variants seen" % [Time.get_ticks_msec() - started, UnitWarmup._seen.size()])
	started = Time.get_ticks_msec()
	var catalog = load(UnitWarmup.CATALOG)
	print("CATALOG RUN catalogue entries ", catalog.get_meta("entries", []).size())
	await UnitWarmup.warm_catalog(game)
	print("CATALOG RUN warm_catalog %d ms, %d new" % [Time.get_ticks_msec() - started, UnitWarmup.last_count])
	quit()
