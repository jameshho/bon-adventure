extends RefCounted
## Helpers for the `shared_doors` steps (15 Dec 2026, docs/guides/DOORS.md): a building's own
## script replaces its hand-built doors with the shared door components
## (scenes/props/door.tscn, double_door.tscn, sliding_door.tscn). The bank (18 Nov) and the Pizza
## and Burger entrance (23 Nov) were done by hand before this file existed.
##   const Doors := preload("res://scripts/buildings/shared_doors.gd")
##   Doors.remove(game, parent, ["Old door", "Old door frame"])
##   Doors.place(parent, Doors.HINGED, "Old door", Transform3D(basis, floor_middle), {"width": 1.2, ...})
##   Doors.wall(parent, game, "Door head", from, to, material)
## Positions are in `parent`'s own coordinates. A component's origin is the floor at the middle
## of the clear opening, the wall in its XY plane, +Z its front.
const HINGED := preload("res://scenes/props/door.tscn")
const DOUBLE := preload("res://scenes/props/double_door.tscn")
const SLIDING := preload("res://scenes/props/sliding_door.tscn")

## Removes the children of `parent` at `paths` (old leaves, pivots, frames, handles) and their
## door registry entries. A missing one is reported. Returns how many went.
static func remove(game, parent: Node, paths: Array) -> int:
	var count := 0
	for path in paths:
		var node := parent.get_node_or_null(NodePath(path))
		if node == null:
			push_error("shared doors: no %s under %s" % [path, parent.name])
			continue
		drop(game, node)
		count += 1
	return count

## Removes one node and the door registry entries of it and of everything below it.
static func drop(game, node: Node) -> void:
	if node == null:
		return
	for child in node.find_children("*", "", true, false):
		game.doors.erase(child)
	game.doors.erase(node)
	node.get_parent().remove_child(node)
	node.free()

## A door component under `parent`, named `title`, with `settings` (the component's exports:
## width, height, wall_thickness, leaf_name, leaf_color, hinge, swing_to_front, sound, ...).
## The exports are set before the door enters the tree, so it is built once.
static func place(parent: Node3D, scene: PackedScene, title: String, at: Transform3D, settings: Dictionary) -> Node3D:
	var door: Node3D = scene.instantiate()
	door.name = title
	for key in settings:
		if not key in door:
			push_error("shared doors: %s has no setting %s" % [title, key])
			continue
		door.set(key, settings[key])
	door.transform = at
	parent.add_child(door, true)
	door.owner = parent.owner if parent.owner != null else parent
	return door

## A solid wall piece from corner `from` to corner `to` (a head over a door, a wall that narrows
## an opening), in `look`: a Color, or the Material of the wall it continues.
static func wall(parent: Node3D, game, title: String, from: Vector3, to: Vector3, look, solid := true) -> Node3D:
	var colour: Color = look if look is Color else Color.WHITE
	var piece: Node3D = game.box(title, Vector3.ZERO, (to - from).abs(), colour, "", solid)
	piece.reparent(parent, false)
	piece.position = (from + to) * 0.5
	if look is Material:
		(piece.get_child(0) as MeshInstance3D).material_override = look
	return piece

## The material of the first mesh at or below `node` (to continue a wall in its own finish).
static func material_of(node: Node) -> Material:
	if node == null:
		return null
	var meshes := node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		meshes.push_front(node)
	for mesh in meshes:
		var instance := mesh as MeshInstance3D
		if instance.material_override != null:
			return instance.material_override
		if instance.mesh != null and instance.mesh.get_surface_count() > 0 and instance.mesh.surface_get_material(0) != null:
			return instance.mesh.surface_get_material(0)
	return null

## Removes the children of `parent` whose meshes lie wholly inside `zone` (parent coordinates):
## the unnamed jambs, lintels and tracks of an old door. Children that carry a word, a script or
## no mesh stay. Returns the removed names.
static func remove_inside(game, parent: Node3D, zone: AABB) -> Array:
	var gone := []
	for child in parent.get_children():
		if not child is Node3D or child.get_script() != null or child.has_meta("word_key") or child.has_meta("exterior_word"):
			continue
		var meshes := child.find_children("*", "MeshInstance3D", true, false)
		if child is MeshInstance3D:
			meshes.append(child)
		var inside := not meshes.is_empty()
		for mesh in meshes:
			var instance := mesh as MeshInstance3D
			if instance.mesh == null:
				continue
			var box: AABB = parent.global_transform.affine_inverse() * instance.global_transform * instance.mesh.get_aabb()
			inside = inside and zone.encloses(box)
		if inside:
			gone.append(String(child.name))
			drop(game, child)
	return gone
