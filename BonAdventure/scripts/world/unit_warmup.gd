extends RefCounted
## Material warm-up for building units added after the town is ready (PERF-06, 25 Nov 2026;
## docs/guides/performance/README.md "Late buildings: sculpt cache and material warm-up").
## app.gd _warm_up() draws the start town behind the loading screen so its shaders are compiled
## before play; a unit added later (nearby loading, the tutorial's staged loading, the picker's
## "load then go") compiled each new material on the frame it was first drawn, all at once: on
## the web (WebGL compiles programs slowly) a stall when the building came into view or was
## entered. warm() draws each new pairing of material and vertex layout in the new unit once,
## with one of the unit's own meshes shrunk far below a pixel just in front of the camera,
## PER_FRAME per frame, so the compiling is spread over frames while the unit is still out of
## sight. The real mesh matters: the driver (ANGLE / Metal on the web) builds a pipeline per
## program and vertex layout, so a stand-in quad warmed only about a third of the stall (native,
## measured 25 Nov). Static pieces merged into MultiMeshes (render_culling.gd) are warmed as
## MultiMeshes (the renderer's instanced variant), the rest as plain meshes. Materials count as
## seen by their shader-shaping settings (_signature()), so a colour or a texture image alone is
## not drawn again.
## app.gd connects it to Main.unit_added, and forget() to Main.unit_removed. A unit freed far away
## (web, 26 Nov 2026) used to take the last user of a shader with it, so its programs were
## compiled again each time it returned (a Chrome profile of a run through town, 9 Dec 2026: link
## stalls of 300-650 ms on coming back to a building). Since 9 Dec 2026 each signature keeps one
## copy of its material (_keepers, textures swapped for a 1x1 stand-in), so its shader and
## programs stay and a returning unit has nothing new to draw. Checks that load main.tscn directly
## do not run it.
## Each material is also drawn a second time "indoors": inside a small ambient fill probe and in
## reach of a small lamp, as in a room (day_night.gd's indoor fill). Those are other shader
## variants: on 6 Dec 2026 (phone lag round 8, docs/evidence/phone-lag-rounds-20261205/NOTES.md)
## a Chrome trace of the ground tour found 57 programs compiled on arriving at the bedroom, the
## mahjong yard and the zoo, about half of them these indoor variants. warm_loaded() does the
## same for the units loaded with the town (they come without unit_added), behind the loading
## screen.
## Since 9 Dec 2026 warm_catalog() then draws the rest of the whole town's shader catalogue
## (tools/shader_catalog.gd, data/shader_catalog.res) on the loading screen too, so a unit that
## arrives later usually finds every variant ready. Variants are told apart by variant(): the
## signature, the vertex layout and plain / MultiMesh / MultiMesh with instance colours (the
## shared finishes of render_culling.gd's static batches).
## VT_WARM_UNITS=0 turns it off (measuring).
const ModularTown := preload("res://scripts/world/modular_town.gd")
## Materials drawn per frame (LOADING_PER_FRAME behind the loading screen). Each is drawn twice
## (plainly and indoors), so 2 keeps the 4 programs a frame of before 6 Dec 2026.
const PER_FRAME := 2
## On the web each program takes Chrome 75-140 ms to link (9 Dec 2026): one material (two
## programs) a frame.
const WEB_PER_FRAME := 1
const LOADING_PER_FRAME := 16
## The catalogue (warm_catalog()): what is drawn and how many per frame behind the loading screen.
const CATALOG := "res://data/shader_catalog.res"
const CATALOG_PER_FRAME := 8
const RenderCulling := preload("res://scripts/world/render_culling.gd")
## The indoor copies are drawn INDOOR_AHEAD metres in front of the camera (still far under a
## pixel), inside a fill probe and a lamp's reach of INDOOR_REACH that does not get back to the
## plain ones. The probe is ready to be used only once drawn: the room is set up PROBE_FRAMES
## before the first copies and kept until the last.
const INDOOR_AHEAD := 1.0
const INDOOR_REACH := 0.3
const PROBE_FRAMES := 4
## Longest side of a drawn mesh and its distance beyond the camera's near plane (metres): well
## under a pixel.
const SIZE := 0.0002
const AHEAD := 0.02

static var on := OS.get_environment("VT_WARM_UNITS") != "0"
## Signatures already drawn (or loaded with the start town and drawn by app.gd's warm-up).
static var _seen := {}
## Signature -> a copy of its material that keeps the shader (and its programs) alive after the
## unit is freed.
static var _keepers := {}
static var _stand_in: Texture2D
static var _signatures := {}
## Unit key -> the signatures its warm() marked seen (forget()).
static var _by_unit := {}
## Class -> names of its stored on/off, mode and resource settings (_signature()).
static var _shaping := {}
## The last warm(): milliseconds spent finding the materials, and how many were drawn (probe).
static var last_scan_ms := 0.0
static var last_count := 0

## Draws unit `key`'s new materials once (await it). Nothing when off or without a camera.
static func warm(game: Node, key: String) -> void:
	if not on or not is_instance_valid(game):
		return
	var started := Time.get_ticks_usec()
	var todo := materials(game, key)
	last_scan_ms = (Time.get_ticks_usec() - started) / 1000.0
	last_count = todo.size()
	await _draw(game, todo, WEB_PER_FRAME if OS.has_feature("web") else PER_FRAME)

## Draws the new materials of every unit loaded with the town (app.gd _warm_up(), behind the
## loading screen; await it).
static func warm_loaded(game: Node) -> void:
	if not on or not is_instance_valid(game):
		return
	var todo: Array = []
	for key in ModularTown.registry():
		todo.append_array(materials(game, key))
	await _draw(game, todo, LOADING_PER_FRAME)

## Every shader on the loading screen (9 Dec 2026, lag fixes 2): draws, after warm_loaded(), each
## variant of the shader catalogue (tools/shader_catalog.gd: the whole town's, data/
## shader_catalog.res) not seen yet, CATALOG_PER_FRAME at a time, and keeps it (_keepers), so a
## building that arrives later finds its shaders ready. Off with VT_WARM_CATALOG=0 or ?skip=catalog.
static func warm_catalog(game: Node) -> void:
	if not on or not is_instance_valid(game) or OS.get_environment("VT_WARM_CATALOG") == "0" \
			or not RenderCulling.not_skipped("catalog") or not ResourceLoader.exists(CATALOG):
		return
	var catalog := load(CATALOG)
	var todo: Array = []
	for entry in catalog.get_meta("entries", []):
		var signature := variant(entry[0], entry[1], entry[2], 0)
		if _seen.has(signature):
			continue
		_seen[signature] = true
		todo.append(entry)
		_keep(signature, entry[0])
	last_count = todo.size()
	await _draw(game, todo, CATALOG_PER_FRAME)

## Draws `todo` ([material, instanced, mesh] entries) `per_frame` at a time, each plainly and
## indoors, just in front of the camera.
static func _draw(game: Node, todo: Array, per_frame: int) -> void:
	if todo.is_empty():
		return
	var tree := game.get_tree()
	var camera := game.get_viewport().get_camera_3d()
	if camera == null:
		return
	var room := _indoors()
	camera.add_child(room)
	room.position = Vector3(0.0, 0.0, -INDOOR_AHEAD)
	for i in PROBE_FRAMES:
		await tree.process_frame
	while not todo.is_empty() and is_instance_valid(camera) and is_instance_valid(room):
		var holder := Node3D.new()
		holder.name = "UnitWarmup"
		camera.add_child(holder)
		holder.position = Vector3(0.0, 0.0, -(camera.near + AHEAD))
		var indoors := Node3D.new()
		room.add_child(indoors)
		for entry in todo.slice(0, per_frame):
			holder.add_child(_drawer(entry[0], entry[1], entry[2]))
			indoors.add_child(_drawer(entry[0], entry[1], entry[2]))
		todo = todo.slice(per_frame)
		# Two frames: the second is drawn with them for sure (app.gd _warm_up()).
		await tree.process_frame
		await tree.process_frame
		holder.queue_free()
		indoors.queue_free()
	if is_instance_valid(room):
		room.queue_free()

## A tiny room: an ambient fill probe like day_night.gd's (it captures nothing) and a lamp
## without shadows, both reaching only what is drawn at its centre.
## The probe needs its own reflection-atlas slot (project.godot reflection_count = the two fill
## probes + 1): with only two, it took a fill probe's slot, that probe was never drawn again and
## the home went black on the web (round 13, 9 Dec 2026).
static func _indoors() -> Node3D:
	var room := Node3D.new()
	room.name = "UnitWarmupIndoors"
	var probe := ReflectionProbe.new()
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.cull_mask = 0
	probe.intensity = 0.0
	probe.blend_distance = 0.0
	probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	probe.size = Vector3.ONE * INDOOR_REACH
	room.add_child(probe)
	var lamp := OmniLight3D.new()
	lamp.omni_range = INDOOR_REACH
	lamp.light_energy = 0.01
	lamp.shadow_enabled = false
	room.add_child(lamp)
	return room

## [material, instanced, mesh] for each material and vertex layout of unit `key` not seen yet;
## marks them seen.
static func materials(game: Node, key: String) -> Array:
	var town: Node = game.get("apartment")
	var registry: Dictionary = ModularTown.registry()
	if town == null or not registry.has(key):
		return []
	var nodes: Array = []
	for path in registry[key].parts:
		var part := town.get_node_or_null(NodePath(path))
		if part != null:
			nodes.append(part)
			nodes.append_array(part.find_children("*", "GeometryInstance3D", true, false))
	var batches := town.get_node_or_null("StaticRenderBatches/Unit_" + key)
	if batches != null:
		nodes.append_array(batches.find_children("*", "MultiMeshInstance3D", true, false))
	var todo: Array = []
	var marked: Array = _by_unit.get(key, [])
	_by_unit[key] = marked
	for node in nodes:
		if node is MultiMeshInstance3D:
			var multimesh := (node as MultiMeshInstance3D).multimesh
			if multimesh == null or multimesh.mesh == null:
				continue
			for surface in multimesh.mesh.get_surface_count():
				var material: Material = node.material_override if node.material_override != null else multimesh.mesh.surface_get_material(surface)
				_add(todo, material, 2 if multimesh.use_colors else 1, multimesh.mesh, surface, marked)
		elif node is MeshInstance3D and (node as MeshInstance3D).mesh != null and not node.has_meta("render_batched"):
			var mesh_node := node as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				_add(todo, mesh_node.get_active_material(surface), 0, mesh_node.mesh, surface, marked)
				_add(todo, mesh_node.material_overlay, 0, mesh_node.mesh, surface, marked)
	return todo

## Unit `key` was freed: the per-material cache (keyed by instance ids that may be reused) starts
## over. Its signatures stay seen: their keepers hold the shaders (only one without a keeper is
## new again).
static func forget(key: String) -> void:
	for signature in _by_unit.get(key, []):
		if not _keepers.has(signature):
			_seen.erase(signature)
	_by_unit.erase(key)
	_signatures.clear()

## `instanced`: 0 a plain mesh, 1 a MultiMesh, 2 a MultiMesh with instance colours (the shared
## finishes of render_culling.gd _batch_tint(), since 9 Dec 2026).
static func _add(todo: Array, material: Material, instanced: int, mesh: Mesh, surface: int, marked: Array) -> void:
	if material == null:
		return
	var signature := variant(material, instanced, mesh, surface)
	if _seen.has(signature):
		return
	_seen[signature] = true
	marked.append(signature)
	todo.append([material, instanced, mesh])
	_keep(signature, material)

## A material's signature with its vertex layout (an ArrayMesh's surface format, a primitive
## mesh's class) and how it is drawn (`instanced`, as in _add()).
static func variant(material: Material, instanced: int, mesh: Mesh, surface: int) -> String:
	var layout: String = str(mesh.surface_get_format(surface)) if mesh is ArrayMesh else mesh.get_class()
	return _signature(material) + "|" + layout + ["", "|multimesh", "|multimesh colours"][instanced]

## Keeps a copy of `material` for `signature` (_keepers): the same shader-shaping settings, with
## each texture swapped for a shared 1x1 stand-in so the freed unit's images are not held.
static func _keep(signature: String, material: Material) -> void:
	if _keepers.has(signature):
		return
	if material is ShaderMaterial:
		# The program belongs to the Shader resource: keeping it is enough.
		_keepers[signature] = (material as ShaderMaterial).shader
		return
	if _stand_in == null:
		var image := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		image.fill(Color.WHITE)
		_stand_in = ImageTexture.create_from_image(image)
	var keeper := material.duplicate()
	for property in keeper.get_property_list():
		if property.type == TYPE_OBJECT and (property.usage & PROPERTY_USAGE_STORAGE) != 0 \
				and keeper.get(property.name) is Texture2D:
			keeper.set(property.name, _stand_in)
	if material.next_pass != null:
		var next_signature := _signature(material.next_pass)
		_keep(next_signature, material.next_pass)
		keeper.next_pass = _keepers[next_signature] if _keepers[next_signature] is Material else null
	_keepers[signature] = keeper

## What decides the shader a material compiles to: its class and its on/off and mode settings and
## which texture slots are filled (not colours, numbers or the images), plus its next pass; for
## a ShaderMaterial, its Shader.
static func _signature(material: Material) -> String:
	var id := material.get_instance_id()
	if _signatures.has(id):
		return _signatures[id]
	var signature: String
	if material is ShaderMaterial:
		var shader := (material as ShaderMaterial).shader
		signature = "shader %d" % (shader.get_instance_id() if shader != null else 0)
	else:
		var type := material.get_class()
		if not _shaping.has(type):
			var names := PackedStringArray()
			for property in material.get_property_list():
				if (property.usage & PROPERTY_USAGE_STORAGE) != 0 and property.name != "next_pass" \
						and property.type in [TYPE_BOOL, TYPE_INT, TYPE_OBJECT]:
					names.append(property.name)
			_shaping[type] = names
		var parts := PackedStringArray([type])
		for name in _shaping[type]:
			var value: Variant = material.get(name)
			parts.append(("1" if value != null else "0") if value is Object or value == null else str(value))
		signature = "|".join(parts)
	if material.next_pass != null:
		signature += " > " + _signature(material.next_pass)
	_signatures[id] = signature
	return signature

## `mesh` shrunk to SIZE and centred, drawn with `material` (every surface), as a MultiMesh of one
## when `instanced` (with an instance colour when 2).
static func _drawer(material: Material, instanced: int, mesh: Mesh) -> GeometryInstance3D:
	var box := mesh.get_aabb()
	var shrink := SIZE / maxf(box.get_longest_axis_size(), 0.0001)
	var pose := Transform3D(Basis.from_scale(Vector3.ONE * shrink), -box.get_center() * shrink)
	var drawer: GeometryInstance3D
	if instanced > 0:
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.use_colors = instanced == 2
		multimesh.mesh = mesh
		multimesh.instance_count = 1
		multimesh.set_instance_transform(0, pose)
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = multimesh
		drawer = batch
	else:
		var single := MeshInstance3D.new()
		single.mesh = mesh
		single.transform = pose
		drawer = single
	drawer.material_override = material
	drawer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return drawer
