extends SceneTree
## The clay turtle, snake, lagoon fish and crabs in the full town (24 Dec 2026): word, name, place, size, click box,
## rig, blinking, movement within the home range, draws and triangles. Pictures instead: without --headless, `-- views <folder>`.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . --audio-driver Dummy \
##     --script res://docs/evidence/clay-water-animals-20261224/verify.gd [-- views <folder>]
const HOMES := {"Turtle": Vector2(-1, 154), "Snake": Vector2(-71.5, 110.5), "Fish": Vector2(-20, 112)}
const HEIGHTS := {"Turtle": .78, "Snake": .975, "Fish": .78}
var checks := 0
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	failed += int(not ok)
	print("PASS " if ok else "FAIL ", label)

static func cost(node: Node) -> Array:
	var draws := 0
	var triangles := 0
	for m: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if not m.visible or m.mesh == null: continue
		for s in m.mesh.get_surface_count():
			draws += 1
			triangles += (m.mesh.surface_get_array_index_len(s) if m.mesh.surface_get_array_index_len(s) > 0 else m.mesh.surface_get_array_len(s)) / 3
	return [draws, triangles]

func run() -> void:
	root.disable_3d = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 40: await process_frame
	main.day_night.set_time(11.0 * 60.0)
	main.day_night.pause()
	main.player.set_physics_process(false)
	main.interaction.set_physics_process(false)
	var town: Node3D = main.get_node("Apartment")
	var zoo: Node3D = town.get_node("ParkZoo")
	var crabs := town.get_node("Coast").find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n.get_script() != null and n.get_script().resource_path.ends_with("crab.gd"))
	var args := OS.get_cmdline_user_args()
	if args.has("views"):
		await views(main, town, zoo, crabs, args[args.find("views") + 1])
		quit()
		return
	for name: String in HOMES:
		var a: Node3D = zoo.get_node_or_null(name)
		check(a != null, name + " is in the zoo")
		if a == null: continue
		var word: String = a.get_meta("word_key", "")
		check(word == name.to_lower() and main.vocabulary.has(word), "%s: word '%s'" % [name, word])
		main.interaction.show_word(a)
		check(main.hud.current_spanish == main.vocabulary.get(word, "?"), "%s: study card" % name)
		check(a.get("_configured") == true and a.is_in_group("wandering_animals"), "%s: wanders" % name)
		check(Vector2(a.home.x, a.home.z).distance_to(HOMES[name]) < .01, "%s: home kept" % name)
		var rig := a.get_node_or_null("Clay" + name)
		check(rig != null and rig.is_in_group("clay_animals") and rig.has_node("Head/LeftEye") and rig.has_node("Head/RightEye"), "%s: rig that blinks" % name)
		var box: AABB = a.call("_visible_bounds")
		check(absf(box.size.y * a.scale.y - HEIGHTS[name]) < .02, "%s: %.3f high" % [name, box.size.y * a.scale.y])
		var shape: CollisionShape3D = a.get_node("VocabularyArea").get_child(0)
		check((shape.shape as BoxShape3D).size.distance_to(box.size) < .06, "%s: click box fits" % name)
		print("COST %s: %d draws, %d triangles near" % ([name] + cost(rig)))
	var fish: Node3D = zoo.get_node("Fish")
	var water: MeshInstance3D = town.get_node("PublicGarden/Public Garden lagoon")
	var top: float = (fish.global_transform * (fish.call("_visible_bounds") as AABB)).end.y
	check(top < (water.global_transform * water.get_aabb()).end.y, "Fish: %.3f under the surface" % ((water.global_transform * water.get_aabb()).end.y - top))
	check(fish.get_node_or_null("FigureBlocker") == null, "Fish: not solid")
	check(crabs.size() == 10, "%d crabs" % crabs.size())
	var good := 0
	for c: Node3D in crabs:
		var body: MeshInstance3D = c.get_node("Body")
		good += int(c.get_meta("word_key") == "crab" and c.has_node("VocabularyArea") and body.mesh == c.MESH and absf(body.mesh.get_aabb().size.y * c.scale.y - .78) < .01)
	check(good == 10, "crabs with their word, click box and height: %d" % good)
	print("COST crab: %d draws, %d triangles near" % cost(crabs[0].get_node("Body").get_parent()))
	# Two minutes of wandering, faster than life: far animals rest, so the check does not ask where the camera is.
	for n in get_nodes_in_group("wandering_animals"): n.set_process(false)
	var movers: Array = HOMES.keys().map(func(name: String) -> Node: return zoo.get_node(name))
	var far := {}
	for n in movers:
		n.set_process(false)
		far[n] = 0.0
	var start := {}
	var across := {}
	for c in crabs:
		c.set_process(false)
		start[c] = c.position
		across[c] = Vector2.ZERO
	var outside := 0
	for i in 7200:
		for n in movers:
			n._asleep = false
			n._sleep_check = 9.0
			n._process(1.0 / 60)
			outside += int(not n.inside(n.position))
			far[n] = maxf(far[n], Vector2(n.position.x - n.home.x, n.position.z - n.home.z).length())
		for c in crabs:
			c._process(1.0 / 60)
			var off: Vector3 = c.basis.inverse() * (c.position - c.home) * c.scale.x
			across[c] = across[c].max(Vector2(absf(off.x), absf(off.z)))
	check(outside == 0, "they stay inside their ranges")
	for name in HOMES: check(far[zoo.get_node(name)] > .25, "%s: walked %.2f from home" % [name, far[zoo.get_node(name)]])
	check(crabs.all(func(c) -> bool: return across[c].x > .6 and across[c].x < .72 and across[c].y < .01), "crabs run sideways only")
	print("WATER ANIMALS: %d checks, %d failed" % [checks, failed])
	quit(failed)

func views(main: Node, town: Node3D, zoo: Node3D, crabs: Array, folder: String) -> void:
	main.player.visible = false
	Engine.max_fps = 0
	OS.low_processor_usage_mode = false
	var view := SubViewport.new()
	view.size = Vector2i(960, 600)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	view.world_3d = root.world_3d
	root.add_child(view)
	var cam := Camera3D.new()
	view.add_child(cam)
	cam.current = true
	for name in HOMES:
		var a: Node3D = zoo.get_node(name)
		a.position = a.home
	var shots := {}
	var ahead := func(n: Node3D) -> Vector3: return n.global_basis.z.normalized()
	for name in ["Turtle", "Snake", "Fish"]:
		var a: Node3D = zoo.get_node(name)
		var f: Vector3 = ahead.call(a)
		var r := f.cross(Vector3.UP)
		var mid := a.global_position + Vector3(0, .5, 0)
		shots[name + "-near"] = [mid + f * 2.6 + r * 2.0 + Vector3(0, 1.0, 0), mid, 42.0]
		shots[name + "-play"] = [mid + f * 5.5 - r * 4.5 + Vector3(0, 2.6, 0), mid, 60.0]
	var fish: Node3D = zoo.get_node("Fish")
	shots["Fish-above"] = [fish.global_position + Vector3(.6, 6.5, 2.0), fish.global_position, 45.0]
	shots["Fish-side"] = [fish.global_position + Vector3(4.2, 2.2, .3), fish.global_position + Vector3(0, .4, 0), 45.0]
	for k in [0, 4, 8]:
		var c: Node3D = crabs[k]
		var f: Vector3 = ahead.call(c)
		var mid := c.global_position + Vector3(0, .45, 0)
		shots["Crab%d-near" % k] = [mid + f * 2.8 + f.cross(Vector3.UP) * 1.2 + Vector3(0, 1.0, 0), mid, 42.0]
		shots["Crab%d-play" % k] = [mid + f * 6.5 - f.cross(Vector3.UP) * 3.0 + Vector3(0, 2.6, 0), mid, 60.0]
	# Beside their neighbours, at playing distance.
	var snake: Node3D = zoo.get_node("Snake")
	var lion: Node3D = zoo.get_node("Lion")
	var between := (snake.global_position + lion.global_position) * .5 + Vector3(0, .6, 0)
	var gap := (lion.global_position - snake.global_position).normalized().cross(Vector3.UP)
	shots["Beside-lion"] = [between + gap * 11.0 + Vector3(0, 3.4, 0), between, 60.0]
	shots["Beside-lion2"] = [between - gap * 11.0 + Vector3(0, 3.4, 0), between, 60.0]
	for title in shots:
		var s: Array = shots[title]
		cam.fov = s[2]
		cam.look_at_from_position(s[0], s[1])
		main.player.global_position = s[0]
		for i in 6:
			await process_frame
			RenderingServer.force_draw(false)
		var image := view.get_texture().get_image()
		image.convert(Image.FORMAT_RGB8)
		image.save_jpg(folder + "/" + title + ".jpg", .9)
		print("VIEW %s: %d draws, %d triangles" % [title, view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)])
