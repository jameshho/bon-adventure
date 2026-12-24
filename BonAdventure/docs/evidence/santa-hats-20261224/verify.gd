extends SceneTree
## For when the townspeople get their hats: needs NPCS := true in santa_hat.gd (off since 24 Dec 2026).
## Santa hats (scripts/characters/santa_hat.gd): everybody in the whole town wears exactly one in the winter
## town, nobody otherwise; outfits, avatars, far characters and measurements keep working.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_FESTIVAL=winter godot --headless --path . --script res://docs/evidence/santa-hats-20261224/verify.gd
##   VT_FESTIVAL=none   (the same command: the plain town, no hats)
## With graphics and "-- out=<folder>" it also takes pictures and measures draws with and without hats.
const SantaHat := preload("res://scripts/characters/santa_hat.gd")
const SculptCache := preload("res://scripts/characters/sculpt_cache.gd")
const PlushCostume := preload("res://scripts/characters/plush_costume.gd")
const HouseCharacters := preload("res://scripts/characters/house_characters.gd")
const InteractIcons := preload("res://scripts/ui/interact_badge.gd")
const SPECIES := ["pig", "lion", "bear", "cat", "samoyed", "sheep", "golden", "beagle", "crocodile"]
var checks := 0
var failures := 0
var game
var out := ""
var winter := false

func _initialize() -> void:
	run.call_deferred()

func check(label: String, ok: bool) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", label)

func frames(count: int) -> void:
	for i in count: await process_frame

func plushes(under: Node) -> Array:
	var found: Array = []
	for node in under.find_children("*", "Node3D", true, false):
		if SantaHat.FIT.has(SantaHat._species(node)) and node.scene_file_path != "":
			found.append(node)
	return found

func nose_of(plush: Node3D) -> MeshInstance3D:
	return plush.get_node(NodePath(SantaHat.FIT[SantaHat._species(plush)].nose))

## How many hats `plush` has: triangles beyond the bare nose, in hats.
func hats(plush: Node3D) -> float:
	if not SantaHat.wears(plush):
		return 0.0
	var size: int = (SantaHat._hat()[2] as PackedInt32Array).size()
	var bare: Mesh = plush.get_meta(SantaHat.BARE)
	return float(nose_of(plush).mesh.surface_get_array_index_len(0) - bare.surface_get_array_index_len(0)) / size

func one_hat(plush: Node3D, label: String) -> void:
	check("%s: %s hats" % [label, hats(plush)], hats(plush) == (1.0 if winter else 0.0))
	var other := SantaHat._headgear(plush).filter(func(piece) -> bool: return piece.visible == winter)
	check(label + ": old headgear", other.is_empty())
	check(label + ": one surface", nose_of(plush).mesh.get_surface_count() == 1)

func run() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
	winter = SantaHat.Festival.today() == "winter"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(60)
	# 1. Everybody who stands in the town.
	var all := plushes(game)
	for plush in all:
		if plush.get_node("Torso").get_child_count() > 0 and SculptCache.is_stripped(plush):
			SculptCache.unstrip(plush)
		one_hat(plush, str(game.get_path_to(plush)))
		print("WHO %s, %s, %s%s" % [plush.get_meta("npc_id", "-"), plush.name, SantaHat._species(plush),
			", had a hat" if not SantaHat._headgear(plush).is_empty() else ""])
	print("characters: ", all.size())
	check("many characters", all.size() > 40)
	# 2. Whoever a game makes later: each kind, plain and in every outfit; and the police lineup.
	var stage := Node3D.new()
	game.add_child(stage)
	stage.position = Vector3(0, -300, 0)
	for species in SPECIES:
		for outfit in PlushCostume.outfit_ids():
			var made: Node3D = HouseCharacters.new().worker("res://scenes/characters/%s_plush.tscn" % species, outfit, "", stage, "Made", stage.global_position, Vector3.FORWARD)
			var height := InteractIcons.head_height(made)
			await process_frame
			one_hat(made, "%s in '%s'" % [species, outfit])
			check("%s in '%s': measured as before" % [species, outfit], absf(InteractIcons.head_height(made) - height) < .001)
			made.free()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/detective_game.json"))
	var suspect: Node3D = load("res://scripts/learning/suspect_builder.gd").build({"height": "tall", "shirt": "red", "hair": "short", "hair_color": "black",
		"facial_hair": "none", "nose": "big", "gender": "m"}, data.lineup.looks, stage, stage.global_position, Vector3.FORWARD, 0)
	await process_frame
	check("a suspect keeps a bare head", hats(suspect) == 0.0)
	suspect.free()
	# 3. The player: every avatar in every outfit, changed again and again, and back to the own look.
	for species in ["lion", "crocodile", "sheep", "cat", "pig"]:
		game.player.set_avatar(load("res://scenes/characters/%s_plush.tscn" % species))
		await process_frame
		var model: Node3D = game.player.get_node("Visual/BonBon")
		one_hat(model, "player %s" % species)
		var first := nose_of(model).mesh
		for outfit in PlushCostume.outfit_ids().slice(1) + [""]:
			PlushCostume.dress_player(game.player, outfit)
			await process_frame
			one_hat(model, "player %s in '%s'" % [species, outfit])
		check("player %s: the first hat again" % species, nose_of(model).mesh == first)
	# 4. Far characters give up their meshes and get them back.
	var far: Node3D = HouseCharacters.new().worker("res://scenes/characters/lion_plush.tscn", "police", "", stage, "Far", stage.global_position, Vector3.FORWARD)
	await process_frame
	check("a far character is stripped", SculptCache.strip(far))
	SculptCache.unstrip(far)
	one_hat(far, "back from far away")
	SculptCache.strip(far)
	far.get_node("Costume").free()
	PlushCostume.dress(far, "teacher")
	await process_frame
	one_hat(far, "dressed while far away")
	far.free()
	if out != "":
		await pictures(all)
	print("santa hats, festival '%s': %d checks, %d failures" % [SantaHat.Festival.today(), checks, failures])
	quit(1 if failures else 0)

# ---- Pictures and cost ----

## A view of its own on the town: a covered window draws nothing, force_draw() draws this one.
var view: SubViewport
var camera: Camera3D

func shot(title: String) -> void:
	await frames(6)
	RenderingServer.force_draw(false)
	view.get_texture().get_image().save_jpg("%s/%s.jpg" % [out, title], .9)
	print("saved ", title)

func cost() -> Array:
	for i in 3:
		await process_frame
		RenderingServer.force_draw(false)
	return [RenderingServer.viewport_get_render_info(view.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME),
		RenderingServer.viewport_get_render_info(view.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)]

func compare(title: String) -> void:
	if not winter:
		return
	paused = true
	var with_hats := await cost()
	for plush in plushes(game): SantaHat._take_off(plush)
	var without := await cost()
	for plush in plushes(game): SantaHat._put_on(weakref(plush))
	paused = false
	print("COST %s: with hats %d draws, %d triangles; without %d draws, %d triangles" % [title, with_hats[0], with_hats[1], without[0], without[1]])

func look(at: Vector3, from: Vector3) -> void:
	camera.global_position = from
	camera.look_at(at)

## The game's own camera.
func follow() -> void:
	camera.global_transform = game.player.camera.global_transform
	camera.fov = game.player.camera.fov

func pictures(all: Array) -> void:
	view = SubViewport.new()
	view.size = Vector2i(1000, 640)
	view.world_3d = root.world_3d
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	camera = Camera3D.new()
	view.add_child(camera)
	camera.current = true
	var npc := {}
	for plush in all:
		if is_instance_valid(plush):
			npc[str(plush.get_meta("npc_id", ""))] = plush
	var player = game.player
	follow()
	await shot("player-behind")
	await compare("start, front yard")
	Input.action_press("move_forward")
	await frames(25)
	var side: Vector3 = player.global_position + Vector3.UP * 1.3
	look(side, side + player.visual.global_basis.x.normalized() * 3.6 - player.visual.global_basis.z.normalized() * 2.0 + Vector3.UP * .6)
	await shot("player-walking")
	Input.action_release("move_forward")
	# On a seat.
	for seat in game.seating.seats:
		if is_instance_valid(seat.node) and not seat.get("bed", false) and seat.node.is_visible_in_tree() and game.seating.occupant(seat) == null:
			player.global_position = seat.point + seat.forward * .9
			await frames(10)
			if game.seating.sit_on(seat.node):
				await frames(150)
				var face: Vector3 = player.global_position + Vector3.UP * 1.0
				look(face, face + seat.forward * 3.0 + seat.forward.cross(Vector3.UP) * 1.2 + Vector3.UP * .6)
				await shot("player-sitting")
				game.seating.stand()
				await frames(120)
				break
	# In vehicles: from the game's camera and from in front.
	for title in ["Motorcycle", "Car", "Helicopter"]:
		var ride: Node3D = null
		for vehicle in game.driveable_vehicles:
			if vehicle.name == title:
				ride = vehicle
		for turn in 8:
			player.global_position = ride.boarding_step_point() + Vector3.UP * .2 + Vector3(cos(turn * .8), 0, sin(turn * .8)) * .3 * turn
			await physics_frame
			game.board_vehicle(ride)
			if game.active_vehicle == ride:
				break
		if game.active_vehicle != ride:
			print("not boarded: ", title)
			continue
		await frames(300)
		follow()
		await shot("player-" + title.to_lower())
		var head: Vector3 = player.visual.global_position + Vector3.UP * 1.1
		look(head, head - ride.global_basis.z.normalized() * 3.4 + ride.global_basis.x.normalized() * 2.4 + Vector3.UP * .7)
		await shot("player-" + title.to_lower() + "-front")
		for again in 3:
			if is_instance_valid(game.active_vehicle):
				game.toggle_vehicle()
				await frames(240)
	camera.fov = 55
	player.visual.visible = false
	for id in ["leo", "bao", "twinkle", "burger_cook", "rocco", "madame_luna", "ramon", "tomas", "nico", "dr_li", "bakery_cook", "paco", "tito", "lana", "clothing_cashier", "bruno"]:
		var who: Node3D = npc.get(id)
		if who == null or not is_instance_valid(who):
			print("no ", id)
			continue
		var ahead := -who.global_basis.z
		ahead.y = 0
		ahead = ahead.normalized()
		player.global_position = who.global_position + ahead * 4.0 + Vector3.UP * .3
		look(who.global_position + Vector3.UP * 1.35, who.global_position + ahead * 3.2 + ahead.cross(Vector3.UP) * 1.0 + Vector3.UP * 2.1)
		await frames(45)
		await shot("npc-" + id)
		if id in ["bao", "twinkle", "burger_cook", "paco", "tito", "bakery_cook"]:
			await compare(id)
	# The talk camera on two hosts.
	var talks := 0
	for node in root.find_children("*", "Node", true, false):
		if node.has_method("face_transform") and node.get("npc") != null and talks < 3 and is_instance_valid(node.npc) and node.npc.is_inside_tree():
			player.global_position = node.npc.global_position - node.npc.global_basis.z.normalized() * 2.2 + Vector3.UP * .2
			await frames(30)
			camera.global_transform = node.face_transform()
			await shot("talk-%d" % talks)
			talks += 1
	# Asleep in a bed.
	var bedtime: Node = game.get_node_or_null("HouseCharacters/Bedtime")
	player.global_position += Vector3(0, 0, 60)
	await frames(80)
	for sleeper in bedtime.sleepers:
		if sleeper.bed.is_empty():
			bedtime.lie_down(sleeper, game.seating)
		if not sleeper.bed.is_empty():
			var bed: Dictionary = sleeper.bed
			look(bed.point + Vector3.UP * .4, bed.point + bed.forward * 1.6 + Vector3.UP * 2.0 + bed.forward.cross(Vector3.UP) * 1.0)
			await shot("npc-asleep")
			break
	# The live portraits of the 2D screens.
	var portraits = load("res://scripts/ui/plush_portraits.gd").new()
	root.add_child(portraits)
	var strip := Image.create(192 * SPECIES.size(), 192, false, Image.FORMAT_RGBA8)
	var pictures_of := SPECIES.map(func(species: String) -> Texture2D: return portraits.texture(species))
	await frames(4)
	RenderingServer.force_draw(false)
	for i in SPECIES.size():
		var face: Image = pictures_of[i].get_image()
		face.convert(Image.FORMAT_RGBA8)
		strip.blit_rect(face, Rect2i(0, 0, 192, 192), Vector2i(192 * i, 0))
	strip.save_png(out + "/portraits.png")
	player.visual.visible = true
