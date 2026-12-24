extends SceneTree
## Speed round (23 Dec 2026; README.md here): the changed paths still do the same.
## - a building freed slowly is gone from the town at once, leaves no nodes behind and comes back
##   whole (words, doors, seats, map entries, batches);
## - doors: the player ends inside and outside, the leaves are shut, the controls are back;
## - the phone's frame limit is back after a loading screen.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 VT_PHONE=1 godot --path . --script res://docs/evidence/speed-20261223/verify.gd
var checks := 0
var failures := 0
var main: Node

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	failures += 0 if ok else 1
	print(("PASS " if ok else "FAIL ") + label)

func frames(n: int) -> void:
	for i in n:
		await process_frame

## What the town-wide systems hold now.
func state() -> Dictionary:
	var culling: Node = main.apartment.get_node("StaticRenderBatches")
	return {"words": main.area_vocabulary.assignments.size(), "doors": main.doors.size(), "entries": main.reference_layout.entries.size(),
		"details": main.reference_layout.details.size(), "batches": culling.find_children("*", "MultiMeshInstance3D", true, false).size(),
		"vehicles": main.driveable_vehicles.size()}

func run() -> void:
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	while main.closed_buildings == null or main.closed_buildings._zone == null:
		await process_frame
	await frames(30)

	# Started like this every building is loaded, and the closed-door ones leave after 8 seconds: now,
	# not between two counts.
	for key in main.closed_buildings.copies:
		main.closed_buildings._free(key)
	for key in ["home", "police", "burger"]:
		await main.ensure_unit(key)
		await frames(20)
	# Once round first: what the start built in one go is batched together.
	for key in ["police", "burger"]:
		main.remove_unit(key, 0.0)
		await frames(5)
		await main.add_unit(key)
		await frames(30)
		var before := state()
		var parts: Array = preload("res://scripts/world/modular_town.gd").unit_parts(main.apartment, key)
		check(main.remove_unit(key, 0.0, true), "%s leaves" % key)
		check(parts.all(func(part) -> bool: return not is_instance_valid(part) or not part.is_inside_tree()), "%s is out of the town at once" % key)
		var waited := 0
		while (main._freeing or waited < 3) and waited < 600:
			await process_frame
			waited += 1
		check(main._leaving.is_empty() and parts.all(func(part) -> bool: return not is_instance_valid(part)), "%s is all freed after %d frames" % [key, waited])
		await main.add_unit(key)
		await frames(30)
		check(state() == before, "%s is back whole: %s, was %s" % [key, state(), before])

	var closed: Node = main.closed_buildings
	var limit := Engine.max_fps
	for key in ["taqueria", "bakery"]:
		var spec: Dictionary = preload("res://scripts/world/modular_town.gd").closed_units()[key].entrances[0]
		var gate: Node3D = closed.entrances[key][0]
		closed._zone.place_player(main.apartment, closed._point(spec.outside), -gate.basis.z)
		await frames(20)
		for way in ["in (loads)", "out", "in", "out again"]:
			var started := Time.get_ticks_msec()
			await closed.go_through(key, gate, spec)
			var inside: bool = gate.to_local(main.player.global_position).z < 0.0
			check(inside == way.begins_with("in"), "%s: %s, %d ms" % [key, way, Time.get_ticks_msec() - started])
			await create_timer(0.6).timeout
			check(not gate._open and gate._leaves.keys().all(func(leaf) -> bool: return is_zero_approx(leaf.rotation.y)), "%s: door shut after %s" % [key, way])
			check(not closed.busy and Engine.max_fps == limit, "%s: controls and frame limit (%d) back" % [key, limit])
	print("SPEED CHECK: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
