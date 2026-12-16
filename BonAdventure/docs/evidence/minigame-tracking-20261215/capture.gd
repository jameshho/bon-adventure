extends SceneTree
## Renders for the Desk Dash levels and the tracking work (15 Dec 2026; NOTES.md in this folder).
## Writes PNGs into this folder; not in the check runner. Uses Main, which saves progress: run
## with an isolated HOME (README), windowed, with VT_FOCUS=school,police for speed:
##   HOME=<scratch>/home VT_FOCUS=school,police VT_SPAWN=none godot --path . --resolution 1280x800 --script res://docs/evidence/minigame-tracking-20261215/capture.gd
## desk-dash-l4-<code>.png   the longest level 4 question on the board, from the player's start
## desk-dash-l4-<code>-feedback.png   the same question answered (the filled sentence, meaning, reason)
## desk-dash-results.png     the results card after a Spanish class (the tracked word)
## lineup-results.png        the results card after a lineup with one wrong first choice (the
##                           lineup room itself is not rendered: the player is not in the station)
const GameSettings := preload("res://scripts/core/game_settings.gd")
const Questions := preload("res://scripts/learning/grammar_questions.gd")
const Progress := preload("res://scripts/learning/game_progress.gd")
const SessionWords := preload("res://scripts/learning/session_words.gd")
const UiText := preload("res://scripts/language/ui_text.gd")
const OUT := "res://docs/evidence/minigame-tracking-20261215/"
var game

func _initialize(): run.call_deferred()

func _shot(title: String) -> void:
	if game.hud.is_map_open():
		game.hud.toggle_map()
	for i in 20: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + title + ".png")
	print("saved ", title)

func _results(id: String) -> void:
	game.shop_panel.hide_dialogue()
	game.results_screen.show_results({"activity": id, "title": UiText.t("results.title_" + id), "line": UiText.t("results.line_" + id), "words": SessionWords.shared(), "rewards": [], "replay": true})

func run():
	root.size = Vector2i(1280, 800)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 30: await process_frame
	var session = game.get_node("GrammarSession")
	for pair in [["en", "es"], ["en", "zh"], ["es", "en"]]:
		GameSettings.shared().set_languages(pair[0], pair[1])
		for i in 5: await process_frame
		Progress.shared().unlock("grammar_lana", 4)
		session.offered = true
		await session.start_class()
		# Freeze the countdown while rendering (a hidden window renders slowly).
		session.set_process(false)
		var longest: Dictionary = {}
		for q in session.bank.of_level(4):
			if Questions.blanked(q).length() > Questions.blanked(longest).length():
				longest = q
		session.questions[0] = longest.duplicate()
		session.current = -1
		session._next_question()
		session._process(0.0)
		game.player.camera_yaw = game.player.rotation.y
		game.player.reset_camera()
		await _shot("desk-dash-l4-" + pair[1])
		session.submit()
		await _shot("desk-dash-l4-" + pair[1] + "-feedback")
		session.end_class("")
		session.set_process(true)
		for i in 5: await process_frame
	# A Spanish class recorded by hand, as five answered questions would, for the results card.
	GameSettings.shared().set_languages("en", "es")
	for i in 5: await process_frame
	var log = preload("res://scripts/learning/practice_log.gd").shared()
	SessionWords.shared().start("grammar_lana")
	for right in [true, false, true]:
		log.begin("grammar_lana", ["to be"])
		log.first_answer(right)
		log.complete()
	_results("grammar_lana")
	await _shot("desk-dash-results")
	game.results_screen._continue()
	for i in 5: await process_frame
	# A real lineup at level 3: round 1 a wrong suspect first, the others right at once.
	var lineup = game.get_node("PoliceDetective_lineup")
	Progress.shared().unlock("lineup_rocco", 3)
	lineup.start_game()
	for i in 5: await process_frame
	SessionWords.shared().start("lineup_rocco")
	for r in 4:
		var round: Dictionary = lineup.round
		if r == 0:
			lineup.select((int(round.target) + 1) % int(round.candidates.size()))
			lineup.accuse()
		lineup.select(int(round.target))
		lineup.accuse()
		await create_timer(.5).timeout
		lineup.next_round()
		for i in 3: await process_frame
	lineup.next_round()
	for i in 10: await process_frame
	_results("lineup_rocco")
	await _shot("lineup-results")
	game.free()
	quit()
