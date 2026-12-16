extends SceneTree
## The school seen from straight above with its roofs, ceilings and anything higher than CUT
## hidden, for the user to redraw the floor plan (user, 15 Dec 2026: "take a picture of the school
## top down view without the roof ... the school is still very confusing ... hard to navigate").
## Saves plan_top.png (orthographic, north up, 1 px = SCALE m) and plan_tilt.png (from the front,
## leaning) into this folder. Static batches are off (main's "editing_snapshot") so pieces can hide.
## HOME=<scratch>/home VT_FOCUS=school VT_SPAWN=none godot --path . --audio-driver Dummy \
##   --always-on-top --script res://docs/evidence/school-floor-plan-20261215/plan.gd
const OUT := "res://docs/evidence/school-floor-plan-20261215"
## The school's closed boxes span x -17.5..37.5, z 221..293.5 (town metres, data/buildings.json).
const MIN := Vector2(-19.5, 219.0)
const MAX := Vector2(39.5, 295.5)
const CUT := 1.8
const PX_PER_M := 24.0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.set_meta("editing_snapshot", true)
	root.add_child(main)
	var town: Node3D = main.get_node("Apartment")
	var ends := Time.get_ticks_msec() + 180000
	while not main.pending_units.is_empty() and Time.get_ticks_msec() < ends:
		await process_frame
	for i in 20:
		await process_frame
	main.day_night.set_time(12.0 * 60.0)
	main.day_night.pause()
	main.player.visible = false
	var cut_y := town.to_global(Vector3(0, CUT, 0)).y
	var parts: Array = []
	for part in ["RelocatedSites/School", "Buildings/School", "Map facades/SCHOOL", "RelocatedSites/Library", "Map facades/LIBRARY"]:
		if town.has_node(part):
			parts.append(town.get_node(part))
	# Whole pieces above the cut hide; baked pieces that hold walls, ceilings and roof in one mesh
	# are cut at CUT by a shader (each surface keeps its colour).
	var clip := Shader.new()
	clip.code = """shader_type spatial;
render_mode cull_disabled;
uniform vec4 colour : source_color = vec4(1.0);
uniform bool use_vertex = false;
uniform float cut_y = 3.0;
varying float world_y;
void vertex() { world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
void fragment() {
	if (world_y > cut_y) discard;
	ALBEDO = colour.rgb * (use_vertex ? COLOR.rgb : vec3(1.0));
	ROUGHNESS = 0.9;
}"""
	var hidden := 0
	var clipped := 0
	for node in parts:
		for v in node.find_children("*", "VisualInstance3D", true, false):
			if not (v is GeometryInstance3D or v is Label3D):
				continue
			var box: AABB = v.global_transform * v.get_aabb()
			if box.position.y > cut_y or str(v.name).begins_with("Far stand-in"):
				v.visible = false
				hidden += 1
			elif box.end.y > cut_y and v is MeshInstance3D and v.mesh != null:
				for i in v.mesh.get_surface_count():
					var was: Material = v.get_active_material(i)
					var m := ShaderMaterial.new()
					m.shader = clip
					m.set_shader_parameter("cut_y", cut_y)
					if was is BaseMaterial3D:
						m.set_shader_parameter("colour", was.albedo_color)
						m.set_shader_parameter("use_vertex", was.vertex_color_use_as_albedo)
					v.set_surface_override_material(i, m)
				clipped += 1
	# Walls in dark grey: where an upright face crosses the cut, a band 0.22 m wide, drawn flat.
	var wall_mat := StandardMaterial3D.new()
	wall_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wall_mat.albedo_color = Color("3b4a52")
	wall_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var verts := PackedVector3Array()
	var walls := 0
	for node in parts:
		for v in node.find_children("*", "MeshInstance3D", true, false):
			if not v.visible or v.mesh == null:
				continue
			var box: AABB = v.global_transform * v.get_aabb()
			if box.position.y > cut_y or box.end.y < cut_y:
				continue
			var xf: Transform3D = v.global_transform
			for si in v.mesh.get_surface_count():
				var arr: Array = v.mesh.surface_get_arrays(si)
				var pv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				var count := idx.size() if idx.size() > 0 else pv.size()
				for t in range(0, count - 2, 3):
					var p := [xf * pv[idx[t] if idx.size() > 0 else t], xf * pv[idx[t + 1] if idx.size() > 0 else t + 1], xf * pv[idx[t + 2] if idx.size() > 0 else t + 2]]
					var n: Vector3 = (p[1] - p[0]).cross(p[2] - p[0])
					if n.length() < 1e-6 or absf(n.normalized().y) > 0.2:
						continue
					var hits: Array = []
					for e in 3:
						var p0: Vector3 = p[e]
						var p1: Vector3 = p[(e + 1) % 3]
						if (p0.y - cut_y) * (p1.y - cut_y) < 0.0:
							hits.append(p0.lerp(p1, (cut_y - p0.y) / (p1.y - p0.y)))
					if hits.size() != 2:
						continue
					var h0: Vector3 = hits[0]
					var h1: Vector3 = hits[1]
					var dir := Vector3(h1.x - h0.x, 0, h1.z - h0.z)
					if dir.length() < 0.05:
						continue
					var side := Vector3(-dir.z, 0, dir.x).normalized() * 0.11
					var y := cut_y - 0.02
					var a0 := Vector3(h0.x, y, h0.z) - side
					var a1 := Vector3(h0.x, y, h0.z) + side
					var b0 := Vector3(h1.x, y, h1.z) - side
					var b1 := Vector3(h1.x, y, h1.z) + side
					verts.append_array([a0, a1, b1, a0, b1, b0])
					walls += 1
	var lines := ArrayMesh.new()
	var la := []
	la.resize(Mesh.ARRAY_MAX)
	la[Mesh.ARRAY_VERTEX] = verts
	if verts.size() > 0:
		lines.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, la)
	var lines_node := MeshInstance3D.new()
	lines_node.mesh = lines
	lines_node.material_override = wall_mat
	root.add_child(lines_node)
	# Room names in English, placed by hand from the 15 Dec picture (pixels of a 1079 px wide copy)
	# and the room signs (school.gd _gu_signs).
	var north_dir := (town.to_global(Vector3(0, 0, 1)) - town.to_global(Vector3.ZERO)).normalized()
	var k := (MAX.x - MIN.x) * PX_PER_M / 1079.0
	for r in [["Pool", 420, 200], ["Showers", 115, 150], ["Sports hall", 915, 300], ["Restrooms", 145, 440], ["Canteen", 520, 500], ["Nurse", 145, 620], ["Library", 145, 840], ["Courtyard", 330, 800], ["Art", 915, 850], ["Corridor", 270, 1005], ["Corridor", 800, 1005], ["Music", 180, 1300], ["Science", 415, 1225], ["Entrance\nhall", 540, 1180], ["Classroom", 665, 1300], ["Computers", 900, 1100], ["Front door", 540, 1385]]:
		var label := Label3D.new()
		label.text = r[0]
		label.font_size = 96
		label.pixel_size = 0.014
		label.outline_size = 24
		label.modulate = Color("1f3a44")
		label.outline_modulate = Color(1, 1, 1, 0.9)
		label.shaded = false
		root.add_child(label)
		var at := town.to_global(Vector3(MAX.x - r[1] * k / PX_PER_M, CUT + 0.5, MAX.y - r[2] * k / PX_PER_M))
		label.global_transform = Transform3D(Basis(north_dir.cross(Vector3.UP), north_dir, Vector3.UP), at)
	print("hidden above %.1f m: %d pieces, %d cut, %d walls drawn" % [CUT, hidden, clipped, walls])
	# Trees and lamps round the school would cover its edges.
	var a := town.to_global(Vector3(MIN.x, 0, MIN.y))
	var b := town.to_global(Vector3(MAX.x, 0, MAX.y))
	var centre := (a + b) * 0.5
	var size_w := absf(b.x - a.x)
	var size_h := absf(b.z - a.z)
	var px := Vector2i(int((MAX.x - MIN.x) * PX_PER_M), int((MAX.y - MIN.y) * PX_PER_M))
	var view := SubViewport.new()
	view.size = px
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	root.add_child(view)
	var cam := Camera3D.new()
	view.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(size_h, size_w * px.y / float(px.x))
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.05
	cam.far = 400.0
	cam.global_position = centre + Vector3(0, 120, 0)
	# North (+Z in town) at the top of the picture.
	var north := (town.to_global(Vector3(0, 0, 1)) - town.to_global(Vector3.ZERO)).normalized()
	cam.look_at_from_position(cam.global_position, centre, north)
	cam.current = true
	for i in 30:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := view.get_texture().get_image()
	# +X is west in town: with north up, west must be on the left; flip if the camera put it right.
	var west_px := cam.unproject_position(town.to_global(Vector3(MAX.x, 0, (MIN.y + MAX.y) * 0.5)))
	print("west edge at x px %.0f of %d" % [west_px.x, px.x])
	img.save_png(ProjectSettings.globalize_path(OUT + "/plan_top.png"))
	# Leaning view from the front (south) for depth.
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 50.0
	var front := town.to_global(Vector3((MIN.x + MAX.x) * 0.5, 55, MIN.y - 35))
	cam.look_at_from_position(front, town.to_global(Vector3((MIN.x + MAX.x) * 0.5, 0, 262)), Vector3.UP)
	for i in 20:
		await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + "/plan_tilt.png"))
	print("FLOOR PLAN PICTURES: done")
	quit(0)
