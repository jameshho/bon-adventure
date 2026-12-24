extends SceneTree
## 24 December 2026: the phone's one menu button (phone_menu.gd), the guide arrow's way in words
## (guide_arrow.gd) and the pictures of places (map_picture.gd) and games (assets/ui/games).
## A window under 500 px high is a phone (touch), a larger one a laptop (keyboard). Saves the views
## as <name>.jpg in $OUT_DIR if that is set. Needs graphics and an isolated HOME:
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --always-on-top --audio-driver Dummy \
##     --resolution 844x390 --script res://docs/evidence/phone-menu-20261224/verify.gd
const GameSettings := preload("res://scripts/core/game_settings.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")
const GuideArrow := preload("res://scripts/ui/guide_arrow.gd")
const Book := preload("res://scripts/ui/vocabulary_book.gd")
const Board := preload("res://scripts/learning/activity_board.gd")
var game
var hud
var checks := 0
var failures := 0
var out := OS.get_environment("OUT_DIR")

## The Mac's own pointer moving over the window during a tap would cancel it (nothing here moves
## the mouse), so its motion is dropped.
class Still extends Node:
	var dropped := 0
	func _input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			dropped += 1
			get_viewport().set_input_as_handled()

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", label)

func wait(frames := 6) -> void:
	for i in frames:
		await process_frame

func shot(name: String) -> void:
	await wait(20)
	if out == "":
		return
	RenderingServer.force_draw(false)
	DirAccess.make_dir_recursive_absolute(out)
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	print("captured ", name)

## A finger's tap (with the mouse click Godot makes of it) or a mouse click.
func tap(at: Vector2, finger: bool) -> void:
	for down in [true, false]:
		if finger:
			var touch := InputEventScreenTouch.new()
			touch.index = 0
			touch.position = at
			touch.pressed = down
			Input.parse_input_event(touch)
		else:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.position = at
			click.global_position = at
			click.pressed = down
			Input.parse_input_event(click)
		await wait(3)

func press_key(key: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		Input.parse_input_event(event)
		await wait(2)

func apart(a: Control, b: Control) -> bool:
	return not a.get_global_rect().intersects(b.get_global_rect())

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
	hud = game.hud
	var still := Still.new()
	root.add_child(still)
	game.day_night.set_time(10 * 60 + 30)
	game.day_night.pause()
	game.player.set_physics_process(false)
	var phone := root.size.y < 500
	var folded: Array = [hud.settings_button, hud.bookmark_button, hud.map_button, game.game_launcher.corner_button, game.passport.corner_button]
	if phone:
		await tap(Vector2(root.size) * Vector2(0.5, 0.35), true)
		await wait()
		if hud.is_card_visible():
			hud.hide_card()
		await phone_menu(folded)
	else:
		check(not hud.menu_button.visible and folded.all(func(b) -> bool: return b.visible), "laptop: the five buttons stay, no menu button")
		await shot("hud")
	await way()
	await places()
	await games()
	if phone:
		await tutorial_pulse()
	print("the Mac's pointer moved %d times" % still.dropped)
	print("PHONE MENU: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func phone_menu(folded: Array) -> void:
	check(hud.touch_mode and hud.menu_folded(), "a finger folds the buttons")
	check(hud.menu_button.visible and folded.all(func(b) -> bool: return not b.visible), "phone: one menu button, the five are gone")
	check(hud.peek_button.visible and apart(hud.menu_button, hud.peek_button), "EN stays beside it")
	check(minf(hud.menu_button.size.x, hud.menu_button.size.y) >= 44.0, "the menu button is finger-sized")
	await shot("hud")
	hud.show_card("apple", "la manzana", "Food & Drink", "apple")
	await wait()
	for button in [hud.menu_button, hud.peek_button]:
		check(apart(hud.bookmark_star, button), "the word card's star is clear of " + button.name)
	await tap(hud.bookmark_star.get_global_rect().get_center(), true)
	check(hud.is_word_bookmarked("apple"), "a tap on the star saves the word")
	await shot("word-card")
	hud.hide_card()
	await wait()
	var menu = hud.phone_menu
	var opened := {
		"passport": func() -> bool: return game.passport.visible,
		"map": func() -> bool: return hud.is_map_open(),
		"picker": func() -> bool: return game.game_launcher.visible,
		"journal": func() -> bool: return hud.is_journal_open(),
		"settings": func() -> bool: return game.settings_panel.visible,
	}
	for id in opened:
		await tap(hud.menu_button.get_global_rect().get_center(), true)
		check(menu.visible and menu.tiles.size() == 5, "the menu opens with five pictures (%s)" % id)
		var view := Rect2(Vector2.ZERO, Vector2(root.size))
		check(menu.tiles.values().all(func(t) -> bool: return view.encloses(t.get_global_rect()) and t.size.x >= 88.0), "every picture is big and on the screen")
		var controls: Node = hud.ui_root.get_children().filter(func(n) -> bool: return n.has_method("highlight_stick"))[0]
		check(not controls.visible, "the joystick hides under the menu")
		if id == "passport":
			await shot("menu")
		if not menu.tiles.has(id):
			continue
		await tap(menu.tiles[id].get_global_rect().get_center(), true)
		await wait()
		check(opened[id].call() and not menu.visible, "its picture opens %s (%s, %s)" % [id, opened[id].call(), menu.visible])
		game.close_menus()
		await wait()
		check(not opened[id].call() and hud.menu_button.visible, id + " closes to the menu button")
	await tap(hud.menu_button.get_global_rect().get_center(), true)
	await tap(Vector2(20, root.size.y - 20), true)
	check(not menu.visible and menu.tiles.is_empty(), "a tap beside the pictures closes the menu")
	await tap(hud.menu_button.get_global_rect().get_center(), true)
	await press_key(KEY_ESCAPE)
	check(not menu.visible and not game.settings_panel.visible, "Esc closes the menu only")
	await wait()
	check(not hud.menu_button.visible and folded.all(func(b) -> bool: return b.visible), "a key press brings the five buttons back")
	await tap(Vector2(root.size) * Vector2(0.5, 0.35), true)
	hud.hide_card()
	await wait()
	hud.in_minigame = true
	hud.hide_for_game(true, "check")
	hud._process(0.0)
	check(not hud.menu_button.visible and hud.settings_button.visible, "in a minigame only the gear stays")
	hud.in_minigame = false
	hud.hide_for_game(false, "check")
	await wait()

## The tutorial: only the gear until the journal step, then the menu button pulses, and the
## journal's picture in it.
func tutorial_pulse() -> void:
	hud.tutorial_hidden = {"picker": true, "passport": true, "map": true, "run": true, "peek": false, "journal": true}
	await wait()
	check(hud.settings_button.visible and not hud.menu_button.visible, "tutorial: the gear until there is more to show")
	hud.tutorial_hidden["journal"] = false
	hud.tutorial_pulse["journal"] = true
	var grown := 0.0
	for i in 40:
		await process_frame
		grown = maxf(grown, hud.menu_button.scale.x)
	check(hud.menu_button.visible and grown > 1.05, "tutorial: the menu button pulses for the journal")
	await shot("tutorial-pulse")
	await tap(hud.menu_button.get_global_rect().get_center(), true)
	check(hud.phone_menu.tiles.keys() == ["journal", "settings"], "tutorial: the menu holds the journal and Settings")
	grown = 0.0
	for i in 40:
		await process_frame
		grown = maxf(grown, hud.phone_menu.tiles["journal"].scale.x)
	check(grown > 1.05 and hud.menu_button.scale == Vector2.ONE, "tutorial: the journal's picture pulses in the menu")
	await shot("tutorial-menu")
	await tap(hud.phone_menu.tiles["journal"].get_global_rect().get_center(), true)
	check(hud.is_journal_open(), "tutorial: it opens the journal")
	game.toggle_study_journal()
	hud.tutorial_pulse = {}
	hud.tutorial_hidden = {}
	await wait()

func way() -> void:
	var words := ["todo recto", "a la derecha", "detrás de ti", "a la izquierda"]
	for spec in [[0.0, -1, 0], [90.0, -1, 1], [-90.0, -1, 3], [180.0, -1, 2], [-179.0, 2, 2], [45.0, 0, 0], [52.0, 0, 1], [36.0, 1, 1], [30.0, 1, 0], [140.0, 1, 1], [146.0, 1, 2], [130.0, 2, 2], [124.0, 2, 1]]:
		check(GuideArrow.way_of(deg_to_rad(spec[0]), spec[1]) == spec[2], "%s degrees from %s is %s" % spec)
	var guide = game.guide
	var place: Dictionary = {}
	for p in game.guide.data().places:
		if p.name == "library":
			place = p
	guide.go_to_place(place)
	await wait()
	var camera := root.get_camera_3d()
	var width := 0.0
	for i in 4:
		# Straight at the target, then turned so that it lies a quarter turn further to the right.
		var to: Vector3 = guide.target_point - game.player.global_position
		var ahead := -camera.global_basis.z
		var turn := Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z)) - i * PI * 0.5
		game.player.camera_yaw -= turn
		game.player.rotation.y -= turn
		game.player.reset_camera()
		await wait(30)
		check(guide.way_label.text == words[i], "%d degrees: \"%s\" (got \"%s\", angle %.0f)" % [i * 90, words[i], guide.way_label.text, rad_to_deg(guide._angle)])
		width = guide.card.size.x if i == 0 else width
		check(absf(guide.card.size.x - width) < 1.5, "the card keeps its width")
		if i == 1:
			check(guide.way_label.get_theme_font_size("font_size") >= 15 and not guide.card.get_global_rect().intersects(hud.peek_button.get_global_rect()), "readable, clear of the buttons")
			await shot("guide")
			hud.peek_button.toggle_mode = true
			hud.peek_button.button_pressed = true
			GameSettings.shared().set_peek(true)
			await wait()
			check(guide.way_label.text == "a la derecha · to the right", "EN held: the English too (%s)" % guide.way_label.text)
			await shot("guide-en")
			hud.peek_button.button_pressed = false
			hud.peek_button.toggle_mode = false
			GameSettings.shared().set_peek(false)
			await wait()
			check(guide.way_label.text == words[i] and absf(guide.card.size.x - width) < 1.5, "EN let go: Spanish again")
	guide.stop()

func places() -> void:
	game.toggle_study_journal()
	await wait()
	var book = hud.journal_book
	var bad: Array = []
	var whole := Rect2(-0.02, -0.02, 1.04, 1.04)
	var seen: Array = []
	for id in book.chapter_order:
		if id == Book.POCKET:
			continue
		var part: Rect2 = Book.place_part(id)
		if not part.has_area() or (id != Book.AROUND and not whole.encloses(part)) or seen.has(part):
			bad.append(id)
		seen.append(part)
	check(bad.is_empty() and seen.size() >= 27, "every place has its own piece of the map (%s)" % [bad])
	for page in book.page_count():
		book.turn_page(1 if page > 0 else 0)
		await wait()
		for card in book.cards:
			if not card.visible:
				continue
			var picture: Control = card.get_node("Badge")
			var title: Label = card.get_node("Name")
			var count: Label = card.get_node("Count")
			check(card.name == "Card pocket" or picture.map != null, "%s shows its picture" % card.name)
			check(picture.get_rect().end.y <= title.position.y + 1.0 and Rect2(Vector2.ZERO, card.size).encloses(picture.get_rect()), "%s: the picture stays off the name" % card.name)
			check(not picture.get_rect().grow(-0.5).intersects(count.get_rect()), "%s: and off the count" % card.name)
		await shot("journal-%d" % (page + 1))
	game.toggle_study_journal()
	await wait()
	check(book._map == null, "the map picture is let go when the journal closes")

func games() -> void:
	var launcher = game.game_launcher
	launcher.open()
	await wait()
	for id in Board.shared().activities:
		check(launcher._has_face(id), "%s has a picture" % id)
		check(launcher.ICONS.has(id), "%s has a line icon for the map" % id)
	for kind in launcher.KINDS:
		launcher._show_tab(kind)
		await wait()
		check(Rect2(Vector2.ZERO, Vector2(root.size)).encloses(launcher.window.get_global_rect()), "the picker fits the window (%s)" % kind)
		await shot("games-" + kind)
	launcher.close()
