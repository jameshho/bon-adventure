extends SceneTree
## Every 2D screen at one window size (23 Dec 2026): start screens, HUD, word card, journal,
## Settings, map, Passport, picker, results, stars and the minigame panels, as <name>.jpg in
## $OUT_DIR. ONLY=a,b limits the shots. Needs graphics and an isolated HOME:
##   HOME=<scratch>/home OUT_DIR=<folder> VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy \
##     --resolution 844x390 --script res://docs/evidence/map-and-screens-20261223/capture.gd
const AppScreens := preload("res://scripts/ui/app_screens.gd")
const LoadingScreen := preload("res://scripts/ui/loading_screen.gd")
const ProfileManager := preload("res://scripts/core/profile_manager.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const CjkFont := preload("res://scripts/ui/cjk_font.gd")

var out := ""
var only: PackedStringArray = []

func _initialize() -> void:
	run.call_deferred()

func shot(name: String, frames := 40) -> void:
	if not only.is_empty() and not only.has(name):
		return
	for i in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	print("captured ", name)

func line(foreign: String, native: String) -> Dictionary:
	return {"foreign": foreign, "native": native}

func run() -> void:
	out = OS.get_environment("OUT_DIR")
	if DisplayServer.get_name() == "headless" or out == "" or FileAccess.file_exists("user://profiles/index.json"):
		print("capture: needs graphics, OUT_DIR and an isolated HOME")
		quit(1)
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	DirAccess.make_dir_recursive_absolute(out)
	only = OS.get_environment("ONLY").split(",", false)
	CjkFont.install()
	seed(5)
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var screens = AppScreens.new()
	layer.add_child(screens)
	screens.show_splash()
	await shot("a1-title")
	screens.show_new_profile()
	await shot("a2-character")
	screens._show("languages")
	await shot("a3-languages")
	var manager = ProfileManager.shared()
	manager.select(manager.create("Leo", "Leo", "leo"))
	GameSettings.shared().set_languages("en", "es")
	screens.show_profiles()
	await shot("a4-players")
	layer.queue_free()
	var loading = LoadingScreen.new()
	root.add_child(loading)
	loading.set_text("Getting everything ready…")
	loading.set_progress(0.5)
	await shot("a5-loading")
	loading.queue_free()

	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 60:
		await process_frame
	game.set_process(false)
	game.player.set_physics_process(false)
	game.interaction.set_physics_process(false)
	game.day_night.set_time(10 * 60 + 30)
	game.day_night.pause()
	var hud = game.hud
	var phone := root.size.y < 500
	hud.set_touch_mode(phone)
	hud.set_keyboard_hints(not phone)
	await shot("b1-hud")
	hud.show_card("apple", "la manzana", "Food & Drink", "apple")
	await shot("b2-word")
	hud.hide_card()
	hud.toggle_help()
	await shot("b3-help")
	hud.toggle_help()
	game.toggle_study_journal()
	await shot("c1-journal")
	hud.journal_book.open_chapter("supermarket")
	await shot("c2-journal-place")
	hud.journal_book.open_detail("apple")
	await shot("c3-journal-word")
	hud.journal_book.go_back()
	hud.journal_book.go_back()
	game.toggle_study_journal()
	for i in 10:
		await process_frame
	game.open_settings()
	await shot("d1-settings")
	game.settings_panel.close()
	for i in 5:
		await process_frame
	hud.toggle_map()
	await shot("e1-map")
	for i in game.town_map.places.size():
		if game.town_map.places[i].name == "school":
			game.town_map.pick(i)
	await shot("e2-map-picked")
	hud.toggle_map()
	game.passport.open()
	await shot("f1-passport")
	game.passport.show_page("stamps")
	await shot("f2-passport-stamps")
	game.passport.show_page("explore")
	await shot("f3-passport-log")
	game.passport.show_page("missions")
	game.passport.close()
	game.game_launcher.open()
	await shot("g1-picker")
	game.game_launcher.close()
	game.results_screen.show_results({"title": "Well done!", "line": "You helped Rosa find her books.",
		"words": {"new": ["apple", "bread", "milk"], "practiced": ["cat", "dog"], "struggled": ["bread"], "all": ["apple", "bread", "milk", "cat", "dog"], "highlights": ["apple", "bread", "milk", "cat", "dog"]},
		"rewards": [{"kind": "quest", "text": "Quest updated!"}, {"kind": "xp", "amount": 30}], "replay": true})
	await shot("h1-results", 70)
	game.results_screen.visible = false
	hud.quest_toast.visible = false
	game.star_card.show_result("shop_supermarket", {"stars": 2, "level": 2, "count": 3})
	await shot("h2-stars", 70)
	game.star_card.visible = false
	game.day_clock.open()
	var strip = preload("res://scripts/ui/instruction_strip.gd").new()
	root.add_child(strip)
	strip.show_text("Find BonBon's two friends", "1/2")
	await shot("i1-clock")
	game.day_clock.close()
	strip.clear()
	game.shop_panel.show_cart({"list_title": line("Lista", "List"), "cart_title": line("Carrito", "Cart"), "done": line("Pagar", "Pay"),
		"needed": [{"key": "apple", "foreign": "1 manzana", "native": "1 apple", "done": true}, {"key": "banana", "foreign": "2 plátanos", "native": "2 bananas", "done": false}],
		"cart": [{"key": "apple", "foreign": "la manzana", "native": "the apple"}]})
	await shot("j1-cart")
	game.shop_panel.hide_cart()
	game.money_panel.open({"request": line("Son 3,25 dólares, por favor.", "That's $3.25, please."), "tray_title": line("Tu mano", "Your hand"),
		"bills": line("Billetes", "Bills"), "coins": line("Monedas", "Coins"), "total": line("Total", "Total"), "submit": line("Pagar", "Hand over"),
		"clear": line("Borrar", "Clear"), "close": line("Salir", "Leave"), "translate": line("Traducir", "Translate")})
	game.money_panel.add_piece("bill_1")
	game.money_panel.add_piece("coin_25")
	await shot("j2-money")
	game.money_panel.hide_panel()
	for child in game.get_children():
		if child.get_script() != null and str(child.get_script().resource_path).ends_with("family_session.gd"):
			child._rng.seed = 7
			child.open_game()
			await shot("j3-family")
			child.close_game()
			game.shop_panel.hide_dialogue()
	if game.flight_session != null:
		game.flight_session._rng.seed = 7
		game.flight_session.set_process(false)
		game.flight_session.open_game()
		game.sync_minigame_hud()
		await shot("j4-flight")
		game.flight_panel.hide_panel()
		game.shop_panel.hide_dialogue()
	game.sync_minigame_hud()
	layer = CanvasLayer.new()
	root.add_child(layer)
	var warehouse = preload("res://scripts/ui/warehouse_task_card.gd").new()
	layer.add_child(warehouse)
	warehouse.open(line("Tarea 2 de 5", "Task 2 of 5"), line("Lleva la caja azul a la estantería.", "Take the blue box to the shelf."), line("Traducir", "Translate"), 1, 5)
	var detective = preload("res://scripts/ui/detective_card.gd").new()
	layer.add_child(detective)
	detective.open(line("Pista 1 de 3", "Clue 1 of 3"), line("El ladrón lleva un sombrero rojo.", "The thief wears a red hat."), line("Traducir", "Translate"), 0, 3,
		[{"id": "lens", "label": line("Lupa", "Magnifier"), "icon": "search"}, {"id": "ask", "label": line("Preguntar", "Ask"), "icon": "question"}], line("¡Es él!", "It's him!"))
	await shot("k1-cards")
	warehouse.queue_free()
	detective.queue_free()
	var mystery = preload("res://scripts/ui/mystery_card.gd").new()
	layer.add_child(mystery)
	mystery.open(line("Puerta 2 de 4", "Door 2 of 4"), line("Busca la puerta de la cocina.", "Find the kitchen door."), line("Traducir", "Translate"), 1, 4)
	var grammar = preload("res://scripts/ui/grammar_card.gd").new()
	layer.add_child(grammar)
	grammar.open(line("Pregunta 3 de 6", "Question 3 of 6"), line("Confirmar", "Confirm"), line("Traducir", "Translate"), 2, 6)
	await shot("k2-cards")
	mystery.queue_free()
	grammar.queue_free()
	var picker = preload("res://scripts/ui/outfit_picker.gd").new()
	layer.add_child(picker)
	var ids: Array = preload("res://scripts/characters/plush_costume.gd").outfit_ids()
	picker.open(ids, str(ids[0]))
	await shot("k3-outfit")
	picker.hide_picker()
	picker.queue_free()
	game.hud.in_minigame = true
	var mahjong = preload("res://scripts/ui/mahjong_panel.gd").new()
	layer.add_child(mahjong)
	mahjong.letters = ["E", "S", "W", "N"]
	mahjong.open()
	mahjong.set_info([line("Juego de 3 fan", "3-fan game"), line("Tu viento: Este", "Your wind: East")], [-1, 27])
	mahjong.set_scores([{"name": line("Tú", "You"), "face": "pig", "total": 12, "change": ""}])
	mahjong.set_hand([0, 1, 2, 4, 4, 9, 10, 11, 18, 18, 27, 27, 31], -1, false)
	mahjong.set_actions([{"id": "pung", "label": line("Pung", "Pung"), "data": 4, "tiles": [4, 4, 4]}, {"id": "pass", "label": line("Pasar", "Pass")}])
	await shot("k4-mahjong")
	mahjong.queue_free()
	game.hud.in_minigame = false
	print("CAPTURE done")
	quit(0)
