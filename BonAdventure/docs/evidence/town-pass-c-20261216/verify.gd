extends SceneTree
## Town pass, group c (16 Dec 2026): bank, police, airport, warehouse, mystery, barn.
## 1. Views of every unit inside and out (960 x 600, laptop window, 11:00, eye about 1.2-1.6 m
##    in the rooms; town coordinates, +x west / +z north).
## 2. Every seat of these units (seating_controller.gd seats under the unit roots): BonBon is put
##    1.1 m in front of it, sits (sit_on), and the seated spot and facing are compared with the
##    seat's point and forward.
## 3. The airport gate's rear row as seats_swan_boats tries it: start 1.1 in front, focus, E.
## HOME=<scratch>/home-c VT_FOCUS=bank,police,airport,warehouse,mystery,barn VT_SPAWN=none \
##   VT_VIEWS_TAG=after VT_VIEWS_OUT=<folder> godot --path . --audio-driver Dummy \
##   --script res://docs/evidence/town-pass-c-20261216/verify.gd
## VT_VIEWS_SHOTS=0 skips the pictures; VT_VIEWS_ONLY=a,b renders only views whose name starts so.
const SIZE := Vector2i(960, 600)
const ROOTS := ["RelocatedSites/Bank", "RelocatedSites/Police", "Airport", "Warehouse", "MysteryHouse", "Barn"]
## name, eye (town), look-at (town)
const VIEWS := [
	["bank_front", Vector3(108, 2.2, 108), Vector3(126, 2.6, 108)],
	["bank_far", Vector3(96, 9, 92), Vector3(136, 2.5, 108)],
	["bank_lobby", Vector3(127.5, 1.3, 108), Vector3(145, 0.8, 108)],
	["bank_lobby_back", Vector3(148, 1.4, 113), Vector3(128, 0.7, 105)],
	["bank_sofas", Vector3(133.4, 1.6, 108.3), Vector3(133.4, 0.5, 112.0)],
	["police_front", Vector3(-122, 2.2, 80), Vector3(-139, 2.6, 80)],
	["police_far", Vector3(-114, 9, 60), Vector3(-150, 2.5, 80)],
	["police_lobby", Vector3(-140, 1.3, 81), Vector3(-158, 0.8, 79)],
	["police_waiting_chairs", Vector3(-142.5, 1.3, 78.5), Vector3(-139.75, 0.4, 75.3)],
	["police_cell", Vector3(-155.2, 1.4, 79.2), Vector3(-157.7, 0.5, 77.6)],
	["police_rear_rooms", Vector3(-150, 1.3, 82.5), Vector3(-158, 0.7, 86.5)],
	["police_lockers", Vector3(-158.4, 1.4, 83.0), Vector3(-160.6, 1.3, 83.0)],
	["airport_front", Vector3(-96, 3, 214), Vector3(-96, 3, 240)],
	["airport_far", Vector3(-58, 15, 204), Vector3(-90, 5, 245)],
	["airport_airside", Vector3(-92, 3, 276), Vector3(-92, 3, 254)],
	["airport_hall", Vector3(-96, 1.3, 237.3), Vector3(-96, 0.8, 252)],
	["airport_gate", Vector3(-86.6, 1.5, 248.6), Vector3(-83.4, 0.6, 252.6)],
	["airport_claim", Vector3(-91, 1.3, 237.3), Vector3(-84, 0.4, 244)],
	["airport_cafe", Vector3(-104, 1.6, 238.0), Vector3(-108, 0.5, 245)],
	["tower_cabin", Vector3(-70, 23.4, 249.5), Vector3(-72, 22.5, 244)],
	["warehouse_front", Vector3(-43, 3, 199), Vector3(-43, 3, 220)],
	["warehouse_far", Vector3(-14, 12, 194), Vector3(-43, 4, 225)],
	["warehouse_reception", Vector3(-51.5, 1.4, 228.5), Vector3(-56, 0.6, 232)],
	["warehouse_hall", Vector3(-45, 1.4, 216.5), Vector3(-35, 1.0, 232)],
	["mystery_front", Vector3(99, 3, 82), Vector3(118, 3, 82)],
	["mystery_far", Vector3(97, 12, 60), Vector3(128, 4, 82)],
	["mystery_hall", Vector3(117.6, 1.9, 82), Vector3(130, 1.2, 82)],
	["mystery_rear", Vector3(140, 2.0, 90), Vector3(125, 1.0, 80)],
	["barn_front", Vector3(66, 2.5, 97), Vector3(66, 2.5, 80)],
	["barn_far", Vector3(92, 12, 101), Vector3(70, 3, 80)],
	["barn_inside", Vector3(66, 1.4, 84), Vector3(66, 1.0, 76)],
	["barn_loft", Vector3(64, 4.6, 78.5), Vector3(68, 3.4, 76)],
	["hen_house", Vector3(84, 2.2, 94), Vector3(83, 1.0, 80)],
]
var main: Node
var town: Node3D
var view: SubViewport
var cam: Camera3D
var out := ""
var tag := ""
var shots := true

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	tag = OS.get_environment("VT_VIEWS_TAG")
	if tag == "":
		tag = "after"
	out = OS.get_environment("VT_VIEWS_OUT")
	if out == "":
		out = ProjectSettings.globalize_path("res://docs/evidence/town-pass-c-20261216")
	shots = OS.get_environment("VT_VIEWS_SHOTS") != "0"
	var only := OS.get_environment("VT_VIEWS_ONLY").split(",", false)
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	town = main.get_node("Apartment")
	var ends := Time.get_ticks_msec() + 240000
	while not main.pending_units.is_empty() and Time.get_ticks_msec() < ends:
		await process_frame
	for i in 20:
		await process_frame
	main.day_night.set_time(11.0 * 60.0)
	main.day_night.pause()
	main.player.visible = false
	view = SubViewport.new()
	view.size = SIZE
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	view.world_3d = root.world_3d
	root.add_child(view)
	cam = Camera3D.new()
	cam.fov = 70.0
	view.add_child(cam)
	cam.current = true
	var drawn := 0
	for v in VIEWS:
		if not only.is_empty() and not Array(only).any(func(prefix): return String(v[0]).begins_with(prefix)):
			continue
		await _shot(v[0], town.to_global(v[1]), town.to_global(v[2]))
		drawn += 1
	await _sit_all()
	await _gate_row()
	print("TOWN PASS C VIEWS (%s): %d views" % [tag, drawn])
	quit(0)

func _shot(title: String, eye: Vector3, at: Vector3) -> void:
	cam.look_at_from_position(eye, at, Vector3.UP)
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	if shots:
		view.get_texture().get_image().save_jpg("%s/%s_%s.jpg" % [out, tag, title], 0.8)

func _mine(node: Node) -> bool:
	for path in ROOTS:
		var top := town.get_node_or_null(path)
		if top != null and top.is_ancestor_of(node):
			return true
	return false

## BonBon sits on every seat of the units from 1.1 m in front of it; seated spot and facing are
## compared with the seat (town coordinates; distance in metres).
func _sit_all() -> void:
	var player = main.player
	player.visible = true
	var done := {}
	var good := 0
	var tried := 0
	for s in main.seating.seats.duplicate():
		if not _mine(s.node) or s.get("bed", false):
			continue
		tried += 1
		# Walk-up spots: the front, each side, further out, then past each end of a long seat (a sofa
		# with a coffee table close in front is reached from its open end).
		var side: Vector3 = s.forward.cross(Vector3.UP).normalized()
		var ok := false
		var line := ""
		for offset in [s.forward * 1.1, side * 0.9 + s.forward * 0.3, -side * 0.9 + s.forward * 0.3, s.forward * 1.6, side * 2.3, -side * 2.3]:
			if player.seated:
				main.seating.stand()
				for i in 30:
					await physics_frame
			var start: Vector3 = s.point + offset
			start.y = s.point.y - 0.3
			player.global_position = start
			player.velocity = Vector3.ZERO
			for i in 4:
				await physics_frame
			var sat: bool = main.seating.sit_on(s.node)
			for i in 50:
				await physics_frame
			var taken: Dictionary = main.seating.current if player.seated else {}
			var spot: Vector3 = player.global_position
			var facing := Vector3(-sin(player.rotation.y), 0, -cos(player.rotation.y))
			var flat := Vector2(spot.x - s.point.x, spot.z - s.point.z).length()
			var dot := facing.dot(Vector3(s.forward.x, 0, s.forward.z).normalized())
			var same: bool = not taken.is_empty() and taken.point.distance_to(s.point) < 0.05
			ok = sat and player.seated and same and flat < 0.45 and dot > 0.9
			line = "SIT %s %s %s: seated %s same seat %s off %.2f m facing dot %.2f from %s %s" % ["OK" if ok else "FAIL", town.get_path_to(s.node), (town.to_local(s.point)).snappedf(.01), player.seated, same, flat, dot, town.global_basis.inverse() * offset, "" if same or taken.is_empty() else "took " + str(town.to_local(taken.point).snappedf(.01))]
			if ok:
				break
		good += int(ok)
		print(line)
		if player.seated:
			if shots and not done.has(s.node.get_parent()) and String(town.get_path_to(s.node)).begins_with("RelocatedSites/Police") or (shots and String(s.node.name) == "Receptionist chair"):
				done[s.node.get_parent()] = true
				await _shot("sit_" + String(s.node.name).replace(" ", "_"), s.point + s.forward * 2.2 + Vector3.UP * 1.0 + s.forward.cross(Vector3.UP) * 0.8, s.point + Vector3.UP * 0.4)
			main.seating.stand()
			for i in 40:
				await physics_frame
	print("SIT SUMMARY: %d/%d seats sat right" % [good, tried])
	player.visible = false

## The gate's rear row like seats_swan_boats: start 1.1 m in front, a few frames, focus, E.
func _gate_row() -> void:
	var player = main.player
	var terminal: Node3D = town.get_node("Airport/Terminal")
	var ok := 0
	var tried := 0
	for s in main.seating.seats:
		if not terminal.is_ancestor_of(s.node) or terminal.to_local(s.point).z < 5.0 or terminal.to_local(s.point).x < 8.0:
			continue
		tried += 1
		var start: Vector3 = s.point + s.forward * 1.1
		start.y = terminal.global_position.y + .12
		if player.seated:
			main.seating.stand()
			for i in 30:
				await physics_frame
		player.global_position = start
		player.velocity = Vector3.ZERO
		for i in 4:
			await physics_frame
		var moved: Vector3 = terminal.to_local(player.global_position) - terminal.to_local(start)
		var near: Dictionary = main.seating.focused_seat()
		var hit: bool = near.get("node") == s.node
		if hit and main.interaction.activate_focus():
			for i in 40:
				await physics_frame
			if player.seated and main.seating.current.get("node") == s.node:
				ok += 1
			main.seating.stand()
			for i in 40:
				await physics_frame
		print("GATE ROW seat %s: pushed %s, focus on intended seat %s" % [terminal.to_local(s.point).snappedf(.01), moved.snappedf(.01), hit])
	print("GATE ROW: %d/%d sat on the intended seat" % [ok, tried])
