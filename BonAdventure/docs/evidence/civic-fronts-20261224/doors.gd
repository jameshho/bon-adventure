extends SceneTree
## The closed doors of hospital, airport, tower and school open and shut again exactly (needs a window; pictures of them open).
##   godot --path . --audio-driver Dummy --resolution 1280x720 --script res://docs/evidence/civic-fronts-20261224/doors.gd -- out=<folder>
const EYES := {"hospital": [Vector3(65, 1.7, 215.5), Vector3(65, 1.7, 221)], "airport": [Vector3(-96, 1.7, 229.5), Vector3(-96, 1.7, 235.9)],
	"tower": [Vector3(-74.05, 1.7, 240.5), Vector3(-74.05, 1.6, 245)], "school": [Vector3(10, 1.7, 215.5), Vector3(10, 1.7, 221)]}
func _initialize(): run.call_deferred()
func frames(n):
	for i in n: await process_frame
func run():
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(100)
	var town: Node3D = game.apartment
	var cam := Camera3D.new()
	cam.fov = 68
	game.add_child(cam)
	game.day_night.pause(); game.day_night.set_time(11 * 60)
	game.hud.hide(); game.interaction.set_physics_process(false)
	game.player.visible = false; game.player.set_physics_process(false)
	var bad := 0
	var doors := town.find_children("*", "Node3D", true, false).filter(func(n): return n.has_method("open") and n.has_method("shut") and n.get("look") == "shop")
	print("DOORS with the shop look: ", doors.size())
	if doors.size() != 8: bad += 1  # four shops, four here
	for key in EYES:
		var eye: Vector3 = town.to_global(EYES[key][0])
		doors.sort_custom(func(a, b): return a.global_position.distance_to(eye) < b.global_position.distance_to(eye))
		var door: Node3D = doors[0]
		game.player.global_position = eye - Vector3.UP * 1.6
		cam.current = true
		cam.look_at_from_position(eye, town.to_global(EYES[key][1]))
		var before := {}
		for leaf in door._leaves: before[leaf] = leaf.transform
		await door.open(true)
		var moved := 0
		for leaf in before: moved += int(not leaf.transform.is_equal_approx(before[leaf]))
		await frames(20)
		for i in 4: RenderingServer.force_draw(false)
		if out: root.get_texture().get_image().save_jpg("%s/open_%s.jpg" % [out, key], .9)
		door.shut()
		await frames(4)
		var back := 0
		for leaf in before: back += int(leaf.transform.is_equal_approx(before[leaf]))
		var fine: bool = moved == before.size() and back == before.size() and moved > 0
		bad += int(not fine)
		print("DOOR %s: %d leaves, %d moved, %d back: %s" % [key, before.size(), moved, back, "ok" if fine else "FAIL"])
	print("DOORS DONE, ", bad, " bad")
	quit(1 if bad else 0)
