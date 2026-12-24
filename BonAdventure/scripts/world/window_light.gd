extends RefCounted
## Windows glow warm in the evening and at night (Judgment looks round, 23 Dec 2026). Nothing is added to
## the picture: the glass that is there changes colour. See-through panes (window_glass.gdshader) read the global
## `windows_lit`; opaque panes ("Window glass..." materials) get an emission that day_night.gd turns up with the lamps.
const LEVEL := &"windows_lit"
const WARM := Color("ffc266")
const ENERGY := .8
const MARK := &"window_light"
static var _panes: Array[WeakRef] = []

## Marks the opaque glass under `root` before render_culling.gd batches it.
static func bind(root: Node) -> void:
	for node: GeometryInstance3D in root.find_children("*", "GeometryInstance3D", true, false):
		if node.material_override != null:
			_mark(node.material_override)
		elif node is MeshInstance3D and node.mesh != null:
			for i in node.mesh.get_surface_count():
				_mark(node.get_active_material(i))

static func _mark(material: Material) -> void:
	if not material is StandardMaterial3D or material.has_meta(MARK) or not material.resource_name.begins_with("Window glass"):
		return
	material.set_meta(MARK, true)
	material.emission_enabled = true
	material.emission = WARM
	material.emission_energy_multiplier = 0.0
	keep(material)

## Also called by render_culling.gd for the shared copy that a batch of panes draws with.
static func keep(material: Material) -> void:
	if material.has_meta(MARK):
		_panes.append(weakref(material))

## `level` 0 to 1; opaque panes stay plain while the player is in a room and sees their inner side.
static func show(level: float, indoor: float) -> void:
	RenderingServer.global_shader_parameter_set(LEVEL, level)
	for i in range(_panes.size() - 1, -1, -1):
		var pane := _panes[i].get_ref() as StandardMaterial3D
		if pane == null:
			_panes.remove_at(i)
		else:
			pane.emission_energy_multiplier = level * (1.0 - indoor) * ENERGY
