extends SceneTree
## Renders and measures the shared dialogue box (scripts/ui/shop_order_panel.gd) alone, without
## the town: every screen size x learning language x line x state (the line as shown, and with
## EN held). Each case is drawn in its own SubViewport, so one run covers every size, including
## a phone's real pixel size (an iPhone 14 in landscape is 844 x 390 CSS px but 2532 x 1170
## device px: the web build draws at device pixels, so `VT_UI_DENSITY` tells BonStyle the pixel
## density the browser would report). Device-pixel renders are saved scaled down to CSS px (what
## the player sees); the sizes in sizes.md are in CSS px too.
##
## Writes PNGs and sizes.md to this folder's `before/` or `after/` (the first argument). Needs
## graphics and an isolated HOME:
## HOME=<scratch>/home godot --path . --resolution 640x360 --script res://docs/evidence/dialogue-readability-20261215/capture.gd -- after
const ShopOrderPanel := preload("res://scripts/ui/shop_order_panel.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")
const CjkFont := preload("res://scripts/ui/cjk_font.gd")
const OUT := "res://docs/evidence/dialogue-readability-20261215/"

## [name, device pixels, pixel density]
const SIZES := [
	["laptop-1280x800", Vector2i(1280, 800), 1.0],
	["window-844x390", Vector2i(844, 390), 1.0],
	["phone-844x390", Vector2i(2532, 1170), 3.0],
	["phone-667x375", Vector2i(1334, 750), 2.0],
]
## [foreign (the language being learned), native]
const LANGUAGES := [["es", "en"], ["zh", "en"], ["en", "zh"]]
## [name, speaker phrase, line phrase, choices?, compact?]
const LINES := [
	["short", "chatter.name_tomas", "chatter.friend_2", false, false],
	["long", "mystery.luna", "mystery.greeting", true, false],
	["compact", "mystery.luna", "mystery.intro", false, true],
]

var rows: Array = []
var folder := "after"

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		folder = args[0]
	var only := args[1] if args.size() > 1 else ""
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT + folder))
	CjkFont.install()
	for size in SIZES:
		for pair in LANGUAGES:
			for line in LINES:
				for peek in [false, true]:
					var name := "%s_%s_%s_%s" % [size[0], pair[0], line[0], "en" if peek else "original"]
					if only != "" and not name.contains(only):
						continue
					await one(name, size, pair, line, peek)
	# A line longer than anything in the data, to show the pages (after only: before, it grew).
	for size in SIZES:
		for peek in [false, true]:
			var name := "%s_es_pages_%s" % [size[0], "en" if peek else "original"]
			if only != "" and not name.contains(only):
				continue
			await one(name, size, ["es", "en"], ["pages", "mystery.luna", "", true, false], peek)
	if only == "":
		write_sizes()
	OS.set_environment("VT_UI_DENSITY", "")
	quit(0)

func long_line(lexicon) -> Dictionary:
	var out := {"foreign": "", "native": ""}
	for id in ["mystery.greeting", "mystery.intro", "warehouse.intro", "flight.greeting"]:
		var line: Dictionary = lexicon.line(id)
		out.foreign += ("" if out.foreign == "" else " ") + str(line.foreign)
		out.native += ("" if out.native == "" else " ") + str(line.native)
	return out

func one(name: String, size: Array, pair: Array, spec: Array, peek: bool) -> void:
	var density: float = size[2]
	OS.set_environment("VT_UI_DENSITY", str(density))
	await process_frame   # BonStyle reads the density once a frame
	var settings = GameSettings.shared()
	settings.set_peek(false)
	settings.set_languages(pair[1], pair[0])
	var lexicon = Lexicon.shared()
	var view := SubViewport.new()
	view.size = size[1]
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.gui_disable_input = true
	root.add_child(view)
	var back := TextureRect.new()
	back.texture = backdrop()
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.add_child(back)
	var panel = ShopOrderPanel.new()
	view.add_child(panel)
	if spec[4]:
		panel.set_compact(true)
	var line: Dictionary = long_line(lexicon) if str(spec[2]) == "" else lexicon.line(str(spec[2]))
	var choices: Array = []
	if spec[3]:
		choices = [
			{"id": "play", "label": lexicon.line("mystery.play"), "icon": "check"},
			{"id": "no", "label": lexicon.line("common.reply_no"), "icon": "no"}]
	panel.show_dialogue(lexicon.line(str(spec[1])), line, choices)
	if spec[3]:
		panel.show_level("Level 2", 2)
	for i in 4:
		await process_frame
	if peek:
		settings.set_peek(true)
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	if density != 1.0:
		image.resize(roundi(size[1].x / density), roundi(size[1].y / density), Image.INTERPOLATE_LANCZOS)
	image.save_png(ProjectSettings.globalize_path(OUT + folder + "/" + name + ".png"))
	var card: Control = panel.dialogue_card
	var native: Control = panel.native_label
	var smallest_button := Vector2(INF, INF)
	for button in card.find_children("*", "Button", true, false):
		if (button as Button).is_visible_in_tree():
			smallest_button = smallest_button.min((button as Button).size)
	rows.append({
		"name": name,
		"screen": Vector2(size[1]) / density,
		"line": font_px(panel.foreign_label) / density,
		"reading": font_px(panel.reading_label) / density if panel.reading_label.visible else 0.0,
		"native": font_px(native) / density if native.is_visible_in_tree() else 0.0,
		"speaker": font_px(panel.speaker_label) / density,
		"box": card.size / density,
		"share": card.size.y / float(size[1].y),
		"top": card.position.y / density,
		"button": smallest_button / density,
		"clipped": card.position.y < 0.0 or card.position.y + card.size.y > float(size[1].y),
	})
	print("captured ", name, " ", rows[-1])
	settings.set_peek(false)
	view.queue_free()
	await process_frame

func font_px(node: Control) -> float:
	if node is RichTextLabel:
		return float(node.get_theme_font_size("normal_font_size"))
	return float(node.get_theme_font_size("font_size"))

var _backdrop: Texture2D

## A bright outdoor picture's colours (sky over grass), so the box is judged over a scene.
func backdrop() -> Texture2D:
	if _backdrop == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.55, 0.56, 1.0])
		gradient.colors = PackedColorArray([Color("8fcdf2"), Color("d6eefb"), Color("9ad06f"), Color("6fb550")])
		var texture := GradientTexture2D.new()
		texture.gradient = gradient
		texture.fill_from = Vector2(0, 0)
		texture.fill_to = Vector2(0, 1)
		texture.width = 8
		texture.height = 256
		_backdrop = texture
	return _backdrop

func write_sizes() -> void:
	var text := "# Dialogue box sizes (%s), CSS px\n\n" % folder
	text += "| Case | Screen | Line font | Pinyin font | Translation font | Speaker font | Box w x h | Box share of height | Smallest button | Off screen |\n"
	text += "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |\n"
	for row in rows:
		text += "| %s | %d x %d | %.1f | %s | %s | %.1f | %d x %d | %d %% | %d x %d | %s |\n" % [
			row.name, row.screen.x, row.screen.y, row.line,
			"%.1f" % row.reading if row.reading > 0.0 else "-",
			"%.1f" % row.native if row.native > 0.0 else "-",
			row.speaker, row.box.x, row.box.y, roundi(row.share * 100.0),
			row.button.x, row.button.y, "YES" if row.clipped else "no"]
	var file := FileAccess.open(ProjectSettings.globalize_path(OUT + folder + "/sizes.md"), FileAccess.WRITE)
	file.store_string(text)
	file.close()
