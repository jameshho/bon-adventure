extends SceneTree
## Minigame lifecycle signals (PWA phase 4, 12 Nov 2026): activity_board.gd watch() emits
## started(id) when an activity begins running and ended(id, summary) when it stops, with the
## rounds, the target and whether it was completed; running_id follows. restart(id) reports a
## finished game when Play again is pressed inside its session (22 Dec 2026). Uses stand-in sessions
## (no town, no saves): godot --headless --path . --script res://docs/evidence/activity-lifecycle-20261112/verify.gd
## Prints "ACTIVITY LIFECYCLE: N checks, M failures".
const Board := preload("res://scripts/learning/activity_board.gd")
var failures := 0
var checks := 0
var log: Array = []

class Stub:
	var running := false
	func activity_running() -> bool:
		return running

func _initialize(): run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: " + label)

func run():
	var board = Board.new()
	board.load_data()
	board.started.connect(func(id: String) -> void: log.append(["started", id]))
	board.ended.connect(func(id: String, summary: Dictionary) -> void: log.append(["ended", id, summary]))
	var ids: Array = board.activities.keys()
	var game: String = ids[0]
	var other: String = ids[1]
	var a := Stub.new()
	var b := Stub.new()
	board.register(game, a)
	board.register(other, b)
	board.set_rounds(game, 2)
	board.watch()
	check(log.is_empty() and board.running_id == "", "nothing running: no signal")
	board.begin(game)
	a.running = true
	board.watch()
	board.watch()
	check(log == [["started", game]] and board.running_id == game, "started once when the game runs")
	board.add_success(game)
	board.add_success(game)
	a.running = false
	board.watch()
	# Progression (18 Nov 2026) added "misses", "needed" and "custom" to the summary.
	var ended: Dictionary = log[1][2] if log.size() == 2 else {}
	check(log.size() == 2 and log[1][1] == game and ended.get("rounds") == 2 and ended.get("target") == 2 and ended.get("completed") == true and ended.get("misses") == 0 and ended.has("needed") and ended.has("custom"), "ended with a completed summary: %s" % str(log.back()))
	check(board.running_id == "", "running_id clears")
	board.begin(game)
	a.running = true
	board.watch()
	a.running = false
	board.watch()
	check(log[-1][2].completed == false and log[-1][2].rounds == 0, "a game left early ends not completed")
	b.running = true
	board.watch()
	check(log[-1] == ["started", other], "an activity without begin() is seen too")
	b.running = false
	board.watch()
	# Play again inside a running session (restart(), 22 Dec 2026).
	log.clear()
	board.begin(game)
	a.running = true
	board.watch()
	board.add_success(game)
	board.restart(game)
	board.restart(other)
	check(log == [["started", game]], "restart() of an unfinished game or one not running does nothing")
	board.add_miss(game)
	board.add_success(game)
	board.restart(game)
	check(log.size() == 3 and log[1][0] == "ended" and log[1][2].completed == true and log[1][2].misses == 1 and log[2] == ["started", game] and board.running_id == game, "restart() of a finished game reports it, then starts it again: %s" % [log.slice(1)])
	board.begin(game)
	board.watch()
	check(log.size() == 3, "the restarted game is not announced twice")
	a.running = false
	board.watch()
	check(log.size() == 4 and log[3][2].completed == false and log[3][2].rounds == 0 and log[3][2].misses == 0, "leaving the second game early ends only that one")
	board.restart(game)
	check(log.size() == 4, "restart() after the session does nothing")
	print("ACTIVITY LIFECYCLE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
