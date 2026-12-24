extends Control
## The phone's menu (24 Dec 2026, user): on a touch screen the HUD's Passport, map, games, journal
## and Settings buttons fold into one menu button (vocabulary_hud.gd menu_folded()); a tap on it
## opens this row of big pictures with their names. A tap on a picture presses the button it stands
## for, a tap anywhere else (or Esc) closes the menu. Built when it opens, free while it is closed.
const BonStyle := preload("res://scripts/ui/bon_style.gd")
const TouchControls := preload("res://scripts/ui/touch_controls.gd")
## A picture tile at scale 1, and the largest scale per CSS pixel.
const TILE := Vector2(200, 222)
const LARGEST := 0.72

var hud
var shade: ColorRect
var row: HBoxContainer
## Tutorial name ("journal", ...) -> its tile while open.
var tiles: Dictionary = {}

func setup(owner_hud) -> void:
	hud = owner_hud
	name = "Phone menu"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = BonStyle.theme()
	# The joystick, jump, E and Run hide meanwhile, so no tap on the menu moves the player.
	add_to_group(TouchControls.TOUCH_HIDE)
	shade = ColorRect.new()
	shade.color = BonStyle.SHADE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	row = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			accept_event()
			close())

func open() -> void:
	visible = true
	get_parent().move_child(self, -1)
	layout()

func close() -> void:
	visible = false
	_clear()

func toggle() -> void:
	if visible:
		close()
	else:
		open()

func _clear() -> void:
	tiles.clear()
	for tile in row.get_children():
		row.remove_child(tile)
		tile.queue_free()

## Builds the tiles for the window's size (on opening and when it changes).
func layout() -> void:
	if not visible:
		return
	_clear()
	var view: Vector2 = get_viewport().get_visible_rect().size
	var d := BonStyle.density()
	position = Vector2.ZERO
	size = view
	shade.size = view
	var items: Array = hud.menu_items()
	var gap := 12.0 * d
	var f := minf(LARGEST * d * maxf(1.0, view.y / d / 600.0), (view.x - 40.0 * d - gap * (items.size() - 1)) / (TILE.x * items.size()))
	row.add_theme_constant_override("separation", roundi(gap))
	for item in items:
		var tile: Button = BonStyle.tile(BonStyle.icon_texture(item.picture, 256), item.title, false, f, "", TILE, 30.0)
		tile.name = "Menu " + str(item.name)
		tile.pressed.connect(func() -> void:
			close()
			item.button.pressed.emit())
		row.add_child(tile)
		tiles[item.name] = tile
	row.size = Vector2.ZERO
	row.position = (view - row.get_combined_minimum_size()) * 0.5
