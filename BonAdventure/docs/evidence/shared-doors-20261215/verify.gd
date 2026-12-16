extends SceneTree
## Shared doors check (15 Dec 2026, docs/guides/DOORS.md): every door listed in doors.json (this
## folder) is a shared door component, its old hand-built nodes are gone, its leaves are
## registered working doors with the word "door", the closed door blocks its opening, and, opened
## through the door animator, a player-sized capsule passes along the door's `through` line;
## closed again it blocks again. Static doors (interactive false) only have to be solid.
## Like docs/evidence/bank-refresh-20261118/verify.gd. Writes nothing.
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . \
##     --script res://docs/evidence/shared-doors-20261215/verify.gd [-- police airport ...]
const DoorAnimator := preload("res://scripts/core/door_animator.gd")
const FOLDER := "res://docs/evidence/shared-doors-20261215/"
const SCENES := {"door": "res://scenes/props/door.tscn", "double": "res://scenes/props/double_door.tscn", "sliding": "res://scenes/props/sliding_door.tscn"}
var checks := 0
var failures := 0
var space: PhysicsDirectSpaceState3D

func _initialize(): run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", label)

## What a standing player (capsule) touches at `p` (parent coordinates, feet height).
func touching(parent: Node3D, p: Vector3) -> Array:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.transform = Transform3D(Basis.IDENTITY, parent.to_global(p) + Vector3(0, 0.98, 0))
	var names := []
	for hit in space.intersect_shape(query, 4):
		names.append(str((hit.collider as Node).get_path()).get_slice("/Apartment/", 1))
	return names

func vec(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])

## The door's `through` line in its parent's coordinates ("door_space": true = written in the
## door's own space: x along the wall, z through it).
func line_of(d: Dictionary, door: Node3D) -> Array:
	var out := []
	for point in d.through:
		out.append(door.transform * vec(point) if d.get("door_space", false) and door != null else vec(point))
	return out

func settle(game) -> void:
	for i in 240:
		DoorAnimator.animate(game, 1.0 / 30.0)
	await physics_frame
	await physics_frame

func run() -> void:
	var only := Array(OS.get_cmdline_user_args())
	var doors: Array = JSON.parse_string(FileAccess.get_file_as_string(FOLDER + "doors.json"))
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.player.set_physics_process(false)
	game.interaction.set_physics_process(false)
	for i in 3: await physics_frame
	space = game.get_world_3d().direct_space_state
	var town: Node3D = game.apartment
	# The player stands far away, so no sliding door reopens on it.
	game.player.global_position = Vector3(0, 400, 0)
	var listed := []
	for d in doors:
		if not only.is_empty() and not only.has(d.unit):
			continue
		var tag: String = "%s %s" % [d.unit, d.door]
		var parent := town.get_node_or_null(d.parent) as Node3D
		check(parent != null, tag + ": parent " + d.parent)
		if parent == null:
			continue
		for old in d.get("gone", []):
			check(not parent.has_node(old), tag + ": old node gone: " + old)
		for kept in d.get("kept", []):
			check(parent.has_node(kept), tag + ": kept: " + kept)
		var door := parent.get_node_or_null(d.door) as Node3D
		check(door != null and door.scene_file_path == SCENES[d.scene], tag + ": is " + SCENES[d.scene])
		if door == null:
			continue
		var interactive: bool = d.get("interactive", true)
		var leaves: Array[Node3D] = []
		for title in d.leaves:
			var leaf := door.get_node_or_null(title) as Node3D
			check(leaf != null and String(leaf.get_meta("word_key", "")) == "door", tag + ": leaf with the word door: " + title)
			if leaf == null:
				continue
			leaves.append(leaf)
			check(game.doors.has(leaf) == interactive, tag + (": registered door: " if interactive else ": not a working door: ") + title)
			if interactive and game.doors.has(leaf):
				var state: Dictionary = game.doors[leaf]
				check(str(state.get("type", "")) == d.type, tag + ": type " + d.type)
				check(DoorAnimator.sound_kind(state) == d.sound, tag + ": sound " + d.sound + " (is " + DoorAnimator.sound_kind(state) + ")")
				check(not bool(state.open), tag + ": starts shut")
				if d.has("seconds"):
					check(is_equal_approx(float(state.get("seconds", 0.0)), d.seconds), tag + ": swing seconds")
				check(leaf.get_node_or_null("Interactable") != null or leaf.find_children("*", "", false, false).any(func(c): return c.get_script() != null and String(c.get_script().resource_path).ends_with("interactable.gd")), tag + ": leaf is an interactable")
		var line: Array = line_of(d, door)
		var middle: Vector3 = line[line.size() / 2]
		var at_door := touching(parent, middle)
		check(at_door.any(func(n): return String(n).contains(String(d.door) + "/")), tag + ": closed door blocks its opening (touching %s)" % [at_door])
		listed.append([d, parent, leaves, tag, line])
		if interactive and not leaves.is_empty():
			DoorAnimator.toggle(game, leaves[0])
	await settle(game)
	for entry in listed:
		var d: Dictionary = entry[0]
		if not d.get("interactive", true) or entry[2].is_empty():
			continue
		var parent: Node3D = entry[1]
		var line: Array = entry[4]
		for leaf in entry[2]:
			check(game.doors.has(leaf) and bool(game.doors[leaf].open), entry[3] + ": opened: " + leaf.name)
		var blocked := []
		for i in line.size() - 1:
			var a: Vector3 = line[i]
			var b: Vector3 = line[i + 1]
			var steps := maxi(1, ceili(a.distance_to(b) / 0.1))
			for s in steps + 1:
				var hit := touching(parent, a.lerp(b, float(s) / steps))
				if not hit.is_empty():
					blocked.append("%s at %s" % [hit[0], a.lerp(b, float(s) / steps)])
					break
		check(blocked.is_empty(), entry[3] + ": walk through the open door %s" % [blocked])
		DoorAnimator.toggle(game, entry[2][0])
	await settle(game)
	for entry in listed:
		var d: Dictionary = entry[0]
		if not d.get("interactive", true) or entry[2].is_empty():
			continue
		var line: Array = entry[4]
		check(not touching(entry[1], line[line.size() / 2]).is_empty(), entry[3] + ": shut again, blocks again")
	# No door registered twice at one place (an old leaf left behind a new one).
	var seen := {}
	for node in game.doors:
		if not is_instance_valid(node) or str(game.doors[node].get("type", "")) == "curtain":
			continue
		var key := "%s" % [(node as Node3D).global_position.snapped(Vector3.ONE * 0.25)]
		check(not seen.has(key), "two doors at one place: %s and %s" % [town.get_path_to(node), seen.get(key, "")])
		seen[key] = town.get_path_to(node)
	print("SHARED DOORS: %d doors, %d checks, %d failed" % [listed.size(), checks, failures])
	quit(1 if failures > 0 else 0)
