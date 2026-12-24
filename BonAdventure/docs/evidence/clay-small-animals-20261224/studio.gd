extends SceneTree
## Studio pictures: rows of [scene, ...], five views each (front 3/4, front, side, back, rear 3/4), same camera.
##   godot --path . --script .../studio.gd -- out.png scene.scn [scene.scn ...] [--height .78] [--only 0,2]
const BG := Color("f3ede2")
const VIEWS := [Vector3(-.75, .22, -.85), Vector3(0, .1, -1), Vector3(-1, .08, 0), Vector3(0, .15, 1), Vector3(.8, .3, .7)]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var out: String = args.pop_front()
	var views := range(5)
	if args.has("--only"):
		views = Array(args[args.find("--only") + 1].split(",")).map(func(s): return int(s))
		args.resize(args.find("--only"))
	var side := 460 if views.size() > 3 else 800
	root.size = Vector2i(side, side)
	physics_interpolation = false
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = BG
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("fff1e0")
	env.environment.ambient_light_energy = .42
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 150, 0)
	sun.light_energy = .62
	sun.shadow_enabled = true
	root.add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 24
	root.add_child(cam)
	var sheet := Image.create(side * views.size(), side * args.size(), false, Image.FORMAT_RGBA8)
	for row in args.size():
		var model: Node3D = load(args[row]).instantiate()
		root.add_child(model)
		var box := AABB()
		for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			var b := model.global_transform.affine_inverse() * mi.global_transform * mi.get_aabb()
			box = b if box.size == Vector3.ZERO else box.merge(b)
		var old := model.has_node("Part00")
		for i in views.size():
			var d: Vector3 = VIEWS[views[i]].normalized()
			if old: d *= Vector3(-1, 1, -1)
			var mid := model.global_transform * box.get_center()
			var reach := maxf(box.size.y, box.size.z * .82) * model.global_basis.get_scale().y
			cam.position = mid + d * reach * 3.4
			cam.look_at(mid)
			sun.rotation_degrees.y = rad_to_deg(atan2(d.x, d.z)) - 32.0   # over the camera's shoulder
			await process_frame
			for k in 3: RenderingServer.force_draw(false)   # a covered window never draws by itself
			var img := root.get_texture().get_image()
			img.convert(Image.FORMAT_RGBA8)
			img.resize(side, side)
			sheet.blit_rect(img, Rect2i(0, 0, side, side), Vector2i(i * side, row * side))
		model.free()
	sheet.save_png(out)
	quit()
