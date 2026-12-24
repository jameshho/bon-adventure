extends RefCounted
## The always-loaded outside of a closed-door building (14 Dec 2026, user: "make sure the building is
## clearly visible from afar, not just part of it"; docs/guides/MODULAR_TOWN.md "Closed-door
## buildings"). tools/bake_unit.gd runs this, after the shell merge, on every baked unit whose
## registry entry (data/buildings.json) has a `closed` block, and saves scenes/town/outside/<unit>.scn:
## - "Baked shell": everything the unit draws (doors shut, characters left out), minus the triangles
##   that lie wholly inside the block's `inside` boxes, merged per 24 m cell. Window glass is solid
##   here, since there is no room behind it.
## - "Far stand-in": as for any unit (tools/shell_bake.gd).
## - Signs outside the boxes; collision outside the boxes, grouped by word, so a wall still names
##   itself, and walk-through word areas (a path); a thin solid pane behind each window.
## Everything is in town coordinates. scripts/world/closed_buildings.gd shows it in the game while the
## unit itself is not loaded.
const BakeNames := preload("res://tools/bake_names.gd")
const ModularTown := preload("res://scripts/world/modular_town.gd")
const Interaction := preload("res://scripts/player/interaction_controller.gd")
const GLASS_OPAQUE := preload("res://materials/glass/window_glass_opaque.tres")
const CELL := 24.0
## Default spheres (flower boxes: 4224 triangles each) are drawn with this many sides here.
const SPHERE_SIDES := 14
## Balls smaller than SMALL (leaves and petals; town units) with this many.
const SMALL := 0.55
const SMALL_SIDES := 8
const FLOOR_EDGE := Color(0.86, 0.87, 0.85)
const FOLDER := "res://scenes/town/outside/"
var town: Node3D
var shells: RefCounted
var boxes: Array = []
var to_town: Transform3D

## The outside of unit `key` (its parts are in the loaded town) as a child of the town.
func run(loaded_town: Node3D, shell_bake: RefCounted, key: String, entry: Dictionary) -> Node3D:
	town = loaded_town
	shells = shell_bake
	to_town = town.global_transform.affine_inverse()
	boxes = entry.closed.inside
	var holder := Node3D.new()
	holder.name = "Outside_" + key
	holder.set_meta("closed_outside", key)
	town.add_child(holder)
	holder.owner = town
	var groups := {}
	var glass: Array[AABB] = []
	for path in entry.parts:
		var part := town.get_node_or_null(NodePath(path)) as Node3D
		if part != null:
			_meshes(part, holder, groups, glass)
	var pieces: Array = []
	var triangles := 0
	for group_key in groups:
		var group: Dictionary = groups[group_key]
		for surface_key in group.surfaces.keys():
			var count := _cut(group.surfaces[surface_key])
			triangles += count
			_repaint(group.surfaces[surface_key], entry.closed.get("repaint", {}))
			if count == 0:
				group.surfaces.erase(surface_key)
		if group.surfaces.is_empty():
			continue
		var piece: MeshInstance3D = shells._merged_node(group, group_key)
		BakeNames.add(holder, piece, String(piece.name))
		piece.owner = town
		pieces.append(piece)
	shells._far_stand_in(pieces, holder)
	var signs := 0
	var bodies := {}
	for path in entry.parts:
		var part := town.get_node_or_null(NodePath(path))
		if part == null:
			continue
		for label in part.find_children("*", "Label3D", true, false):
			if label.is_visible_in_tree() and label.owner != null and not _inside(AABB((to_town * label.global_transform).origin, Vector3.ZERO)):
				var copy: Label3D = label.duplicate()
				holder.add_child(copy)
				copy.transform = to_town * label.global_transform
				copy.owner = town
				signs += 1
		for shape in part.find_children("*", "CollisionShape3D", true, false):
			_collider(shape, holder, bodies)
	for box in glass:
		var pane := BoxShape3D.new()
		pane.size = box.size.max(Vector3.ONE * 0.1)
		_add_shape(_body(holder, bodies, "window", "", 1, 0), pane, Transform3D(Basis.IDENTITY, box.get_center()))
	print("OUTSIDE BAKE: %s: %d meshes, %d triangles, %d signs, %d bodies, %d panes" % [key, pieces.size(), triangles, signs, bodies.size(), glass.size()])
	return holder

func _inside(box: AABB) -> bool:
	for b in boxes:
		if box.position.x >= b[0] and box.position.z >= b[1] and box.end.x <= b[2] and box.end.z <= b[3] \
				and box.position.y > _floor(b) and box.end.y <= b[4]:
			return true
	return false

# The lowest height of a box: its sixth number, or just under the ground.
func _floor(box: Array) -> float:
	return float(box[5]) if box.size() > 5 else -1.0

func _meshes(node: Node, holder: Node3D, groups: Dictionary, glass: Array[AABB]) -> void:
	var script: Script = node.get_script()
	var path := script.resource_path if script != null else ""
	if path.begins_with("res://scripts/characters/") or node is Node3D and not (node as Node3D).visible:
		return
	var window := path.ends_with("glass_window.gd")
	var clear := false
	if window:
		clear = node.see_through
		node.see_through = false
	if node is MeshInstance3D and node.mesh != null and node.mesh.get_surface_count() > 0 and node.get_meta("baked_merge", "") != "far":
		_mesh(node, holder, groups, glass)
	for child in node.get_children():
		_meshes(child, holder, groups, glass)
	if window:
		node.see_through = clear

func _mesh(node: MeshInstance3D, holder: Node3D, groups: Dictionary, glass: Array[AABB]) -> void:
	var box := (to_town * node.global_transform) * node.get_aabb()
	if _inside(box):
		return
	var source := node
	var material := node.get_active_material(0)
	if node.get_meta("glass_window_part", "") == "glass":
		glass.append(box)
	elif node.get_meta("baked_merge", "") == "room":
		# Room-lit triangles on a porch: back to the plain shared finish (their alpha holds light).
		source = _stand_in(node, _plain(node.mesh), null)
	elif _is_glass(node, material):
		glass.append(box)
		source = _stand_in(node, node.mesh, GLASS_OPAQUE)
	elif not shells._mergeable(node):
		if material is BaseMaterial3D and (material as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			var solid: BaseMaterial3D = material.duplicate()
			solid.uv1_triplanar = false
			solid.uv2_triplanar = false
			solid.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
			source = _stand_in(node, node.mesh, solid)
		elif material is ShaderMaterial and not node.mesh is QuadMesh:
			# Patterned floors (shaders/hospital_floor.gdshader): only their edges are outside.
			var plain := StandardMaterial3D.new()
			plain.albedo_color = FLOOR_EDGE
			source = _stand_in(node, node.mesh, plain)
		else:
			print("OUTSIDE BAKE: left out ", town.get_path_to(node))
			return
	var sides := SMALL_SIDES if box.get_longest_axis_size() < SMALL else SPHERE_SIDES
	if source.mesh is SphereMesh and (source.mesh as SphereMesh).radial_segments > sides:
		var ball: SphereMesh = source.mesh.duplicate()
		ball.radial_segments = sides
		ball.rings = sides / 2
		ball.material = null
		var finish := source.get_active_material(0)
		if source == node:
			source = _stand_in(node, ball, finish)
		source.mesh = ball
	var centre := box.get_center()
	var cell := Vector2i(floori(centre.x / CELL), floori(centre.z / CELL))
	shells.culling._collect_leaf(source, to_town, groups, ["shell", holder, cell, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, 0.0, 0, 1], true)
	if source != node:
		source.free()

func _is_glass(node: MeshInstance3D, material: Material) -> bool:
	if material is BaseMaterial3D:
		return (material as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and _named_glass(String(node.name).to_lower() + String(node.get_parent().name).to_lower())
	return material is ShaderMaterial and "Glass" in String(node.name)

func _named_glass(names: String) -> bool:
	return "glass" in names or "window" in names

func _stand_in(node: MeshInstance3D, mesh: Mesh, material: Material) -> MeshInstance3D:
	var copy := MeshInstance3D.new()
	copy.mesh = mesh
	copy.material_override = material
	node.get_parent().add_child(copy)
	copy.global_transform = node.global_transform
	return copy

func _plain(mesh: ArrayMesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for i in colours.size():
			colours[i].a = 1.0
		arrays[Mesh.ARRAY_COLOR] = colours
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.surface_set_material(out.get_surface_count() - 1, finish)
	return out

# Drops a surface's triangles that lie wholly in one `inside` box and the vertices nothing uses;
# returns the triangles left.
func _cut(arrays: Array) -> int:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var where := PackedInt32Array()
	for v in vertices:
		var bits := 0
		for i in boxes.size():
			var b: Array = boxes[i]
			if v.x >= b[0] and v.z >= b[1] and v.x <= b[2] and v.z <= b[3] and v.y > _floor(b) and v.y <= b[4]:
				bits |= 1 << i
		where.append(bits)
	var new_index := {}
	var kept := PackedInt32Array()
	for i in range(0, indices.size() - 2, 3):
		if where[indices[i]] & where[indices[i + 1]] & where[indices[i + 2]]:
			continue
		for j in 3:
			var old := indices[i + j]
			if not new_index.has(old):
				new_index[old] = new_index.size()
			kept.append(new_index[old])
	var count := vertices.size()
	for slot in Mesh.ARRAY_MAX:
		if arrays[slot] == null or slot == Mesh.ARRAY_INDEX:
			continue
		var width: int = arrays[slot].size() / count
		var out = arrays[slot].duplicate()
		out.resize(new_index.size() * width)
		for old in new_index:
			for k in width:
				out[new_index[old] * width + k] = arrays[slot][old * width + k]
		arrays[slot] = out
	arrays[Mesh.ARRAY_INDEX] = kept
	return kept.size() / 3

# The block's `repaint` colours (sRGB hex -> hex): the clothing store's old facade painted one window
# teal; here both windows are the same solid glass.
func _repaint(arrays: Array, swaps: Dictionary) -> void:
	if swaps.is_empty() or arrays[Mesh.ARRAY_COLOR] == null:
		return
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for i in colours.size():
		var to: String = swaps.get(colours[i].to_html(false), "")
		if to != "":
			colours[i] = Color(to)
	arrays[Mesh.ARRAY_COLOR] = colours

func _collider(node: CollisionShape3D, holder: Node3D, bodies: Dictionary) -> void:
	# Bodies, and areas that carry a word (a path, a sign: walked through, but they name themselves).
	var owner_body := node.get_parent() as CollisionObject3D
	if owner_body == null or node.shape == null or node.disabled or owner_body.collision_layer == 0 or owner_body is CharacterBody3D:
		return
	var up: Node = owner_body
	while up != town:
		var script: Script = up.get_script()
		if script != null and script.resource_path.begins_with("res://scripts/characters/"):
			return
		up = up.get_parent()
	var pose := to_town * node.global_transform
	if _inside(pose * node.shape.get_debug_mesh().get_aabb()):
		return
	var target := Interaction.vocabulary_target(owner_body, town)
	var exterior := String(target.get_meta("exterior_word", "")) if target != null else ""
	var word := String(target.get_meta("word_key", "")) if target != null else ""
	if owner_body is Area3D and word == "":
		return
	var shape := node.shape
	if shape is BoxShape3D:
		var size := pose.basis.get_scale().abs()
		shape = BoxShape3D.new()
		shape.size = node.shape.size * size
		pose.basis = pose.basis.orthonormalized()
	elif shape is ConvexPolygonShape3D:
		shape = ConvexPolygonShape3D.new()
		shape.points = pose * (node.shape as ConvexPolygonShape3D).points
		pose = Transform3D.IDENTITY
	elif shape is ConcavePolygonShape3D:
		shape = ConcavePolygonShape3D.new()
		shape.set_faces(pose * (node.shape as ConcavePolygonShape3D).get_faces())
		pose = Transform3D.IDENTITY
	_add_shape(_body(holder, bodies, word, exterior, owner_body.collision_layer, owner_body.collision_mask, owner_body is Area3D), shape, pose)

func _body(holder: Node3D, bodies: Dictionary, word: String, exterior: String, layer: int, mask: int, area := false) -> CollisionObject3D:
	var key := [word, exterior, layer, mask, area]
	if not bodies.has(key):
		var body: CollisionObject3D = Area3D.new() if area else StaticBody3D.new()
		body.name = ("Named " if area else "Solid ") + (exterior if exterior != "" else word if word != "" else "plain")
		body.collision_layer = layer
		body.collision_mask = mask
		if word != "": body.set_meta("word_key", word)
		if exterior != "": body.set_meta("exterior_word", exterior)
		holder.add_child(body)
		body.owner = town
		bodies[key] = body
	return bodies[key]

func _add_shape(body: CollisionObject3D, shape: Shape3D, pose: Transform3D) -> void:
	var node := CollisionShape3D.new()
	node.shape = shape
	node.transform = pose
	body.add_child(node)
	node.owner = town
