extends Control
## The welcome tutorial's part list (23 Dec 2026, user: "give the tutorial clear parts"; guide:
## docs/guides/ARCHITECTURE_REVIEW_PART1.md#the-four-parts): one small card with every part of
## data/tutorial.json, its name and its one goal, a tick on the finished ones and a blue edge on the
## one that is on now or comes next. Four uses (`mode`), each with its own title and buttons:
##   now     the pill beside Skip was pressed while a part plays: Keep going
##   break   a part has just ended: Keep going, or Stop for now (with where to go on later)
##   offer   a player who stopped comes back, or presses Settings' "Go on with the tour": Keep
##           going, Not now
##   end     the last part has ended, everything ticked: Explore
## show_parts() opens it and `answered` gives GO, STOP, LATER or DONE; Esc gives the answer that
## changes least (ESCAPE). It only shows what it is given: tutorial.gd and app.gd act on it.
## Empty until it is opened; minigame_wiring.gd PANELS locks the player and wires Esc.
const BonStyle := preload("res://scripts/ui/bon_style.gd")
const UiText := preload("res://scripts/language/ui_text.gd")

signal close_requested
signal answered(id: String)

const GO := "go"
const STOP := "stop"
const LATER := "later"
const DONE := "done"
const ESCAPE := {"now": GO, "break": GO, "offer": LATER, "end": DONE}
## Each mode's buttons: answer -> phrase, kind and icon (the main one on the right).
const BUTTONS := {
	"now": [[GO, "tutorial.parts_go", "primary", "play"]],
	"break": [[STOP, "tutorial.parts_stop", "minor", ""], [GO, "tutorial.parts_go", "primary", "play"]],
	"offer": [[LATER, "common.reply_no", "minor", ""], [GO, "tutorial.parts_go", "primary", "play"]],
	"end": [[DONE, "tutorial.parts_explore", "primary", "play"]],
}
const WIDTH := 660.0

var mode := ""
## The parts ({"name", "goal"} phrase ids) and how many of them are finished.
var parts: Array = []
var done := 0
var card: PanelContainer
## The rows and buttons on screen (for checks): by part index, by answer.
var rows: Array = []
var buttons: Dictionary = {}

func setup() -> void:
	name = "TourPartsPanel"
	visible = false
	theme = BonStyle.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	close_requested.connect(func() -> void: _answer(str(ESCAPE.get(mode, GO))))
	get_viewport().size_changed.connect(refresh_display)

## Opens the list of `acts` (data/tutorial.json) with the first `finished` ticked.
func show_parts(acts: Array, finished: int, new_mode: String) -> void:
	parts = acts
	done = finished
	mode = new_mode
	if not visible:
		get_parent().move_child(self, -1)
		visible = true
	_build()

func close() -> void:
	visible = false
	mode = ""
	rows.clear()
	buttons.clear()
	if card != null:
		card.queue_free()
		card = null

func refresh_display() -> void:
	if visible:
		_build()

func _answer(id: String) -> void:
	if not visible:
		return
	close()
	answered.emit(id)

func heading() -> String:
	match mode:
		"break":
			return UiText.t("tutorial.parts_done", {"n": done})
		"offer":
			return UiText.t("tutorial.parts_offer")
		"end":
			return UiText.t("tutorial.parts_all", {"total": parts.size()})
	return UiText.t("tutorial.progress", {"n": done + 1, "total": parts.size()})

func _build() -> void:
	if card != null:
		card.queue_free()
	rows.clear()
	buttons.clear()
	var view: Vector2 = get_viewport().get_visible_rect().size
	var f := BonStyle.factor(view)
	# Text that must be read keeps its smallest size on a phone.
	var t := BonStyle.text_factor(f)
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", roundi(12 * f))
	var title := BonStyle.label(heading(), 34, BonStyle.INK, t)
	title.name = "Title"
	stack.add_child(title)
	for i in parts.size():
		var row := _row(i, f, t)
		rows.append(row)
		stack.add_child(row)
	if mode == "break":
		var note := BonStyle.label(UiText.t("tutorial.parts_later"), 20, BonStyle.INK_SOFT, t, 600)
		note.name = "Later"
		stack.add_child(note)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", roundi(20 * f))
	stack.add_child(line)
	for spec in BUTTONS.get(mode, []):
		var button := BonStyle.button(UiText.t(spec[1]), spec[2], spec[3], f, 28.0, Vector2(250, 72))
		button.name = "Answer " + str(spec[0])
		button.add_theme_font_size_override("font_size", roundi(27 * t))
		button.custom_minimum_size.y = maxf(button.custom_minimum_size.y, BonStyle.css(BonStyle.TOUCH_PX))
		button.pressed.connect(_answer.bind(str(spec[0])))
		buttons[spec[0]] = button
		line.add_child(button)
	card = BonStyle.card(stack, f, false)
	BonStyle.rescale_card(card, f, 28.0, 28.0)
	card.name = "Parts card"
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.custom_minimum_size.x = minf(WIDTH * t, view.x - 24.0)
	add_child(card)
	_place.call_deferred()

func _place() -> void:
	if card == null or not is_instance_valid(card):
		return
	card.size = card.get_combined_minimum_size()
	card.position = ((get_viewport().get_visible_rect().size - card.size) * 0.5).max(Vector2.ZERO)

## One part: its tick (or number), its name and its goal.
func _row(index: int, f: float, t: float) -> PanelContainer:
	var finished := index < done
	var current := index == done and mode != "end"
	var row := PanelContainer.new()
	row.name = "Part %d" % (index + 1)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_meta("state", "done" if finished else ("current" if current else "later"))
	var look: StyleBox = BonStyle.box("pill_on" if finished else ("explore_on" if current else "pill"), f)
	look.content_margin_left = 18 * f
	look.content_margin_right = 18 * f
	look.content_margin_top = 7 * f
	look.content_margin_bottom = 8 * f
	look.set("radius", 24.0 * f)
	row.add_theme_stylebox_override("panel", look)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", roundi(16 * f))
	row.add_child(line)
	var mark := Vector2(42, 42) * t
	if finished:
		var tick := TextureRect.new()
		tick.name = "Tick"
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tick.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tick.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tick.texture = BonStyle.icon_texture("check_badge", 96)
		tick.custom_minimum_size = mark
		line.add_child(tick)
	else:
		var number := BonStyle.label(str(index + 1), 28, BonStyle.INK if current else BonStyle.INK_SOFT, t)
		number.name = "Number"
		number.custom_minimum_size = mark
		line.add_child(number)
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 0)
	line.add_child(words)
	for entry in [["name", 25, BonStyle.INK, 700], ["goal", 20, BonStyle.INK_SOFT, 600]]:
		var text := BonStyle.label(UiText.t(str(parts[index].get(entry[0], ""))), entry[1], entry[2], t, entry[3], HORIZONTAL_ALIGNMENT_LEFT)
		text.name = str(entry[0]).capitalize()
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(text)
	return row
