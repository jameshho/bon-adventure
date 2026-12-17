extends SceneTree
## Town pass group a (16 Dec 2026): walkthrough views of home, school, hospital, chapel and
## playground at BonBon's eye height (camera 1.6 m above the floor, about where the third-person
## camera sits). Interior points on a grid over each building's floors (every floor found by rays
## down from the roof, with at least 2 m of headroom), each looking one of four ways in turn;
## each facade from the street and two far views. Pictures are put 12 to a contact sheet
## (sheet-<unit>-<n>.jpg in the scratch folder given as VT_VIEWS_OUT, not in the repository) and
## each view's number, place and heading are printed. VT_VIEWS_ONLY=<unit> limits the units;
## VT_VIEWS_LIST="name;x,y,z;x,y,z|..." renders single named views (town-local eye; look-at) as
## <name>.jpg at 960 x 600 instead; a fourth field (a seat node's town path) first sits BonBon on
## that seat (seating_controller.gd sit_on, from 0.9 m in front) and shows her; with "auto" as the
## eye ("name;auto;;<seat path>") the camera stands 2.4 m in front of the seat looking at her.
##   HOME=<scratch>/home-a VT_FOCUS=home,school,hospital,chapel,playground VT_SPAWN=none \
##   VT_VIEWS_OUT=<scratch dir> godot --path . --audio-driver Dummy --script res://docs/evidence/town-pass-a-20261216/views.gd
const UNITS := ["home", "school", "hospital", "chapel", "playground"]
const CELL := Vector2i(400, 250)
const SHEET := Vector2i(4, 3)
const SPACING := 7.0
const HEADINGS := [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)]
var main
var town: Node3D
var out := ""
var view: SubViewport
var cam: Camera3D

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	out = OS.get_environment("VT_VIEWS_OUT")
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	town = main.get_node("Apartment")
	var ends := Time.get_ticks_msec() + 240000
	while (main.seating == null or not main.pending_units.is_empty()) and Time.get_ticks_msec() < ends:
		await process_frame
	for i in 30:
		await process_frame
	main.day_night.set_time(11.0 * 60.0)
	main.day_night.pause()
	main.player.visible = false
	main.set_process(false)
	main.player.set_physics_process(false)
	view = SubViewport.new()
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	view.world_3d = root.world_3d
	root.add_child(view)
	cam = Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.05
	view.add_child(cam)
	cam.current = true
	var listed := OS.get_environment("VT_VIEWS_LIST")
	if listed != "":
		view.size = Vector2i(960, 600)
		for item in listed.split("|"):
			var bits := item.split(";")
			var eye := Vector3.ZERO if bits[1] == "auto" else _vec(bits[1])
			var at := Vector3.ZERO if bits[1] == "auto" else _vec(bits[2])
			if bits.size() > 3:
				var seat: Dictionary = await _sit(town.get_node(bits[3]))
				if bits[1] == "auto":
					# 2.4 m in front of the seat, 0.9 m above it, looking at the sitter.
					at = town.to_local(seat.point + Vector3.UP * 0.3)
					eye = town.to_local(seat.point + seat.forward * 2.4 + Vector3.UP * 0.9)
			await _shot(town.to_global(eye), town.to_global(at))
			view.get_texture().get_image().save_jpg("%s/%s.jpg" % [out, bits[0]], 0.82)
			print("VIEW %s eye %s at %s" % [bits[0], eye, at])
		quit(0)
		return
	view.size = CELL
	var units: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/buildings.json")).units
	var only := OS.get_environment("VT_VIEWS_ONLY")
	for unit in UNITS:
		if only != "" and not unit in only.split(","):
			continue
		var boxes: Array = []
		if units[unit].has("closed"):
			for b in units[unit].closed.inside:
				boxes.append(b)
		else:
			var part: Node3D = town.get_node(String(units[unit].parts[0]))
			var box := _bounds(part)
			boxes.append([box.position.x, box.position.z, box.end.x, box.end.z, box.end.y])
		var views := []
		var k := 0
		for b in boxes:
			var nx := maxi(1, int(round((b[2] - b[0]) / SPACING)))
			var nz := maxi(1, int(round((b[3] - b[1]) / SPACING)))
			for ix in nx:
				for iz in nz:
					var x: float = lerpf(b[0], b[2], (ix + 0.5) / nx)
					var z: float = lerpf(b[1], b[3], (iz + 0.5) / nz)
					var bottom: float = b[5] if b.size() > 5 else -1.0
					for floor_y in _floors(Vector3(x, b[4] + 0.5, z), bottom):
						var dir: Vector3 = HEADINGS[k % 4]
						k += 1
						var eye := Vector3(x, floor_y + 1.6 / 1.3, z)
						views.append(["in %.0f,%.1f,%.0f look %s" % [x, floor_y, z, _compass(dir)], eye, eye + dir * 6.0])
		# Facades from the street and two far views (from the union of the boxes).
		var all := Rect2(Vector2(boxes[0][0], boxes[0][1]), Vector2.ZERO)
		for b in boxes:
			all = all.merge(Rect2(Vector2(b[0], b[1]), Vector2(b[2] - b[0], b[3] - b[1])))
		var c := all.get_center()
		var half := all.size / 2
		for dir in HEADINGS:
			var reach: float = absf(dir.x) * half.x + absf(dir.z) * half.y + 8.0
			var eye: Vector3 = Vector3(c.x, 0, c.y) + dir * reach
			eye.y = _ground(eye) + 1.6 / 1.3
			views.append(["facade from %s" % _compass(dir), eye, Vector3(c.x, 2.5, c.y)])
		for dir in [Vector3(1, 0, -1).normalized(), Vector3(-1, 0, 1).normalized()]:
			var eye: Vector3 = Vector3(c.x, 0, c.y) + dir * (half.length() + 30.0)
			eye.y = _ground(eye) + 4.0
			views.append(["far %s" % _compass(dir), eye, Vector3(c.x, 2.0, c.y)])
		await _sheets(unit, views)
	print("TOWN PASS A VIEWS done")
	quit(0)

## Sits the (shown) player on `node` from 0.9 m in front of its first seat.
func _sit(node: Node3D) -> Dictionary:
	var player = main.player
	if player.seated:
		main.seating.stand()
		for i in 40:
			await physics_frame
	player.visible = true
	player.set_physics_process(true)
	var seat: Dictionary = main.seating.by_node[node][0]
	main.seating.refresh(seat)
	player.global_position = seat.point + seat.forward * 0.9
	for i in 30:
		await physics_frame
	print("SAT %s: %s" % [node.name, main.seating.sit_on(node)])
	for i in 60:
		await physics_frame
	return seat

func _vec(text: String) -> Vector3:
	var p := text.split(",")
	return Vector3(float(p[0]), float(p[1]), float(p[2]))

func _compass(dir: Vector3) -> String:
	# +X west, +Z north (town).
	var s := ""
	if dir.z > 0.3: s += "N"
	if dir.z < -0.3: s += "S"
	if dir.x > 0.3: s += "W"
	if dir.x < -0.3: s += "E"
	return s

func _bounds(node: Node) -> AABB:
	var box := AABB()
	var first := true
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null or not mesh.is_visible_in_tree():
			continue
		var b: AABB = town.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box

## Town-local floor heights under `top` with 2 m (world) of headroom, highest first.
func _floors(top: Vector3, bottom: float) -> Array:
	var found := []
	var from := top
	var ceiling := top.y
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	for i in 12:
		var ray := PhysicsRayQueryParameters3D.create(town.to_global(from), town.to_global(Vector3(from.x, bottom - 1.0, from.z)), 1)
		var hit := space.intersect_ray(ray)
		if hit.is_empty():
			break
		var y: float = town.to_local(hit.position).y
		if hit.normal.y > 0.7 and (ceiling - y) * 1.3 > 2.0 and y >= bottom - 0.5:
			found.append(y)
		ceiling = y
		from = Vector3(from.x, y - 0.05, from.z)
	return found

func _ground(p: Vector3) -> float:
	var ray := PhysicsRayQueryParameters3D.create(town.to_global(Vector3(p.x, 40, p.z)), town.to_global(Vector3(p.x, -5, p.z)), 1)
	var hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(ray)
	return town.to_local(hit.position).y if not hit.is_empty() else 0.0

func _shot(eye: Vector3, at: Vector3) -> void:
	cam.look_at_from_position(eye, at, Vector3.UP)
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw

func _sheets(unit: String, views: Array) -> void:
	var per := SHEET.x * SHEET.y
	var sheet: Image
	for i in views.size():
		var v: Array = views[i]
		if i % per == 0:
			sheet = Image.create(CELL.x * SHEET.x, CELL.y * SHEET.y, false, Image.FORMAT_RGB8)
		await _shot(town.to_global(v[1]), town.to_global(v[2]))
		var img := view.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		var slot := i % per
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, CELL), Vector2i(slot % SHEET.x * CELL.x, slot / SHEET.x * CELL.y))
		print("VIEW %s sheet %d slot %d (row %d col %d): %s eye %s" % [unit, i / per, slot, slot / SHEET.x, slot % SHEET.x, v[0], (v[1] as Vector3).snappedf(.1)])
		if slot == per - 1 or i == views.size() - 1:
			sheet.save_jpg("%s/sheet-%s-%02d.jpg" % [out, unit, i / per], 0.8)
