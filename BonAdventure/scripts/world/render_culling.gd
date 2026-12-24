extends RefCounted
## Runtime render-cost trim, applied once after the world is built and batched.
## - Web build: 3D at CSS pixel size on high-density screens (apply_web_3d_scale).
## - No sun shadows (one graphics setting since 23 Nov 2026, below).
## - Script-built spheres/cylinders drop Godot's 64-segment default to a budget
##   scaled by their world radius.
## - Small static props (largest AABB side under SMALL_PROP_SIZE) stop casting sun
##   shadows and are hidden beyond SMALL_PROP_RANGE metres; other props under
##   RANGED_MAX_SIZE are hidden once they shrink below ~1/SIZE_RANGE_RATIO radians.
## - Building shell (25 Nov 2026, user: "the house looks broken" from the street): a 1-3 m piece
##   in a building root that faces the outdoors (_faces_outdoors(): the wall under a window, the
##   glazing, mullions, sills, an outside door) is not indoor clutter, so it gets no MID_PROP_RANGE
##   and stays to the view distance. Before, those hid beyond 31.5 m and the windows looked like
##   holes down to the floor.
## - Vehicles, animals, characters and other moving objects are sized as a whole:
##   their silhouette parts hide under ~1/OBJECT_RANGE_RATIO radians, small details
##   sooner; plush characters beyond PLUSH_RANGE (they live indoors).
## - Closed-door buildings (15 Dec 2026, user) skip those size ranges when they load: the whole
##   inside shows to shell_range() (_show_whole_inside()).
## - Remaining static meshes are merged into MultiMeshes per cell/material/settings;
##   boxes, spheres and straight cylinders are normalised to shared unit meshes,
##   and only pieces lit by the same local lights (at most the per-object limit)
##   share a batch. The renderer's per-frame light cap (32 of 124 lights) already
##   drops some interior lights; merging can change which ones, see the docs.
## - One graphics setting (user, 23 Nov 2026: one consistent look that works on a phone; the
##   Low / High choice of 14 Nov 2026 and everything only High used were removed). apply_view()
##   at startup: no sun shadows, a VIEW_DISTANCE camera far with depth fog hiding the cut
##   (day_night.gd set_view_distance(); flying raises it with height, vehicle_controls.gd
##   update_flight_view()), the short visibility ranges above (up to SHORT_RANGE) times
##   RANGE_SHARE, heavy meshes to HEAVY_RANGE, MSAA 2x (since 17 Nov 2026), screen-space AA and
##   TAA off and, on the web, 3D at WEB_PIXEL_SHARE of the CSS pixel size but at least
##   WEB_MIN_LINES lines. The perf readout (perf_readout.gd: ?perf=1, F3, Settings) shows the cost.
## - Web build (14 Nov 2026, WebGL context loss): Label3D font sizes share a few
##   steps (share_label_sizes()), so far fewer glyph atlases sit in GPU memory.
## - Door leaves (17 Nov 2026): each door in Main.doors moves as one node, so its own static meshes
##   (slab, panels, mouldings, handles: 35 per home door) are merged into one mesh per material
##   under the door node (merge_door_leaves()); the frames around them were already batched.
## - Vehicles (1 Dec 2026, flight draws): a parked road vehicle is 60-340 meshes with 6-25
##   materials, never batched because it drives. merge_vehicle_parts() merges its fixed parts into
##   one mesh per material under the vehicle ("Merged body"), as the door leaves, and each wheel's
##   and door's parts under that wheel or door; lamps, glowing beacons, aircraft and two-wheelers
##   stay as they are.
## - Covered interiors (1 Dec 2026, flight draws): word props and labels in a building unit with a
##   roof above them get FLIGHT_HIDDEN_LAYER (tag_covered_interiors()), and so do batches holding
##   only such pieces; vehicle_controls.gd drops that layer from the camera while flying high,
##   where roofs hide them anyway. On foot the camera draws every layer as before.
## Nodes, collision, word areas, door metadata and interior roots are untouched;
## merged originals are only hidden, so the minimap still reads them (meta "render_batch" names
## each one's batch instance: show_batched() hides a merged prop's copies for a while). On the web
## (minimap off) indoor_visibility.gd frees the originals freeable() allows once it has measured
## them (1 Dec 2026, page memory: ~17,000 hidden nodes with the whole town). Animals,
## characters, vehicles, the player, doors, processing/swivel nodes and the
## toggled Home roof are never merged. Rules: docs/guides/performance/README.md; measured
## in docs/guides/FINAL_VERIFICATION.md ("render trim").

const ModularTownScript := preload("res://scripts/world/modular_town.gd")
const Features := preload("res://scripts/core/features.gd")
const SMALL_PROP_SIZE := 1.0
const SMALL_PROP_RANGE := 60.0
const MID_PROP_SIZE := 3.0
const MID_PROP_RANGE := 70.0
const SIZE_RANGE_RATIO := 60.0
const OBJECT_RANGE_RATIO := 100.0
const DETAIL_PART_SHARE := 0.3
const DETAIL_RANGE_SHARE := 0.4
const RANGED_MAX_SIZE := 10.0
const PLUSH_RANGE := 45.0
## The view (see the header): measured in docs/guides/performance/README.md ("Graphics tiers",
## all of it then called Low).
const VIEW_DISTANCE := 130.0
const RANGE_SHARE := 0.45
## Only the short ranges are shortened (small props, details, plush characters: up to this);
## larger pieces (building parts sized by SIZE_RANGE_RATIO) keep theirs and fade in the fog.
const SHORT_RANGE := 80.0
## A ranged object is never hidden nearer than this (plush characters stay to 20 m, not 45 x share).
const MIN_RANGE := 20.0
## A single mesh of at least HEAVY_TRIANGLES (the clay zoo animals, 60k-300k each) hides beyond
## HEAVY_RANGE even when it has no range of its own.
const HEAVY_TRIANGLES := 30000
const HEAVY_RANGE := 40.0
const WEB_PIXEL_SHARE := 0.8
const WEB_MIN_3D_SCALE := 0.25
## On the web the 3D is never drawn with fewer lines than this on the screen's short side
## (17 Nov 2026, user: on an iPhone 0.8 of the CSS size was only ~310 lines, so signs were
## unreadable and edges broke up). A laptop already draws about this many. Lowered from 720 to
## 590 (5 Dec 2026, user: no lag first, then gameplay, then graphics): an iPhone in landscape
## (1179 px high) draws 3D at x0.5 instead of x0.61, about a third fewer pixels.
const WEB_MIN_LINES := 590.0
## 3D multisampling (17 Nov 2026, user: broken edges on road lines, cars and buildings on an
## iPhone). Road markings, signs and floor lines are plain-coloured geometry, so MSAA, not texture
## filtering, smooths them. 2x cost 17 MB of video memory at 1560 x 720 (4x: 34 MB) and no draw
## calls (docs/guides/performance/README.md "Graphics tiers"). Viewport.MSAA_DISABLED turns it off.
const MSAA := Viewport.MSAA_2X
## Phone settings (7 Dec 2026, user, phone lag round 11: "drastic measures"; a test build first).
## On a phone (web on an iPhone/iPad/Android or any touch screen; ?phone=1 / 0 forces it, and
## VT_PHONE=1 natively) the game draws at most PHONE_FPS frames a second, runs physics at
## PHONE_PHYSICS_HZ, has no MSAA, a lower 3D resolution (PHONE_PIXEL_SHARE, PHONE_MIN_LINES), a
## PHONE_VIEW_DISTANCE view in thicker fog, no omni/spot lights (lamps keep their glow) and no
## tonemap or colour adjustment. Shading per vertex comes from project.godot
## (rendering/shading/overrides/force_vertex_shading.web_ios / .web_android), not from here.
const PHONE_FPS := 30
const PHONE_PHYSICS_HZ := 30
const PHONE_VIEW_DISTANCE := 80.0
const PHONE_PIXEL_SHARE := 0.6
const PHONE_MIN_LINES := 450.0
static var _phone := -1
static var _skips = null
## Web: every font size + outline pair a Label3D uses gets its own glyph atlas on the GPU (0.5-2 MB
## each); the full town's 765 labels used 87 pairs (measured 14 Nov 2026, docs/guides/performance/README.md
## "GPU memory on the web"). share_label_sizes() moves each label up to the next LABEL_SIZES step
## (a size above the last is kept), with pixel_size scaled down so the text keeps its size in the
## world, and rounds the scaled outline to LABEL_OUTLINE_STEP.
const LABEL_SIZES: Array[int] = [24, 32, 48, 64, 96, 128]
const LABEL_OUTLINE_STEP := 2
const MIN_SEGMENTS := 16
const MAX_SEGMENTS := 32
const BATCH_CELL := 24.0
## Unit leftovers (_merge_unit_leftovers()): range steps and a ranged group's cell share.
const UNIT_MERGE_RANGES: Array[float] = [60.0, 70.0, 90.0, 120.0, 180.0, 270.0, 400.0, 600.0]
const UNIT_MERGE_CELL_SHARE := 0.25
## Repeated pieces (a static batch's group) up to this many vertices each are merged too.
const UNIT_MERGE_MAX_VERTICES := 600
## _faces_outdoors(): how far (metres) a level ray from a piece looks for the outdoors, the least
## run that counts (a ray stopped sooner, e.g. by a porch post, says nothing), and the height an
## up ray from the ray's end checks for a roof.
const OUTDOOR_REACH := 12.0
const OUTDOOR_MIN_RUN := 1.5
const SKY_CHECK := 60.0
const MID_ROOTS: Array[String] = ["Buildings", "RelocatedSites", "Restaurants", "BurgerSite", "TaqueriaSite", "Airport"]
# Vehicle prefabs are skipped wherever they are parked (e.g. Subi under RelocatedSites).
const SKIPPED_SCENE_DIRS: Array[String] = ["res://scenes/animals/", "res://scenes/characters/", "res://scenes/props/vehicles/"]
const SKIPPED_ROOTS: Array[String] = ["Vehicles", "People"]
# Toggled at runtime by Main (lifted while the learner is under it).
const UNBATCHED_NAMES: Array[String] = ["Home roof"]
## Render layer of covered interior word props and labels (layer 19; the fitting booth's curtain
## uses 20). vehicle_controls.gd update_flight_view() takes it out of the camera's cull mask.
const FLIGHT_HIDDEN_LAYER := 1 << 18
## Vehicle parts left out of merge_vehicle_parts(): headlamps (vehicle_headlights.gd swaps the
## materials of meshes under nodes named like its LAMP_NAME) and any glowing mesh (the beacons
## emergency_lights.gd flashes are emissive).
const VehicleDoor := preload("res://scripts/world/vehicle_door.gd")
const VehicleHeadlights := preload("res://scripts/world/vehicle_headlights.gd")
const ToyCar := preload("res://scripts/world/toy_car.gd")
## Physics frames between a part's batching and its roof rays (tag_covered_interiors()): the
## hospital's and school's upper floors were not yet in the physics space at build() (1 Dec 2026).
const COVER_DELAY_FRAMES := 10
## Whole-shell hand-over (9 Dec 2026, docs/evidence/building-shells-20261209): a unit with a far
## stand-in (tools/shell_bake.gd) draws everything up to shell_range() and only the stand-in beyond.
## Set where the view fog (day_night.gd, 40% to 100% of the view distance) hides about 90%, so the
## swap is hard to see: 120 of 130 m, 75 of 80 m on phones (60 m showed the swap on the street).
const SHELL_RANGE := 120.0
const PHONE_SHELL_RANGE := 75.0

var affected := 0
var simplified := 0
var merged := 0
var batches := 0
var leaf_merged := 0
var leaf_meshes := 0
var vehicle_merged := 0
var vehicle_meshes := 0
var covered_tagged := 0
var unit_merged := 0
var unit_merge_meshes := 0
var _tints := {}
var _vertex_counts := {}
var _finishes := {}
## Static batches share finishes (_batch_tint()); off with VT_TINT_BATCHES=0 or ?skip=tint.
var tint_batches := OS.get_environment("VT_TINT_BATCHES") != "0" and not_skipped("tint")
## Static batch -> how many of its pieces tag_covered_interiors() moved (a batch can hold
## pieces of several parts, so this adds up over calls).
var _covered_batch_pieces := {}
var _lamp_name := RegEx.create_from_string(VehicleHeadlights.LAMP_NAME)
var _radii := {}
var _unit_box := BoxMesh.new()
var _unit_meshes := {}
var _light_cells := {}
var _max_lights := 8
## Mesh instance id -> [WeakRef of the mesh, triangles].
var _triangle_counts := {}
## surface_arrays(): ArrayMesh id -> [weak reference, {surface: arrays}]; primitive settings ->
## arrays; class -> its stored settings.
static var _mesh_arrays := {}
static var _primitive_arrays := {}
static var _primitive_settings := {}
## Prepared unit key -> the meshes prefetched for it (meshes_to_prefetch()).
static var _prefetched := {}
const PRIMITIVE_ARRAYS_MAX := 4000
## Prefetching reads ArrayMeshes up to this many vertices (merged pieces are small; heavy ones
## never merge: HEAVY_TRIANGLES).
const PREFETCH_MAX_VERTICES := 20000
var shell_kept := 0
var shell_usec := 0
var _space: PhysicsDirectSpaceState3D
var _axes: Array[Vector3] = []
## Building units are freed again when far (nearby_units.gd, 26 Nov 2026): every unit is then
## batched in its own `Unit_<key>` container, never in the town-wide batches, so removing a unit
## (remove_unit()) takes all of its pieces with it. Set by build() from NearbyUnits.enabled().
var per_unit := false

const PerfReadout := preload("res://scripts/ui/perf_readout.gd")


## Web build only (9 Nov 2026, user decision): the 3D world renders below the screen's full pixel
## density (Retina 2x drew 4x the pixels and halved the frame rate on an M5); the HUD and text stay
## sharp. WEB_PIXEL_SHARE of the CSS pixel size, at least WEB_MIN_LINES lines, never below
## WEB_MIN_3D_SCALE.
static func apply_web_3d_scale(viewport: Viewport) -> void:
	if not OS.has_feature("web"):
		return
	var density := DisplayServer.screen_get_scale()
	viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	var scale := (PHONE_PIXEL_SHARE if phone_uses("scale") else WEB_PIXEL_SHARE) / maxf(density, 1.0)
	var size := viewport.get_visible_rect().size
	var short_side := minf(size.x, size.y)
	if short_side > 0.0:
		scale = maxf(scale, (PHONE_MIN_LINES if phone_uses("scale") else WEB_MIN_LINES) / short_side)
	viewport.scaling_3d_scale = clampf(scale, WEB_MIN_3D_SCALE, 1.0)


func build(game: Node3D) -> void:
	# The browser's pixel density can change (zoom, another screen): follow it on resize.
	var viewport := game.get_viewport()
	# Phones: lamp lights go before the batchers sort meshes by the lights that touch them.
	if is_phone():
		_apply_phone(game)
	apply_web_3d_scale(viewport)
	if OS.has_feature("web"):
		viewport.size_changed.connect(apply_web_3d_scale.bind(viewport))
	_start_outdoor_rays(game)
	for child in game.apartment.get_children():
		if child.name in SKIPPED_ROOTS:
			for item in child.get_children():
				_range_object(item, 0.0)
			continue
		_trim(child, child.name in MID_ROOTS)
	_apply_segments()
	per_unit = preload("res://scripts/world/nearby_units.gd").enabled()
	_batch(game.apartment, game.doors)
	if per_unit:
		var units := ModularTownScript.registry()
		for key in game.apartment.get_meta("loaded_units", []):
			var parts: Array = []
			for path in units.get(key, {}).get("parts", []):
				var part: Node = game.apartment.get_node_or_null(NodePath(path))
				if part != null:
					parts.append(part)
			_batch_unit(game, parts, key)
	merge_door_leaves(game.apartment, game.doors)
	merge_vehicle_parts(game.apartment)
	var unit_registry := ModularTownScript.registry()
	var unit_parts: Array = []
	for key in game.apartment.get_meta("loaded_units", []):
		for path in unit_registry.get(key, {}).get("parts", []):
			var part: Node = game.apartment.get_node_or_null(NodePath(path))
			if part != null:
				unit_parts.append(part)
	_tag_covered_later(game, unit_parts)
	if OS.has_feature("web"):
		share_label_sizes(game)
	print("Render culling: %d props trimmed, %d building shell pieces kept (%.0f ms), %d round meshes simplified, %d meshes in %d static batches, %d door-leaf meshes in %d, %d vehicle meshes in %d, %d unit leftovers in %d" % [affected, shell_kept, shell_usec / 1000.0, simplified, merged, batches, leaf_merged, leaf_meshes, vehicle_merged, vehicle_meshes, unit_merged, unit_merge_meshes])
	_apply_ranges(_note_ranged(game.apartment))
	for key in game.apartment.get_meta("loaded_units", []):
		var parts: Array = []
		for path in unit_registry.get(key, {}).get("parts", []):
			var part: Node = game.apartment.get_node_or_null(NodePath(path))
			if part != null:
				parts.append(part)
		var holder: Node = game.apartment.get_node_or_null("StaticRenderBatches")
		_hand_over(parts, holder.get_node_or_null("Unit_" + key) if holder != null and per_unit else null)
	# Closed-door buildings (closed_buildings.gd): their outsides hand over to a stand-in too.
	if game.get("closed_buildings") != null:
		game.closed_buildings.set_ranges(self)
	apply_view(game)
	PerfReadout.attach(game)
	forget_arrays()


## The one graphics setting (see the header) for the camera, the viewport and the fog.
static func apply_view(game: Node3D) -> void:
	var viewport := game.get_viewport()
	var camera: Camera3D = game.player.camera if game.get("player") != null else null
	if camera != null:
		camera.far = view_distance()
	viewport.msaa_3d = Viewport.MSAA_DISABLED if phone_uses("msaa") else MSAA
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	viewport.use_taa = false
	if game.get("day_night") != null:
		game.day_night.set_view_distance(view_distance())
	apply_web_3d_scale(viewport)
	if is_phone():
		_apply_phone(game)


## Whether the phone settings apply (see PHONE_FPS).
static func is_phone() -> bool:
	if _phone < 0:
		var forced := OS.get_environment("VT_PHONE").strip_edges()
		if OS.has_feature("web"):
			forced = str(JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('phone') || ''", true))
		if forced != "":
			_phone = 1 if forced == "1" else 0
		else:
			_phone = 1 if OS.has_feature("web") and (OS.has_feature("web_ios") or OS.has_feature("web_android") or DisplayServer.is_touchscreen_available()) else 0
	return _phone == 1


## Whether phone setting `name` applies: on a phone, unless the test page's `?skip=` (or
## VT_PHONE_SKIP) lists it (comma-separated: fps, physics, tone, lights, msaa, scale, view, units,
## looks). Round 11 test, 8 Dec 2026, to find which setting darkens the phone's screen.
static func phone_uses(name: String) -> bool:
	return is_phone() and not_skipped(name)


## Whether `name` is missing from the test page's `?skip=` (VT_PHONE_SKIP), on any device (the
## lag fixes of 9 Dec 2026 also list tint and catalog there).
static func not_skipped(name: String) -> bool:
	if _skips == null:
		var listed := OS.get_environment("VT_PHONE_SKIP")
		if OS.has_feature("web"):
			listed = str(JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('skip') || ''", true))
		_skips = listed.replace(" ", "").split(",", false)
	return not _skips.has(name)


## The on-foot view distance: VIEW_DISTANCE, or PHONE_VIEW_DISTANCE on a phone.
static func view_distance() -> float:
	return PHONE_VIEW_DISTANCE if phone_uses("view") else VIEW_DISTANCE


static func _apply_phone(game: Node3D) -> void:
	if phone_uses("fps"):
		Engine.max_fps = PHONE_FPS
	if phone_uses("physics"):
		Engine.physics_ticks_per_second = PHONE_PHYSICS_HZ
	var cycle = game.get("day_night")
	if cycle != null and cycle.environment != null and phone_uses("tone"):
		cycle.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		cycle.environment.adjustment_enabled = false
	if not phone_uses("lights"):
		return
	var tree := game.get_tree()
	for light in tree.root.find_children("*", "Light3D", true, false):
		_drop_light(light)
	if not tree.node_added.is_connected(_drop_light):
		tree.node_added.connect(_drop_light)


## Phones: an omni or spot light is hidden as it enters the tree (no lamp lighting; the lamp
## heads still glow through their emissive material). Its cull mask is cleared too, so a script
## that shows it again lights nothing.
static func _drop_light(node: Node) -> void:
	if node is Light3D and not node is DirectionalLight3D:
		node.visible = false
		node.light_cull_mask = 0


# Every ranged mesh/batch and every heavy mesh under `root` not yet seen, marked (meta
# "range_trimmed") so a later unit never shortens one twice.
func _note_ranged(root: Node) -> Array[GeometryInstance3D]:
	var found: Array[GeometryInstance3D] = []
	var nodes := root.find_children("*", "GeometryInstance3D", true, false)
	if root is GeometryInstance3D:
		nodes.append(root)
	for node: GeometryInstance3D in nodes:
		if node.has_meta("range_trimmed"):
			continue
		var heavy := node is MeshInstance3D and _triangles((node as MeshInstance3D).mesh) >= HEAVY_TRIANGLES
		if node.visibility_range_end > 0.0 or heavy:
			node.set_meta("range_trimmed", true)
			node.set_meta("heavy_mesh", heavy)
			found.append(node)
	return found


func _triangles(mesh: Mesh) -> int:
	# Only imported/built ArrayMeshes can be that heavy; primitives are budgeted by _apply_segments().
	if not mesh is ArrayMesh:
		return 0
	# Keyed by id with a weak reference: holding the mesh kept far plushes' meshes alive
	# (sculpt_cache.gd strip(), 26 Nov 2026).
	var known: Array = _triangle_counts.get(mesh.get_instance_id(), [])
	if known.is_empty() or (known[0] as WeakRef).get_ref() != mesh:
		var array_mesh := mesh as ArrayMesh
		var count := 0
		for i in range(array_mesh.get_surface_count()):
			var indices: int = array_mesh.surface_get_array_index_len(i)
			count += (indices if indices > 0 else array_mesh.surface_get_array_len(i)) / 3
		known = [weakref(mesh), count]
		_triangle_counts[mesh.get_instance_id()] = known
	return known[1]


# Shortens the short visibility ranges (RANGE_SHARE, up to SHORT_RANGE) and hides heavy meshes
# beyond HEAVY_RANGE.
func _apply_ranges(nodes: Array[GeometryInstance3D]) -> void:
	for node in nodes:
		if not is_instance_valid(node):
			continue
		var range_end := node.visibility_range_end
		if range_end > 0.0 and range_end <= SHORT_RANGE:
			range_end = minf(range_end, maxf(MIN_RANGE, range_end * RANGE_SHARE))
		if node.get_meta("heavy_mesh", false):
			range_end = HEAVY_RANGE if range_end == 0.0 else minf(range_end, HEAVY_RANGE)
		node.visibility_range_end = range_end


## A unit added after build() (the app's staged loading, 13 Nov 2026): its parts get the same
## trim, round-mesh budget and static batches (in their own container under StaticRenderBatches).
func add_parts(game: Node3D, parts: Array, key: String) -> void:
	var town: Node3D = game.apartment
	var roots: Array = []
	_start_outdoor_rays(game)
	for part in parts:
		var top: Node = part
		while top.get_parent() != town and top.get_parent() != null:
			top = top.get_parent()
		if top.name in SKIPPED_ROOTS:
			_range_object(part, 0.0)
			continue
		_trim(part, top.name in MID_ROOTS)
		roots.append(part)
	_apply_segments()
	# Trim, batches and the rest each in their own frame (24 Dec 2026, speed-20261223: await it).
	await game.get_tree().process_frame
	if not is_instance_valid(game):
		return
	for part in parts:
		for light in part.find_children("*", "Light3D", true, false):
			_index_light(light)
	var container := _batch_unit(game, roots, key)
	if container == null:
		return
	await game.get_tree().process_frame
	if not is_instance_valid(game):
		return
	for part in roots:
		if is_instance_valid(part):
			merge_door_leaves(part, game.doors)
	for part in parts:
		if is_instance_valid(part):
			merge_vehicle_parts(part)
	_tag_covered_later(game, parts)
	# The unit's ranges are trimmed as the rest of the town's.
	var found: Array[GeometryInstance3D] = _note_ranged(container)
	for part in parts:
		if is_instance_valid(part):
			found.append_array(_note_ranged(part))
	if per_unit and ModularTownScript.closed_units().has(key):
		_show_whole_inside(parts, container)
	else:
		_apply_ranges(found)
	_hand_over(parts, container)
	if OS.has_feature("web"):
		for part in parts:
			if is_instance_valid(part):
				share_label_sizes(part)
	forget_arrays(key)


## Closed-door buildings (user, 15 Dec 2026: "since it is an isolated space, we can afford to
## increase the drawing distance so everything is shown"; the restaurant's waiter vanished across
## the room): such a unit is loaded only while the player is inside (closed_buildings.gd), so its
## props, batches and characters lose their size ranges (and the plush 20 m) and show to the view
## distance; _hand_over() still caps them at shell_range(). Stand-ins and baked shells keep theirs.
func _show_whole_inside(parts: Array, container: Node) -> void:
	var roots: Array = parts.duplicate()
	if container != null:
		roots.append(container)
	for root in roots:
		if not is_instance_valid(root):
			continue
		var nodes := (root as Node).find_children("*", "GeometryInstance3D", true, false)
		if root is GeometryInstance3D:
			nodes.append(root)
		for node: GeometryInstance3D in nodes:
			if node.get_meta("baked_merge", "") in ["shell", "far"] or node.visibility_range_begin > 0.0:
				continue
			node.visibility_range_end = 0.0
			node.set_meta("range_trimmed", true)


## The static batches of unit `key`'s `roots` in their own container under StaticRenderBatches
## ("Unit_<key>"), or null without that holder.
func _batch_unit(game: Node3D, roots: Array, key: String) -> Node3D:
	var town: Node3D = game.apartment
	var groups := {}
	var toggled: Array = []
	var pending: Array = roots.duplicate()
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if _dynamic(node, game.doors):
			if str(node.name) in UNBATCHED_NAMES and node is Node3D:
				toggled.append(node)
			continue
		if node is MeshInstance3D:
			_collect(node as MeshInstance3D, town, groups)
		pending.append_array(node.get_children())
	var holder := town.get_node_or_null("StaticRenderBatches")
	if holder == null:
		return null
	var old := holder.get_node_or_null("Unit_" + key)
	if old != null:
		(old as Node3D).visibility_parent = NodePath()
		holder.remove_child(old)
		old.free()
	var container := Node3D.new()
	container.name = "Unit_" + key
	holder.add_child(container)
	_merge_unit_leftovers(groups, roots, town)
	# What was not merged is batched as before.
	var remaining := {}
	for group_key in groups:
		var entry: Dictionary = groups[group_key]
		var kept := {"mesh": entry.mesh, "material": entry.material, "source": entry.source, "poses": [], "nodes": [], "colours": [], "tinted": entry.tinted}
		for i in entry.nodes.size():
			if not entry.nodes[i].has_meta("render_batched"):
				kept.poses.append(entry.poses[i])
				kept.nodes.append(entry.nodes[i])
				kept.colours.append(entry.colours[i])
		if not kept.nodes.is_empty():
			kept.source = kept.nodes[0]
			remaining[group_key] = kept
	_make_batches(remaining, container)
	# A toggled whole (the Home roof) is shown and hidden as one node: its pieces merge under it.
	for node in toggled:
		if is_instance_valid(node) and not node.has_meta("leaf_merged"):
			node.set_meta("leaf_merged", true)
			unit_merged += _merge_leaf(node, game.doors, Callable(), "Merged roof")
	town.set_meta("static_batched_mesh_count", merged)
	return container


## Unit leftovers (5 Dec 2026, phone lag rounds: docs/evidence/phone-lag-rounds-20261205): a
## static piece of a building unit with no twin in its batch cell (its own mesh, material or
## size-based range: ~390 of the home's ~850 walking draws) stays one draw per surface. Those
## pieces are merged, per unit part, cell, shadow, range step (UNIT_MERGE_RANGES, rounded up) and
## local lights, into one mesh with a surface per material, plain materials that differ only in
## colour sharing one surface with the colour in the vertices (_tint(): the home's ~200 materials
## are ~73 finishes): "Merged pieces" (meta "leaf_merge",
## "merged_sources"), a child of the part, so indoor_visibility.gd hides it with its building and
## Main.remove_unit() frees it with the part. Originals are hidden and tagged as in the batches
## ("render_batch": [merged node, -1]); show_batched() swaps a merged node for its originals.
## Left out: _collect_leaf()'s exclusions (transparent, shader, triplanar or billboard
## materials...) and heavy meshes (HEAVY_TRIANGLES).
func _merge_unit_leftovers(groups: Dictionary, roots: Array, town: Node3D) -> void:
	var merge_groups := {}
	var parts := {}
	var candidates: Array = []
	for key in groups:
		var entry: Dictionary = groups[key]
		# Repeated pieces stay instanced unless they are small (few vertices each).
		if entry.nodes.size() >= 2 and _vertices(entry.mesh) > UNIT_MERGE_MAX_VERTICES:
			continue
		for node: MeshInstance3D in entry.nodes:
			if is_instance_valid(node) and _triangles(node.mesh) < HEAVY_TRIANGLES:
				candidates.append([node, key[5]])
	for candidate in candidates:
		var node: MeshInstance3D = candidate[0]
		var part: Node3D = null
		for root in roots:
			if root is Node3D and (root == node or (root as Node).is_ancestor_of(node)):
				part = root
				break
		if part == null:
			continue
		var range_end := _range_step(node.visibility_range_end)
		var cell_size := BATCH_CELL if range_end == 0.0 else minf(BATCH_CELL, range_end * UNIT_MERGE_CELL_SHARE)
		var at := node.global_position
		var cell := Vector2i(floori(at.x / cell_size), floori(at.z / cell_size))
		var group_key := [part, cell, node.cast_shadow, range_end, candidate[1]]
		parts[part] = part.global_transform.affine_inverse()
		_collect_leaf(node, parts[part], merge_groups, group_key, true)
	for group_key in merge_groups:
		var entry: Dictionary = merge_groups[group_key]
		if entry.nodes.size() < 2:
			continue
		var mesh := ArrayMesh.new()
		for surface_key in entry.surfaces:
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, entry.surfaces[surface_key])
			mesh.surface_set_material(mesh.get_surface_count() - 1, surface_key[0])
		var piece := MeshInstance3D.new()
		piece.name = "Merged pieces"
		piece.mesh = mesh
		piece.cast_shadow = group_key[2]
		piece.visibility_range_end = group_key[3]
		piece.set_meta("leaf_merge", true)
		piece.set_meta("merged_sources", entry.nodes.duplicate())
		(group_key[0] as Node3D).add_child(piece)
		for source: MeshInstance3D in entry.nodes:
			source.hide()
			source.set_meta("render_batched", true)
			source.set_meta("render_batch", [piece, -1])
		unit_merged += entry.nodes.size()
		unit_merge_meshes += 1


# Colour baking for unit leftovers: [shared material, linear albedo colour, used vertex colours,
# they were sRGB] for an opaque BaseMaterial3D with no textures, else []. Materials that differ
# only in albedo colour share one copy (white, vertex colours as albedo, sRGB), so their merged
# pieces are one surface; the look is unchanged.
func _tint(material: Material) -> Array:
	if _tints.has(material):
		return _tints[material]
	var found: Array = []
	# Not a material the game changes while playing (the lamps' night glow, day_night.gd): its shared
	# copy keeps the look of loading time, so batched lamps stayed dark at night (9 to 22 Dec 2026).
	if material is BaseMaterial3D and not material.has_meta("changes_in_play"):
		var base := material as BaseMaterial3D
		var textured := false
		for i in BaseMaterial3D.TEXTURE_MAX:
			if base.get_texture(i) != null:
				textured = true
		if not textured and base.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and base.albedo_color.a >= 1.0:
			var values: Array = []
			for property in base.get_property_list():
				var property_name: String = property.name
				if property.usage & PROPERTY_USAGE_STORAGE == 0 or property_name.begins_with("resource_") \
						or property_name in ["script", "albedo_color", "vertex_color_use_as_albedo", "vertex_color_is_srgb"]:
					continue
				values.append([property_name, base.get(property_name)])
			var signature := var_to_str(values)
			if not _finishes.has(signature):
				var shared := base.duplicate() as BaseMaterial3D
				shared.albedo_color = Color.WHITE
				shared.vertex_color_use_as_albedo = true
				shared.vertex_color_is_srgb = true
				_finishes[signature] = shared
				# Batched window panes light up at night like the single ones.
				preload("res://scripts/world/window_light.gd").keep(shared)
			var colour := base.albedo_color.srgb_to_linear()
			found = [_finishes[signature], colour, base.vertex_color_use_as_albedo, base.vertex_color_is_srgb]
	_tints[material] = found
	return found


# Vertices of a mesh (all surfaces), cached by id with a weak reference like _triangles().
func _vertices(mesh: Mesh) -> int:
	var known: Array = _vertex_counts.get(mesh.get_instance_id(), [])
	if known.is_empty() or (known[0] as WeakRef).get_ref() != mesh:
		var count := 0
		if mesh is ArrayMesh:
			for i in mesh.get_surface_count():
				count += (mesh as ArrayMesh).surface_get_array_len(i)
		elif mesh is PrimitiveMesh:
			var arrays: Array = surface_arrays(mesh, 0)
			count = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() if arrays.size() > 0 else 0
		known = [weakref(mesh), count]
		_vertex_counts[mesh.get_instance_id()] = known
	return known[1]


## A mesh surface's arrays for merging, read once (9 Dec 2026, lag fixes). Reading a mesh's arrays
## copies them back from the GPU (on the web a stall per buffer: getBufferSubData, about 18,000
## calls in 40 s of running through town, most of a building's arrival), and a unit's ~2,000
## pieces use ~500 meshes. An ArrayMesh's arrays are kept by mesh (weak reference) until
## forget_arrays(); a primitive's (box, cylinder...) by its settings, so equal primitives of any
## unit share one copy (at most PRIMITIVE_ARRAYS_MAX). nearby_units.gd prefetch_arrays() reads a
## prepared unit's meshes ahead, a few milliseconds per frame.
static func surface_arrays(mesh: Mesh, surface: int) -> Array:
	if mesh is PrimitiveMesh:
		var signature := _primitive_signature(mesh as PrimitiveMesh)
		if not _primitive_arrays.has(signature):
			if _primitive_arrays.size() >= PRIMITIVE_ARRAYS_MAX:
				_primitive_arrays.clear()
			_primitive_arrays[signature] = mesh.surface_get_arrays(0)
		return _primitive_arrays[signature]
	var id := mesh.get_instance_id()
	var known: Array = _mesh_arrays.get(id, [])
	if known.is_empty() or (known[0] as WeakRef).get_ref() != mesh:
		known = [weakref(mesh), {}]
		_mesh_arrays[id] = known
	var surfaces: Dictionary = known[1]
	if not surfaces.has(surface):
		surfaces[surface] = mesh.surface_get_arrays(surface)
	return surfaces[surface]

## True when surface_arrays() has `mesh`'s arrays without reading them.
static func has_arrays(mesh: Mesh) -> bool:
	if mesh is PrimitiveMesh:
		return _primitive_arrays.has(_primitive_signature(mesh as PrimitiveMesh))
	var known: Array = _mesh_arrays.get(mesh.get_instance_id(), [])
	return not known.is_empty() and (known[0] as WeakRef).get_ref() == mesh \
		and (known[1] as Dictionary).size() == mesh.get_surface_count()

## Lets go of the ArrayMesh arrays after a merge (the primitives' stay, they are small), except
## those prefetched for a prepared unit still to arrive. `key`: the unit just merged.
static func forget_arrays(key := "") -> void:
	_prefetched.erase(key)
	var keep := {}
	for meshes in _prefetched.values():
		for mesh in meshes:
			keep[(mesh as Mesh).get_instance_id()] = true
	for id in _mesh_arrays.keys():
		if not keep.has(id):
			_mesh_arrays.erase(id)

## The meshes of a prepared (not yet added) unit that its merge will read: light triangle meshes,
## a mesh used twice or more only when small (UNIT_MERGE_MAX_VERTICES). Remembered under `key`
## so forget_arrays() keeps their arrays until the unit arrives.
static func meshes_to_prefetch(unit: Node, key: String) -> Array:
	var uses := {}
	for node in unit.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (node as MeshInstance3D).mesh
		if mesh != null and (node as MeshInstance3D).skin == null and merges(mesh):
			uses[mesh] = uses.get(mesh, 0) + 1
	var meshes: Array = []
	for mesh: Mesh in uses:
		if uses[mesh] < 2 or mesh is PrimitiveMesh or _array_length(mesh) <= UNIT_MERGE_MAX_VERTICES:
			meshes.append(mesh)
	_prefetched[key] = meshes
	return meshes

## Forgets a prepared unit's prefetch (it was dropped before arriving).
static func drop_prefetch(key: String) -> void:
	if _prefetched.has(key):
		forget_arrays(key)

static func _array_length(mesh: Mesh) -> int:
	var count := 0
	if mesh is ArrayMesh:
		for i in mesh.get_surface_count():
			count += (mesh as ArrayMesh).surface_get_array_len(i)
	return count

## Whether surface_arrays() would read `mesh` for a merge (a light triangle mesh); prefetching
## skips the rest.
static func merges(mesh: Mesh) -> bool:
	if mesh is PrimitiveMesh:
		return true
	if not mesh is ArrayMesh:
		return false
	var array_mesh := mesh as ArrayMesh
	var count := 0
	for i in array_mesh.get_surface_count():
		if array_mesh.surface_get_primitive_type(i) != Mesh.PRIMITIVE_TRIANGLES:
			return false
		count += array_mesh.surface_get_array_len(i)
	return count <= PREFETCH_MAX_VERTICES

static func _primitive_signature(mesh: PrimitiveMesh) -> String:
	var type := mesh.get_class()
	if not _primitive_settings.has(type):
		var names := PackedStringArray()
		for property in mesh.get_property_list():
			if (property.usage & PROPERTY_USAGE_STORAGE) != 0 and not property.name.begins_with("resource_") \
					and property.name not in ["material", "custom_aabb", "script"]:
				names.append(property.name)
		_primitive_settings[type] = names
	var values: Array = [type]
	for name in _primitive_settings[type]:
		values.append(mesh.get(name))
	return var_to_str(values)


# A visibility range rounded up to the next UNIT_MERGE_RANGES step (0, no range, stays 0).
func _range_step(range_end: float) -> float:
	if range_end <= 0.0:
		return 0.0
	for step in UNIT_MERGE_RANGES:
		if range_end <= step:
			return step
	return range_end


## The distance where a building's whole shell hands over to its far stand-in (see SHELL_RANGE).
static func shell_range() -> float:
	return PHONE_SHELL_RANGE if is_phone() and phone_uses("view") else SHELL_RANGE


## Whole-shell visibility (9 Dec 2026, user: buildings showed as a bare frame of posts and beams
## from the road on the phone, their small wall panels hidden by size while the long beams
## stayed): when the unit's parts hold a far stand-in (tools/shell_bake.gd), the whole unit (its
## parts and its batch container) hands over to the stand-in at one distance, Godot's HLOD link
## (Node3D.visibility_parent): every subtree beside the stand-in draws only while the camera is
## nearer the stand-in's centre than its visibility_range_begin, the stand-in only beyond. That
## distance is shell_range() plus half the building's width, so its near side is about
## shell_range() away when it swaps. Everything else (interior pieces, doors, signs, batches) also
## hides by shell_range() from itself at the latest, as before the link (draws: without that cap the
## hospital's interior stayed drawn to 110 m and the sports road view drew twice as much).
func _hand_over(parts: Array, container: Node) -> void:
	var far: GeometryInstance3D = null
	for part in parts:
		if is_instance_valid(part):
			for node in (part as Node).find_children("Far stand-in", "GeometryInstance3D", true, false):
				if node.get_meta("baked_merge", "") == "far":
					far = node
	if far == null:
		return
	var box := far.get_aabb()
	far.visibility_range_begin = shell_range() + 0.5 * Vector2(box.size.x, box.size.z).length()
	far.visibility_range_end = 0.0
	var linked: Array = []
	if container != null:
		linked.append(container)
	for part in parts:
		if not is_instance_valid(part):
			continue
		if not (part as Node).is_ancestor_of(far):
			linked.append(part)
			continue
		# The stand-in cannot follow itself: link the subtrees beside its path instead.
		var on_path: Node = far
		while on_path != part:
			for sibling in on_path.get_parent().get_children():
				if sibling != on_path and sibling is Node3D:
					linked.append(sibling)
			on_path = on_path.get_parent()
	for node: Node3D in linked:
		node.visibility_parent = node.get_path_to(far)
	far.set_meta("hlod_linked", linked)
	var distance := shell_range()
	for root: Node3D in linked:
		var nodes := root.find_children("*", "GeometryInstance3D", true, false)
		if root is GeometryInstance3D:
			nodes.append(root)
		for node: GeometryInstance3D in nodes:
			if node.get_meta("baked_merge", "") == "shell":
				continue
			if node.visibility_range_end == 0.0 or node.visibility_range_end > distance:
				node.visibility_range_end = distance
			node.set_meta("range_trimmed", true)


## Unit `parts` are about to leave the tree (Main.remove_unit()): their HLOD links (_hand_over())
## go first, so no node is left pointing at a stand-in that has already left.
func unlink_unit(parts: Array) -> void:
	for part in parts:
		if not is_instance_valid(part):
			continue
		for far in (part as Node).find_children("Far stand-in", "GeometryInstance3D", true, false):
			for node in far.get_meta("hlod_linked", []):
				if is_instance_valid(node):
					(node as Node3D).visibility_parent = NodePath()
			far.remove_meta("hlod_linked")


## Unit `key` is about to be freed (Main.remove_unit(), nearby_units.gd): its batches go, its
## lights leave the light index, and the mesh caches let go of its meshes (they are only caches:
## the triangle counts are measured again when needed; the round-mesh radii were applied).
func remove_unit(game: Node3D, parts: Array, key: String) -> void:
	var holder: Node = game.apartment.get_node_or_null("StaticRenderBatches")
	var container: Node = holder.get_node_or_null("Unit_" + key) if holder != null else null
	if container != null:
		# Its HLOD link (_hand_over()) points into the parts, which may already be gone.
		(container as Node3D).visibility_parent = NodePath()
		holder.remove_child(container)
		container.free()
	# A light is in many cells: look each one up once.
	var stays := {}
	for cell in _light_cells.keys():
		var kept: Array = []
		for light in _light_cells[cell]:
			if not is_instance_valid(light):
				continue
			if not stays.has(light):
				stays[light] = not parts.any(func(part) -> bool: return (part as Node).is_ancestor_of(light))
			if stays[light]:
				kept.append(light)
		if kept.is_empty():
			_light_cells.erase(cell)
		else:
			_light_cells[cell] = kept
	_triangle_counts.clear()
	_radii.clear()


## Moves every Label3D under `root` to a shared font size (LABEL_SIZES; same size in the world)
## and drops the glyph atlases of the sizes it left, so only the shared ones stay on the GPU. A
## dropped size that 2D text still uses is simply drawn again into a new atlas. Returns the
## number of labels changed.
static func share_label_sizes(root: Node) -> int:
	var left := {}
	var used := {}
	var changed := 0
	for label: Label3D in root.find_children("*", "Label3D", true, false):
		var font: Font = label.font if label.font != null else ThemeDB.fallback_font
		var size := label.font_size
		var step := size
		for candidate in LABEL_SIZES:
			if candidate >= size:
				step = candidate
				break
		if step != size and size > 0:
			left[[font, Vector2i(size, label.outline_size)]] = true
			var ratio := float(step) / float(size)
			label.pixel_size /= ratio
			# live_labels.gd puts this pixel size back when the display language changes.
			if label.has_meta("lexicon_pixel"):
				label.set_meta("lexicon_pixel", float(label.get_meta("lexicon_pixel")) / ratio)
			label.font_size = step
			if label.outline_size > 0:
				label.outline_size = maxi(LABEL_OUTLINE_STEP, roundi(label.outline_size * ratio / LABEL_OUTLINE_STEP) * LABEL_OUTLINE_STEP)
			changed += 1
		used[[font, Vector2i(label.font_size, label.outline_size)]] = true
	for entry in left:
		if not used.has(entry):
			_drop_size_cache(entry[0], entry[1])
	return changed


# Removes one size's glyph cache from a font, its base font and their fallbacks.
static func _drop_size_cache(font: Font, size: Vector2i) -> void:
	var pending: Array = [font]
	var seen := {}
	while not pending.is_empty():
		var item = pending.pop_back()
		if item == null or seen.has(item):
			continue
		seen[item] = true
		if item is FontVariation:
			pending.append((item as FontVariation).base_font)
		if item is FontFile:
			var file := item as FontFile
			for cache in range(file.get_cache_count()):
				if file.get_size_cache_list(cache).has(size):
					file.remove_size_cache(cache, size)
		pending.append_array(item.fallbacks)


func _trim(node: Node, mid_tier: bool) -> void:
	# Merged when the unit was saved (tools/shell_bake.gd): ranges set there and by _hand_over().
	if node is CharacterBody3D or node.has_meta("baked_merge"):
		return
	if _skipped_scene(node) or node.is_processing() or node.is_physics_processing():
		_range_object(node, PLUSH_RANGE if node.scene_file_path.ends_with("_plush.tscn") else 0.0)
		return
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		_note_radius(mesh_node)
		if mesh_node.mesh != null and mesh_node.visible and mesh_node.visibility_range_end == 0.0:
			var size := mesh_node.get_aabb().size * mesh_node.global_transform.basis.get_scale()
			var largest := maxf(size.x, maxf(size.y, size.z))
			if largest < SMALL_PROP_SIZE and mesh_node.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mesh_node.visibility_range_end = SMALL_PROP_RANGE
				affected += 1
			elif mid_tier and largest < MID_PROP_SIZE:
				# Building shell (see the header): left to the view distance, as big building parts.
				var started := Time.get_ticks_usec()
				var outdoors := _faces_outdoors(mesh_node)
				shell_usec += Time.get_ticks_usec() - started
				if outdoors:
					shell_kept += 1
				else:
					mesh_node.visibility_range_end = MID_PROP_RANGE
					affected += 1
			elif largest < RANGED_MAX_SIZE:
				mesh_node.visibility_range_end = maxf(SMALL_PROP_RANGE, largest * SIZE_RANGE_RATIO)
				affected += 1
	for child in node.get_children():
		_trim(child, mid_tier)


# The physics space and the town's level axes for _faces_outdoors(). Collision must be in the
# space: Main waits a physics frame before build() and add_parts().
func _start_outdoor_rays(game: Node3D) -> void:
	_space = game.get_world_3d().direct_space_state
	var basis: Basis = game.apartment.global_transform.basis
	var x := Vector3(basis.x.x, 0.0, basis.x.z).normalized()
	var z := Vector3(basis.z.x, 0.0, basis.z.z).normalized()
	_axes = [x, -x, z, -z]


# True when the piece looks out at open sky: a level ray from its centre along one of the town's
# four axes runs at least OUTDOOR_MIN_RUN through no collision (word areas are not collision;
# rays ignore a body they start in, so a wall piece sees past its own wall) and an up ray from
# where it stops meets no roof. Indoor props see walls, glazing (solid) or a ceiling instead.
func _faces_outdoors(mesh_node: MeshInstance3D) -> bool:
	if _space == null:
		return false
	var centre := (mesh_node.global_transform * mesh_node.get_aabb()).get_center()
	var query := PhysicsRayQueryParameters3D.new()
	for axis in _axes:
		query.from = centre
		query.to = centre + axis * OUTDOOR_REACH
		var hit := _space.intersect_ray(query)
		var end: Vector3 = query.to if hit.is_empty() else (hit.position as Vector3) - axis * 0.2
		if centre.distance_to(end) < OUTDOOR_MIN_RUN:
			continue
		query.from = end
		query.to = end + Vector3.UP * SKY_CHECK
		if _space.intersect_ray(query).is_empty():
			return true
	return false


# Vehicles, animals, characters and other moving objects keep their shadows and
# segments; each whole object is hidden together once it is tiny on screen
# (beyond fixed_range when given).
func _range_object(node: Node, fixed_range: float) -> void:
	var meshes := node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		meshes.append(node)
	if fixed_range > 0.0:
		for mesh_node in meshes:
			if mesh_node.mesh != null and mesh_node.visibility_range_end == 0.0:
				mesh_node.visibility_range_end = fixed_range
				affected += 1
		return
	var bounds := AABB()
	var first := true
	for mesh_node in meshes:
		if mesh_node.mesh == null:
			continue
		var box: AABB = mesh_node.global_transform * mesh_node.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	var largest := bounds.get_longest_axis_size()
	if first or largest >= RANGED_MAX_SIZE:
		return
	var range_end := maxf(SMALL_PROP_RANGE, largest * OBJECT_RANGE_RATIO)
	# Small details (wheels, eyes, trim) go first; the silhouette stays to range_end.
	for mesh_node in meshes:
		if mesh_node.mesh == null or mesh_node.visibility_range_end != 0.0:
			continue
		var part: float = (mesh_node.global_transform * mesh_node.get_aabb()).get_longest_axis_size()
		mesh_node.visibility_range_end = range_end if part >= largest * DETAIL_PART_SHARE \
			else maxf(SMALL_PROP_RANGE, range_end * DETAIL_RANGE_SHARE)
		affected += 1


# Shared meshes keep enough segments for their largest use.
func _note_radius(mesh_node: MeshInstance3D) -> void:
	var mesh := mesh_node.mesh
	if not (mesh is SphereMesh or mesh is CylinderMesh):
		return
	var scale := mesh_node.global_transform.basis.get_scale()
	var radius: float = mesh.radius if mesh is SphereMesh else maxf(mesh.top_radius, mesh.bottom_radius)
	radius *= maxf(scale.x, scale.z)
	_radii[mesh] = maxf(_radii.get(mesh, 0.0), radius)


func _apply_segments() -> void:
	for mesh in _radii:
		var segments := clampi(snappedi(12.0 + _radii[mesh] * 32.0, 4), MIN_SEGMENTS, MAX_SEGMENTS)
		if mesh.radial_segments <= segments:
			continue
		mesh.radial_segments = segments
		if mesh is SphereMesh:
			mesh.rings = mini(mesh.rings, segments / 2)
		simplified += 1


func _batch(town: Node3D, doors: Dictionary) -> void:
	if town.has_node("StaticRenderBatches"):
		return
	_index_lights(town)
	var groups := {}
	var pending: Array = []
	for child in town.get_children():
		if not child.name in SKIPPED_ROOTS:
			pending.append(child)
	# per_unit: the loaded units' parts are batched on their own (_batch_unit()).
	var unit_parts := {}
	if per_unit:
		var units := ModularTownScript.registry()
		for key in town.get_meta("loaded_units", []):
			for path in units.get(key, {}).get("parts", []):
				var part := town.get_node_or_null(NodePath(path))
				if part != null:
					unit_parts[part] = true
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if _dynamic(node, doors) or unit_parts.has(node):
			continue
		if node is MeshInstance3D:
			_collect(node as MeshInstance3D, town, groups)
		pending.append_array(node.get_children())
	var container := Node3D.new()
	container.name = "StaticRenderBatches"
	town.add_child(container)
	_make_batches(groups, container)
	town.set_meta("static_batched_mesh_count", merged)


func _make_batches(groups: Dictionary, container: Node3D) -> void:
	for key in groups:
		var entry: Dictionary = groups[key]
		if entry.poses.size() < 2:
			continue
		# Centre the batch on its contents: visibility range is measured from there.
		var centre := Vector3.ZERO
		for pose in entry.poses:
			centre += pose.origin
		centre /= entry.poses.size()
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.use_colors = entry.tinted
		instances.mesh = entry.mesh
		instances.instance_count = entry.poses.size()
		for i in range(entry.poses.size()):
			var pose: Transform3D = entry.poses[i]
			instances.set_instance_transform(i, Transform3D(pose.basis, pose.origin - centre))
			if entry.tinted:
				instances.set_instance_color(i, entry.colours[i])
		var batch := MultiMeshInstance3D.new()
		batch.position = centre
		batch.multimesh = instances
		batch.material_override = entry.material
		batch.cast_shadow = entry.source.cast_shadow
		batch.visibility_range_end = entry.source.visibility_range_end
		container.add_child(batch)
		for i in range(entry.nodes.size()):
			var source: Node = entry.nodes[i]
			source.hide()
			source.set_meta("render_batched", true)
			# Where its copy is drawn, so show_batched() can take it out and put it back.
			source.set_meta("render_batch", [batch, i])
		merged += entry.nodes.size()
		batches += 1


## Door leaves (17 Nov 2026): a door in Main.doors (hinge or slide; door_animator.gd) turns or
## slides as one node, so the static batches leave all of it out (about 35 meshes per home door:
## slab, panels, mouldings, hinges, handles). Its own plain meshes are merged into one mesh per
## material, shadow, range and layers, a child of the door node ("Merged leaf", meta
## "leaf_merge"), so they still move with it. Originals are hidden and tagged "render_batched" as
## in the static batches (the badge, the minimap and interaction_controller._shown() still read
## them). Left alone: curtains, doors that process, nested doors, anything processing, with
## keep_own_draw or a word_key below the door, vehicle/animal/character scenes, transparent or
## shader materials, skinned meshes, per-node transparency/overlays. Once per door (meta
## "leaf_merged"). Returns the number of meshes merged.
func merge_door_leaves(root: Node, doors: Dictionary) -> int:
	var count := 0
	for door in doors:
		if not is_instance_valid(door) or not door is Node3D or door.has_meta("leaf_merged"):
			continue
		if door != root and not root.is_ancestor_of(door):
			continue
		if str(doors[door].get("type", "")) == "curtain" or door.is_processing() or door.is_physics_processing():
			continue
		if _under_skipped(door):
			continue
		door.set_meta("leaf_merged", true)
		count += _merge_leaf(door, doors)
	return count


## Vehicles (see the header): each road vehicle under `root` (or `root` itself) not merged yet
## gets its fixed parts merged into one mesh per material ("Merged body", meta "leaf_merge"),
## a child of the vehicle, so it still drives, parks and resets with it. Each wheel (word_key
## "wheel", turned by road_vehicle_physics.gd) and each door (vehicle_door.gd) turns as one node,
## so its own parts are merged under it ("Merged wheel", "Merged door"). Left alone: other word
## props on the vehicle, headlamps and glowing parts (_vehicle_part_kept()), glass, and meshes the
## door partition switched off (layers 0). Aircraft (rotors, propeller, control surfaces) and
## two-wheelers (lean, fork, grips) are left whole. Once per vehicle (meta "parts_merged").
## Returns the number of meshes merged.
func merge_vehicle_parts(root: Node) -> int:
	if not root.is_inside_tree():
		return 0
	var count := 0
	for vehicle in root.get_tree().get_nodes_in_group("driveable_vehicles"):
		if vehicle != root and not root.is_ancestor_of(vehicle):
			continue
		if vehicle.has_meta("parts_merged") or not vehicle is Node3D:
			continue
		vehicle.set_meta("parts_merged", true)
		# The toy look (data/toy_cars.json) comes merged already.
		if ToyCar.dress(vehicle):
			continue
		if vehicle.is_aircraft() or vehicle.has_rider():
			continue
		var before := [leaf_merged, leaf_meshes]
		# The body (wheels have a word_key and doors a script, so it leaves them out), then each
		# wheel and door on its own: they turn as one node each.
		count += _merge_leaf(vehicle, {}, _vehicle_part_kept, "Merged body")
		for child in vehicle.get_children():
			if str(child.get_meta("word_key", "")) == "wheel" and child is Node3D:
				count += _merge_leaf(child, {}, _vehicle_part_kept, "Merged wheel")
		for door in vehicle.find_children("*", "Node3D", true, false):
			if door.get_script() == VehicleDoor:
				count += _merge_leaf(door, {}, _vehicle_part_kept, "Merged door")
		vehicle_meshes += leaf_meshes - before[1]
		leaf_merged = before[0]
		leaf_meshes = before[1]
	vehicle_merged += count
	return count


func _vehicle_part_kept(node: Node) -> bool:
	if node.get_script() == VehicleDoor or str(node.name) in ["StudyArea", VehicleHeadlights.NODE_NAME, "EmergencyLights"] \
			or _lamp_name.search(str(node.name)) != null:
		return true
	if not node is MeshInstance3D:
		return false
	var mesh_node := node as MeshInstance3D
	if mesh_node.layers == 0:
		return true
	var material := mesh_node.material_override if mesh_node.material_override != null else mesh_node.get_active_material(0)
	return material is BaseMaterial3D and (material as BaseMaterial3D).emission_enabled


# tag_covered_interiors() for `parts` once COVER_DELAY_FRAMES physics frames have passed.
func _tag_covered_later(game: Node3D, parts: Array) -> void:
	for i in COVER_DELAY_FRAMES:
		await game.get_tree().physics_frame
	if not is_instance_valid(game):
		return
	_start_outdoor_rays(game)
	var count := 0
	for part in parts:
		if is_instance_valid(part):
			count += tag_covered_interiors(part)
	print("Render culling: %d covered interior pieces drawn only below the flight height" % count)


## Covered interiors (see the header): in a building unit part, every Label3D and every word prop
## (outermost word_key node; not vehicles, animals or characters) with a roof above it moves its
## visible geometry from layer 1 to FLIGHT_HIDDEN_LAYER; a static batch whose pieces all moved
## follows them. Once per node (meta "flight_hidden"). Returns the number of pieces moved.
func tag_covered_interiors(part: Node) -> int:
	if _space == null or not part.is_inside_tree():
		return 0
	var count := 0
	var batch_pieces := _covered_batch_pieces
	var pending: Array = [part]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if _skipped_scene(node) or node.is_in_group("driveable_vehicles"):
			continue
		var geometry: Array = []
		if node is Label3D:
			geometry = [node]
		elif node.has_meta("word_key") and node is Node3D:
			geometry = node.find_children("*", "GeometryInstance3D", true, false)
			if node is GeometryInstance3D:
				geometry.append(node)
		if geometry.is_empty():
			pending.append_array(node.get_children())
			continue
		var box := _geometry_box(geometry)
		# A whole building or room can carry a word ("hospital"): look inside it instead.
		if box.get_longest_axis_size() > RANGED_MAX_SIZE and not node is Label3D:
			pending.append_array(node.get_children())
			continue
		if not _covered(box):
			# A word room has its own ceiling: its props may still be covered.
			if not node is Label3D:
				pending.append_array(node.get_children())
			continue
		for piece: GeometryInstance3D in geometry:
			if piece.has_meta("flight_hidden"):
				continue
			if piece.has_meta("render_batch"):
				var entry: Array = piece.get_meta("render_batch")
				if is_instance_valid(entry[0]):
					batch_pieces[entry[0]] = batch_pieces.get(entry[0], 0) + 1
			if piece.layers == 1:
				piece.layers = FLIGHT_HIDDEN_LAYER
				piece.set_meta("flight_hidden", true)
				count += 1
	for batch in batch_pieces.keys():
		if not is_instance_valid(batch):
			batch_pieces.erase(batch)
			continue
		var pieces: int = batch.get_meta("merged_sources", []).size() if batch is MeshInstance3D \
			else (batch.multimesh.instance_count if batch.multimesh != null else 1 << 30)
		if batch.layers == 1 and batch_pieces[batch] >= pieces:
			batch.layers = FLIGHT_HIDDEN_LAYER
			batch.set_meta("flight_hidden", true)
	covered_tagged += count
	return count


func _geometry_box(geometry: Array) -> AABB:
	var box := AABB()
	var first := true
	for piece: GeometryInstance3D in geometry:
		var piece_box: AABB = piece.global_transform * piece.get_aabb()
		box = piece_box if first else box.merge(piece_box)
		first = false
	return box


# A roof above the box: an up ray from just over its top meets collision.
func _covered(box: AABB) -> bool:
	var top := Vector3(box.get_center().x, box.end.y + 0.05, box.get_center().z)
	var query := PhysicsRayQueryParameters3D.create(top, top + Vector3.UP * SKY_CHECK)
	return not _space.intersect_ray(query).is_empty()


func _under_skipped(node: Node) -> bool:
	var walk := node
	while walk != null:
		if _skipped_scene(walk) or (walk.get_parent() != null and str(walk.name) in SKIPPED_ROOTS):
			return true
		walk = walk.get_parent()
	return false


func _merge_leaf(door: Node3D, doors: Dictionary, skip := Callable(), title := "Merged leaf") -> int:
	# Plain materials that differ only in colour share a surface (_tint()) here too.
	var groups := {}
	var pending: Array = door.get_children()
	var to_door := door.global_transform.affine_inverse()
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if doors.has(node) or node.is_processing() or node.is_physics_processing() \
				or node.has_meta("keep_own_draw") or node.has_meta("word_key") or _skipped_scene(node) \
				or (node is Node3D and not (node as Node3D).visible) \
				or (skip.is_valid() and skip.call(node)):
			continue
		if node is MeshInstance3D:
			_collect_leaf(node as MeshInstance3D, to_door, groups, [], true)
		pending.append_array(node.get_children())
	var count := 0
	for key in groups:
		var entry: Dictionary = groups[key]
		if entry.nodes.size() < 2:
			continue
		var mesh := ArrayMesh.new()
		for surface_key in entry.surfaces:
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, entry.surfaces[surface_key])
			mesh.surface_set_material(mesh.get_surface_count() - 1, surface_key[0])
		var leaf := MeshInstance3D.new()
		leaf.name = title
		leaf.mesh = mesh
		leaf.cast_shadow = key[0]
		leaf.visibility_range_end = key[1]
		leaf.layers = key[2]
		leaf.set_meta("leaf_merge", true)
		door.add_child(leaf)
		for source: MeshInstance3D in entry.nodes:
			source.hide()
			source.set_meta("render_batched", true)
		count += entry.nodes.size()
		leaf_meshes += 1
	leaf_merged += count
	return count


# Adds a leaf mesh's surfaces, in door space, to the group of its shadow/range/layers setting
# (one surface per material and vertex format), or leaves it out when it cannot merge.
func _collect_leaf(node: MeshInstance3D, to_door: Transform3D, groups: Dictionary, group_key: Array = [], bake_colours := false) -> void:
	var mesh := node.mesh
	if mesh == null or mesh.get_surface_count() == 0 or node.skin != null or node.material_overlay != null or node.transparency != 0.0 \
			or mesh is ImmediateMesh:
		return
	var materials: Array = []
	var tints: Array = []
	for s in range(mesh.get_surface_count()):
		if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			return
		var material: Material = node.material_override
		if material == null and s < node.get_surface_override_material_count():
			material = node.get_surface_override_material(s)
		if material == null:
			material = mesh.surface_get_material(s)
		if material != null and (not material is BaseMaterial3D \
				or (material as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED):
			return
		# Projected or camera-facing materials depend on the mesh's own space: never merged.
		if material is BaseMaterial3D and (material.uv1_triplanar or material.uv2_triplanar \
				or material.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED):
			return
		materials.append(material)
		tints.append(_tint(material) if bake_colours else [])
	var pose := to_door * node.global_transform
	var normal_basis := pose.basis.inverse().transposed()
	var mirrored := pose.basis.determinant() < 0.0
	var conformal := pose.basis.is_conformal()
	var turn := Transform3D(normal_basis.orthonormalized(), Vector3.ZERO)
	var key := group_key if not group_key.is_empty() else [node.cast_shadow, node.visibility_range_end, node.layers]
	if not groups.has(key):
		groups[key] = {"surfaces": {}, "nodes": []}
	var entry: Dictionary = groups[key]
	for s in range(mesh.get_surface_count()):
		var source: Array = surface_arrays(mesh, s)
		if source.is_empty():
			continue
		var vertices: PackedVector3Array = source[Mesh.ARRAY_VERTEX]
		if vertices.is_empty() or source[Mesh.ARRAY_BONES] != null:
			continue
		# A colour-baked surface (_tint()) draws with its finish's shared material and its colour in
		# the vertices; it has no textures, so it needs no UVs or tangents.
		var tint: Array = tints[s]
		var has_uv: bool = source[Mesh.ARRAY_TEX_UV] != null and tint.is_empty()
		var has_color: bool = source[Mesh.ARRAY_COLOR] != null or not tint.is_empty()
		var has_tangent: bool = source[Mesh.ARRAY_TANGENT] != null and tint.is_empty()
		# A surface per material and vertex format (a material with no UVs never mixes with one that has them).
		var surface_key := [materials[s] if tint.is_empty() else tint[0], has_uv, has_color, has_tangent]
		if not entry.surfaces.has(surface_key):
			var empty: Array = []
			empty.resize(Mesh.ARRAY_MAX)
			empty[Mesh.ARRAY_VERTEX] = PackedVector3Array()
			empty[Mesh.ARRAY_NORMAL] = PackedVector3Array()
			empty[Mesh.ARRAY_INDEX] = PackedInt32Array()
			if has_uv: empty[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
			if has_color: empty[Mesh.ARRAY_COLOR] = PackedColorArray()
			if has_tangent: empty[Mesh.ARRAY_TANGENT] = PackedFloat32Array()
			entry.surfaces[surface_key] = empty
		var target: Array = entry.surfaces[surface_key]
		var count := vertices.size()
		var base: int = (target[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		# Whole arrays at once where the engine can (9 Dec 2026, lag fixes: the per-vertex loop was
		# most of a building's arrival on the web).
		var out_vertices: PackedVector3Array = target[Mesh.ARRAY_VERTEX]
		out_vertices.append_array(pose * vertices)
		target[Mesh.ARRAY_VERTEX] = out_vertices
		var out_normals: PackedVector3Array = target[Mesh.ARRAY_NORMAL]
		var normals: PackedVector3Array = source[Mesh.ARRAY_NORMAL] if source[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		if normals.size() == count and conformal:
			# Rotation and even scale: the normals turn with the pose and stay unit length.
			out_normals.append_array(turn * normals)
		else:
			for i in count:
				out_normals.append((normal_basis * normals[i]).normalized() if i < normals.size() else Vector3.UP)
		target[Mesh.ARRAY_NORMAL] = out_normals
		if has_uv:
			var uvs: PackedVector2Array = target[Mesh.ARRAY_TEX_UV]
			uvs.append_array(source[Mesh.ARRAY_TEX_UV])
			target[Mesh.ARRAY_TEX_UV] = uvs
		if has_color:
			var colors: PackedColorArray = target[Mesh.ARRAY_COLOR]
			if tint.is_empty():
				colors.append_array(source[Mesh.ARRAY_COLOR])
			else:
				# Albedo colour times the mesh's own colours where the material used them, in linear
				# light, stored as sRGB (the shared material reads them as sRGB).
				var own: PackedColorArray = source[Mesh.ARRAY_COLOR] if tint[2] and source[Mesh.ARRAY_COLOR] != null else PackedColorArray()
				if own.is_empty():
					var plain: Color = tint[1]
					plain.a = 1.0
					var fill := PackedColorArray()
					fill.resize(count)
					fill.fill(plain.linear_to_srgb())
					colors.append_array(fill)
				else:
					for i in count:
						var colour: Color = tint[1]
						if i < own.size():
							colour *= own[i].srgb_to_linear() if tint[3] else own[i]
						colour.a = 1.0
						colors.append(colour.linear_to_srgb())
			target[Mesh.ARRAY_COLOR] = colors
		if has_tangent:
			var tangents: PackedFloat32Array = target[Mesh.ARRAY_TANGENT]
			var from: PackedFloat32Array = source[Mesh.ARRAY_TANGENT]
			for i in range(0, from.size(), 4):
				var t := (pose.basis * Vector3(from[i], from[i + 1], from[i + 2])).normalized()
				tangents.append_array([t.x, t.y, t.z, -from[i + 3] if mirrored else from[i + 3]])
			target[Mesh.ARRAY_TANGENT] = tangents
		var indices: PackedInt32Array = target[Mesh.ARRAY_INDEX]
		var from_indices: PackedInt32Array = source[Mesh.ARRAY_INDEX] if source[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var corner_count: int = from_indices.size() if not from_indices.is_empty() else count
		corner_count -= corner_count % 3
		var start := indices.size()
		indices.resize(start + corner_count)
		# A mirrored pose turns the triangles inside out: keep their winding facing out.
		var second := 2 if mirrored else 1
		var third := 1 if mirrored else 2
		if from_indices.is_empty():
			for i in range(0, corner_count, 3):
				indices[start + i] = base + i
				indices[start + i + 1] = base + i + second
				indices[start + i + 2] = base + i + third
		else:
			for i in range(0, corner_count, 3):
				indices[start + i] = base + from_indices[i]
				indices[start + i + 1] = base + from_indices[i + second]
				indices[start + i + 2] = base + from_indices[i + third]
		target[Mesh.ARRAY_INDEX] = indices
	entry.nodes.append(node)


# Anything that moves, toggles or animates keeps its own draw. Pickable meshes may
# merge: interaction_controller shows a "render_batched" original while highlighted.
# A prop that only moves when used (the shower curtain, 12 Nov 2026) sets meta
# "keep_own_draw" on its root.
## Hides (on = false) or shows again the batched copies of every merged mesh under `root` (meta
## "render_batch": [batch, index]): the copy shrinks to nothing and comes back at its pose. For
## code that hides a static prop for a while (the welcome tutorial's mahjong table, 14 Nov 2026);
## hiding the prop's node alone leaves its merged copy drawn.
## Freed originals (free_original()) count too: their parent keeps their entries.
static func show_batched(root: Node, on: bool) -> void:
	var nodes: Array = root.find_children("*", "", true, false)
	nodes.append(root)
	for node in nodes:
		var entries: Array = node.get_meta("render_freed_batches", [])
		if node.has_meta("render_batch"):
			entries = entries + [node.get_meta("render_batch")]
		for entry in entries:
			if not is_instance_valid(entry[0]):
				continue
			# A unit leftover merge (index -1) is one mesh: while hidden, its other pieces draw
			# themselves again (their originals were only hidden).
			if int(entry[1]) < 0 and entry[0] is MeshInstance3D:
				var merged_node: MeshInstance3D = entry[0]
				merged_node.visible = on
				for source in merged_node.get_meta("merged_sources", []):
					if is_instance_valid(source) and source != root and not root.is_ancestor_of(source):
						source.visible = not on
				continue
			var batch := entry[0] as MultiMeshInstance3D
			if batch == null:
				continue
			var index := int(entry[1])
			# The pose is kept in the entry (an Array, shared with the meta) the first time.
			if entry.size() < 3:
				entry.append(batch.multimesh.get_instance_transform(index))
			var pose: Transform3D = entry[2]
			batch.multimesh.set_instance_transform(index, pose if on else Transform3D(Basis.from_scale(Vector3.ZERO), pose.origin))

## Whether batched originals are freed once indoor_visibility.gd has measured them: on the web
## while the minimap (which reads them) is off; VT_FREE_BATCHED=1 / 0 forces it (memory checks).
static func free_originals() -> bool:
	var forced := OS.get_environment("VT_FREE_BATCHED")
	if forced != "":
		return forced == "1"
	return OS.has_feature("web") and not Features.MINIMAP

## Whether the batched original `node` may be freed: a childless MeshInstance3D drawn by a static
## batch (meta "render_batch"; not a door leaf or the garden's), under no vocabulary word (meta
## "word_key": word pictures and poster close-ups copy a word's meshes) below `town`.
static func freeable(node: Node, town: Node) -> bool:
	if not node is MeshInstance3D or node.get_child_count() > 0 or not node.has_meta("render_batch") \
			or int(node.get_meta("render_batch")[1]) < 0:
		return false
	var up := node.get_parent()
	while up != null and up != town:
		if up.has_meta("word_key"):
			return false
		up = up.get_parent()
	return up == town

## Frees the batched original `node`; its parent keeps its batch entry for show_batched().
static func free_original(node: MeshInstance3D) -> void:
	var parent := node.get_parent()
	var kept: Array = parent.get_meta("render_freed_batches", [])
	kept.append(node.get_meta("render_batch"))
	parent.set_meta("render_freed_batches", kept)
	parent.remove_child(node)
	node.free()


func _dynamic(node: Node, doors: Dictionary) -> bool:
	return (node is PhysicsBody3D and not node is StaticBody3D) \
		or node.is_processing() or node.is_physics_processing() \
		or _skipped_scene(node) \
		or doors.has(node) \
		or node.has_meta("swivel") \
		or node.has_meta("keep_own_draw") \
		or str(node.name) in UNBATCHED_NAMES \
		or node is MultiMeshInstance3D \
		or node.has_meta("baked_merge")


func _collect(node: MeshInstance3D, town: Node3D, groups: Dictionary) -> void:
	var mesh := node.mesh
	if mesh == null or mesh.get_surface_count() == 0 or not node.visible or not node.is_visible_in_tree() or node.material_overlay != null \
			or node.skin != null or node.transparency != 0.0 or mesh is ImmediateMesh:
		return
	for i in range(node.get_surface_override_material_count()):
		if node.get_surface_override_material(i) != null:
			return
	# Batches only share pieces lit by exactly the same local lights, and pieces
	# reached by more than the renderer's per-object limit stay unmerged, so each
	# batch is shaded with the lights its pieces had.
	var lights := _lights_touching(node.global_transform * node.get_aabb())
	if lights.size() > _max_lights:
		return
	var pose: Transform3D = town.global_transform.affine_inverse() * node.global_transform
	# Same-coloured boxes, spheres and straight cylinders of any size share unit meshes.
	if node.material_override != null:
		var unit := _unit_mesh(mesh)
		if unit != null:
			pose.basis = pose.basis.scaled_local(_unit_scale(mesh))
			mesh = unit
	# Distance-culled groups use smaller cells so whole batches pop near the right range.
	var cell_size := BATCH_CELL if node.visibility_range_end == 0.0 else minf(BATCH_CELL, node.visibility_range_end * 0.2)
	var cell := Vector2i(floori(pose.origin.x / cell_size), floori(pose.origin.z / cell_size))
	# Plain materials that differ only in colour share their finish's material, with each piece's
	# colour in the batch's instance colours (_batch_tint()).
	var material := node.material_override
	var colour := Color.WHITE
	var tint := _batch_tint(node.material_override, mesh)
	if not tint.is_empty():
		material = tint[0]
		colour = tint[1]
	var key := [cell, material, mesh, node.cast_shadow, node.visibility_range_end, lights]
	if not groups.has(key):
		groups[key] = {"mesh": mesh, "material": material, "source": node, "poses": [], "nodes": [], "colours": [], "tinted": not tint.is_empty()}
	groups[key].poses.append(pose)
	groups[key].nodes.append(node)
	groups[key].colours.append(colour)


## Shared finishes for static batches (9 Dec 2026, lag fixes 2: one material for most of the
## town): [finish material, instance colour] for a node material _tint() can share, else []. The
## finish reads its colour from the vertex colour, which a MultiMesh multiplies by the instance
## colour, so batches of one mesh in several colours are one draw. The colour is the albedo in
## sRGB (the finish reads colours as sRGB). Left out: meshes with their own vertex colours unless
## the material used them as sRGB (the finish would read them differently).
## VT_TINT_BATCHES=0 / ?skip=tint turns it off (measuring).
func _batch_tint(material: Material, mesh: Mesh) -> Array:
	if material == null or not tint_batches:
		return []
	var tint := _tint(material)
	if tint.is_empty():
		return []
	var own_colours := false
	if mesh is ArrayMesh:
		for s in mesh.get_surface_count():
			if (mesh as ArrayMesh).surface_get_format(s) & Mesh.ARRAY_FORMAT_COLOR:
				own_colours = true
	if own_colours and not (tint[2] and tint[3]):
		return []
	var colour: Color = (tint[1] as Color).linear_to_srgb()
	colour.a = 1.0
	return [tint[0], colour]


func _index_lights(town: Node3D) -> void:
	_max_lights = ProjectSettings.get_setting("rendering/limits/opengl/max_lights_per_object", 8)
	for light in town.get_tree().root.find_children("*", "Light3D", true, false):
		_index_light(light)


func _index_light(light: Light3D) -> void:
	if light is DirectionalLight3D or not light.is_visible_in_tree():
		return
	var reach: float = light.omni_range if light is OmniLight3D else light.spot_range
	var centre: Vector3 = light.global_position
	for x in range(floori((centre.x - reach) / BATCH_CELL), floori((centre.x + reach) / BATCH_CELL) + 1):
		for z in range(floori((centre.z - reach) / BATCH_CELL), floori((centre.z + reach) / BATCH_CELL) + 1):
			var cell := Vector2i(x, z)
			if not _light_cells.has(cell):
				_light_cells[cell] = []
			_light_cells[cell].append(light)


# Sorted instance ids of the omni/spot lights whose range reaches the box.
func _lights_touching(box: AABB) -> Array:
	var found := {}
	for x in range(floori(box.position.x / BATCH_CELL), floori(box.end.x / BATCH_CELL) + 1):
		for z in range(floori(box.position.z / BATCH_CELL), floori(box.end.z / BATCH_CELL) + 1):
			for light in _light_cells.get(Vector2i(x, z), []):
				var reach: float = light.omni_range if light is OmniLight3D else light.spot_range
				var centre: Vector3 = light.global_position
				var nearest := centre.clamp(box.position, box.end)
				if nearest.distance_to(centre) <= reach:
					found[light.get_instance_id()] = true
	var ids := found.keys()
	ids.sort()
	return ids


func _unit_mesh(mesh: Mesh) -> Mesh:
	if mesh is BoxMesh:
		if mesh.subdivide_width != 0 or mesh.subdivide_height != 0 or mesh.subdivide_depth != 0:
			return null
		return _unit_box
	var key: Array
	if mesh is SphereMesh and not mesh.is_hemisphere and is_equal_approx(mesh.height, mesh.radius * 2.0):
		key = ["sphere", mesh.radial_segments, mesh.rings]
	elif mesh is CylinderMesh and is_equal_approx(mesh.top_radius, mesh.bottom_radius) and mesh.rings == 4 \
			and mesh.cap_top and mesh.cap_bottom:
		key = ["cylinder", mesh.radial_segments]
	else:
		return null
	if not _unit_meshes.has(key):
		var unit: PrimitiveMesh
		if mesh is SphereMesh:
			unit = SphereMesh.new()
			unit.radius = 1.0
			unit.height = 2.0
			unit.rings = mesh.rings
		else:
			unit = CylinderMesh.new()
			unit.top_radius = 1.0
			unit.bottom_radius = 1.0
			unit.height = 1.0
		unit.radial_segments = mesh.radial_segments
		_unit_meshes[key] = unit
	return _unit_meshes[key]


func _unit_scale(mesh: Mesh) -> Vector3:
	if mesh is BoxMesh:
		return mesh.size
	if mesh is SphereMesh:
		return Vector3.ONE * mesh.radius
	return Vector3(mesh.top_radius, mesh.height, mesh.top_radius)


func _skipped_scene(node: Node) -> bool:
	var path := node.scene_file_path
	if path == "":
		return false
	for dir in SKIPPED_SCENE_DIRS:
		if path.begins_with(dir):
			return true
	return false
