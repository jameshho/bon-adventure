extends SceneTree
## The clay cat, rabbit, field mouse, turtle, snake, fish and crabs in the full town: same names, words, metas,
## homes and sizes as the ball animals (before.json), a fitted pick area, a study card, wandering inside the
## habitat with moving legs, feeding, blinking, and none of the old pieces left. Isolated HOME, VT_FOCUS=all VT_SPAWN=none.
##   godot --path . --script .../verify.gd -- check                    compares with before.json
##   godot --path . --script .../verify.gd -- record <file.json>       writes what stands now
##   godot --path . --script .../verify.gd -- beside <file.jpg>        the new animals between their clay neighbours
##   godot --path . --script .../verify.gd -- pictures <folder> <tag>  views and their draws and triangles
const HERE := "res://docs/evidence/clay-small-animals-20261224/"
const ZOO := ["Cat", "Rabbit", "Field Mouse", "Turtle", "Snake", "Fish"]
const VIEWS := {"cat": ["Cat", 2.6], "rabbit": ["Rabbit", 2.6], "field_mouse": ["Field Mouse", 2.6], "turtle": ["Turtle", 2.8], "snake": ["Snake", 3.6], "fish": ["Fish", 2.6],
	"cat_walk": ["Cat", 8.0], "rabbit_walk": ["Rabbit", 8.0], "mouse_walk": ["Field Mouse", 8.0], "turtle_walk": ["Turtle", 8.0], "snake_walk": ["Snake", 9.0], "crab": ["../Coast/Crab", 3.0], "crab_walk": ["../Coast/Crab", 7.0]}
var failures := 0
var passed := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failures += 1
		print("FAIL: " + label)

func bounds(node: Node3D) -> AABB:
	var out := AABB()
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if not mi.visible or mi.mesh == null: continue
		var b := node.global_transform.affine_inverse() * mi.global_transform * mi.get_aabb()
		out = b if out.size == Vector3.ZERO else out.merge(b)
	return out

func facts(node: Node3D) -> Dictionary:
	var box := bounds(node)
	var tris := 0
	var draws := 0
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if not mi.visible or mi.mesh == null: continue
		tris += mi.mesh.get_faces().size() / 3
		draws += mi.mesh.get_surface_count()
	var home: Vector3 = node.get("home")
	return {"word": node.get_meta("word_key", ""), "home": [home.x, home.y, home.z], "sole": home.y + box.position.y * node.scale.y,
		"size": [box.size.x * node.scale.x, box.size.y * node.scale.y, box.size.z * node.scale.z], "triangles": tris, "draws": draws,
		"index": node.get_index(), "blocker": node.get_meta("figure_blocker", true), "footprint": node.get("footprint")}

func run() -> void:
	var args := Array(OS.get_cmdline_user_args())
	root.size = Vector2i(1280, 720)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in range(40): await process_frame
	game.day_night.set_time(11.0 * 60.0)
	game.day_night.pause()
	game.player.set_physics_process(false)
	game.interaction.set_physics_process(false)
	var town: Node3D = game.apartment
	var zoo: Node3D = town.get_node("ParkZoo")
	var all := {}
	for key in ZOO: all[key] = zoo.get_node(key)
	for crab in town.find_children("Crab*", "Node3D", true, false):
		if crab.get_meta("word_key", "") == "crab": all[str(town.get_path_to(crab))] = crab
	var now := {}
	for key in all: now[key] = facts(all[key])
	if args[0] == "record":
		FileAccess.open(args[1], FileAccess.WRITE).store_string(JSON.stringify(now, "\t"))
		print("RECORDED ", now.size())
	elif args[0] == "pictures":
		await pictures(game, zoo, args[1], args[2])
	elif args[0] == "beside":
		root.size = Vector2i(1800, 1000)
		await beside(game, zoo, args[1])
	else:
		await compare(game, all, now)
		print("CLAY SMALL ANIMALS: %d passed, %d failed" % [passed, failures])
	quit(1 if failures > 0 else 0)

func compare(game, all: Dictionary, now: Dictionary) -> void:
	var before: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HERE + "before.json"))
	check(before.size() == now.size(), "as many animals as before (%d, %d)" % [before.size(), now.size()])
	for key: String in before:
		if not now.has(key):
			check(false, "missing " + key)
			continue
		var node: Node3D = all[key]
		var b: Dictionary = before[key]
		var n: Dictionary = now[key]
		check(n.word == b.word and n.index == int(b.index) and n.blocker == b.blocker, "same word, place in the scene and blocking " + key)
		check(absf(n.home[0] - b.home[0]) < .01 and absf(n.home[2] - b.home[2]) < .01, "same home " + key)
		# The old turtle stood on the lagoon's surface; the clay one lies TURTLE_DIP (.235) lower, in it up to the belly.
		check(absf(n.sole - b.sole + (.235 if key == "Turtle" else 0.0)) < .02 or key == "Fish", "feet at the same height %s %.3f %.3f" % [key, n.sole, b.sole])
		if key in ZOO:
			check(absf(n.size[1] - b.size[1]) < .02, "same shown height %s %.3f %.3f" % [key, n.size[1], b.size[1]])
		if not key in ZOO or key == "Fish":   # the others go by height; the old turtle was a short dome, .83 long
			check(maxf(n.size[0], n.size[2]) > maxf(b.size[0], b.size[2]) * .85 and maxf(n.size[0], n.size[2]) < maxf(b.size[0], b.size[2]) * 1.2, "about as long as before %s %s %s" % [key, n.size, b.size])
		check(n.draws <= b.draws, "no more pieces to draw %s %d %d" % [key, n.draws, b.draws])
		check(node.find_children("Part0*", "", true, false).is_empty() and node.find_children("*CSG*", "", true, false).is_empty(), "old balls gone " + key)
		game.interaction.show_word(node)
		check(game.hud.current_spanish == game.vocabulary[n.word], "study card " + key)
	# Two simulated minutes: containment, movement, moving legs.
	for key in ZOO:
		var node: Node3D = all[key]
		var life: Node = node.find_child("ClayAnimator", true, false)
		node.set_process(false)
		check(node.get("_configured") == true, "wanders " + key)
		node._asleep = false
		var far := 0.0
		var swing := 0.0
		var bone := -1
		if life != null:
			life.set_process(false)
			bone = life.skeleton.find_bone(life.legs[0]) if life.legs.size() > 0 else -1
		for i in 3600:
			node._sleep_check = 9.0
			node._asleep = false
			node._process(1.0 / 30)
			if life != null:
				life.advance(1.0 / 30)
				if bone >= 0: swing = maxf(swing, rad_to_deg(life.skeleton.get_bone_pose_rotation(bone).get_angle()))
			if not node.inside(node.position): check(false, "stays in its place " + key)
			far = maxf(far, Vector2(node.position.x - node.home.x, node.position.z - node.home.z).length())
		check(far > .25, "walks about %s %.2f" % [key, far])
		if key in ZOO.slice(0, 3): check(swing > 15.0, "legs swing %s %.1f" % [key, swing])
		print("%s walked %.2f, legs %.1f deg" % [key, far, swing])
		if key == "Fish": continue
		check(node.find_child("LeftEye", true, false) != null and node.find_child("RightEye", true, false) != null, "eyes that can blink " + key)
		if life == null: continue
		check(life.get_parent().is_in_group("clay_animals"), "blinks with the others " + key)
		node.offer_food(node.position + Vector3(0, 0, .8), true)
		var bow := 0.0
		for i in 400:
			node._process(1.0 / 30)
			bow = maxf(bow, life.eat)
		check(bow > .5 and not node.feeding(), "eats and is done %s %.2f" % [key, bow])

## Everybody in two rows on the zoo's Wildlife Plains, new ones between their clay neighbours.
func beside(game, zoo: Node3D, file: String) -> void:
	physics_interpolation = false
	game.player.get_node("Visual").hide()
	for layer in game.find_children("*", "CanvasLayer", true, false): layer.hide()
	var rows := [["Dog", "Cat", "Red Panda", "Rabbit", "Capybara", "Field Mouse", "Pig"], ["Sheep", "Turtle", "Duck", "Snake", "Fish", "../Coast/Crab"]]
	var sole: float = zoo.get_node("Capybara").home.y + bounds(zoo.get_node("Capybara")).position.y * zoo.get_node("Capybara").scale.y
	for node in zoo.get_children():
		if "home" in node and "state" in node:
			node.set_process(false)
			node.visible = false
	for r in 2:
		for i in rows[r].size():
			var node: Node3D = zoo.get_node(rows[r][i])
			node.set_process(false)
			node.visible = true
			if node.get_parent() != zoo: node.reparent(zoo)
			node.rotation = Vector3(0, .35, 0)
			var box := bounds(node)
			node.position = Vector3(-60.5 - i * 1.5 - r * .7, sole - box.position.y * node.scale.y, 117.6 + r * 2.0)
	var cam := Camera3D.new()
	game.add_child(cam)
	cam.current = true
	cam.fov = 56
	cam.global_position = zoo.to_global(Vector3(-65, 3.3, 124.6))
	cam.look_at(zoo.to_global(Vector3(-65, .35, 118.4)))
	for i in 40: await process_frame
	for i in 3: RenderingServer.force_draw(false)
	root.get_texture().get_image().save_jpg(file, .92)

func pictures(game, zoo: Node3D, folder: String, tag: String) -> void:
	physics_interpolation = false
	game.player.get_node("Visual").hide()
	for layer in game.find_children("*", "CanvasLayer", true, false): layer.hide()
	var cam := Camera3D.new()
	game.add_child(cam)
	cam.current = true
	cam.fov = 45
	var lines := {}
	for node in zoo.get_children():
		if "home" in node and "state" in node:
			node.set_process(false)
			node.position = node.home
	for view: String in VIEWS:
		var node: Node3D = zoo.get_node_or_null(VIEWS[view][0])
		if node == null: continue
		node.set_process(false)
		var far: float = VIEWS[view][1]
		var aim := node.global_transform * bounds(node).get_center()
		var front := node.global_basis.z.normalized()
		var side := node.global_basis.x.normalized()
		cam.position = aim + (front * .8 + side * .6).normalized() * far + Vector3.UP * (.35 * far if far < 5.0 else 1.6)
		cam.look_at(aim)
		for i in 12: await process_frame
		for i in 3: RenderingServer.force_draw(false)
		lines[view] = [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)]
		root.get_texture().get_image().save_jpg("%s/%s_%s.jpg" % [folder, view, tag], .9)
	print("VIEWS ", tag, " ", JSON.stringify(lines))
	FileAccess.open("%s/views_%s.json" % [folder, tag], FileAccess.WRITE).store_string(JSON.stringify(lines))
