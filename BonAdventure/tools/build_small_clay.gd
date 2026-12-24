extends SceneTree
## Builds the small clay animals designed in the project (scripts/characters/small_clay.gd) into
## scenes/animals/<animal>_clay_rigged.scn with meshes in clay_meshes/<animal>_rig/:
##   godot --headless --path . --script res://tools/build_small_clay.gd -- cat rabbit field_mouse
##   godot --headless --path . --script res://tools/animal_far.gd -- cat_rig rabbit_rig field_mouse_rig
## The skin is lightened with tools/lighten_clay.gd (painted edges stay) and rigged by
## clay_rig.gd in one go, so there is no still display to keep. `--draft <folder>` only saves the
## unlightened model there for a quick look.
const Lighten := preload("res://tools/lighten_clay.gd")
const Bake := preload("res://tools/clay_rig_bake.gd")
const Palette := preload("res://tools/material_palette.gd")
const LIMIT := .0011

func _initialize() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var draft := ""
	if args.has("--draft"):
		draft = args[args.find("--draft") + 1]
		args.resize(args.find("--draft"))
	for animal: String in args:
		var script: GDScript = load("res://scripts/characters/%s_clay.gd" % animal)
		if script == null or not script.can_instantiate():
			quit(1)
			return
		var maker = script.new()
		var display: Node3D = maker.build_display()
		# The two looks (matte clay, glossy eyes) are the town palette's files, shared by all of them.
		var palette := Palette.new()
		for mi: MeshInstance3D in display.find_children("*", "MeshInstance3D", true, false):
			mi.material_override = palette.shared(mi.material_override)
		if draft != "":
			var scene := PackedScene.new()
			scene.pack(display)
			ResourceSaver.save(scene, "%s/%s.scn" % [draft, animal], ResourceSaver.FLAG_COMPRESS)
			continue
		var body: MeshInstance3D = display.get_node("Body")
		var full := body.mesh.surface_get_arrays(0)
		var thin := Lighten.thin(full, LIMIT, maker.SIZE)
		print("%s skin: %d -> %d triangles" % [animal, full[Mesh.ARRAY_INDEX].size() / 3, thin[Mesh.ARRAY_INDEX].size() / 3])
		body.mesh = ArrayMesh.new()
		body.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, thin)
		if Bake.bake(animal, maker.title() + "ClayRigged", display, maker.rig_spec(), maker.rig().settings, "tools/build_small_clay.gd") != OK:
			quit(1)
			return
		display.free()
	quit()
