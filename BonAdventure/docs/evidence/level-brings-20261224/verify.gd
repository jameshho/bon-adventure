extends SceneTree
## 24 December 2026: what each level of a game brings, in the minigame picker (game_launcher.gd
## brings(), data/phrases.json games_level.<game>_<level>): every level has its text in every language, each fits
## on one line and the window fits the screen. Views go to $OUT_DIR. Needs graphics and an isolated HOME:
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --always-on-top --audio-driver Dummy \
##     --resolution 667x375 --script res://docs/evidence/level-brings-20261224/verify.gd
const GameSettings := preload("res://scripts/core/game_settings.gd")
const UiText := preload("res://scripts/language/ui_text.gd")
const Board := preload("res://scripts/learning/activity_board.gd")
const Progress := preload("res://scripts/learning/game_progress.gd")
var game
var launcher
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", label)

func wait(frames := 4) -> void:
	for i in frames:
		await process_frame

func shot(name: String) -> void:
	await wait(10)
	var out := OS.get_environment("OUT_DIR")
	if out == "":
		return
	RenderingServer.force_draw(false)
	DirAccess.make_dir_recursive_absolute(out)
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)

func fits(label: String) -> void:
	var window: Rect2 = launcher.window.get_global_rect()
	check(Rect2(Vector2.ZERO, Vector2(root.size)).encloses(window), "%s: the window fits the screen %s" % [label, window])
	check(window.encloses(launcher._d_brings.get_global_rect()) and window.grow(-8).encloses(launcher._d_next.get_global_rect()), "%s: the level line fits" % label)
	check(window.encloses(launcher.play.get_global_rect()), "%s: Play stays inside" % label)

func run() -> void:
	if DisplayServer.get_name() == "headless" or FileAccess.file_exists("user://profiles/index.json"):
		print("verify: needs graphics and an isolated HOME")
		quit(1)
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	GameSettings.shared().set_languages("en", "es")
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await wait(60)
	launcher = game.game_launcher
	var progress = Progress.shared()
	var leveled: Array = Board.shared().activities.keys().filter(func(id): return progress.has_levels(id))
	for pair in [["en", "es"], ["es", "en"], ["zh", "es"]]:
		GameSettings.shared().set_languages(pair[0], pair[1])
		await wait()
		launcher.open()
		for id in leveled:
			launcher._show_tab(Board.shared().kind(id))
			launcher._select(id)
			var total: int = progress.count(id)
			check(not UiText.has("games_level.%s_%d" % [id, total + 1]), "%s has no text past its last level" % id)
			for n in range(1, total + 1):
				check(UiText.has("games_level.%s_%d" % [id, n]), "%s level %d has a text" % [id, n])
				progress.unlock(id, n)
				launcher._update()
				await wait(3)
				check(launcher._d_now.text == launcher.brings(id, n) and launcher._d_now.text != "", "%s %d: says what it brings" % [id, n])
				check((launcher._d_next.text == "") == (progress.unlocked(id) == total), "%s %d: the next closed level in grey" % [id, n])
				fits("%s %s %d" % [pair[0], id, n])
		launcher._show_tab("learning")
		launcher._select("warehouse_ramon")
		await shot("top-" + pair[0])
		launcher.close()
	# A new learner of another language starts at level 1: the steppers and the reason line.
	GameSettings.shared().set_languages("en", "zh")
	await wait()
	launcher.open()
	launcher._show_tab("learning")
	launcher._select("warehouse_ramon")
	await wait()
	check(launcher._d_now.text == "Level 1: on the table, top shelf" and launcher._d_next.text == "Level 2: also: next to", "Stack & Pack at the start: %s | %s" % [launcher._d_now.text, launcher._d_next.text])
	await shot("start")
	progress.unlock("warehouse_ramon", 3)
	launcher._step_level("warehouse_ramon", -1)
	await wait()
	check(launcher._d_now.text.begins_with("Level 2") and launcher._d_next.text.begins_with("Level 4"), "an easier level: its own text, and the closed one")
	await shot("easier")
	launcher.testing = "warehouse_ramon"
	await wait()
	check(launcher._d_status.visible and not launcher._d_now.visible, "why it cannot start takes the level line")
	fits("with a reason")
	await shot("reason")
	launcher.testing = ""
	launcher._show_tab("pastime")
	launcher._select("radar_patrol")
	await wait()
	check(not launcher._d_brings.visible and launcher._d_learn.visible, "no level line for a game without levels")
	print("LEVEL BRINGS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
