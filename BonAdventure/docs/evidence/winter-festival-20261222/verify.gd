extends SceneTree
## The winter festival (scripts/world/festival.gd, data/festivals.json): its week, what it adds, and that
## nothing of it is there on other days.
##   VT_FESTIVAL=winter godot --headless --path . -s res://docs/evidence/winter-festival-20261222/verify.gd
##   VT_FESTIVAL=none   (the same command: the plain town)
const Festival := preload("res://scripts/world/festival.gd")
var checks := 0
var failures := 0

func check(label: String, ok: bool) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var data := Festival.all()
	var first := str(data.winter.from)
	var last := str(data.winter.to)
	check("first day", Festival.pick(data, "", first) == "winter")
	check("last day", Festival.pick(data, "", last) == "winter")
	# Winter stays all year for now (user, 24 Dec 2026; it was the week of 24 to 30 December).
	for day in ["12-23", "12-31", "01-01", "06-15"]:
		check("winter on " + day, Festival.pick(data, "", day) == "winter")
	var week := {"winter": {"on": true, "from": "12-24", "to": "12-30"}}
	for day in ["12-23", "12-31", "01-01", "06-15"]:
		check("a week: plain on " + day, Festival.pick(week, "", day) == "")
	check("asked for in June", Festival.pick(data, "winter", "06-15") == "winter")
	check("refused in its week", Festival.pick(data, "none", first) == "")
	var turn := {"turn": {"on": true, "from": "12-29", "to": "01-04"}}
	check("a week across New Year", Festival.pick(turn, "", "12-30") == "turn" and Festival.pick(turn, "", "01-04") == "turn"
			and Festival.pick(turn, "", "01-05") == "" and Festival.pick(turn, "", "12-28") == "")
	turn.turn.on = false
	check("switched off", Festival.pick(turn, "", "12-30") == "")

	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 40:
		await process_frame
	var snowy := 0
	for node in game.apartment.find_children("*", "GeometryInstance3D", true, false):
		var paint = node.material_override
		if paint is ShaderMaterial and paint.shader != null and paint.shader.code.contains("snow_lies"):
			snowy += 1
	if Festival.today() == "":
		check("no festival", game.festival == null and game.day_night.festival == null)
		check("no node", game.apartment.get_node_or_null("Festival") == null)
		check("no snow", snowy == 0)
		check("usual light file", Festival.light("usual") == "usual")
	else:
		var festival = game.festival
		check("dressed", festival != null and snowy > 100)
		check("three draws", festival.get_child_count() == 3)
		var triangles := 0
		for part: MultiMeshInstance3D in festival.get_children():
			triangles += part.multimesh.instance_count * part.multimesh.mesh.get_faces().size() / 3
			check("no shadow: " + part.name, part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		print("triangles added: ", triangles)
		check("under 3,600 triangles", triangles < 3600)
		check("no lights or bodies", festival.find_children("*", "Light3D", true, false).is_empty()
				and festival.find_children("*", "CollisionObject3D", true, false).is_empty())
		check("no script each frame", not festival.is_processing() and not festival.is_physics_processing())
		# The usual change of light after look_minutes: with one look the time stays where it is.
		var sky = game.day_night
		sky._look_played = sky.look_minutes * 60.0
		for i in 80:
			sky._step_looks(.1)
		check("the evening stays", absf(sky.minutes - 18.7 * 60.0) < .01 and sky._blend_left == 0.0)
		festival.set_indoors(true)
		check("no snow in a room", not festival._flakes.visible)
		festival.set_indoors(false)
		check("snow outside", festival._flakes.visible)
		for figure in get_nodes_in_group("figures"):
			for node in figure.find_children("*", "MeshInstance3D", true, false):
				if node.material_override is ShaderMaterial and node.material_override.shader != null and node.material_override.shader.code.contains("snow_lies"):
					check("no snow on " + str(figure.name), false)
	for file in ["res://scripts/world/festival.gd"]:
		var code := FileAccess.get_file_as_string(file)
		check("writes nothing", not code.contains("FileAccess.WRITE") and not code.contains("user://") and not code.contains("_process("))
	print("festival '%s': %d checks, %d failures" % [Festival.today(), checks, failures])
	quit(1 if failures else 0)
