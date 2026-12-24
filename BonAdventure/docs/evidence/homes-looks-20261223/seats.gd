extends SceneTree
## Every seat and bed the running town offers in the five buildings: place and facing, one line each.
## Run with the old and the new scenes in place and compare the two lists (a bed's lying spot is measured from its meshes).
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none godot --headless --path . --script res://docs/evidence/homes-looks-20261223/seats.gd
func _initialize(): go()
func go():
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 240: await process_frame
	for seat in main.seating.seats:
		if is_instance_valid(seat.node):
			print("SEAT %s | %s | %.2f %.2f %.2f | %.2f %.2f %.2f" % [main.get_path_to(seat.node), seat.get("label", ""), seat.point.x, seat.point.y, seat.point.z, seat.forward.x, seat.forward.y, seat.forward.z])
	quit()
