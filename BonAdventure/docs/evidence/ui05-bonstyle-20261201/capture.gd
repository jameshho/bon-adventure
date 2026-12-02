extends SceneTree
## UI-05 before/after renders (1 Dec 2026; improvement plan UI-05, docs/guides/UI_STYLE.md#parts):
## every HUD state drawn by the files whose StyleBoxes moved onto BonStyle helpers — the HUD with
## key hints (keyboard) and with name tags and touch controls (touch), the word card, the F1 guide
## (keyboard key caps and touch chips), the journal (contents and a word page with its scroll
## bar), the clock panel, the family, flight and outfit panels, the electrical box and the
## elevator floor picker. PNGs go to docs/evidence/ui05-bonstyle-20261201/<UI_SHOTS>/.
## UI_FLAT=1 hides the 3D world so two runs compare pixel for pixel (ui-scale-20261125/compare.gd
## with a path relative to this folder). Needs graphics and an isolated HOME (Main saves):
##   HOME=<scratch>/home VT_FOCUS=home,hospital,airport VT_SPAWN=none UI_SHOTS=before-1280x800 \
##     UI_FLAT=1 godot --path . --resolution 1280x800 --fixed-fps 60 --audio-driver Dummy \
##     --script res://docs/evidence/ui05-bonstyle-20261201/capture.gd
## The phone size is --resolution 844x390.
const ProfileManager := preload("res://scripts/core/profile_manager.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const CjkFont := preload("res://scripts/ui/cjk_font.gd")
const BASE := "res://docs/evidence/ui05-bonstyle-20261201/"

var out := ""

func _initialize() -> void:
	run.call_deferred()

func shot(name: String) -> void:
	for i in 40:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(out + name + ".png"))
	print("captured ", name)

func run() -> void:
	if DisplayServer.get_name() == "headless":
		print("capture: needs graphics")
		quit(1)
		return
	if FileAccess.file_exists("user://profiles/index.json"):
		print("capture: refusing to run, profiles exist (use an isolated HOME)")
		quit(1)
		return
	out = BASE + OS.get_environment("UI_SHOTS").strip_edges().trim_suffix("/") + "/"
	if out == BASE + "/":
		out = BASE + "shots/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.disable_3d = OS.get_environment("UI_FLAT") == "1"
	CjkFont.install()
	seed(5)
	var manager = ProfileManager.shared()
	manager.select(manager.create("Leo", "Leo", "leo"))
	GameSettings.shared().set_languages("en", "es")

	var game = load("res://scenes/main.tscn").instantiate()
	if game == null or game.get_script() == null:
		print("capture: Main did not load (a script error?)")
		quit(1)
		return
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.player.set_physics_process(false)
	game.interaction.set_physics_process(false)
	for i in 30:
		await process_frame
	var hud = game.hud
	# The same time of day (the clock pill and panel) in every run.
	game.day_night.set_time(10 * 60 + 30)
	game.day_night.paused = true

	# --- HUD: keyboard (key hints) and touch (name tags, joystick, jump, Run) ---------------------
	hud.set_touch_mode(false)
	hud.set_keyboard_hints(true)
	await shot("01-hud-keyboard")
	hud.set_touch_mode(true)
	hud.set_keyboard_hints(false)
	await shot("02-hud-touch")
	hud.show_card("apple", "la manzana", "Food & Drink", "apple")
	await shot("03-hud-card")
	hud.hide_card()
	hud.set_touch_mode(false)
	hud.set_keyboard_hints(true)

	# --- F1 guide: keyboard key caps, then the touch view's chips --------------------------------
	hud.toggle_help()
	hud.set_help_view(false)
	await shot("04-help-keyboard")
	hud.set_help_view(true)
	await shot("05-help-touch")
	hud.toggle_help()

	# --- Journal: contents, then a word page (its scroll bar) ------------------------------------
	hud.toggle_journal(game.studied_words, game.vocabulary, game.vocabulary_categories, game.area_vocabulary.groups, game.area_vocabulary.area_names)
	await shot("06-journal")
	hud.journal_book.open_detail("apple")
	await shot("07-journal-word")
	hud.toggle_journal({}, {})

	# --- Clock panel -------------------------------------------------------------------------------
	game.day_clock.open()
	await shot("08-clock")
	game.day_clock.close()

	# --- Family and flight games (seeded) ----------------------------------------------------------
	var family = game.get_node_or_null("FamilySession")
	if family == null:
		for child in game.get_children():
			if child.get_script() != null and str(child.get_script().resource_path).ends_with("family_session.gd"):
				family = child
	if family != null:
		family._rng.seed = 7
		family.open_game()
		await shot("09-family")
		family.close_game()
		game.shop_panel.hide_dialogue()
	else:
		print("capture: no family session (VT_FOCUS needs hospital)")
	if game.flight_session != null:
		game.flight_session._rng.seed = 7
		game.flight_session.set_process(false)
		game.flight_session.open_game()
		game.sync_minigame_hud()
		await shot("10-flight")
		game.flight_panel.hide_panel()
		game.shop_panel.hide_dialogue()
	else:
		print("capture: no flight session (VT_FOCUS needs airport)")
	game.sync_minigame_hud()

	# --- Outfit picker -------------------------------------------------------------------------
	var picker = preload("res://scripts/ui/outfit_picker.gd").new()
	var layer := CanvasLayer.new()
	root.add_child(layer)
	layer.add_child(picker)
	var ids: Array = preload("res://scripts/characters/plush_costume.gd").outfit_ids()
	picker.open(ids, str(ids[0]))
	await shot("11-outfit")
	picker.hide_picker()

	# --- Electrical box (the bar, the ✕ and the "Repaired!" pill) ----------------------------------
	var box = game.electrical_box_panel
	if box != null:
		box.begin([{"color": Color("e0614f"), "symbol": "circle"}, {"color": Color("2f87cf"), "symbol": "square"}, {"color": Color("45a83c"), "symbol": "triangle"}])
		box.show_puzzle()
		await shot("12-electrical")
		box._solved = true
		box._solved_t = 1.0
		await shot("13-electrical-solved")
		box.hide_puzzle()
		box.visible = false

	# --- Elevator floor picker (its bar and ✕, no lift) -------------------------------------------
	var lift_picker = game.elevator_floor_picker
	if lift_picker != null:
		lift_picker.state = "open"
		lift_picker._alpha = 1.0
		lift_picker._fade_to = 1.0
		lift_picker.modulate.a = 1.0
		lift_picker._close_button.disabled = false
		lift_picker.visible = true
		lift_picker._fit_window()
		await shot("14-elevator")
	print("UI05 CAPTURE: done (%s)" % out)
	quit(0)
