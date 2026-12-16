extends SceneTree
## Current views of the in-game screens for the game guide (15 Dec 2026; the guide's views dated
## from 25 Nov): the HUD in the town and inside a building (the school's library), a
## conversation (the line, and with EN held), the word card, the journal (contents, a chapter
## spread, a word page, search), Settings, the map, the Passport, the game picker and a results
## card. Writes <view>-<width>x<height>.jpg next to this script. A window under 500 px high is
## treated as a phone: the touch controls and the HUD's touch layout are on.
## The journal's test save and its calls follow journal-sticker-book-20261125/verify.gd, the
## panels ui-scale-20261125/capture.gd. Needs graphics and an isolated HOME (it writes saves):
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --resolution 1280x800 --script res://docs/evidence/ui-views-20261215/capture.gd
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --resolution 844x390 --script res://docs/evidence/ui-views-20261215/capture.gd
const PracticeLog := preload("res://scripts/learning/practice_log.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const Progress := preload("res://scripts/learning/vocabulary_progress.gd")
const Book := preload("res://scripts/ui/vocabulary_book.gd")
const DIR := "res://docs/evidence/ui-views-20261215/"

var game
var hud
var suffix := ""

func _initialize() -> void:
	run.call_deferred()

func shot(name: String, frames := 40) -> void:
	for i in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path(DIR + name + suffix + ".jpg"), 0.9)
	print("captured ", name + suffix)

func write(path: String, data: Variant) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()

func session_of(script_name: String) -> Node:
	for child in game.get_children():
		var script: Script = child.get_script()
		if script != null and script.resource_path.ends_with(script_name):
			return child
	return null

func run() -> void:
	if DisplayServer.get_name() == "headless":
		print("capture: needs graphics")
		quit(1)
		return
	if FileAccess.file_exists("user://profiles/index.json") or FileAccess.file_exists(Progress.LANGUAGE_FILE):
		print("capture: refusing to run, saves exist (use an isolated HOME)")
		quit(1)
		return
	# Some supermarket words found, as in the journal's own check, so the album shows both kinds.
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Book.PLACE_INDEX))
	var places: Dictionary = index.get("words", {})
	var market: Array = places.keys().filter(func(k): return places[k].has("supermarket") and places[k].size() < Book.AROUND_TOWN_PLACES)
	var lexicon = preload("res://scripts/language/lexicon.gd").shared()
	market.sort()
	market.sort_custom(func(a, b):
		var ta: int = lexicon.tier(a, "es")
		var tb: int = lexicon.tier(b, "es")
		return ta < tb if ta != tb else a < b)
	var found_market: Array = [market[0], market[2], market[3], market[5], market[6]]
	write(Progress.LANGUAGE_FILE, {"es": found_market + ["apple", "dog"]})
	write(Progress.BOOKMARKS_FILE, ["apple", found_market[0]])
	write(PracticeLog.PATH, {"es": {"apple": {"shop_supermarket": {"positive": 3, "negative": 1, "translated": 1}}}})
	var settings = GameSettings.shared()
	settings.set_languages("en", "es")
	suffix = "-%dx%d" % [root.size.x, root.size.y]
	var phone := root.size.y < 500

	game = load("res://scenes/main.tscn").instantiate()
	if game == null or game.get_script() == null:
		print("capture: Main did not load")
		quit(1)
		return
	root.add_child(game)
	for i in 90:
		await process_frame
	hud = game.hud
	if phone:
		for node in hud.ui_root.get_children():
			if node.has_method("highlight_stick"):
				node.touch_mode = true
		hud.set_touch_mode(true)

	# --- The HUD in the town, and the word card -------------------------------------------------
	await shot("hud-town", 60)
	hud.show_card("apple", "la manzana", "Food & Drink", "apple")
	await shot("word-card")
	hud.hide_card()

	# --- Inside a building: the library in the school, and a conversation with Rosa -------------
	var library := session_of("library_session.gd")
	var panel = game.shop_panel
	if library != null and library.host != null and is_instance_valid(library.host.npc):
		var npc: Node3D = library.host.npc
		var forward := -npc.global_basis.z
		forward.y = 0.0
		forward = forward.normalized()
		game.player.global_position = npc.global_position + forward * 2.4
		# Facing Rosa, with the follow camera behind the player (as minigame_zone.gd place_player()).
		var yaw := atan2(forward.x, forward.z)
		game.player.velocity = Vector3.ZERO
		game.player.rotation.y = yaw
		game.player.camera_yaw = yaw
		game.player.reset_camera()
		await shot("hud-indoors", 90)
		library.host.offered = true
		library.host._on_talk(npc)
		await shot("conversation", 60)
		print("line: ", panel.current_line())
		# EN held: the HUD ends a peek that neither L nor its button holds, so the button is
		# kept down (as a toggle, for the picture only).
		hud.peek_button.toggle_mode = true
		hud.peek_button.button_pressed = true
		settings.set_peek(true)
		await shot("conversation-en", 30)
		hud.peek_button.button_pressed = false
		hud.peek_button.toggle_mode = false
		settings.set_peek(false)
		library.host.close_dialogue()
		await shot("after-talk", 30)
	else:
		print("capture: no library session; conversation views skipped")

	# --- The journal -----------------------------------------------------------------------------
	var book = hud.journal_book
	game.toggle_study_journal()
	await shot("journal-contents")
	book.open_chapter("supermarket")
	for i in 3:
		await process_frame
	var first: Button = null
	for sticker in book.stickers:
		if sticker.visible and sticker.get_meta("key", "") == found_market[0]:
			first = sticker
	if first != null:
		book._on_sticker(first)
	await shot("journal-chapter")
	book.open_chapter(Book.AROUND)
	book.open_detail("apple")
	await shot("journal-word-page")
	book.go_back()
	book.go_back()
	book.search.text = "manzana"
	book.set_query("manzana")
	await shot("journal-search")
	book.search.text = ""
	book.set_query("")
	game.toggle_study_journal()
	for i in 10:
		await process_frame

	# --- Settings, map, Passport, picker, results --------------------------------------------------
	game.open_settings()
	await shot("settings")
	game.settings_panel.close()
	for i in 5:
		await process_frame
	if game.town_map != null:
		hud.toggle_map()
		await shot("map")
		hud.toggle_map()
	if game.passport != null:
		game.passport.open()
		await shot("passport")
		game.passport.close()
	if game.game_launcher != null:
		game.game_launcher.open()
		await shot("game-picker")
		game.game_launcher.close()
	game.results_screen.show_results({
		"title": "Well done!",
		"line": "You helped Rosa find her books.",
		"words": {"new": ["apple", "bread", "milk"], "practiced": ["cat", "dog"], "struggled": ["bread"], "all": ["apple", "bread", "milk", "cat", "dog"], "highlights": ["apple", "bread", "milk", "cat", "dog"]},
		"rewards": [{"kind": "quest", "text": "Quest updated!"}, {"kind": "xp", "amount": 30}],
		"replay": true,
	})
	await shot("results")
	print("UI VIEWS: done")
	quit(0)
