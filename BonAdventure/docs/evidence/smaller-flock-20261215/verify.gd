extends SceneTree
## Smaller hen-house flock (user, 15 Dec 2026, phone lag: "only three hens and then two chicks"):
## barn step `smaller_flock` (scripts/buildings/barn.gd). Checks: the hen house has exactly Hen 1,
## Hen 2, Hen 5, Chick 1 and Chick 2 (no rooster), every hen keeps the word hen, both chicks follow
## Hen 1, and the hen house still lays and has its crate. Headless: after 40 s of play the birds
## have moved, stayed in the hen yard and the chicks are near their hen. With a window it takes
## pictures instead of the movement checks.
##   HOME=<scratch> VT_SPAWN=none VT_NEARBY=0 godot --headless --fixed-fps 60 --path . --script res://docs/evidence/smaller-flock-20261215/verify.gd
##   HOME=<scratch> VT_SPAWN=none VT_NEARBY=0 godot --path . --resolution 1200x800 --audio-driver Dummy \
##     --script res://docs/evidence/smaller-flock-20261215/verify.gd
## Writes no saves of its own (an isolated HOME keeps the game's).
const OUT := "res://docs/evidence/smaller-flock-20261215"
const HenHouse := preload("res://scripts/world/hen_house.gd")

var checks := 0
var failures := 0
var game
var ap: Node3D
var camera: Camera3D

func _initialize() -> void: run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + label)

func town(x: float, y: float, z: float) -> Vector3:
	return ap.to_global(Vector3(x, y, z))

func run() -> void:
	var graphics := DisplayServer.get_name() != "headless"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 40: await physics_frame
	for key in game.pending_units.duplicate():
		await game.add_unit(key)
	for i in 10: await physics_frame
	if game.day_night:
		game.day_night.pause()
		game.day_night.set_time(11 * 60.0)
	ap = game.apartment
	var house: Node3D = ap.get_node("Barn/Hen house")
	var birds: Array = house.get_node("Hens").get_children()
	var names: Array = birds.map(func(b): return str(b.name))
	names.sort()
	check(names == ["Chick 1", "Chick 2", "Hen 1", "Hen 2", "Hen 5"], "the flock is 3 hens and 2 chicks %s" % [names])
	var hens := birds.filter(func(b): return str(b.name).begins_with("Hen "))
	var chicks := birds.filter(func(b): return str(b.name).begins_with("Chick "))
	check(birds.all(func(b): return b.is_in_group("wandering_animals")), "every bird wanders")
	check(hens.all(func(b): return str(b.get_meta("word_key", "")) == "hen"), "every hen has the word hen")
	check(chicks.all(func(b): return b.get("_leader") != null and str(b.get("_leader").name) == "Hen 1"), "both chicks follow Hen 1")
	check(house.has_node("Egg crate") and house.get_node("Egg spots").get_child_count() > 0, "the egg crate and egg spots are still there")
	var start := {}
	for b in birds:
		start[b] = b.position
	var farthest := {}
	# Animals far from the camera sleep (park_animals.gd SLEEP_DISTANCE): watch from the yard.
	if not graphics:
		camera = Camera3D.new()
		game.add_child(camera)
		camera.global_position = town(79.5, 6.5, 88.5)
		camera.current = true
	if graphics:
		await _shot(town(79.5, 6.5, 88.5), town(79.5, .3, 77.5), "yard")
	var seconds := 6 if graphics else 40
	for second in seconds:
		for i in 60: await process_frame
		for b in start:
			farthest[b] = maxf(farthest.get(b, 0.0), b.position.distance_to(start[b]))
		if graphics and second == 3:
			await _shot(town(75.5, 2.4, 84.0), town(75.8, .3, 78.5), "chicks")
	if graphics:
		print("SMALLER FLOCK: %d checks, %d failures (pictures only; movement checked headless)" % [checks, failures])
		quit(1 if failures > 0 else 0)
		return
	var moved := start.keys().filter(func(b): return farthest[b] > .3)
	print("farthest from start: ", ", ".join(start.keys().map(func(b): return "%s %.2f" % [b.name, farthest[b]])))
	check(moved.size() >= start.size() - 1, "%d of %d birds went more than 0.3 from their start in 40 s" % [moved.size(), start.size()])
	var yard: Rect2 = HenHouse.HEN_YARD
	check(birds.all(func(b): return yard.has_point(Vector2(b.position.x, b.position.z))), "every bird is in the hen yard")
	for c in chicks:
		var hen: Node3D = c.get("_leader")
		var gap := Vector2(c.position.x - hen.position.x, c.position.z - hen.position.z).length()
		check(gap < 4.0, "%s is %.2f from %s" % [c.name, gap, hen.name])
	print("SMALLER FLOCK: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _shot(from: Vector3, at: Vector3, file: String) -> void:
	if camera == null:
		camera = Camera3D.new()
		game.add_child(camera)
		camera.fov = 60.0
		camera.far = 900.0
	camera.current = true
	camera.global_position = from
	camera.look_at(at)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + "/" + file + ".png")  # converted to .jpg for the repo
	camera.current = false
