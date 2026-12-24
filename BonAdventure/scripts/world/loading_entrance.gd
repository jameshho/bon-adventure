extends Node3D
## Reusable loading entrance (user, 14 Dec 2026: "closed door ... preferably reusable components";
## docs/guides/DOORS.md "Loading entrance"): the closed door of a building whose inside loads
## only when the player goes in. It wraps the existing doors (door.tscn, double_door.tscn,
## sliding_door.tscn), fills the rest of the opening above them, and has one interactable
## (E, click, tap). It only looks like a door, opens and closes: closed_buildings.gd makes
## one per `closed.entrances` entry of data/buildings.json and does the loading and the
## move through it (signal used).
##
## Origin as door.gd: the floor at the middle of the opening, +Z = outside. Set the fields
## before adding it to the tree. The built doors are merged to one mesh per moving leaf and
## one for the fixed parts (vertex colours, one shared material): 3 draws for a pair.
const DoorPart := preload("res://scripts/world/door.gd")
const Interactable := preload("res://scripts/core/interactable.gd")
const SCENES := {
	"single": preload("res://scenes/props/door.tscn"),
	"double": preload("res://scenes/props/double_door.tscn"),
	"sliding": preload("res://scenes/props/sliding_door.tscn"),
}
const Sound := preload("res://scripts/core/sound.gd")
## The tallest leaf (town units); a higher opening gets a fixed panel above it.
const MAX_LEAF := 2.75
const SHOP_LOOK := "res://scripts/world/shop_door.gd"
const SWING_SECONDS := 0.45
## The dark space behind an open door while the inside is not loaded: this deep.
const DARK_DEPTH := 1.9
const DARK := Color("3a3230")

signal used

var _swing: Tween

## "single", "double" or "sliding" (a pair opening to both sides).
@export_enum("single", "double", "sliding") var style := "double"
@export var width := 1.8
@export var height := 2.4
@export var wall_thickness := 0.2
@export var leaf_color := Color("7fb3a6")
@export var frame_color := DoorPart.DEFAULT_FRAME
## "" = the plain door, "shop" = rounded with tall panes and a brass handle (shop_door.gd).
@export var look := ""
## Sound kind of the cues door.<kind>.open / .close ("" = room, or sliding).
@export var sound := ""
## Whether it can be used now (true, false or a reason line); set by the owner.
var can_use: Callable
## true while the real inside is there to be seen through the open door.
var filled := false:
	set(value):
		filled = value
		_show_dark()

static var _paint: StandardMaterial3D
static var _dark_material: StandardMaterial3D

## Every leaf -> {"type": "hinge", "angle"} or {"type": "slide", "origin", "shift"} (door.gd's states).
var _leaves := {}
var _bodies: Array[CollisionObject3D] = []
var _dark: MeshInstance3D
var _open := false


func _ready() -> void:
	# render_culling.gd leaves it alone: it is already merged, and it must stay as far as its building.
	set_meta("keep_own_draw", true)
	_build()
	Interactable.attach(self, {
		"kind": Interactable.Kind.OPEN, "prompt_distance": maxf(2.4, width * 0.5 + 1.2), "needs_facing": true,
		"on_use": func() -> void: used.emit(),
		"on_check": func() -> Variant: return can_use.call() if can_use.is_valid() else true,
		"on_badge": func() -> Vector3: return to_global(Vector3(0, 1.25, 0)),
	})


func _build() -> void:
	var leaf_height := minf(height, MAX_LEAF)
	var doors: Array[Node3D] = []
	if style == "sliding":
		for side in [-1.0, 1.0]:
			var door: Node3D = SCENES.sliding.instantiate()
			door.set("width", width * 0.5)
			door.set("slide", 0 if side < 0.0 else 1)
			door.position.x = side * width * 0.25
			doors.append(door)
	else:
		var door: Node3D = SCENES[style].instantiate()
		door.set("width", width)
		door.set("swing_to_front", false)
		doors.append(door)
	for door in doors:
		door.set("height", leaf_height)
		door.set("wall_thickness", wall_thickness)
		door.set("leaf_color", leaf_color)
		door.set("frame_visible", false)
		add_child(door)
		for leaf: Node3D in door.call("leaves"):
			# This script moves the leaves itself, so Main must not collect them as doors.
			_leaves[leaf] = leaf.get_meta("door_state")
			leaf.remove_meta("door_state")
			leaf.remove_meta("door_partners")
			for body in leaf.find_children("*", "CollisionObject3D", true, false):
				_bodies.append(body)
			_merge(leaf)
			if look == "shop":
				_dress(leaf, door)
	# The fixed parts: a slim frame inside the opening's edge, and the panel over the leaves.
	var fixed := Node3D.new()
	fixed.name = "Entrance frame"
	add_child(fixed)
	var mat := DoorPart.material(frame_color)
	var depth := wall_thickness + 0.06
	for side in [-1.0, 1.0]:
		_box(fixed, Vector3(side * (width * 0.5 + 0.03), height * 0.5, 0), Vector3(0.1, height, depth), mat)
	_box(fixed, Vector3(0, leaf_height + 0.05, 0), Vector3(width, 0.1, depth), mat)
	if height - leaf_height > 0.15:
		var top := height - leaf_height - 0.1
		_box(fixed, Vector3(0, leaf_height + 0.1 + top * 0.5, 0), Vector3(width, top, wall_thickness * 0.6), DoorPart.material(leaf_color.lightened(0.45)))
		var body := StaticBody3D.new()
		body.name = "Entrance panel"
		body.set_meta("root", self)
		body.set_meta("word", "door")
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(width, height - leaf_height, wall_thickness)
		shape.shape = box
		shape.position.y = (height + leaf_height) * 0.5
		body.add_child(shape)
		add_child(body)
	_merge(fixed)
	if look == "shop":
		(fixed.get_node("Merged") as MeshInstance3D).mesh = load(SHOP_LOOK).frame(width, height, leaf_height, depth)
	_dark = MeshInstance3D.new()
	_dark.name = "Dark inside"
	_dark.mesh = DoorPart.unit_box()
	_dark.transform = Transform3D(Basis.from_scale(Vector3(width, leaf_height, DARK_DEPTH)), Vector3(0, leaf_height * 0.5, -DARK_DEPTH * 0.5 - wall_thickness * 0.5))
	if _dark_material == null:
		_dark_material = StandardMaterial3D.new()
		_dark_material.resource_name = "Entrance dark"
		_dark_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_dark_material.cull_mode = BaseMaterial3D.CULL_FRONT
		_dark_material.albedo_color = DARK
	_dark.material_override = _dark_material
	add_child(_dark)
	_show_dark()


func _box(parent: Node3D, at: Vector3, size: Vector3, mat: Material) -> void:
	var node := MeshInstance3D.new()
	node.mesh = DoorPart.unit_box()
	node.transform = Transform3D(Basis.from_scale(size), at)
	node.material_override = mat
	parent.add_child(node)


## The shop look for one merged leaf; its handle is on the side that meets the other leaf.
func _dress(leaf: Node3D, door: Node3D) -> void:
	var view := leaf.get_node("Merged") as MeshInstance3D
	var body := leaf.get_node("Door body").get_child(0) as CollisionShape3D
	var size: Vector3 = (body.shape as BoxShape3D).size
	var latch := signf(body.position.x) if absf(body.position.x) > .01 else -signf(door.position.x)
	view.mesh = load(SHOP_LOOK).leaf(AABB(body.position - size * .5, size), latch, leaf_color)


## Replaces `root`'s box meshes by one mesh with their colours in its vertices.
func _merge(root: Node3D) -> void:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for node: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var place := Transform3D.IDENTITY
		var step: Node = node
		while step != root:
			place = (step as Node3D).transform * place
			step = step.get_parent()
		var color: Color = (node.material_override as StandardMaterial3D).albedo_color
		var arrays := node.mesh.surface_get_arrays(0)
		var first := points.size()
		var normal_basis := place.basis.inverse().transposed()
		for i in arrays[Mesh.ARRAY_VERTEX].size():
			points.append(place * arrays[Mesh.ARRAY_VERTEX][i])
			normals.append((normal_basis * arrays[Mesh.ARRAY_NORMAL][i]).normalized())
			colors.append(color)
		for index in arrays[Mesh.ARRAY_INDEX]:
			indices.append(first + index)
		node.get_parent().remove_child(node)
		node.free()
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = points
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_COLOR] = colors
	out[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	if _paint == null:
		_paint = StandardMaterial3D.new()
		_paint.resource_name = "Entrance paint"
		_paint.vertex_color_use_as_albedo = true
		_paint.vertex_color_is_srgb = true
		_paint.roughness = 0.82
	var merged := MeshInstance3D.new()
	merged.name = "Merged"
	merged.mesh = mesh
	merged.material_override = _paint
	# Any value keeps render_culling.gd's trim from drawing it shorter or merging it again.
	merged.set_meta("keep_own_draw", true)
	merged.set_meta("baked_merge", "door")
	root.add_child(merged)


## Draws the door up to `metres` (world) from it: as far as its building's full outside.
func set_draw_distance(metres: float) -> void:
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mesh.visibility_range_end = metres


## Opens the leaves (await it). Hinged leaves swing away from the player: into the building when
## they are `outside`, out of it when they leave. The doorway is free at once.
func open(outside: bool) -> void:
	if _open:
		return
	_open = true
	_show_dark()
	for body in _bodies:
		body.process_mode = Node.PROCESS_MODE_DISABLED
	_play("open")
	_swing = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var tween := _swing
	for leaf: Node3D in _leaves:
		var state: Dictionary = _leaves[leaf]
		if state.type == "slide":
			tween.tween_property(leaf, "position", state.origin + state.shift, SWING_SECONDS)
		else:
			tween.tween_property(leaf, "rotation:y", float(state.angle) * (1.0 if outside else -1.0), SWING_SECONDS)
	await tween.finished


## Shuts it in one frame (behind the loading screen or the fade).
func shut() -> void:
	_open = false
	if _swing != null:
		_swing.kill()
	for leaf: Node3D in _leaves:
		if _leaves[leaf].type == "slide":
			leaf.position = _leaves[leaf].origin
		else:
			leaf.rotation.y = 0.0
	for body in _bodies:
		body.process_mode = Node.PROCESS_MODE_INHERIT
	_show_dark()


## The sound of the door falling shut behind the player.
func play_shut() -> void:
	_play("close")


func _play(what: String) -> void:
	var kind := sound if sound != "" else ("sliding" if style == "sliding" else "room")
	var service: Node = Sound.shared()
	if service != null and service.cues.has("door.%s.%s" % [kind, what]):
		service.play_at("door.%s.%s" % [kind, what], self)


func _show_dark() -> void:
	if _dark != null:
		_dark.visible = _open and not filled
