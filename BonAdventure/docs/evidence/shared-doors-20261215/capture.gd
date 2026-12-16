extends SceneTree
## Views of the doors in doors.json (this folder), one sheet per unit: each door from its front
## and its back shut, then from both sides open. Writes docs/evidence/shared-doors-20261215/<unit>.jpg
## (overwrites). Graphical run:
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --path . --resolution 1280x960 \
##     --script res://docs/evidence/shared-doors-20261215/capture.gd [-- police airport ...]
const DoorAnimator := preload("res://scripts/core/door_animator.gd")
const FOLDER := "res://docs/evidence/shared-doors-20261215/"
const CELL := Vector2i(400, 300)
var game
var cam: Camera3D

func _initialize(): run.call_deferred()

func vec(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])

func shot(parent: Node3D, d: Dictionary, side: float) -> Image:
	var line := []
	var door := parent.get_node_or_null(d.door) as Node3D
	for point in d.through:
		line.append(door.transform * vec(point) if d.get("door_space", false) and door != null else vec(point))
	var middle: Vector3 = parent.to_global(line[line.size() / 2])
	var n: Vector3 = (parent.to_global(line[line.size() - 1]) - parent.to_global(line[0])).normalized()
	var dist: float = d.get("dist", 4.4)
	if side > 0.0:
		dist = d.get("dist_back", dist)
	var target := middle + Vector3(0, float(d.get("look_y", 1.5)), 0)
	cam.look_at_from_position(target + n * side * dist + Vector3(0, 0.5, 0), target)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.resize(CELL.x, CELL.y)
	return img

func run() -> void:
	var only := Array(OS.get_cmdline_user_args())
	var doors: Array = JSON.parse_string(FileAccess.get_file_as_string(FOLDER + "doors.json"))
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.player.set_physics_process(false)
	game.interaction.set_physics_process(false)
	for i in 3: await physics_frame
	game.day_night.set_time(game.day_night.DAY_MINUTES * 0.5)
	game.day_night.pause()
	game.hud.visible = false
	game.player.global_position = Vector3(0, 400, 0)
	cam = Camera3D.new()
	cam.fov = 60
	game.add_child(cam)
	cam.current = true
	var town: Node3D = game.apartment
	var by_unit := {}
	for d in doors:
		if only.is_empty() or only.has(d.unit):
			if not by_unit.has(d.unit): by_unit[d.unit] = []
			by_unit[d.unit].append(d)
	for unit in by_unit:
		var shots: Array[Image] = []
		for d in by_unit[unit]:
			var parent := town.get_node_or_null(d.parent) as Node3D
			if parent == null:
				continue
			shots.append(await shot(parent, d, -1.0))
			shots.append(await shot(parent, d, 1.0))
			var door := parent.get_node_or_null(d.door)
			var leaf: Node3D = door.get_node_or_null(d.leaves[0]) if door != null else null
			if leaf != null and game.doors.has(leaf):
				DoorAnimator.toggle(game, leaf)
				for i in 240: DoorAnimator.animate(game, 1.0 / 30.0)
			shots.append(await shot(parent, d, -1.0))
			shots.append(await shot(parent, d, 1.0))
			if leaf != null and game.doors.has(leaf):
				DoorAnimator.toggle(game, leaf)
				for i in 240: DoorAnimator.animate(game, 1.0 / 30.0)
		if shots.is_empty():
			continue
		var cols := 4
		var rows := ceili(shots.size() / float(cols))
		var sheet := Image.create(CELL.x * cols, CELL.y * rows, false, shots[0].get_format())
		for i in shots.size():
			sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, CELL), Vector2i((i % cols) * CELL.x, (i / cols) * CELL.y))
		sheet.save_jpg(FOLDER + unit + ".jpg", 0.85)
		print("SHARED DOORS CAPTURE: ", unit, " ", shots.size(), " views")
	quit()
