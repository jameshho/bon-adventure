extends SceneTree
## Each rig walking (six moments of one stride, from the side and the front), then mid-blink with the head turned.
##   godot --path . --script .../motion.gd -- out.png rig.scn [rig.scn ...]
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var out: String = args.pop_front()
	var side := 330
	root.size = Vector2i(side, side)
	physics_interpolation = false
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("cfdcb8")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("fff1e0")
	env.environment.ambient_light_energy = .42
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.light_energy = .62
	sun.shadow_enabled = true
	root.add_child(sun)
	var floor := MeshInstance3D.new()
	floor.mesh = PlaneMesh.new()
	floor.mesh.size = Vector2(9, 9)
	floor.material_override = StandardMaterial3D.new()
	floor.material_override.albedo_color = Color("a9c46e")
	root.add_child(floor)
	var cam := Camera3D.new()
	cam.fov = 24
	root.add_child(cam)
	var sheet := Image.create(side * 6, side * 2 * args.size(), false, Image.FORMAT_RGBA8)
	for row in args.size():
		var rig: Node3D = load(args[row]).instantiate()
		root.add_child(rig)
		var life: Node = rig.get_node("ClayAnimator")
		life.set_process(false)
		life.speed_override = .6
		for k in 40: life.advance(.05)
		for k in 12:
			var i := k % 6
			life.phase = i / 6.0
			life.speed_override = 0.6
			life.advance(.0001)
			var d := Vector3(-1, .12, -.05) if k < 6 else Vector3(-.5, .25, -.9)
			if k >= 9:   # head turned and bowed, one with the eyes nearly shut
				life._yaw = deg_to_rad(life.head_turn_deg) * (1 if k == 9 else -1)
				life.eat = 1.0 if k == 11 else 0.0
				life._pose()
				for eye in ["LeftEye", "RightEye"]: rig.get_node("Head/" + eye).scale.y = .12 if k == 10 else 1.0
			cam.position = Vector3(0, .36, 0) + d.normalized() * 3.1
			cam.look_at(Vector3(0, .36, 0))
			sun.rotation_degrees = Vector3(-46, rad_to_deg(atan2(d.x, d.z)) - 32, 0)
			await process_frame
			for n in 3: RenderingServer.force_draw(false)
			var img := root.get_texture().get_image()
			img.convert(Image.FORMAT_RGBA8)
			img.resize(side, side)
			sheet.blit_rect(img, Rect2i(0, 0, side, side), Vector2i(i * side, (row * 2 + k / 6) * side))
		rig.free()
	sheet.save_png(out)
	quit()
