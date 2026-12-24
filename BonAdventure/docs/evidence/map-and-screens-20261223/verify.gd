extends SceneTree
## The drawn town map and the reworked 2D screens (24 Dec 2026), at the window size given and in
## English, Spanish and Chinese. Map: every place has a name inside the picture, names never
## cover each other or another place's picture centre, a tap on each entrance, name and picture
## picks that place, the "you are here" dot sits where the player stands, mission stars match,
## Go there targets the picked place, and the picture is let go when it closes. Screens: Settings
## (with all its buttons), the Passport's pages and the picker fit the window, their buttons are at
## least 44 px high and no text is under 11 px. Writes map-<language>.jpg to $OUT_DIR if set.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 godot --path . --audio-driver Dummy --resolution 844x390 --script res://docs/evidence/map-and-screens-20261223/verify.gd
const GameSettings := preload("res://scripts/core/game_settings.gd")
const Missions := preload("res://scripts/learning/missions.gd")
var game
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	failures += int(not ok)
	print("PASS: " if ok else "FAIL: ", label)

func wait(frames := 6) -> void:
	for i in frames:
		await process_frame

## The window `card` fits the screen, its buttons are finger-sized and its text readable.
func check_card(card: Control, label: String) -> void:
	await wait()
	var view := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	var rect := card.get_global_rect()
	var bad: Array[String] = []
	if not view.grow(1).encloses(rect):
		bad.append("outside %s" % rect)
	for node: Control in card.find_children("*", "Control", true, false):
		if not node.is_visible_in_tree():
			continue
		if node is BaseButton and minf(node.size.y, node.size.x) < 43.5:
			bad.append("small %s %s" % [node.name, node.size])
		if (node is Label or node is Button) and node.text != "" and node.get_theme_font_size("font_size") < 11:
			bad.append("tiny \"%s\" %d" % [node.text, node.get_theme_font_size("font_size")])
		if (node is Label or node is Button) and not rect.grow(1).encloses(node.get_global_rect()):
			bad.append("sticks out %s" % node.name)
	check(bad.is_empty(), "%s: fits, finger-sized, readable %s" % [label, bad.slice(0, 4)])

func check_map(language: String) -> void:
	var map = game.town_map
	game.hud.toggle_map()
	await wait()
	var n: int = map.places.size()
	check(n >= 20 and map._pills.size() == n, "%s map: %d places, %d names" % [language, n, map._pills.size()])
	var outside := 0
	var crossing: Array = []
	for i in n:
		outside += int(not map._shown.grow(1).encloses(map._pills[i].rect))
		for j in range(i + 1, n):
			if map._pills[i].rect.grow(-1).intersects(map._pills[j].rect.grow(-1)):
				crossing.append(map.places[i].name + "/" + map.places[j].name)
	check(outside == 0 and crossing.is_empty(), "%s map: names inside and apart (%d outside, %s)" % [language, outside, crossing])
	var wrong: Array = []
	for i in n:
		var spots := {"entrance": map._pills[i].at, "name": map._pills[i].rect.get_center()}
		var picture: Rect2 = map.picture_rect(map.places[i].name)
		if picture.has_area():
			spots["picture"] = picture.get_center()
		for spot in spots:
			map.picked = -1
			map.pick_nearest(spots[spot])
			# An entrance under another place's name belongs to that name.
			var under_name: bool = spot == "entrance" and map._pills.any(func(p): return p.rect.grow(6).has_point(spots.entrance))
			if map.picked != i and not under_name:
				wrong.append("%s %s -> %s" % [map.places[i].name, spot, map.places[map.picked].name if map.picked >= 0 else "none"])
	check(wrong.is_empty(), "%s map: a tap on entrance, name and picture picks the place %s" % [language, wrong])
	await check_card(map.card, language + " map card")
	map.picked = -1
	map._refresh_side()
	await wait()
	map.pick(0)
	await check_card(map.card, language + " map card after a first pick")
	check(map.card.size.y <= map._shown.size.y + 40.0 * map._factor, "%s map: no empty strip under the picture" % language)
	if OS.get_environment("OUT_DIR") != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(OS.get_environment("OUT_DIR").path_join("map-%s.jpg" % language), 0.92)
	game.hud.toggle_map()
	await wait()
	check(map.picture == null, language + " map: picture let go when closed")

func run() -> void:
	if DisplayServer.get_name() == "headless" or FileAccess.file_exists("user://profiles/index.json"):
		print("verify: needs graphics and an isolated HOME")
		quit(1)
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await wait(50)
	game.player.set_physics_process(false)
	game.interaction.set_physics_process(false)
	game.hud.set_touch_mode(root.size.y < 500)
	var map = game.town_map
	# The dot: at each place's entrance the player's dot is on that entrance.
	game.hud.toggle_map()
	await wait()
	var worst := 0.0
	for i in map.places.size():
		var at = map.places[i].at
		var here: Vector2 = map.to_view(at[0], at[1])
		game.player.global_position = game.apartment.to_global(Vector3(at[0], 0.5, at[1]))
		map._update_dot()
		worst = maxf(worst, map._dot.distance_to(here))
	check(worst < 1.5, "the dot is on the player's place at every entrance (worst %.2f px)" % worst)
	var starred: Array = Missions.shared().slots.map(func(slot): return str(slot.game))
	var known: Array = starred.filter(func(id): return map.game_spots.has(id))
	check(known.size() == starred.size(), "every mission's star has its spot on the map %s" % [starred])
	for i in map.places.size():
		if map.places[i].name == "library":
			map.pick(i)
	map.go_button.pressed.emit()
	await wait()
	check(game.guide.active() and not game.hud.is_map_open(), "Go there starts the guide arrow")
	game.guide.stop() if game.guide.has_method("stop") else null
	for pair in [["en", "es"], ["es", "en"], ["zh", "es"]]:
		GameSettings.shared().set_languages(pair[0], pair[1])
		await wait(20)
		await check_map(pair[0])
		game.open_settings()
		await wait()
		var settings = game.settings_panel
		for button in [settings._switch_button, settings._replay_button, settings._save_button, settings._controls_button]:
			button.visible = true
		settings._switch_button.text = game.hud.UiText.t("settings.switch_profile")
		settings._replay_button.text = game.hud.UiText.t("tutorial.replay")
		settings._layout()
		await check_card(settings._card, pair[0] + " Settings, all buttons")
		settings.close()
		for page in ["missions", "stamps", "explore"]:
			game.passport.open(page)
			await check_card(game.passport.window, "%s Passport %s" % [pair[0], page])
		game.passport.close()
		game.game_launcher.open()
		await check_card(game.game_launcher.window, pair[0] + " picker")
		game.game_launcher.close()
		await wait()
	print("MAP AND SCREENS %s: %d failures" % [root.size, failures])
	quit(1 if failures > 0 else 0)
