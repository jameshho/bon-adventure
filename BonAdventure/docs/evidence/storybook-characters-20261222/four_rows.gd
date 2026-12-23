extends SceneTree
# -- dir= before=<tag> after=<tag> out=
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1); o[kv[0]] = kv[1]
	const W := 3780; const H := 440; const L := 330; const T := 90
	var vp := SubViewport.new(); vp.size = Vector2i(W + L, T + 4 * (H + 14)); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var bg := ColorRect.new(); bg.color = Color("fff7e8"); bg.size = vp.size; vp.add_child(bg)
	var font: Font = load(o.font)
	var names := ["BonBon", "Leo", "Bruno", "Miso", "Sam", "Poppy", "Twinkle", "Cocodrilo", "Sunny"]
	for i in 9: text(vp, font, names[i], Rect2(L + i * 420, 0, 420, T), 46)
	var rows := [["Front\nbefore", o.before, "lineup"], ["Side\nbefore", o.before, "lineside"], ["Front\nafter", o.after, "lineup"], ["Side\nafter", o.after, "lineside"]]
	for i in 4:
		var y := T + i * (H + 14)
		var img := Image.load_from_file("%s/%s-%s.png" % [o.dir, rows[i][1], rows[i][2]])
		var t := TextureRect.new(); t.texture = ImageTexture.create_from_image(img.get_region(Rect2i(0, 100, W, H))); t.position = Vector2(L, y); vp.add_child(t)
		text(vp, font, rows[i][0], Rect2(0, y, L, H), 60)
	for i in 4: await process_frame
	RenderingServer.force_draw(false)
	vp.get_texture().get_image().save_png(o.out); print("saved"); quit()
func text(p: Node, f: Font, s: String, r: Rect2, size: int) -> void:
	var l := Label.new(); l.text = s; l.position = r.position; l.size = r.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", Color("51382f")); p.add_child(l)
