extends Control
## The "customer order" UI: a clerk dialogue box (80% of the screen width, about 27% of
## its height, bottom centre), the order list and cart (a see-through card top right since 13 Nov 2026; the supermarket
## opens it together with the clerk's order line since 14 Nov 2026) and a quit prompt. It only draws what the session gives it and
## emits signals; it knows nothing about orders or words. Text arrives as
## {"foreign": ..., "native": ...} lines; the "show translation" toggle reveals the
## native line. Order and cart rows whose key is a supermarket product show its picture
## (product_pictures.gd, 8 Nov 2026; docs/guides/TOWN_DESIGN_BRIEF.md, customer order minigame).
##
## Every button has focus_mode NONE so Space (jump) never presses a focused button.
##
## Shared by every NPC (4 Nov 2026 standard, docs/guides/ARCHITECTURE_REVIEW_PART1.md#shared-dialogue-popups-and-settings--4-november-2026):
## the speaker on the left, the translate bubble and ✕ top right, choices centred with an
## optional icon ({"id", "label", "icon"}; names in scripts/ui/ui_icons.gd). What each line
## shows follows the Display Mode (GameSettings.view()).
##
## `compact` (set_compact()): a smaller dialogue box low at the bottom centre with smaller text
## and the same button sizes, for minigames that must keep the scene in view (the Grammar
## Classroom turns it on for a class and off at clean-up). Off, nothing changes.
##
## Words to learn inside a line (user, 14 Nov 2026): a line's optional "terms"
## ([{"text", "gloss", "show"?}], Lexicon.native_line()) are words in the language being learned;
## the box colours them (TERM) and a tap or click on one shows its native meaning after it
## ("(= apple)", phrase common.term_meaning), again to hide it; the translate button shows every
## meaning, and a term with "show" always does (an amount and its digits). No hover needed.
##
## One language toggle (user, 17 Nov 2026): the box has no translate bubble of its own any more;
## holding the HUD's EN button (or L), GameSettings.peeking, shows every open card (dialogue,
## cart, quit prompt) in the native language, and letting go shows the language being learned
## again. The bubbles still exist (sessions set show_native) but stay hidden.
##
## UI art style (user, 18 Nov 2026; docs/guides/UI_STYLE.md, mockup
## design-references/ui/dialogue-box.webp): the dialogue box and the quit card are cream
## (BonStyle "dialogue": white rim, soft shadow; since 24 Nov 2026 no tail (it used to point up to
## the speaker), the speaker's name sits in a blue pill INSIDE the box's top left, lines are dark
## teal Fredoka, and every button is a BonStyle pill (first choice green, others cream, Leave
## coral, ✕ a cream circle). The cart card keeps its dark glass until phase 2 of the restyle.
##
## Readable on a phone (user, 15 Dec 2026; docs/evidence/dialogue-readability-20261215/): every
## size here is a design size times BonStyle.text_factor(), which never drops under 0.64 per CSS
## pixel, so the line is at least 20 CSS px on a phone (it was 15.7, the translation 12.7). The
## translation under a line (EN held) is the SAME size and colour as the line, marked by the
## language badge and a thin rule. The box grows upward with its text up to MAX_SHARE of the
## screen. When the line and its translation do not fit together, holding EN shows the
## translation alone; when one language alone does not fit, the line is split into pages
## (◀ / ▶ "1/2", the answer buttons on the last page). Text is never shrunk or clipped. Buttons
## are never under BonStyle.TOUCH_PX CSS px tall. A timed line waits while EN is held.
const GameSettings := preload("res://scripts/core/game_settings.gd")
const PinyinText := preload("res://scripts/ui/pinyin_text.gd")
const UiIcons := preload("res://scripts/ui/ui_icons.gd")
const TranslateButton := preload("res://scripts/ui/translate_button.gd")
const PracticeLog := preload("res://scripts/learning/practice_log.gd")
const ProductPictures := preload("res://scripts/ui/product_pictures.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")
const BonStyle := preload("res://scripts/ui/bon_style.gd")

signal choice_pressed(id: String)
signal dialogue_closed
signal done_pressed
signal remove_pressed(key: String)
signal quit_requested
signal quit_answered(leave: bool)

# The order list and cart (UI art style, 18 Nov 2026): soft blue card, dark teal text.
const FILL := BonStyle.SKY
const EDGE := BonStyle.RIM
const GOLD := BonStyle.INK
const DIM := BonStyle.INK_SOFT
const TOAST := BonStyle.TERM
## A shopping list row that is done (its check and text).
const DONE := Color("3f9a35")
## Words in the language being learned inside a line (see the top comment).
const TERM := BonStyle.TERM
## Dialogue box and quit card text (cream cards, UI_STYLE.md).
const LINE := BonStyle.INK
const LINE_SOFT := BonStyle.INK_SOFT
## The order list and cart (user, 13 Nov 2026: smaller, see-through, modern): a glass card in the
## top right [left, top, right, bottom] of the screen (was 0.56, 0.10, 0.98, 0.90). Since 14 Nov
## 2026 the bottom is unused: the card fits its content, hanging from the top (_fit_cards()).
const CART_RECT := [0.70, 0.18, 0.98, 0.64]
const CART_FILL := Color(0.875, 0.953, 0.957, 0.96)
const CART_EDGE := BonStyle.RIM

var show_native := false
## {"foreign", "native"} text of common.show_translation, set by the sessions (kept for
## them; the translate button itself shows the native language's badge).
var translate_text: Dictionary = {"foreign": "", "native": ""}

var dialogue_card: PanelContainer
## The dialogue box's ✕ and the cart's quit ✕, and whether they show (the welcome tutorial turns
## them off, user 18 Nov 2026: its lines move on by themselves and its list stays until paid).
var dialogue_close: Button
var closable := true:
	set(on):
		closable = on
		if dialogue_close != null:
			dialogue_close.visible = on
		if cart_quit_button != null:
			cart_quit_button.visible = on
## The dialogue box's small tail pointing up to the speaker: off everywhere since 24 Nov 2026
## (user: "remove the triangle in dialogue boxes, all"; the tutorial had it off since 20 Nov).
var tail := false:
	set(on):
		if tail != on:
			tail = on
			if dialogue_card != null:
				_rescale()
## The speaker's blue name pill and its name.
var speaker_tag: PanelContainer
var speaker_label: Label
## The level and best stars beside the speaker's pill while an NPC offers its game (progression,
## game_progress.gd, 18 Nov 2026; minigame_host.gd show_level()). Every new line hides it.
var level_badge: PanelContainer
var level_label: Label
var level_stars: HBoxContainer
## The line itself (rich text: coloured terms, see the top comment).
var foreign_label: RichTextLabel
## Rich text like the line, so both wrap with the same line height (plain text, no BBCode).
var native_label: RichTextLabel
## The translation's row: the native language's badge (EN, ES, 中) and native_label, under a
## thin rule (15 Dec 2026).
var native_row: HBoxContainer
var native_badge: PanelContainer
var native_badge_label: Label
var native_rule: HSeparator
## Pinyin under the foreign line when Chinese is the foreign language (GameSettings.reading()).
var reading_label: Label
## The answer buttons; they wrap onto a second row when they do not fit the card (21 Nov 2026:
## the bank teller's three account-screen choices in Spanish).
var choice_row: HFlowContainer
var translate_button: Button
var cart_card: PanelContainer
var list_title: Label
var cart_title: Label
var needed_box: VBoxContainer
var cart_box: VBoxContainer
var toast_label: Label
## The line between the list and the cart (hidden with the list).
var _list_rule: HSeparator
var done_button: Button
var cart_translate_button: Button
## The cart's (large) ✕: asks to quit the order.
var cart_quit_button: Button
var quit_card: PanelContainer
var quit_label: Label
var quit_native: Label
var quit_yes: Button
var quit_no: Button
## Draws and keeps the product pictures of the order and cart rows.
var pictures: Node

var _line: Dictionary = {}
var _choices: Array = []
var _speaker: Dictionary = {}
var _cart: Dictionary = {}
var _quit: Dictionary = {}
var _auto_close := 0.0
## A timed line's seconds as asked (each page of a paged line gets them).
var _auto_seconds := 0.0
## The line on screen as pages of {"main", "other"} text (one page unless it is too long for
## the box), the page shown, and whether the pages hold the translation alone (see _plan()).
var _pages: Array = [{"main": "", "other": ""}]
var _page := 0
var _swap := false
## How many steps tighter than its estimate the plan must be (_check_fit()).
var _tight := 0
## Term indexes of the current line whose meaning a tap opened.
var _open_terms: Dictionary = {}
## A line without choices closes itself once the player walks WALK_OFF metres from where it was
## shown, when no minigame is running (user, 8 Nov 2026: the goodbye after a game should not
## need a tap). `walker` is the player (minigame_wiring.gd).
const WALK_OFF := 3.0
const Board := preload("res://scripts/learning/activity_board.gd")
var walker: Node3D
var _shown_at := Vector3.ZERO
var _toast_time := 0.0
var _toast_line: Dictionary = {}
## Compact dialogue box (see the top comment).
var compact := false

## Dialogue box rectangles as screen fractions [left, top, right, bottom]: the top is the
## minimum height, the box grows upward for long text.
## (8 Nov 2026: narrower and lower than the 4 Nov box, so the talk camera's face shot stays
## clear; see npc_presence.gd.)
const DIALOGUE_RECT := [0.16, 0.76, 0.84, 0.975]
const COMPACT_RECT := [0.25, 0.83, 0.75, 0.985]
## Text size of the compact box's lines relative to the normal box (buttons keep their size);
## never under BonStyle.TEXT_FLOOR (on a phone the compact box has the normal text size).
const COMPACT_TEXT := 0.72
## The tallest the dialogue box grows, as a share of the screen height (15 Dec 2026). More text
## than that: the translation alone while EN is held, then pages (see the top comment).
const MAX_SHARE := 0.84
## No fitting on a screen lower than this (headless checks have a 64 x 64 viewport).
const FIT_MIN_SCREEN := 240.0
const MAX_PAGES := 8
## Where a long line may be split, best first: after a sentence, after a clause, at a space.
const SENTENCE_ENDS := ".!?…。！？"
const CLAUSE_ENDS := ",;:，、；："

## The layout was designed at this window height; fonts, buttons and the quit card
## scale with the window so the text stays in proportion to the (proportional) boxes.
const DESIGN_HEIGHT := 800.0

func _init() -> void:
	name = "Customer order UI"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_right = 1.0
	anchor_bottom = 1.0
	_build_dialogue()
	_build_cart()
	_build_quit()
	pictures = ProductPictures.new()
	add_child(pictures)
	# A picture drawn after its row was built: rebuild the rows to show it.
	pictures.finished.connect(func(_key: String, _texture: Texture2D) -> void:
		if cart_card.visible:
			_refresh_cart())
	# Draw order: cart, then the dialogue box (an NPC can speak while the cart is open, e.g.
	# "finish the other task first"), then the quit question on top.
	move_child(cart_card, 0)
	resized.connect(_rescale)

func _ready() -> void:
	get_viewport().size_changed.connect(func() -> void:
		_rescale()
		_replan())
	GameSettings.shared().peek_changed.connect(_on_peek)
	_rescale()

## The HUD's EN button (hold) or L: the open cards switch language while it is held. A peek at a
## shown line counts as its translation seen (practice_log.gd), as the bubble's press did.
func _on_peek() -> void:
	show_native = GameSettings.shared().peeking
	_tight = 0
	refresh_display()
	if show_native and (dialogue_card.visible or cart_card.visible):
		PracticeLog.shared().translation_shown.emit("")
	if _auto_close > 0.0:
		_auto_close = maxf(_auto_close, 6.0)

## The box or the screen changed size: the line on screen is fitted again.
func _replan() -> void:
	_tight = 0
	if dialogue_card.visible:
		_refresh_dialogue()

## Sets every font size and minimum size from the sizes recorded at design height.
func _rescale() -> void:
	# The floors are per CSS pixel (BonStyle.factor()); text_factor() keeps the lines readable.
	var density: float = BonStyle.density()
	var factor: float = BonStyle.text_factor(clampf(get_viewport_rect().size.y / DESIGN_HEIGHT, 0.6 * density, 3.0 * density))
	_factor = factor
	_scale_node(self, factor)
	if compact:
		var small: float = BonStyle.text_factor(factor * COMPACT_TEXT)
		for label in [speaker_label, foreign_label, reading_label, native_label, native_badge_label]:
			_size_font(label, roundi(int(label.get_meta("base_font")) * small))
	var margin := 20.0 * factor * (0.6 if compact else 1.0)
	dialogue_card.add_theme_stylebox_override("panel", _cream_box(factor, margin, tail))
	quit_card.add_theme_stylebox_override("panel", _cream_box(factor, 22.0 * factor, false))
	var glass: StyleBoxFlat = BonStyle.lift(BonStyle.flat(CART_FILL, roundi(26 * factor), roundi(5 * factor), false, CART_EDGE), 16.0 * factor, 4.0 * factor, 0.25)
	glass.set_content_margin_all(14.0 * factor)
	cart_card.add_theme_stylebox_override("panel", glass)
	native_badge.add_theme_stylebox_override("panel", _level_box(factor))
	speaker_tag.add_theme_stylebox_override("panel", _tag_box(factor))
	level_badge.add_theme_stylebox_override("panel", _level_box(factor))
	for button in [translate_button, cart_translate_button]:
		button.refresh(show_native, factor)
		button.tooltip_text = str(translate_text.get("native", ""))
		# One toggle: the HUD's EN button (17 Nov 2026).
		button.visible = false
	_fit_cards.call_deferred()
	# Wrapped labels report their height for the width they had BEFORE this layout, so the
	# cards are measured again once the new width has settled.
	_refit_next_frame()

var _factor := 1.0

func _refit_next_frame() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	_fit_cards()
	_check_fit()

## The dialogue and cart cards are placed by hand (their anchors are all 0): anchored
## rectangles plus hand-set sizes fought each other when the window settled at start-up and
## stretched the dialogue box over most of the screen (fixed 4 Nov 2026).
func _fit_cards() -> void:
	var screen := get_viewport_rect().size
	var box: Array = _box_rect()
	# The cart is as tall as its rows (no scroll bar since 14 Nov 2026): it hangs from
	# CART_RECT's top and only moves up when it would run off the bottom of the screen.
	var cart_width := screen.x * (float(CART_RECT[2]) - float(CART_RECT[0]))
	cart_card.size = Vector2(cart_width, 0.0)
	var cart_height := cart_card.get_combined_minimum_size().y
	cart_card.position = Vector2(screen.x * float(CART_RECT[0]), maxf(8.0, minf(screen.y * float(CART_RECT[1]), screen.y - 8.0 - cart_height)))
	cart_card.size = Vector2(cart_width, cart_height)
	for spec in [[dialogue_card] + box]:
		var card: Control = spec[0]
		var width := screen.x * (float(spec[3]) - float(spec[1]))
		card.size = Vector2(width, 0.0)   # let it shrink to its text first
		# Long text makes the card taller than its share of the screen: it grows upward
		# from the anchored bottom edge so the buttons stay on screen.
		var height := maxf(screen.y * (float(spec[4]) - float(spec[2])), card.get_combined_minimum_size().y)
		card.position = Vector2(screen.x * float(spec[1]), screen.y * float(spec[4]) - height)
		card.size = Vector2(width, height)

## The dialogue box's rectangle now. Where the text floor makes the compact box's text as large
## as the normal box's (a phone), the compact box is as wide as the normal one, so it stays low.
func _box_rect() -> Array:
	if not compact:
		return DIALOGUE_RECT
	if BonStyle.text_factor(_factor * COMPACT_TEXT) > _factor * COMPACT_TEXT + 0.001:
		return [DIALOGUE_RECT[0], COMPACT_RECT[1], DIALOGUE_RECT[2], COMPACT_RECT[3]]
	return COMPACT_RECT

## After the layout settled: when the box is still taller than its share of the screen (the
## plan's estimate was short), plan again one step tighter. Wrapped text reports a stale, taller
## height for a few frames after its width changes, so the box must be too tall on SETTLE_CHECKS
## frames in a row before the plan is tightened.
const SETTLE_CHECKS := 4
var _fit_run := 0
func _check_fit(seen := 0, run := -1) -> void:
	# Only the newest check goes on (every rescale starts one).
	if seen == 0:
		_fit_run += 1
		run = _fit_run
	elif run != _fit_run:
		return
	var screen := get_viewport_rect().size
	if not dialogue_card.visible or screen.y < FIT_MIN_SCREEN or _tight >= MAX_PAGES + 1:
		return
	if dialogue_card.get_combined_minimum_size().y <= screen.y * MAX_SHARE + 1.0:
		return
	if seen >= SETTLE_CHECKS:
		_tight += 1
		_refresh_dialogue()
		return
	var line := _line
	var page := _page
	await get_tree().process_frame
	if is_inside_tree() and is_same(line, _line) and page == _page:
		_fit_cards()
		_check_fit(seen + 1, run)

func _scale_node(node: Node, factor: float) -> void:
	if node.has_meta("button_kind") and node is Button:
		_style_button(node as Button, str(node.get_meta("button_kind")), factor)
	if node.has_meta("base_font"):
		_size_font(node, roundi(int(node.get_meta("base_font")) * factor))
	if node.has_meta("base_min") and node is Control:
		var least: Vector2 = (node.get_meta("base_min") as Vector2) * factor
		# A finger-sized target on any screen: no button is lower than TOUCH_PX CSS px, and an
		# icon-only button (✕) is not narrower either.
		if node is Button:
			var touch: float = BonStyle.css(BonStyle.TOUCH_PX)
			least.y = maxf(least.y, touch)
			if (node as Button).text == "":
				least.x = maxf(least.x, touch)
		(node as Control).custom_minimum_size = least
	if node.has_meta("base_icon") and node is Button:
		(node as Button).add_theme_constant_override("icon_max_width", roundi(float(node.get_meta("base_icon")) * factor))
	if node.has_meta("base_seps"):
		var seps: Dictionary = node.get_meta("base_seps")
		for key in seps:
			(node as Control).add_theme_constant_override(key, roundi(float(seps[key]) * factor))
	for child in node.get_children():
		_scale_node(child, factor)

func _font(node: Control, size: int) -> void:
	node.set_meta("base_font", size)
	_size_font(node, size)

## A label's or rich text's font size, with a little air between wrapped lines.
func _size_font(node: Node, size: int) -> void:
	if node is RichTextLabel:
		for key in ["normal_font_size", "bold_font_size"]:
			node.add_theme_font_size_override(key, size)
		node.add_theme_constant_override("line_separation", roundi(size * LINE_AIR))
	else:
		node.add_theme_font_size_override("font_size", size)
		if node is Label:
			node.add_theme_constant_override("line_spacing", roundi(size * LINE_AIR))

## Extra space between wrapped lines, as a share of the font size.
const LINE_AIR := 0.12

## A container's spacing (theme constant `key`) at design size; it scales with the window.
func _sep(node: Control, key: String, value: float) -> void:
	var seps: Dictionary = node.get_meta("base_seps", {})
	seps[key] = value
	node.set_meta("base_seps", seps)
	node.add_theme_constant_override(key, roundi(value * _factor))

func _min(node: Control, size: Vector2) -> void:
	node.set_meta("base_min", size)
	node.custom_minimum_size = size

func _card(width: float) -> PanelContainer:
	var card := PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	# Its box comes from BonStyle in _rescale() (cream for the dialogue box and the quit card, the
	# soft blue glass for the cart), sized with the window.
	if width > 0.0:
		_min(card, Vector2(width, 0))
	card.visible = false
	add_child(card)
	return card

## The cream dialogue box / quit card at `factor` (BonStyle "dialogue"), `with_tail`: its tail pointing up.
func _cream_box(factor: float, margin: float, with_tail: bool) -> StyleBox:
	var look = BonStyle.box("dialogue", factor)
	look.set_content_margin_all(margin)
	look.content_margin_left = margin * 1.4
	look.content_margin_right = margin * 1.1
	if with_tail:
		look.tail = 34.0 * factor
		look.tail_at = 0.5
	return look

## The level badge: a pale pill beside the speaker's.
func _level_box(factor: float) -> StyleBox:
	var look := BonStyle.flat(BonStyle.SKY_TOP, roundi(16 * factor), roundi(3 * factor), false)
	look.content_margin_left = 12.0 * factor
	look.content_margin_right = 12.0 * factor
	look.content_margin_top = 2.0 * factor
	look.content_margin_bottom = 3.0 * factor
	return look

## Shows the level badge (`text`: "Level 2", `earned`: best stars at it) on the line on screen.
func show_level(text: String, earned: int) -> void:
	level_label.text = text
	for i in level_stars.get_child_count():
		(level_stars.get_child(i) as TextureRect).texture = BonStyle.icon_texture("star_on" if i < earned else "star_off", 96)
	level_badge.visible = dialogue_card.visible

## The speaker's blue name pill (inside the box, user 18 Nov 2026).
func _tag_box(factor: float) -> StyleBox:
	var look = BonStyle.box("tag", factor)
	look.content_margin_left = 16.0 * factor
	look.content_margin_right = 16.0 * factor
	look.content_margin_top = 3.0 * factor
	look.content_margin_bottom = 5.0 * factor
	return look

func _label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	BonStyle.use_font(label, 600)
	_font(label, font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label

func _button(text: String, kind: String = "secondary") -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	_font(button, 24)
	_min(button, Vector2(0, 46))
	button.set_meta("button_kind", kind)
	_style_button(button, kind, 1.0)
	return button

## Button looks (UI art style, 18 Nov 2026; were teal / dark blue since 8 Nov 2026): "primary"
## (the first choice, Stay, Done) a green pill, "secondary" a cream pill, "leave" (the quit card's
## Leave) coral, "quiet" (✕) a small cream circle. BonStyle draws them.
const BUTTON_KINDS := {"primary": "primary", "secondary": "minor", "leave": "danger", "quiet": "quiet", "soft": "soft_quiet"}

## BonStyle's pill for every state. With an icon, the side padding is wide enough that the icon
## and the words, as one group, sit in the middle of a button wider than its contents.
func _style_button(button: Button, kind: String, factor: float) -> void:
	BonStyle.style_button(button, str(BUTTON_KINDS.get(kind, "minor")), factor, float(button.get_meta("base_font", 24)))
	var pad := 22.0 * factor if button.text != "" else 8.0 * factor
	if button.text != "" and button.has_meta("base_min"):
		var font := button.get_theme_font("font")
		var font_size := roundi(float(button.get_meta("base_font", 24)) * factor)
		var text_width := 0.0
		for line in button.text.split("\n"):
			text_width = maxf(text_width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
		var group := text_width
		if button.icon != null:
			group += float(button.get_meta("base_icon", 28)) * factor + roundf(10.0 * factor)   # h_separation (_set_icon)
		pad = maxf(pad, ((button.get_meta("base_min") as Vector2).x * factor - group) * 0.5)
	button.set_meta("bon_pad", pad)   # BonStyle.center_contents() keeps this padding
	for state in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		var look := button.get_theme_stylebox(state)
		look.content_margin_left = pad
		look.content_margin_right = pad
		look.content_margin_top = 6.0 * factor
		look.content_margin_bottom = 8.0 * factor
	button.add_theme_constant_override("h_separation", roundi(10.0 * factor))
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER

func _build_dialogue() -> void:
	dialogue_card = _card(0)
	var stack := VBoxContainer.new()
	_sep(stack, "separation", 10)
	dialogue_card.add_child(stack)
	var top := HBoxContainer.new()
	_sep(top, "separation", 8)
	stack.add_child(top)
	# The speaker's name on a small tag at the top left.
	var tag := PanelContainer.new()
	speaker_tag = tag
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tag.add_theme_stylebox_override("panel", _tag_box(1.0))
	top.add_child(tag)
	speaker_label = _label(24, Color.WHITE)
	BonStyle.use_font(speaker_label, 700)
	speaker_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	tag.add_child(speaker_label)
	level_badge = PanelContainer.new()
	level_badge.name = "LevelBadge"
	level_badge.visible = false
	level_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	level_badge.add_theme_stylebox_override("panel", _level_box(1.0))
	top.add_child(level_badge)
	var level_line := HBoxContainer.new()
	level_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sep(level_line, "separation", 8)
	level_badge.add_child(level_line)
	level_label = _label(20, BonStyle.INK)
	BonStyle.use_font(level_label, 700)
	level_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	level_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	level_line.add_child(level_label)
	level_stars = BonStyle.stars(0, 22.0)
	for star in level_stars.get_children():
		star.set_meta("base_min", Vector2(22, 22))
	level_line.add_child(level_stars)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	translate_button = TranslateButton.new()
	translate_button.follows_peek = false   # _on_peek() follows the HUD's EN itself
	translate_button.pressed.connect(toggle_translation)
	top.add_child(translate_button)
	dialogue_close = _icon_button("close")
	dialogue_close.pressed.connect(func() -> void: dialogue_closed.emit())
	top.add_child(dialogue_close)
	foreign_label = RichTextLabel.new()
	foreign_label.bbcode_enabled = true
	foreign_label.fit_content = true
	foreign_label.scroll_active = false
	foreign_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foreign_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foreign_label.add_theme_color_override("default_color", LINE)
	BonStyle.use_font(foreign_label, 600)
	# PASS: a tap on a term is taken (meta_clicked); any other tap goes on to the card.
	foreign_label.mouse_filter = Control.MOUSE_FILTER_PASS
	foreign_label.meta_clicked.connect(_on_term_tapped)
	_font(foreign_label, 32)
	stack.add_child(foreign_label)
	reading_label = PinyinText.style(_label(24, LINE_SOFT))
	stack.add_child(reading_label)
	# The translation (EN held): the same size and colour as the line (user, 15 Dec 2026; it
	# was a smaller, paler line), told apart by the rule above it and the language badge.
	native_rule = _rule()
	stack.add_child(native_rule)
	native_row = HBoxContainer.new()
	native_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sep(native_row, "separation", 12)
	stack.add_child(native_row)
	native_badge = PanelContainer.new()
	native_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	native_badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	native_badge.add_theme_stylebox_override("panel", _level_box(1.0))
	native_row.add_child(native_badge)
	native_badge_label = _label(22, BonStyle.BLUE_BOTTOM)
	BonStyle.use_font(native_badge_label, 700)
	native_badge_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	native_badge.add_child(native_badge_label)
	native_label = RichTextLabel.new()
	native_label.bbcode_enabled = false
	native_label.fit_content = true
	native_label.scroll_active = false
	native_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	native_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	native_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	native_label.add_theme_color_override("default_color", LINE)
	BonStyle.use_font(native_label, 600)
	_font(native_label, 32)
	native_row.add_child(native_label)
	choice_row = HFlowContainer.new()
	choice_row.alignment = FlowContainer.ALIGNMENT_CENTER
	_sep(choice_row, "h_separation", 18)
	_sep(choice_row, "v_separation", 12)
	stack.add_child(choice_row)

## A thin rule between two parts of a card.
func _rule() -> HSeparator:
	var rule := HSeparator.new()
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var line_style := StyleBoxLine.new()
	line_style.color = Color(BonStyle.INK_SOFT, 0.3)
	line_style.thickness = 1
	rule.add_theme_stylebox_override("separator", line_style)
	return rule

## The ✕ of every card: the shared close icon.
func _icon_button(icon: String) -> Button:
	var button := _button("", "quiet")
	button.icon = BonStyle.icon_texture(icon, 96)
	button.set_meta("base_icon", 22)
	button.add_theme_constant_override("icon_max_width", 26)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_min(button, Vector2(52, 52))
	return button

func _build_cart() -> void:
	cart_card = _card(0)
	var stack := VBoxContainer.new()
	_sep(stack, "separation", 10)
	cart_card.add_child(stack)
	var head := HBoxContainer.new()
	stack.add_child(head)
	list_title = _label(24, GOLD)
	head.add_child(list_title)
	cart_translate_button = TranslateButton.new()
	cart_translate_button.follows_peek = false   # _on_peek() follows the HUD's EN itself
	cart_translate_button.pressed.connect(toggle_translation)
	head.add_child(cart_translate_button)
	# The cart's ✕ (quit the order): about 1.7 x the other ✕ and edged like Leave, a clear
	# finger-sized target (14 Nov 2026, user).
	var quit := _icon_button("close")
	quit.name = "Cart quit"
	quit.set_meta("button_kind", "leave")
	quit.set_meta("base_icon", 44)
	_min(quit, Vector2(92, 78))
	quit.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	quit.pressed.connect(func() -> void: quit_requested.emit())
	head.add_child(quit)
	cart_quit_button = quit
	needed_box = VBoxContainer.new()
	_sep(needed_box, "separation", 4)
	stack.add_child(needed_box)
	var rule := _rule()
	stack.add_child(rule)
	_list_rule = rule
	cart_title = _label(24, GOLD)
	stack.add_child(cart_title)
	# No scroll bar (14 Nov 2026, user): an order has 2 items, so the rows fit and the card is
	# as tall as its content (_fit_cards()).
	cart_box = VBoxContainer.new()
	cart_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sep(cart_box, "separation", 6)
	stack.add_child(cart_box)
	toast_label = _label(22, TOAST)
	toast_label.visible = false
	stack.add_child(toast_label)
	done_button = _button("", "primary")
	_min(done_button, Vector2(0, 52))
	_font(done_button, 24)
	done_button.pressed.connect(func() -> void: done_pressed.emit())
	stack.add_child(done_button)

func _build_quit() -> void:
	quit_card = _card(640)
	quit_card.anchor_left = 0.5
	quit_card.anchor_right = 0.5
	quit_card.anchor_top = 0.5
	quit_card.anchor_bottom = 0.5
	quit_card.offset_left = 0
	quit_card.offset_right = 0
	quit_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	quit_card.grow_vertical = Control.GROW_DIRECTION_BOTH
	var stack := VBoxContainer.new()
	quit_card.add_child(stack)
	_sep(stack, "separation", 14)
	quit_label = _label(30, LINE)
	quit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(quit_label)
	# The translation (EN held): the same size as the question (15 Dec 2026; it was 24, paler).
	quit_native = _label(30, LINE)
	quit_native.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(quit_native)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_sep(row, "separation", 18)
	stack.add_child(row)
	# Stay (a play sign, "keep playing", green) on the left and Leave (a door with an arrow,
	# coral) on the right (user, 18 Nov 2026; two icons and colours since 8 Nov 2026).
	quit_no = _button("", "primary")
	_min(quit_no, Vector2(210, 58))
	_set_icon(quit_no, "play")
	quit_no.pressed.connect(func() -> void: quit_answered.emit(false))
	row.add_child(quit_no)
	quit_yes = _button("", "leave")
	_min(quit_yes, Vector2(210, 58))
	_set_icon(quit_yes, "exit")
	quit_yes.pressed.connect(func() -> void: quit_answered.emit(true))
	row.add_child(quit_yes)

# --- Dialogue ---------------------------------------------------------------

## `choices`: [{"id": String, "label": {"foreign", "native"}, "icon": optional icon name}]. With no choices the
## box closes itself after `auto_close` seconds (0 keeps it until closed).
## `speaker`: a name, or a {"foreign", "native"} line that follows the Display Mode.
func show_dialogue(speaker: Variant, line: Dictionary, choices: Array = [], auto_close: float = 0.0) -> void:
	_speaker = speaker if speaker is Dictionary else {"foreign": str(speaker), "native": str(speaker)}
	_line = line
	_choices = choices
	_auto_close = auto_close if choices.is_empty() else 0.0
	_auto_seconds = _auto_close
	_page = 0
	_tight = 0
	_open_terms = {}
	# A new line is in the language being learned unless EN is held right now.
	show_native = GameSettings.shared().peeking
	if is_instance_valid(walker):
		_shown_at = walker.global_position
	dialogue_card.visible = true
	level_badge.visible = false
	_refresh_dialogue()

## Turns the compact dialogue box on or off (see the top comment).
func set_compact(on: bool) -> void:
	if compact == on:
		return
	compact = on
	if is_inside_tree():
		_rescale()
		_replan()

func hide_dialogue() -> void:
	dialogue_card.visible = false
	_auto_close = 0.0

func is_dialogue_visible() -> bool:
	return dialogue_card.visible

## The line on screen now, so a session can tell whether the box still shows its own line
## (two NPCs a few steps apart share the box: the police lineup and evidence officers).
func current_line() -> Dictionary:
	return _line

func has_choices() -> bool:
	return dialogue_card.visible and not _choices.is_empty()

func _refresh_dialogue() -> void:
	speaker_label.text = GameSettings.shared().view(_speaker, false)[0]
	native_badge_label.text = GameSettings.shared().native_badge()
	var shown: Array = GameSettings.shared().view(_line, show_native)
	# A "narration" line (the welcome tutorial, tutorial.gd) is already in the native language:
	# no reading under it and no translation.
	var narration: bool = _line.get("narration", false)
	_plan(str(shown[0]), "" if narration else str(shown[1]))
	if _pages.is_empty():
		return   # a language change before anyone has spoken
	_page = clampi(_page, 0, _pages.size() - 1)
	_show_page()
	_rescale()

## Puts the current page's text and buttons in the box.
func _show_page() -> void:
	var page: Dictionary = _pages[_page]
	var narration: bool = _line.get("narration", false)
	_set_parts(not _swap, str(page.other) != "")
	if not _swap:
		foreign_label.text = _term_markup(str(page.main))
		PinyinText.show(reading_label, {} if narration else {"foreign": str(page.main)})
	native_label.text = str(page.other)
	for child in choice_row.get_children():
		choice_row.remove_child(child)
		child.queue_free()
	var last := _page == _pages.size() - 1
	if _pages.size() > 1:
		# Pages: ◀ back (after the first), ▶ with "1/3" on (before the last).
		if _page > 0:
			_add_page_button("back", "", "secondary", -1)
		if not last:
			_add_page_button("next", "%d/%d" % [_page + 1, _pages.size()], "primary", 1)
	if last:
		for choice in _choices:
			# Larger than other buttons; the first choice (the "yes" of every question) is green.
			var button := _button(GameSettings.shared().stacked(choice.label, show_native), "primary" if choice_row.get_child_count() == 0 or _pages.size() > 1 and choice == _choices[0] else "secondary")
			_min(button, Vector2(220, 64))
			_font(button, 30)
			_set_icon(button, str(choice.get("icon", "")))
			if str(choice.get("icon", "")) == "no":
				button.set_meta("sound", "ui.decline")   # "No" / "Not now" (sound.gd button_cue())
			var id: String = choice.id
			button.pressed.connect(func() -> void: choice_pressed.emit(id))
			choice_row.add_child(button)
	choice_row.visible = choice_row.get_child_count() > 0

func _add_page_button(icon: String, text: String, kind: String, step: int) -> void:
	var button := _button(text, kind)
	button.name = "Page " + icon
	_min(button, Vector2(120 if text != "" else 64, 64))
	_font(button, 26)
	_set_icon(button, icon)
	button.pressed.connect(_turn_page.bind(step))
	choice_row.add_child(button)

func _turn_page(step: int) -> void:
	_page = clampi(_page + step, 0, _pages.size() - 1)
	_auto_close = _auto_seconds
	_show_page()
	_rescale()

## Which text parts show: the line (with its reading) and / or the translation's row.
func _set_parts(line_on: bool, translation_on: bool) -> void:
	foreign_label.visible = line_on
	if not line_on:
		reading_label.visible = false
	native_label.visible = translation_on
	native_row.visible = translation_on
	native_rule.visible = translation_on and line_on

## Decides how `main` (the line as shown) and `other` (its translation, "" when hidden) go into
## the box, which is never taller than MAX_SHARE of the screen: both together when they fit;
## else the translation alone while EN is held (`_swap`); else that one text in as few pages as
## fit. Sizes are estimated from the fonts; _check_fit() tightens the plan if the real layout
## comes out taller.
func _plan(main: String, other: String) -> void:
	_swap = false
	_pages = [{"main": main, "other": other}]
	var screen := get_viewport_rect().size
	if screen.y < FIT_MIN_SCREEN or not is_inside_tree():
		return
	var room := screen.y * MAX_SHARE
	var step := 0
	if other != "":
		if step >= _tight and _estimate(main, other, false) <= room:
			return
		step += 1
		_swap = true
	var text := other if _swap else main
	for count in range(1, MAX_PAGES + 1):
		var parts := _split(text, count)
		if count == MAX_PAGES or (step >= _tight and parts.all(func(part: String) -> bool: return _estimate("" if _swap else part, part if _swap else "", parts.size() > 1) <= room)):
			_pages = parts.map(func(part: String) -> Dictionary: return {"main": "" if _swap else part, "other": part if _swap else ""})
			return
		step += 1

## The box's height (px) with `main` and / or `other` in it: everything that is not text as the
## layout reports it now, plus the wrapped text measured with its font.
func _estimate(main: String, other: String, paged: bool) -> float:
	var screen := get_viewport_rect().size
	var box: Array = _box_rect()
	var look := dialogue_card.get_theme_stylebox("panel")
	var width := screen.x * (float(box[2]) - float(box[0])) - look.get_minimum_size().x
	var stack := foreign_label.get_parent() as VBoxContainer
	var gap := float(stack.get_theme_constant("separation"))
	var height := look.get_minimum_size().y + (speaker_label.get_parent().get_parent() as Control).get_combined_minimum_size().y
	if main != "":
		var plain := _strip_tags(_term_markup(main))
		height += gap + _text_height(plain, foreign_label.get_theme_font("normal_font"), foreign_label.get_theme_font_size("normal_font_size"), width)
		var reading: String = "" if _line.get("narration", false) else GameSettings.shared().reading({"foreign": main})
		if reading != "":
			height += gap + _text_height(reading, reading_label.get_theme_font("font"), reading_label.get_theme_font_size("font_size"), width)
	if other != "":
		var badge := native_badge.get_combined_minimum_size().x + float(native_row.get_theme_constant("separation"))
		height += gap + _text_height(other, native_label.get_theme_font("normal_font"), native_label.get_theme_font_size("normal_font_size"), width - badge)
		if main != "":
			height += gap + native_rule.get_combined_minimum_size().y
	if paged or not _choices.is_empty():
		# One row of buttons (two rows of words in each while EN is held).
		var button_font := roundf(30.0 * _factor)
		var rows := 2.0 if show_native and not _choices.is_empty() else 1.0
		height += gap + maxf(maxf(64.0 * _factor, BonStyle.css(BonStyle.TOUCH_PX)), rows * button_font * 1.25 + 14.0 * _factor)
	return height

func _text_height(text: String, font: Font, font_size: int, width: float) -> float:
	var paragraph := TextParagraph.new()
	paragraph.width = maxf(width, 1.0)
	paragraph.add_string(text, font, font_size)
	return paragraph.get_size().y + maxf(0.0, paragraph.get_line_count() - 1.0) * roundf(font_size * LINE_AIR)

static func _strip_tags(markup: String) -> String:
	var tags := RegEx.create_from_string("\\[(?!lb\\])[^\\]]*\\]")
	return tags.sub(markup, "", true).replace("[lb]", "[")

## `text` in `count` parts of about the same length, cut after a sentence where one ends near
## the ideal place, else after a clause, else at a space (Chinese: between two characters).
static func _split(text: String, count: int) -> Array:
	var parts: Array = []
	var rest := text.strip_edges()
	for left in range(count, 1, -1):
		var ideal := rest.length() / left
		var reach := maxi(4, int(ideal * 0.45))
		var cut := -1
		for marks in [SENTENCE_ENDS, CLAUSE_ENDS, " "]:
			for offset in reach:
				for at in [ideal + offset, ideal - offset]:
					if at > 0 and at < rest.length() and marks.contains(rest[at - 1]) and not SENTENCE_ENDS.contains(rest[at]) and not CLAUSE_ENDS.contains(rest[at]):
						cut = at
						break
				if cut >= 0:
					break
			if cut >= 0:
				break
		if cut < 0:
			# No place to break nearby: at the ideal place between two wide characters, else whole.
			if ideal > 0 and rest.unicode_at(ideal) > 0x2E7F and rest.unicode_at(ideal - 1) > 0x2E7F:
				cut = ideal
			else:
				continue
		parts.append(rest.substr(0, cut).strip_edges())
		rest = rest.substr(cut).strip_edges()
	parts.append(rest)
	return parts.filter(func(part: String) -> bool: return part != "")

## BBCode of `text` with the line's terms coloured and tappable, each followed by its meaning
## when opened (see the top comment). Longer terms win where two overlap.
func _term_markup(text: String) -> String:
	var terms: Array = _line.get("terms", [])
	var order: Array = range(terms.size())
	order.sort_custom(func(a: int, b: int) -> bool: return str(terms[a].get("text", "")).length() > str(terms[b].get("text", "")).length())
	var taken := PackedByteArray()
	taken.resize(text.length())
	var spans: Array = []
	for index in order:
		var term := str(terms[index].get("text", ""))
		var from := 0
		while term != "":
			var at := text.findn(term, from)
			if at < 0:
				break
			from = at + term.length()
			if taken.slice(at, from).count(1) > 0:
				continue
			for i in range(at, from):
				taken[i] = 1
			spans.append([at, from, index])
	spans.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var out := ""
	var cursor := 0
	for span in spans:
		var term: Dictionary = terms[span[2]]
		out += _escape(text.substr(cursor, span[0] - cursor))
		out += "[url=term:%d][b][color=#%s]%s[/color][/b][/url]" % [span[2], TERM.to_html(false), _escape(text.substr(span[0], span[1] - span[0]))]
		if term.get("show", false) or show_native or _open_terms.has(span[2]):
			var meaning: String = Lexicon.shared().phrase("common.term_meaning", Lexicon.shared().native, {"meaning": str(term.get("gloss", ""))})
			out += " [color=#%s]%s[/color]" % [LINE_SOFT.to_html(false), _escape(meaning)]
		cursor = span[1]
	return out + _escape(text.substr(cursor))

static func _escape(text: String) -> String:
	return text.replace("[", "[lb]")

## A tap or click on a coloured term: show its meaning after it, or hide it again.
func _on_term_tapped(meta: Variant) -> void:
	var id := str(meta)
	if not id.begins_with("term:"):
		return
	foreign_label.accept_event()
	var index := int(id.trim_prefix("term:"))
	if _open_terms.has(index):
		_open_terms.erase(index)
	else:
		_open_terms[index] = true
	foreign_label.text = _term_markup(str(_pages[_page].main))
	if _auto_close > 0.0:
		_auto_close = maxf(_auto_close, 6.0)
	_refit_next_frame()

func _set_icon(button: Button, icon: String) -> void:
	if icon == "":
		return
	button.icon = BonStyle.icon_texture(icon, 96)
	button.set_meta("base_icon", 36)
	button.add_theme_constant_override("icon_max_width", roundi(36 * _factor))
	button.add_theme_constant_override("h_separation", roundi(10.0 * _factor))

func toggle_translation() -> void:
	show_native = not show_native
	_tight = 0
	refresh_display()
	if _auto_close > 0.0:
		_auto_close = maxf(_auto_close, 6.0)

## Re-renders every open card (the Display Mode or a language changed).
func refresh_display() -> void:
	_refresh_dialogue()
	_refresh_cart()
	_refresh_quit()
	_rescale()

# --- Cart ------------------------------------------------------------------

## data: {"list_title", "cart_title", "done" (lines), "needed": [{"foreign","native"}],
## "cart": [{"key", "foreign", "native"}]}. Without "done" there is no Done button; without
## "list_title" only the cart shows (free shopping with a basket; both 21 Nov 2026).
func show_cart(data: Dictionary) -> void:
	_cart = data
	cart_card.visible = true
	_refresh_cart()

func update_cart(data: Dictionary) -> void:
	_cart = data
	_refresh_cart()

func hide_cart() -> void:
	cart_card.visible = false
	hide_quit()
	_toast_time = 0.0
	toast_label.visible = false

func is_cart_visible() -> bool:
	return cart_card.visible

func _fill_rows(box: VBoxContainer) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()

func _text_of(row: Dictionary) -> String:
	return GameSettings.shared().inline(row, show_native, "   ·   ")

func _refresh_cart() -> void:
	if _cart.is_empty():
		return
	# No list (free shopping with a basket, 21 Nov 2026): only the basket shows.
	# The cart's title then takes the list's place in the head row, beside the ✕.
	var has_list: bool = _cart.has("list_title")
	needed_box.visible = has_list
	_list_rule.visible = has_list
	cart_title.visible = has_list
	list_title.text = GameSettings.shared().inline(_cart.list_title if has_list else _cart.cart_title, show_native)
	cart_title.text = GameSettings.shared().inline(_cart.cart_title, show_native)
	_fill_rows(needed_box)
	for row in _cart.get("needed", []):
		var item := HBoxContainer.new()
		_add_picture(item, str(row.get("key", "")))
		var label := _label(22, LINE)
		label.text = _text_of(row)
		item.add_child(label)
		# A row may be a shopping list's line (the welcome tutorial, 17 Nov 2026): "done" shows
		# a green check and dims the text; "pop" (the row just completed) gives it a short bounce.
		if row.has("done"):
			var tick := TextureRect.new()
			tick.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tick.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tick.custom_minimum_size = Vector2(34, 34) * _factor
			tick.texture = UiIcons.texture("check", 64)
			tick.modulate = DONE if row.done else Color(1, 1, 1, 0.0)
			item.add_child(tick)
			if row.done:
				label.add_theme_color_override("font_color", DONE)
		needed_box.add_child(item)
		if row.get("pop", false):
			item.pivot_offset = Vector2(0, 20) * _factor
			var bounce := item.create_tween()
			item.scale = Vector2.ONE * 1.18
			bounce.tween_property(item, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_fill_rows(cart_box)
	for row in _cart.cart:
		var line := HBoxContainer.new()
		_add_picture(line, str(row.get("key", "")))
		var label := _label(22, LINE)
		label.text = _text_of(row)
		line.add_child(label)
		var remove := _icon_button("close")
		remove.set_meta("button_kind", "soft")   # soft blue on the soft blue cart
		var key: String = row.key
		remove.pressed.connect(func() -> void: remove_pressed.emit(key))
		line.add_child(remove)
		cart_box.add_child(line)
	# No "done": no Done button (the supermarket's cart is checked at the till, 21 Nov 2026).
	done_button.visible = _cart.has("done")
	if _cart.has("done"):
		done_button.text = _text_of(_cart.done)
		done_button.disabled = _cart.cart.is_empty()
	_rescale()

## The product's picture at the start of an order or cart row (nothing for other keys). It is
## filled in when product_pictures.gd has drawn it.
func _add_picture(line: HBoxContainer, key: String) -> void:
	if not ProductPictures.has_picture(key):
		return
	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_min(icon, Vector2(40, 40))
	icon.custom_minimum_size = Vector2(40, 40) * _factor
	icon.texture = pictures.picture(key)
	line.add_child(icon)

## A short message under the cart (for example the item cap).
func toast(line: Dictionary, seconds: float = 2.5) -> void:
	_toast_line = line
	_toast_time = seconds
	_refresh_toast()

func _refresh_toast() -> void:
	toast_label.visible = _toast_time > 0.0
	toast_label.text = _text_of(_toast_line) if _toast_time > 0.0 else ""

# --- Quit prompt -------------------------------------------------------------

func show_quit(prompt: Dictionary, yes: Dictionary, no: Dictionary) -> void:
	_quit = {"prompt": prompt, "yes": yes, "no": no}
	quit_card.visible = true
	_refresh_quit()

func hide_quit() -> void:
	quit_card.visible = false

func is_quit_open() -> bool:
	return quit_card.visible

func _refresh_quit() -> void:
	if _quit.is_empty():
		return
	var shown: Array = GameSettings.shared().view(_quit.prompt, show_native)
	quit_label.text = shown[0]
	quit_native.text = shown[1]
	# A narration prompt (the tutorial's Skip question) is the same text in both slots.
	quit_native.visible = shown[1] != "" and shown[1] != shown[0]
	quit_yes.text = GameSettings.shared().stacked(_quit.yes, show_native)
	quit_no.text = GameSettings.shared().stacked(_quit.no, show_native)
	_rescale()

func _process(delta: float) -> void:
	if dialogue_card.visible and _choices.is_empty() and is_instance_valid(walker) and walker.global_position.distance_to(_shown_at) > WALK_OFF and Board.shared().blocker("") == "":
		hide_dialogue()
		dialogue_closed.emit()
	# A timed line waits while EN is held (15 Dec 2026: there is time to read the translation;
	# letting go leaves at least 6 s, _on_peek()). A paged line turns its pages by the same timer.
	if _auto_close > 0.0 and not GameSettings.shared().peeking:
		_auto_close -= delta
		if _auto_close <= 0.0:
			if _page < _pages.size() - 1:
				_turn_page(1)
			else:
				hide_dialogue()
				dialogue_closed.emit()
	if _toast_time > 0.0:
		_toast_time -= delta
		if _toast_time <= 0.0:
			_refresh_toast()
