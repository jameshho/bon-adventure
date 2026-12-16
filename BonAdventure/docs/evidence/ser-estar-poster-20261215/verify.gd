extends SceneTree
## The classroom's SER / ESTAR poster (15 Dec 2026, step `ser_estar_poster` of
## scripts/buildings/school.gd): two word cards, `to be (identity)` (ser) and `to be` (estar), on
## the board wall. Checks the scene side (one root per word with mesh, pick area and bound labels,
## texts in every playable language, the close-up opening from a click) and, with graphics, saves
## room-view.jpg, from-the-desks.jpg and closeup.png here.
## HOME=<scratch>/home VT_FOCUS=school VT_SPAWN=none godot --path . --audio-driver Dummy \
##   --resolution 1280x800 --script res://docs/evidence/ser-estar-poster-20261215/verify.gd
## (--headless: checks only.) Until the word `to be (identity)` is in data/words.json the label
## "word to be (identity) is in words.json" fails and its card shows the key.
const OUT := "res://docs/evidence/ser-estar-poster-20261215"
const PosterUI := preload("res://scripts/ui/poster_inspect_ui.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")
const POSTER := "Classroom poster ser estar"
const WORDS := {"Verb ser": "to be (identity)", "Verb estar": "to be"}
var checks := 0
var failures := 0
var game

func _initialize() -> void: run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("ok   " if ok else "FAIL: ") + label)
	if not ok:
		failures += 1

func run() -> void:
	var graphics := DisplayServer.get_name() != "headless"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	var ends := Time.get_ticks_msec() + 180000
	while not game.pending_units.is_empty() and Time.get_ticks_msec() < ends:
		await process_frame
	for i in 10: await process_frame
	game.day_night.pause()
	game.day_night.set_time(11 * 60.0)
	var school: Node3D = game.get_node("Apartment/Buildings/School")
	var poster: Node3D = school.get_node_or_null(POSTER)
	check(poster != null, "poster found")
	if poster == null:
		return finish()
	var lexicon = Lexicon.shared()
	var codes: Array = Array(lexicon.playable_codes())
	if not codes.has("en"):
		codes.append("en")
	for title in WORDS:
		var key: String = WORDS[title]
		var card: Node3D = poster.get_node_or_null(title)
		check(card != null and str(card.get_meta("word_key", "")) == key, "%s carries %s" % [title, key])
		if card == null:
			continue
		check(lexicon.has_word(key), "word %s is in words.json" % key)
		var areas := card.find_children("*", "Area3D", false, false)
		check(areas.size() == 1 and str(areas[0].get_meta("word", "")) == key and areas[0].get_meta("root", null) == card
			and areas[0].get_child(0) is CollisionShape3D, "%s: one pick area under the word root, for its word" % title)
		check(card.find_children("*", "MeshInstance3D", false, false).size() >= 2, "%s: card and picture meshes under the word root" % title)
		check(poster.get_node_or_null("Poster backing") is MeshInstance3D and (poster.get_node("Poster backing") as MeshInstance3D).mesh != null, "%s: the poster keeps its backing (frame, paper, header) for the close-up" % title)
		check(PosterUI.poster_of(card) == poster, "%s belongs to the poster (close-up)" % title)
		var labels := card.find_children("*", "Label3D", false, false)
		check(labels.size() == 4 and labels.all(func(l): return l.has_meta("lexicon_text") and l.is_in_group("lexicon_labels")), "%s: word, hint and two example lines are bound labels" % title)
		for code in codes:
			var shown := PackedStringArray()
			for label in labels:
				if label.get_meta("lexicon_text").has("word") and not lexicon.has_word(key):
					continue
				shown.append(lexicon.text(label.get_meta("lexicon_text"), code))
			check(not Array(shown).has(""), "%s in %s: %s" % [title, code, " | ".join(shown)])
	# Nothing else on the wall under the poster's face.
	var clock := school.get_node_or_null("Interior finish/Wall clock")
	check(clock == null or absf(clock.position.x - poster.position.x) > 2.0, "the wall clock is clear of the poster")
	var player = game.player
	if graphics:
		player.visible = false
		var view := SubViewport.new()
		view.size = Vector2i(1280, 800)
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		view.msaa_3d = Viewport.MSAA_4X
		view.world_3d = root.world_3d
		root.add_child(view)
		var cam := Camera3D.new()
		cam.fov = 70.0
		view.add_child(cam)
		cam.current = true
		for v in [["room-view", Vector3(-4.2, 1.6, -4.5), Vector3(-8.2, 2.2, 5.5)], ["from-the-desks", Vector3(-7.0, 1.3, 0.2), Vector3(-10.0, 2.5, 5.5)]]:
			cam.look_at_from_position(school.to_global(v[1]), school.to_global(v[2]), Vector3.UP)
			for i in 12: await process_frame
			await RenderingServer.frame_post_draw
			view.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("%s/%s.jpg" % [OUT, v[0]]), 0.85)
		view.queue_free()
		player.visible = true
	# A click on a word opens the close-up.
	var word: Node3D = poster.get_node("Verb ser")
	var spot: Vector3 = school.to_global(Vector3(-10.4, .1, 2.6))
	player.velocity = Vector3.ZERO
	player.global_position = spot
	var toward: Vector3 = (poster.global_position - spot)
	toward.y = 0
	toward = toward.normalized()
	player.camera_yaw = atan2(-toward.x, -toward.z)
	player.camera_rig.rotation.y = player.camera_yaw
	for i in 30: await physics_frame
	var camera: Camera3D = root.get_viewport().get_camera_3d()
	game.interaction.pointer_position = camera.unproject_position(word.global_position)
	game.interaction.click()
	await create_timer(1.0).timeout
	var ui = game.poster_ui
	check(ui.inspecting() and ui.zoomed_in(), "a click on ser opens the poster close-up")
	check(not game.hud.is_card_visible(), "no word card on opening")
	if graphics and ui.inspecting():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + "/closeup.png"))
	if ui.inspecting():
		ui.close()
	finish()

func finish() -> void:
	print("SER ESTAR POSTER: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
