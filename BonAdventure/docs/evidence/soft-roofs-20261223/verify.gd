extends SceneTree
## Words, click areas, bodies and seats of every building with a new roof, before and after.
## godot --headless --path . --script res://docs/evidence/soft-roofs-20261223/verify.gd -- <folder with the old scenes>
## Seats and beds are found by the game's own rules (scripts/player/seating_controller.gd).
class Seats extends "res://scripts/player/seating_controller.gd":
	func make_interactables() -> void:
		pass

func town_place(root: Node, node: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	while node != root and node != null:
		if node is Node3D:
			t = (node as Node3D).transform * t
		node = node.get_parent()
	return t

func read(path: String) -> Dictionary:
	var root: Node = load(path).instantiate()
	var found := {"words": {}, "areas": {}, "bodies": {}, "seats": {}, "scripts": {}}
	for node in root.find_children("*", "", true, false):
		var at := town_place(root, node)
		var place := "%.2f %.2f %.2f" % [at.origin.x, at.origin.y, at.origin.z]
		var title := str(root.get_path_to(node))
		if title.contains("@"):
			title = title.get_slice("@", 0)
		if node.has_meta("word_key"):
			found.words["%s = %s at %s" % [title, node.get_meta("word_key"), place]] = true
		if node is CollisionShape3D and node.shape != null:
			var box: AABB = at * node.shape.get_debug_mesh().get_aabb()
			var line := "%s at %.2f %.2f %.2f size %.2f %.2f %.2f" % [title, box.position.x, box.position.y, box.position.z, box.size.x, box.size.y, box.size.z]
			found["areas" if node.get_parent() is Area3D else "bodies"][line] = true
		if node.get_script() != null:
			found.scripts["%s %s at %s" % [title, node.get_script().resource_path, place]] = true
	get_root().add_child(root)
	await process_frame
	var seating := Seats.new()
	seating.add_seats(root)
	for seat in seating.seats:
		found.seats["%s at %.1f %.1f %.1f facing %.1f %.1f" % [seat.label, seat.point.x, seat.point.y, seat.point.z, seat.forward.x + 0.0, seat.forward.z + 0.0]] = true
	seating.free()
	root.free()
	return found

func _initialize() -> void:
	var folder: String = OS.get_cmdline_user_args()[0]
	for unit in ["school", "police", "supermarket", "sports", "furniture", "bakery", "clothing", "electronics", "hospital", "airport", "bank", "burger", "taqueria", "restaurants", "mystery", "barn", "chapel", "warehouse"]:
		if not FileAccess.file_exists("%s/%s.scn" % [folder, unit]):
			continue
		var old := await read("%s/%s.scn" % [folder, unit])
		var now := await read("res://scenes/town/%s.scn" % unit)
		for kind in old:
			var gone: Array = old[kind].keys().filter(func(k): return not now[kind].has(k))
			var added: Array = now[kind].keys().filter(func(k): return not old[kind].has(k))
			print("VERIFY %s %s: %d before, %d after, %d gone, %d new" % [unit, kind, old[kind].size(), now[kind].size(), gone.size(), added.size()])
			for line in gone:
				print("   - ", line)
			for line in added:
				print("   + ", line)
	quit()
