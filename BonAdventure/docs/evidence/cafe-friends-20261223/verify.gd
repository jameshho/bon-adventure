extends SceneTree
## The friends at the café tables (23 Dec 2026, README.md here): each sits on its own chair, clear of the table top, with
## the food it talks about in front of it, says only lines about that food, and leaves the room walkable.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . --script res://docs/evidence/cafe-friends-20261223/verify.gd
const Registry := preload("res://scripts/characters/npc_registry.gd")
const Interactable := preload("res://scripts/core/interactable.gd")
## id -> [words of the food in front of it, what each Spanish line must name]
const FOOD := {"lola": [["food"], ["queso", "fruta"]], "hugo": [["breakfast"], ["pan"]], "nina": [["hamburger", "french fries"], ["hamburguesa"]],
	"paco": [["pizza"], ["pizza"]], "tito": [["taco"], ["taco"]], "clara": [["burrito"], ["burrito"]]}
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS: " if ok else "FAIL: ", label)

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	while game.get("indoor_visibility") == null:
		await process_frame
	for i in 30:
		await physics_frame
	var town: Node3D = game.apartment
	var back := town.global_transform.affine_inverse()
	var rooms := {}
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	for id in FOOD:
		var entry := Registry.spec(id)
		var npc := town.get_node_or_null(str(entry.node)) as Node3D
		check(npc != null, "%s is in the town" % id)
		if npc == null:
			continue
		rooms[entry.unit] = rooms.get(entry.unit, 0) + 1
		var at := Registry.point(entry.at)
		var ahead := Registry.direction(entry.facing)
		var own: Dictionary = game.seating.nearest_seat_to(town.to_global(at))
		check(back.basis.get_scale().x > 0 and town.to_local(own.point).distance_to(at) < 0.06, "%s: the chair stands under it (%.2f off)" % [id, town.to_local(own.point).distance_to(at)])
		check(game.seating.occupant(own) == npc, "%s: its chair is taken" % id)
		# The table, and the food on it.
		var table: Node3D = null
		var near := []
		for node in town.get_node(str(entry.node).get_base_dir()).find_children("*", "Node3D", true, false):
			if not node.has_meta("word_key"):
				continue
			var key := str(node.get_meta("word_key"))
			var off := town.to_local(node.global_position) - at
			if key == "table" and Vector2(off.x, off.z).length() < 1.6 and off.normalized().dot(ahead) > 0.5:
				table = node
			if key in FOOD[id][0] and Vector2(off.x, off.z).length() < 1.5 and off.dot(ahead) > 0.4:
				near.append(key)
		check(FOOD[id][0].all(func(k): return k in near), "%s: its food is on the table in front %s" % [id, near])
		var top := AABB()
		for view in table.find_children("*", "MeshInstance3D", true, false):
			if view.mesh != null:
				var box: AABB = back * view.global_transform * view.get_aabb()
				top = box if top.size == Vector3.ZERO else top.merge(box)
		var low := INF
		var into := -INF
		var wall := 0
		for view in npc.find_children("*", "MeshInstance3D", true, false):
			if view.mesh == null or not view.visible or "Tail" in str(npc.get_path_to(view)):
				continue
			for surface in view.mesh.get_surface_count():
				for vertex in view.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
					var p: Vector3 = back * (view.global_transform * vertex)
					low = minf(low, p.y)
					if p.y > top.end.y - 0.05:
						var edge := (top.get_center() - p).dot(ahead) - (top.size.x if absf(ahead.x) > 0.5 else top.size.z) * 0.5
						into = maxf(into, -edge)
		check(absf(low - at.y) < 0.09, "%s: rests on the cushion (%.3f)" % [id, low - at.y])
		check(into < 0.2, "%s: at most a paw over the table's edge (%.2f)" % [id, into])
		# What stands in the chair's old place, and room to walk behind the chair.
		var shape := SphereShape3D.new()
		shape.radius = 0.12
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = shape
		query.collision_mask = 1
		query.transform.origin = town.to_global(at + ahead * float(entry.pull) - ahead * 0.25 + Vector3.UP * 0.35)
		var ghosts := space.intersect_shape(query).map(func(h): return str(town.get_path_to(h.collider)))
		check(ghosts.is_empty(), "%s: nothing invisible is left where the chair stood %s" % [id, ghosts])
		# Talking.
		var talk = Interactable.on(npc)
		check(talk != null and talk.enabled and talk.kind == Interactable.Kind.TALK, "%s talks (E, click or tap)" % id)
		var said := {}
		for i in 40:
			game.npc_chatter.clock += 100.0
			var line: Dictionary = game.npc_chatter.next_line(npc)
			said[str(line.id)] = str(game.npc_chatter.lexicon.phrases[line.id].es)
		check(said.size() == 3 and said.values().all(func(s): return FOOD[id][1].any(func(w): return w in s.to_lower())), "%s: every line names its food %s" % [id, said.values()])
		game.npc_chatter.talk(npc)
		check(game.shop_panel.is_dialogue_visible(), "%s: the line shows in the dialogue box" % id)
		game.shop_panel.hide_dialogue()
	check(rooms.size() == 3 and rooms.values().max() <= 2, "at most two friends a room %s" % rooms)
	print("CAFE FRIENDS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
