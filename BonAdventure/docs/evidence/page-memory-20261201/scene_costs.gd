extends SceneTree
## Static memory of each building unit's scene (1 Dec 2026; README.md in this folder): the
## PackedScene that load() parses (held while the unit is instanced), its instance before it
## enters the tree, and the instance in the tree (its scripts' _ready(): plush sculpting, labels).
## Then the unit and its PackedScene are let go, as the game does, so "left after free" is what
## stays: caches and script side effects (run without Main, so errors about 'seating' are
## expected). "glyphs" is the CPU-side glyph cache images of every font Label3Ds used so far.
## Not headless: the dummy renderer keeps every mesh's data in static memory.
## HOME=<scratch>/home godot --audio-driver Dummy --path . --script res://docs/evidence/page-memory-20261201/scene_costs.gd
const ModularTown := preload("res://scripts/world/modular_town.gd")

func _initialize() -> void:
	run.call_deferred()

func mb(bytes: float) -> String:
	return "%6.1f" % (bytes / 1048576.0)

var fonts := {}

func glyph_bytes() -> int:
	for label in root.find_children("*", "Label3D", true, false):
		var font: Font = label.font if label.font else ThemeDB.fallback_font
		while font is FontVariation and font.base_font:
			font = font.base_font
		if font is FontFile:
			fonts[font.get_instance_id()] = font
	var total := 0
	for id in fonts:
		var font: FontFile = fonts[id]
		for cache in font.get_cache_count():
			for size in font.get_size_cache_list(cache):
				for t in font.get_texture_count(cache, size):
					var image := font.get_texture_image(cache, size, t)
					if image:
						total += image.get_data_size()
	return total

func run() -> void:
	await process_frame
	var keys: Array = ["base"]
	keys.append_array(ModularTown.registry().keys())
	var total := [0, 0, 0, 0]
	for key in keys:
		var path := "%s%s.%s" % [ModularTown.FOLDER, key, ModularTown.EXTENSION]
		if not ResourceLoader.exists(path):
			continue
		var s0 := OS.get_static_memory_usage()
		var scene := load(path) as PackedScene
		var s1 := OS.get_static_memory_usage()
		var node := scene.instantiate()
		var s2 := OS.get_static_memory_usage()
		root.add_child(node)
		await process_frame
		var s3 := OS.get_static_memory_usage()
		var node_count := scene.get_state().get_node_count()
		var glyphs := glyph_bytes()
		node.free()
		scene = null
		await process_frame
		var s4 := OS.get_static_memory_usage()
		total[0] += s1 - s0
		total[1] += s2 - s1
		total[2] += s3 - s2
		total[3] += s4 - s0
		print("SCENE %-12s cached PackedScene %s MB  instance %s MB  in tree %s MB  left after free %s MB  glyphs so far %s MB  (%d nodes)" % [
			key, mb(s1 - s0), mb(s2 - s1), mb(s3 - s2), mb(s4 - s0), mb(glyphs), node_count])
	print("SCENE all          cached PackedScene %s MB  instance %s MB  in tree %s MB  left after free %s MB" % [mb(total[0]), mb(total[1]), mb(total[2]), mb(total[3])])
	quit()
