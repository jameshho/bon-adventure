extends SceneTree
## The player as Santa: starts the whole town with an older save that holds another outfit, and checks that the
## winter town dresses the player in the costume and hat, that the saved outfit stays saved, and that a choice
## in a fitting room wins.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_FESTIVAL=winter godot --headless --path . --script res://docs/evidence/santa-hats-20261224/player.gd
##   VT_FESTIVAL=none   (the plain town: the saved outfit, no hat)
## With graphics and "-- out=<folder>": pictures standing, walking, sitting and riding, and the costume's cost
## ("quick": only standing and walking).
const SantaHat := preload("res://scripts/characters/santa_hat.gd")
const PlushCostume := preload("res://scripts/characters/plush_costume.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const SaveStore := preload("res://scripts/core/save_store.gd")
const SPECIES := ["pig", "lion", "bear", "cat", "samoyed", "sheep", "golden", "beagle", "crocodile"]
var checks := 0
var failures := 0
var game
var player
var out := ""
var view: SubViewport
var camera: Camera3D

func _initialize() -> void:
	run.call_deferred()

func check(label: String, ok: bool) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", label)

func frames(count: int) -> void:
	for i in count: await process_frame

func model() -> Node3D:
	return player.get_node("Visual/BonBon")

func wearing() -> String:
	var costume := model().get_node_or_null("Costume")
	return "" if costume == null else str(costume.get("outfit"))

func run() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
	var winter: bool = SantaHat.Festival.today() == "winter"
	var path := SaveStore.path(GameSettings.FILE)
	var kept: Variant = FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else null
	# An existing save: a police outfit, and nothing about winter.
	SaveStore.write_json(path, {"display": 1, "outfit": "police"}, "  ")
	var settings = GameSettings.shared()
	settings.load_saved()
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(60)
	player = game.player
	print("worn at the start: ", wearing())
	check("dressed at the start", wearing() == ("santa" if winter else "police"))
	check("a hat only in winter", SantaHat.wears(model()) == winter)
	check("the saved outfit is untouched", settings.outfit == "police")
	check("Santa in the wardrobe only in winter", PlushCostume.outfit_ids().has("santa") == winter)
	var others := 0
	for node in game.find_children("*", "Node3D", true, false):
		if node != model() and SantaHat.wears(node):
			others += 1
	check("nobody else wears a hat", others == 0 or SantaHat.NPCS)
	# A choice in a fitting room (fitting_booth.gd keep()).
	settings.set_outfit("teacher")
	settings.load_saved()
	check("the choice wins and is saved", settings.worn_outfit() == "teacher")
	check("winter keeps its own choice", settings.outfit == ("police" if winter else "teacher"))
	settings.set_outfit("")
	settings.load_saved()
	check("the own look can be chosen", settings.worn_outfit() == "")
	if out != "" and winter:
		await pictures()
	if kept == null:
		DirAccess.remove_absolute(path)
	else:
		FileAccess.open(path, FileAccess.WRITE).store_string(kept)
	print("the player as Santa, festival '%s': %d checks, %d failures" % [SantaHat.Festival.today(), checks, failures])
	quit(1 if failures else 0)

func shot(title: String) -> void:
	await frames(4)
	RenderingServer.force_draw(false)
	view.get_texture().get_image().save_jpg("%s/%s.jpg" % [out, title], .9)
	print("saved ", title)

func cost() -> Array:
	for i in 3:
		await process_frame
		RenderingServer.force_draw(false)
	var got := []
	for info in [RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME]:
		got.append(RenderingServer.viewport_get_render_info(view.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, info))
	return got

## The game's own camera.
func follow() -> void:
	camera.global_transform = player.camera.global_transform
	camera.fov = player.camera.fov

## The player seen from `angle` (degrees; 0 = the face).
func around(angle: float, distance := 4.4) -> void:
	var middle: Vector3 = model().global_position + model().global_basis.y.normalized() * 1.2
	var ahead: Vector3 = -player.visual.global_basis.z
	ahead.y = 0
	camera.fov = 50
	camera.global_position = middle + ahead.normalized().rotated(Vector3.UP, deg_to_rad(angle)) * distance + Vector3.UP * .5
	camera.look_at(middle)

func become(species: String) -> void:
	player.set_avatar(load("res://scenes/characters/%s_plush.tscn" % species))
	PlushCostume.dress_player(player, "santa")
	await frames(3)

func pictures() -> void:
	view = SubViewport.new()
	view.size = Vector2i(900, 640)
	view.world_3d = root.world_3d
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	camera = Camera3D.new()
	view.add_child(camera)
	camera.current = true
	PlushCostume.dress_player(player, "santa")
	await frames(5)
	follow()
	await shot("santa-game-view")
	paused = true
	var dressed := await cost()
	PlushCostume.undress(model())
	SantaHat._take_off(model())
	var plain := await cost()
	paused = false
	print("COST: as Santa %d draws, %d triangles; own look, no hat %d draws, %d triangles" % [dressed[0], dressed[1], plain[0], plain[1]])
	PlushCostume.dress_player(player, "santa")
	for angle in {"front": 0, "side": -90, "back": 180}.keys():
		around({"front": 0, "side": -90, "back": 180}[angle])
		await shot("santa-" + angle)
	Input.action_press("move_forward")
	await frames(25)
	around(35)
	await shot("santa-walking")
	Input.action_release("move_forward")
	if "quick" in OS.get_cmdline_user_args():
		return
	var bench: Dictionary = {}
	for seat in game.seating.seats:
		if is_instance_valid(seat.node) and not seat.get("bed", false) and seat.node.is_visible_in_tree() and game.seating.occupant(seat) == null and "ench" in str(seat.node.get_path()):
			bench = seat
			break
	if bench.is_empty():
		print("no bench")
	for species in SPECIES:
		await become(species)
		if not bench.is_empty():
			player.global_position = bench.point + bench.forward * .9
			await frames(8)
			if game.seating.sit_on(bench.node):
				await frames(110)
				around(30)
				await shot("sit-" + species)
				game.seating.stand()
				await frames(80)
			else:
				print("not seated: ", species)
		await ride("Motorcycle", species)
	await become("pig")
	for title in ["Car", "Helicopter", "SchoolBus"]:
		await ride(title, "pig")

func ride(title: String, species: String) -> void:
	var vehicle: Node3D = null
	for one in game.driveable_vehicles:
		if one.name == title: vehicle = one
	if vehicle == null:
		print("no ", title)
		return
	for turn in 8:
		player.global_position = vehicle.boarding_step_point() + Vector3.UP * .2 + Vector3(cos(turn * .8), 0, sin(turn * .8)) * .3 * turn
		await physics_frame
		game.board_vehicle(vehicle)
		if game.active_vehicle == vehicle: break
	if game.active_vehicle != vehicle:
		print("not boarded: ", title)
		return
	await frames(200)
	if species == "pig":
		follow()
		await shot("ride-%s-game" % title.to_lower())
		around(180)
		await shot("ride-%s-back" % title.to_lower())
	around(40)
	await shot("ride-%s-%s" % [title.to_lower(), species])
	for again in 3:
		if is_instance_valid(game.active_vehicle):
			game.toggle_vehicle()
			await frames(150)
