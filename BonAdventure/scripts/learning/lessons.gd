extends RefCounted
## Short lessons before the questions (22 Dec 2026, user: teach first, then ask; tiny steps):
## data/lessons/<code>.json of the language being learned and which lessons this profile has done.
## Guide: docs/guides/LESSONS.md. Shown by scripts/ui/lesson_panel.gd.
##   Lessons.shared().list()        the lessons in order ([] for a language without a file)
##   next_id()                      the first lesson not done yet, else the first one
##   round_for(id)                  its questions in order, every fourth one from a lesson done before
## Saved per profile in lessons.json (save_store.gd): {"es": {"done": ["el_la"]}}.
const SaveStore := preload("res://scripts/core/save_store.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")
const FILE := "lessons.json"
const FOLDER := "res://data/lessons/%s.json"
const BLANK := "___"
## Right answers in a row that finish a lesson early (docs/guides/SPANISH_COURSE.md).
const STREAK := 5
const REVIEW_EVERY := 4

var data: Dictionary = {}
var _banks: Dictionary = {}

static var _shared

static func shared():
	if _shared == null:
		_shared = new()
		var parsed: Variant = SaveStore.read_json(SaveStore.path(FILE))
		_shared.data = parsed if parsed is Dictionary else {}
	return _shared

func list() -> Array:
	var code: String = Lexicon.shared().foreign
	if not _banks.has(code):
		var path := FOLDER % code
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		_banks[code] = parsed.get("lessons", []) if parsed is Dictionary else []
	return _banks[code]

func lesson(id: String) -> Dictionary:
	for entry in list():
		if str(entry.id) == id:
			return entry
	return {}

func done(id: String) -> bool:
	return (data.get(Lexicon.shared().foreign, {}) as Dictionary).get("done", []).has(id)

func mark_done(id: String) -> void:
	if done(id) or lesson(id).is_empty():
		return
	var code: String = Lexicon.shared().foreign
	var entry: Dictionary = data.get(code, {})
	entry["done"] = entry.get("done", []) + [id]
	data[code] = entry
	SaveStore.write_json(SaveStore.path(FILE), data)

func next_id() -> String:
	for entry in list():
		if not done(str(entry.id)):
			return str(entry.id)
	return str(list()[0].id) if not list().is_empty() else ""

## The lesson after `id` ("" after the last one).
func after(id: String) -> String:
	var ids: Array = list().map(func(entry): return str(entry.id))
	var at := ids.find(id)
	return ids[at + 1] if at >= 0 and at + 1 < ids.size() else ""

func round_for(id: String, rng: RandomNumberGenerator) -> Array:
	var earlier: Array = []
	for entry in list():
		if str(entry.id) == id:
			break
		if done(str(entry.id)):
			earlier.append_array(entry.questions)
	var out: Array = []
	for question in lesson(id).get("questions", []):
		if not earlier.is_empty() and out.size() % REVIEW_EVERY == REVIEW_EVERY - 1:
			out.append(earlier.pop_at(rng.randi() % earlier.size()))
		out.append(question)
	return out

## A native text of the data ({code: text}): the player's language, else English.
static func native(texts: Dictionary) -> String:
	return str(texts.get(Lexicon.shared().native, texts.get("en", "")))

static func filled(question: Dictionary) -> String:
	var text := str(question.text).replace(BLANK, str(question.answer))
	return text.left(1).to_upper() + text.substr(1) if text.ends_with(".") else text

## What is wrong with a lessons file ([] = nothing): the lessons check runs it on every language.
static func problems(bank: Array) -> PackedStringArray:
	var out: PackedStringArray = []
	var seen := {}
	for entry in bank:
		var id := str(entry.get("id", ""))
		if id == "" or seen.has(id):
			out.append("lesson id missing or used twice: " + id)
		seen[id] = true
		if str(entry.get("title", {}).get("en", "")) == "" or str(entry.get("explain", {}).get("en", "")) == "":
			out.append(id + ": no title or explanation")
		if entry.get("examples", []).size() != 3:
			out.append(id + ": three examples, please")
		for example in entry.get("examples", []):
			if str(example.get("text", "")) == "" or str(example.get("meaning", {}).get("en", "")) == "":
				out.append(id + ": an example without text or meaning")
		if entry.get("questions", []).size() < STREAK:
			out.append(id + ": fewer than %d questions" % STREAK)
		for question in entry.get("questions", []):
			var name := str(question.get("id", ""))
			if name == "" or seen.has(name):
				out.append(id + ": question id missing or used twice: " + name)
			seen[name] = true
			var choices: Array = question.get("choices", [])
			if str(question.get("text", "")).count(BLANK) != 1:
				out.append(name + ": exactly one blank")
			if choices.size() < 2 or choices.size() > 4 or choices.count(question.get("answer")) != 1:
				out.append(name + ": two to four choices, the answer once")
			for choice in choices:
				if choices.count(choice) != 1:
					out.append(name + ": a choice twice")
			if str(question.get("meaning", {}).get("en", "")) == "" or str(question.get("explain", {}).get("en", "")) == "":
				out.append(name + ": no meaning or reason")
	return out
