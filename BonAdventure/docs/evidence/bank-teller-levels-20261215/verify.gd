extends SceneTree
## Next, Please! levels and stars (15 Dec 2026, a proposal to confirm; ladder on the learning card
## docs/game/minigames.md#next-please, notes NOTES.md in this folder).
## - An old save (game_progress.json without this game) loads: the game starts at level 1 and
##   the other games keep their levels.
## - Each level's session plan and amounts: L1 whole hundreds up to $300, nobody short, no change
##   customer, no impostor; L2 adds hundreds and fifty up to $500 and one short account; L3 adds
##   the change customer and the mixed amounts; L4 adds the impostor (the game before levels).
## - Stars from the customers that went wrong, on the shared game_progress.gd.
## - In the town: a level 1 session served right gives 3 stars and unlocks level 2; a level 2
##   session with one wrong count gives 2 stars and unlocks nothing.
## HOME=<scratch>/home VT_FOCUS=bank VT_SPAWN=none \
##   godot --path . --resolution 1280x800 --script res://docs/evidence/bank-teller-levels-20261215/verify.gd
## (headless: checks only, runner id `bank_teller_levels`). With graphics it also writes
## level1-customer.png, results-card.png and level4-customer.png here. Main saves only in the
## isolated HOME.
const OUT := "res://docs/evidence/bank-teller-levels-20261215"
const Session := preload("res://scripts/learning/teller_session.gd")
const Board := preload("res://scripts/learning/activity_board.gd")
const Progress := preload("res://scripts/learning/game_progress.gd")
const SaveStore := preload("res://scripts/core/save_store.gd")
const Lexicon := preload("res://scripts/language/lexicon.gd")
const ID := "teller_bank"
var checks := 0
var failures := 0
var game
var graphics := false

func _initialize() -> void: run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", label)

func finish() -> void:
	print("BANK TELLER LEVELS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _until(condition: Callable, seconds: float) -> void:
	var waited := 0.0
	while not condition.call() and waited < seconds:
		await process_frame
		waited += 1.0 / 60.0
		await create_timer(1.0 / 60.0).timeout

func _snap(title: String) -> void:
	if not graphics:
		return
	for i in 30: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [OUT, title])
	print("CAPTURE ", title)

func _next_customer(session, previous: int) -> void:
	await _until(func() -> bool: return not session.current.is_empty() and session.current.number != previous and session.step in ["ask", "screen"], 12.0)

func _pay(money, dollars: int, change: bool) -> void:
	money.clear()
	var left := dollars
	for note in [100, 50, 10, 5]:
		if change and note == 100:
			continue
		while left >= note:
			money.add_piece("bill_%d" % note)
			left -= note

func run() -> void:
	graphics = DisplayServer.get_name() != "headless"
	# An old save: other games have levels, this game has no entry.
	var language: String = Lexicon.shared().foreign
	SaveStore.write_json(SaveStore.path(Progress.FILE), {language: {"shop_supermarket": {"level": 2, "unlocked": 2, "best": {"1": 3}, "plays": 4}}})
	var p = Progress.shared()
	p.load_saved()
	check(p.has_levels(ID) and p.count(ID) == 4, "Next, Please! has four levels")
	check(p.level(ID) == 1 and p.unlocked(ID) == 1 and p.best(ID, 1) == 0, "an old save without this game starts it at level 1")
	check(p.level("shop_supermarket") == 2 and p.best("shop_supermarket", 1) == 3, "the old save's other levels are kept")
	check(p.stars_for(ID, 5, 0) == 3 and p.stars_for(ID, 5, 1) == 2 and p.stars_for(ID, 5, 3) == 2 and p.stars_for(ID, 5, 4) == 1, "stars: no customer wrong 3, one to three wrong 2, four or more 1")
	_amounts()
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 4: await process_frame
	if game.day_night:
		game.day_night.pause()
		game.day_night.set_time(12 * 60.0)
	var session = game.get_node_or_null("TellerSession")
	check(session != null and session.host != null, "teller session on the shared host")
	if session == null or session.host == null:
		return finish()
	_plans(session)
	await _level_one(session)
	await _level_two(session)
	if graphics:
		await _top_level_view(session)
	finish()

## The level settings from the data (level n, 1-based).
func _level(n: int) -> Dictionary:
	return Board.shared().activities.get(ID, {}).get("levels", [])[n - 1]

## What each level's customers ask for (customers 0-7: five plus extras after mistakes).
func _amounts() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var ramp := func(n: int) -> Array:
		var found: Array = []
		for i in 8:
			found.append(Session.stage_of(i, 5, _level(n).get("stages", Session.STAGES)))
		return found
	check(ramp.call(1).all(func(s): return s == "hundreds"), "L1: whole hundreds all session %s" % [ramp.call(1)])
	check(ramp.call(2) == ["hundreds", "hundreds", "fifties", "fifties", "fifties", "fifties", "fifties", "fifties"], "L2: hundreds, then hundreds and fifty, never mixed %s" % [ramp.call(2)])
	check(ramp.call(3).slice(0, 5) == ["hundreds", "hundreds", "fifties", "mixed", "mixed"] and ramp.call(4) == ramp.call(3), "L3 and L4: the whole ramp, ending in mixed amounts")
	var low := true
	var full := true
	for i in 300:
		var a := Session.amount_for("hundreds", rng, 100, int(_level(1).get("max_dollars", 500)))
		low = low and a in [100, 200, 300]
		var b := Session.amount_for("fifties", rng, 100, int(_level(2).get("max_dollars", 500)))
		full = full and b % 100 == 50 and b >= 150 and b <= 450
	check(low, "L1: only $100, $200 or $300")
	check(full, "L2: hundreds and fifty up to $450")
	check(Session.stage_of(3, 5) == "mixed" and Session.stage_of(0, 5) == "hundreds", "without a level the ramp is the old one")

## The session plan at each level: who is short, who wants change, whether an impostor may come.
func _plans(session) -> void:
	var p = Progress.shared()
	p.unlock(ID, 4)
	var chance: float = float(session.data.get("impostor_chance", 0.75))
	session.data["impostor_chance"] = 1.0
	var ok := {1: true, 2: true, 3: true, 4: true}
	for n in [1, 2, 3, 4]:
		p.set_level(ID, n)
		for i in 60:
			session._plan()
			match n:
				1: ok[n] = ok[n] and session._change_at == -1 and session._short_at == -1 and session._impostor_at == -1
				2: ok[n] = ok[n] and session._change_at == -1 and session._short_at in [1, 2, 3, 4] and session._impostor_at == -1
				3: ok[n] = ok[n] and session._change_at == 3 and session._short_at in [1, 2, 4] and session._impostor_at == -1
				4: ok[n] = ok[n] and session._change_at == 3 and session._short_at in [1, 2, 4] and session._impostor_at in [1, 2, 4] and session._impostor_at != session._short_at
	check(ok[1], "L1 plan: nobody short, no change customer, no impostor")
	check(ok[2], "L2 plan: one short account, no change customer, no impostor")
	check(ok[3], "L3 plan: one short account and the change customer, no impostor")
	check(ok[4], "L4 plan: short account, change customer and an impostor (the game before levels)")
	session.data["impostor_chance"] = chance
	# Back to a new player's state for the played sessions.
	p._store(ID, {})
	check(p.level(ID) == 1 and p.unlocked(ID) == 1, "reset to a new player's level 1")

## Serves the customer at the window right the first time.
func _serve(session) -> void:
	var c: Dictionary = session.current
	var host = session.host
	if c.kind == "withdraw" and c.balance < c.dollars:
		session._on_choice(host.choice_prefix() + "decline")
		await _until(func() -> bool: return session.step == "served", 6.0)
	else:
		session._on_choice(host.choice_prefix() + "count")
		_pay(session.money, c.dollars, c.kind == "change")
		session.money._submit_button.pressed.emit()

## Level 1 through the real session: five easy customers, 3 stars, level 2 unlocked.
func _level_one(session) -> void:
	var p = Progress.shared()
	var host = session.host
	var results: Array = []
	var on_recorded := func(id: String, result: Dictionary) -> void:
		if id == ID:
			results.append(result)
	p.recorded.connect(on_recorded)
	host.launch()
	check(session.playing, "the game starts at level 1")
	var easy := true
	var seen: Array = []
	var previous := -1
	var guard := 0
	while not session._finished and guard < 8:
		guard += 1
		await _next_customer(session, previous)
		var c: Dictionary = session.current
		previous = int(c.number)
		seen.append(int(c.dollars))
		easy = easy and c.kind == "withdraw" and int(c.dollars) in [100, 200, 300] and int(c.balance) >= int(c.dollars) and not bool(c.impostor)
		if guard == 1:
			await _snap("level1-customer")
		await _serve(session)
	check(session._finished and seen.size() == 5 and easy, "L1 session: five withdrawals of $100-$300, all with enough money, nobody an impostor %s" % [seen])
	await _until(func() -> bool: return not session.playing and host.line_id == "teller.complete", 10.0)
	await _until(func() -> bool: return not results.is_empty(), 3.0)
	check(results.size() == 1 and int(results[0].stars) == 3 and bool(results[0].level_up) and int(results[0].new_level) == 2, "a clean L1 session: 3 stars and level 2 unlocked %s" % [results])
	check(p.level(ID) == 2 and p.unlocked(ID) == 2 and p.best(ID, 1) == 3, "saved: level 2, best 3 stars at level 1")
	host.close_dialogue()
	await _until(func() -> bool: return game.results_screen.visible, 5.0)
	check(game.results_screen.visible, "the shared results card follows the banker's thanks")
	check(game.results_screen.shown.get("rewards", []).any(func(r): return str(r.kind) == "stars" and int(r.amount) == 3) and not game.star_card.visible, "the 3 stars are on that one card (22 Dec 2026)")
	await _snap("results-card")
	if game.results_screen.visible:
		game.results_screen._continue()
	p.recorded.disconnect(on_recorded)
	for i in 5: await process_frame

## Level 2: a wrong count on the first customer; 2 stars, nothing unlocked.
func _level_two(session) -> void:
	var p = Progress.shared()
	var host = session.host
	var results: Array = []
	var on_recorded := func(id: String, result: Dictionary) -> void:
		if id == ID:
			results.append(result)
	p.recorded.connect(on_recorded)
	host.launch()
	var fits := true
	var short := 0
	var seen: Array = []
	var previous := -1
	var guard := 0
	while not session._finished and guard < 9:
		guard += 1
		await _next_customer(session, previous)
		var c: Dictionary = session.current
		previous = int(c.number)
		seen.append(int(c.dollars))
		fits = fits and c.kind == "withdraw" and int(c.dollars) % 50 == 0 and int(c.dollars) <= 500 and not bool(c.impostor)
		if int(c.balance) < int(c.dollars):
			short += 1
		if guard == 1:
			# A wrong count first: $5 for a customer who asked for hundreds.
			session._on_choice(host.choice_prefix() + "count")
			session.money.clear()
			session.money.add_piece("bill_5")
			session.money._submit_button.pressed.emit()
			check(session.step == "fix" and bool(c.missed) and Board.shared().misses(ID) == 1, "a wrong count is the session's one miss")
			session._on_choice(host.choice_prefix() + "retry")
			_pay(session.money, int(c.dollars), false)
			session.money._submit_button.pressed.emit()
		else:
			await _serve(session)
	check(session._finished and seen.size() == 6 and fits and short == 1, "L2 session: hundreds and hundreds and fifty, one short account, an extra customer after the mistake %s" % [seen])
	check(seen.any(func(d): return d % 100 == 50), "L2 session: some amounts are hundreds and fifty")
	await _until(func() -> bool: return not session.playing and host.line_id == "teller.complete", 10.0)
	await _until(func() -> bool: return not results.is_empty(), 3.0)
	check(results.size() == 1 and int(results[0].stars) == 2 and not bool(results[0].level_up), "one customer wrong at L2: 2 stars, level 3 not unlocked %s" % [results])
	check(p.level(ID) == 2 and p.unlocked(ID) == 2 and p.best(ID, 2) == 2, "saved: still level 2, best 2 stars there")
	host.close_dialogue()
	await _until(func() -> bool: return game.results_screen.visible, 5.0)
	if game.results_screen.visible:
		game.results_screen._continue()
	p.recorded.disconnect(on_recorded)
	for i in 5: await process_frame

## A picture of a level 4 customer asking for a mixed amount (graphics only; no checks).
func _top_level_view(session) -> void:
	var p = Progress.shared()
	p.unlock(ID, 4)
	session.data["impostor_chance"] = 0.0
	session.host.launch()
	var previous := -1
	for i in 6:
		await _next_customer(session, previous)
		var c: Dictionary = session.current
		previous = int(c.number)
		if c.kind == "withdraw" and int(c.dollars) % 50 != 0:
			await _snap("level4-customer")
			break
		await _serve(session)
	session._finish(false, false)
	for i in 5: await process_frame
