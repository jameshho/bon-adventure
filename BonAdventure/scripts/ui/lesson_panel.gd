extends Control
## The short lessons (22 Dec 2026, user: a small card explains each idea with examples, then asks
## easy questions; docs/guides/LESSONS.md). One card over the game with four faces:
##   list      every lesson of the language being learned, a check on the done ones
##   card      one idea: a title, a short explanation, three examples, Try it
##   question  a sentence with a blank, its meaning, two to four big answers; a miss shows the right
##             sentence and why, and comes back once at the end
##   done      after 5 right in a row or the last question: Next lesson, All lessons
## Opened from the games list (game_launcher.gd), the journal (vocabulary_book.gd) and Lana's
## greeting (grammar_session.gd). Empty until it is opened, so it costs nothing while playing.
## Esc and the ✕ close it (minigame_wiring.gd PANELS, which also locks the player).
const Lessons := preload("res://scripts/learning/lessons.gd")
const BonStyle := preload("res://scripts/ui/bon_style.gd")
const UiText := preload("res://scripts/language/ui_text.gd")

signal close_requested

const CARD := Vector2(980, 700)
## Seconds a right answer stays on screen before the next question.
const RIGHT_SECONDS := 1.1

## "", "list", "card", "question", "done".
var face := ""
var lesson_id := ""
var queue: Array = []
var at := 0
var streak := 0
## The answer given to the current question ("" = not yet).
var given := ""
var card: PanelContainer
## The answer buttons of the question on screen, by answer.
var answers: Dictionary = {}
var _again: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _factor := 1.0
var _turn := 0

func setup() -> void:
	name = "LessonPanel"
	visible = false
	theme = BonStyle.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_rng.randomize()
	close_requested.connect(close)
	get_viewport().size_changed.connect(refresh_display)

## Whether the language being learned has lessons (the buttons that open this panel hide without).
static func available() -> bool:
	return not Lessons.shared().list().is_empty()

func open_list() -> void:
	_show("list")

func open_lesson(id: String) -> void:
	if Lessons.shared().lesson(id).is_empty():
		return
	lesson_id = id
	_show("card")

func close() -> void:
	face = ""
	_turn += 1
	visible = false
	if card != null:
		card.queue_free()
		card = null

func refresh_display() -> void:
	if visible:
		_build()

func _show(new_face: String) -> void:
	face = new_face
	_turn += 1
	if not visible:
		get_parent().move_child(self, -1)
		visible = true
	_build()

# --- A round ----------------------------------------------------------------------------------

func start_round() -> void:
	queue = Lessons.shared().round_for(lesson_id, _rng)
	at = 0
	streak = 0
	given = ""
	_again.clear()
	_show("question")

func question() -> Dictionary:
	return queue[at] if at < queue.size() else {}

func answer(choice: String) -> void:
	if face != "question" or given != "":
		return
	given = choice
	var asked := question()
	if choice == str(asked.answer):
		streak += 1
	else:
		streak = 0
		# Once more at the end, as in Lana's class; a second miss does not come back.
		if not _again.has(asked.id):
			_again[asked.id] = true
			queue.append(asked)
	_show("question")
	if choice == str(asked.answer):
		var turn := _turn
		await get_tree().create_timer(RIGHT_SECONDS).timeout
		if turn == _turn and face == "question":
			next_question()

func next_question() -> void:
	at += 1
	given = ""
	if streak >= Lessons.STREAK or at >= queue.size():
		Lessons.shared().mark_done(lesson_id)
		_show("done")
	else:
		_show("question")

# --- Drawing ----------------------------------------------------------------------------------

func _build() -> void:
	if card != null:
		card.queue_free()
	answers.clear()
	var view: Vector2 = get_viewport().get_visible_rect().size
	_factor = BonStyle.factor(view)
	var f := _factor
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", roundi(16 * f))
	match face:
		"list":
			_list(stack, f)
		"card":
			_card(stack, f)
		"question":
			_question(stack, f)
		"done":
			_done(stack, f)
	card = BonStyle.card(stack, f, false)
	BonStyle.rescale_card(card, f, 26.0, 26.0)
	card.name = "Lesson card"
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.custom_minimum_size = Vector2(minf(CARD.x * f, view.x - 24.0), minf(CARD.y * f, view.y - 16.0))
	add_child(card)
	card.reset_size()
	_place.call_deferred()

func _place() -> void:
	if card == null or not is_instance_valid(card):
		return
	card.size = card.get_combined_minimum_size()
	card.position = ((get_viewport().get_visible_rect().size - card.size) * 0.5).max(Vector2.ZERO)

## Text that must be read keeps its smallest size on a phone (bon_style.gd text_factor()).
func _text(words: String, size: float, color: Color, weight := 600, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := BonStyle.label(words, size, color, BonStyle.text_factor(_factor), weight, align)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label

func _button(words: String, kind: String, icon: String, f: float, action: Callable, width := 260.0) -> Button:
	var button := BonStyle.button(words, kind, icon, f, 28.0, Vector2(width, 76))
	button.custom_minimum_size.y = maxf(button.custom_minimum_size.y, BonStyle.css(BonStyle.TOUCH_PX))
	button.pressed.connect(action)
	return button

## The title line: `words` and the ✕.
func _head(stack: Control, words: String, f: float) -> void:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", roundi(12 * f))
	var title := BonStyle.label(words, 34, BonStyle.INK, f, 700, HORIZONTAL_ALIGNMENT_LEFT)
	title.name = "Title"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(title)
	var leave := _button("", "minor", "close", f, func() -> void: close_requested.emit(), 76.0)
	leave.name = "Close"
	leave.custom_minimum_size.x = leave.custom_minimum_size.y
	row.add_child(leave)
	stack.add_child(row)

func _space(stack: Control) -> void:
	var space := Control.new()
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(space)

func _row(stack: Control, f: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", roundi(18 * f))
	stack.add_child(row)
	return row

func _list(stack: Control, f: float) -> void:
	_head(stack, UiText.t("lessons.title"), f)
	stack.add_child(_text(UiText.t("lessons.hint"), 22, BonStyle.INK_SOFT, 600, HORIZONTAL_ALIGNMENT_LEFT))
	var lessons = Lessons.shared()
	var grid := GridContainer.new()
	grid.name = "Lessons"
	grid.columns = 2
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", roundi(16 * f))
	grid.add_theme_constant_override("v_separation", roundi(14 * f))
	stack.add_child(grid)
	var number := 0
	for entry in lessons.list():
		number += 1
		var id := str(entry.id)
		var is_next: bool = id == lessons.next_id() and not lessons.done(id)
		var tile := _button("%d. %s" % [number, Lessons.native(entry.title)], "primary" if is_next else "minor",
				"check" if lessons.done(id) else "", f, open_lesson.bind(id), 300.0)
		tile.name = "Lesson " + id
		tile.add_theme_font_size_override("font_size", roundi(24 * BonStyle.text_factor(f)))
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.size_flags_vertical = Control.SIZE_EXPAND_FILL
		grid.add_child(tile)

func _card(stack: Control, f: float) -> void:
	var lesson: Dictionary = Lessons.shared().lesson(lesson_id)
	_head(stack, Lessons.native(lesson.title), f)
	stack.add_child(_text(Lessons.native(lesson.explain), 25, BonStyle.INK, 600, HORIZONTAL_ALIGNMENT_LEFT))
	_space(stack)
	var examples := VBoxContainer.new()
	examples.name = "Examples"
	examples.mouse_filter = Control.MOUSE_FILTER_IGNORE
	examples.add_theme_constant_override("separation", roundi(8 * f))
	for example in lesson.examples:
		var row := _row(examples, f)
		row.add_child(_text(str(example.text), 28, BonStyle.TERM, 700, HORIZONTAL_ALIGNMENT_RIGHT))
		row.add_child(_text(Lessons.native(example.meaning), 22, BonStyle.INK_SOFT, 600, HORIZONTAL_ALIGNMENT_LEFT))
	stack.add_child(examples)
	_space(stack)
	var buttons := _row(stack, f)
	var all := _button(UiText.t("lessons.all"), "back", "arrow_left", f, open_list)
	all.name = "All lessons"
	buttons.add_child(all)
	var go := _button(UiText.t("lessons.start"), "primary", "arrow_right", f, start_round)
	go.name = "Start"
	buttons.add_child(go)

func _question(stack: Control, f: float) -> void:
	var asked := question()
	_head(stack, "%s   %d / %d" % [Lessons.native(Lessons.shared().lesson(lesson_id).title), at + 1, queue.size()], f)
	_space(stack)
	var answered := given != ""
	var right := given == str(asked.answer)
	var sentence := _text(Lessons.filled(asked) if answered else str(asked.text), 38, BonStyle.GREEN_TEXT if answered else BonStyle.INK, 700)
	sentence.name = "Sentence"
	stack.add_child(sentence)
	stack.add_child(_text(Lessons.native(asked.meaning), 24, BonStyle.INK_SOFT))
	_space(stack)
	# The line under the sentence keeps its place, so nothing jumps when the answer comes.
	var line := ""
	if answered:
		line = UiText.t("lessons.right") if right else UiText.t("lessons.wrong") + " " + Lessons.native(asked.explain)
	var verdict := _text(line, 24, BonStyle.GREEN_TEXT if right else BonStyle.INK, 700)
	verdict.name = "Verdict"
	stack.add_child(verdict)
	var row := _row(stack, f)
	for choice in asked.choices:
		var kind := "minor"
		if answered and str(choice) == str(asked.answer):
			kind = "primary"
		elif answered and str(choice) == given:
			kind = "danger"
		var button := _button(str(choice), kind, "", f, answer.bind(str(choice)), 230.0)
		button.name = "Answer " + str(choice)
		button.add_theme_font_size_override("font_size", roundi(30 * BonStyle.text_factor(f)))
		row.add_child(button)
		answers[str(choice)] = button
	_space(stack)
	var buttons := _row(stack, f)
	var next := _button(UiText.t("lessons.next"), "primary", "arrow_right", f, next_question)
	next.name = "Next"
	# Always there, so the card keeps its height; shown after a miss (a right answer goes on by itself).
	next.modulate.a = 1.0 if answered and not right else 0.0
	next.disabled = not answered or right
	buttons.add_child(next)

func _done(stack: Control, f: float) -> void:
	_head(stack, Lessons.native(Lessons.shared().lesson(lesson_id).title), f)
	_space(stack)
	stack.add_child(BonStyle.title(UiText.t("lessons.done"), f, 46.0))
	_space(stack)
	var buttons := _row(stack, f)
	var following: String = Lessons.shared().after(lesson_id)
	var all := _button(UiText.t("lessons.all"), "back" if following != "" else "primary", "arrow_left", f, open_list)
	all.name = "All lessons"
	buttons.add_child(all)
	if following != "":
		var next := _button(UiText.t("lessons.next_lesson"), "primary", "arrow_right", f, open_lesson.bind(following), 300.0)
		next.name = "Next lesson"
		buttons.add_child(next)
