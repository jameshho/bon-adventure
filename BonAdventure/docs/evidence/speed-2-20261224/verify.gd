extends SceneTree
## Second speed round (README.md here): the frame limit always comes back, words leave and return with a
## building, a plush gives up and gets back its meshes a few per frame, every clay animal keeps its near shape.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 VT_PHONE=1 godot --path . --audio-driver Dummy --script res://docs/evidence/speed-2-20261224/verify.gd
const FrameLimit := preload("res://scripts/core/frame_limit.gd")
const SculptCache := preload("res://scripts/characters/sculpt_cache.gd")
const FarPlushMeshes := preload("res://scripts/characters/far_plush_meshes.gd")
const MESHES := "res://scenes/animals/clay_meshes/"
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	failures += 0 if ok else 1
	print(("PASS " if ok else "FAIL ") + label)

func screen() -> Node:
	var node := Node.new()
	root.add_child(node)
	return node

func run() -> void:
	# The frame limit.
	Engine.max_fps = 30
	var one := screen()
	FrameLimit.lift(one)
	check(Engine.max_fps == 0, "no limit while loading")
	FrameLimit.restore(one)
	check(Engine.max_fps == 30, "back after loading")
	one.free()
	check(Engine.max_fps == 30, "and it stays when the screen goes")
	one = screen()
	FrameLimit.lift(one)
	one.free()
	check(Engine.max_fps == 30, "back when loading is broken off")
	one = screen()
	var two := screen()
	FrameLimit.lift(one)
	FrameLimit.lift(two)
	FrameLimit.restore(one)
	check(Engine.max_fps == 0, "two screens: not yet")
	two.free()
	check(Engine.max_fps == 30, "two screens: back after the last")
	FrameLimit.lift(one)
	Engine.max_fps = 45
	FrameLimit.restore(one)
	check(Engine.max_fps == 45, "a limit set meanwhile stays")
	Engine.max_fps = 30
	FrameLimit.lift(one)
	FrameLimit.lift(one)
	FrameLimit.restore(one)
	FrameLimit.restore(one)
	check(Engine.max_fps == 30, "asked twice, given back once")
	one.free()

	# The far versions.
	var with_far := 0
	var wrong: Array = []
	for folder in DirAccess.get_directories_at(MESHES):
		if not (folder.ends_with("_rig") or folder in ["hen", "chick", "rooster", "monkey"]):
			continue
		var found := false
		for file in DirAccess.get_files_at(MESHES + folder):
			var mesh := load(MESHES + folder + "/" + file) as ArrayMesh if file.ends_with(".res") else null
			if mesh == null:
				continue
			for surface: Dictionary in mesh.get("_surfaces"):
				if not surface.has("lods"):
					continue
				found = true
				var wide: bool = int(surface.vertex_count) > 65536
				var far: PackedByteArray = surface.lods[1]
				var most := 0
				for k in range(0, far.size(), 4 if wide else 2):
					most = maxi(most, far.decode_u32(k) if wide else far.decode_u16(k))
				if most >= int(surface.vertex_count) or far.size() >= (surface.index_data as PackedByteArray).size() / 2 + 1:
					wrong.append(folder + "/" + file)
		with_far += int(found)
	check(with_far == 25 and wrong.is_empty(), "%d animals have a far version, all of them sound %s" % [with_far, wrong])

	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	while main.closed_buildings == null or main.closed_buildings._zone == null:
		await process_frame
	for key in main.closed_buildings.copies:
		main.closed_buildings._free(key)

	# Words of a building that leaves and returns.
	var words: RefCounted = main.area_vocabulary
	await main.ensure_unit("police")
	for i in 30: await process_frame
	# Once round first: what the start built in one go is counted a little differently.
	main.remove_unit("police", 0.0)
	await main.add_unit("police")
	for i in 30: await process_frame
	var before := [words.assignments.size(), words.targets.size(), words.groups.values().map(func(list) -> int: return list.size())]
	var parts: Array = preload("res://scripts/world/modular_town.gd").unit_parts(main.apartment, "police")
	var expected := {}
	for key in words.targets:
		var kept: Array = words.targets[key].filter(func(t) -> bool: return not parts.any(func(p) -> bool: return p == t or p.is_ancestor_of(t)))
		if not kept.is_empty(): expected[key] = kept
	words.remove(parts)
	check(words.targets == expected, "remove() leaves exactly the other buildings' words (%d of %d)" % [expected.size(), before[1]])
	check(words.assignments.keys().all(func(t) -> bool: return not parts.any(func(p) -> bool: return p == t or p.is_ancestor_of(t))), "none of its places is left")
	main.remove_unit("police", 0.0)
	await main.add_unit("police")
	for i in 30: await process_frame
	var after := [words.assignments.size(), words.targets.size(), words.groups.values().map(func(list) -> int: return list.size())]
	check(after == before, "back: the same numbers of places, words and words per area (%d, %d)" % [after[0], after[1]])
	if after != before: print(before, after)

	# A plush goes far and comes back.
	var node := FarPlushMeshes.new()
	node.setup(main)
	main.add_child(node)
	var plush: Node3D = null
	for character in node._characters():
		if plush == null or character.global_position.distance_to(main.player.global_position) < plush.global_position.distance_to(main.player.global_position):
			plush = character
	var meshes := func() -> Array:
		return plush.find_children("*", "MeshInstance3D", true, false).filter(func(m) -> bool: return m.mesh != null)
	var full: int = meshes.call().size()
	main.player.set_physics_process(false)
	var home: Vector3 = plush.global_position
	main.player.global_position = home + Vector3(0, 130, 130)
	main.player.reset_camera()
	var frames := 0
	while not SculptCache.is_stripped(plush) and frames < 1500:
		await process_frame
		frames += 1
	check(SculptCache.is_stripped(plush) and meshes.call().is_empty(), "%s gives up its %d meshes when far" % [plush.name, full])
	main.player.global_position = home + Vector3(0, 0, 56)
	main.player.reset_camera()
	frames = 0
	var halves := 0
	while SculptCache.is_stripped(plush) and frames < 2000:
		halves += int(not meshes.call().is_empty())
		await process_frame
		frames += 1
	check(meshes.call().size() == full and halves == 0 and frames > 0, "and has all %d back %d frames after it is near, never half of them" % [full, frames])

	# Loading a closed building while the whole town goes away (switching profile).
	var limit := Engine.max_fps
	main.closed_buildings._load("bakery", main.closed_buildings._screen())
	await process_frame
	check(Engine.max_fps == 0, "no limit while a building loads")
	main.queue_free()
	for i in 5: await process_frame
	check(Engine.max_fps == limit and limit > 0, "the town went away while loading: the limit (%d) is back" % limit)
	print("SPEED 2 CHECK: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
