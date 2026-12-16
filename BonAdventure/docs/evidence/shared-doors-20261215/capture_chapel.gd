extends SceneTree
## Views of the rebuilt chapel for the game guide (15 Dec 2026, docs/game/town.md "Chapel"):
## outside, nave and bell tower, at midday. Writes chapel_<name>.jpg in this folder (overwrites).
##   HOME=<scratch>/home VT_FOCUS=chapel VT_SPAWN=none godot --path . --audio-driver Dummy \
##     --always-on-top --resolution 1280x800 --script res://docs/evidence/shared-doors-20261215/capture_chapel.gd
const FOLDER := "res://docs/evidence/shared-doors-20261215/"
## [name, eye, target] in town coordinates (the chapel faces -z; nave x -85..-73, z 169..183).
const VIEWS := [
	["outside_front", Vector3(-79.0, 2.4, 154.5), Vector3(-80.5, 4.6, 170.0)],
	["outside_three_quarter", Vector3(-66.0, 5.5, 155.0), Vector3(-80.5, 4.0, 174.0)],
	["outside_tower_side", Vector3(-99.0, 5.0, 158.0), Vector3(-85.0, 5.5, 173.0)],
	["nave_to_altar", Vector3(-79.0, 2.0, 170.4), Vector3(-79.0, 2.2, 183.0)],
	["nave_to_door", Vector3(-76.0, 2.6, 182.2), Vector3(-80.5, 1.8, 170.0)],
]

func _initialize(): run.call_deferred()

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.player.set_physics_process(false)
	game.interaction.set_physics_process(false)
	for i in 3: await physics_frame
	game.day_night.set_time(game.day_night.DAY_MINUTES * 0.5)
	game.day_night.pause()
	game.hud.visible = false
	game.player.global_position = Vector3(0, 400, 0)
	var town: Node3D = game.apartment
	var cam := Camera3D.new()
	cam.fov = 62
	game.add_child(cam)
	cam.current = true
	var views := VIEWS.duplicate()
	# The bell, from inside the belfry and from the ladder below it.
	var chapel: Node3D = town.get_node("RelocatedSites/Chapel")
	for node in chapel.find_children("*", "", true, false):
		if node.get_script() != null and String(node.get_script().resource_path).ends_with("chapel_bell.gd"):
			var bell: Vector3 = town.to_local((node as Node3D).global_position)
			print("CHAPEL bell at ", bell)
			views.append(["tower_belfry", bell + Vector3(-7.5, 1.2, -8.5), bell + Vector3(0, -0.6, 0)])
			views.append(["tower_bell", bell + Vector3(-1.2, -1.5, -1.3), bell + Vector3(0, -0.5, 0)])
			break
	for view in views:
		cam.look_at_from_position(town.to_global(view[1]), town.to_global(view[2]))
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(FOLDER + "chapel_%s.jpg" % view[0], 0.88)
		print("CHAPEL view ", view[0])
	quit()
