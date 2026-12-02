extends SceneTree
## Where the flight draw calls come from (1 Dec 2026, task in docs/guides/improvement-plan/).
## Loads the full town as docs/evidence/perf-baseline-20261125/probe.gd does, holds the plane still
## at 40 m and 100 m over the same spot (flying north over the map centre, 2 pm, clock paused) and
## for each view:
## - the total draws (RenderingServer.get_rendering_info, mean of 8 frames);
## - for each category (buildings, building props, outdoor props, vegetation, animals, plush
##   characters, vehicles, labels, the rest of the base town) the draws that go away when all of
##   that category's geometry is hidden (one toggle each, then restored);
## - the same per building unit and per base-town root;
## - an estimate per category and per scene/root: geometry in the frustum and within its visibility
##   range, counted in surfaces (one draw each), to see which objects are many draws each.
## A second pass with VT_LABEL=after repeats it all after a change, with its own screenshots.
## Writes nothing into the project: "DRAWS" lines, user://flight_draws_<label>.json and one
## screenshot per view (user://flight_<height>m_<label>.png).
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --audio-driver Dummy --path . --resolution 1560x720 --script res://docs/evidence/flight-draws-20261201/breakdown.gd
const ModularTown := preload("res://scripts/world/modular_town.gd")
const SAMPLE := 8
const VEGETATION := ["tree", "bush", "hedge", "shrub", "grass", "flower", "plant", "foliage", "palm", "blossom", "garden", "ivy", "vine"]
const BUILDING_ROOTS := ["Buildings", "RelocatedSites", "Restaurants", "Airport", "Barn", "Warehouse", "MysteryHouse", "Map facades", "Landmarks"]
var game: Node
var town: Node3D
var plane: Node3D
var pin := Transform3D()
var pinned := false
var unit_of := {}   # part node -> unit key
var results := {}

func _initialize(): run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func _on_frame() -> void:
	if pinned and is_instance_valid(plane):
		plane.global_transform = pin
		plane.flight_velocity = Vector3(0, 0, plane.CRUISE)
		plane.airspeed = plane.CRUISE

func draws() -> float:
	await frames(3)
	# A covered window keeps the last frame's numbers: wait until it draws again.
	if not DisplayServer.window_can_draw():
		print("DRAWS waiting: the window cannot draw (covered or on another Space)")
		while not DisplayServer.window_can_draw():
			await frames(30)
		await frames(10)
	var total := 0.0
	for i in SAMPLE:
		await process_frame
		total += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	return total / SAMPLE

func tris() -> float:
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)

# The original (unbatched) node that stands for `node`: a batch is classified by its first source.
var batch_source := {}

func _index_batches() -> void:
	for node in town.find_children("*", "MeshInstance3D", true, false):
		if node.has_meta("render_batch"):
			var entry: Array = node.get_meta("render_batch")
			if entry.size() > 0 and is_instance_valid(entry[0]) and not batch_source.has(entry[0]):
				batch_source[entry[0]] = node

func _top(node: Node) -> Node:
	var walk := node
	while walk != null and walk.get_parent() != town:
		walk = walk.get_parent()
	return walk

func _unit(node: Node) -> String:
	var walk := node
	while walk != null and walk != town:
		if unit_of.has(walk):
			return unit_of[walk]
		walk = walk.get_parent()
	return ""

func _scene_owner(node: Node) -> Node:
	# The outermost instanced scene below the town root, else the top root.
	var found: Node = null
	var walk := node
	while walk != null and walk != town:
		if walk.scene_file_path != "" and walk.get_parent() != null:
			found = walk
		walk = walk.get_parent()
	return found if found != null else _top(node)

## [category, detail] for a drawable node.
func classify(drawn: Node) -> Array:
	var node: Node = batch_source.get(drawn, drawn)
	if drawn is Label3D:
		return ["labels", _unit(node) if _unit(node) != "" else str(_top(node).name if _top(node) else "?")]
	var top := _top(node)
	var top_name := str(top.name) if top != null else "(outside town)"
	var walk := node
	var word := false
	var vegetation := false
	while walk != null and walk != town:
		var path: String = walk.scene_file_path
		if path.begins_with("res://scenes/animals/") or walk.is_in_group("wandering_animals"):
			return ["animals", path.get_file().get_basename() if path != "" else str(walk.name)]
		if path.ends_with("_plush.tscn") or path.begins_with("res://scenes/characters/"):
			return ["plush characters", path.get_file().get_basename()]
		if path.begins_with("res://scenes/props/vehicles/"):
			return ["vehicles", str(walk.name)]
		if walk.has_meta("word_key"):
			word = true
		# "Tree" in "LandscapeTree" or "tree..." at the start, never the "tree" in "Street".
		var name_ := str(walk.name)
		for key in VEGETATION:
			if name_.contains(key.capitalize()) or name_.to_lower().begins_with(key):
				vegetation = true
		walk = walk.get_parent()
	if top_name == "Vehicles":
		return ["vehicles", str(_scene_owner(node).name)]
	if top_name == "People":
		return ["plush characters", str(_scene_owner(node).name)]
	var unit := _unit(node)
	if unit != "":
		if word:
			return ["building props (words)", unit]
		return ["buildings", unit]
	if top_name in BUILDING_ROOTS:
		return ["buildings", top_name]
	if vegetation or top_name in ["Trees", "PublicGarden"] or top_name.begins_with("LandscapeTree"):
		return ["trees and vegetation", top_name.rstrip("0123456789")]
	if word:
		return ["outdoor props (words)", top_name.rstrip("0123456789")]
	return ["base town (roads, park, zoo, sky)", top_name.rstrip("0123456789")]

func _surfaces(node: GeometryInstance3D) -> int:
	if node is MeshInstance3D:
		return (node as MeshInstance3D).mesh.get_surface_count() if (node as MeshInstance3D).mesh != null else 0
	if node is MultiMeshInstance3D:
		var mm := (node as MultiMeshInstance3D).multimesh
		return mm.mesh.get_surface_count() if mm != null and mm.mesh != null and mm.instance_count > 0 else 0
	return 1   # Label3D, sprites, CSG...

func _in_view(node: GeometryInstance3D, cam: Camera3D, planes: Array) -> bool:
	if not node.is_visible_in_tree():
		return false
	var box: AABB = node.global_transform * node.get_aabb()
	var centre := box.get_center()
	var distance := cam.global_position.distance_to(centre)
	if node.visibility_range_end > 0.0 and distance > node.visibility_range_end + node.visibility_range_end_margin:
		return false
	if distance - box.size.length() * 0.5 > cam.far:
		return false
	for plane_: Plane in planes:
		# AABB fully outside one plane (normals point out of the frustum).
		var p := box.position
		var corner := Vector3(p.x if plane_.normal.x > 0 else box.end.x, p.y if plane_.normal.y > 0 else box.end.y, p.z if plane_.normal.z > 0 else box.end.z)
		if plane_.is_point_over(corner):
			return false
	return true

func view(height: int, label: String) -> void:
	var bounds: Rect2 = town.get_meta("reference_map_bounds")
	var map_centre: Vector3 = town.to_global(Vector3(bounds.get_center().x, 0, bounds.get_center().y))
	var start: Vector3 = map_centre + Vector3(0, 0, -120)
	start.y = town.global_position.y + float(height)
	pin = Transform3D(Basis.looking_at(Vector3(0, 0, 1), Vector3.UP).scaled(plane.global_basis.get_scale()), start)
	pinned = true
	plane.landed = false
	game.player.reset_camera()
	await frames(240)
	print("DRAWS step: %d m settled at %d ms, can draw %s" % [height, Time.get_ticks_msec(), DisplayServer.window_can_draw()])
	var cam := root.get_camera_3d()
	var row := {"camera_at": str(cam.global_position.round()), "view_m": cam.far}
	row["total"] = await draws()
	row["triangles_m"] = tris() / 1e6
	root.get_texture().get_image().save_png("user://flight_%dm_%s.png" % [height, label])
	print("DRAWS %d m: total %.0f, %.2f M tris, camera %s far %.0f" % [height, row.total, row.triangles_m, row.camera_at, row.view_m])
	# Every drawable node, classified once.
	var groups := {}       # category -> nodes
	var details := {}      # "category / detail" -> nodes
	var planes: Array = cam.get_frustum()
	var estimate := {}     # category -> surfaces in view
	var estimate_detail := {}
	var in_view_count := {}
	for node: GeometryInstance3D in game.find_children("*", "GeometryInstance3D", true, false):
		if not node.visible or node.has_meta("render_batched"):
			continue
		var c := classify(node)
		groups.get_or_add(c[0], []).append(node)
		var key := "%s / %s" % c
		details.get_or_add(key, []).append(node)
		if _in_view(node, cam, planes):
			var s := _surfaces(node)
			estimate[c[0]] = estimate.get(c[0], 0) + s
			estimate_detail[key] = estimate_detail.get(key, 0) + s
			in_view_count[c[0]] = in_view_count.get(c[0], 0) + 1
	var categories := {}
	var hidden_sum := 0.0
	for category in groups:
		var nodes: Array = groups[category]
		for node in nodes: node.visible = false
		var without := await draws()
		for node in nodes: node.visible = true
		var saved: float = row.total - without
		hidden_sum += saved
		categories[category] = {"nodes": nodes.size(), "in_view": in_view_count.get(category, 0),
			"surfaces_in_view": estimate.get(category, 0), "draws": saved}
		print("DRAWS %d m | %-36s %6.0f draws (%4.1f%%) | %5d nodes, %4d in view, %5d surfaces in view" % [height, category, saved, 100.0 * saved / row.total, nodes.size(), in_view_count.get(category, 0), estimate.get(category, 0)])
	# Everything at once: what is left is not scene geometry (sky, the plane, the player...).
	var all_nodes: Array = []
	for category in groups: all_nodes.append_array(groups[category])
	for node in all_nodes: node.visible = false
	var floor_draws := await draws()
	for node in all_nodes: node.visible = true
	print("DRAWS %d m | all classified hidden: %.0f left; sum of category savings %.0f of %.0f" % [height, floor_draws, hidden_sum, row.total])
	row["categories"] = categories
	row["floor"] = floor_draws
	# Local lights (Compatibility draws extra passes for some lights): hide all omni/spot.
	var lights: Array = []
	for light: Light3D in game.find_children("*", "Light3D", true, false):
		if not light is DirectionalLight3D and light.visible:
			lights.append(light)
			light.visible = false
	var without_lights := await draws()
	for light in lights: light.visible = true
	row["local_lights"] = {"count": lights.size(), "draws": row.total - without_lights}
	print("DRAWS %d m | local lights (%d) hidden saves %.0f" % [height, lights.size(), row.total - without_lights])
	# The biggest details by estimate, each measured by its own toggle.
	var keys := estimate_detail.keys()
	keys.sort_custom(func(a, b): return estimate_detail[a] > estimate_detail[b])
	var top_details := {}
	for key in keys.slice(0, 30):
		var nodes: Array = details[key]
		for node in nodes: node.visible = false
		var without := await draws()
		for node in nodes: node.visible = true
		top_details[key] = {"nodes": nodes.size(), "surfaces_in_view": estimate_detail[key], "draws": row.total - without}
		print("DRAWS %d m |   %-50s %6.0f draws | %5d nodes, %5d surfaces in view" % [height, key, row.total - without, nodes.size(), estimate_detail[key]])
	row["details"] = top_details
	results["%d m" % height] = row

func run():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	# A covered window is not drawn on macOS (1 Dec 2026: the draw info froze and the run hung on
	# frame_post_draw), so keep this one on top.
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	var label := OS.get_environment("VT_LABEL")
	if label == "":
		label = "before"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	print("DRAWS step: main added at %d ms" % Time.get_ticks_msec())
	await frames(40)
	print("DRAWS step: 40 frames at %d ms" % Time.get_ticks_msec())
	game.day_night.set_time(14.0 * 60.0)
	game.day_night.pause()
	town = game.apartment
	var units := ModularTown.registry()
	for key in units:
		for path in units[key].get("parts", []):
			var part := town.get_node_or_null(NodePath(path))
			if part != null:
				unit_of[part] = key
	_index_batches()
	plane = town.get_node("Vehicles/Turboprop")
	game.player.global_position = plane.boarding_step_point()
	game.toggle_vehicle()
	print("DRAWS step: boarding at %d ms" % Time.get_ticks_msec())
	for i in 200: await physics_frame
	print("DRAWS step: boarded at %d ms" % Time.get_ticks_msec())
	process_frame.connect(_on_frame)
	for height in [40, 100]:
		await view(height, label)
	var file := FileAccess.open("user://flight_draws_%s.json" % label, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(results, "  "))
	print("DRAWS done")
	quit()
