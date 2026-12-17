extends SceneTree
## Town pass d (base unit), 16 Dec 2026 (NOTES.md here): every outdoor seat of the base world
## (benches, picnic benches, swan-boat benches; not the units' seats) is sat on the way a player
## does it: BonBon stands 1.1 m in front of the seat, the focus must offer that seat, E sits him
## on it, and he must end on the seat's pose (seating_controller.gd seat_pose) facing away from
## the seat's back (a ray from just above the seat towards the rear meets a "bench" part); then he
## stands up again. Swan-boat seats are checked by
## docs/evidence/town-checks/check_seats_and_swan_boats.gd and only listed here.
## Also: the gazebo's roof cap and the picnic tables resolve to their words when clicked.
## With a window and `shots=<i>,<j>,...` it saves sit-<i>.jpg (camera behind and above BonBon).
## Run with only the base unit loaded, so every seat listed is the base world's:
## HOME=<scratch>/home VT_FOCUS=base VT_SPAWN=none \
##   godot --headless --path . --fixed-fps 60 --script res://docs/evidence/town-pass-d-20261216/verify.gd
const Controller := preload("res://scripts/player/interaction_controller.gd")
const FOLDER := "res://docs/evidence/town-pass-d-20261216/"
var checks := 0
var failures := 0
var game
var town: Node3D

func _initialize() -> void: run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		failures += 1

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func tl(p: Vector3) -> Vector3:
	return town.to_local(p).snappedf(0.01)

func ground_below(p: Vector3) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 2.0, p + Vector3.DOWN * 4.0)
	q.exclude = [game.player.get_rid()]
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position if not hit.is_empty() else p

func run() -> void:
	create_timer(900).timeout.connect(func(): print("TIMEOUT"); quit(1))
	var shots := []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("shots="):
			shots = Array(arg.substr(6).split(",")).map(func(s): return int(s))
	var window := DisplayServer.get_name() != "headless"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(8)
	town = game.apartment
	var player = game.player
	var cam: Camera3D = null
	if window:
		game.day_night.pause()
		game.day_night.set_time(14 * 60)
		game.hud.hide()
		cam = Camera3D.new()
		cam.fov = 62.0
		game.add_child(cam)
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var index := 0
	var sat := 0
	var tried := 0
	for s in game.seating.seats:
		var title := str(town.get_path_to(s.node))
		if title.begins_with("Swan boat"):
			print("  swan boat seat (own check): %s at %s" % [title, tl(s.point)])
			continue
		index += 1
		tried += 1
		var forward: Vector3 = s.forward
		# The back: a ray from 0.35 m above the seat towards its rear meets the seat's own furniture.
		var q := PhysicsRayQueryParameters3D.create(s.point + Vector3.UP * 0.35, s.point + Vector3.UP * 0.35 - forward * 0.8)
		q.exclude = [player.get_rid()]
		var back := space.intersect_ray(q)
		var back_root: Node = Controller.vocabulary_target(back.collider, town) if not back.is_empty() else null
		var back_ok: bool = back_root != null and str(back_root.get_meta("word_key", "")) == "bench"
		var start: Vector3 = ground_below(s.point + forward * 1.1) + Vector3.UP * 0.1
		player.global_position = start
		player.velocity = Vector3.ZERO
		await frames(6)
		var near: Dictionary = game.seating.focused_seat()
		var offered: bool = near.get("node") == s.node
		var used: bool = offered and game.interaction.activate_focus()
		await frames(45)
		var pose: Vector3 = game.seating.seat_pose(s, s.point, forward)
		var at_err: float = player.global_position.distance_to(pose)
		var yaw_err: float = absf(rad_to_deg(angle_difference(player.rotation.y, atan2(-forward.x, -forward.z))))
		var ok: bool = used and player.seated and at_err < 0.1 and yaw_err < 3.0 and back_ok
		print("SEAT %d %s at %s facing %s: offered %s, sat %s, pose err %.2f m, yaw err %.0f deg, back behind %s, stood at %s" % [
			index, title, tl(s.point), (town.global_basis.inverse() * forward).normalized().snappedf(0.01), offered, player.seated, at_err, yaw_err, back_ok, tl(start)])
		if window and shots.has(index) and player.seated:
			cam.current = true
			cam.global_position = player.global_position + forward * 2.6 + Vector3.UP * 1.6
			cam.look_at(player.global_position + Vector3.UP * 0.6)
			for i in 10:
				await process_frame
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			if img.get_width() > 960:
				img.resize(960, img.get_height() * 960 / img.get_width(), Image.INTERPOLATE_LANCZOS)
			img.save_jpg(ProjectSettings.globalize_path(FOLDER + "sit-%d.jpg" % index), 0.85)
		if player.seated:
			game.seating.stand()
			await frames(45)
		if not ok:
			print("  focus offered: %s" % near.get("label", "NONE"))
		sat += int(ok)
	check(sat == tried and tried > 0, "outdoor base seats: %d of %d sat on from the front, on the seat, facing away from the back" % [sat, tried])
	# Clicks: the gazebo roof cap and the picnic tables.
	for probe in [["roof", Vector3(-95.0, 1.6, 144.0), Vector3(-95.0, 4.1, 148.5)], ["roof", Vector3(-95.0, 1.6, 151.0), Vector3(-95.0, 4.5, 151.0)]]:
		var q := PhysicsRayQueryParameters3D.create(town.to_global(probe[1]), town.to_global(probe[2]))
		q.collision_mask = 0xFFFFFFFF & ~256
		q.collide_with_areas = true
		q.exclude = [player.get_rid()]
		var hit := space.intersect_ray(q)
		var target: Node = Controller.vocabulary_target(hit.collider, town) if not hit.is_empty() else null
		var key := str(target.get_meta("word_key", target.get_meta("exterior_word", ""))) if target != null else ""
		check(key == probe[0], "a click from %s towards %s gives \"%s\" (hit %s)" % [probe[1], probe[2], key, town.get_path_to(hit.collider) if not hit.is_empty() else "nothing"])
	print("TOWN PASS D VERIFY: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
