extends SceneTree
## Views for docs/evidence/soft-furniture-20261222: rooms with the shared chair and desk, a street
## bench with BonBon seated, journal fruit pages; draws and triangles of every view.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --audio-driver Dummy --resolution 1280x800 \
##     --script res://docs/evidence/soft-furniture-20261222/capture.gd -- out=<folder> tag=before [only=a,b] [sheet=1]
## name, node to look at, camera (local to that node, metres), look-at point (local)
const VIEWS := [
	["classroom", "Buildings/School", Vector3(-6.0, 1.75, -6.6), Vector3(-7.4, .5, -2.2)],
	["reading_room", "Buildings/School", Vector3(21.8, 1.8, 16.0), Vector3(23.4, .6, 24)],
	["nurse", "Buildings/School/Campus/Wing A/Room 3/Nurse chair", Vector3(1.9, 1.5, 2.3), Vector3(0, .6, -.5)],
	["bank", "RelocatedSites/Bank/Chair16", Vector3(1.7, 1.6, 1.9), Vector3(-.3, .6, -.4)],
	["hospital_waiting", "Buildings/Hospital/Floor1/Room1/Chair2", Vector3(2.2, 1.6, 2.7), Vector3(.4, .55, 0)],
	["hospital_office", "Buildings/Hospital/Floor3/Room4/Desk", Vector3(2.2, 1.7, -3.0), Vector3(0, .6, -.6)],
	["home_study", "RelocatedSites/Home/Study chair", Vector3(1.9, 1.6, 2.2), Vector3(-.1, .6, -.6)],
	["furniture_store", "Buildings/FurnitureStore/Interior/Desk", Vector3(2.4, 1.6, -2.9), Vector3(.8, .6, 0)],
	["bench_close", "OutdoorDressing/Park bench33", Vector3(1.6, .9, -2.4), Vector3(0, .05, 0)],
	["street", "OutdoorDressing/Park bench33", Vector3(5.5, 1.3, -4.5), Vector3(-3, .2, -.5)],
	["bench_seated", "OutdoorDressing/Park bench33", Vector3(1.9, .9, -2.9), Vector3(0, .35, 0)],
	["bench_seated_back", "OutdoorDressing/Park bench33", Vector3(-1.8, 1.1, 2.4), Vector3(0, .3, 0)],
]
const JOURNAL := ["apple", "orange", "lemon", "pear"]
var game
var out := ""
var tag := ""

func _initialize(): run.call_deferred()

func save(img: Image, name: String) -> void:
	img.convert(Image.FORMAT_RGB8)
	img.save_jpg("%s/%s_%s.jpg" % [out, tag, name], .85)

func frames(n: int) -> void:
	for i in n: await process_frame

func run() -> void:
	var only := PackedStringArray()
	var sheet := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="): out = arg.substr(4)
		if arg.begins_with("tag="): tag = arg.substr(4)
		if arg.begins_with("only="): only = arg.substr(5).split(",")
		if arg == "sheet=1": sheet = true
	preload("res://scripts/core/game_settings.gd").shared().set_languages("en", "es")
	# The fruit count as found words, so their journal pages open.
	var file := FileAccess.open(preload("res://scripts/learning/vocabulary_progress.gd").LANGUAGE_FILE, FileAccess.WRITE)
	file.store_string(JSON.stringify({"es": preload("res://scripts/buildings/supermarket_products.gd").FOOT.keys()}))
	file.close()
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(60)
	var town: Node3D = game.apartment
	var camera := Camera3D.new()
	camera.near = .05
	camera.far = 400
	camera.fov = 62
	game.add_child(camera)
	game.day_night.pause()
	game.day_night.set_time(11 * 60)
	game.hud.hide()
	game.interaction.set_physics_process(false)
	for v in VIEWS:
		if not only.is_empty() and not v[0] in only: continue
		var node := town.get_node_or_null(v[1]) as Node3D
		if node == null:
			print("VIEW %s: no node %s" % [v[0], v[1]])
			continue
		var frame := Transform3D(node.global_basis.orthonormalized(), node.global_position)
		var seated: bool = v[0].begins_with("bench_seated")
		game.player.visible = seated
		if seated:
			if not game.player.seated:
				game.player.set_physics_process(true)
				print("SIT ", game.seating.sit_at(node, Vector3(0, 0, -1.5)))
				await create_timer(2.0).timeout
				print("SEATED ", game.player.seated, " at ", frame.affine_inverse() * game.player.global_position)
		else:
			game.player.set_physics_process(false)
			game.player.global_position = Vector3(0, 400, 0)
		camera.current = true
		camera.global_position = frame * v[2]
		camera.look_at(frame * v[3])
		await frames(20)
		await RenderingServer.frame_post_draw
		save(root.get_texture().get_image(), v[0])
		print("VIEW %s: draws %d, triangles %d" % [v[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	if game.player.seated: game.seating.stand()
	await frames(5)
	var pictures = preload("res://scripts/ui/word_pictures.gd").shared()
	if sheet:
		await contact_sheet(pictures)
	if only.is_empty() or "journal" in only:
		game.hud.show()
		game.toggle_study_journal()
		await frames(10)
		for key in JOURNAL:
			game.hud.journal_book.open_detail(key)
			await frames(40)
			await RenderingServer.frame_post_draw
			save(root.get_texture().get_image(), "journal_" + key)
	print("CAPTURE DONE")
	quit()

## Every product word: the journal's picture (upper) above the shop model (lower).
func contact_sheet(pictures) -> void:
	var Products = preload("res://scripts/buildings/supermarket_products.gd")
	var art = Products.new()
	var keys := []
	for key in Products.FOOT:
		if pictures.has_picture(key): keys.append(key)
	var cell := 160
	var cols := 12
	var rows := ceili(keys.size() / float(cols))
	var image := Image.create(cols * cell, rows * cell * 2, false, Image.FORMAT_RGB8)
	image.fill(Color("fffef8"))
	for i in keys.size():
		var parts := {}
		for target in pictures.targets.get(keys[i], []):
			parts = pictures.gather(target)
			if not parts.is_empty():
				print("SOURCE %s: %s (%d parts)" % [keys[i], game.apartment.get_path_to(target), parts.nodes.size()])
				break
		var at := Vector2i(i % cols * cell, i / cols * cell * 2)
		for p in parts.get("nodes", []): p.free()
		var texture: Texture2D = pictures.picture(keys[i])
		var tries := 0
		while texture == null and tries < 120 and pictures.has_picture(keys[i]):
			await process_frame
			texture = pictures.picture(keys[i])
			tries += 1
		if texture:
			var a := texture.get_image()
			a.convert(Image.FORMAT_RGBA8)
			var bg := Image.create(128, 128, false, Image.FORMAT_RGBA8); bg.fill(Color("fffef8")); bg.blend_rect(a, Rect2i(0, 0, 128, 128), Vector2i.ZERO)
			bg.convert(Image.FORMAT_RGB8)
			image.blit_rect(bg, Rect2i(0, 0, 128, 128), at + Vector2i(16, 16))
		var model := MeshInstance3D.new()
		model.mesh = art.model(keys[i], 0)
		texture = await pictures.draw(pictures, [model], model.mesh.get_aabb(), 128)
		if texture:
			var b := texture.get_image()
			b.convert(Image.FORMAT_RGBA8)
			var bg := Image.create(128, 128, false, Image.FORMAT_RGBA8); bg.fill(Color("eaf4ea")); bg.blend_rect(b, Rect2i(0, 0, 128, 128), Vector2i.ZERO)
			bg.convert(Image.FORMAT_RGB8)
			image.blit_rect(bg, Rect2i(0, 0, 128, 128), at + Vector2i(16, 16 + cell))
	save(image, "sheet")
	print("SHEET keys: ", keys)
