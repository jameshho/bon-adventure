extends SceneTree
## The park as Boston's Public Garden: the walk network, the player on every walk, the words.
##   godot --headless --path . --fixed-fps 60 --script res://docs/evidence/boston-garden-20261223/verify.gd
##   ... -- words=<file>   writes the word objects of the saved base (run once on the old base.scn) or,
##                         when the file exists, compares with it.
const Garden := preload("res://scripts/buildings/public_garden.gd")
const MOVED := ["Garden specimen", "Garden grove", "Weeping willow", "Promenade topiary", "Garden bench", "Monument fountain"]
var failures := 0
var town: Node3D
var garden: Node3D
var lines := {}

func _initialize(): run.call_deferred()

func check(ok: bool, message: String) -> void:
	if ok: return
	failures += 1
	print("FAIL: ", message)

static func flat(v: Vector3) -> Vector2: return Vector2(v.x, v.z)

static func gap(p: Vector2, line: PackedVector2Array) -> float:
	var near := INF
	for i in line.size() - 1:
		near = minf(near, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1])))
	return near

func words() -> Dictionary:
	var out := {}
	for node in town.find_children("*", "", true, false):
		# The library cart's books and the pizza customers are drawn anew at every load.
		if node.has_meta("word_key") and node is Node3D and not "Cart book" in node.name and not "RestaurantCustomer" in node.name:
			out[str(town.get_path_to(node))] = [str(node.get_meta("word_key")), snappedf(node.global_position.x, 0.01), snappedf(node.global_position.y, 0.01), snappedf(node.global_position.z, 0.01)]
	return out

func compare_words(path: String) -> void:
	var now := words()
	if not FileAccess.file_exists(path):
		FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(now))
		print("WORDS: %d saved" % now.size())
		return
	var before: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var moved := 0
	for key in before:
		if not now.has(key):
			check("@" in key, "word object gone: %s (%s)" % [key, before[key][0]])
			continue
		check(now[key][0] == before[key][0], "word changed: %s" % key)
		var d := Vector3(now[key][1] - before[key][1], now[key][2] - before[key][2], now[key][3] - before[key][3]).length()
		if d > 0.02:
			moved += 1
			check(MOVED.any(func(m): return m in key), "word object moved %.2f m: %s" % [d, key])
	var counts := {}
	for set_of in [[before, -1], [now, 1]]:
		for key in set_of[0]: counts[set_of[0][key][0]] = counts.get(set_of[0][key][0], 0) + set_of[1]
	for word in counts: check(counts[word] >= 0, "fewer objects for the word '%s': %d" % [word, counts[word]])
	var more := {}
	for word in counts:
		if counts[word] > 0: more[word] = counts[word]
	print("WORDS: %d before, %d now, %d moved (trees, yews, benches), more: %s" % [before.size(), now.size(), moved, more])

func network() -> void:
	var names: Array = garden.get_meta("walking_path_names")
	var saved: Array = garden.get_meta("walking_paths")
	for i in names.size():
		var line := PackedVector2Array()
		for p in saved[i]: line.append(flat(p))
		lines[names[i]] = line
	# 1. Every end meets another walk or a named place.
	var used := {}
	var group := {}
	for title in lines: group[title] = title
	var find := func(t: String) -> String:
		while group[t] != t: t = group[t]
		return t
	for title in lines:
		var line: PackedVector2Array = lines[title]
		var closed := line[0].distance_to(line[-1]) < 0.05
		for which in ([] if closed else [0, -1]):
			var end := line[which]
			var meets := []
			for place in Garden.ENDS:
				if end.distance_to(Vector2(Garden.ENDS[place][0], Garden.ENDS[place][1])) < 0.1:
					meets.append(place)
					used[place] = title
			for other in lines:
				if other != title and gap(end, lines[other]) < Garden.width_of(other) * 0.5: meets.append(other)
			print("END %s %s (%.1f, %.1f): %s" % [title, "start" if which == 0 else "end", end.x, end.y, ", ".join(meets)])
			check(not meets.is_empty(), "loose end: %s at %s" % [title, end])
		# 2. Joined walks form one group.
		for other in lines:
			if other == title: continue
			for p in line:
				if gap(p, lines[other]) < Garden.width_of(other) * 0.5:
					group[find.call(title)] = find.call(other)
					break
	group[find.call("Bridge promenade")] = find.call("Charles gate walk")      # over the bridge
	var parts := {}
	for title in lines: parts[find.call(title)] = true
	check(parts.size() == 1, "the walks fall into %d parts" % parts.size())
	for place in Garden.ENDS: check(used.has(place), "no walk reaches the %s" % place)
	# 3. No two walks side by side with less than 3 m (2.3 town units) of lawn between them.
	for a in lines:
		for b in lines:
			if a == b or (Garden.ROUTES.has(a) and not Garden.ROUTES.has(b) and "place" in b): continue
			var side_by_side := 0.0
			for i in range(1, lines[a].size() - 1):
				var p: Vector2 = lines[a][i]
				var t: Vector2 = (lines[a][i + 1] - lines[a][i - 1]).normalized()
				var best := INF
				var along := Vector2.ZERO
				for j in lines[b].size() - 1:
					var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p, lines[b][j], lines[b][j + 1]))
					if d < best:
						best = d
						along = (lines[b][j + 1] - lines[b][j]).normalized()
				var lawn := best - (Garden.width_of(a) + Garden.width_of(b)) * 0.5
				side_by_side = side_by_side + p.distance_to(lines[a][i - 1]) if lawn < 2.3 and absf(t.dot(along)) > 0.9 else 0.0
				if side_by_side > 6.0:
					check(false, "side by side: %s and %s near %s" % [a, b, p])
					break
	for node in garden.get_children():
		if str(node.name).begins_with("Garden walks") and node is MeshInstance3D:
			check(node.visibility_range_end == 0.0, "the paving %s disappears at %.0f m" % [node.name, node.visibility_range_end])
	# 4. The drawn shape: one piece, no slivers of lawn, all corners soft.
	var outline: PackedVector2Array = garden.get_meta("walk_outline")
	var smallest := INF
	for lawn in garden.get_meta("walk_lawns"): smallest = minf(smallest, absf(Garden.signed_area(lawn)) * 1.69)
	check(smallest > 60.0, "a sliver of lawn between walks: %.1f m2" % smallest)
	for shape in [outline] + Array(garden.get_meta("walk_lawns")):
		for i in shape.size():
			var p: Vector2 = shape[i]
			var turn := absf((p - shape[i - 1]).angle_to(shape[(i + 1) % shape.size()] - p))
			if turn > deg_to_rad(40) and not Garden.ENDS.values().any(func(e): return p.distance_to(Vector2(e[0], e[1])) < 2.6):
				check(false, "sharp corner of %.0f degrees at %s" % [rad_to_deg(turn), p])
	print("NETWORK: %d walks, %d places reached, %d part, smallest lawn %.0f m2" % [lines.size(), used.size(), parts.size(), smallest])

## The player's own controller along every walk, both ways.
func walk(game) -> void:
	var player = game.player
	var walked := 0.0
	for title in lines:
		for back in [false, true]:
			var line: PackedVector2Array = lines[title].duplicate()
			if back: line.reverse()
			# Walks that end in a fountain stop on its paving; the chapel's ends at a closed door.
			for at in Garden.FOUNTAINS + [Vector2(-79, 168.7)]:
				while line.size() > 2 and not "place" in title and line[-1].distance_to(at) < (0.8 if at.x < 0 else 3.4): line.remove_at(line.size() - 1)
				while line.size() > 2 and not "place" in title and line[0].distance_to(at) < (0.8 if at.x < 0 else 3.4): line.remove_at(0)
			# Step off the walk at its named ends too: onto the road, the bridge, the playground, the gazebo.
			for place in ["ring road, Arlington gate", "ring road, west crossing", "ring road, school crossing", "ring road, chapel crossing", "ring road, home crossing",
					"ring road, restaurant crossing", "ring road, east gate", "bridge, west end", "bridge, east end", "playground", "gazebo", "swan boat dock"]:
				var at := Vector2(Garden.ENDS[place][0], Garden.ENDS[place][1])
				if line[-1].distance_to(at) < 0.1: line.append(at + (line[-1] - line[-2]).normalized() * 1.6)
			var low := INF
			var points: Array[Vector3] = []
			for i in range(1, line.size()):
				if i % 3 == 0 or i == line.size() - 1: points.append(town.to_global(Vector3(line[i].x, 0, line[i].y)))
				walked += line[i].distance_to(line[i - 1]) * 1.3
			if "place" in title or title == "East flower circle":
				# Round the basin or bed itself, on the paving.
				var middle: Vector2 = Garden.EAST_CIRCLE if title.begins_with("East") else (Garden.FOUNTAINS[0] if title.begins_with("South") else Garden.FOUNTAINS[1])
				points.clear()
				for i in range(0, 37): points.append(town.to_global(Vector3(middle.x + cos(TAU * i / 36.0) * 4.0, 0, middle.y + sin(TAU * i / 36.0) * 4.0)))
			var start := town.to_local(points[0] if ("place" in title or title == "East flower circle") else town.to_global(Vector3(line[0].x, 0, line[0].y)))
			player.global_position = town.to_global(Vector3(start.x, 2.2, start.z))
			player.velocity = Vector3.ZERO
			player.auto_walk.assign(points)
			player.speed_override = 7.0
			var frames := 0
			var stuck := 0
			while not player.auto_walk.is_empty() and stuck < 90 and frames < 6000:
				var was: Vector3 = player.global_position
				await physics_frame
				frames += 1
				if frames > 40: low = minf(low, town.to_local(player.global_position).y)
				stuck = stuck + 1 if player.global_position.distance_to(was) < 0.01 else 0
			check(player.auto_walk.is_empty(), "the player stops on %s%s at %s" % [title, " (back)" if back else "", town.to_local(player.global_position)])
			check(low > -0.1, "the player sinks to %.2f on %s" % [low, title])
			player.auto_walk.clear()
	print("PLAYER: %.0f m of walks walked" % walked)

## The new statue: its word at every side, solid to the player, room to walk round it.
func statue(game) -> void:
	var node: Node3D = town.get_node("WashingtonStatue")
	for meta in ["word_key", "layout_shell", "facing_world"]: check(node.has_meta(meta), "statue meta gone: " + meta)
	check(node.get_meta("word_key", "") == "statue" and node.get_child_count() == 1, "the statue is one figure with the word 'statue'")
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	for i in 8:
		var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 8.0)
		for height in [0.9, 2.6, 5.6]:
			var ray := PhysicsRayQueryParameters3D.create(node.global_position + out * 9.0 + Vector3.UP * height, node.global_position + Vector3.UP * height)
			ray.exclude = [game.player.get_rid()]
			var hit := space.intersect_ray(ray)
			var root_of: Node = hit.get("collider")
			while root_of != null and not root_of.has_meta("word_key"): root_of = root_of.get_parent()
			check(root_of == node, "no 'statue' click from side %d at height %.1f" % [i, height])
		var player = game.player
		player.global_position = node.global_position + out * 7.0 + Vector3.UP * 0.6
		player.velocity = Vector3.ZERO
		var goal: Array[Vector3] = [node.global_position]
		player.auto_walk.assign(goal)
		for frame in 150: await physics_frame
		var left: float = flat(player.global_position - node.global_position).length()
		check(left > 0.9 and left < 5.7, "walking into the statue from side %d ends %.2f m from its middle" % [i, left])
		player.auto_walk.clear()
	print("STATUE: %d children, metas %s" % [node.get_child_count(), node.get_meta_list()])

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 30: await process_frame
	town = game.apartment
	garden = town.get_node("PublicGarden")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("words="): compare_words(arg.substr(6))
	if garden.has_meta("walk_outline"):
		network()
		await physics_frame
		await statue(game)
		await walk(game)
	print("BOSTON GARDEN: ", failures, " failures")
	quit(1 if failures else 0)
