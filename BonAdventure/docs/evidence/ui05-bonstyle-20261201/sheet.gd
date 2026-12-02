extends SceneTree
## Contact sheet of one capture folder (1 Dec 2026, UI-05): the 14 states in a 4-wide grid at
## half size, written to <folder>.png beside it. File names are passed after the folder (DirAccess
## lists nothing in some sandboxes):
##   godot --headless --path . --script res://docs/evidence/ui05-bonstyle-20261201/sheet.gd -- after-1280x800 01-hud-keyboard.png ...
const BASE := "res://docs/evidence/ui05-bonstyle-20261201/"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := ProjectSettings.globalize_path(BASE + args[0] + "/")
	var files := args.slice(1)
	var first := Image.load_from_file(dir + files[0])
	var cell := first.get_size() / 2
	var cols := 4
	var rows := ceili(files.size() / float(cols))
	var sheet := Image.create(cell.x * cols, cell.y * rows, false, Image.FORMAT_RGB8)
	sheet.fill(Color.WHITE)
	for i in files.size():
		var img := Image.load_from_file(dir + files[i])
		img.convert(Image.FORMAT_RGB8)
		img.resize(cell.x, cell.y, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, cell), Vector2i(i % cols * cell.x, i / cols * cell.y))
	sheet.save_png(ProjectSettings.globalize_path(BASE + args[0] + ".png"))
	print("sheet ", args[0])
	quit(0)
