extends SceneTree
## The short lessons before the questions (22 Dec 2026, user; docs/guides/LESSONS.md):
## data/lessons/*.json, scripts/learning/lessons.gd, scripts/ui/lesson_panel.gd.
##   HOME=<scratch> VT_FOCUS=school VT_SPAWN=none \
##     godot --headless --path . --script res://docs/evidence/lessons-20261222/verify.gd
## Saves only in the isolated HOME.
const Lessons := preload("res://scripts/learning/lessons.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")
const SaveStore := preload("res://scripts/core/save_store.gd")
var checks := 0
var failures := 0
var game
var panel

func _initialize() -> void: run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", label)

func frames(n := 4) -> void:
	for i in n: await process_frame

func run() -> void:
	_data()
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(6)
	panel = game.lesson_panel
	check(panel != null and not panel.visible and panel.get_child_count() == 0, "nothing is built before a lesson is opened")
	await _ways_in()
	await _round()
	await _sizes()
	print("LESSONS: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)

func _data() -> void:
	var words: Dictionary = Lexicon.shared().word_data.words
	for file in DirAccess.get_files_at("res://data/lessons"):
		var bank: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/" + file))
		check(bank.language + ".json" == file, file + ": its language")
		for problem in Lessons.problems(bank.lessons):
			check(false, file + ": " + problem)
		check(bank.lessons.size() >= 1, file + ": has lessons")
	# el / la and un / una as in the game's own words.
	var article := {}
	for key in words:
		var parts := str(words[key].text.get("es", "")).split(" ")
		if parts.size() == 2:
			article[parts[1]] = parts[0]
	for question in Lessons.shared().lesson("el_la").questions:
		var noun := str(question.text).trim_prefix("___ ")
		check(article.get(noun, "") == question.answer, "%s is %s in words.json" % [question.text, article.get(noun, "?")])
	for question in Lessons.shared().lesson("un_una").questions:
		var noun := str(question.text).get_slice("___ ", 1).trim_suffix(".")
		check({"el": "un", "la": "una"}.get(article.get(noun, ""), "") == question.answer, "%s fits words.json" % question.text)

func _ways_in() -> void:
	var launcher = game.game_launcher
	launcher.open()
	check(launcher.lessons_button.visible, "the games list has a Lessons button")
	launcher.lessons_button.pressed.emit()
	await frames()
	check(not launcher.visible and panel.visible and panel.face == "list", "it opens the lessons")
	check(not game.player.controls_enabled, "the player stands still meanwhile")
	panel.close_requested.emit()
	await frames()
	check(not panel.visible and game.player.controls_enabled, "Esc or the X closes them")
	game.hud.journal_toggle_requested.emit()
	await frames()
	check(game.hud.is_journal_open() and game.hud.journal_book.lessons_button.visible, "the journal has a Lessons button")
	game.hud.journal_book.lessons_button.pressed.emit()
	await frames()
	check(not game.hud.is_journal_open() and panel.visible, "it closes the journal and opens the lessons")
	panel.close_requested.emit()
	await frames()
	# Lana
	var session = game.get_node_or_null("GrammarSession")
	check(session != null and session.host != null, "Lana is in the school")
	if session != null and session.host != null:
		session.host.place_player_near()
		session.offered = true
		session.host.offer()
		await frames()
		session.host._on_choice("grammar_learn")
		await frames()
		check(panel.visible and panel.face == "card" and panel.lesson_id == Lessons.shared().next_id(), "Lana's third answer opens the next lesson")
		check(session.state == "", "no class starts behind it")
		panel.close_requested.emit()
		await frames()
	# A language without lessons has no buttons.
	var lexicon = Lexicon.shared()
	var was: String = lexicon.foreign
	lexicon.foreign = "zh"
	launcher.refresh_display()
	check(not launcher.lessons_button.visible, "no button for a language without lessons")
	lexicon.foreign = was
	launcher.refresh_display()

func _round() -> void:
	var lessons = Lessons.shared()
	panel.open_lesson("el_la")
	await frames()
	check(panel.card.find_child("Examples", true, false).get_child_count() == 3, "three examples before any question")
	panel.start_round()
	for i in 5:
		check(panel.face == "question" and panel.given == "", "question %d is open" % (i + 1))
		panel.answer(str(panel.question().answer))
		panel.next_question()
	check(panel.face == "done" and lessons.done("el_la"), "five right in a row: done")
	var saved: Variant = SaveStore.read_json(SaveStore.path(Lessons.FILE))
	check(saved is Dictionary and saved.get("es", {}).get("done", []) == ["el_la"], "saved for this profile and language (%s)" % [saved])
	check(lessons.next_id() == "un_una", "the next lesson is offered")
	# The second lesson: every fourth question is from the first; a miss comes back once.
	panel.open_lesson("un_una")
	panel.start_round()
	check(panel.queue.size() >= 8 and str(panel.queue[3].id).begins_with("el_la"), "every fourth question looks back")
	var before: int = panel.queue.size()
	var missed: Dictionary = panel.question()
	var wrong: String = missed.choices.filter(func(c): return c != missed.answer)[0]
	panel.answer(wrong)
	await create_timer(1.5).timeout
	check(panel.given == wrong and panel.card.find_child("Verdict", true, false).text.contains(str(missed.explain.en)), "a miss waits and says why")
	check(panel.queue.size() == before + 1 and panel.queue[-1].id == missed.id, "it comes back at the end")
	panel.next_question()
	var guard := 0
	while panel.face == "question" and guard < 30:
		guard += 1
		# Two right, one wrong: never five in a row.
		var asked: Dictionary = panel.question()
		panel.answer(str(asked.answer) if guard % 3 else asked.choices.filter(func(c): return c != asked.answer)[0])
		panel.next_question()
	check(panel.face == "done" and guard < 30, "the lesson always ends (%d questions)" % guard)
	# A right answer goes on by itself; closing meanwhile stops it.
	panel.open_lesson("ser")
	panel.start_round()
	panel.answer(str(panel.question().answer))
	await create_timer(1.6).timeout
	check(panel.at == 1 and panel.given == "", "a right answer goes on by itself")
	panel.answer(str(panel.question().answer))
	panel.close()
	await create_timer(1.6).timeout
	check(not panel.visible and panel.face == "", "closed stays closed")

func _sizes() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	for size in [Vector2i(1280, 800), Vector2i(844, 390), Vector2i(667, 375)]:
		root.size = size
		await frames(6)
		for native in ["en", "es", "zh"]:
			Lexicon.shared().native = native
			panel.open_list()
			await _fits("%s %s list" % [size, native])
			for lesson in Lessons.shared().list():
				panel.open_lesson(str(lesson.id))
				await _fits("%s %s %s card" % [size, native, lesson.id])
				if native != "en":
					continue
				panel.start_round()
				for question in lesson.questions:
					panel.queue = [question]
					panel.at = 0
					panel.given = ""
					panel._again.clear()
					panel.answer(question.choices.filter(func(c): return c != question.answer)[0])
					await _fits("%s %s missed" % [size, question.id])
			panel._show("done")
			await _fits("%s %s done" % [size, native])
	Lexicon.shared().native = "en"
	panel.close()

func _fits(label: String) -> void:
	await frames(3)
	var view: Vector2 = root.get_visible_rect().size
	var need: Vector2 = panel.card.get_combined_minimum_size()
	check(need.x <= view.x and need.y <= view.y, "%s fits (%s in %s)" % [label, need, view])
