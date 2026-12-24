extends RefCounted
## Sculpt cache and shared character shaders (6 Nov 2026, docs/guides/MODULAR_TOWN.md boot timing).
##
## Every plush character sculpts its meshes in GDScript in _ready, and every costume measures
## its wearer's body and builds its garments (together about 2.3 s for the restaurant and
## police staff plus the player's nine characters). The result only depends on the scripts,
## the character's own variables and its pose, so it is kept in user://sculpt_cache/ and
## reused on the next launch:
##   build(sculpt)   pig_art_variants.gd / plush_sculpt.gd _ready: the body meshes
##   dress(costume)  plush_costume.gd _ready: the garments plus the wearer parts the costume
##                   hid or reshaped; only when every wearer mesh is still exactly what the
##                   cache built (a suspect's random hair, say, is built normally instead)
## A restored character or costume also gets back the script variables its build set (the
## costume's body measurements, BonBon's colours), so it behaves exactly like a built one.
## Keys hash the source of the whole script chain (and the outfit data), every script
## variable, and the transforms of the parts, so an edit simply builds and caches again.
## Older entries of an edited script are deleted. Never used in the editor; VT_SCULPT_CACHE=0
## turns the files off. Exported builds (the web) read the script hashes from a list the export
## writes, since their scripts carry no source (PERF-03, 25 Nov 2026; _exported_hashes()).
##
## Shared meshes (17 Nov 2026, WebGL context loss, docs/guides/performance/README.md "GPU memory
## on the web"): characters and costumes with the same key get the same mesh and material
## resources in memory (the first one built or loaded, kept in _shared), so the GPU holds one
## copy (two beagles, ten pizza staff in one shirt). Safe because nothing edits a character's
## meshes or materials after its build: plush_life.gd blinks by node transform, costumes
## hide parts by `visible` and reshape them into NEW meshes (plush_costume.gd _reshape), the
## player's aura is a node overlay (bonbon_effects.gd). Code that changes a built character's
## mesh or material in place must give it its own copy first. Script variables are copied per
## character. An entry is dropped once no character (for a costume entry: no costume) that
## used it is left, so suspects with random shirts or outfits tried on in the fitting room do
## not pile up for the session. Works without the files too (checks run with VT_SCULPT_CACHE=0); not in the
## editor; VT_MESH_SHARE=0 turns it off (measuring).
##
## Shaders: each character used to make its own Shader objects with identical code, and every
## copy is compiled on the first frame (about 0.9 s). shared_shader() keeps one per code.
const SantaHat := preload("res://scripts/characters/santa_hat.gd")
const FOLDER := "user://sculpt_cache/"
## Part of every key: raise it when the stored layout changes, so old entries are not read.
const FORMAT := "5"
const COSTUME_DATA := "res://data/plush_costumes.json"
## What a build may change on a mesh part; only the changed ones are stored and restored.
const FIELDS := ["mesh", "transform", "cast_shadow", "visible"]
## Script hashes of an exported build (_exported_hashes()), and the folder they are made for.
const HASHES := "res://sculpt_hashes.json"
const CHARACTER_SCRIPTS := "res://scripts/characters/"
static var _exported: Variant = null
static var _shaders := {}
static var _source_hashes := {}
## Characters whose current meshes all came through here: instance id -> {key, meshes}.
static var _built := {}
## Key -> the entry every character with that key restores from (sharing() only).
static var _shared := {}
## Key -> WeakRefs of the characters (costumes) using that entry.
static var _users := {}
## Far characters without meshes (strip()): instance id -> {node path -> mesh file}.
static var _stripped := {}
## Mesh instance id -> [WeakRef of the mesh, its file in STRIP_FOLDER] (saved once, shared).
static var _mesh_files := {}
## Mesh file -> WeakRef of the mesh loaded from it, so characters that shared a mesh share it again.
static var _file_meshes := {}
static var _next_file := 0
## Where strip() keeps the meshes of far characters natively; emptied at the first strip of a
## launch. On the web they go to strip_folder()'s MEMFS folder instead (1 Dec 2026).
const STRIP_FOLDER := "user://far_meshes/"
## The web's folder: outside /userfs, so the files are never copied to IndexedDB and never restored
## into the page at the next start (docs/evidence/page-memory-20261201).
const WEB_STRIP_FOLDER := "/tmp/far_meshes/"

## Off in the editor, and with the environment variable VT_SCULPT_CACHE=0 (always build); on the
## web only where the browser keeps user:// (IndexedDB), else every write is wasted.
static func enabled() -> bool:
	return not Engine.is_editor_hint() and OS.get_environment("VT_SCULPT_CACHE") != "0" \
		and (not OS.has_feature("web") or OS.is_userfs_persistent())

## Characters with the same key share meshes in memory (see the header); off in the editor.
static func sharing() -> bool:
	return not Engine.is_editor_hint() and OS.get_environment("VT_MESH_SHARE") != "0"

static func shared_shader(code: String) -> Shader:
	if not _shaders.has(code):
		var shader := Shader.new()
		shader.code = code
		_shaders[code] = shader
	return _shaders[code]

## Builds `sculpt` (its _build()) or restores its meshes from the cache.
static func build(sculpt: Node3D) -> void:
	SantaHat.refit(sculpt)
	if not enabled() and not sharing():
		sculpt.call("_build")
		return
	var key := _sculpt_key(sculpt)
	_finish(sculpt, null, key, func() -> void: sculpt.call("_build"))

## Builds `costume` (its _build()) or restores its pieces and wearer changes from the cache.
static func dress(costume: Node3D) -> void:
	var wearer := costume.get_parent() as Node3D
	_refit_hat(wearer)
	if (not enabled() and not sharing()) or wearer == null:
		costume.call("_build")
		return
	var key := _costume_key(costume, wearer)
	_finish(wearer, costume, key, func() -> void: costume.call("_build"))

## Dressed bare-headed: the winter town's hat comes off first and goes on again after (santa_hat.gd).
static func _refit_hat(wearer: Node3D) -> void:
	if wearer != null and SantaHat.wears(wearer):
		unstrip(wearer)
	if wearer != null:
		SantaHat.refit(wearer)

static func _finish(root: Node3D, costume: Node3D, key: String, make: Callable) -> void:
	if _stripped.has(root.get_instance_id()):
		unstrip(root)
	_drop_unused()
	if key != "" and not lods_on():
		key += "-nolod"
	if key == "" or not _restore(root, costume, key):
		var before := _parts(root, costume)
		make.call()
		_add_lods(root)
		if key != "":
			_store(root, costume, key, before)
	else:
		_add_lods(root)
	if key != "":
		var meshes := {}
		var parts := _parts(root, costume)
		for path in parts:
			if parts[path][0] != null:
				meshes[path] = parts[path][0]
		_built[root.get_instance_id()] = {"key": key, "meshes": meshes}
		if _shared.has(key):
			if not _users.has(key):
				_users[key] = []
			_users[key].append(weakref(costume if costume != null else root))
	else:
		_built.erase(root.get_instance_id())

## Mesh detail levels (5 Dec 2026, phone lag round 5, docs/evidence/phone-lag-rounds-20261205):
## plush characters were about 0.2 M of the 0.5 M triangles drawn in the street. Each sculpted
## mesh of at least LOD_MIN_TRIANGLES gets the engine's automatic detail levels (ImporterMesh
## generate_lods(), the same simplifier as clay_rig.gd), so a character a few metres away draws a
## lighter version chosen by its size on the screen (the viewport's mesh_lod_threshold; 0 = always
## full detail). Same draws, fewer triangles. Done before _store(), so cached entries keep the
## levels (FORMAT "5"); a mesh already processed (shared, restored) is reused, not simplified again.
const LOD_MIN_TRIANGLES := 2000
## The detail level kept: the first with at most 15 % of the triangles (one level: each level costs
## memory, and the phone ran out at the high flight with all of them, 6 Dec 2026).
const LOD_SHARES := [0.15]
## Source mesh instance id -> WeakRef of its mesh with detail levels (or itself when too small).
static var _lodded := {}

static func _add_lods(root: Node3D) -> void:
	if Engine.is_editor_hint() or not lods_on():
		return
	for node: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if node.mesh is ArrayMesh and node.skin == null:
			node.mesh = _with_lods(node.mesh as ArrayMesh)

static func _with_lods(mesh: ArrayMesh) -> ArrayMesh:
	if mesh.has_meta("lods"):
		return mesh
	var id := mesh.get_instance_id()
	var done: Variant = _lodded[id].get_ref() if _lodded.has(id) else null
	if done != null:
		return done
	_lodded[id] = weakref(mesh)
	if mesh.get_blend_shape_count() > 0:
		return mesh
	var importer := ImporterMesh.new()
	var triangles := 0
	for surface in mesh.get_surface_count():
		if mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
			return mesh
		var arrays := mesh.surface_get_arrays(surface)
		for custom in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3, Mesh.ARRAY_BONES]:
			if arrays[custom] != null:
				return mesh
		if arrays[Mesh.ARRAY_INDEX] == null:
			var tool := SurfaceTool.new()
			tool.create_from_arrays(arrays)
			tool.index()
			arrays = tool.commit_to_arrays()
		triangles += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		importer.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, mesh.surface_get_material(surface), mesh.surface_get_name(surface))
	if triangles < LOD_MIN_TRIANGLES:
		return mesh
	importer.generate_lods(25.0, 60.0, [])
	# Only LOD_SHARES of the levels the simplifier makes (6 Dec 2026, round 5 crashed the phone at the
	# high flight: all levels added ~60-90 MB of GPU memory and grew the cache 74 -> 102 MB).
	# Dropping a level only means a finer one is drawn there, never a coarser one.
	var out := ArrayMesh.new()
	for surface in importer.get_surface_count():
		var arrays := importer.get_surface_arrays(surface)
		var full := (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
		var lods := {}
		for share in LOD_SHARES:
			for level in importer.get_surface_lod_count(surface):
				var indices := importer.get_surface_lod_indices(surface, level)
				if indices.size() <= full * share:
					if not lods.values().has(indices):
						lods[importer.get_surface_lod_size(surface, level)] = indices
					break
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lods)
		out.surface_set_material(surface, importer.get_surface_material(surface))
		out.surface_set_name(surface, importer.get_surface_name(surface))
	out.set_meta("lods", true)
	for key in mesh.get_meta_list():
		out.set_meta(key, mesh.get_meta(key))
	_lodded[id] = weakref(out)
	lod_triangles += triangles
	return out

## Whether plush meshes get detail levels: off with VT_MESH_LOD=0 natively or ?lod=0 on the web
## (6 Dec 2026, flight crash test: the phone reloaded the page in the 100 m flight with them).
## Cache entries made without them get their own keys ("-nolod"), so neither reads the other's.
static var _lods_on: Variant = null

static func lods_on() -> bool:
	if _lods_on == null:
		_lods_on = OS.get_environment("VT_MESH_LOD") != "0"
		if OS.has_feature("web"):
			_lods_on = str(JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('lod') || ''", true)) != "0"
	return _lods_on

## Triangles given detail levels this launch (the speed test prints it).
static var lod_triangles := 0

## Forgets the characters that were freed (a building unit freed while far, Main.remove_unit(),
## 26 Nov 2026) and the shared entries nobody uses any more, so their meshes can be freed.
static func forget_freed() -> void:
	for id in _built.keys():
		if not is_instance_id_valid(id):
			_built.erase(id)
	for id in _stripped.keys():
		if not is_instance_id_valid(id):
			_stripped.erase(id)
	_drop_unused()
	_drop_files()

## Forgets shared entries whose characters (costumes) are all gone, so their meshes can be freed.
static func _drop_unused() -> void:
	for key in _shared.keys():
		var alive: Array = _users.get(key, []).filter(func(user: WeakRef) -> bool: return user.get_ref() != null and not is_stripped(user.get_ref()))
		if alive.is_empty():
			_shared.erase(key)
			_users.erase(key)
		else:
			_users[key] = alive

## Mesh parts of `root` outside `skip`: path -> FIELDS values.
static func _parts(root: Node3D, skip: Node) -> Dictionary:
	var parts := {}
	for node in root.find_children("*", "MeshInstance3D", true, false):
		if skip != null and (node == skip or skip.is_ancestor_of(node)):
			continue
		parts[String(root.get_path_to(node))] = [node.mesh, node.transform, node.cast_shadow, node.visible]
	return parts

static func _source_hash(script: Script) -> String:
	if not _source_hashes.has(script):
		var hash := source_hash_of(script)
		if hash == "":
			hash = str(_exported_hashes().get(script.resource_path, ""))
		_source_hashes[script] = hash
	return _source_hashes[script]

## Hash of the source of `script` and its base scripts; "" when a level has no source (an
## exported build packs scripts as tokens: _exported_hashes()).
static func source_hash_of(script: Script) -> String:
	var sources := ""
	var level := script
	while level != null:
		if level.source_code == "":
			return ""
		sources += level.resource_path + "\n" + level.source_code
		level = level.get_base_script()
	return (FORMAT + sources).sha256_text().substr(0, 16)

## Exported builds (the web, PERF-03, 25 Nov 2026): the pack keeps scripts as tokens without
## their source, so the cache had no key there and every launch and late building sculpted
## again. The export writes source_hash_of() for each script in CHARACTER_SCRIPTS into HASHES
## (addons/web_export/sculpt_hashes.gd), computed from the same sources it packs.
static func _exported_hashes() -> Dictionary:
	if _exported == null:
		_exported = {}
		if FileAccess.file_exists(HASHES):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(HASHES))
			if parsed is Dictionary:
				_exported = parsed
	return _exported

## Script variables of `node` as text; "" when one cannot be compared (a callback set
## from outside before the build).
static func _variables(node: Node, state: PackedStringArray) -> bool:
	for property in node.get_property_list():
		if (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		var value: Variant = node.get(property.name)
		if value is Callable:
			if (value as Callable).is_valid():
				return false
			continue
		if value is Object:
			continue
		state.append(property.name + "=" + var_to_str(value))
	return true

static func _sculpt_key(sculpt: Node3D) -> String:
	var script: Script = sculpt.get_script()
	var source := _source_hash(script)
	var state := PackedStringArray([Engine.get_version_info().string])
	if source == "" or not _variables(sculpt, state):
		return ""
	for node in sculpt.find_children("*", "MeshInstance3D", true, false):
		state.append(String(sculpt.get_path_to(node)) + " " + var_to_str(node.transform))
	return script.resource_path.get_file().get_basename() + "-" + source + "-" + "\n".join(state).sha256_text().substr(0, 16)

static func _costume_key(costume: Node3D, wearer: Node3D) -> String:
	var entry: Dictionary = _built.get(wearer.get_instance_id(), {})
	var source := _source_hash(costume.get_script())
	if entry.is_empty() or source == "":
		return ""
	# The wearer must still be exactly what the cache built (and later costumes reshaped).
	var meshes: Dictionary = entry.meshes
	var parts := _parts(wearer, costume)
	var count := 0
	for path in parts:
		if parts[path][0] == null:
			continue
		count += 1
		if meshes.get(path) != parts[path][0]:
			return ""
	if count != meshes.size():
		return ""
	source = (source + FileAccess.get_file_as_string(COSTUME_DATA)).sha256_text().substr(0, 16)
	var state := PackedStringArray([entry.key, var_to_str(costume.transform)])
	if not _variables(costume, state):
		return ""
	for node in wearer.find_children("*", "Node3D", true, false):
		if node == costume or costume.is_ancestor_of(node):
			continue
		state.append(String(wearer.get_path_to(node)) + " " + var_to_str(node.transform) + " " + str(node.visible))
	return "plush_costume-" + source + "-" + "\n".join(state).sha256_text().substr(0, 16)

static func _restore(root: Node3D, costume: Node3D, key: String) -> bool:
	var saved: Resource = _shared.get(key) if sharing() else null
	if saved == null:
		var path := FOLDER + key + ".res"
		if not enabled() or not FileAccess.file_exists(path):
			return false
		# Fresh copies from the file (shared below only when sharing() is on).
		saved = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE_DEEP)
		if saved == null or not saved.has_meta("parts"):
			return false
		if sharing():
			_shared[key] = saved
	var parts: Dictionary = saved.get_meta("parts")
	for node_path in parts:
		if not root.get_node_or_null(NodePath(node_path)) is MeshInstance3D or not parts[node_path] is Dictionary:
			return false
	if costume != null and not saved.get_meta("pieces") is PackedScene:
		return false
	if not saved.get_meta("state") is Dictionary:
		return false
	for node_path in parts:
		var node := root.get_node(NodePath(node_path)) as MeshInstance3D
		var part: Dictionary = parts[node_path]
		for field in part:
			node.set(field, part[field])
		_share_shaders(node)
	if costume != null:
		var holder: Node = (saved.get_meta("pieces") as PackedScene).instantiate()
		for piece in holder.get_children():
			holder.remove_child(piece)
			# Built pieces have no owner: drop the holder's, like a fresh build.
			for part in [piece] + piece.find_children("*", "", true, false):
				part.owner = null
			costume.add_child(piece)
			_share_shaders(piece)
		holder.free()
	_set_state(costume if costume != null else root, root, saved.get_meta("state"))
	return true

static func _store(root: Node3D, costume: Node3D, key: String, before: Dictionary) -> void:
	var state := _get_state(costume if costume != null else root, root)
	if state.is_empty():
		return
	# Only what the build changed: e.g. a tail the town hid stays hidden, whichever character
	# the entry was stored from.
	var parts := {}
	var after := _parts(root, costume)
	for node_path in after:
		var was: Array = before.get(node_path, [null, null, null, null])
		var part := {}
		for i in FIELDS.size():
			if after[node_path][i] != was[i]:
				part[FIELDS[i]] = after[node_path][i]
		if not part.is_empty():
			parts[node_path] = part
	var saved := Resource.new()
	saved.set_meta("parts", parts)
	saved.set_meta("state", state)
	# The pieces are packed from duplicates of this costume's nodes, which keep its meshes: the
	# next wearer with this key instantiates the same ones.
	if costume != null:
		var holder := Node3D.new()
		for piece in costume.get_children():
			holder.add_child(piece.duplicate())
		for node in holder.find_children("*", "", true, false):
			node.owner = holder
		var packed := PackedScene.new()
		var error := packed.pack(holder)
		holder.free()
		if error != OK:
			return
		saved.set_meta("pieces", packed)
	if sharing():
		_shared[key] = saved
	if not enabled():
		return
	DirAccess.make_dir_recursive_absolute(FOLDER)
	# Entries made from an older version of the same script are stale.
	var current := key.substr(0, key.rfind("-") + 1)
	var family := key.substr(0, key.find("-") + 1)
	for file in DirAccess.get_files_at(FOLDER):
		if file.begins_with(family) and not file.begins_with(current):
			DirAccess.remove_absolute(FOLDER + file)
	ResourceSaver.save(saved, FOLDER + key + ".res", ResourceSaver.FLAG_COMPRESS)

## Script variables of `node` after its build: {vars, calls, nodes}; {} when one cannot be
## kept (a lambda, a callback or node from elsewhere). Shaders are made again on demand.
static func _get_state(node: Node, wearer: Node) -> Dictionary:
	var vars := {}
	var calls := {}
	var nodes := {}
	for property in node.get_property_list():
		if (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		var value: Variant = node.get(property.name)
		if value is Callable:
			var callback := value as Callable
			if not callback.is_valid():
				continue
			if callback.is_custom() or callback.get_object() != node:
				return {}
			calls[property.name] = callback.get_method()
		elif value is Shader:
			continue
		elif value is Node:
			if value != node and value != wearer:
				return {}
			nodes[property.name] = "self" if value == node else "wearer"
		elif not _storable(value):
			return {}
		else:
			vars[property.name] = value
	return {"vars": vars, "calls": calls, "nodes": nodes}

static func _storable(value: Variant) -> bool:
	if value is Object:
		return value is Resource
	if value is Array:
		return (value as Array).all(func(item: Variant) -> bool: return _storable(item))
	if value is Dictionary:
		return (value as Dictionary).keys().all(func(item: Variant) -> bool: return _storable(item)) and (value as Dictionary).values().all(func(item: Variant) -> bool: return _storable(item))
	return true

static func _set_state(node: Node, wearer: Node, state: Dictionary) -> void:
	for name in state.get("vars", {}):
		var value: Variant = state.vars[name]
		# Each character gets its own arrays and dictionaries (an entry may be shared).
		if value is Array or value is Dictionary:
			value = value.duplicate(true)
		var current: Variant = node.get(name)
		# A typed array (the sculpt's _body_profile) comes back untyped, and set() would
		# silently keep the old value: convert it into the variable's own type.
		if current is Array and (current as Array).is_typed() and value is Array:
			var typed: Array = (current as Array).duplicate()
			typed.assign(value)
			value = typed
		node.set(name, value)
	for name in state.get("calls", {}):
		node.set(name, Callable(node, state.calls[name]))
	for name in state.get("nodes", {}):
		node.set(name, node if state.nodes[name] == "self" else wearer)

## Points loaded materials at the shared shaders and drops the cache file's resource paths.
static func _share_shaders(node: Node) -> void:
	for mesh_node in [node] + node.find_children("*", "GeometryInstance3D", true, false):
		var materials: Array = []
		if mesh_node is GeometryInstance3D and mesh_node.material_override != null:
			materials.append(mesh_node.material_override)
		if mesh_node is MeshInstance3D and mesh_node.mesh != null:
			# Loaded parts must look generated: the town bake strips them, never links the cache.
			mesh_node.mesh.resource_path = ""
			for surface in mesh_node.mesh.get_surface_count():
				materials.append(mesh_node.mesh.surface_get_material(surface))
		for material in materials:
			while material != null:
				material.resource_path = ""
				if material is ShaderMaterial and (material as ShaderMaterial).shader != null:
					(material as ShaderMaterial).shader = shared_shader((material as ShaderMaterial).shader.code)
				material = material.next_pass


# --- Far characters (26 Nov 2026, option C of docs/guides/performance/README.md "Load only nearby
# buildings on phones"; driven by far_plush_meshes.gd on the web) ------------------------------
## A character far away gives up its meshes: each distinct mesh is saved once to STRIP_FOLDER
## and every reference here lets go (its record in _built, and a shared entry once none of its
## users keeps meshes), so the GPU and the page's memory can drop them. Its nodes, scripts,
## collision and costume nodes all stay. unstrip() loads them back (shared again) before it is
## seen. Only characters that came through build() (a key) are stripped; with a costume, the
## garments go too. A new build() or dress() of a stripped character unstrips it first.

static func is_stripped(node: Object) -> bool:
	if node == null or not node is Node:
		return false
	if _stripped.has(node.get_instance_id()):
		return true
	var parent: Node = (node as Node).get_parent()
	return parent != null and _stripped.has(parent.get_instance_id())

## The characters build() made (meshes kept here), for far_plush_meshes.gd.
static func built_characters() -> Array:
	var found: Array = []
	for id in _built.keys():
		if is_instance_id_valid(id):
			found.append(instance_from_id(id))
	for id in _stripped.keys():
		if is_instance_id_valid(id) and not _built.has(id):
			found.append(instance_from_id(id))
	return found

## What the cache knows `root` was built as ({key, meshes}; {} when unknown). A costume keeps it
## before it reshapes its wearer and puts it back as it takes the changes off
## (plush_costume.gd undress()), so the next costume's key matches the bare sculpt again.
static func built_entry(root: Node3D) -> Dictionary:
	return _built.get(root.get_instance_id(), {}).duplicate()

static func set_built_entry(root: Node3D, entry: Dictionary) -> void:
	_refit_hat(root)
	if entry.is_empty():
		_built.erase(root.get_instance_id())
	else:
		_built[root.get_instance_id()] = entry.duplicate()

## Drops `root`'s meshes (see above). False when there is nothing to drop or a mesh cannot be saved.
static func strip(root: Node3D) -> bool:
	var id := root.get_instance_id()
	if _stripped.has(id):
		return false
	_open_folder()
	var files := {}
	var nodes: Array = root.find_children("*", "MeshInstance3D", true, false)
	for node: MeshInstance3D in nodes:
		if node.mesh == null:
			continue
		var file := _file_of(node.mesh)
		if file == "":
			return false
		files[String(root.get_path_to(node))] = file
	if files.is_empty():
		return false
	for path in files:
		(root.get_node(NodePath(path)) as MeshInstance3D).mesh = null
	_stripped[id] = files
	if _built.has(id):
		_built[id].meshes = {}
	_drop_unused()
	_drop_files()
	return true

## strip() and unstrip() a mesh at a time (24 Dec 2026, docs/evidence/speed-2-20261224: a whole
## character in one frame took 25 to 48 ms while walking); far_plush_meshes.gd calls them.
## Saves one mesh of `root` that strip() will need; false when none is left to save, so strip() is quick now.
static func save_next(root: Node3D) -> bool:
	if _stripped.has(root.get_instance_id()):
		return false
	_open_folder()
	for node: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if node.mesh == null or _saved_file(node.mesh) != "":
			continue
		# A mesh that cannot be saved: strip() finds that out and gives up on the character.
		return _file_of(node.mesh) != ""
	return false

## Loads one mesh that unstrip() will need and holds it in `ready` (file -> mesh); false when all are there.
static func load_next(root: Node3D, ready: Dictionary) -> bool:
	for file: String in _stripped.get(root.get_instance_id(), {}).values():
		if not ready.has(file):
			# null (it cannot be loaded) is remembered too: unstrip() leaves that piece out, as before.
			ready[file] = _mesh_from(file)
			return true
	return false

## The folder strip() saves to (see STRIP_FOLDER).
static func strip_folder() -> String:
	return WEB_STRIP_FOLDER if OS.has_feature("web") else STRIP_FOLDER

## Deletes the saved meshes nobody can need again (1 Dec 2026): the mesh is gone from memory (so
## no character can strip it again) and no stripped character loads it back. Without this the
## folder grew all session: every unit freed and loaded again, every rebuilt character, saved new
## files and kept the old ones (182 MB after one walk across town).
static func _drop_files() -> void:
	var needed := {}
	for id in _stripped:
		for file in _stripped[id].values():
			needed[file] = true
	for file in _file_meshes.keys():
		if (_file_meshes[file] as WeakRef).get_ref() == null and not needed.has(file):
			DirAccess.remove_absolute(file)
			_file_meshes.erase(file)
	for mesh_id in _mesh_files.keys():
		if (_mesh_files[mesh_id][0] as WeakRef).get_ref() == null:
			_mesh_files.erase(mesh_id)

## Gives `root` its meshes back (loaded once per file, shared between characters).
static func unstrip(root: Node3D) -> bool:
	var id := root.get_instance_id()
	if not _stripped.has(id):
		return false
	var files: Dictionary = _stripped[id]
	_stripped.erase(id)
	var meshes := {}
	for path in files:
		var node := root.get_node_or_null(NodePath(path)) as MeshInstance3D
		if node == null:
			continue
		var mesh := _mesh_from(files[path])
		if mesh == null:
			continue
		node.mesh = mesh
		meshes[path] = mesh
	if _built.has(id):
		_built[id].meshes = meshes
	return true

## STRIP_FOLDER file holding `mesh` (saved on first use); "" when it cannot be saved.
static func _file_of(mesh: Mesh) -> String:
	var known := _saved_file(mesh)
	if known != "":
		return known
	var file := strip_folder() + str(_next_file) + ".res"
	_next_file += 1
	if ResourceSaver.save(mesh, file, ResourceSaver.FLAG_COMPRESS) != OK:
		return ""
	_mesh_files[mesh.get_instance_id()] = [weakref(mesh), file]
	_file_meshes[file] = weakref(mesh)
	return file

## The file `mesh` is saved in already, or "".
static func _saved_file(mesh: Mesh) -> String:
	var known: Array = _mesh_files.get(mesh.get_instance_id(), [])
	return known[1] if not known.is_empty() and (known[0] as WeakRef).get_ref() == mesh else ""

## Empties and makes the strip folder, once per launch.
static func _open_folder() -> void:
	if _next_file != 0:
		return
	_next_file = 1
	# Also the old web folder in user://, from builds before 1 Dec 2026 (kept in IndexedDB).
	for folder in [STRIP_FOLDER, strip_folder()]:
		if DirAccess.dir_exists_absolute(folder):
			for file in DirAccess.get_files_at(folder):
				DirAccess.remove_absolute(folder + file)
	DirAccess.make_dir_recursive_absolute(strip_folder())

static func _mesh_from(file: String) -> Mesh:
	var alive: Mesh = (_file_meshes[file] as WeakRef).get_ref() if _file_meshes.has(file) else null
	if alive != null:
		return alive
	var mesh := ResourceLoader.load(file, "", ResourceLoader.CACHE_MODE_IGNORE_DEEP) as Mesh
	if mesh == null:
		return null
	mesh.resource_path = ""
	for surface in mesh.get_surface_count():
		var material := mesh.surface_get_material(surface)
		while material != null:
			material.resource_path = ""
			if material is ShaderMaterial and (material as ShaderMaterial).shader != null:
				(material as ShaderMaterial).shader = shared_shader((material as ShaderMaterial).shader.code)
			material = material.next_pass
	_mesh_files[mesh.get_instance_id()] = [weakref(mesh), file]
	_file_meshes[file] = weakref(mesh)
	return mesh
