extends RefCounted
## Moves a building or a stretch of the base world across the town (14 Dec 2026, bigger school:
## the hospital and the warehouse step outward to make room; docs/guides/TOWN_DESIGN_BRIEF.md).
## Used by own-script steps in scripts/buildings/<unit>.gd; distances are in town coordinates
## (Main's Apartment frame, +X west, +Z north).
const ModularTown := preload("res://scripts/world/modular_town.gd")

## Every part of unit `key` (data/buildings.json) moves by `delta`.
static func move_unit(town: Node3D, key: String, delta: Vector3) -> int:
	var moved := 0
	for path in ModularTown.registry()[key].parts:
		var part := town.get_node_or_null(NodePath(path)) as Node3D
		if part != null:
			move(town, part, delta)
			moved += 1
	return moved

static func move(town: Node3D, node: Node3D, delta: Vector3) -> void:
	var parent := ModularTown.town_transform(town, node.get_parent())
	node.transform = parent.affine_inverse() * Transform3D(Basis(), delta) * parent * node.transform

## Base-world nodes lying wholly inside the town rectangle [x0, z0, x1, z1] (and below `top`)
## move by `delta`; the largest such node is moved, never its pieces twice. Unit parts are left
## alone. Returns the moved nodes' names.
static func move_area(town: Node3D, rect: Array, top: float, delta: Vector3, dry := false) -> Array:
	var skip := {}
	var units := ModularTown.registry()
	for key in units:
		for path in units[key].parts:
			var part := town.get_node_or_null(NodePath(path))
			if part != null:
				skip[part] = true
	var area := Rect2(rect[0], rect[1], rect[2] - rect[0], rect[3] - rect[1])
	var moved: Array = []
	_visit(town, town, area, top, delta, skip, moved, dry)
	return moved

static func _visit(town: Node3D, node: Node, area: Rect2, top: float, delta: Vector3, skip: Dictionary, moved: Array, dry: bool) -> void:
	for child in node.get_children():
		if skip.has(child) or not child is Node3D:
			continue
		var box := _box(town, child)
		if box.size == Vector3.ZERO:
			continue
		var flat := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
		if area.encloses(flat) and box.end.y <= top:
			if not _holds_unit(child, skip):
				if not dry:
					move(town, child, delta)
				moved.append("%s  x %.1f..%.1f z %.1f..%.1f" % [town.get_path_to(child), box.position.x, box.end.x, box.position.z, box.end.z])
				continue
		if area.intersects(flat):
			_visit(town, child, area, top, delta, skip, moved, dry)

static func _holds_unit(node: Node, skip: Dictionary) -> bool:
	for part in skip:
		if node.is_ancestor_of(part):
			return true
	return false

# Town-frame bounds of the node's meshes and collision shapes (empty when it has neither).
static func _box(town: Node3D, node: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for piece in [node] + node.find_children("*", "", true, false):
		var local := AABB()
		if piece is VisualInstance3D:
			local = (piece as VisualInstance3D).get_aabb()
		elif piece is CollisionShape3D and (piece as CollisionShape3D).shape != null:
			local = (piece as CollisionShape3D).shape.get_debug_mesh().get_aabb()
		if local.size == Vector3.ZERO:
			continue
		var world := ModularTown.town_transform(town, piece) * local
		out = world if first else out.merge(world)
		first = false
	return out
