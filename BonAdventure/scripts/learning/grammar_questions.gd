extends RefCounted
## The Grammar Classroom's question banks (data/grammar_class/<code>.json, one per taught
## language; guide: docs/guides/GRAMMAR_CLASS.md). Loads the bank of the language being learned, picks
## a session's questions without repeats and shuffles each question's four answers over the
## four answer desks. Knows nothing about the classroom: a new language needs only a new file.
##
## A question: {"id", "topic", "level" (1-4), "text" (one ___ blank), "choices" (4), "answer",
## "explain" {code: text}, "meaning"? {code: text}, "noun"? (words.json key, Chinese),
## "word"? (words.json key the answer is a form of or completes: estar, to be, a preposition)}.
## The answer is the word itself, so a shuffle can never change which desk is right.
## A question with a "noun" or a "word" is tracked on that key (tracked_key(); practice_log.gd).
const DIR := "res://data/grammar_class/"
const BLANK := "___"
const CHOICES := 4
## Bank levels (one per game level) and the fewest questions each needs (a class is 5).
const LEVELS := 4
const MIN_PER_LEVEL := 5

var language := ""
var topics: Dictionary = {}
var questions: Array = []

## The bank for `code`, or false when that language has no class (no file, or no questions).
func load_bank(code: String) -> bool:
	language = code
	topics = {}
	questions = []
	var path := DIR + code + ".json"
	if not FileAccess.file_exists(path):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_error("grammar_questions: %s is not a JSON object" % path)
		return false
	topics = parsed.get("topics", {})
	questions = parsed.get("questions", [])
	return not questions.is_empty()

static func has_bank(code: String) -> bool:
	return FileAccess.file_exists(DIR + code + ".json")

## The words.json key a question is tracked on ("" = not tracked): its "noun" (Chinese measure
## words: the noun decides the measure word) or its "word" (15 Dec 2026: the word the answer is a
## form of, estar / to be, or the listed word or expression the answer completes, a place
## preposition or "at night"). Questions on a rule with no listed word (ser, the -s of "she
## plays", do / does, in / on / at before times) have neither and are not tracked.
static func tracked_key(question: Dictionary) -> String:
	var key := str(question.get("noun", ""))
	return key if key != "" else str(question.get("word", ""))

## The questions of bank level `level`.
func of_level(level: int) -> Array:
	return questions.filter(func(q): return int(q.get("level", 1)) == level)

## `count` different questions for a class at game level `level` (Desk Dash levels, 15 Dec 2026):
## only that level's own questions (each level has at least MIN_PER_LEVEL, so a class of 5 never
## leaves its level). Only when `count` is larger than the level (the picker's rounds stepper) do
## the easier levels fill the class, nearest first, then the harder ones.
## Within a level: the questions on a word the word memory wants first (word_memory.gd, 24 Nov
## 2026: due, then allowed new), the rest in random order. Only the first question of each word
## is moved up, so a word many questions share (estar, to be) cannot fill the class with one
## answer.
func pick(count: int, rng: RandomNumberGenerator, level := 1) -> Array:
	var levels: Array = [level]
	for lower in range(level - 1, 0, -1):
		levels.append(lower)
	for higher in range(level + 1, LEVELS + 1):
		levels.append(higher)
	var picked: Array = []
	for n in levels:
		if picked.size() >= count:
			break
		picked.append_array(_ordered(of_level(n), rng))
	return picked.slice(0, mini(count, picked.size()))

func _ordered(list: Array, rng: RandomNumberGenerator) -> Array:
	var order: Array = list.duplicate()
	shuffle(order, rng)
	var keys: Array = []
	var first := {}
	for question in order:
		var key := tracked_key(question)
		if key != "" and not first.has(key):
			first[key] = str(question.get("id", ""))
			keys.append(key)
	if keys.is_empty():
		return order
	var ranked: Array = preload("res://scripts/learning/word_memory.gd").shared().order(keys, rng)
	var rank := func(q) -> int:
		var key := tracked_key(q)
		if key == "" or str(first.get(key, "")) != str(q.get("id", "")):
			return ranked.size()
		var i := ranked.find(key)
		return i if i >= 0 else ranked.size()
	# Stable: questions of equal rank keep their shuffled order.
	var sorted: Array = []
	for r in range(ranked.size() + 1):
		for question in order:
			if rank.call(question) == r:
				sorted.append(question)
	return sorted

## The question's four answers in random desk order.
static func desk_answers(question: Dictionary, rng: RandomNumberGenerator) -> Array:
	var answers: Array = question.get("choices", []).duplicate()
	shuffle(answers, rng)
	return answers

static func shuffle(list: Array, rng: RandomNumberGenerator) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var kept: Variant = list[i]
		list[i] = list[j]
		list[j] = kept

## The sentence with the blank shown as a line (the board while a question is open).
static func blanked(question: Dictionary) -> String:
	return str(question.get("text", "")).replace(BLANK, "＿＿＿")

## The sentence with the right answer in the blank (the board during feedback).
static func filled(question: Dictionary) -> String:
	return str(question.get("text", "")).replace(BLANK, str(question.get("answer", "")))

## Every rule a bank must follow, for tools/language_check.gd: `bank` is the parsed file of
## language `code`; `others` are the languages that may read its explanations (every playable
## language but `code`); `words` is the parsed words.json "words".
static func problems(bank: Dictionary, code: String, others: Array, words: Dictionary) -> PackedStringArray:
	var found: PackedStringArray = []
	if str(bank.get("language", "")) != code:
		found.append("%s.json: 'language' is not '%s'" % [code, code])
	var topics_in: Dictionary = bank.get("topics", {})
	var ids := {}
	var per_level := {}
	var list: Array = bank.get("questions", [])
	if list.size() < 10:
		found.append("%s.json: %d questions; a session needs 10" % [code, list.size()])
	for question in list:
		var id := str(question.get("id", ""))
		var where := "%s.json %s" % [code, id]
		if id == "" or ids.has(id):
			found.append(where + ": missing or repeated id")
		ids[id] = true
		if not topics_in.has(str(question.get("topic", ""))):
			found.append(where + ": unknown topic '%s'" % question.get("topic", ""))
		var text := str(question.get("text", ""))
		if text.count(BLANK) != 1:
			found.append(where + ": needs exactly one %s" % BLANK)
		var choices: Array = question.get("choices", [])
		var unique := {}
		for choice in choices:
			unique[str(choice).strip_edges()] = true
		if choices.size() != CHOICES or unique.size() != CHOICES or unique.has(""):
			found.append(where + ": needs %d different, non-empty choices" % CHOICES)
		if not choices.has(question.get("answer", null)):
			found.append(where + ": the answer is not one of the choices")
		for other in others:
			if str(question.get("explain", {}).get(other, "")) == "":
				found.append(where + ": no explanation in '%s'" % other)
			if question.has("meaning") and str(question.meaning.get(other, "")) == "":
				found.append(where + ": no meaning in '%s'" % other)
		if question.has("noun"):
			var noun: Dictionary = words.get(str(question.noun), {})
			var shown := str(noun.get("text", {}).get(code, ""))
			if shown == "" or not text.contains(shown):
				found.append(where + ": noun '%s' is not the game's word in the sentence" % question.noun)
		if question.has("word"):
			if question.has("noun"):
				found.append(where + ": has both a noun and a word")
			if str(words.get(str(question.word), {}).get("text", {}).get(code, "")) == "":
				found.append(where + ": word '%s' is not a listed word" % question.word)
		var level := int(question.get("level", 0))
		if level < 1 or level > LEVELS:
			found.append(where + ": level %s is not 1 to %d" % [question.get("level", "-"), LEVELS])
		per_level[level] = int(per_level.get(level, 0)) + 1
	for level in range(1, LEVELS + 1):
		if int(per_level.get(level, 0)) < MIN_PER_LEVEL:
			found.append("%s.json: level %d has %d questions; a class needs %d" % [code, level, int(per_level.get(level, 0)), MIN_PER_LEVEL])
	for topic in topics_in:
		for other in others:
			if str(topics_in[topic].get("name", {}).get(other, "")) == "":
				found.append("%s.json topic %s: no name in '%s'" % [code, topic, other])
	return found
