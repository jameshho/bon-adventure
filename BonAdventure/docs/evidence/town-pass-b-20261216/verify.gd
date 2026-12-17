extends SceneTree
## Town pass, group b (16 Dec 2026, NOTES.md): supermarket, Alta Cocina (restaurants), Pizza and
## Burger, taquería, bakery, sports, clothing, electronics and furniture stores.
##   survey  (headless is fine): every seat-like node (is it a seat, where, facing), BonBon sat on
##           every seat (where he ended, which way he faced), every word target of the units'
##           places (can a click from a standing spot reach it), and the journal chapters.
##   views   (needs a renderer): views=<name>:<ex>,<ey>,<ez>:<tx>,<ty>,<tz>;... in town coordinates,
##           or the built-in VIEWS list; tag=<prefix> names the pictures.
##   sits    (needs a renderer): BonBon on one seat of each kind, pictured from the side.
## HOME=<scratch>/home-b VT_FOCUS=supermarket,restaurants,burger,taqueria,bakery,sports,clothing,\
##   electronics,furniture VT_SPAWN=none godot --path . [--headless] --audio-driver Dummy \
##   --script res://docs/evidence/town-pass-b-20261216/verify.gd -- survey
const OUT := "res://docs/evidence/town-pass-b-20261216/"
const UNITS := ["supermarket", "restaurants", "burger", "taqueria", "bakery", "sports", "clothing", "electronics", "furniture"]
const ZONES := ["supermarket", "fine_dining", "burger", "taqueria", "bakery", "sports", "clothing", "electronics", "furniture"]
const SEATISH := ["chair", "bench", "armchair", "sofa", "stool", "cushion", "bed", "pouf", "ottoman", "couch", "booth", "banquette", "seat"]
const EYE := 1.1
## Built-in views (town coordinates): eye, target. BonBon's eye height is about 1.1 m.
const VIEWS := {
	# supermarket (front faces +x / east side at x -133)
	"super_front": [Vector3(-118, 2.0, 126), Vector3(-133, 3.0, 126)],
	"super_plaque": [Vector3(-127, 1.6, 119), Vector3(-132.5, 2.0, 124)],
	"super_entry": [Vector3(-135.4, 1.1, 126), Vector3(-150, 1.0, 126)],
	"super_aisles": [Vector3(-136, 1.6, 134), Vector3(-155, 0.8, 118)],
	"super_back": [Vector3(-156, 1.6, 116), Vector3(-137, 0.8, 136)],
	"super_cafe": [Vector3(-140, 1.6, 115), Vector3(-155, 0.6, 137)],
	# Alta Cocina (front +z at z 41.95)
	"alta_front": [Vector3(-37, 1.8, 58), Vector3(-37, 2.5, 42)],
	"alta_dining": [Vector3(-37, 1.6, 39.5), Vector3(-37, 0.6, 27)],
	"alta_dining_w": [Vector3(-24, 1.6, 40), Vector3(-48, 0.6, 28)],
	"alta_back": [Vector3(-47, 1.6, 23), Vector3(-30, 0.8, 38)],
	# Pizza and Burger
	"burger_front": [Vector3(-86, 2.0, 60), Vector3(-86, 2.0, 40)],
	"burger_in": [Vector3(-80, 1.6, 39), Vector3(-95, 0.6, 28)],
	"burger_in2": [Vector3(-98, 1.6, 27), Vector3(-80, 0.6, 38)],
	# Taquería
	"taco_front": [Vector3(-61, 1.8, 56), Vector3(-61, 2.0, 42)],
	"taco_in": [Vector3(-61, 1.6, 39.8), Vector3(-61, 0.6, 27)],
	"taco_in2": [Vector3(-56, 1.6, 28), Vector3(-66, 0.6, 40)],
	# bakery (front faces -x at x 126)
	"bakery_front": [Vector3(112, 1.8, 166), Vector3(126, 2.0, 166)],
	"bakery_in": [Vector3(128.3, 1.6, 166), Vector3(146, 0.6, 166)],
	"bakery_in2": [Vector3(146, 1.6, 171), Vector3(128, 0.6, 161)],
	# sports (front faces -z at z 230)
	"sports_front": [Vector3(96, 1.8, 216), Vector3(96, 2.0, 230)],
	"sports_in": [Vector3(96, 1.6, 232.3), Vector3(96, 0.6, 252)],
	"sports_in2": [Vector3(101, 1.6, 252), Vector3(91, 0.6, 233)],
	# clothing (front +x at x -129)
	"clothing_front": [Vector3(-117, 1.8, 164), Vector3(-130, 2.0, 164)],
	"clothing_in": [Vector3(-131.6, 1.6, 164), Vector3(-143, 0.6, 164)],
	"clothing_in2": [Vector3(-143, 1.6, 159.5), Vector3(-131, 0.6, 168)],
	# electronics (front -x at x 125.3)
	"elec_front": [Vector3(113, 1.8, 137), Vector3(125.3, 2.2, 137)],
	"elec_in": [Vector3(127.6, 1.6, 137), Vector3(140, 0.6, 137)],
	"elec_in2": [Vector3(139.5, 1.6, 132), Vector3(127, 0.6, 141.5)],
	# furniture (front -z, z ~227)
	"furn_front": [Vector3(126, 1.8, 213), Vector3(126, 2.2, 227.5)],
	"furn_in": [Vector3(126, 1.6, 229.5), Vector3(126, 0.6, 252)],
	"furn_in2": [Vector3(136, 1.6, 251), Vector3(116, 0.6, 230)],
}

var main
var town: Node3D
var lines: Array = []

func _initialize() -> void:
	run.call_deferred()

func say(text: String) -> void:
	print(text)
	lines.append(text)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := "survey" if args.is_empty() else String(args[0])
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	town = main.get_node("Apartment")
	var ends := Time.get_ticks_msec() + 240000
	while not main.pending_units.is_empty() and Time.get_ticks_msec() < ends:
		await process_frame
	for i in 20:
		await process_frame
	main.day_night.set_time(13.0 * 60.0)
	main.day_night.pause()
	if mode == "survey":
		if not args.has("words"):
			await _seat_survey()
			await _sit_all()
		_word_survey()
		var f := FileAccess.open(ProjectSettings.globalize_path(OUT + "survey_%s.txt" % (args[1] if args.size() > 1 else "after")), FileAccess.WRITE)
		f.store_string("\n".join(lines) + "\n")
	elif mode == "dump":
		for a in args:
			if String(a).begins_with("paths="):
				for path in String(a).substr(6).split("|"):
					_dump(path)
			if String(a).begins_with("label="):
				# label=TEXT: every Label3D or mesh text containing TEXT, with its path and place.
				for n in town.find_children("*", "", true, false):
					var text := ""
					if n is Label3D: text = n.text
					elif n is MeshInstance3D and n.mesh is TextMesh: text = n.mesh.text
					if text.contains(String(a).substr(6)):
						print("LABEL %s | %s | %s at %s" % [town.get_path_to(n), n.get_class(), text, town.to_local(n.global_position).snappedf(.01)])
			if String(a).begins_with("probe="):
				# probe=x,y,z0,z1: rays toward -x from town x at height y, every 0.1 m of z.
				var v := String(a).substr(6).split_floats(",")
				var space := town.get_world_3d().direct_space_state
				var z: float = v[2]
				while z <= v[3] + 0.001:
					var q := PhysicsRayQueryParameters3D.create(town.to_global(Vector3(v[0], v[1], z)), town.to_global(Vector3(v[0] - 4.0, v[1], z)))
					q.collide_with_areas = true
					var hit: Dictionary = space.intersect_ray(q)
					print("PROBE z=%.2f -> %s" % [z, ("none" if hit.is_empty() else "%s at x %.3f" % [town.get_path_to(hit.collider), town.to_local(hit.position).x])])
					z += 0.1
	elif mode == "views":
		await _views(args)
	elif mode == "sits":
		await _sit_pictures(args)
	print("TOWN PASS B %s done" % mode)
	quit(0)

func unit_of(node: Node) -> String:
	for key in UNITS:
		for part in _parts(key):
			if part == node or part.is_ancestor_of(node):
				return key
	return ""

var _parts_cache := {}
func _parts(key: String) -> Array:
	if not _parts_cache.has(key):
		_parts_cache[key] = preload("res://scripts/world/modular_town.gd").unit_parts(town, key)
	return _parts_cache[key]

func _seat_survey() -> void:
	var seating = main.seating
	var seat_nodes := {}
	for seat in seating.seats:
		if unit_of(seat.node) == "":
			continue
		seat_nodes[seat.node] = true
		say("SEAT %s | %s | label=%s word=%s point=%s forward=%s" % [unit_of(seat.node), town.get_path_to(seat.node), seat.label, seat.node.get_meta("word_key", ""), town.to_local(seat.point).snappedf(.01), (town.global_basis.inverse() * seat.forward).normalized().snappedf(.01)])
	var count := 0
	for key in UNITS:
		for part in _parts(key):
			for node in part.find_children("*", "Node3D", true, false):
				var word := String(node.get_meta("word_key", ""))
				var title := String(node.name).to_lower()
				var hit := word in SEATISH or bool(node.get_meta("sit_enabled", false))
				if word == "":
					for s in SEATISH:
						if s in title and not ("leg" in title or "back" in title or "frame" in title or "foot" in title or "seatbelt" in title or "seat belt" in title):
							hit = true
				if not hit or seat_nodes.has(node):
					continue
				# Skip parts of a seat that is already a seat.
				var parent_seat := false
				var up: Node = node.get_parent()
				while up != null and up != town:
					if seat_nodes.has(up):
						parent_seat = true
					up = up.get_parent()
				if parent_seat:
					continue
				var sizes := []
				for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
					if mesh.mesh == null:
						continue
					sizes.append((mesh.global_transform * mesh.get_aabb()).size.snappedf(.01))
					if sizes.size() > 4:
						break
				count += 1
				say("NOT A SEAT %s | %s | word=%s at %s meshes=%s" % [key, town.get_path_to(node), word, town.to_local(node.global_position).snappedf(.01), sizes])
	say("SEATS in my units: %d seat points; %d seat-like nodes not seats" % [seating.seats.filter(func(s): return unit_of(s.node) != "").size(), count])

## BonBon sits on every seat in my units: where he ends up and which way he faces.
func _sit_all() -> void:
	var seating = main.seating
	var player = main.player
	var ok := 0
	var bad := 0
	for seat in seating.seats.duplicate():
		if unit_of(seat.node) == "" or not is_instance_valid(seat.node):
			continue
		if player.seated:
			seating.stand()
		for i in 90:
			await physics_frame
			if not player.seated and not player.get("sit_blend"):
				break
		for i in 20:
			await physics_frame
		var reach: Vector2 = seat.reach
		player.global_position = seat.point + seat.forward * minf(1.0, reach.x - 0.3) + Vector3.UP * 0.05
		await physics_frame
		await physics_frame
		var done: bool = seating.sit_on(seat.node)
		for i in 45:
			await physics_frame
		var at: Vector3 = player.global_position
		var dist := Vector2(at.x - seat.point.x, at.z - seat.point.z).length()
		var facing: Vector3 = -player.global_basis.z
		facing.y = 0
		var dot := facing.normalized().dot(seat.forward) if facing.length() > 0.01 else 0.0
		# Back check: something solid within 0.7 m behind the seat point (at back height), and
		# nothing solid 0.45 m in front at knee height.
		var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state
		var rids: Array = [player.get_rid()]
		var q := PhysicsRayQueryParameters3D.create(seat.point + Vector3.UP * 0.35, seat.point + Vector3.UP * 0.35 - seat.forward * 0.7)
		q.exclude = rids
		var behind: Dictionary = space.intersect_ray(q)
		var q2 := PhysicsRayQueryParameters3D.create(seat.point + Vector3.UP * 0.15 + seat.forward * 0.1, seat.point + Vector3.UP * 0.15 + seat.forward * 0.45)
		q2.exclude = rids
		var front: Dictionary = space.intersect_ray(q2)
		var good: bool = done and player.seated and dist < 0.35 and dot > 0.8
		if good: ok += 1
		else: bad += 1
		say("SIT %s %s | %s | sat=%s seated=%s off=%.2f facing=%.2f behind=%s front=%s point=%s" % ["OK" if good else "BAD", unit_of(seat.node), town.get_path_to(seat.node), done, player.seated, dist, dot,
			("none" if behind.is_empty() else str(behind.collider.name)), ("clear" if front.is_empty() else str(front.collider.name)), town.to_local(seat.point).snappedf(.01)])
	if player.seated:
		seating.stand()
	say("SIT TOTAL ok=%d bad=%d" % [ok, bad])

## Every word target in my places: reachable by a click from a standing spot within reach?
func _word_survey() -> void:
	var vocab = main.area_vocabulary
	var space: PhysicsDirectSpaceState3D = town.get_world_3d().direct_space_state
	var Interaction := preload("res://scripts/player/interaction_controller.gd")
	var Interactable := preload("res://scripts/core/interactable.gd")
	var by_zone := {}
	for target in vocab.assignments:
		var entry: Dictionary = vocab.assignments[target]
		if not ZONES.has(entry.zone) and unit_of(target) == "":
			continue
		var zone: String = entry.zone
		if not by_zone.has(zone): by_zone[zone] = {}
		var reach := _reachable(target, space, Interaction, Interactable)
		var shown: bool = target.is_visible_in_tree()
		if not by_zone[zone].has(entry.key): by_zone[zone][entry.key] = []
		by_zone[zone][entry.key].append([target, reach, shown])
		if reach == "":
			say("WORD HARD %s | %s | %s | no clear line from a standing spot (%s) at %s" % [zone, entry.key, town.get_path_to(target), _blocker, entry.point.snappedf(.01)])
	# Chapters: words of the place in the journal index (fewer than 4 places).
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/journal_places.json"))
	for zone in ZONES:
		var keys: Array = []
		for key in index.words:
			var places: Array = index.words[key]
			if places.has(zone) and places.size() < 4:
				keys.append(key)
		keys.sort()
		var missing := []
		var hard := []
		for key in keys:
			var found: Array = by_zone.get(zone, {}).get(key, [])
			if found.is_empty():
				missing.append(key)
			elif not found.any(func(t): return t[1] != ""):
				hard.append(key)
		say("CHAPTER %s: %d words; no click target here now: %s; only hard to reach: %s" % [zone, keys.size(), missing, hard])
		var here: Array = by_zone.get(zone, {}).keys()
		here.sort()
		say("WORDS %s (%d): %s" % [zone, here.size(), ", ".join(here)])

## "" when no standing spot within 6 m has a clear line to the target, else the spot found.
var _blocker := ""
const FIGURE_LAYER: int = preload("res://scripts/characters/house_characters.gd").FIGURE_LAYER
func _reachable(target: Node3D, space: PhysicsDirectSpaceState3D, Interaction, Interactable) -> String:
	var aims: Array = []
	for body in target.find_children("*", "CollisionObject3D", true, false) + ([target] if target is CollisionObject3D else []):
		if body.collision_layer == 0: continue
		for shape in body.get_children():
			if shape is CollisionShape3D and not shape.disabled and shape.shape != null:
				var box: AABB = shape.shape.get_debug_mesh().get_aabb()
				aims.append(shape.to_global(box.get_center()))
				aims.append(shape.to_global(box.get_center() + Vector3(0, box.size.y * 0.35, 0)))
	_blocker = "no floor spot within 1.4 m"
	if aims.is_empty():
		_blocker = "no pick shape"
		return ""
	for aim in aims.slice(0, 6):
		for d in [1.4, 2.5, 4.0, 6.0]:
			for k in 12:
				var a := TAU * k / 12.0
				var foot: Vector3 = aim + Vector3(cos(a), 0, sin(a)) * d * town.global_basis.get_scale().x
				# A floor under the spot within 2 m below the aim, and head room.
				# Start just above the aim (not above the roof) and look down for the floor.
				var q := PhysicsRayQueryParameters3D.create(Vector3(foot.x, aim.y + 0.3, foot.z), Vector3(foot.x, aim.y - 8.0, foot.z))
				var floor_hit := space.intersect_ray(q)
				if floor_hit.is_empty(): continue
				var ground: Vector3 = floor_hit.position
				if floor_hit.normal.y < 0.8: continue
				for eye_h in [EYE, 1.9]:
					var eye: Vector3 = ground + Vector3.UP * float(eye_h)
					var up := PhysicsRayQueryParameters3D.create(ground + Vector3.UP * 0.1, eye)
					if not space.intersect_ray(up).is_empty(): continue
					var ray := PhysicsRayQueryParameters3D.create(eye, aim + (eye - aim).normalized() * -0.05)
					ray.collide_with_areas = true
					ray.collision_mask = 0xFFFFFFFF & ~FIGURE_LAYER
					ray.exclude = [main.player.get_rid()]
					var hit := space.intersect_ray(ray)
					if hit.is_empty(): continue
					# A talking plush is an interactable that keeps its word (talk_keeps_word).
					if Interaction.vocabulary_target(hit.collider, town) == target:
						return "from %s" % town.to_local(ground).snappedf(.1)
					if d == 1.4 and eye_h == EYE:
						_blocker = "first hit %s%s" % [town.get_path_to(hit.collider), " (interactable)" if Interactable.find_for(hit.collider, town) != null else ""]
					if Interactable.find_for(hit.collider, town) != null: continue
	return ""

func _camera() -> Camera3D:
	main.player.visible = false
	main.player.set_physics_process(false)
	main.player.global_position = town.to_global(Vector3(0, 300, 0))
	main.interaction.set_physics_process(false)
	main.hud.hide()
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.05
	cam.far = 400.0
	main.add_child(cam)
	cam.current = true
	return cam

func _shot(cam: Camera3D, eye: Vector3, at: Vector3, file: String) -> void:
	cam.global_position = town.to_global(eye)
	cam.look_at(town.to_global(at), Vector3.UP)
	for i in 14:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	if img.get_width() > 960:
		img.resize(960, int(img.get_height() * 960.0 / img.get_width()), Image.INTERPOLATE_BILINEAR)
	img.save_jpg(ProjectSettings.globalize_path(OUT + file + ".jpg"), 0.84)

func _views(args: Array) -> void:
	var tag := "view"
	var list := {}
	for arg in args.slice(1):
		if arg.begins_with("tag="):
			tag = arg.substr(4)
		elif arg.begins_with("views="):
			for spec in arg.substr(6).split(";", false):
				var p: PackedStringArray = spec.split(":")
				var e := p[1].split_floats(",")
				var t := p[2].split_floats(",")
				list[p[0]] = [Vector3(e[0], e[1], e[2]), Vector3(t[0], t[1], t[2])]
		elif arg.begins_with("only="):
			for name in arg.substr(5).split(","):
				if VIEWS.has(name): list[name] = VIEWS[name]
	if list.is_empty():
		list = VIEWS
	var cam := _camera()
	for name in list:
		await _shot(cam, list[name][0], list[name][1], "%s-%s" % [tag, name])
		print("VIEW %s-%s" % [tag, name])

## BonBon sitting on the seats named (node paths under the town, comma separated), pictured.
func _sit_pictures(args: Array) -> void:
	var tag := "sit"
	var paths: Array = []
	for arg in args.slice(1):
		if arg.begins_with("tag="):
			tag = arg.substr(4)
		elif arg.begins_with("seats="):
			paths = Array(arg.substr(6).split("|", false))
	main.hud.hide()
	main.interaction.set_physics_process(false)
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.05
	main.add_child(cam)
	cam.current = true
	var i := 0
	for path in paths:
		var node: Node3D = town.get_node_or_null(NodePath(path))
		if node == null:
			print("SIT PICTURE missing %s" % path)
			continue
		var seat: Dictionary = {}
		for s in main.seating.seats:
			if s.node == node:
				seat = s
				break
		if seat.is_empty():
			print("SIT PICTURE not a seat %s" % path)
			continue
		if main.player.seated:
			main.seating.stand()
			for k in 10:
				await physics_frame
		main.player.global_position = seat.point + seat.forward * 1.0 + Vector3.UP * 0.05
		await physics_frame
		main.seating.sit_on(node)
		for k in 50:
			await physics_frame
		var side: Vector3 = (seat.forward as Vector3).cross(Vector3.UP).normalized()
		var eye: Vector3 = seat.point + seat.forward * 1.6 + side * 1.3 + Vector3.UP * 1.1
		cam.global_position = eye
		cam.look_at(seat.point + Vector3.UP * 0.3, Vector3.UP)
		for k in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		if img.get_width() > 960:
			img.resize(960, int(img.get_height() * 960.0 / img.get_width()), Image.INTERPOLATE_BILINEAR)
		img.save_jpg(ProjectSettings.globalize_path(OUT + "%s-%d.jpg" % [tag, i]), 0.84)
		print("SIT PICTURE %s-%d %s seated=%s" % [tag, i, path, main.player.seated])
		i += 1

## Debug listing: a node's subtree in town coordinates and the town nodes within 3 m of it.
func _dump(path: String) -> void:
	if path.ends_with("/*"):
		var holder: Node = town.get_node_or_null(path.trim_suffix("/*"))
		for c in holder.get_children():
			if c is Node3D:
				var meshes: int = c.find_children("*", "MeshInstance3D", true, false).size() + (1 if c is MeshInstance3D else 0)
				print("CHILD %s | %s | at %s | meshes %d | word %s | metas %s" % [path, c.name, town.to_local(c.global_position).snappedf(.01), meshes, c.get_meta("word_key", ""), c.get_meta_list()])
		return
	var node: Node3D = town.get_node_or_null(path)
	if node == null:
		print("DUMP missing ", path)
		return
	print("DUMP ", path, " at ", town.to_local(node.global_position), " metas ", node.get_meta_list())
	for n in [node] + node.find_children("*", "", true, false):
		var line := "  %s %s" % [node.get_path_to(n), n.get_class()]
		if n is MeshInstance3D and n.mesh:
			var box: AABB = town.global_transform.affine_inverse() * n.global_transform * n.get_aabb()
			line += " box %s..%s" % [box.position.snappedf(.01), box.end.snappedf(.01)]
		if n is CollisionShape3D:
			line += " shape at %s" % town.to_local(n.global_position).snappedf(.01)
			if n.shape is BoxShape3D: line += " size %s" % (n.shape.size * n.global_basis.get_scale() / town.global_basis.get_scale().x).snappedf(.01)
		if n is Label3D:
			line += " text=%s at %s" % [n.text, town.to_local(n.global_position).snappedf(.01)]
		print(line)
	var parent := node.get_parent()
	for sib in parent.get_children():
		if sib is Node3D and sib != node:
			for m in [sib] + sib.find_children("*", "MeshInstance3D", true, false):
				if m is MeshInstance3D and m.mesh:
					var box: AABB = town.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
					var at := town.to_local(node.global_position)
					if box.grow(1.5).has_point(at):
						print("  NEAR %s box %s..%s" % [town.get_path_to(m), box.position.snappedf(.01), box.end.snappedf(.01)])
