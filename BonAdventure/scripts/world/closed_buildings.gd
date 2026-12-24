extends Node
## Closed-door buildings (user, 14 Dec 2026; docs/guides/MODULAR_TOWN.md "Closed-door buildings"):
## a building with a complicated inside keeps its door shut. Its complete outside
## (scenes/town/outside/<unit>.scn, tools/outside_bake.gd; windows not transparent) is loaded
## with the town and stays, so it is whole from any distance; the unit itself, all rooms at once,
## loads behind a loading screen when the player goes in, and is freed when they come out.
## Buildings and doors: the `closed` blocks of data/buildings.json (town coordinates):
##   inside     boxes [x0, z0, x1, z1, top y] of the building; a sixth number is the box's bottom, for
##              a part that is not on the ground (a tower cabin, a cellar): the player is in such a box
##              only between its bottom and its top;
##   entrances  [{at, facing (outwards, x z), width, height, style, inside, outside, colour?, look?}],
##              `inside` / `outside` = where the player stands after going through.
##
## The swap runs only with nearby loading (nearby_units.gd, the web). Where every unit is loaded at
## start (the native game) the copies are not made and a door is a short fade. nearby_units.gd never
## adds or frees these units by distance; this node does:
##   - the player on foot within a building's walls without it (landed on the hospital's roof): it
##     loads now, behind the loading screen;
##   - the building loaded and the player outside for GRACE seconds (a minigame put them there,
##     or leaving could not free it because something held it: Main.unit_pin()): it is freed.
const ModularTown := preload("res://scripts/world/modular_town.gd")
const NearbyUnits := preload("res://scripts/world/nearby_units.gd")
const RenderCulling := preload("res://scripts/world/render_culling.gd")
const MinigameZone := preload("res://scripts/learning/minigame_zone.gd")
const LoadingScreen := preload("res://scripts/ui/loading_screen.gd")
const FrameLimit := preload("res://scripts/core/frame_limit.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")
const ENTRANCE := preload("res://scenes/props/loading_entrance.tscn")
const CHECK_SECONDS := 0.5
const GRACE := 8.0
## After the rooms are in: frames drawn behind the loading screen until STEADY in a row take less
## than STEADY_SECONDS (a first draw compiles shaders), at most SETTLE_SECONDS.
const STEADY := 5
const STEADY_SECONDS := 0.06
const SETTLE_SECONDS := 2.5
## A vehicle of the building that the player moved out of it keeps the building while this near
## (world metres).
const VEHICLE_NEAR := 60.0

var main
## The player is going through a door: Main keeps the controls locked.
var busy := false
## unit key -> its outside copy (only while nearby loading runs).
var copies := {}
## unit key -> its LoadingEntrance nodes.
var entrances := {}
## unit key -> Callable returning true while the player may not leave by its doors (it says why
## itself): the welcome tutorial keeps the player in the supermarket until the fruit is paid for
## (scripts/learning/tutorial_shop.gd, 14 Dec 2026).
var holds := {}
var _zone: Node
var _hidden := {}
var _away := {}
var _timer := 0.0


## Makes the outsides and the doors (Main.build_world(), before the world's signs are translated
## and the town-wide systems look at the town).
func build(game: Node) -> void:
	main = game
	name = "ClosedBuildings"
	set_process(false)
	var closed := ModularTown.closed_units()
	for key in ModularTown.focused_units():
		if not closed.has(key):
			continue
		if NearbyUnits.enabled():
			var scene := load(ModularTown.outside_path(key)) as PackedScene
			if scene != null:
				var copy := scene.instantiate() as Node3D
				main.apartment.add_child(copy)
				copies[key] = copy
		entrances[key] = []
		for spec in closed[key].get("entrances", []):
			_add_entrance(key, spec)


func _add_entrance(key: String, spec: Dictionary) -> void:
	var gate: Node3D = ENTRANCE.instantiate()
	gate.name = "Entrance_%s_%d" % [key, entrances[key].size()]
	for field in ["style", "width", "height", "sound", "look"]:
		if spec.has(field):
			gate.set(field, spec[field])
	if spec.has("colour"):
		gate.set("leaf_color", Color(str(spec.colour)))
	var out := Vector3(spec.facing[0], 0, spec.facing[1]).normalized()
	gate.transform = Transform3D(Basis(Vector3.UP.cross(out), Vector3.UP, out), _point(spec.at))
	main.apartment.add_child(gate)
	gate.can_use = func() -> bool: return not busy and not is_instance_valid(main.active_vehicle)
	gate.used.connect(func() -> void: go_through(key, gate, spec))
	entrances[key].append(gate)


## The distances of the copies and the doors (render_culling.gd build()).
func set_ranges(culling: Object) -> void:
	for key in entrances:
		var metres := 0.0
		if copies.has(key):
			culling._hand_over([copies[key]], null)
			for far in copies[key].find_children("Far stand-in", "GeometryInstance3D", true, false):
				metres = far.visibility_range_begin
		for gate in entrances[key]:
			gate.set_draw_distance(metres if metres > 0.0 else RenderCulling.shell_range())


## The town is ready and the player is in it.
func start() -> void:
	_zone = MinigameZone.new()
	add_child(_zone)
	_zone.setup(main.player, main, "Closed building fade")
	main.unit_added.connect(_refresh)
	main.unit_removed.connect(_refresh)
	for key in entrances:
		_refresh(key)
	set_process(not copies.is_empty())


func loaded(key: String) -> bool:
	return (main.apartment.get_meta("loaded_units", []) as Array).has(key)


## Shows the copy exactly while its building is not loaded. Its children are switched, not the
## copy: indoor_visibility.gd owns the visibility of the town's top nodes.
func _refresh(key: String) -> void:
	if not entrances.has(key):
		return
	var there := loaded(key)
	for gate in entrances[key]:
		gate.filled = there
	if not copies.has(key) or bool(_hidden.get(key, false)) == there:
		return
	_hidden[key] = there
	var copy: Node3D = copies[key]
	for child in copy.get_children():
		if child is Node3D:
			child.visible = not there
	for body: CollisionObject3D in copy.find_children("*", "CollisionObject3D", true, false):
		if not body.has_meta("outside_layer"):
			body.set_meta("outside_layer", body.collision_layer)
		body.collision_layer = 0 if there else int(body.get_meta("outside_layer"))
	if there:
		main.area_vocabulary.remove([copy])
	else:
		main.area_vocabulary.add(copy, main.apartment, main.zones, main.vocabulary, main.vocabulary_aliases)


## Through door `gate` of building `key`, to the side the player is not on.
func go_through(key: String, gate: Node3D, spec: Dictionary) -> void:
	if busy:
		return
	var entering: bool = gate.to_local(main.player.global_position).z >= 0.0
	if not entering and holds.has(key) and (holds[key] as Callable).call():
		return
	busy = true
	main.sync_player_controls()
	# Into a building that is there, or out of one, the screen goes dark while the door still
	# swings (24 Dec 2026, speed-20261223: they used to wait for each other).
	if entering and not loaded(key):
		await gate.open(entering)
	else:
		gate.open(entering)
		await get_tree().create_timer(maxf(gate.SWING_SECONDS - _zone.FADE_SECONDS, 0.0)).timeout
	var out := Vector3(spec.facing[0], 0, spec.facing[1]).normalized()
	if entering and not loaded(key):
		var screen := _screen()
		await _load(key, screen, func() -> void: _place(gate, _point(spec.inside), -out))
		if not loaded(key):
			gate.shut()
	else:
		await _zone.fade_to(1.0)
		if entering:
			_place(gate, _point(spec.inside), -out)
		else:
			_place(gate, _point(spec.outside), out)
			if copies.has(key) and not _free(key):
				_away[key] = GRACE
		await get_tree().physics_frame
		gate.play_shut()
		await _zone.fade_to(0.0)
	busy = false
	main.sync_player_controls()


func _place(gate: Node3D, spot: Vector3, look: Vector3) -> void:
	_zone.place_player(main.apartment, spot, look)
	gate.shut()


func _screen() -> CanvasLayer:
	var screen := LoadingScreen.new()
	add_child(screen)
	screen.set_text(Lexicon.shared().phrase("app.getting_ready", Lexicon.shared().native))
	screen.set_progress(0.1)
	return screen


## Loads building `key` behind `screen`, then `arrive` (puts the player inside), draws until it runs
## smoothly and takes the screen away. At the unit cap the farthest other buildings go first.
func _load(key: String, screen: CanvasLayer, arrive := Callable()) -> void:
	# No frame limit behind the loading screen (24 Dec 2026, as app.gd's start).
	FrameLimit.lift(screen)
	for frame in 2:
		await get_tree().process_frame
	while main._adding_unit:
		await get_tree().process_frame
	for other in copies:
		if other != key and loaded(other):
			_free(other)
	var nearby: Node = main.get_node_or_null("NearbyUnits")
	while nearby != null and not loaded(key) and nearby._loaded().size() >= NearbyUnits.max_units():
		var room: String = nearby._farthest(main.player.global_position, -INF)
		if room == "" or not main.remove_unit(room, nearby._free_reach()):
			break
		await get_tree().process_frame
	screen.set_progress(0.3)
	await get_tree().process_frame
	await main.ensure_unit(key)
	screen.set_progress(0.75)
	if loaded(key) and arrive.is_valid():
		arrive.call()
	var started := Time.get_ticks_msec()
	var last := started
	var steady := 0
	while steady < STEADY and Time.get_ticks_msec() - started < SETTLE_SECONDS * 1000.0:
		await get_tree().process_frame
		var now := Time.get_ticks_msec()
		steady = steady + 1 if now - last < STEADY_SECONDS * 1000.0 else 0
		last = now
	FrameLimit.restore(screen)
	screen.set_progress(1.0)
	screen.finish()


## Frees building `key` unless something holds it: Main.unit_pin(), or one of its vehicles that
## the player took out and left near (the roof helicopter).
func _free(key: String, slowly := false) -> bool:
	if not loaded(key):
		return true
	var parts := ModularTown.unit_parts(main.apartment, key)
	for vehicle in main.driveable_vehicles:
		if parts.any(func(part) -> bool: return (part as Node).is_ancestor_of(vehicle)) \
				and not within(key, main.apartment.to_local(vehicle.global_position), 1.0) \
				and vehicle.global_position.distance_to(main.player.global_position) < VEHICLE_NEAR:
			return false
	return main.remove_unit(key, 0.0, slowly)


func _process(delta: float) -> void:
	_timer += delta
	if _timer < CHECK_SECONDS:
		return
	var passed := _timer
	_timer = 0.0
	if busy or main._adding_unit:
		return
	var at: Vector3 = main.apartment.to_local(main.player.get_meta("map_position", main.player.global_position))
	for key in copies:
		var here := within(key, at, 0.0 if not loaded(key) else float(ModularTown.closed_units()[key].get("margin", 1.5)))
		if loaded(key):
			_away[key] = 0.0 if here else float(_away.get(key, 0.0)) + passed
			if _away[key] >= GRACE and _free(key, true):
				_away[key] = 0.0
		elif here and not is_instance_valid(main.active_vehicle):
			busy = true
			main.sync_player_controls()
			await _load(key, _screen())
			busy = false
			main.sync_player_controls()
			return


## Town point `at` is in or on building `key` (its boxes grown by `margin` town units).
func within(key: String, at: Vector3, margin := 0.0) -> bool:
	for box in ModularTown.closed_units().get(key, {}).get("inside", []):
		if _in_box(box, at, margin):
			return true
	return false


func _in_box(box: Array, at: Vector3, margin := 0.0) -> bool:
	return at.x > box[0] - margin and at.x < box[2] + margin and at.z > box[1] - margin and at.z < box[3] + margin \
			and (box.size() < 6 or at.y > box[5] - margin and at.y < box[4] + margin)


## World point to walk to on the way from `from` to `target` (both world): the door of the closed
## building the target is in, while the player is outside it; else `target` (guide_arrow.gd).
func way(from: Vector3, target: Vector3) -> Vector3:
	var here: Vector3 = main.apartment.to_local(from)
	var there: Vector3 = main.apartment.to_local(target)
	for key in entrances:
		if within(key, there) and not within(key, here) and not entrances[key].is_empty():
			return (entrances[key][_door_for(key, here, there)] as Node3D).global_position
	return target


## The entrance of building `key` nearest to town point `here` that leads to town point `there`: the
## airport's terminal and tower have their own doors, the school's three doors all lead everywhere.
func _door_for(key: String, here: Vector3, there: Vector3) -> int:
	var closed: Dictionary = ModularTown.closed_units()[key]
	# The boxes joined to the one `there` is in, through boxes that touch (a wall apart at most).
	var joined: Array = closed.inside.filter(func(box) -> bool: return _in_box(box, there))
	var at := 0
	while at < joined.size():
		for box in closed.inside:
			if not joined.has(box) and _touch(box, joined[at]):
				joined.append(box)
		at += 1
	var best := -1
	var best_distance := INF
	for i in closed.entrances.size():
		var inside := _point(closed.entrances[i].inside)
		var distance := here.distance_squared_to(_point(closed.entrances[i].outside))
		if distance < best_distance and joined.any(func(box) -> bool: return _in_box(box, inside)):
			best = i
			best_distance = distance
	return maxi(best, 0)


func _touch(a: Array, b: Array) -> bool:
	const WALL := 0.5
	return a[0] < b[2] + WALL and b[0] < a[2] + WALL and a[1] < b[3] + WALL and b[1] < a[3] + WALL


func _point(at: Array) -> Vector3:
	return Vector3(at[0], at[1], at[2])
