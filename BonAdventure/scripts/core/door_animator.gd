extends RefCounted
## Cabinet doors, room doors and drawers (main.doors: node -> door_state). Moved out of main.gd
## (7 Nov 2026); each is an interactable whose use flips state["open"] (make_interactables).

const Interactable := preload("res://scripts/core/interactable.gd")
const InteractIcons := preload("res://scripts/ui/interact_badge.gd")

## How far below its middle a curtain's "E" badge sits (the curtain's own units).
const CURTAIN_BADGE_DROP := 0.9
## Horizontal metres within which a click or tap on a door leaf opens or closes it (16 Dec 2026,
## user: clickable from farther). E and the badge keep prompt_distance 2.4 m. Under PLAYER_NEAR
## + a leaf's width, so the closing-on-the-player test (P3-07) still covers every far click.
const DOOR_CLICK_DISTANCE := 6.0

## Every registered door is an interactable (12 Nov 2026; interaction_controller.gd): E, a click
## or a tap opens or closes it. The "E" badge sits on the middle of the leaf.
static func make_interactables(main) -> void:
	for node in main.doors:
		if is_instance_valid(node):
			make_interactable(main, node)

static func make_interactable(main, node: Node3D) -> void:
	var badge: Vector3 = InteractIcons.local_center(node)
	# A shower curtain hangs from a high rail: its middle is above the height E reaches
	# (interaction_controller.gd MAX_RISE), so its badge sits at hand height (13 Nov 2026).
	if main.doors.has(node) and str(main.doors[node].get("type", "")) == "curtain":
		badge.y -= CURTAIN_BADGE_DROP
	Interactable.attach(node, {
		"kind": Interactable.Kind.OPEN,
		"prompt_distance": 2.4,
		# A click or tap on the leaf works from across a room (16 Dec 2026, user); E stays 2.4 m.
		"click_distance": DOOR_CLICK_DISTANCE,
		"priority": -0.5,
		"badge_offset": badge,
		"on_use": func() -> void: toggle(main, node),
	})

## Opens a closed door and closes an open one.
static func toggle(main, node: Node3D) -> void:
	if not main.doors.has(node):
		return
	var state: Dictionary = main.doors[node]
	state["open"] = not bool(state["open"])
	main.doors[node] = state
	if state["open"]:
		preload("res://scripts/learning/achievements.gd").shared().note("open_door")
	# A heavy door sounds its close when it shuts (_heavy_swing), the others at once. A double
	# door sounds once, from the leaf that was used.
	if state["open"] or float(state.get("seconds", 0.0)) <= 0.0:
		play_sound(node, state, bool(state["open"]))
	# A double door's leaves move together (scripts/world/double_door.gd).
	for partner in node.get_meta("door_partners", []):
		if is_instance_valid(partner) and main.doors.has(partner):
			main.doors[partner]["open"] = state["open"]

## Door sounds (user, 25 Nov 2026: "each door should have different sound"): a door's kind is its
## state "sound" (door.gd `sound`, or a building step: "locker", "cell", "cabinet", "safe",
## "vault", "glass"), else hinge doors are "room" and sliding doors ("safe_slide") "sliding".
## Drawers and curtains have none (silent); "none" silences any door. The cues are
## data/sounds.json door.<kind>.open / door.<kind>.close, played at the leaf (sound.gd).
static func sound_kind(state: Dictionary) -> String:
	if state.has("sound"):
		var kind := str(state["sound"])
		return "" if kind == "none" else kind
	match str(state.get("type", "")):
		"hinge":
			return "room"
		"slide":
			return "sliding" if bool(state.get("safe_slide", false)) else ""
	return ""

## The cue a door plays when it opens (true) or closes, or "" for a silent door.
static func sound_cue(state: Dictionary, opening: bool) -> String:
	var kind := sound_kind(state)
	return "" if kind == "" else "door.%s.%s" % [kind, "open" if opening else "close"]

## For building steps: gives the door_state on `node` (a door scene root: its `sound`) a sound
## kind. Returns false when there is no such door.
static func set_sound_kind(game, node: Node, kind: String) -> bool:
	if node == null:
		return false
	if node.get_script() != null and "sound" in node and node.has_method("leaves"):
		node.sound = kind
		return true
	if not node.has_meta("door_state"):
		return false
	var state: Dictionary = node.get_meta("door_state").duplicate(true)
	state["sound"] = kind
	node.set_meta("door_state", state)
	if game != null and game.get("doors") is Dictionary and game.doors.has(node):
		game.doors[node]["sound"] = kind
	return true

static func play_sound(node: Node3D, state: Dictionary, opening: bool) -> void:
	var cue := sound_cue(state, opening)
	var sound = preload("res://scripts/core/sound.gd").shared()
	if cue != "" and sound != null and sound.cues.has(cue):
		sound.play_at(cue, node)

## Collects every saved door_state below `node` into main.doors, closed.
static func restore_editor_door_states(main, node: Node) -> void:
	if node.has_meta("door_state"):
		var state: Dictionary = node.get_meta("door_state").duplicate(true)
		state["open"] = false
		if state.get("type") == "slide":
			# Keep a drawer's new editor position as its closed position.
			state["origin"] = node.position
		main.doors[node] = state
	for child in node.get_children():
		restore_editor_door_states(main, child)

## Animates every door toward its state without teleporting geometry. A closing "safe_slide"
## door, and since 25 Nov 2026 a closing hinged door (P3-07), that would hit the player opens again.
static func animate(main, delta: float) -> void:
	var doors: Dictionary = main.doors
	for obj in doors.keys():
		if not is_instance_valid(obj):
			continue
		var state: Dictionary = doors[obj]
		var alpha: float = minf(1.0, 8.0 * delta)
		if str(state["type"]) == "hinge":
			# A safe (21 Nov 2026, bank.gd vault_safe): "spin" names a child wheel that turns
			# "spin_angle" about its own Z when opening; the door waits until it has nearly done.
			if str(state.get("spin", "")) != "" and _spin(obj, state, delta):
				continue
			if float(state.get("seconds", 0.0)) > 0.0:
				_heavy_swing(main, obj, state, delta)
				continue
			var target: float = float(state.get("angle", -1.75)) if bool(state["open"]) else 0.0
			if absf(angle_difference(obj.rotation.y, target)) < 0.001:
				if obj.rotation.y != target: obj.rotation.y = target
				continue
			var next_angle: float = lerp_angle(obj.rotation.y, target, alpha)
			if not bool(state["open"]) and _blocked_closing(main, obj, state, next_angle):
				continue
			obj.rotation.y = next_angle
		elif str(state["type"]) == "curtain":
			# Shower curtains (13 Nov 2026, home_furnishing.gd): the node's origin is the end fixed
			# to the wall and the cloth runs along local +X; closed (open = false) it is bunched
			# at the wall (scale.x = "rest"), opened it is drawn along the rail ("drawn").
			var width: float = float(state.get("drawn", 1.0)) if bool(state["open"]) else float(state.get("rest", .2))
			if absf(obj.scale.x - width) < .0005:
				if obj.scale.x != width: obj.scale.x = width
				continue
			obj.scale.x = lerpf(obj.scale.x, width, alpha)
		else:
			var offset: Vector3 = state["shift"] if bool(state["open"]) else Vector3.ZERO
			var dest: Vector3 = state["origin"] + offset
			if obj.position.distance_squared_to(dest) < 0.000001:
				if obj.position != dest: obj.position = dest
				continue
			var next_position:Vector3 = obj.position.lerp(dest, alpha)
			if state.get("safe_slide",false) and not bool(state["open"]):
				var query:=PhysicsShapeQueryParameters3D.new()
				var door_shape:CollisionShape3D=obj.find_children("*","CollisionShape3D",true,false)[0]
				var shape:=BoxShape3D.new()
				shape.size=door_shape.shape.size*obj.global_basis.get_scale().abs()
				query.shape=shape
				query.transform=Transform3D(obj.global_basis.orthonormalized(),obj.get_parent().to_global(next_position))
				for hit in main.get_world_3d().direct_space_state.intersect_shape(query):
					if hit.collider==main.player:
						state["open"]=true
						main.hud.flash_quest_message(preload("res://scripts/language/ui_text.gd").t("toast.doorway_occupied"))
						break
				if state["open"]: continue
			obj.position = next_position

## A heavy hinged door (state "seconds" > 0; door.gd swing_seconds, the bank vault, 23 Nov 2026):
## a timed swing over "seconds" that starts slowly, then settles softly (smootherstep, eased in
## a little more), so the door seems to weigh a lot. Reversing mid-swing goes back from where it
## is. Progress 0 (shut) to 1 (open) is kept in state "swing".
static func _heavy_swing(main, obj: Node3D, state: Dictionary, delta: float) -> void:
	var goal := 1.0 if bool(state["open"]) else 0.0
	var t: float = float(state.get("swing", 0.0))
	if t == goal:
		return
	t = move_toward(t, goal, delta / float(state["seconds"]))
	if goal == 0.0 and _blocked_closing(main, obj, state, float(state.get("angle", -1.75)) * heavy_curve(t)):
		return
	state["swing"] = t
	obj.rotation.y = float(state.get("angle", -1.75)) * heavy_curve(t)
	if t == 0.0:
		# Shut: the heavy door's close sound (toggle() leaves it until now).
		play_sound(obj, state, false)

## The heavy swing's shape: 0 -> 0, 1 -> 1, flat at both ends; a slow, creaking first third.
static func heavy_curve(t: float) -> float:
	var s := t * t * t * (t * (t * 6.0 - 15.0) + 10.0)
	return s * s * (3.0 - 2.0 * s) if t < 0.5 else s

## Turns a hinged door's "spin" wheel toward its state; true while an opening door must wait.
static func _spin(obj: Node3D, state: Dictionary, delta: float) -> bool:
	var wheel := obj.get_node_or_null(NodePath(str(state.spin))) as Node3D
	if wheel == null:
		return false
	var opening := bool(state["open"])
	var turn: float = float(state.get("spin_angle", TAU)) if opening else 0.0
	if absf(wheel.rotation.z - turn) > 0.001:
		wheel.rotation.z = lerpf(wheel.rotation.z, turn, minf(1.0, 7.0 * delta))
	return opening and absf(wheel.rotation.z - turn) > 0.6

## Player check for closing hinged doors (P3-07, 25 Nov 2026): within PLAYER_NEAR metres, the
## leaf's collision shapes are tested at the next angle (no node is moved for the test); if one
## overlaps the player the door opens again with the "doorway occupied" toast, like safe_slide.
const PLAYER_NEAR := 4.0

static func _blocked_closing(main, obj: Node3D, state: Dictionary, angle: float) -> bool:
	if not _leaf_hits_player(main, obj, angle):
		return false
	state["open"] = true
	for partner in obj.get_meta("door_partners", []):
		if is_instance_valid(partner) and main.doors.has(partner):
			main.doors[partner]["open"] = true
	if main.get("hud") != null:
		main.hud.flash_quest_message(preload("res://scripts/language/ui_text.gd").t("toast.doorway_occupied"))
	return true

## Whether hinged leaf `obj`, turned to `angle` about its Y, overlaps the player: the player's
## capsule (three spheres along its axis) against each box collision shape of the leaf at that
## angle, in plain geometry (no physics query, so walls and layers cannot hide the player).
static func _leaf_hits_player(main, obj: Node3D, angle: float) -> bool:
	var player = main.get("player")
	if not is_instance_valid(player) or not obj.is_inside_tree() or obj.get_parent() is not Node3D:
		return false
	if obj.global_position.distance_squared_to(player.global_position) > PLAYER_NEAR * PLAYER_NEAR:
		return false
	var radius := 0.3
	var reach := 0.4
	var centre: Vector3 = player.global_position + Vector3.UP * 0.7
	var axis := Vector3.UP
	for child in player.get_children():
		if child is CollisionShape3D and not child.disabled and child.shape != null:
			var body_scale: float = child.global_basis.get_scale().x
			if child.shape is CapsuleShape3D:
				radius = child.shape.radius * body_scale
				reach = maxf(0.0, child.shape.height * 0.5 * body_scale - radius)
			elif child.shape is SphereShape3D:
				radius = child.shape.radius * body_scale
				reach = 0.0
			centre = child.global_position
			axis = child.global_basis.y.normalized()
			break
	var turned := Transform3D(Basis.from_euler(Vector3(obj.rotation.x, angle, obj.rotation.z), obj.rotation_order) * Basis.from_scale(obj.scale), obj.position)
	var pose: Transform3D = (obj.get_parent() as Node3D).global_transform * turned
	var back: Transform3D = obj.global_transform.affine_inverse()
	for found in obj.find_children("*", "CollisionShape3D", true, false):
		var piece := found as CollisionShape3D
		if piece.disabled or piece.shape is not BoxShape3D:
			continue
		var at: Transform3D = pose * (back * piece.global_transform)
		var half: Vector3 = (piece.shape as BoxShape3D).size * at.basis.get_scale().abs() * 0.5
		var to_box := Transform3D(at.basis.orthonormalized(), at.origin).affine_inverse()
		for step in [-1.0, 0.0, 1.0]:
			var point: Vector3 = to_box * (centre + axis * reach * step)
			if point.distance_to(point.clamp(-half, half)) < radius:
				return true
	return false
