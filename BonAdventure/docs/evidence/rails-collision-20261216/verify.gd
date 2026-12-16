extends SceneTree
## 16 Dec 2026 rails collision (docs/evidence/rails-collision-20261216/NOTES.md): a player-sized
## capsule (0.3 m radius, 1.6 m, as docs/evidence/library-shelves-20261111/verify.gd) walks across
## each fixed rail and must be stopped by the rail's own body ("<rail> solid"); a low ball (0.1 m)
## at the rail's height checks rails near the ground. Lanes beside the rails must stay open.
## World coordinates measured by scan.gd (town scale 1.3); a capsule walk's y is set to the floor found
## below its start + 0.82 (an empty body prefix: anything may stop it, e.g. glass or a bicycle).
## HOME=<scratch> VT_FOCUS=all VT_SPAWN=none godot --headless --path . --script res://docs/evidence/rails-collision-20261216/verify.gd
## Writes nothing.
const MASK := 1 | 256
var checks := 0
var failures := 0
var space: PhysicsDirectSpaceState3D

# [label, from, to, ball radius (0 = capsule), must the rail's body stop it?, body name prefix]
const WALKS := [
	["bank queue rope, west end", Vector3(172.9, .80, 141.35), Vector3(172.9, .80, 143.35), 0.0, true, "Queue rail solid"],
	["bank queue rope, east end", Vector3(174.3, .80, 141.35), Vector3(174.3, .80, 143.35), 0.0, true, "Queue rail solid"],
	["bank queue rope2, west end", Vector3(172.9, .80, 138.80), Vector3(172.9, .80, 136.80), 0.0, true, "Queue rail solid"],
	["bank queue rope2, east end", Vector3(174.3, .80, 138.80), Vector3(174.3, .80, 136.80), 0.0, true, "Queue rail solid"],
	["bank queue lane between the ropes", Vector3(171.0, .80, 140.07), Vector3(176.2, .80, 140.07), 0.0, false, ""],
	["hospital therapy bar east, south half", Vector3(77.35, 15.40, 323.0), Vector3(75.55, 15.40, 323.0), 0.0, true, "Therapy bar solid"],
	["hospital therapy bar east, north half", Vector3(77.35, 15.40, 325.0), Vector3(75.55, 15.40, 325.0), 0.0, true, "Therapy bar solid"],
	["hospital therapy bar west, south half", Vector3(77.35, 15.40, 323.0), Vector3(79.15, 15.40, 323.0), 0.0, true, "Therapy bar solid"],
	["hospital therapy bar west, north half", Vector3(77.35, 15.40, 325.0), Vector3(79.15, 15.40, 325.0), 0.0, true, "Therapy bar solid"],
	["hospital walk between the therapy bars", Vector3(77.35, 15.40, 321.0), Vector3(77.35, 15.40, 327.0), 0.0, false, ""],
	["police viewing rail, south", Vector3(-201.5, 0, 95.0), Vector3(-203.3, 0, 95.0), 0.0, true, "Viewing rail solid"],
	["police viewing rail, north", Vector3(-203.3, 0, 99.0), Vector3(-201.5, 0, 99.0), 0.0, true, "Viewing rail solid"],
	["playground west tower deck, north edge (ball .2 m at 0.5 m above the deck)", Vector3(82.2, 2.7, 243.4), Vector3(82.2, 2.7, 240.8), .2, true, ""],
	["playground west tower deck, south edge (ball .2 m at 0.5 m above the deck)", Vector3(82.2, 2.7, 243.4), Vector3(82.2, 2.7, 246.0), .2, true, ""],
	["playground east tower deck, south edge (ball .2 m at 0.5 m above the deck)", Vector3(71.2, 2.7, 243.4), Vector3(71.2, 2.7, 246.0), .2, true, ""],
	["airport queue tape, west", Vector3(-143.6, 0, 323.2), Vector3(-143.6, 0, 325.2), 0.0, true, "Queue tape solid"],
	["airport queue tape, east", Vector3(-142.0, 0, 325.2), Vector3(-142.0, 0, 323.2), 0.0, true, "Queue tape solid"],
	["airport tower stair balustrade, ground flight (ball)", Vector3(-96.3, 2.54, 322.92), Vector3(-94.9, 2.54, 322.92), .1, true, "Stair balustrade solid"],
	["airport tower stair balustrade, second flight (ball)", Vector3(-96.3, 9.69, 322.92), Vector3(-94.9, 9.69, 322.92), .1, true, "Stair balustrade solid"],
	["home pool handrail (ball at the rail)", Vector3(23.46, .55, 20.9), Vector3(23.46, .55, 21.9), .1, true, "Pool handrail solid"],
	["school bus shelter, walking in from behind (west)", Vector3(-13.6, 0, 270.2), Vector3(-13.6, 0, 268.0), 0.0, true, ""],
	["school bus shelter, walking in from behind (east)", Vector3(-12.2, 0, 270.2), Vector3(-12.2, 0, 268.0), 0.0, true, ""],
	["school bike rack hoop 1", Vector3(43.68, 0, 281.5), Vector3(43.68, 0, 285.8), 0.0, true, ""],
	["school bike rack hoop 2", Vector3(44.59, 0, 281.5), Vector3(44.59, 0, 285.8), 0.0, true, ""],
	["school bike rack hoop 3", Vector3(45.5, 0, 281.5), Vector3(45.5, 0, 285.8), 0.0, true, ""],
	["school bike rack hoop 4", Vector3(46.41, 0, 281.5), Vector3(46.41, 0, 285.8), 0.0, true, ""],
	["school bike rack hoop 5", Vector3(47.32, 0, 281.5), Vector3(47.32, 0, 285.8), 0.0, true, "Bike rack solid"],
]

func _initialize() -> void: run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("bake_world_only", true)
	root.add_child(game)
	game.set_process(false)
	while game.apartment == null or not game.apartment.has_meta("translated_signs"):
		await process_frame
	for i in 4:
		await physics_frame
	space = game.apartment.get_world_3d().direct_space_state
	for walk in WALKS:
		var from: Vector3 = walk[1]
		var to: Vector3 = walk[2]
		if walk[3] == 0.0:
			var down := space.intersect_ray(PhysicsRayQueryParameters3D.create(from + Vector3(0, 2.0, 0), from - Vector3(0, 30, 0), 1))
			var lift := Vector3(0, (down.position.y if down else 0.0) + .82 - from.y, 0)
			from += lift
			to += lift
			print("     %s: floor %.2f" % [walk[0], from.y - .82])
		var hit := _walk(from, to, walk[3])
		if walk[4]:
			check(hit != "" and hit.begins_with(walk[5]), "%s: stopped by %s" % [walk[0], hit if hit != "" else "nothing"])
		else:
			check(hit == "", "%s: clear %s" % [walk[0], hit])
	# The shelter's back glass already stops a walker; the rail itself must have its own body.
	var point := PhysicsPointQueryParameters3D.new()
	point.position = Vector3(-13.0, .26, 268.84)
	point.collision_mask = MASK
	var names := []
	for hit in space.intersect_point(point):
		names.append(_name(hit.collider_id))
	check(names.has("Shelter back rail solid"), "school Shelter back rail has a body at its centre: %s" % [names])
	print("RAILS VERIFY: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

## Sweeps the shape from `from` to `to`; returns the name of what stops it ("" when nothing does).
func _walk(from: Vector3, to: Vector3, ball: float) -> String:
	var shape: Shape3D
	if ball > 0.0:
		shape = SphereShape3D.new()
		shape.radius = ball
	else:
		shape = CapsuleShape3D.new()
		shape.radius = .3
		shape.height = 1.6
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = MASK
	query.collide_with_areas = false
	query.transform = Transform3D(Basis.IDENTITY, from)
	if not space.intersect_shape(query, 1).is_empty():
		var start: Dictionary = space.get_rest_info(query)
		return "start blocked (%s)" % _name(start.get("collider_id", 0))
	query.motion = to - from
	var cast := space.cast_motion(query)
	if cast[1] >= 1.0:
		return ""
	query.transform = Transform3D(Basis.IDENTITY, from + (to - from) * cast[1])
	query.motion = Vector3.ZERO
	var rest: Dictionary = space.get_rest_info(query)
	return (_name(rest.get("collider_id", 0)) if not rest.is_empty() else "something") + " at %s" % (from + (to - from) * cast[1]).snappedf(.01)

func _name(id: int) -> String:
	var body := instance_from_id(id) as Node
	if body == null:
		return "?"
	var label := String(body.name)
	if label.begins_with("@") or label == "RoofSolid":
		label += " under " + String(body.get_parent().name)
	return label
