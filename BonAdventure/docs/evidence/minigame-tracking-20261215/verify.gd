extends SceneTree
## Desk Dash levels and tracking, Spot the Suspect tracking (15 Dec 2026; notes: NOTES.md in this
## folder; design: docs/game/minigames.md#desk-dash and #spot-the-suspect).
## Part 1, the question banks (no town): every question has exactly one right answer, each level
## has its own questions and a class draws only those, a tracked key is a listed word that
## belongs to the answer, a word many questions share cannot fill a class, and an old practice
## log still loads.
## Part 2, in the town: a Desk Dash class at each level asks only that level's questions; a right
## and a wrong desk land on the question's journal item in Spanish, English and Chinese (and on
## nothing for a question without one); a lineup round marks each clue word by whether the first
## suspect chosen fits its clue; the word memory and the results card's word list hear both.
## Main and the tracker save to user://: run with an isolated HOME.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . --script res://docs/evidence/minigame-tracking-20261215/verify.gd
const PracticeLog := preload("res://scripts/learning/practice_log.gd")
const WordMemory := preload("res://scripts/learning/word_memory.gd")
const SessionWords := preload("res://scripts/learning/session_words.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")
const SaveStore := preload("res://scripts/core/save_store.gd")
const Progress := preload("res://scripts/learning/game_progress.gd")
const Board := preload("res://scripts/learning/activity_board.gd")
const Questions := preload("res://scripts/learning/grammar_questions.gd")
const Clues := preload("res://scripts/learning/detective_clues.gd")
const Interactable := preload("res://scripts/core/interactable.gd")
const GRAMMAR := "grammar_lana"
const LINEUP := "lineup_rocco"
## The answers that are forms of the tracked verb, per learned language.
const BE_FORMS := {"es": ["estoy", "estás", "está", "estamos", "están"], "en": ["am", "is", "are"]}
## Spanish ser has its own word since 15 Dec 2026 ("to be (identity)"); an English am / is / are
## question uses either key, by its meaning.
const SER := "to be (identity)"
const SER_FORMS := ["soy", "eres", "es", "somos", "son"]
## A practice log saved before this work (a Chinese noun and a grocery word).
const OLD_LOG := {"zh": {"cat": {"grammar_lana": {"positive": 2, "negative": 1, "translated": 0}}}, "es": {"apple": {"shop_supermarket": {"positive": 1, "negative": 0, "translated": 1}}}}
var failures := 0
var checks := 0
var log
var lang := ""

func _initialize(): run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: " + label)

func frames(n: int) -> void:
	for i in n:
		await process_frame

func now(key: String, game: String) -> Dictionary:
	var entry: Dictionary = log.games_for(lang, key).get(game, {})
	return {"positive": int(entry.get("positive", 0)), "negative": int(entry.get("negative", 0)), "translated": int(entry.get("translated", 0))}

## Checks that only `outcome` grew by one (or nothing grew, outcome "") since `before`.
func expect(before: Dictionary, key: String, outcome: String, label: String, game: String) -> void:
	var after := now(key, game)
	var ok := true
	for name in PracticeLog.OUTCOMES:
		ok = ok and after[name] == before[name] + (1 if name == outcome else 0)
	check(ok, label + " (before %s, after %s)" % [before, after])

func run():
	# An old save is in place before anything reads it.
	SaveStore.write_json(SaveStore.path(PracticeLog.FILE), OLD_LOG)
	log = PracticeLog.shared()
	log.load_saved()
	var settings = GameSettings.shared()
	settings.set_native(false)
	check(log.games_for("zh", "cat").get(GRAMMAR, {}).get("positive", 0) == 2 and log.games_for("es", "apple").get("shop_supermarket", {}).get("translated", 0) == 1, "a practice log saved before this work loads")
	banks()
	lineup_rules()
	# --- Part 2: the games in the town ---------------------------------------------------
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.player.set_physics_process(false)
	await frames(5)
	await desk_dash(game)
	await lineup_game(game)
	# The old counts are still there beside the new ones, and the file reloads the same.
	check(log.games_for("zh", "cat").get(GRAMMAR, {}).get("negative", 0) >= 1 and log.games_for("es", "apple").get("shop_supermarket", {}).get("positive", 0) == 1, "the old save's counts are kept beside the new ones")
	var reloaded = PracticeLog.new()
	reloaded.load_saved()
	check(reloaded.counts == log.counts, "the saved practice log reloads the same counts")
	print("MINIGAME TRACKING: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

# --- Part 1 ----------------------------------------------------------------------------------

func banks() -> void:
	var lex = Lexicon.shared()
	var words: Dictionary = lex.words()
	var board = Board.shared()
	var level_data: Array = board.activities.get(GRAMMAR, {}).get("levels", [])
	check(level_data.size() == 4 and range(4).all(func(i): return int(level_data[i].get("bank_level", 0)) == i + 1), "Desk Dash: game level n draws bank level n")
	check(level_data.map(func(l): return int(l.seconds)) == [15, 10, 10, 7], "Desk Dash: 15, 10, 10 and 7 seconds stay")
	var rng := RandomNumberGenerator.new()
	for code in ["es", "zh", "en"]:
		var bank = Questions.new()
		check(bank.load_bank(code), "%s bank loads" % code)
		var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Questions.DIR + code + ".json"))
		var others: Array = lex.playable_codes().filter(func(x): return x != code)
		var problems: PackedStringArray = Questions.problems(parsed, code, others, words)
		check(problems.is_empty(), "%s bank follows the rules %s" % [code, problems.slice(0, 3)])
		# One right answer: the answer is exactly one of four choices that differ even without
		# capitals, and the sentence has one blank.
		var bad: Array = []
		var bad_key: Array = []
		var counts := {}
		var tracked := {}
		for q in bank.questions:
			var lowered := {}
			for choice in q.choices:
				lowered[str(choice).to_lower().strip_edges()] = true
			if q.choices.count(q.answer) != 1 or lowered.size() != 4 or str(q.text).count(Questions.BLANK) != 1 or Questions.filled(q).contains(Questions.BLANK):
				bad.append(q.id)
			var level := int(q.level)
			counts[level] = int(counts.get(level, 0)) + 1
			var key: String = Questions.tracked_key(q)
			if key != "":
				tracked[level] = int(tracked.get(level, 0)) + 1
			# The tracked key belongs to the answer: the noun is in the sentence (Chinese, checked by
			# problems()); "to be" exactly when the answer is a form of estar / to be; any other
			# word's text in that language contains the answer (on, next to, at night).
			var answer := str(q.answer).to_lower()
			var text := str(words.get(key, {}).get("text", {}).get(code, "")).to_lower()
			if code == "zh":
				if key == "" or not q.has("noun"):
					bad_key.append(q.id)
			elif code == "es" and ((key == "to be") != BE_FORMS[code].has(answer) or (key == SER) != SER_FORMS.has(answer)):
				bad_key.append(q.id)
			elif code == "en" and (key in ["to be", SER]) != BE_FORMS[code].has(answer):
				bad_key.append(q.id)
			elif key != "" and not key in ["to be", SER] and not (text == answer or text.begins_with(answer + " ")):
				bad_key.append(q.id)
		check(bad.is_empty(), "%s: every question has exactly one right answer among four %s" % [code, bad.slice(0, 5)])
		check(bad_key.is_empty(), "%s: every tracked key belongs to its question's answer %s" % [code, bad_key.slice(0, 5)])
		if code == "es":
			var by_key := {}
			for q in bank.questions:
				by_key[Questions.tracked_key(q)] = int(by_key.get(Questions.tracked_key(q), 0)) + 1
			check(str(words.get(SER, {}).get("text", {}).get("es", "")) == "ser" and by_key.size() == 2 and int(by_key.get(SER, 0)) >= 15 and int(by_key.get("to be", 0)) >= 15,
					"es: every question is tracked, ser on its own word and estar on its own %s" % [by_key])
		check(range(1, 5).all(func(n): return int(counts.get(n, 0)) >= 10), "%s: at least 10 questions at each of the 4 levels %s" % [code, counts])
		check(range(1, 5).all(func(n): return int(tracked.get(n, 0)) >= 3), "%s: every level has tracked questions %s" % [code, tracked])
		# A class of 5 at level n draws 5 different questions of level n only, whatever the seed.
		var stray: Array = []
		for n in range(1, 5):
			for s in 25:
				rng.seed = 100 * n + s
				var picked: Array = bank.pick(5, rng, n)
				var ids := {}
				for q in picked:
					ids[q.id] = true
				if picked.size() != 5 or ids.size() != 5 or picked.any(func(q): return int(q.level) != n):
					stray.append("L%d seed %d" % [n, s])
		check(stray.is_empty(), "%s: a class of 5 draws only its own level's questions %s" % [code, stray.slice(0, 3)])
		# A longer class (the picker's rounds stepper) uses the whole level first, then easier ones.
		rng.seed = 9
		var long_class: Array = bank.pick(int(counts[3]) + 4, rng, 3)
		check(long_class.slice(0, int(counts[3])).all(func(q): return int(q.level) == 3) and long_class.slice(int(counts[3])).all(func(q): return int(q.level) == 2), "%s: a class longer than level 3 fills up from level 2" % code)
	# A word many questions share (estar) moves only one question up: classes still mix ser and estar.
	GameSettings.shared().set_languages("en", "es")
	var bank = Questions.new()
	bank.load_bank("es")
	var estar_counts: Array = []
	for s in 20:
		rng.seed = 40 + s
		var picked: Array = bank.pick(5, rng, 1)
		estar_counts.append(picked.filter(func(q): return Questions.tracked_key(q) == "to be").size())
	check(estar_counts.any(func(n): return n >= 1 and n <= 4) and not estar_counts.all(func(n): return n == 5), "es: classes mix ser and estar questions (estar per class: %s)" % [estar_counts])

## The lineup's tested words and marks, on generated rounds at every level.
func lineup_rules() -> void:
	var clues = Clues.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var words: Dictionary = Lexicon.shared().words()
	var all_clues: Array = clues.data.lineup.clues
	check(all_clues.all(func(c): return words.has(Clues.tested_word(c))), "lineup: every clue tests a listed word")
	check(Clues.tested_word({"words": ["shirt", "red"]}) == "red" and Clues.tested_word({"words": ["beard"]}) == "beard", "lineup: a clue tests the word that tells suspects apart (red, not shirt)")
	var levels: Array = Board.shared().activities.get(LINEUP, {}).get("levels", [])
	var bad: Array = []
	for n in levels.size():
		clues.reset()
		clues.set_level(levels[n])
		for i in 12:
			var round: Dictionary = clues.generate_lineup(rng)
			if Clues.validate(round) != "":
				bad.append("L%d invalid" % (n + 1))
				continue
			var tested: Array = Clues.tested_words(round.clues)
			if tested.size() != round.clues.size():
				bad.append("L%d shared word" % (n + 1))
			for c in round.candidates.size():
				var marks: Dictionary = Clues.clue_marks(round.candidates[c], round.clues)
				var all_right: bool = marks.values().all(func(v): return v)
				# Only the target fits every clue; any other suspect has at least one wrong word.
				if all_right != (c == int(round.target)) or marks.size() != tested.size():
					bad.append("L%d marks" % (n + 1))
	clues.set_level({})
	check(bad.is_empty(), "lineup: at every level only the right suspect marks every clue word right %s" % [bad.slice(0, 3)])

# --- Part 2 ----------------------------------------------------------------------------------

## Sits the player on grammar answer chair `letter` (as the practice log check does).
func _sit(game, session, letter: String) -> bool:
	var chair: Node3D = session.desks[letter].chair
	if game.player.seated:
		game.seating.stand()
		for i in 40:
			await physics_frame
			if not game.player.sit_transition:
				break
	game.player.global_position = chair.global_position + session.school.global_basis * Vector3(.8, .1, 0)
	game.player.velocity = Vector3.ZERO
	await physics_frame
	var seat: Node = Interactable.on(chair)
	var ok: bool = seat != null and seat.check() == true and seat.activate() == ""
	for i in 40:
		await physics_frame
		if not game.player.sit_transition:
			break
	return ok and game.player.seated and is_same(game.seating.current.node, chair)

func _desk_of(session, answer: String, right: bool) -> String:
	for letter in session.on_desk:
		if (str(session.on_desk[letter]) == answer) == right:
			return letter
	return ""

## Classes in Spanish, English and Chinese: at each level only that level's questions; then one
## class per language answered right and wrong in turn, each landing on its journal item.
func desk_dash(game) -> void:
	var session = game.get_node_or_null("GrammarSession")
	check(session != null, "grammar session exists")
	if session == null:
		return
	var settings = GameSettings.shared()
	var memory = WordMemory.shared()
	for pair in [["en", "es"], ["es", "en"], ["en", "zh"]]:
		settings.set_languages(pair[0], pair[1])
		lang = pair[1]
		await frames(3)
		Progress.shared().unlock(GRAMMAR, 4)  # levels are saved per learned language
		var own := true
		for n in range(1, 5):
			Progress.shared().set_level(GRAMMAR, n)
			session.offered = true
			await session.start_class()
			await frames(2)
			own = own and session.in_class() and session.questions.size() == 5 and session.questions.all(func(q): return int(q.level) == n) and is_equal_approx(session.answer_seconds, [15.0, 10.0, 10.0, 7.0][n - 1])
			if n < 4:
				session.end_class("")
				await frames(2)
		check(own, "%s: a class at each level asks 5 of that level's questions in its seconds" % lang)
		# The level 4 class is still open: answer its questions right and wrong in turn.
		SessionWords.shared().start(GRAMMAR)
		var saw_tracked := 0
		var saw_plain := 0
		var recorded: Array = []
		for i in 5:
			if not session.in_class() or session.state != "question":
				break
			var question: Dictionary = session.questions[session.current]
			var key: String = Questions.tracked_key(question)
			var right := i % 2 == 0
			check(log.is_open() == (key != "") and (key == "" or log.game_id() == GRAMMAR), "%s %s: a question is open only for a tracked word (%s)" % [lang, question.id, key])
			var before := now(key, GRAMMAR) if key != "" else {}
			var reps := int(memory.state(key).get("reps", 0)) if key != "" else 0
			var total_before := _total()
			var ok: bool = await _sit(game, session, _desk_of(session, str(question.answer), right))
			check(ok, "%s %s: seated" % [lang, question.id])
			session.submit()
			if key != "":
				saw_tracked += 1
				recorded.append(key)
				expect(before, key, "positive" if right else "negative", "%s %s: a %s desk lands on '%s'" % [lang, question.id, "right" if right else "wrong", key], GRAMMAR)
				check(_total() == total_before + 1, "%s %s: nothing else is recorded" % [lang, question.id])
				check(int(memory.state(key).get("reps", 0)) == reps + 1, "%s %s: the word memory hears '%s'" % [lang, question.id, key])
			else:
				saw_plain += 1
				check(_total() == total_before, "%s %s: a question without a word records nothing" % [lang, question.id])
			session._next_question()
			await frames(2)
		check(saw_tracked >= 1, "%s: the class had tracked questions (%d tracked, %d not)" % [lang, saw_tracked, saw_plain])
		if lang == "es":
			check(saw_plain == 0, "es: every question of the class is tracked (ser and estar each have a word)")
		check(recorded.all(func(k): return SessionWords.shared().summary().all.has(k)), "%s: the results card's word list has the class's words %s" % [lang, SessionWords.shared().summary().all])
		session.end_class("")
		check(not log.is_open(), "%s: ending the class leaves no open question" % lang)
		await frames(2)
	if game.player.seated:
		game.seating.stand()
		for i in 40:
			await physics_frame
	game.shop_panel.hide_dialogue()
	settings.set_languages("en", "es")
	lang = "es"
	await frames(3)

## Every count in the log for the language being learned.
func _total() -> int:
	var sum := 0
	for key in log.counts.get(lang, {}):
		for game in log.counts[lang][key]:
			for outcome in PracticeLog.OUTCOMES:
				sum += int(log.counts[lang][key][game].get(outcome, 0))
	return sum

## Spot the Suspect at level 4 (three clues): a wrong suspect first, then the right one; a right
## one at once; leaving mid-round.
func lineup_game(game) -> void:
	var session = game.get_node_or_null("PoliceDetective_lineup")
	check(session != null and session.officer != null, "lineup session found Rocco")
	if session == null or session.officer == null:
		return
	Progress.shared().unlock(LINEUP, 4)
	Progress.shared().set_level(LINEUP, 4)
	session.start_game()
	await frames(2)
	SessionWords.shared().start(LINEUP)
	var memory = WordMemory.shared()
	# Round 1: a wrong suspect, then the right one.
	var round: Dictionary = session.round
	var tested: Array = Clues.tested_words(round.clues)
	check(round.clues.size() == 3 and tested.size() == 3 and log.game_id() == LINEUP, "a lineup round opens one question on its clue words %s" % [tested])
	var wrong: int = (int(round.target) + 1) % int(round.candidates.size())
	var marks: Dictionary = Clues.clue_marks(round.candidates[wrong], round.clues)
	var before := {}
	for key in tested:
		before[key] = now(key, LINEUP)
	var total := _total()
	session.select(wrong)
	session.accuse()
	check(not session._solved and _total() == total, "a wrong suspect records nothing until the round is solved")
	session.select(int(round.target))
	session.accuse()
	check(session._solved, "the right suspect solves the round")
	for key in tested:
		expect(before[key], key, "positive" if marks[key] else "negative", "lineup wrong first: '%s' is %s (the suspect chosen %s its clue)" % [key, "right" if marks[key] else "wrong", "fits" if marks[key] else "fails"], LINEUP)
	check(marks.values().has(false) and _total() == total + tested.size(), "a wrong suspect blames only the clue words it fails (%s)" % [marks])
	check(tested.all(func(k): return int(memory.state(k).get("reps", 0)) >= 1), "the word memory hears the clue words")
	await create_timer(.5).timeout
	session.next_round()
	await frames(2)
	# Round 2: right at once.
	round = session.round
	tested = Clues.tested_words(round.clues)
	for key in tested:
		before[key] = now(key, LINEUP)
	session.select(int(round.target))
	session.accuse()
	for key in tested:
		expect(before[key], key, "positive", "lineup right first: '%s' is right" % key, LINEUP)
	check(tested.all(func(k): return SessionWords.shared().summary().all.has(k)), "the results card's word list has the lineup's words %s" % [SessionWords.shared().summary().all])
	await create_timer(.5).timeout
	session.next_round()
	await frames(2)
	# Round 3: a wrong suspect, then leaving: nothing recorded.
	round = session.round
	total = _total()
	session.select((int(round.target) + 1) % round.candidates.size())
	session.accuse()
	session.end_game("police.left_early")
	check(not log.is_open() and _total() == total, "leaving a lineup round records nothing")
	game.shop_panel.hide_dialogue()
	await frames(2)
