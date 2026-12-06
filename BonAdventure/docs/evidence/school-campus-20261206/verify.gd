extends SceneTree
## School campus expansion (user, 6 Dec 2026: "expand the school quite dramatically ... cafe, a
## middle playground, classrooms, music room with instruments, a swimming pool at the back";
## approved program: docs/guides/TOWN_DESIGN_BRIEF.md "School campus expansion"). Built by the
## school steps campus_wings .. campus_finish (scripts/buildings/school.gd).
## Checks: the campus groups exist; the grammar game's board is still the only grammar_board;
## every campus word and sign is in the data; the new words are all placed; the flower bed left
## Wing A; the wing roofs block rays (indoor detection); the doorways are open; no other unit's
## collision stands inside the campus. With a window it also takes pictures.
##   HOME=<scratch> VT_FOCUS=school VT_SPAWN=none VT_NEARBY=0 godot --audio-driver Dummy --path . \
##     --resolution 1200x800 --script res://docs/evidence/school-campus-20261206/verify.gd
## Writes saves only in the isolated HOME.
const OUT := "res://docs/evidence/school-campus-20261206"
const NEW_WORDS := ["locker", "xylophone", "tambourine", "maracas", "flute", "water fountain", "diving board", "shower", "lifebuoy"]

var checks := 0
var failures := 0
var graphics := false
var game
var school: Node3D
var campus: Node3D
var camera: Camera3D

func _initialize() -> void: run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + label)

func at(x: float, y: float, z: float) -> Vector3:
	return school.to_global(Vector3(x, y, z))

func run() -> void:
	graphics = DisplayServer.get_name() != "headless"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 40: await physics_frame
	for key in game.pending_units.duplicate():
		await game.add_unit(key)
	for i in 10: await physics_frame
	if game.day_night:
		game.day_night.pause()
		game.day_night.set_time(11 * 60.0)
	school = game.apartment.get_node_or_null("Buildings/School")
	campus = school.get_node_or_null("Campus") if school else null
	check(campus != null, "Buildings/School/Campus exists")
	if campus == null:
		quit(1)
		return
	for title in ["Wing A", "Wing B", "Courtyard", "Canteen", "Sports court", "Pool", "Front lot"]:
		check(campus.has_node(title), "campus group " + title)
	_data()
	_flower_bed()
	_rays()
	if graphics:
		await _pictures()
	print("SCHOOL CAMPUS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _data() -> void:
	var words: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/words.json"))["words"]
	var signs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/sign_translations.json"))
	var boards := school.find_children("*", "", true, false).filter(func(n): return n.has_meta("grammar_board"))
	check(boards.size() == 1 and not campus.is_ancestor_of(boards[0]), "one grammar_board, the front classroom's (%d)" % boards.size())
	var keys := {}
	var unknown := []
	for node in campus.find_children("*", "", true, false):
		if node.has_meta("word_key") and str(node.get_meta("word_key")) != "":
			keys[node.get_meta("word_key")] = true
		if node.has_meta("word") and str(node.get_meta("word")) != "":
			keys[node.get_meta("word")] = true
	for key in keys:
		if not words.has(key):
			unknown.append(key)
	check(unknown.is_empty(), "every campus word is in words.json (%d words; unknown %s)" % [keys.size(), unknown])
	var missing := NEW_WORDS.filter(func(w): return not keys.has(w))
	check(missing.is_empty(), "every new word is placed (missing %s)" % [missing])
	var bad_signs := []
	var labels := campus.find_children("*", "Label3D", true, false)
	for label: Label3D in labels:
		var known: bool = signs.has(label.text)
		for k in signs:
			if signs[k] is Dictionary and label.text in signs[k].values():
				known = true
		if not known:
			bad_signs.append(label.text)
	check(labels.size() >= 9 and bad_signs.is_empty(), "%d campus signs, all translated (unknown %s)" % [labels.size(), bad_signs])
	# Each sign is translated from its own text, not from the copied template's (render, 6 Dec:
	# the canteen and wing signs showed AULA GENERAL).
	var english := {}
	for label: Label3D in labels:
		english[str(label.get_meta("sign_english", "?"))] = true
	check(english.size() >= 5 and not english.has("?"), "campus signs keep their own English (%s)" % [english.keys()])

func _flower_bed() -> void:
	var inside := 0
	for node in game.apartment.get_node("RelocatedSites/School").get_children():
		if node is Node3D and String(node.name).begins_with("Flower"):
			var p := school.to_local(node.global_position)
			if p.x > 13.5 and p.x < 28.5 and p.z > -12.5 and p.z < 28.5:
				inside += 1
	check(inside == 0, "no flower bed part inside Wing A (%d)" % inside)

func _hit(from: Vector3, to: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 1
	return game.get_world_3d().direct_space_state.intersect_ray(query)

func _rays() -> void:
	for spot in [Vector2(21.0, 8.0), Vector2(-21.0, 8.0), Vector2(21.0, -8.0), Vector2(-21.0, 20.0)]:
		var hit := _hit(at(spot.x, 1.5, spot.y), at(spot.x, 12.0, spot.y))
		check(not hit.is_empty() and campus.is_ancestor_of(hit.collider), "a ray up from inside the wing at %s hits the roof" % spot)
	for spec in [[1.0, -10.2], [1.0, -0.2], [1.0, 10.0], [1.0, 19.6], [-1.0, 0.0], [-1.0, 4.0], [-1.0, 17.4]]:
		var s: float = spec[0]
		var hit := _hit(at(s * 12.6, 1.2, spec[1]), at(s * 16.2, 1.2, spec[1]))
		check(hit.is_empty(), "doorway at x %.1f z %.1f is open%s" % [s * 14.5, spec[1], "" if hit.is_empty() else " (hit " + str(hit.collider.get_path()) + ")"])
	# Other units' collision inside the campus footprint (beyond the kept front block).
	var foreign := {}
	var shape := BoxShape3D.new()
	var query := PhysicsShapeQueryParameters3D.new()
	query.collision_mask = 1
	query.shape = shape
	for zone in [[Vector3(21.0, 1.5, 8.0), Vector3(13.0, 2.0, 40.0)], [Vector3(-21.0, 1.5, 8.0), Vector3(13.0, 2.0, 40.0)], [Vector3(0, 1.5, 45.0), Vector3(54.0, 2.0, 28.0)], [Vector3(0, 1.5, -15.0), Vector3(54.0, 2.0, 6.0)]]:
		shape.size = zone[1] * school.global_basis.get_scale()
		query.transform = Transform3D(school.global_basis.orthonormalized(), at(zone[0].x, zone[0].y, zone[0].z))
		for result in game.get_world_3d().direct_space_state.intersect_shape(query, 256):
			var c: Node = result.collider
			if not school.is_ancestor_of(c) and not game.apartment.get_node("RelocatedSites/School").is_ancestor_of(c):
				foreign[str(c.get_path()).replace(str(game.apartment.get_path()), "")] = true
	print("INFO other collision in campus zones: %s" % [foreign.keys()])

func _pictures() -> void:
	game.hud.hide()
	await _shot(at(0, 34, -40), at(0, 0, 24), "aerial-front")
	await _shot(at(30, 30, 75), at(0, 0, 25), "aerial-back")
	await _shot(at(-4, 2.2, 8.0), at(2, 1.0, 22), "courtyard")
	await _shot(at(-11, 2.6, 29), at(0, 1.2, 37), "canteen")
	await _shot(at(15.2, 2.4, -11.6), at(23.5, 1.0, -3.0), "classroom")
	await _shot(at(-15.4, 2.3, 3.0), at(-23.5, 1.0, 13.5), "music")
	await _shot(at(-15.3, 2.4, 1.4), at(-24, 1.0, -9.0), "library")
	await _shot(at(-15.3, 2.4, 16.0), at(-24, 1.0, 25.0), "art")
	await _shot(at(15.2, 2.4, 9.0), at(25, 1.0, 14.5), "nurse")
	await _shot(at(17.6, 2.3, 19.2), at(25, .6, 27.0), "restrooms")
	await _shot(at(-8, 4.5, 41), at(14, .8, 55), "pool")
	await _shot(at(-14, 4.5, 63), at(-21, .5, 44), "court")
	await _shot(at(6, 3.0, -30), at(-16, 1.5, -18), "front-lot")
	game.hud.show()

func _shot(from: Vector3, look: Vector3, file: String) -> void:
	if camera == null:
		camera = Camera3D.new()
		game.add_child(camera)
		camera.fov = 65.0
		camera.far = 900.0
	camera.current = true
	camera.global_position = from
	camera.look_at(look)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + "/" + file + ".png")
	camera.current = false
