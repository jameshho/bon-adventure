extends SceneTree
## The welcome tutorial's four parts (23 Dec 2026, user): the part list, stopping after a part and
## going on later, saves from the three-act tutorial, a finished tutorial that stays finished.
## The lines and timings of every part are the "tutorial" check's (tutorial-polish-20261118).
## One run per user argument, so they can run side by side (tools/run_checks.py):
##   home   parts 1 and 2 of a new profile: the list, Stop after part 1, going on from Settings, the
##          list over a part that plays, Stop after part 2
##   market an old save at the market (act 1 of three) opens part 3; Stop after it
##   park   the game opened again after stopping there: the list offers part 4; played to the end;
##          a replay stays finished
##   saves  the numbering only (no town)
## Writes profile saves: isolated HOME, refuses to run when saves exist:
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . --script res://docs/evidence/tutorial-parts-20261223/verify.gd -- home
## Prints "TUTORIAL PARTS: N checks, M failures".
const ProfileManager := preload("res://scripts/core/profile_manager.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const SaveStore := preload("res://scripts/core/save_store.gd")
const Tutorial := preload("res://scripts/learning/tutorial.gd")
const Missions := preload("res://scripts/learning/missions.gd")
const Interactable := preload("res://scripts/core/interactable.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")

var checks := 0
var failures := 0
var app: Node
var main: Node
var tutorial: Node
var list: Control
var lexicon
var manager

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)

func frames(n: int) -> void:
	for i in n:
		await process_frame

func wait_until(test: Callable, seconds := 20.0) -> bool:
	var ends := Time.get_ticks_msec() + int(seconds * 1000.0)
	while not test.call() and Time.get_ticks_msec() < ends:
		await process_frame
	return test.call()

func watchdog() -> void:
	await create_timer(110.0).timeout
	check(false, "the run hung (%s)" % ("loading" if not is_instance_valid(tutorial) else "part %d, step %s" % [tutorial.act + 1, str(tutorial.step)]))
	finish()

func finish() -> void:
	SaveStore.remove_tree("user://profiles")
	printerr("TUTORIAL PARTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func phrase(id: String, values := {}) -> String:
	return lexicon.phrase(id, lexicon.native, values)

func shown() -> String:
	return str(main.shop_panel.current_line().get("foreign", "")) if main.shop_panel.is_dialogue_visible() else ""

func saved() -> Dictionary:
	return manager.active_profile().get("tutorial", {})

func run() -> void:
	if FileAccess.file_exists("user://profiles/index.json") or FileAccess.file_exists(GameSettings.PATH):
		print("TUTORIAL PARTS: refusing to run, saves exist (use an isolated HOME)")
		quit(1)
		return
	watchdog()
	lexicon = Lexicon.shared()
	manager = ProfileManager.shared()
	var args := OS.get_cmdline_user_args()
	match args[0] if not args.is_empty() else "":
		"home":
			await run_home()
		"market":
			await run_market()
		"park":
			await run_park()
		"saves":
			run_saves()
		_:
			check(false, "a run was named: home, market, park or saves")
	finish()

# --- The numbering -----------------------------------------------------------------------------

func run_saves() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Tutorial.DATA))
	check(data.acts.size() == 4, "the tutorial has four parts (%d)" % data.acts.size())
	for act in data.acts:
		for key in ["name", "goal"]:
			check(lexicon.phrases.has(str(act.get(key, ""))), "%s has a %s" % [act.id, key])
		var first: Array = act.steps.filter(func(spec: Dictionary) -> bool: return spec.do != "door")
		check(str(first[0].do) == "place" and first[0].has("player") and first[0].cast.size() == 3, "%s begins by putting everyone in place" % act.id)
	# Three-act saves (no "parts"): house, market, park.
	for row in [[0.0, 0], [1.0, 2], [2.0, 3], [7.0, 3], [-1.0, 0]]:
		check(Tutorial.saved_part({"act": row[0], "done": false}, 4) == row[1], "an old save at act %d goes on from part %d" % [int(row[0]), row[1] + 1])
	for n in 4:
		check(Tutorial.saved_part({"act": float(n), "parts": 4.0, "done": false}, 4) == n, "a new save at part %d stays there" % (n + 1))
	check(Tutorial.saved_part({}, 4) == 0, "no save starts at part 1")
	check(ProfileManager.plays_tutorial({}) and ProfileManager.plays_tutorial({"tutorial": {"act": 1, "done": false}}), "a new or unfinished profile plays the tutorial")
	check(not ProfileManager.plays_tutorial({"tutorial": {"act": 0, "done": true}}), "an old finished save stays finished")
	check(not ProfileManager.plays_tutorial({"tutorial": {"act": 2, "parts": 4, "done": false, "stopped": true}}), "a stopped one waits to be asked")

# --- Playing -----------------------------------------------------------------------------------

func open_town(id: String) -> void:
	tutorial = null
	preload("res://scripts/core/app.gd")._skip_splash = true
	app = load("res://scenes/app.tscn").instantiate()
	root.add_child(app)
	current_scene = app
	await frames(3)
	app.start_town(id)
	while app.main == null or app.loading != null or app.main.process_mode == Node.PROCESS_MODE_DISABLED:
		await process_frame
	main = app.main
	list = main.parts_panel
	await frames(3)
	tutorial = main.get_node_or_null("Tutorial")

## Moves every line on and presses every reply, for as long as the tutorial runs.
func auto_play() -> void:
	while is_instance_valid(tutorial) and tutorial.running:
		await process_frame
		if tutorial._holding():
			continue
		if tutorial._need_peek and tutorial.strip.is_showing():
			GameSettings.shared().set_peek(true)
			GameSettings.shared().set_peek(false)
		if tutorial._awaiting_reply:
			if main.shop_panel.has_choices():
				main.shop_panel.choice_pressed.emit(Tutorial.REPLY)
		elif tutorial._speaking or tutorial._pausing:
			await frames(2)
			tutorial._advance = true

func teleport(space: String, at: Vector3) -> void:
	tutorial.zone.place_player(tutorial._space(space), at, Vector3(0, 0, 1))
	await frames(3)

func on_step(kind: String, what := "", seconds := 30.0) -> bool:
	return await wait_until(func() -> bool: return str(tutorial.step.get("do", "")) == kind and (what == "" or str(tutorial.step.get("for", "")) == what), seconds)

func states() -> Array:
	return list.rows.map(func(row: Control) -> String: return str(row.get_meta("state")))

func check_list(mode: String, want: Array, title: String, answers: Array) -> void:
	check(await wait_until(func() -> bool: return list.visible and list.mode == mode, 30.0), "the part list opens (%s)" % mode)
	if not list.visible:
		return
	await frames(2)
	check(states() == want, "%s: ticks and place are right (%s)" % [mode, states()])
	check(list.rows.all(func(row: Control) -> bool: return (row.find_child("Tick", true, false) != null) == (row.get_meta("state") == "done")), "%s: a tick only on finished parts" % mode)
	check(list.heading() == title, "%s: the title says '%s' (%s)" % [mode, title, list.heading()])
	check(list.buttons.keys() == answers, "%s: the buttons are %s (%s)" % [mode, answers, list.buttons.keys()])
	check(not main.player.controls_enabled, "%s: the player is held" % mode)
	check(tutorial == null or not tutorial.running or not tutorial._skip_button.visible, "%s: the Skip button hides" % mode)

func press(id: String) -> void:
	if list.visible:
		list.buttons[id].pressed.emit()
	await frames(2)

func check_stopped(part: int, was_done := false) -> void:
	check(await wait_until(func() -> bool: return not tutorial.running and not tutorial.skipping and not tutorial.zone.fading and main.pending_units.is_empty(), 60.0), "stopped after part %d: the whole town is in" % part)
	check(int(saved().get("act", -1)) == part and bool(saved().get("stopped", false)) and bool(saved().get("done", true)) == was_done, "stopped after part %d is saved (%s)" % [part, saved()])
	check(main.player.controls_enabled and main.player.move_allowed and main.interaction.interact_allowed and main.hud.tutorial_hidden.is_empty() and not list.visible, "stopped after part %d: free to play" % part)

func settings_text() -> String:
	main.open_settings()
	var text: String = main.settings_panel._replay_button.text if main.settings_panel._replay_button.visible else ""
	main.close_menus()
	return text

func play_part_one() -> void:
	await on_step("wait", "stand")
	await wait_until(func() -> bool:
		if main.player.seated:
			main.seating.stand()
		return not main.player.seated)
	await on_step("wait", "view")
	for i in 3:
		main.player.look_by(Vector2(0.8 / float(main.player.mouse_sensitivity), 0))
		await frames(2)
	await on_step("wait", "move")
	var spot: Vector3 = main.player.global_position
	for i in 4:
		await teleport("world", spot + Vector3(2.0, 0, 0))
		await teleport("world", spot)
	await on_step("wait", "near")
	await teleport("home", Vector3(-1.4, 0.0, 6.2))

func run_home() -> void:
	var id: String = manager.create("Ana", "Ana", "sunny")
	await open_town(id)
	check(tutorial != null and tutorial.running and tutorial.act == 0, "a new profile starts at part 1")
	if tutorial == null:
		return
	check(Missions.shared().slots.map(func(s): return s.game) == ["shop_supermarket", "family_dr_li", "mystery_luna"], "a new profile's missions are the three beginner ones")
	auto_play()
	await play_part_one()
	await check_list("break", ["done", "current", "later", "later"], phrase("tutorial.parts_done", {"n": 1}), ["stop", "go"])
	check(int(saved().act) == 1 and int(saved().parts) == 4 and not saved().has("stopped"), "part 1 counts as soon as it ends (%s)" % saved())
	check(not main.pending_units.is_empty(), "no building came in during part 1")
	await press("stop")
	await check_stopped(1)
	check(settings_text() == phrase("tutorial.go_on"), "Settings says 'Go on with the welcome tour'")
	# Settings' button: the list first; Esc leaves it waiting.
	main.settings_panel._replay_button.pressed.emit()
	await check_list("offer", ["done", "current", "later", "later"], phrase("tutorial.parts_offer"), ["later", "go"])
	main.popups.close_top()
	await frames(3)
	check(not list.visible and not tutorial.running and bool(saved().get("stopped", false)), "Esc: not now, it still waits")
	# Going on from a bed or a chair: up first.
	var bed: Node3D = tutorial._bed(tutorial._space("home"), Vector3(-6.75, 0.0, -10.25))
	await teleport("home", Vector3(-4.4, 0.0, -9.6))
	main.seating.sit_on(bed)
	await wait_until(func() -> bool: return main.player.seated and not main.player.sit_transition, 5.0)
	check(main.player.seated, "resting on the bed before going on")
	app.offer_tour()
	await press("go")
	check(await wait_until(func() -> bool: return tutorial.running, 10.0) and tutorial.act == 1, "Keep going plays part 2")
	auto_play()
	check(await on_step("find"), "part 2 goes on to the hunt")
	check(not main.player.seated and tutorial._flat(main.player.global_position, tutorial._space("home").to_global(Vector3(-1.4, 0.0, 6.2))) < 0.5, "the player is up and in the living room")
	var site: Node3D = tutorial._space("home")
	var open_doors: Array = []
	for door in main.doors:
		if is_instance_valid(door) and site.is_ancestor_of(door) and main.doors[door].get("open", false) and str(main.doors[door].get("type", "")) != "curtain":
			open_doors.append(str(door.name))
	open_doors.sort()
	check(open_doors == ["Family bathroom door", "Guest bath door"], "part 2 alone opens the two doors it needs (%s)" % str(open_doors))
	check(not tutorial._curtain_opened() and Interactable.on(tutorial._curtain_node()).check() == true, "the curtain hides the friend and can be opened")
	check(main.hud.tutorial_hidden.get("peek", false), "the EN button still waits for the first friend")
	# The list over a part that plays.
	await wait_until(func() -> bool: return not tutorial.zone.fading and not tutorial._speaking)
	var step: Dictionary = tutorial.step
	tutorial._progress_pill.pressed.emit()
	await check_list("now", ["done", "current", "later", "later"], phrase("tutorial.progress", {"n": 2, "total": 4}), ["go"])
	check(main.shop_panel.dialogue_card.modulate.a == 0.0, "a line being said does not show behind the list")
	await teleport("home", Vector3(-7.9, 0, 9.6))
	Interactable.on(tutorial._curtain_node()).activate()
	await frames(20)
	check(tutorial.step == step and tutorial.found.is_empty() and not tutorial._speaking, "the steps wait behind the open list")
	await press("go")
	check(not list.visible and main.player.controls_enabled and not tutorial.asking_parts, "Keep going closes it")
	check(main.shop_panel.dialogue_card.modulate.a == 1.0, "the line shows again")
	if not tutorial._curtain_opened():
		Interactable.on(tutorial._curtain_node()).activate()
	check(await wait_until(func() -> bool: return tutorial.found.has("friend_1"), 20.0), "the bathtub friend is found")
	await teleport("world", tutorial.actors.friend_2.global_position + Vector3(1.5, 0, 0))
	check(await wait_until(func() -> bool: return tutorial.found.has("friend_2"), 20.0), "the bedroom friend is found")
	await on_step("wait", "near")
	await teleport("home", Vector3(1.0, 0.0, 19.0))
	check(await wait_until(func() -> bool: return is_instance_valid(tutorial._cutscene), 15.0), "the town reveal plays at the end of part 2")
	await wait_until(func() -> bool: return not is_instance_valid(tutorial._cutscene) or tutorial._cutscene.skippable, 60.0)
	if is_instance_valid(tutorial._cutscene):
		tutorial._cutscene.skip_requested.emit()
	await check_list("break", ["done", "done", "current", "later"], phrase("tutorial.parts_done", {"n": 2}), ["stop", "go"])
	await press("stop")
	await check_stopped(2)

func run_market() -> void:
	var id: String = manager.create("Ana", "Ana", "sunny")
	manager.update(id, {"tutorial": {"act": 1, "done": false}})
	await open_town(id)
	check(tutorial != null and tutorial.running and tutorial.act == 2, "a three-act save at the market opens part 3")
	if tutorial == null:
		return
	check(await wait_until(func() -> bool: return shown() == phrase("tutorial.picnic"), 20.0), "it starts with the picnic idea at the supermarket")
	check(main.hud.tutorial_hidden.get("peek", true) == false, "the EN button is known by then")
	auto_play()
	await wait_until(func() -> bool: return is_instance_valid(tutorial.shop) and tutorial.shop.phase == "pick", 30.0)
	var trip: Node = tutorial.shop
	var market: Node3D = main.apartment.get_node("RelocatedSites/Supermarket/MarketInterior")
	await wait_until(func() -> bool: return not tutorial._speaking)
	for item in ["Featured apples", "Featured bananas", "Featured bananas"]:
		trip._on_pick(market.get_node(item))
	await wait_until(func() -> bool: return trip.phase == "till", 20.0)
	await teleport("world", trip._till())
	await wait_until(func() -> bool: return main.shop_panel.has_choices(), 20.0)
	main.shop_panel.choice_pressed.emit(trip.PAY)
	await frames(3)
	main.money_panel.counts = {"bill_1": 1, "coin_25": 1}
	main.money_panel.submitted.emit(125)
	await wait_until(func() -> bool: return not trip.door.blocks() and not tutorial._speaking, 20.0)
	await teleport("world", Vector3(-168.5, 0.0, 170.0))
	await check_list("break", ["done", "done", "done", "current"], phrase("tutorial.parts_done", {"n": 3}), ["stop", "go"])
	await press("stop")
	await check_stopped(3)

## The game opened again with the save check_stopped(3) sees: the town first, then the list.
func run_park() -> void:
	var id: String = manager.create("Ana", "Ana", "sunny")
	manager.update(id, {"tutorial": {"act": 3, "parts": 4, "done": false, "stopped": true}})
	await open_town(id)
	check(tutorial == null and main.pending_units.is_empty(), "opened again, no tutorial starts by itself")
	await check_list("offer", ["done", "done", "done", "current"], phrase("tutorial.parts_offer"), ["later", "go"])
	await press("go")
	await wait_until(func() -> bool: return main.has_node("Tutorial"), 10.0)
	tutorial = main.get_node("Tutorial")
	check(await wait_until(func() -> bool: return tutorial.running and tutorial.act == 3, 10.0), "Keep going plays part 4")
	auto_play()
	await on_step("wait", "study")
	var statue: Node3D = main.apartment.get_node("WashingtonStatue")
	main.interaction.selected = statue
	main.interaction.selected_point = statue.global_position + Vector3.UP * 1.5
	main.interaction._card_age = 0.0
	main.interaction.show_word(statue)
	await on_step("wait", "journal")
	await frames(3)
	main.toggle_study_journal()
	await frames(4)
	main.toggle_study_journal()
	await check_list("end", ["done", "done", "done", "done"], phrase("tutorial.parts_all", {"total": 4}), ["done"])
	check(bool(saved().get("done", false)), "all four parts done is saved as finished")
	await press("done")
	check(await wait_until(func() -> bool: return not tutorial.running and main.player.controls_enabled, 10.0), "Explore: the town is free")
	check(settings_text() == phrase("tutorial.replay"), "Settings offers the replay again")
	# A replay never makes a finished tutorial unfinished.
	app.replay_tutorial()
	check(await wait_until(func() -> bool: return tutorial.running and tutorial.act == 0 and int(saved().get("act", -1)) == 0, 10.0), "the replay starts at part 1")
	check(bool(saved().get("done", false)) and not ProfileManager.plays_tutorial(manager.active_profile()), "it stays finished meanwhile")
	tutorial.act = 1
	tutorial.stop_here()
	await check_stopped(1, true)
	check(settings_text() == phrase("tutorial.go_on"), "a replay that was stopped can go on too")
