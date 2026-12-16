extends SceneTree
## Click distance (16 Dec 2026, user: "make stuff clickable at a further distance").
## Loads the real town, builds a small test room high above it (so nothing else is in the
## ray) and checks, with the real interaction controller and HUD:
## - a plain word ~11.5 m away in clear view is clicked open (was out of reach at 8 m);
## - a word behind a wall is not picked (the aim ray stops at the wall);
## - a word beyond INTERACT_DISTANCE (and inside EXTERIOR_DISTANCE) still says "Walk closer";
## - an interactable with click_distance (room doors) is clicked from 5 m, but E / the focus
##   pass still only picks it within prompt_distance; past click_distance it is too far;
## - every town interactable with a click_distance is a room door (kind OPEN), seats, vehicles,
##   NPCs and game pieces keep prompt_distance + CLICK_SLACK.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none \
##   godot --headless --path . --script res://docs/evidence/click-distance-20261216/verify.gd
const Controller := preload("res://scripts/player/interaction_controller.gd")
const Interactable := preload("res://scripts/core/interactable.gd")
const DoorAnimator := preload("res://scripts/core/door_animator.gd")
const UiText := preload("res://scripts/language/ui_text.gd")
const BASE := Vector3(0, 400, 0)
var checks := 0
var failures := 0

func _initialize() -> void: run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		failures += 1

func box(parent: Node3D, at: Vector3, size: Vector3, word := "") -> Node3D:
	var root := Node3D.new()
	root.position = at
	if word != "":
		root.name = word.capitalize()
		root.set_meta("word_key", word)
	parent.add_child(root)
	var body := StaticBody3D.new()
	root.add_child(body)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	return root

func aim(ic, cam: Camera3D, at: Vector3) -> void:
	cam.current = true
	cam.look_at(at, Vector3.UP)
	ic.pointer_position = cam.unproject_position(at)

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 6: await process_frame
	var player = game.player
	var ic = game.interaction
	var hud = game.hud
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	var room := Node3D.new()
	room.name = "ClickDistanceFixture"
	game.add_child(room)
	room.global_position = BASE
	box(room, Vector3(0, -0.5, 0), Vector3(80, 1, 80))  # floor
	# Player at the room's origin looking -Z; words at eye height.
	var near_word := box(room, Vector3(0, 1.2, -11.5), Vector3(0.6, 0.6, 0.6), "apple")
	var walled_word := box(room, Vector3(6, 1.2, -9.0), Vector3(0.6, 0.6, 0.6), "banana")
	box(room, Vector3(5, 1.5, -6.0), Vector3(6, 3, 0.2))  # a wall in front of the banana
	var far_word := box(room, Vector3(-6, 1.2, -16.0), Vector3(0.6, 0.6, 0.6), "orange")
	# A door-like interactable 5 m to the side.
	var door := box(room, Vector3(5, 1.2, 0), Vector3(0.2, 2.0, 1.0))
	door.name = "FixtureDoor"
	var uses := [0]
	var item = Interactable.attach(door, {"kind": Interactable.Kind.OPEN, "prompt_distance": 2.4,
		"click_distance": DoorAnimator.DOOR_CLICK_DISTANCE, "needs_facing": false,
		"badge_offset": Vector3.ZERO, "on_use": func() -> void: uses[0] += 1})
	var cam := Camera3D.new()
	room.add_child(cam)
	cam.position = Vector3(0, 1.6, 0.5)
	player.global_position = BASE
	for i in 4: await physics_frame
	ic.clear_card()
	check(Controller.INTERACT_DISTANCE >= 12.0 and Controller.INTERACT_DISTANCE < Controller.EXTERIOR_DISTANCE,
		"word reach %.1f m (was 8), exterior words %.0f m" % [Controller.INTERACT_DISTANCE, Controller.EXTERIOR_DISTANCE])

	aim(ic, cam, near_word.global_position)
	var hit: Dictionary = ic.aimed_hit()
	var d: float = player.global_position.distance_to(hit.position) if hit else -1.0
	check(ic.aimed_object() == near_word, "a word %.1f m away in clear view is picked" % d)
	ic.click()
	check(hud.is_card_visible() and ic.selected == near_word, "clicking it opens its word card")
	ic.clear_card()

	aim(ic, cam, walled_word.global_position)
	check(ic.aimed_object() == null, "a word behind a wall is not picked (ray stops at the wall)")
	hud.quest_toast.text = ""
	ic.click()
	check(not hud.is_card_visible() and hud.quest_toast.text == "", "clicking the wall opens no card and no Walk closer toast")

	aim(ic, cam, far_word.global_position)
	hit = ic.aimed_hit()
	d = player.global_position.distance_to(hit.position) if hit else -1.0
	check(ic.aimed_object() == null and d > Controller.INTERACT_DISTANCE, "a word %.1f m away (past the reach) is not picked" % d)
	hud.quest_toast.text = ""
	ic.click()
	check(not hud.is_card_visible() and hud.quest_toast.text == UiText.t("toast.walk_closer"), "clicking it says Walk closer")

	# Door: 5 m away.
	aim(ic, cam, door.global_position)
	check(ic.aimed_interactable() == item, "the door is under the pointer")
	ic.refresh_focus()
	check(ic.focus != item, "E / the focus badge does not pick the door 5 m away (prompt 2.4 m)")
	check(ic._clickable(item) and not ic._too_far(item), "the door is clickable from 5 m (click_distance %.1f)" % DoorAnimator.DOOR_CLICK_DISTANCE)
	ic.click()
	check(uses[0] == 1, "clicking the door 5 m away uses it")
	player.global_position = BASE + Vector3(-3, 0, 0)  # 8 m from the door
	for i in 2: await physics_frame
	aim(ic, cam, door.global_position)
	hud.quest_toast.text = ""
	ic.click()
	check(uses[0] == 1 and ic._too_far(item) and hud.quest_toast.text == UiText.t("toast.walk_closer"), "8 m from the door: too far, Walk closer")
	player.global_position = BASE + Vector3(3.5, 0, 0)  # 1.5 m: E works
	for i in 2: await physics_frame
	ic.refresh_focus()
	check(ic.focus == item, "within prompt_distance the focus badge picks the door")

	# Town audit: which interactables opt into a longer click reach.
	var long_reach := 0
	var odd: Array[String] = []
	var room_doors := 0
	for n in get_nodes_in_group(Interactable.GROUP):
		if n == item:
			continue
		var cd: float = float(n.get("click_distance"))
		if cd > 0.0:
			long_reach += 1
			if n.kind != Interactable.Kind.OPEN or not game.doors.has(n.get_parent()):
				odd.append(str(n.get_parent().name))
		if game.doors.has(n.get_parent()):
			room_doors += 1
	check(long_reach > 0 and odd.is_empty(), "%d interactables have a longer click reach, all room doors (others: %s)" % [long_reach, odd])
	print("CLICK DISTANCE: %d checks, %d failures (room doors %d)" % [checks, failures, room_doors])
	quit(1 if failures > 0 else 0)
