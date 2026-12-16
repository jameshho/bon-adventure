extends SceneTree
## Skipping the welcome tutorial as its first line starts (user, 15 Dec 2026: "if they press skip
## tutorial exactly at that moment where the dialogue started, then just allow it to dim and dim
## naturally and then enter the loading screen"; tutorial.gd skip(), app.gd _load_rest()): the
## screen dims first; the player gets up from the bed and is moved only while it is dark; the
## loading screen (native: every building at once) comes on the dark screen.
## HOME=<scratch>/home godot --path . --audio-driver Dummy --always-on-top \
##   --script res://docs/evidence/tutorial-skip-20261215/verify.gd
const ProfileManager := preload("res://scripts/core/profile_manager.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const SaveStore := preload("res://scripts/core/save_store.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")
const SHOTS := "res://docs/evidence/tutorial-skip-20261215/"

var checks := 0
var failures := 0
var render := false
var app: Node
var main: Node
var tutorial: Node

func _initialize() -> void:
	run.call_deferred()

func note(text: String) -> void:
	printerr(text)

func check(ok: bool, label: String) -> void:
	checks += 1
	failures += 0 if ok else 1
	note(("PASS " if ok else "FAIL ") + label)

func frames(n: int) -> void:
	for i in n:
		await process_frame

func wait_until(test: Callable, seconds := 20.0) -> bool:
	var ends := Time.get_ticks_msec() + int(seconds * 1000.0)
	while not test.call() and Time.get_ticks_msec() < ends:
		await process_frame
	return test.call()

func shot(title: String) -> void:
	if render:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(SHOTS + title + ".png"))

func watchdog() -> void:
	await create_timer(300.0).timeout
	check(false, "the run hung")
	finish()

func shown() -> String:
	return str(main.shop_panel.current_line().get("foreign", "")) if main.shop_panel.is_dialogue_visible() else ""

func dark() -> float:
	return tutorial.zone._fade.color.a

var old_screens: Array = []

## A loading screen that came after skip was pressed (the first one may still be fading out).
func screen_up() -> bool:
	return app.get_children().any(func(c) -> bool: return c.get_script() == preload("res://scripts/ui/loading_screen.gd") and not old_screens.has(c))

func run() -> void:
	if FileAccess.file_exists("user://profiles/index.json") or FileAccess.file_exists(GameSettings.PATH):
		print("TUTORIAL SKIP: refusing to run, saves exist (use an isolated HOME)")
		quit(1)
		return
	render = DisplayServer.get_name() != "headless"
	if render:
		DisplayServer.window_set_size(Vector2i(1280, 800))
	watchdog()
	var id: String = ProfileManager.shared().create("Ana", "Ana", "bonbon")
	preload("res://scripts/core/app.gd")._skip_splash = true
	app = load("res://scenes/app.tscn").instantiate()
	root.add_child(app)
	current_scene = app
	await frames(3)
	app.start_town(id)
	while app.main == null or app.loading != null or app.main.process_mode == Node.PROCESS_MODE_DISABLED:
		await process_frame
	main = app.main
	tutorial = main.get_node_or_null("Tutorial")
	check(tutorial != null and tutorial.running, "a new profile starts the tutorial")
	if tutorial == null:
		finish()
		return
	var first: String = Lexicon.shared().phrase("tutorial.good_morning", Lexicon.shared().native)
	check(await wait_until(func() -> bool: return shown() == first, 30.0), "the first line shows (%s)" % shown())
	check(main.player.seated, "the player is on the bed")
	await shot("1_first_line")
	var bed: Vector3 = main.player.global_position
	old_screens = app.get_children().filter(func(c) -> bool: return c.get_script() == preload("res://scripts/ui/loading_screen.gd"))
	note("loading screens still up when skip is pressed: %d" % old_screens.size())
	tutorial._skip_button.pressed.emit()
	await frames(2)
	main.shop_panel.quit_yes.pressed.emit()
	# Every frame until it ends: when the player gets up or moves, and when the loading screen comes.
	var stood_at := -1.0
	var moved_at := -1.0
	var screen_at := -1.0
	var mid_shot := false
	var ends := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < ends and (tutorial.running or tutorial.skipping or tutorial.zone.fading):
		if stood_at < 0.0 and not main.player.seated:
			stood_at = dark()
		if moved_at < 0.0 and main.player.global_position.distance_to(bed) > 1.0:
			moved_at = dark()
		if screen_at < 0.0 and screen_up():
			screen_at = dark()
		if not mid_shot and dark() > 0.4 and dark() < 0.8:
			mid_shot = true
			await shot("2_dimming")
			continue
		await process_frame
	note("skip: stood up at darkness %.2f, moved at %.2f, loading screen at %.2f" % [stood_at, moved_at, screen_at])
	check(stood_at >= 0.99, "the player gets up only once the screen is dark (%.2f)" % stood_at)
	check(moved_at >= 0.99, "the player is moved only while it is dark (%.2f)" % moved_at)
	check(screen_at < 0.0 or screen_at >= 0.99, "the loading screen comes on the dark screen (%.2f; -1 = none)" % screen_at)
	await shot("3_after_skip")
	check(not tutorial.running and not tutorial.skipping, "the tutorial has ended")
	check(bool(ProfileManager.shared().active_profile().get("tutorial", {}).get("done", false)), "the profile records it as done")
	check(await wait_until(func() -> bool: return not screen_up(), 120.0), "the loading screen goes")
	await frames(20)
	check(dark() < 0.01 and main.player.controls_enabled, "the screen is clear and the player can walk")
	await shot("4_outside_home")
	finish()

func finish() -> void:
	SaveStore.remove_tree("user://profiles")
	note("TUTORIAL SKIP: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
