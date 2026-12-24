extends SceneTree
## file of views: name|node|ex,ey,ez|tx,ty,tz ; top views: name|TOP|cx,y,cz|size
var out := ""; var tag := "b"; var views := ""
func _initialize(): run.call_deferred()
func frames(n):
	for i in n: await process_frame
func v3(s): var p = s.split(","); return Vector3(float(p[0]),float(p[1]),float(p[2]))
func run():
	var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		if a.begins_with("tag="): tag = a.substr(4)
		if a.begins_with("views="): views = a.substr(6)
		if a.begins_with("only="): only = a.substr(5).split(",")
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(110)
	var town: Node3D = game.apartment
	var cam := Camera3D.new(); cam.near=.05; cam.far=400; cam.fov=68
	game.add_child(cam)
	game.day_night.pause(); game.day_night.set_time(11*60)
	game.hud.hide(); game.interaction.set_physics_process(false)
	game.player.visible=false; game.player.set_physics_process(false)
	for line in FileAccess.get_file_as_string(views).split("\n", false):
		if line.begins_with("#"): continue
		var p = line.split("|")
		if not (only.is_empty() or only[0]=="") and not Array(only).any(func(q): return p[0].begins_with(q)): continue
		var node: Node3D = town if p[1] in ["","TOP"] else town.get_node(p[1])
		var e := node.to_global(v3(p[2]))
		game.player.global_position = e - Vector3.UP*1.6
		cam.current = true
		if p[1]=="TOP":
			cam.projection=Camera3D.PROJECTION_ORTHOGONAL; cam.size=float(p[3])*1.3
			cam.look_at_from_position(e, e+Vector3.DOWN, Vector3(0,0,1))
			game.player.global_position = e - Vector3.UP*2.8
		else:
			cam.projection=Camera3D.PROJECTION_PERSPECTIVE
			cam.look_at_from_position(e, node.to_global(v3(p[3])))
		await frames(45)
		for i in 6: RenderingServer.force_draw(false)
		if OS.get_environment("LIST") != "":
			var f := FileAccess.open("%s/%s_%s.lst" % [out,tag,p[0]], FileAccess.WRITE)
			for n in root.find_children("*","GeometryInstance3D",true,false):
				if not n.is_visible_in_tree(): continue
				var box: AABB = n.global_transform * n.get_aabb()
				var d := cam.global_position.distance_to(box.get_center())
				if n.visibility_range_end > 0 and d > n.visibility_range_end: continue
				var seen := true
				for pl in cam.get_frustum():
					if pl.is_point_over(box.get_support(-pl.normal)): seen=false
				if not seen: continue
				var su := 1
				if n is MeshInstance3D and n.mesh: su=n.mesh.get_surface_count()
				elif n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh: su=n.multimesh.mesh.get_surface_count()
				var me = n.mesh if n is MeshInstance3D else (n.multimesh.mesh if n is MultiMeshInstance3D and n.multimesh else null)
				var tr := 0
				if me:
					for q in me.get_surface_count():
						var ar = me.surface_get_arrays(q)
						tr += (ar[Mesh.ARRAY_INDEX].size() if ar[Mesh.ARRAY_INDEX] != null else ar[0].size()) / 3
					if n is MultiMeshInstance3D: tr *= n.multimesh.instance_count
				f.store_line("%d %d %s %s" % [tr, su, str(root.get_path_to(n)).replace("Main/Apartment/",""), (n.get_meta("merged_sources").size() if n.has_meta("merged_sources") else "")])
		var im := root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8)
		im.save_jpg("%s/%s_%s.jpg" % [out,tag,p[0]], .88)
		print("VIEW %s: draws %d, triangles %d" % [p[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	print("CAPTURE DONE"); quit()
