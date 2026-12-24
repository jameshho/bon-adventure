extends SceneTree
## Every clay animal just where its far version takes over (README.md here): the near and the far version
## from the same spot, on the phone (450 lines of 3D picture) and the Mac (900 lines), camera as in the game (70 degrees).
## Prints the swap distance, how much of the animal's picture changes and, as a yardstick, how much changes when
## the camera moves a third of a point; saves the pairs, enlarged, to user://swap_<phone|mac>.png.
## HOME=<scratch>/home godot --path . --audio-driver Dummy --script res://docs/evidence/speed-2-20261224/swap_pictures.gd
const FOLDER := "res://scenes/animals/"
const PLAIN := ["hen", "chick", "rooster", "monkey"]
const TILE := 200

func _initialize() -> void:
	run.call_deferred()

func shot(view: SubViewport, threshold: float) -> Array:
	view.mesh_lod_threshold = threshold
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	return [view.get_texture().get_image(), view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)]

func run() -> void:
	var names: Array = Array(DirAccess.get_directories_at(FOLDER + "clay_meshes")).filter(func(f: String) -> bool: return f.ends_with("_rig") or f in PLAIN)
	for screen in [["phone", 450], ["mac", 900]]:
		var view := SubViewport.new()
		view.size = Vector2i(int(screen[1] * 2.1), screen[1])
		view.own_world_3d = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var world := WorldEnvironment.new()
		world.environment = Environment.new()
		world.environment.background_mode = Environment.BG_COLOR
		world.environment.background_color = Color("8fb060")
		world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		world.environment.ambient_light_color = Color("c8d4e6")
		world.environment.ambient_light_energy = 0.7
		view.add_child(world)
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-50, 40, 0)
		view.add_child(sun)
		var camera := Camera3D.new()
		camera.fov = 70.0
		view.add_child(camera)
		var sheet := Image.create(TILE * 10, TILE * ceili(names.size() / 5.0), false, Image.FORMAT_RGB8)
		var worst := 0.0
		var sums := [0.0, 0.0, 0.0]
		for n in names.size():
			var animal: String = names[n].trim_suffix("_rig")
			var path := FOLDER + animal + ("_clay_rigged.scn" if names[n].ends_with("_rig") else "_clay.tscn")
			var model: Node3D = (load(path) as PackedScene).instantiate()
			for player in model.find_children("*Animator*", "Node", true, false): player.free()
			view.add_child(model)
			var box := AABB()
			for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
				box = box.merge(mesh.global_transform * mesh.get_aabb())
			var centre := box.get_center()
			var side := Vector3(0.75, 0.25, -0.65).normalized()
			# Out from the animal until every far version that will be taken here is in.
			var distance := box.size.length()
			var pair: Array = []
			var first := 0.0
			while distance < 60.0:
				camera.position = centre + side * distance
				camera.look_at(centre)
				var near: Array = await shot(view, 0.0)
				var far: Array = await shot(view, 1.0)
				if first == 0.0 and far[1] < near[1]: first = distance
				if far[1] < near[1] * 0.6 or (first > 0.0 and distance > first * 2.0):
					pair = [near, far]
					break
				distance *= 1.12
			if pair.is_empty():
				print("SWAP %s %s: no far version" % [screen[0], animal])
				model.free()
				continue
			# The yardstick: the near version again, the camera a third of a point to the side.
			camera.position += camera.basis.x * (1.4 * distance / screen[1] / 3.0)
			var moved: Image = (await shot(view, 0.0))[0]
			var size := clampi(int(box.size.length() / (1.4 * distance) * screen[1] * 1.15), 8, screen[1])
			var frame := Rect2i(view.size / 2 - Vector2i(size, size) / 2, Vector2i(size, size))
			var total := 0
			var changed := 0
			var by_moving := 0
			var tiles: Array = [pair[0][0].get_region(frame), pair[1][0].get_region(frame)]
			for y in size:
				for x in size:
					var a: Color = tiles[0].get_pixel(x, y)
					var b: Color = tiles[1].get_pixel(x, y)
					var d := maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))
					total += int(a.r8 != 0x8f or a.g8 != 0xb0)
					changed += int(d > 0.1)
					var c := moved.get_pixel(x + frame.position.x, y + frame.position.y)
					by_moving += int(maxf(absf(a.r - c.r), maxf(absf(a.g - c.g), absf(a.b - c.b))) > 0.1)
			var share := 100.0 * changed / maxf(total, 1.0)
			worst = maxf(worst, share)
			sums[0] += share
			sums[1] += 100.0 * by_moving / maxf(total, 1.0)
			sums[2] += 1.0
			print("SWAP %s %s: first at %.1f m, compared at %.1f m, %d -> %d triangles, %d of %d points changed by over 10 %% (%.2f %%; a third of a point of camera movement: %.2f %%)" % [screen[0], animal, first, distance, pair[0][1], pair[1][1], changed, total, share, 100.0 * by_moving / maxf(total, 1.0)])
			for k in 2:
				tiles[k].convert(Image.FORMAT_RGB8)
				tiles[k].resize(TILE, TILE, Image.INTERPOLATE_NEAREST)
				sheet.blit_rect(tiles[k], Rect2i(0, 0, TILE, TILE), Vector2i((n % 5) * 2 * TILE + k * TILE, n / 5 * TILE))
			model.free()
		sheet.save_png("user://swap_%s.png" % screen[0])
		print("SWAP %s: average %.1f %%, worst %.1f %%; by moving a third of a point %.1f %%" % [screen[0], sums[0] / sums[2], worst, sums[1] / sums[2]])
		view.free()
	quit()
