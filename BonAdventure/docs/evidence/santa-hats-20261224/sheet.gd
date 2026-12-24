extends SceneTree
## Contact sheets of every plush species with its Santa hat (scripts/characters/santa_hat.gd), no town.
##   HOME=<scratch>/home VT_FESTIVAL=winter godot --path . --script res://docs/evidence/santa-hats-20261224/sheet.gd -- out=<folder> [sheets=bare,police] [cell=250]
## One column per species; rows: front, front quarter, both sides, back, from above. A sheet is "bare" or an outfit.
const SPECIES := ["pig", "lion", "bear", "cat", "samoyed", "sheep", "golden", "beagle", "crocodile"]
const VIEWS := [Vector2(0, 0), Vector2(.7, .1), Vector2(PI * .5, 0), Vector2(-PI * .5, 0), Vector2(PI, .1), Vector2(.35, 1.1)]
const SantaHat := preload("res://scripts/characters/santa_hat.gd")
const STEP := 2.85
var opt := {"out": "user://", "sheets": "bare", "cell": "250", "who": ""}

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		opt[kv[0]] = kv[1]
	var who := SPECIES.filter(func(s: String) -> bool: return opt.who == "" or s in opt.who.split(","))
	var cell := int(opt.cell)
	for sheet in opt.sheets.split(","):
		var view := SubViewport.new()
		view.size = Vector2i(cell * who.size(), cell * VIEWS.size())
		view.own_world_3d = true
		view.msaa_3d = Viewport.MSAA_4X
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var stage := Node3D.new()
		view.add_child(stage)
		var light: Node = load("res://scripts/world/day_night.gd").new()
		stage.add_child(light)
		light.setup(stage)
		light.pause()
		light.set_time(13 * 60.0)
		var back := MeshInstance3D.new()
		back.mesh = QuadMesh.new()
		back.mesh.size = Vector2(200, 200)
		var grey := StandardMaterial3D.new()
		grey.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		grey.albedo_color = Color("a9b9c9")
		back.material_override = grey
		back.position.z = 30
		back.rotation.y = PI
		stage.add_child(back)
		for col in who.size():
			for row in VIEWS.size():
				var hold := Node3D.new()
				hold.position = Vector3(((who.size() - 1) * .5 - col) * STEP, ((VIEWS.size() - 1) * .5 - row) * STEP, 0)
				hold.basis = Basis(Vector3.RIGHT, -VIEWS[row].y) * Basis(Vector3.UP, VIEWS[row].x)
				stage.add_child(hold)
				var plush: Node3D = load("res://scenes/characters/%s_plush.tscn" % who[col]).instantiate()
				plush.position.y = -1.42
				hold.add_child(plush)
				# The hats of the others are off (NPCS): dress this one like the player.
				SantaHat._put_on.call_deferred(weakref(plush))
				if sheet != "bare":
					load("res://scripts/characters/plush_costume.gd").dress(plush, sheet)
		var camera := Camera3D.new()
		stage.add_child(camera)
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = STEP * VIEWS.size()
		camera.position = Vector3(0, 0, -30)
		camera.look_at(Vector3.ZERO)
		camera.current = true
		for i in 5: await process_frame
		RenderingServer.force_draw(false)
		view.get_texture().get_image().save_png(opt.out + "/sheet-" + sheet + ".png")
		print("saved ", sheet)
		view.free()
	quit()
