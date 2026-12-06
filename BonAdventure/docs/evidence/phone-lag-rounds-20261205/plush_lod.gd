extends SceneTree
## Round 5 look check (5 Dec 2026): plush characters with the engine's mesh detail levels
## (sculpt_cache.gd _add_lods()) next to full detail (mesh_lod_threshold 0), at 3, 6, 12 and 20 m,
## at the phone's 3D scale x0.5. Saves lod_<character>_<metres>m_<t threshold|full>.png here and prints
## the triangles drawn.
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 godot --audio-driver Dummy --path . --resolution 1560x720 --script res://docs/evidence/phone-lag-rounds-20261205/plush_lod.gd
const SculptCache := preload("res://scripts/characters/sculpt_cache.gd")
const OUT := "res://docs/evidence/phone-lag-rounds-20261205/"
const DISTANCES := [3.0, 8.0]
## mesh_lod_threshold values compared (0 = full detail).
const THRESHOLDS := [1.0, 0.0]
var game: Node

func _initialize(): run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	while root.get_viewport().disable_3d or game.get("player") == null:
		await process_frame
	await frames(240)
	game.day_night.set_time(14.0 * 60.0)
	game.day_night.pause()
	root.get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	root.get_viewport().scaling_3d_scale = 0.5
	var player: Node3D = game.player
	var picked: Array = []
	var characters: Array = SculptCache.built_characters().filter(func(n) -> bool:
		return n is Node3D and n.is_inside_tree() and game.apartment.is_ancestor_of(n) and n.is_visible_in_tree())
	characters.sort_custom(func(a, b) -> bool: return a.global_position.distance_to(player.global_position) < b.global_position.distance_to(player.global_position))
	picked = characters.slice(0, 3)
	var camera := Camera3D.new()
	camera.fov = 60.0
	root.add_child(camera)
	camera.make_current()
	for character: Node3D in picked:
		var front := character.global_basis.z.normalized()
		front.y = 0.0
		var target := character.global_position + Vector3(0, 0.6, 0)
		for metres in DISTANCES:
			camera.global_position = target + front.normalized() * metres + Vector3(0, 0.4, 0)
			camera.look_at(target)
			for threshold in THRESHOLDS:
				var mode := "full" if threshold == 0.0 else "t%.2f" % threshold
				root.get_viewport().mesh_lod_threshold = threshold
				await frames(20)
				var tris := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
				var name := "lod_%s_%dm_%s.png" % [String(character.name).to_snake_case(), int(metres), mode]
				root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + name))
				print("PLUSH LOD %s %d m %s: %d triangles" % [character.name, int(metres), mode, tris])
	quit(0)
