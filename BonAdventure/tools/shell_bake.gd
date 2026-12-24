extends RefCounted
## Building shells merged when a unit is saved (9 Dec 2026, user: "on the phone, the clothing
## store shows as a bare frame of posts and beams from the road";
## docs/evidence/building-shells-20261209). tools/bake_unit.gd runs this on every unit it saves,
## after the unit's steps and before the material palette:
## - Static pieces of the unit that runtime merging would take (render_culling.gd _dynamic(),
##   _collect(), _collect_leaf(): no doors, scripts, word props, groups, transparent or shader
##   materials, heavy meshes; a mesh used twice or more stays instanced when it has over
##   UNIT_MERGE_MAX_VERTICES vertices) are merged here instead, with their colours in the vertices
##   (render_culling.gd _tint()).
## - Shell: a piece seen from outside (a ray from 60 m away in one of 8 directions level or from
##   above reaches it first) is merged per part, 24 m cell, shadow and layers into "Baked shell"
##   (meta baked_merge = "shell", no range: at runtime the whole unit follows its stand-in,
##   render_culling.gd _hand_over()). A merged mesh takes more pieces while at most
##   _max_lights local lights reach its bounds (_bucket()), so each piece keeps its lights.
## - Interior: the rest is merged per area, range class (render_culling.gd _trim()'s size rule,
##   rounded up to UNIT_MERGE_RANGES), shadow, lights (as above) and layers into "Baked pieces"
##   (baked_merge = "area", that range; runtime still shortens it). The area is the runtime
##   leftover merge's cell (24 m, or a quarter of the range for ranged pieces), so a group hides
##   about where its pieces did and the draw count stays as it was with runtime merging.
## - Far stand-in: one block model of the unit's shell in its colours, from a 2 m height grid
##   of the shell's surfaces ("Far stand-in", baked_merge = "far", one draw), drawn instead of
##   the unit beyond render_culling.gd shell_range() plus half its width.
## A node named in a runtime script (any string literal outside scripts/buildings, e.g. "Home
## roof"; LOOKUP_ONLY names excepted) or pointed at by a
## node reference may be shown, hidden or moved at runtime: its whole subtree is left as it is.
## Originals: a merged piece with no children, script, groups or metadata, not named in a
## runtime script and not pointed at by a node reference is deleted; any other keeps its node
## (and its collision children) with no mesh. Collision, doors, word props, interior roots and
## door metadata are untouched. Running it again merges only new pieces and rebuilds the stand-in.
## VT_SHELL_WHY=1 prints, per unit, how many meshes each rule left out (and which script names).
## VT_SHELL_BAKE=0 (bake_unit.gd) skips the merge.
const BakeNames := preload("res://tools/bake_names.gd")
const RenderCulling := preload("res://scripts/world/render_culling.gd")
const LightBake := preload("res://tools/light_bake.gd")
const SHELL_CELL := 24.0
const SIGHT_REACH := 60.0
const SIGHT_SLACK := 0.3
const FAR_CELL := 2.0
const FAR_STEP := 0.5
const WORD_METAS: Array[String] = ["word_key", "learning_object", "exterior_word"]
var counts := {}
var culling := RenderCulling.new()
var space: PhysicsDirectSpaceState3D
var town: Node3D
var light_bake: LightBake
var _no_mesh := ArrayMesh.new()
var doors: Dictionary
var referenced := {}
var named := {}
var directions: Array[Vector3] = []

func count(key: String, amount := 1) -> void:
	counts[key] = counts.get(key, 0) + amount

## Merges the shells and pieces of units `keys` (registry `units`) of the loaded town.
func run(game: Node3D, keys: Array, units: Dictionary) -> void:
	town = game.apartment
	doors = game.doors
	for i in 3:
		await game.get_tree().physics_frame
	space = town.get_world_3d().direct_space_state
	culling._index_lights(town)
	if OS.get_environment("VT_LIGHT_BAKE") != "0":
		light_bake = LightBake.new()
		light_bake.setup(town, space)
	_find_references()
	_find_script_names()
	var basis := town.global_transform.basis
	var x := Vector3(basis.x.x, 0.0, basis.x.z).normalized()
	var z := Vector3(basis.z.x, 0.0, basis.z.z).normalized()
	for level in [0.0, 0.6]:
		for turn in 8:
			var flat: Vector3 = (x * cos(turn * PI / 4.0) + z * sin(turn * PI / 4.0)).normalized()
			directions.append((flat + Vector3.UP * level).normalized())
	directions.append(Vector3.UP)
	for key in keys:
		var parts: Array = []
		for path in units[key].parts:
			var part := town.get_node_or_null(NodePath(path))
			if part is Node3D:
				parts.append(part)
		if not parts.is_empty():
			_bake_unit(key, parts)
	RenderCulling.forget_arrays()
	if light_bake != null:
		counts.merge(light_bake.counts)

# Names the game's scripts use only as a step on the way to a child or as a label (checked 9 Dec
# 2026; none hides, moves or frees such a node): "Interior/..." (radar, detective, teller
# sessions), "Pizza" (Main.ENTRANCES), "ControlTower" (radar), "Exterior" (warehouse session),
# "HospitalHelipad" (minimap, layout), "CategoryShelves" (library session; its cart, slots and
# gaps are named or carry metadata and stay), "Architecture" and "Hall door frame" (names given
# by scripts/world/warehouse.gd), "Dining room" (room_names.gd label).
const LOOKUP_ONLY := ["Interior", "Pizza", "ControlTower", "Exterior", "HospitalHelipad", "CategoryShelves",
		"Architecture", "Hall door frame", "Dining room"]

var whys := {}
var names_hit := {}

func _find_references() -> void:
	for node in town.find_children("*", "", true, false):
		for meta in node.get_meta_list():
			var value = node.get_meta(meta)
			if value is Node:
				referenced[value] = true
			elif value is Array:
				for item in value:
					if item is Node:
						referenced[item] = true

# Every string literal in the runtime scripts: a node with such a name may be looked up.
func _find_script_names() -> void:
	var literal := RegEx.create_from_string("\"([^\"\\\\\\n]{1,80})\"")
	var pending: Array[String] = ["res://scripts"]
	while not pending.is_empty():
		var dir_path: String = pending.pop_back()
		for sub in DirAccess.get_directories_at(dir_path):
			# The building steps run at bake time, before this merge (bake_unit.gd), not in the game.
			if dir_path + "/" + sub != "res://scripts/buildings":
				pending.append(dir_path + "/" + sub)
		for file in DirAccess.get_files_at(dir_path):
			if file.ends_with(".gd"):
				for found in literal.search_all(FileAccess.get_file_as_string(dir_path + "/" + file)):
					for segment in found.get_string(1).split("/"):
						named[segment] = true

func _bake_unit(key: String, parts: Array) -> void:
	for part: Node3D in parts:
		for old in part.find_children("*", "MeshInstance3D", true, false):
			if old.get_meta("baked_merge", "") == "far":
				old.get_parent().remove_child(old)
				old.free()
	var candidates: Array[MeshInstance3D] = []
	for part: Node3D in parts:
		_gather(part, part, candidates)
	var uses := {}
	for node in candidates:
		uses[node.mesh] = uses.get(node.mesh, 0) + 1
	var kept: Array[MeshInstance3D] = []
	for node in candidates:
		if uses[node.mesh] >= 2 and culling._vertices(node.mesh) > RenderCulling.UNIT_MERGE_MAX_VERTICES:
			count("repeated heavy meshes left")
			continue
		if node.visibility_range_begin > 0.0:
			continue
		var lights := culling._lights_touching(node.global_transform * node.get_aabb())
		if lights.size() > culling._max_lights:
			count("pieces with too many lights left")
			continue
		node.set_meta("_bake_lights", lights)
		culling._note_radius(node)
		kept.append(node)
	culling._apply_segments()
	var groups := {}
	var buckets := {}
	var spaces := {}
	var shells := 0
	for node in kept:
		var part: Node3D = _part_of(node, parts)
		node.remove_meta("_bake_lights")
		var at: Vector3 = town.global_transform.affine_inverse() * node.global_position
		var group_key: Array
		var shadow := node.cast_shadow
		if node.visibility_range_end == 0.0 and _seen_from_outside(node):
			group_key = ["shell", part, Vector2i(floori(at.x / SHELL_CELL), floori(at.z / SHELL_CELL)), shadow, 0.0, 0, node.layers]
			shells += 1
		else:
			var range_end := node.visibility_range_end
			if range_end == 0.0:
				range_end = _range_class(node, part)
				if range_end > 0.0 and range_end <= RenderCulling.SMALL_PROP_RANGE and _largest(node) < RenderCulling.SMALL_PROP_SIZE:
					shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			range_end = culling._range_step(range_end)
			# The runtime leftover merge's cells (render_culling.gd _merge_unit_leftovers()): a
			# quarter of the range, so a group hides about where its pieces did.
			var cell_size := RenderCulling.BATCH_CELL if range_end == 0.0 else minf(RenderCulling.BATCH_CELL, range_end * RenderCulling.UNIT_MERGE_CELL_SHARE)
			var cell := Vector2i(floori(at.x / cell_size), floori(at.z / cell_size))
			group_key = ["area", part, cell, shadow, range_end, 0, node.layers]
		group_key[5] = _bucket(buckets, group_key, node)
		if not spaces.has(part):
			spaces[part] = part.global_transform.affine_inverse()
		culling._collect_leaf(node, spaces[part], groups, group_key, true)
	var merged := 0
	var far_sources: Array = []
	for group_key in groups:
		var entry: Dictionary = groups[group_key]
		if entry.nodes.is_empty():
			continue
		var piece := _merged_node(entry, group_key)
		BakeNames.add(group_key[1], piece, String(piece.name))
		piece.owner = town
		if group_key[0] == "shell":
			far_sources.append(piece)
		for source: MeshInstance3D in entry.nodes:
			_retire(source)
		merged += entry.nodes.size()
		count("baked " + group_key[0] + " meshes")
	count("pieces merged", merged)
	# Rooms with their lamp light baked in, taken out of the merged meshes (tools/light_bake.gd).
	if light_bake != null:
		light_bake.run(parts, SHELL_CELL)
		far_sources = far_sources.filter(func(node): return is_instance_valid(node))
	# Shell pieces baked by an earlier run are part of the shell too.
	for part: Node3D in parts:
		for node in part.find_children("*", "MeshInstance3D", true, false):
			if node.get_meta("baked_merge", "") == "shell" and not far_sources.has(node):
				far_sources.append(node)
	var far := _far_stand_in(far_sources, parts[0])
	if far != null:
		count("far stand-ins")
	if OS.get_environment("VT_SHELL_WHY") != "":
		print("SHELL WHY ", key, ": ", whys, " names: ", names_hit)
		whys.clear()
		names_hit.clear()
	print("SHELL BAKE: %s: %d candidates, %d merged (%d shell) into %d meshes%s" % [key, candidates.size(), merged, shells, groups.size(),
		"" if far == null else ", stand-in %d triangles" % (far.mesh.surface_get_array_index_len(0) / 3)])

# Static meshes under `node` that may be merged (see the header).
func _gather(node: Node, part: Node, found: Array[MeshInstance3D]) -> void:
	if node != part:
		var why := ""
		if culling._dynamic(node, doors): why = "moving or door"
		elif node.get_script() != null: why = "scripted"
		elif node is Area3D: why = "area"
		elif not node.get_groups().filter(func(group): return not String(group).begins_with("_")).is_empty(): why = "grouped"
		elif WORD_METAS.any(func(meta): return node.has_meta(meta)): why = "word prop"
		elif node.has_meta("baked_merge") or node.has_meta("map_kind"): why = "baked or map"
		elif referenced.has(node): why = "referenced"
		elif named.has(String(node.name)) and not LOOKUP_ONLY.has(String(node.name)): why = "name in a script"
		elif node is Node3D and not (node as Node3D).visible: why = "hidden"
		if why != "":
			if OS.get_environment("VT_SHELL_WHY") != "":
				var n := node.find_children("*", "MeshInstance3D", true, false).size() + int(node is MeshInstance3D)
				if n > 0:
					whys[why] = whys.get(why, 0) + n
					if why == "name in a script":
						names_hit[String(node.name)] = names_hit.get(String(node.name), 0) + n
			return
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh != null and mesh_node.mesh is not ImmediateMesh and mesh_node.mesh.get_surface_count() > 0 and mesh_node.skin == null \
				and mesh_node.material_overlay == null and mesh_node.transparency == 0.0 \
				and culling._triangles(mesh_node.mesh) < RenderCulling.HEAVY_TRIANGLES and _mergeable(mesh_node):
			found.append(mesh_node)
	for child in node.get_children():
		_gather(child, part, found)

# _collect_leaf()'s material rules, checked ahead so a piece it would skip is not counted.
func _mergeable(node: MeshInstance3D) -> bool:
	var mesh := node.mesh
	for s in mesh.get_surface_count():
		if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			return false
		var material: Material = node.material_override
		if material == null and s < node.get_surface_override_material_count():
			material = node.get_surface_override_material(s)
		if material == null:
			material = mesh.surface_get_material(s)
		if material != null and (not material is BaseMaterial3D \
				or (material as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
				or material.uv1_triplanar or material.uv2_triplanar \
				or (material as BaseMaterial3D).billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED):
			return false
	return true

func _part_of(node: Node, parts: Array) -> Node3D:
	for part: Node3D in parts:
		if part == node or part.is_ancestor_of(node):
			return part
	return parts[0]

func _largest(node: MeshInstance3D) -> float:
	var size := node.get_aabb().size * node.global_transform.basis.get_scale()
	return maxf(size.x, maxf(size.y, size.z))

# render_culling.gd _trim()'s size rule for an indoor piece (0: drawn to the view distance).
func _range_class(node: MeshInstance3D, part: Node) -> float:
	var largest := _largest(node)
	var top := part
	while top.get_parent() != town and top.get_parent() != null:
		top = top.get_parent()
	if largest < RenderCulling.SMALL_PROP_SIZE:
		return RenderCulling.SMALL_PROP_RANGE
	if String(top.name) in RenderCulling.MID_ROOTS and largest < RenderCulling.MID_PROP_SIZE:
		return RenderCulling.MID_PROP_RANGE
	if largest < RenderCulling.RANGED_MAX_SIZE:
		return maxf(RenderCulling.SMALL_PROP_RANGE, largest * RenderCulling.SIZE_RANGE_RATIO)
	return 0.0

# True when a ray from SIGHT_REACH away (level or from above, 17 directions) meets nothing before
# the piece's box: the piece can be seen from outside the building.
func _seen_from_outside(node: MeshInstance3D) -> bool:
	var box: AABB = (node.global_transform * node.get_aabb()).grow(SIGHT_SLACK)
	var centre := box.get_center()
	var query := PhysicsRayQueryParameters3D.new()
	for direction in directions:
		query.from = centre + direction * SIGHT_REACH
		query.to = centre
		var entry: Variant = box.intersects_ray(query.from, -direction)
		if entry == null:
			continue
		var reach := query.from.distance_to(entry as Vector3)
		var hit := space.intersect_ray(query)
		if hit.is_empty() or query.from.distance_to(hit.position) >= reach - 0.05:
			return true
	return false

# Pieces of one group key share a merged mesh while the lights touching the merged bounds stay
# within the per-object limit, so every piece keeps every light it had (the look is the same);
# returns the index of the first such mesh of the key, or a new one.
func _bucket(buckets: Dictionary, group_key: Array, node: MeshInstance3D) -> int:
	var box := node.global_transform * node.get_aabb()
	if not buckets.has(group_key):
		buckets[group_key] = []
	var list: Array = buckets[group_key]
	for i in list.size():
		var merged: AABB = (list[i] as AABB).merge(box)
		if culling._lights_touching(merged).size() <= culling._max_lights:
			list[i] = merged
			return i
	list.append(box)
	return list.size() - 1

func _merged_node(entry: Dictionary, group_key: Array) -> MeshInstance3D:
	# Centred on its pieces, so its visibility range is measured from them.
	var bounds := AABB()
	var first := true
	for surface_key in entry.surfaces:
		var vertices: PackedVector3Array = entry.surfaces[surface_key][Mesh.ARRAY_VERTEX]
		var low := Vector3(INF, INF, INF)
		var high := -low
		for v in vertices:
			low = low.min(v)
			high = high.max(v)
		var box := AABB(low, high - low)
		bounds = box if first else bounds.merge(box)
		first = false
	var centre := bounds.get_center()
	var mesh := ArrayMesh.new()
	for surface_key in entry.surfaces:
		var arrays: Array = entry.surfaces[surface_key]
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		arrays[Mesh.ARRAY_VERTEX] = Transform3D(Basis.IDENTITY, -centre) * vertices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(mesh.get_surface_count() - 1, surface_key[0])
	var piece := MeshInstance3D.new()
	piece.name = "Baked shell" if group_key[0] == "shell" else "Baked pieces"
	piece.mesh = mesh
	piece.position = centre
	piece.cast_shadow = group_key[3]
	piece.visibility_range_end = group_key[4]
	piece.layers = group_key[6]
	piece.set_meta("baked_merge", group_key[0])
	return piece

func _retire(source: MeshInstance3D) -> void:
	# A node of a prefab instance would come back from the prefab: it only loses its mesh.
	var plain: bool = source.get_child_count() == 0 and source.get_meta_list().is_empty() \
		and source.owner == town and not referenced.has(source) and not named.has(String(source.name))
	if plain:
		source.get_parent().remove_child(source)
		source.free()
		count("originals deleted")
	else:
		# An empty mesh, not null: a scene file leaves out a null set on a prefab instance, so the
		# hospital's 1,541 originals came back at every load and drew twice (found 13 Dec 2026).
		source.mesh = _no_mesh
		# A prefab inside a prefab is saved without changes to its own nodes unless it is marked
		# editable: the hospital's beds came back and drew twice (found 14 Dec 2026).
		if source.owner != null and source.owner != town and source.owner.scene_file_path != "":
			town.set_editable_instance(source.owner, true)
		count("originals kept without mesh")

# The unit's far stand-in (see the header) under `holder`, or null when the shell is empty.
func _far_stand_in(shells: Array, holder: Node3D) -> MeshInstance3D:
	var to_holder := holder.global_transform.affine_inverse()
	var tops := {}
	var samples: Array = []
	var ground := INF
	for node: MeshInstance3D in shells:
		var mesh: ArrayMesh = node.mesh
		var pose: Transform3D = to_holder * node.global_transform
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			var vertices: PackedVector3Array = pose * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
			var plain := Color(0.8, 0.8, 0.8)
			var material := mesh.surface_get_material(s)
			if material is BaseMaterial3D:
				plain = (material as BaseMaterial3D).albedo_color
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			for i in range(0, indices.size() - 2, 3):
				var a := vertices[indices[i]]
				var b := vertices[indices[i + 1]]
				var c := vertices[indices[i + 2]]
				var colour: Color = plain if colours.is_empty() else colours[indices[i]]
				var area := (b - a).cross(c - a).length() * 0.5
				var steps := clampi(ceili(sqrt(area) / (FAR_CELL * 0.5)), 1, 24)
				for u in steps + 1:
					for v in steps + 1 - u:
						var w := steps - u - v
						var point := (a * u + b * v + c * w) / float(steps)
						var cell := Vector2i(floori(point.x / FAR_CELL), floori(point.z / FAR_CELL))
						tops[cell] = maxf(tops.get(cell, -INF), point.y)
						ground = minf(ground, point.y)
						samples.append([cell, point.y, colour, area / float((steps + 1) * (steps + 2) / 2)])
	if tops.is_empty():
		return null
	var roof := {}
	var wall := {}
	for sample in samples:
		var cell: Vector2i = sample[0]
		var into: Dictionary = roof if sample[1] >= tops[cell] - 0.75 else wall
		var sum: Array = into.get(cell, [Color(0, 0, 0, 0), 0.0])
		var colour: Color = sample[2]
		sum[0] += Color(colour.r, colour.g, colour.b, 1.0) * sample[3]
		sum[1] += sample[3]
		into[cell] = sum
	var heights := {}
	var roof_colour := {}
	var wall_colour := {}
	for cell in tops:
		var height: float = snappedf(tops[cell] - ground, FAR_STEP)
		if height < FAR_STEP:
			continue
		heights[cell] = height
		roof_colour[cell] = _average(roof.get(cell, []), Color(0.8, 0.8, 0.8))
		wall_colour[cell] = _average(wall.get(cell, []), roof_colour[cell])
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colours := PackedColorArray()
	var done := {}
	var cells := heights.keys()
	cells.sort()
	for cell: Vector2i in cells:
		if done.has(cell):
			continue
		# Greedy rectangle of cells with this height and roof colour.
		var same := func(other: Vector2i) -> bool:
			return heights.has(other) and not done.has(other) and heights[other] == heights[cell] \
				and roof_colour[other] == roof_colour[cell]
		var width := 1
		while same.call(cell + Vector2i(width, 0)):
			width += 1
		var depth := 1
		var grows := true
		while grows:
			for i in width:
				if not same.call(cell + Vector2i(i, depth)):
					grows = false
					break
			if grows:
				depth += 1
		for i in width:
			for j in depth:
				done[cell + Vector2i(i, j)] = true
		var top: float = ground + heights[cell]
		var low := Vector3(cell.x * FAR_CELL, top, cell.y * FAR_CELL)
		var high := Vector3((cell.x + width) * FAR_CELL, top, (cell.y + depth) * FAR_CELL)
		_quad(vertices, normals, colours, Vector3(low.x, top, low.z), Vector3(low.x, top, high.z),
			Vector3(high.x, top, high.z), Vector3(high.x, top, low.z), Vector3.UP, roof_colour[cell])
		# Sides where the neighbour is lower, cell by cell.
		for i in width:
			for j in depth:
				var here: Vector2i = cell + Vector2i(i, j)
				var x0 := here.x * FAR_CELL
				var z0 := here.y * FAR_CELL
				var x1 := x0 + FAR_CELL
				var z1 := z0 + FAR_CELL
				for side in [[Vector2i(-1, 0), Vector3(x0, 0, z1), Vector3(x0, 0, z0), Vector3.LEFT],
						[Vector2i(1, 0), Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3.RIGHT],
						[Vector2i(0, -1), Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3.FORWARD],
						[Vector2i(0, 1), Vector3(x1, 0, z1), Vector3(x0, 0, z1), Vector3.BACK]]:
					var next: Vector2i = here + side[0]
					var bottom: float = ground + heights.get(next, 0.0)
					if bottom >= top:
						continue
					var p: Vector3 = side[1]
					var q: Vector3 = side[2]
					_quad(vertices, normals, colours, Vector3(p.x, bottom, p.z), Vector3(p.x, top, p.z),
						Vector3(q.x, top, q.z), Vector3(q.x, bottom, q.z), side[3], wall_colour[here])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colours
	var indices := PackedInt32Array()
	for i in range(0, vertices.size(), 4):
		indices.append_array([i, i + 1, i + 2, i, i + 2, i + 3])
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	mesh.surface_set_material(0, material)
	var far := MeshInstance3D.new()
	far.name = "Far stand-in"
	far.mesh = mesh
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	far.set_meta("baked_merge", "far")
	holder.add_child(far)
	far.owner = town
	return far

func _average(sum: Array, fallback: Color) -> Color:
	if sum.is_empty() or sum[1] <= 0.0:
		return fallback
	var colour: Color = sum[0] / sum[1]
	# Quantised, so neighbouring cells of one roof merge into one rectangle.
	return Color(snappedf(colour.r, 1.0 / 24.0), snappedf(colour.g, 1.0 / 24.0), snappedf(colour.b, 1.0 / 24.0))

# A quad a-b-c-d, wound to face `normal` whichever way the corners turn.
func _quad(vertices: PackedVector3Array, normals: PackedVector3Array, colours: PackedColorArray,
		a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3, colour: Color) -> void:
	# Godot's front faces are clockwise seen from the front.
	if (b - a).cross(c - a).dot(normal) > 0.0:
		var swap := b
		b = d
		d = swap
	vertices.append_array([a, b, c, d])
	for i in 4:
		normals.append(normal)
		colours.append(colour)
