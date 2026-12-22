extends SceneTree
## Character review renders with the game's own daylight (day_night.gd), no town.
##  godot --path . --script cast.gd -- out=<dir> tag=<x> shots=lineup,big who=sheep,cat hour=12
const CAST := [["BonBon","pig"],["Leo","lion"],["Bruno","bear"],["Miso","cat"],["Sam","samoyed"],["Poppy","sheep"],["Twinkle","beagle"],["Cocodrilo","crocodile"],["Sunny","golden"]]
var vp: SubViewport
var cam: Camera3D
var stage: Node3D
var dn: Node
var opt := {"out":"", "tag":"now", "shots":"lineup", "who":"", "hour":"13", "costume":"", "bg":"meadow", "ids":""}
func _initialize() -> void: run.call_deferred()
func shot(file: String) -> void:
	for i in 4: await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	RenderingServer.force_draw(false)
	var img := vp.get_texture().get_image()
	img.save_png(opt.out + "/" + opt.tag + "-" + file + ".png")
	print("saved ", file)
func world(size: Vector2i) -> void:
	if vp != null: vp.free()
	vp = SubViewport.new(); vp.size = size; vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	stage = Node3D.new(); vp.add_child(stage)
	dn = load("res://scripts/world/day_night.gd").new()
	stage.add_child(dn)
	dn.setup(stage)
	dn.pause()
	dn.set_time(float(opt.hour) * 60.0)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new(); plane.size = Vector2(200, 200); ground.mesh = plane
	var gm := StandardMaterial3D.new(); gm.albedo_color = Color("9ccf72") if opt.bg == "meadow" else Color("cfc8ba"); gm.roughness = 1.0
	ground.material_override = gm; stage.add_child(ground)
	cam = Camera3D.new(); stage.add_child(cam); cam.current = true
func fig(entry: Array, at: Vector3, yaw := 0.0) -> Node3D:
	var f: Node3D = load("res://scenes/characters/%s_plush.tscn" % entry[1]).instantiate()
	f.position = at; f.rotation.y = yaw; f.set_meta("fig", true)
	stage.add_child(f)
	if opt.costume != "": load("res://scripts/characters/plush_costume.gd").dress(f, opt.costume)
	return f
func clear() -> void:
	for c in stage.get_children():
		if c.has_meta("fig"): c.free()
func aim(target: Vector3, dir: Vector3, dist: float, fov: float) -> void:
	cam.fov = fov; cam.position = target + dir.normalized() * dist; cam.look_at(target, Vector3.UP)
func run() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1); if kv.size() == 2: opt[kv[0]] = kv[1]
	var who := CAST.filter(func(c): return opt.who == "" or c[1] in opt.who.split(","))
	for s in opt.shots.split(","):
		match s:
			"lineup", "lineback", "lineside":
				world(Vector2i(420 * who.size(), 620))
				for i in who.size():
					fig(who[i], Vector3(((who.size() - 1) * 0.5 - i) * 2.4, 0, 0), {"lineup": 0.0, "lineback": PI, "lineside": -PI * 0.5}[s])
				cam.projection = Camera3D.PROJECTION_ORTHOGONAL
				cam.size = 2.4 * who.size() * 620.0 / (420.0 * who.size())
				cam.position = Vector3(0, 1.3 + 3, -40); cam.look_at(Vector3(0, 1.25, 0))
				await shot(s)
			"mix":
				world(Vector2i(1200, 500))
				for i in who.size(): fig(who[i], Vector3(3.2 - i * 2.4, 0, 0))
				var a: Node3D = load("res://scenes/animals/sheep_clay.tscn").instantiate(); a.set_meta("fig", true); stage.add_child(a)
				var box := AABB(); for m in a.find_children("*", "MeshInstance3D", true, false): box = box.merge(m.transform * m.get_aabb())
				a.scale = Vector3.ONE * 2.0 / box.size.y; a.position = Vector3(3.2 - who.size() * 2.4 - 0.3, 0, 0); a.rotation.y = 0.5
				aim(Vector3(0, 1.15, 0), Vector3(0, 0.12, -1), 12.0, 16)
				await shot("mix")
			"outfits":
				world(Vector2i(520, 560))
				for id in opt.ids.split(","):
					for v in [["f", Vector3(0, 0.12, -1)], ["q", Vector3(-0.8, 0.25, -1)]]:
						clear(); opt.costume = id; var f := fig(who[0], Vector3.ZERO)
						for i in 3: await process_frame
						aim(Vector3(0, 1.3, 0), v[1], 7.6, 24)
						await shot("o-" + id + "-" + v[0])
			"big":
				world(Vector2i(900, 900))
				for e in who:
					for v in [["front", Vector3(0, 0.12, -1)], ["quarter", Vector3(-0.75, 0.2, -1)], ["side", Vector3(-1, 0.12, 0)], ["back", Vector3(0.5, 0.2, 1)]]:
						clear(); fig(e, Vector3.ZERO)
						aim(Vector3(0, 1.2, 0), v[1], 7.6, 24)
						await shot(e[1] + "-" + v[0])
			"face":
				world(Vector2i(900, 700))
				for e in who:
					clear(); fig(e, Vector3.ZERO)
					aim(Vector3(0, 1.65, 0), Vector3(0, 0.05, -1), 6.5, 17)
					await shot(e[1] + "-face")
	quit()
