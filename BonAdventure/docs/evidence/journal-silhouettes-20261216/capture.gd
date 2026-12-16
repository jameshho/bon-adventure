extends SceneTree
## Journal silhouettes (16 Dec 2026): renders chapters with words not found yet and prints, per
## sticker, whether it has a picture/silhouette. Writes user:// saves: run with an isolated HOME.
##   HOME=<scratch>/home VT_FOCUS=<units> VT_SPAWN=none godot --path . --resolution 1280x800 --script res://docs/evidence/journal-silhouettes-20261216/capture.gd -- <tag> [chapter,chapter]
## VT_FOCUS=home with chapter supermarket stands in for the web, where a building far away is not
## loaded (nearby_units.gd) so its words have no object to draw. Saves chapter-<id>-<tag>.png here.
const Progress := preload("res://scripts/learning/vocabulary_progress.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const WordPictures := preload("res://scripts/ui/word_pictures.gd")
const DIR := "res://docs/evidence/journal-silhouettes-20261216/"
var game
var book
var tag := "before"

func _initialize(): run.call_deferred()

func shot(name: String, frames := 90) -> void:
	for i in range(frames): await process_frame
	await RenderingServer.frame_post_draw
	if DisplayServer.get_name() != "headless":
		root.get_texture().get_image().save_png(DIR + name + "-" + tag + ".png")

func report(id: String) -> void:
	var pictures = WordPictures.shared()
	var with_art := 0
	var shown := 0
	for s in book.stickers:
		if not s.visible:
			continue
		shown += 1
		var key := str(s.get_meta("key"))
		var art: TextureRect = s.get_node("Picture")
		var targets: Array = pictures.targets.get(key, []) if pictures else []
		var live := targets.filter(func(t): return is_instance_valid(t)).size()
		if art.visible and art.texture != null:
			with_art += 1
		print("  %s %-18s found=%s targets=%d has_picture=%s art_visible=%s texture=%s silhouette=%s" % [id, key, book.found_words.has(key), live, pictures.has_picture(key) if pictures else false, art.visible, art.texture != null, art.material != null])
	print("CHAPTER %s page 1: %d of %d stickers show a picture or silhouette" % [id, with_art, shown])

func run():
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		tag = args[0]
	var chapters: Array = ["supermarket", "school"] if args.size() < 2 else Array(args[1].split(","))
	var file := FileAccess.open(Progress.LANGUAGE_FILE, FileAccess.WRITE)
	file.store_string(JSON.stringify({"es": ["apple", "dog"]}))
	file.close()
	GameSettings.shared().set_languages("en", "es")
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.player.set_physics_process(false)
	game.interaction.set_physics_process(false)
	for i in range(30): await process_frame
	book = game.hud.journal_book
	game.toggle_study_journal()
	await process_frame
	var pictures = WordPictures.shared()
	var findable: Array = []
	for id in book.chapters:
		for key in book.chapters[id]:
			if not findable.has(key):
				findable.append(key)
	var drawable := findable.filter(func(k): return pictures.has_picture(k)).size()
	print("SURVEY: %d of %d findable words have a drawable object now (VT_FOCUS=%s)" % [drawable, findable.size(), OS.get_environment("VT_FOCUS")])
	for id in chapters:
		book.open_chapter(id)
		await shot("chapter-" + id)
		report(id)
	print("CAPTURE DONE")
	quit()
