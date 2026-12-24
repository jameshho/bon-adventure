extends SceneTree
## One tree of each kind at 12, 30 and 60 m, by day and by night: arguments after --: <folder> <name>
const TREES := [["oak", Vector3(88.0, 0.1, 157.6), Vector3(-1, 0, .1)], ["maple", Vector3(88.6, 0, 172.5), Vector3(.1, 0, 1)], ["birch", Vector3(109.5, 0, 221.5), Vector3(-.15, 0, -1)], ["pine", Vector3(-65, .4, 156), Vector3(1, 0, -.35)]]
func _initialize(): run.call_deferred()
func frames(n):
	for i in n: await process_frame
func run():
	var a := OS.get_cmdline_user_args(); var out: String = a[0]; var tag: String = a[1]
	var game = load("res://scenes/main.tscn").instantiate(); root.add_child(game); await frames(60)
	var town: Node3D = game.apartment
	var cam := Camera3D.new(); cam.near = .05; cam.far = game.player.camera.far; cam.fov = 60; game.add_child(cam)
	game.day_night.pause(); game.hud.hide(); game.interaction.set_physics_process(false); game.player.visible = false; game.player.set_physics_process(false)
	for hour in [11.0, 22.5]:
		game.day_night.set_time(hour * 60)
		for t in TREES:
			for d in [12.0, 30.0, 60.0]:
				var at: Vector3 = t[1] + (t[2] as Vector3).normalized() * d / 1.3 + Vector3.UP * 1.8
				cam.fov = 60.0 if d < 20 else (30.0 if d < 40 else 16.0)
				game.player.global_position = town.to_global(at) - Vector3.UP * 1.6
				cam.current = true
				cam.look_at_from_position(town.to_global(at), town.to_global(t[1] + Vector3.UP * 3.6))
				await frames(20)
				for i in 3: RenderingServer.force_draw(false)
				var im := root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8)
				im.save_jpg("%s/%s_%s_%s_%d.jpg" % [out, tag, "day" if hour < 12 else "night", t[0], int(d)], .9)
	print("DONE"); quit()
