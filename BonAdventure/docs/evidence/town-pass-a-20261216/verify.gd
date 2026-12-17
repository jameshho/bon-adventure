extends SceneTree
## Town pass group a (16 Dec 2026): home, school, hospital, chapel, playground.
## 1. Seats: every seat-like node (seat words, stool, cushion, pouf, pew, bed, names with chair /
##    stool / bench / sofa / pouf / cushion / pew / seat / bed) in the five units; whether
##    seating_controller.gd offers it, and BonBon sat on each from a free side: SIT lines with the
##    place reached, the facing and whether standing up worked.
## 2. Words: every word target of the five units (area_vocabulary.gd assignments) with its zone,
##    height and visibility; word roots with no pick shape; the journal index's words of the six
##    zones (home, school, library, hospital, church, playground) that have no target loaded.
## 3. Journal: the chapter ids of the five units' places and their sticker counts.
## Writes user:// saves: run with an isolated HOME.
##   HOME=<scratch>/home-a VT_FOCUS=home,school,hospital,chapel,playground VT_SPAWN=none \
##   godot --headless --path . --audio-driver Dummy --script res://docs/evidence/town-pass-a-20261216/verify.gd
## VT_SIT=0 skips the sit tests (lists only).
const UNITS := ["home", "school", "hospital", "chapel", "playground"]
const ZONES := ["home", "school", "library", "hospital", "church", "playground"]
const SEAT_WORDS := ["chair", "bench", "armchair", "sofa", "wheelchair", "stool", "cushion", "pouf", "pew", "bed", "hospital bed", "examination bed", "stretcher", "treatment table", "swing", "seesaw"]
const SEAT_NAMES := ["chair", "stool", "bench", "sofa", "couch", "pouf", "cushion", "pew", "seat", "bed", "ottoman", "swing", "seesaw"]
var main
var town: Node3D
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("%s %s" % ["PASS" if ok else "FAIL", label])

func run() -> void:
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	town = main.get_node("Apartment")
	var ends := Time.get_ticks_msec() + 240000
	while (main.seating == null or not main.pending_units.is_empty()) and Time.get_ticks_msec() < ends:
		await process_frame
	for i in 30:
		await process_frame
	var units: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/buildings.json")).units
	var parts := {}
	for unit in UNITS:
		parts[unit] = []
		for path in units[unit].parts:
			var node := town.get_node_or_null(String(path))
			if node:
				parts[unit].append(node)
		for node in parts[unit]:
			var box := _bounds(node)
			print("PART %s %s bounds %s..%s" % [unit, town.get_path_to(node), box.position.snappedf(.1), box.end.snappedf(.1)])
	_journal()
	await _seats(parts)
	_words(parts)
	print("TOWN PASS A VERIFY: %d failures" % failures)
	quit(0)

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

func _unit_of(node: Node, parts: Dictionary) -> String:
	for unit in parts:
		for part in parts[unit]:
			if part == node or part.is_ancestor_of(node):
				return unit
	return ""

# ---------------------------------------------------------------- seats
func _seatish(node: Node) -> bool:
	if node.get_meta("sit_enabled", false) or node.get_meta("bed_enabled", false):
		return true
	var word := String(node.get_meta("word_key", ""))
	if word in SEAT_WORDS:
		return true
	if word != "":
		return false
	var title := String(node.name).to_lower()
	for part in ["leg", "back", "frame", "arm", "rail", "foot", "post", "chain", "rope", "support", "shadow", "seatbelt", "label", "sign", "hook"]:
		if part in title:
			return false
	for n in SEAT_NAMES:
		if n in title:
			return true
	return false

func _seats(parts: Dictionary) -> void:
	var seating = main.seating
	var by_node: Dictionary = seating.by_node
	var list := []
	for unit in UNITS:
		for part in parts[unit]:
			for node in part.find_children("*", "Node3D", true, false):
				if not node.is_visible_in_tree() or not _seatish(node):
					continue
				# Only the top-most seat-like node (a chair, not its own seat cushion), unless the
				# inner one is itself a seat.
				var up: Node = node.get_parent()
				var inner := false
				while up != null and up != part.get_parent():
					if up is Node3D and _seatish(up) and not by_node.has(node):
						inner = true
						break
					up = up.get_parent()
				if inner:
					continue
				list.append([unit, node])
	var counts := {}
	for entry in list:
		var unit: String = entry[0]
		var node: Node3D = entry[1]
		var seats: Array = by_node.get(node, [])
		var word := String(node.get_meta("word_key", ""))
		var key := "%s %s" % [unit, "seat" if not seats.is_empty() else "NOT A SEAT"]
		counts[key] = counts.get(key, 0) + 1
		var box := _bounds(node)
		var why := ""
		if seats.is_empty():
			var tallest := 0.0
			for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
				if mesh.mesh:
					tallest = maxf(tallest, seating.mesh_bounds(mesh).size.y)
			why = " meshes=%d tallest=%.2f size=%s" % [node.find_children("*", "MeshInstance3D", true, false).size() + int(node is MeshInstance3D), tallest, (box.size * 1.3).snappedf(.01)]
		print("SEATNODE %s %s word=%s seats=%d%s" % [unit, town.get_path_to(node), word, seats.size(), why])
	print("SEAT COUNTS %s" % counts)
	if OS.get_environment("VT_SIT") == "0":
		return
	var player = main.player
	var tested := 0
	var sat := 0
	for entry in list:
		var unit: String = entry[0]
		var node: Node3D = entry[1]
		if not by_node.has(node):
			continue
		for seat: Dictionary in by_node[node]:
			tested += 1
			seating.refresh(seat)
			var point: Vector3 = seat.point
			var forward: Vector3 = seat.forward
			var side := forward.cross(Vector3.UP)
			var floor_y := _floor(point, node)
			var result := "unreachable"
			var from_dir := ""
			var occupied := seating.occupant(seat) != null
			if occupied:
				result = "occupied by a figure"
			else:
				for dir in [forward, side, -side, -forward]:
					for d in [0.9, 1.4]:
						var spot: Vector3 = point + dir * d
						spot.y = floor_y + 0.05
						player.global_position = spot
						player.velocity = Vector3.ZERO
						await physics_frame
						await physics_frame
						if seating.seat_on(node).is_empty():
							continue
						var picked: Dictionary = seating.seat_on(node)
						if not is_same(picked, seat):
							continue
						if not seating.sit_on(node):
							continue
						for i in 40:
							await physics_frame
						from_dir = ["front", "side", "side", "back"][[forward, side, -side, -forward].find(dir)]
						var expected: Vector3 = seating.seat_pose(seat, seat.point, seat.forward)
						var off: float = player.global_position.distance_to(expected)
						var yaw: float = atan2(-seat.forward.x, -seat.forward.z)
						var turn: float = absf(angle_difference(player.rotation.y, yaw))
						var back := _back_check(node, seat)
						result = "sat from %s off=%.2f turn=%.0fdeg seat_y=%.2f above_floor=%.2f %s" % [from_dir, off, rad_to_deg(turn), seat.point.y, (seat.point.y - floor_y), back]
						seating.stand()
						for i in 40:
							await physics_frame
						result += " stood=%s" % (not player.seated)
						if player.seated:
							seating.unstuck(null)
							for i in 30:
								await physics_frame
						sat += 1
						break
					if from_dir != "":
						break
			var bed := " bed" if seat.get("bed", false) else ""
			print("SIT %s %s%s at %s: %s" % [unit, town.get_path_to(node), bed, town.to_local(point).snappedf(.01), result])
	print("SIT SUMMARY: %d seat points, %d sat (others occupied or unreachable)" % [tested, sat])

func _floor(point: Vector3, node: Node3D) -> float:
	var ray := PhysicsRayQueryParameters3D.create(point + Vector3.UP * 0.05, point + Vector3.DOWN * 3.0, 1)
	var rids: Array[RID] = []
	for body in node.find_children("*", "CollisionObject3D", true, false):
		rids.append(body.get_rid())
	if node is CollisionObject3D:
		rids.append(node.get_rid())
	ray.exclude = rids
	var hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.position.y if not hit.is_empty() else point.y - 0.5

## The seat's backrest (meshes of the seat node taller than the seat point): the seat should face
## away from it.
func _back_check(node: Node3D, seat: Dictionary) -> String:
	if seat.get("bed", false):
		return ""
	var sum := Vector3.ZERO
	var n := 0
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		var b: AABB = main.seating.mesh_bounds(mesh)
		if b.end.y > seat.point.y + 0.25 and b.size.y > 0.2:
			sum += b.get_center()
			n += 1
	if n == 0:
		return "no_back"
	var to_back: Vector3 = sum / n - seat.point
	to_back.y = 0
	if to_back.length() < 0.05:
		return "back_centered"
	var dot: float = to_back.normalized().dot(seat.forward)
	return "faces_away_from_back" if dot < -0.3 else "FACES_BACK(dot=%.2f)" % dot

# ---------------------------------------------------------------- words
func _words(parts: Dictionary) -> void:
	var av = main.area_vocabulary
	var live := {}
	var per_unit := {}
	for target in av.assignments:
		if not is_instance_valid(target):
			continue
		var unit := _unit_of(target, parts)
		var entry: Dictionary = av.assignments[target]
		if not live.has(entry.zone):
			live[entry.zone] = {}
		live[entry.zone][entry.key] = true
		if unit == "":
			continue
		per_unit[unit] = per_unit.get(unit, 0) + 1
		var p: Vector3 = entry.point
		var floor_y := _floor(target.global_position + Vector3.UP * 0.3, target)
		print("WORD %s %s key=%s zone=%s at %s visible=%s" % [unit, town.get_path_to(target), entry.key, entry.zone, p.snappedf(.1), target.is_visible_in_tree()])
	print("WORD TARGETS per unit %s" % per_unit)
	# Word roots with no pick shape (decorative: they add no word).
	for unit in UNITS:
		for part in parts[unit]:
			for node in [part] + part.find_children("*", "Node3D", true, false):
				var key := String(node.get_meta("word_key", ""))
				if key == "" or av.assignments.has(node):
					continue
				var picks := 0
				for body in node.find_children("*", "CollisionObject3D", true, false) + ([node] if node is CollisionObject3D else []):
					if body.collision_layer != 0:
						picks += 1
				var inter := preload("res://scripts/core/interactable.gd").find_for(node, town) != null
				var parent_word := ""
				var up: Node = node.get_parent()
				while up != null and up != town:
					if String(up.get_meta("word_key", "")) != "":
						parent_word = String(up.get_meta("word_key"))
						break
					up = up.get_parent()
				print("UNPICKED %s %s key=%s pick_bodies=%d interactable=%s visible=%s inside_word=%s" % [unit, town.get_path_to(node), key, picks, inter, node.is_visible_in_tree(), parent_word])
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/journal_places.json"))
	var from_games: Array = index.get("from_games", [])
	for zone in ZONES:
		var listed: Array = []
		for key in index.words:
			if zone in index.words[key]:
				listed.append(key)
		var missing := listed.filter(func(k): return not live.get(zone, {}).has(k))
		var extra: Array = live.get(zone, {}).keys().filter(func(k): return not k in listed)
		print("ZONE %s: %d indexed, %d live; indexed with no live target: %s (from games: %s); live not indexed: %s" % [zone, listed.size(), live.get(zone, {}).size(), missing.filter(func(k): return not k in from_games), missing.filter(func(k): return k in from_games), extra])

# ---------------------------------------------------------------- journal
func _journal() -> void:
	main.toggle_study_journal()
	await process_frame
	var book = main.hud.journal_book
	for id in ["church", "chapel", "home", "school", "library", "hospital", "playground"]:
		print("JOURNAL chapter %s: %d stickers, name '%s', in order %s" % [id, book.chapter_keys(id).size(), book.place_name(id), id in book.chapter_order])
	main.toggle_study_journal()
