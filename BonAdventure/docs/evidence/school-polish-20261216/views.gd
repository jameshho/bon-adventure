extends SceneTree
## School polish (16 Dec 2026, school.gd steps after bus_stop_seat): views of the library carpet,
## the reading spots, the classroom glass band and the bus stop, with the draw calls and primitives
## of each view (laptop window, 960 × 600, not phone settings), how the bus stop's pieces are drawn
## at runtime, and an audit of the library's and computer lab's seats (seating_controller.gd).
## Same camera code as ../school-library-turn-20261216/views.gd.
## HOME=<scratch>/home VT_FOCUS=school VT_SPAWN=none VT_VIEWS_TAG=after godot --path . \
##   --audio-driver Dummy --script res://docs/evidence/school-polish-20261216/views.gd
## VT_VIEWS_SHOTS=0 skips the pictures (numbers only).
const OUT := "res://docs/evidence/school-polish-20261216"
const SIZE := Vector2i(960, 600)
## name, eye (school-local), look-at (school-local); +x is west (left when facing the back)
const VIEWS := [
	["hall_from_front_door", Vector3(0, 1.6, -11.3), Vector3(18, 1.0, -1)],
	["library_from_entrance", Vector3(3.2, 1.7, -10.8), Vector3(24, 1.0, -2)],
	["library_from_above", Vector3(14, 5.6, -11.5), Vector3(19, 0, -2)],
	["library_carpet_corner", Vector3(24.5, 1.7, -10.5), Vector3(14, 0.3, -2)],
	["computer_lab", Vector3(13.5, 1.7, -1), Vector3(22, 0.9, 6)],
	["reading_room", Vector3(21.5, 1.8, 10.2), Vector3(21.5, 1.2, 23)],
	["reading_room_back", Vector3(21, 2.0, 22.5), Vector3(19, 0.6, 9)],
	["classroom_glass_from_hall", Vector3(1.2, 1.7, -8), Vector3(-4, 1.8, 1)],
	["classroom_glass_from_classroom", Vector3(-9, 1.7, -1), Vector3(-2, 2.4, 1)],
	["front_outside_wide", Vector3(2, 4.0, -50), Vector3(4, 2.0, -12)],
	["bus_stop", Vector3(-16.5, 1.6, -31.5), Vector3(-20, 0.8, -26.7)],
	["bus_stop_side", Vector3(-24.5, 1.3, -29.5), Vector3(-20, 0.7, -26.7)],
]
const SEATISH := ["chair", "bench", "armchair", "sofa", "wheelchair", "stool", "cushion"]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var tag := OS.get_environment("VT_VIEWS_TAG")
	if tag == "":
		tag = "after"
	var shots := OS.get_environment("VT_VIEWS_SHOTS") != "0"
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	var town: Node3D = main.get_node("Apartment")
	var ends := Time.get_ticks_msec() + 180000
	while not main.pending_units.is_empty() and Time.get_ticks_msec() < ends:
		await process_frame
	for i in 20:
		await process_frame
	main.day_night.set_time(11.0 * 60.0)
	main.day_night.pause()
	main.player.visible = false
	var school: Node3D = town.get_node("Buildings/School")
	_audit_seats(main, town, school)
	_bus_stop_draws(school)
	var view := SubViewport.new()
	view.size = SIZE
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	view.world_3d = root.world_3d
	root.add_child(view)
	var cam := Camera3D.new()
	cam.fov = 70.0
	view.add_child(cam)
	cam.current = true
	var rid := view.get_viewport_rid()
	for v in VIEWS:
		cam.look_at_from_position(school.to_global(v[1]), school.to_global(v[2]), Vector3.UP)
		for i in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var info := []
		for type in [RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW]:
			for what in [RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME, RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME]:
				info.append(RenderingServer.viewport_get_render_info(rid, type, what))
		print("DRAWS %s %s: visible draws %d primitives %d objects %d | shadow draws %d primitives %d objects %d" % ([tag, v[0]] + info))
		if shots:
			view.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("%s/%s_%s.jpg" % [OUT, tag, v[0]]), 0.8)
	# BonBon sat on a story-corner pouf and on a reading-room floor cushion (seating_controller.gd).
	var library: Node3D = town.get_node("RelocatedSites/Library")
	for sit in [["sit_story_pouf", "Story seat cushion", Vector3(12.5, 1.6, -9.5)], ["sit_floor_cushion", "CosyRoom/Floor cushion 2", Vector3(21.5, 1.6, 9.8)]]:
		var seat: Node3D = library.get_node(sit[1])
		main.player.global_position = seat.global_position + seat.global_basis.z.normalized() * 1.2 + Vector3.UP * .1
		main.player.visible = true
		await physics_frame
		var ok: bool = main.seating.sit_on(seat)
		for i in 60:
			await physics_frame
		print("SIT %s: %s, player at %s" % [sit[1], ok, school.to_local(main.player.global_position).snappedf(.01)])
		cam.look_at_from_position(school.to_global(sit[2]), seat.global_position + Vector3.UP * .4, Vector3.UP)
		for i in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		if shots:
			view.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("%s/%s_%s.jpg" % [OUT, tag, sit[0]]), 0.8)
		main.seating.stand()
		for i in 30:
			await physics_frame
	print("SCHOOL POLISH VIEWS (%s): %d views" % [tag, VIEWS.size()])
	quit(0)

## Every seat-like node in the library and computer lab (school-local x > 2, z < 24.5): is it a
## seat, and if not, why it might not be.
func _audit_seats(main: Node, town: Node3D, school: Node3D) -> void:
	var seating = main.seating
	var seen := {}
	for seat in seating.seats:
		var local: Vector3 = school.to_local(seat.point)
		if local.x > 2.0 and local.x < 28.0 and local.z > -12.5 and local.z < 24.5 and local.y < 2.0:
			seen[seat.node] = true
			print("SEAT %s label=%s word=%s at %s" % [town.get_path_to(seat.node), seat.label, seat.node.get_meta("word_key", ""), local.snappedf(.01)])
	print("SEATS in library + lab: %d points on %d nodes" % [seating.seats.filter(func(s): return seen.has(s.node)).size(), seen.size()])
	for root_path in ["Buildings/School", "RelocatedSites/Library", "RelocatedSites/School"]:
		var top := town.get_node_or_null(root_path)
		if top == null:
			continue
		for node in top.find_children("*", "Node3D", true, false):
			var word := String(node.get_meta("word_key", ""))
			var title := String(node.name).to_lower()
			if not (word in SEATISH or (word == "" and ("chair" in title or "stool" in title or "cushion" in title or "bench" in title or "sofa" in title))):
				continue
			var local := school.to_local(node.global_position)
			if not (local.x > 2.0 and local.x < 28.0 and local.z > -12.5 and local.z < 24.5 and local.y < 2.0) or seen.has(node):
				continue
			var meshes := 0
			for mesh in node.find_children("*", "MeshInstance3D", true, false):
				meshes += int(mesh.mesh != null)
			print("NOT A SEAT %s word=%s at %s meshes=%d" % [town.get_path_to(node), word, local.snappedf(.01), meshes])

## How each mesh of the bus stop is drawn: its own draw, or a copy in a runtime batch.
func _bus_stop_draws(school: Node3D) -> void:
	var stop: Node3D = school.find_children("Bus stop", "Node3D", true, false)[0]
	var own := 0
	var batched := 0
	for mesh: MeshInstance3D in stop.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		var how := "batched" if mesh.has_meta("render_batched") else ("own draw" if mesh.is_visible_in_tree() else "hidden")
		if how == "own draw":
			own += 1
		elif how == "batched":
			batched += 1
		print("BUS STOP mesh %s %s %s" % [stop.get_path_to(mesh), mesh.mesh.get_class(), how])
	print("BUS STOP: %d own draws, %d in runtime batches" % [own, batched])
