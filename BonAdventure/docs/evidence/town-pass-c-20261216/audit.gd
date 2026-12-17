extends SceneTree
## Town pass, group c (16 Dec 2026): bank, police, airport, warehouse, mystery, barn.
## Numbers only (no pictures): each unit's root and size, every seat-like node and whether it is a
## seat, every word target of the units' journal chapters (zones) with a line-of-sight test from
## standing spots around it, and the visible pieces that carry no word.
## HOME=<scratch>/home-c VT_FOCUS=bank,police,airport,warehouse,mystery,barn VT_SPAWN=none \
##   godot --headless --path . --script res://docs/evidence/town-pass-c-20261216/audit.gd
const Interaction := preload("res://scripts/player/interaction_controller.gd")
const ROOTS := {"bank": ["RelocatedSites/Bank"], "police": ["RelocatedSites/Police", "People/CrocodilePoliceOfficer", "People/CatEvidenceOfficer"],
	"airport": ["Airport", "RelocatedSites/Travel"], "warehouse": ["Warehouse"], "mystery": ["MysteryHouse"], "barn": ["Barn"]}
const ZONES := ["bank", "police", "airport", "control_tower", "warehouse", "mystery_house", "farm"]
const FIGURE_LAYER: int = preload("res://scripts/characters/house_characters.gd").FIGURE_LAYER
const SEATISH := ["chair", "bench", "armchair", "sofa", "wheelchair", "stool", "cushion", "bed", "pouf", "couch", "seat"]
var main: Node
var town: Node3D

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	town = main.get_node("Apartment")
	var ends := Time.get_ticks_msec() + 240000
	while not main.pending_units.is_empty() and Time.get_ticks_msec() < ends:
		await process_frame
	for i in 20:
		await physics_frame
	print("LOADED ", town.get_meta("loaded_units", []))
	for unit in ROOTS:
		for path in ROOTS[unit]:
			var node: Node3D = town.get_node_or_null(path)
			if node == null:
				print("ROOT %s %s missing" % [unit, path])
				continue
			print("ROOT %s %s pos %s rotY %.1f bounds %s" % [unit, path, node.position.snappedf(.01), rad_to_deg(node.rotation.y), _bounds(node)])
	_seats()
	_words()
	_no_word()
	_probe()
	print("AUDIT DONE")
	quit(0)

func _unit_of(node: Node) -> String:
	for unit in ROOTS:
		for path in ROOTS[unit]:
			var top := town.get_node_or_null(path)
			if top != null and (top == node or top.is_ancestor_of(node)):
				return unit
	return ""

func _bounds(node: Node3D) -> String:
	var box := AABB()
	var first := true
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null or not mesh.is_visible_in_tree():
			continue
		var b: AABB = town.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return "%s..%s" % [box.position.snappedf(.1), box.end.snappedf(.1)]

func _seats() -> void:
	var seen := {}
	for seat in main.seating.seats:
		var unit := _unit_of(seat.node)
		if unit == "":
			continue
		seen[seat.node] = true
		print("SEAT %s %s label=%s word=%s at %s fwd %s" % [unit, town.get_path_to(seat.node), seat.label, seat.node.get_meta("word_key", ""), town.to_local(seat.point).snappedf(.01), (seat.forward as Vector3).snappedf(.01)])
	for unit in ROOTS:
		for path in ROOTS[unit]:
			var top := town.get_node_or_null(path)
			if top == null:
				continue
			for node in top.find_children("*", "Node3D", true, false):
				var word := String(node.get_meta("word_key", ""))
				var title := String(node.name).to_lower()
				var hit := word in SEATISH
				for s in SEATISH:
					if s in title and not ("leg" in title or "back" in title or "arm" in title):
						hit = true
				if not hit or seen.has(node) or seen.keys().any(func(s) -> bool: return node.is_ancestor_of(s) or s.is_ancestor_of(node)):
					continue
				var sizes: Array = []
				for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
					if mesh.mesh != null:
						sizes.append((mesh.global_transform * mesh.get_aabb()).size.snappedf(.01))
				if sizes.is_empty():
					continue
				print("NOT A SEAT %s %s word=%s at %s meshes %s" % [unit, town.get_path_to(node), word, town.to_local(node.global_position).snappedf(.01), sizes.slice(0, 6)])

func _words() -> void:
	var space: PhysicsDirectSpaceState3D = town.get_world_3d().direct_space_state
	var per_zone := {}
	for target in main.area_vocabulary.assignments:
		if not is_instance_valid(target):
			continue
		var a: Dictionary = main.area_vocabulary.assignments[target]
		if not a.zone in ZONES and _unit_of(target) == "":
			continue
		var centre: Vector3 = town.to_global(a.point)
		# Aim points: the centre of each collision shape of the target (and the envelope centre).
		var aims: Array = [centre]
		for body in target.find_children("*", "CollisionObject3D", true, false) + ([target] if target is CollisionObject3D else []):
			if body.collision_layer == 0 or Interaction.vocabulary_target(body, town) != target:
				continue
			for shape in body.get_children():
				if shape is CollisionShape3D and not shape.disabled and shape.shape != null and aims.size() < 40:
					var box: AABB = shape.shape.get_debug_mesh().get_aabb()
					aims.append(shape.to_global(box.get_center()))
					for i in 8:
						aims.append(shape.to_global(box.get_endpoint(i).lerp(box.get_center(), .3)))
		var seen := 0
		var tried := 0
		var blockers := {}
		for d in [1.6, 3.0, 5.0]:
			for k in 8:
				var dir := Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 8.0)
				var foot: Vector3 = centre + dir * float(d) * 1.3
				# The floor under the spot: the first surface at least 0.5 m below the target
				# (any height for a target lying on the floor), so no spot lands on a roof.
				var floor_hit := {}
				var skip: Array[RID] = []
				var top: float = 0.4 * 1.3 if (centre.y - town.global_position.y) < 0.6 * 1.3 else 0.3 * 1.3
				for tries in 5:
					var down := PhysicsRayQueryParameters3D.create(Vector3(foot.x, centre.y + top, foot.z), Vector3(foot.x, centre.y - 7.0 * 1.3, foot.z))
					down.exclude = skip
					var h := space.intersect_ray(down)
					if h.is_empty():
						break
					if h.position.y <= centre.y - 0.5 * 1.3 or (centre.y - town.global_position.y) < 0.6 * 1.3:
						floor_hit = h
						break
					skip.append(h.rid)
				if floor_hit.is_empty():
					continue
				var eye: Vector3 = floor_hit.position + Vector3.UP * 1.45 * 1.3
				# The standing spot must be free (not inside a wall or a counter).
				var up := PhysicsRayQueryParameters3D.create(floor_hit.position + Vector3.UP * 0.3, eye)
				if not space.intersect_ray(up).is_empty():
					continue
				tried += 1
				for aim in aims:
					var ray := PhysicsRayQueryParameters3D.create(eye, aim)
					ray.collide_with_areas = true
					ray.collision_mask = 0xFFFFFFFF & ~FIGURE_LAYER
					var hit := space.intersect_ray(ray)
					if not hit.is_empty() and eye.distance_to(hit.position) < 12.0 and Interaction.vocabulary_target(hit.collider, town) == target:
						seen += 1
						break
					elif not hit.is_empty():
						var by := str(town.get_path_to(hit.collider))
						blockers[by] = int(blockers.get(by, 0)) + 1
		var line := "WORD %s %s key=%s at %s seen %d/%d" % [a.zone, town.get_path_to(target), a.key, (a.point as Vector3).snappedf(.01), seen, tried]
		if seen == 0 and not blockers.is_empty():
			var top: Array = blockers.keys()
			top.sort_custom(func(x, y) -> bool: return blockers[x] > blockers[y])
			line += " blocked by %s" % [top.slice(0, 2)]
		print(line)
		if not per_zone.has(a.zone):
			per_zone[a.zone] = {}
		var entry: Array = per_zone[a.zone].get(a.key, [0, 0])
		entry[0] += 1
		entry[1] += int(seen > 0)
		per_zone[a.zone][a.key] = entry
	for zone in per_zone:
		var keys: Array = per_zone[zone].keys()
		keys.sort()
		var blind := keys.filter(func(k) -> bool: return per_zone[zone][k][1] == 0)
		var listed: Array = main.area_vocabulary.groups.get(zone, [])
		print("ZONE %s: %d keys in chapter (%d indexed here), no visible target for: %s" % [zone, listed.size(), keys.size(), blind])

## Meshes in the units with no word above them, grouped by name stem (so a learner might expect a word).
func _no_word() -> void:
	var stems := {}
	for unit in ROOTS:
		for path in ROOTS[unit]:
			var top := town.get_node_or_null(path)
			if top == null:
				continue
			for mesh: MeshInstance3D in top.find_children("*", "MeshInstance3D", true, false):
				if mesh.mesh == null or not mesh.is_visible_in_tree():
					continue
				var at: Node = mesh
				var worded := false
				while at != null and at != town:
					if at.has_meta("word_key") or at.has_meta("exterior_word") or at.has_meta("vocabulary_root_path"):
						worded = true
						break
					at = at.get_parent()
				if worded:
					continue
				var name := String(mesh.name)
				if name.begins_with("@") or name.begins_with("Baked") or name.begins_with("Mesh"):
					name = String(mesh.get_parent().name)
				var stem := name.rstrip("0123456789 _").to_lower()
				var key := "%s|%s" % [unit, stem]
				stems[key] = int(stems.get(key, 0)) + 1
	var keys := stems.keys()
	keys.sort()
	for key in keys:
		print("NOWORD %s x%d" % [key, stems[key]])

## Bodies near the named spots (town coordinates): what stands there and its collision boxes.
const PROBES := {"gate seat": Vector3(-84.4, 0.6, 251.9), "bank mat": Vector3(125.8, 0.1, 108.0), "police mat": Vector3(-138.3, 0.1, 80.0),
	"police lockers": Vector3(-160.6, 1.4, 83.0), "carousel": Vector3(-85.0, 0.5, 239.6), "bag belt": Vector3(-106.5, 0.5, 253.3), "tower south desk": Vector3(-71.0, 22.6, 244.05)}
func _probe() -> void:
	for label in PROBES:
		var at: Vector3 = PROBES[label]
		for body in town.find_children("*", "CollisionObject3D", true, false):
			if body.collision_layer == 0 and not body is Area3D:
				continue
			for shape in body.get_children():
				if not shape is CollisionShape3D or shape.shape == null or shape.disabled:
					continue
				var box: AABB = town.global_transform.affine_inverse() * shape.global_transform * shape.shape.get_debug_mesh().get_aabb()
				if box.grow(0.6).has_point(at):
					print("PROBE %s: %s %s layer %d box %s..%s word %s" % [label, town.get_path_to(body), body.get_class(), body.collision_layer, box.position.snappedf(.01), box.end.snappedf(.01), Interaction.vocabulary_target(body, town)])
