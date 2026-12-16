extends RefCounted
## Node helpers for the civic exterior pass (hospital, police, bank, warehouse, airport;
## 15 Dec 2026, docs/evidence/exterior-civic-20261215/NOTES.md). Each building's `exterior_pass`
## step names its odd outside parts by path (relative to the town, the Apartment) and calls these;
## the new base and roof edge come from exterior_trim.gd.

## Removes the nodes at `paths`. A missing node is reported; a node that carries a word (word_key or
## word meta on it or below it) is kept and reported. Returns how many went.
static func remove(town: Node3D, game, paths: Array) -> int:
	var count := 0
	for path in paths:
		var node := town.get_node_or_null(NodePath(path))
		if node == null:
			push_warning("exterior pass: no node %s" % path)
			continue
		if _has_word(node):
			print("exterior pass: kept %s (it carries a word)" % path)
			continue
		game.doors.erase(node)
		node.get_parent().remove_child(node)
		node.free()
		count += 1
	return count

## Moves the nodes at `paths` by `offset` (town axes and units).
static func shift(town: Node3D, paths: Array, offset: Vector3) -> int:
	var count := 0
	for path in paths:
		var node := town.get_node_or_null(NodePath(path)) as Node3D
		if node == null:
			push_warning("exterior pass: no node %s" % path)
			continue
		node.global_position += town.global_basis * offset
		count += 1
	return count

## Stretches every node under `parent` whose meshes start at height `from_y` (town units, within
## 0.02) down to `to_y`, keeping its top: cladding ribs that stood on the old, taller plinth.
static func stretch_down(town: Node3D, parent: Node, from_y: float, to_y: float) -> int:
	var count := 0
	for node in parent.get_children():
		if not node is Node3D or node.find_children("*", "MeshInstance3D", true, false).is_empty():
			continue
		var box := town_aabb(town, node)
		if absf(box.position.y - from_y) > 0.02 or box.size.y <= 0.0:
			continue
		var top := box.end.y
		var s := (top - to_y) / box.size.y
		var in_town: Transform3D = town.global_transform.affine_inverse() * (node as Node3D).global_transform
		in_town = Transform3D(Basis.from_scale(Vector3(1, s, 1)), Vector3(0, top * (1.0 - s), 0)) * in_town
		(node as Node3D).global_transform = town.global_transform * in_town
		count += 1
	return count

## Town-space box around every mesh under `node`.
static func town_aabb(town: Node3D, node: Node) -> AABB:
	var out := AABB()
	var first := true
	var meshes := node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		meshes.append(node)
	for m in meshes:
		var mesh := m as MeshInstance3D
		var box: AABB = town.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
		out = box if first else out.merge(box)
		first = false
	return out

## `rects` ([x0, z0, x1, z1], town coordinates) moved by `dx` along X: for units moved after the
## rectangles were measured (hospital +9, warehouse -8).
static func moved(rects: Array, dx: float) -> Array:
	var out := []
	for r in rects:
		out.append([r[0] + dx, r[1], r[2] + dx, r[3]])
	return out

static func _has_word(node: Node) -> bool:
	if node.has_meta("word_key") or node.has_meta("word"):
		return true
	for child in node.find_children("*", "", true, false):
		if child.has_meta("word_key") or child.has_meta("word"):
			return true
	return false
