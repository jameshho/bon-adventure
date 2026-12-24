extends RefCounted
## School own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the school
## unit (scenes/town/school.scn) and the classroom constants the Grammar Classroom uses
## (scripts/learning/grammar_session.gd; guide docs/guides/GRAMMAR_CLASS.md).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- school
## Never rename or remove a baked step (add a new one that undoes it).
##
## Coordinates are school-local (Buildings/School: no rotation or scale; town units, Apartment
## scale 1.3 applies). The shell runs x -12..12, front wall z -12.2 (entrance at x 0), rear
## wall z 5.675 (inner face about 5.55). Since "one_building_rooms" (14 Dec 2026) an entrance hall
## (x HALL) and a front corridor (z < CORRIDOR_Z) replace the old divider at x 0; the general
## classroom lies on the x < 0 side of the hall. Older steps describe the layout before that.
## Since "ground_up" (15 Dec 2026) the school is rebuilt from its pre-merge parts on one floor
## plan (docs/guides/TOWN_DESIGN_BRIEF.md, "School"): outer walls x -27.5..27.5, z -12.08..60.3;
## the hall runs x -1.8..1.8 between the classrooms, a corridor z 5.68..9.0 crosses the building,
## and the library's interior is the room x 15.57..27.5, z 9..24.3 (its outside is gone).
const STEPS := ["grammar_classroom", "coplanar_gaps", "coplanar_gaps_2", "glass_windows", "bigger_board", "science_room", "palette_snap", "campus_wings", "campus_rooms", "campus_grounds", "campus_sports", "campus_finish", "campus_swings", "campus_restroom_colours", "one_building_rooms", "one_building_ring", "one_building_look", "bus_to_town", "one_building_finish", "lighter_rounds", "one_building_details", "open_front", "taller_ceilings", "sports_hall", "library_move", "ground_up", "open_plan", "open_plan_glass", "open_plan_glass_2", "interior_finish", "ser_estar_poster", "library_turn", "family_board_glass", "bus_stop_seat", "reading_seats", "bus_stop_merge", "rail_solids", "high_seats", "school_refresh", "soft_canteen", "soft_rooms", "soft_roof", "unseen_faces"]

## Lana, the sheep teacher, under Buildings/School.
const LANA := "TeacherLana"
const LANA_SPOT := Vector3(-2.6, 0, 4.25)
## The answer desks, front row first (A B, then C D); meta grammar_desk / grammar_seat.
const ANSWER_DESKS := ["A", "B", "C", "D"]
## Desk columns and rows (desk centres); the chair stands CHAIR_OFFSET toward -z and is turned
## round (the room used to face the front wall), so seated players face +z, the board.
const COLUMNS := [-8.6, -3.4]
const ROWS := [2.4, -0.4, -3.2]
const CHAIR_OFFSET := -0.95
## The board on the rear wall: centre and size (its word is "whiteboard"). 6 Nov 2026: 4.8 × 2.0
## at x -6.8; since step bigger_board (14 Nov 2026) 6.0 × 2.6 at x -6.5 (x -9.5..-3.5, y 0.8..3.4),
## where the months poster hung beside it. The "GENERAL CLASSROOM" sign above it moves up to
## SIGN_Y. Read the board's size from its grammar_board meta, not from these constants.
const BOARD := Vector3(-6.5, 2.1, 5.5)
const BOARD_SIZE := Vector3(6.0, 2.6, 0.05)
const BOARD_COLOR := Color("fbfcf8")
const BOARD_FRAME := Color("5f6f7a")
const SIGN_Y := 3.98
## The months poster ("Los meses", a word object of the hospital family game) leaves the rear wall
## for the left side wall's front end, above the piano, facing the room (+x): bigger_board.
const MONTHS_POSTER := "Classroom poster months"
const MONTHS_SPOT := Vector3(-11.68, 2.6, -9.6)
const MONTHS_TURN := -PI / 2
## The two rear-wall posters the board replaces move to the front wall's left half (free since
## the old whiteboard went), above the supplies table, facing the room.
const MOVED_POSTERS := {"Classroom poster older younger": Vector3(-9.4, 2.7, -11.89), "Classroom poster before after": Vector3(-6.4, 2.7, -11.89)}
## Where a class starts and where the player is walked back to after each answer: the aisle
## between desks C and D, facing the board (moved from z -2.0, behind the answer desks, closer to
## the board; user, 8 Nov 2026). Runtime only: nothing baked uses it.
const START := Vector3(-6.0, 0, -0.4)
const START_LOOK := Vector3(0, 0, 1)
## The entrance: the class's exit trigger just outside the door line, and the spot just inside
## where "No, I'll stay" puts the player.
const DOOR_Z := -12.2
const DOORWAY := Vector3(0, 1.4, -12.95)
const DOORWAY_SIZE := Vector3(4.6, 2.8, 1.3)
const INSIDE := Vector3(0, 0, -10.4)
const INSIDE_LOOK := Vector3(0, 0, 1)
## The music corner moves from the rear wall (pivot MUSIC_FROM) to the left side wall
## (MUSIC_TO), turned a quarter (its front faces the room, +x), keeping its distance from the
## wall; it runs z -8.8..-0.2, clear of the front walkway at z -9.4 and 1.4 from the desks.
const MUSIC_FROM := Vector3(-6.5, 0, 4.7)
const MUSIC_TO := Vector3(-10.9, 0, -4.4)
const MUSIC_TURN := -PI / 2

## The Grammar Classroom remodel (user brief and decisions, 6 Nov 2026): board on the rear
## wall, 6 desks in 2 columns × 3 rows (the front four are the answer desks), the music corner
## to the front-left, Lana by the board. Every word stays learnable.
func grammar_classroom(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var objects: Node3D = school.get_node("RetainedLearningObjects")
	# 1. Music corner: everything on the rear wall of the classroom half moves as one group.
	var turn := Basis(Vector3.UP, MUSIC_TURN)
	for node in objects.get_children():
		if node is Node3D and node.position.x < 0 and node.position.z > 4.0:
			node.position = MUSIC_TO + turn * (node.position - MUSIC_FROM)
			node.rotation.y += MUSIC_TURN
	# 2. Desks: 8 sets in 4 rows become 6 in 3 rows; the front-most old row is removed.
	var rows := {}
	for node in objects.get_children():
		if not node is Node3D:
			continue
		var key := str(node.get_meta("word_key", ""))
		if key in ["desk", "notebook"] and node.position.x < 0 and node.position.z > -6.0 and node.position.z < 3.0:
			var row: float = snappedf(node.position.z, 0.1)
			rows[row] = rows.get(row, []) + [node]
		elif key == "chair" and node.position.x < 0 and node.position.z > -7.0 and node.position.z < 2.0:
			var row: float = snappedf(node.position.z - CHAIR_OFFSET, 0.1)
			rows[row] = rows.get(row, []) + [node]
	var old_rows: Array = rows.keys()
	old_rows.sort()
	assert(old_rows.size() == 4, "school: expected 4 desk rows, found %s" % [old_rows])
	for node in rows[old_rows[0]]:
		node.free()
	# Old rows -2.8, -0.4, 2.0 -> new rows -3.2, -0.4 (C D), 2.4 (A B).
	var new_rows: Array = [ROWS[2], ROWS[1], ROWS[0]]
	for i in 3:
		for node in rows[old_rows[i + 1]]:
			var column: float = COLUMNS[0] if node.position.x < -7.0 else COLUMNS[1]
			var key := str(node.get_meta("word_key", ""))
			var z: float = new_rows[i] + (CHAIR_OFFSET if key == "chair" else 0.0)
			node.position = Vector3(column, node.position.y, z)
			if key == "chair":
				node.rotation.y += PI
			if i == 0:
				continue
			# Answer desks: A B in front, C D behind; left column first.
			var letter: String = ANSWER_DESKS[(0 if i == 2 else 2) + (0 if column == COLUMNS[0] else 1)]
			match key:
				"desk":
					node.set_meta("grammar_desk", letter)
				"chair":
					node.set_meta("grammar_seat", letter)
				"notebook":
					# The answer is written on the desk top; two notebooks stay on the back row.
					node.free()
	# 3. The board: the tiny whiteboard on the front wall gives way to a large one on the rear.
	# The new board keeps the node name "Whiteboard" (checks and saves find it by path).
	var old_board: Node3D = objects.get_node_or_null("Whiteboard")
	if old_board != null:
		old_board.free()
	_board(game, objects, Vector3(-6.8, 2.1, 5.5), Vector3(4.8, 2.0, 0.05), Color("f7f8f4"), Color("8a9aa5"))
	for title in MOVED_POSTERS:
		var poster: Node3D = school.get_node(title)
		poster.position = MOVED_POSTERS[title]
		poster.rotation.y = PI
	# 4. Lana, the teacher, by the board's right end, facing the class.
	var characters = preload("res://scripts/characters/house_characters.gd").new()
	characters.worker("res://scenes/characters/sheep_plush.tscn", "teacher", "teacher", school, LANA, school.to_global(LANA_SPOT), school.global_basis * Vector3(0, 0, -1))

## The class board (word whiteboard, node "Whiteboard", meta grammar_board = its size) with a
## frame and a marker tray, under `objects`.
func _board(game, objects: Node3D, centre: Vector3, size: Vector3, color: Color, frame: Color) -> Node3D:
	var board: Node3D = _part(game, objects, "Whiteboard", centre, size, color, "whiteboard")
	board.set_meta("learning_object", true)
	board.set_meta("grammar_board", size)
	var w: float = size.x
	var h: float = size.y
	for bar in [[Vector3(0, h * .5 + .04, 0), Vector3(w + .16, .08, .09)], [Vector3(0, -h * .5 - .04, 0), Vector3(w + .16, .08, .09)], [Vector3(-w * .5 - .04, 0, 0), Vector3(.08, h, .09)], [Vector3(w * .5 + .04, 0, 0), Vector3(.08, h, .09)], [Vector3(0, -h * .5 - .1, -.08), Vector3(w * .7, .05, .16)]]:
		_part(game, board, "Board frame", bar[0], bar[1], frame)
	return board

## A bigger, clearer board (14 Nov 2026, user): 6.0 × 2.6 (was 4.8 × 2.0), brighter with a
## darker frame; the months poster moves to the left side wall to make room; the classroom sign
## above the board moves up. The board is rebuilt under the same name with the old one's metas.
func bigger_board(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var objects: Node3D = school.get_node("RetainedLearningObjects")
	var old_board: Node3D = objects.get_node("Whiteboard")
	var metas := {}
	for key in old_board.get_meta_list():
		metas[key] = old_board.get_meta(key)
	var index := old_board.get_index()
	old_board.free()
	var board := _board(game, objects, BOARD, BOARD_SIZE, BOARD_COLOR, BOARD_FRAME)
	for key in metas:
		if key != "grammar_board":
			board.set_meta(key, metas[key])
	objects.move_child(board, index)
	var months: Node3D = school.get_node(MONTHS_POSTER)
	months.position = MONTHS_SPOT
	months.rotation.y = MONTHS_TURN
	for node in school.get_node("ApprovedShell").get_children():
		if node is Label3D and node.text == "GENERAL CLASSROOM":
			node.position.y = SIGN_Y
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 3)

## A plain box part (Main's box(): mesh, and a pick area when it has a word) under `parent`.
func _part(game, parent: Node3D, title: String, pos: Vector3, size: Vector3, color: Color, word := "") -> Node3D:
	var part: Node3D = game.box(title, Vector3.ZERO, size, color, word, false)
	part.reparent(parent, false)
	part.position = pos
	return part

## Faces that shared a plane and flickered are set apart (10 Nov 2026,
## scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school")

## Second pass: faces a first move brought into a new plane, and labels widened for translated
## text (10 Nov 2026, scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps_2(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 2)


## Window glass as the shared window component (12 Nov 2026, docs/guides/WINDOWS.md).
func glass_windows(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/glass_windows.gd").migrate(town, "school")

## The science room (the x > 0 half, on the left coming in) and a stray plaque (user, 23 Nov 2026:
## "improve the interior, especially the left side; remove the random triangles on the wall";
## docs/evidence/civic-fixes-20261123/):
## - the bare green triangle on the front wall (PaintedMountain_11, the only "mountain" in town)
##   becomes a framed mountain picture: sky, two peaks with snow, a green hill, a sun;
## - the large green blob by the east wall (Continent_9, the only "continent") becomes a framed
##   wall chart, a green continent on a blue sea, on the east wall;
## - the blank Biology and Geography plaques get their names (signs, translated at load);
## - two plaques with their labels (RelocatedSites/School: "Classroom plaque" / CLASSROOM and
##   "Main Hall plaque" / MAIN HALL, the only places of the words "classroom" and "main hall")
##   hung 0.7 off the front wall with their lettering toward the wall (blank from inside; the
##   first over the before-and-after poster, the second in the entrance). They now sit flat on
##   the front wall, lettering to the room: CLASSROOM above the general classroom's posters,
##   MAIN HALL above the entrance;
## - the empty notice board (word "notice") gets three pinned notes.
const PICTURE_FRAME := Color("ad7b50")
const PICTURE_SKY := Color("bfe0f5")
const PICTURE_SEA := Color("6f9eb3")
const PICTURE_LAND := Color("7d9f62")
const PICTURE_ROCK := Color("8a9a9c")
const PICTURE_SNOW := Color("fbfcf8")
const PICTURE_SUN := Color("f2c230")
const PLAQUE_TEXT := Color("1f5a5c")

func science_room(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var objects: Node3D = school.get_node("RetainedLearningObjects")
	# The two plaques onto the front wall (school-local spots; the site has its own frame, so
	# they are placed through global transforms with the school's axes: lettering toward +z).
	var site: Node3D = town.get_node("RelocatedSites/School")
	var moved := 0
	for spec in [["Classroom plaque", "CLASSROOM upgrade sign", Vector3(-6.4, 4.0, -11.91)], ["Main Hall plaque", "MAIN HALL upgrade sign", Vector3(0.0, 4.0, -11.91)]]:
		var plaque := site.get_node(spec[0]) as Node3D
		var label := site.get_node(spec[1]) as Label3D
		plaque.global_transform = Transform3D(school.global_basis, school.to_global(spec[2]))
		label.global_transform = Transform3D(school.global_basis, school.to_global(spec[2] + Vector3(0, 0, .045)))
		moved += 1
	assert(moved == 2, "science_room: expected two plaques, moved %d" % moved)
	# Pinned notes on the notice board (its cork face is +z, 0.03 in front of its centre).
	var notice := objects.get_node("Notice") as Node3D
	for note in [[-.22, .08, .05, Color("f2c230")], [.08, .12, -.06, Color("bfe0f5")], [.24, -.12, .08, Color("f6c1c1")]]:
		var paper := _part(game, notice, "Pinned note", Vector3(note[0], note[1], .036), Vector3(.24, .28, .01), note[3])
		paper.rotation.z = note[2]
		for line in 3:
			_part(game, paper, "Note line", Vector3(0, .05 - line * .06, .006), Vector3(.16, .015, .004), Color("6f7b88"))
		_part(game, paper, "Note pin", Vector3(0, .11, .012), Vector3(.03, .03, .02), Color("d9534a"))
	# The mountain picture where the triangle was (front wall, facing +z).
	var triangle := objects.get_node("PaintedMountain_11") as Node3D
	var at := Vector3(triangle.position.x, 2.45, -11.92)
	triangle.free()
	var picture := _part(game, objects, "Mountain picture", at, Vector3(1.9, 1.3, .05), PICTURE_FRAME, "mountain")
	_part(game, picture, "Picture sky", Vector3(0, 0, .03), Vector3(1.74, 1.14, .02), PICTURE_SKY)
	_part(game, picture, "Picture hill", Vector3(0, -.42, .045), Vector3(1.74, .3, .02), PICTURE_LAND)
	for peak in [[-.3, .95, .8], [.38, .7, .62]]:
		var mountain := _prism(game, picture, "Picture peak", Vector3(peak[0], -.27 + peak[2] * .5, .05), Vector3(peak[1], peak[2], .02), PICTURE_ROCK)
		# The cap is the peak's top 0.2: as wide as the peak is at that height.
		_prism(game, mountain, "Picture snow", Vector3(0, peak[2] * .5 - .1, .005), Vector3(peak[1] * .2 / peak[2], .2, .02), PICTURE_SNOW)
	var sun: Node3D = game.cylinder("Picture sun", Vector3.ZERO, .11, .02, PICTURE_SUN)
	sun.reparent(picture, false)
	sun.position = Vector3(.62, .32, .045)
	sun.rotation.x = PI / 2
	# The continent chart on the east wall (facing -x: the root turns its local -z to -x).
	var blob := objects.get_node("Continent_9") as Node3D
	blob.free()
	var chart := Node3D.new()
	chart.name = "Continent chart"
	chart.position = Vector3(11.68, 2.3, -10.0)
	chart.rotation.y = PI / 2
	objects.add_child(chart)
	var board := _part(game, chart, "Continent chart board", Vector3.ZERO, Vector3(1.9, 1.3, .05), PICTURE_FRAME, "continent")
	_part(game, board, "Chart sea", Vector3(0, 0, -.03), Vector3(1.74, 1.14, .02), PICTURE_SEA)
	for land in [[-.2, .1, .3], [.12, .05, .26], [-.02, -.2, .22], [.3, .25, .14], [-.42, .22, .16], [.18, -.33, .12]]:
		var disc: Node3D = game.cylinder("Chart land", Vector3.ZERO, land[2], .02, PICTURE_LAND)
		disc.reparent(board, false)
		disc.position = Vector3(land[0], land[1], -.045)
		disc.rotation.x = PI / 2
	# Plaque names (English source text; sign_language.gd shows the language at load).
	_plaque_name(objects.get_node("Biology plaque"), "BIOLOGY", false)
	_plaque_name(objects.get_node("Geography plaque"), "GEOGRAPHY", true)
	print("science_room: plaques remounted, notes pinned, mountain picture, continent chart, plaque names")

## A triangular prism (Main has no prism helper): mesh only, under `parent`.
func _prism(game, parent: Node3D, title: String, pos: Vector3, size: Vector3, color: Color) -> Node3D:
	var mesh := MeshInstance3D.new()
	mesh.name = title
	var prism := PrismMesh.new()
	prism.size = size
	mesh.mesh = prism
	mesh.material_override = game.material_for(color)
	parent.add_child(mesh)
	mesh.position = pos
	return mesh

## Lettering on a 1.5 x 0.5 plaque's room face (+z, or -z when `back`).
func _plaque_name(plaque: Node3D, text: String, back: bool) -> void:
	var label := Label3D.new()
	label.name = text.capitalize() + " lettering"
	label.text = text
	label.font_size = 64
	label.pixel_size = .26 / 64.0
	label.outline_size = 0
	label.modulate = PLAQUE_TEXT
	label.position = Vector3(0, 0, -.045 if back else .045)
	if back:
		label.rotation.y = PI
	plaque.add_child(label)


## Colours snapped to the game palette with the hue guard (P3-22, decision D14: approved by the
## user 26 Nov 2026 after the library/police trial; scripts/buildings/palette_snap.gd,
## docs/evidence/pastel-20261125/).
func palette_snap(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "school")


# ------------------------------------------------------------------ campus expansion
## The campus behind the kept front block (user, 6 Dec 2026: "expand the school quite dramatically
## ... cafe, a middle playground, classrooms, music room with instruments, a swimming pool at the
## back"; approved program and zones: docs/guides/TOWN_DESIGN_BRIEF.md "School campus expansion").
## Everything stands under Buildings/School/Campus in school-local coordinates (town = local +
## (10, 0, 233.1)); nothing else moves except one flower bed in Wing A's footprint. Single storey,
## open doorways, plain boxes in the school's own colours (render_culling merges them), props
## from the vocabulary prefabs. Rideable swings (playground_swing.gd) since campus_swings.
const CAMPUS := "Campus"
const PROPS := "res://scenes/props/vocabulary/%s.tscn"
const WING_H := 4.2
const WALL_T := .25
const FY := .06
const DOOR_W := 2.4
const DOOR_H := 2.8
## Wings: courtyard wall x (doorways) and outer wall x; both run WING_Z.
const WING_A := Vector2(14.5, 27.5)
const WING_B := Vector2(-14.5, -27.5)
const WING_Z := Vector2(-12.2, 28.0)
const C_WALL := Color("d6e2df")
const C_GLASS := Color("91b6c2")
const C_FLOOR := Color("e7e9e3")
const C_ROOF := Color("7d2a3a")
const C_TRIM := Color("fbf5ea")
const C_IRON := Color("33454d")
const C_STONE := Color("c9b79c")
const C_WOOD := Color("b97f4a")
const C_WOOD_DARK := Color("7a4a22")
const C_BLUE := Color("2f87cf")
const C_CORAL := Color("e0614f")
const C_SUN := Color("f7cf3f")
const C_LEAF := Color("5aa83a")
const C_SKY := Color("dff3f4")
const C_WATER := Color("1ab4c5")
const C_SAND := Color("e8d3a0")
const C_WHITE := Color("fbfcf8")
## The courtyard swing set (centre, school-local).
const SWING_SET := Vector3(-.5, .07, 17.0)

var _sign_template: Label3D

## Phase 1: the two wings (shells, rooms' walls and doorways, roofs, walkway canopies, signs) and
## the flower bed that stood where Wing A's courtyard wall goes.
func campus_wings(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var campus := Node3D.new()
	campus.name = CAMPUS
	school.add_child(campus)
	_find_sign_template(school)
	# The flower bed (and its blossoms) at x 13.8..15.3, z -10.2 moves in front of Wing A.
	var site: Node3D = town.get_node("RelocatedSites/School")
	var shift := Vector3(6.6, 0, -3.3)
	var moved := 0
	for node in site.get_children():
		if node is Node3D and (String(node.name).begins_with("Flower bed") or String(node.name).begins_with("Flower blossom")):
			var p: Vector3 = school.to_local(node.global_position)
			if p.x > 12.5 and p.x < 16.5 and p.z > -11.5 and p.z < -9.0:
				node.global_position = school.to_global(p + shift)
				moved += 1
	var wing_a := _wing(game, campus, "Wing A", WING_A, [[-12.2, -2.0, -10.2, "CLASSROOM"], [-2.0, 8.0, -0.2, "CLASSROOM"], [8.0, 17.0, 10.0, "NURSE"], [17.0, 28.0, 19.6, "RESTROOMS"]])
	var wing_b := _wing(game, campus, "Wing B", WING_B, [[-12.2, 2.0, 0.0, "LIBRARY"], [2.0, 15.0, 4.0, "MUSIC"], [15.0, 28.0, 17.4, "ART"]])
	print("campus_wings: wings %s, %s; flower bed parts moved %d" % [wing_a.name, wing_b.name, moved])

## Phase 2: the rooms' contents (two classrooms, nurse, restrooms, library with computers, music,
## art), lockers and a water fountain under the walkway.
func campus_rooms(town: Node3D, game) -> void:
	var campus: Node3D = town.get_node("Buildings/School/" + CAMPUS)
	_find_sign_template(town.get_node("Buildings/School"))
	var a: Node3D = campus.get_node("Wing A")
	var b: Node3D = campus.get_node("Wing B")
	_classroom(game, a.get_node("Room 1"), -2.0, false)
	_classroom(game, a.get_node("Room 2"), 8.0, true)
	_nurse(game, a.get_node("Room 3"))
	_restrooms(game, a.get_node("Room 4"))
	_library(game, b.get_node("Room 1"))
	_music(game, b.get_node("Room 2"))
	_art(game, b.get_node("Room 3"))
	_lockers(game, a, 14.5, -1.0, 13.8)
	_lockers(game, b, -14.5, 1.0, 9.0)
	# Water fountain under Wing A's walkway, between the lockers and the restrooms.
	var fountain := _word_root(a, "Water fountain", "water fountain", Vector3(14.1, 0, 17.2), Vector3(.5, 1.05, .6), Vector3(0, .52, 0))
	_solid(game, fountain, "Fountain body", Vector3(0, .42, 0), Vector3(.4, .84, .5), C_TRIM)
	_part(game, fountain, "Fountain basin", Vector3(-.03, .88, 0), Vector3(.46, .08, .56), Color("c9d3d6"))
	_part(game, fountain, "Fountain spout", Vector3(-.05, .97, .12), Vector3(.06, .1, .06), C_IRON)
	print("campus_rooms: classrooms, nurse, restrooms, library, music, art, lockers, fountain")

## Phase 3: the courtyard playground and the canteen behind it.
func campus_grounds(town: Node3D, game) -> void:
	var campus: Node3D = town.get_node("Buildings/School/" + CAMPUS)
	_find_sign_template(town.get_node("Buildings/School"))
	var yard := Node3D.new()
	yard.name = "Courtyard"
	campus.add_child(yard)
	_courtyard(game, yard)
	var canteen := Node3D.new()
	canteen.name = "Canteen"
	campus.add_child(canteen)
	_canteen(game, canteen)
	print("campus_grounds: courtyard playground and canteen")

## Phase 4: the sports court, the pool and the front lot (flagpole, bike rack, bus stop).
func campus_sports(town: Node3D, game) -> void:
	var campus: Node3D = town.get_node("Buildings/School/" + CAMPUS)
	_find_sign_template(town.get_node("Buildings/School"))
	for title in ["Sports court", "Pool", "Front lot"]:
		var node := Node3D.new()
		node.name = title
		campus.add_child(node)
	_court(game, campus.get_node("Sports court"))
	_pool(game, campus.get_node("Pool"))
	_front_lot(game, campus.get_node("Front lot"))
	print("campus_sports: court, pool, front lot")

## Finish: faces the new parts brought into shared planes, and the palette snap for the new colours.
func campus_finish(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 4)
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "school")

## Two rideable swings in the courtyard (6 Dec 2026, the campus follow-up): the town playground's
## swing set (scripts/world/playground_swing.gd, seat metas as in scenes/town/playground.scn) built
## here with plain parts. The beam runs north-south between the slide and the merry-go-round, so
## the seats swing east-west over the open middle of the play mat.
func campus_swings(town: Node3D, game) -> void:
	var yard: Node3D = town.get_node("Buildings/School/" + CAMPUS + "/Courtyard")
	var set_root := _word_root(yard, "Swing set", "swing", SWING_SET, Vector3(7.4, 4.3, 3.0), Vector3(0, 2.15, 0))
	# Built along local X like the playground's set, then turned so the beam runs along z.
	set_root.rotation.y = PI / 2
	_solid(game, set_root, "Swing beam", Vector3(0, 4.15, 0), Vector3(7.4, .16, .16), C_IRON)
	for x in [-3.55, 3.55]:
		_part(game, set_root, "Beam end block", Vector3(x, 4.15, 0), Vector3(.24, .24, .24), C_SUN)
		for side in [-1.0, 1.0]:
			var leg := _solid(game, set_root, "Swing leg", Vector3(x, 2.075, .71 * side), Vector3(.12, 4.4, .12), C_BLUE)
			leg.rotation.x = -atan2(1.42, 3.95) * side
			_part(game, set_root, "Leg foot", Vector3(x, .05, 1.42 * side), Vector3(.3, .1, .3), C_IRON)
	var swings := 0
	for x in [-1.3, 1.3]:
		var swing := Node3D.new()
		swing.name = "Swing"
		swing.set_script(preload("res://scripts/world/playground_swing.gd"))
		set_root.add_child(swing, true)
		swing.position = Vector3(x, 4.0, 0)
		var seat := _part(game, swing, "Swing seat", Vector3(0, -3.2, 0), Vector3(.9, .07, .38), C_CORAL, "seat")
		seat.set_meta("sit_enabled", true)
		seat.set_meta("sit_label", "swing")
		seat.set_meta("sit_position", Vector3(0, .06, 0))
		seat.set_meta("sit_forward", Vector3(0, 0, -1))
		seat.set_meta("sit_reach", Vector2(2.4, 1.8))
		seat.set_meta("stand_position", Vector3(0, -.8, -1.7))
		seat.set_meta("sit_message", "seats.swing_message")
		seat.set_meta("seated_hint", "seats.swing_hint")
		seat.set_meta("playground_swing", swing)
		swing.seat = seat
		for rx in [-.4, .4]:
			_part(game, swing, "Swing hanger", Vector3(rx, -.06, 0), Vector3(.08, .12, .08), C_IRON)
			_cyl(game, swing, "Swing rope", Vector3(rx, -1.6, 0), .02, 3.08, C_IRON)
			_part(game, swing, "Seat clip", Vector3(rx, -3.12, 0), Vector3(.06, .1, .06), C_IRON)
		swings += 1
	print("campus_swings: %d rideable swings at %s" % [swings, SWING_SET])

## The restroom stalls in the meadow blue, so the white toilets stand out (the 6 Dec views showed
## pale stalls against pale walls).
func campus_restroom_colours(town: Node3D, game) -> void:
	var room: Node3D = town.get_node("Buildings/School/" + CAMPUS + "/Wing A/Room 4")
	var count := 0
	# Duplicate titles are renamed (@Node3D@…), so the partitions are found by where _restrooms put them.
	for part in room.get_children():
		if part is Node3D and absf(part.position.z - 26.97) < .01 and absf(part.position.y - 1.3) < .01:
			for mesh in part.find_children("*", "MeshInstance3D", true, false):
				mesh.material_override = game.material_for(C_BLUE)
			count += 1
	print("campus_restroom_colours: %d partitions" % count)

# --------------------------------------------------------------- campus helpers

## A solid box part (Main's box() with collision) under `parent`.
func _solid(game, parent: Node3D, title: String, pos: Vector3, size: Vector3, color: Color, word := "") -> Node3D:
	var part: Node3D = game.box(title, Vector3.ZERO, size, color, word, true)
	part.reparent(parent, false)
	part.position = pos
	return part

func _cyl(game, parent: Node3D, title: String, pos: Vector3, radius: float, height: float, color: Color, word := "", solid := false) -> Node3D:
	var part: Node3D = game.cylinder(title, Vector3.ZERO, radius, height, color, word, solid)
	part.reparent(parent, false)
	part.position = pos
	return part

## A word root with a pick area (collision layer 2, as the vocabulary prefabs) for an object
## built from several plain parts.
func _word_root(parent: Node3D, title: String, word: String, pos: Vector3, area: Vector3, centre := Vector3.ZERO) -> Node3D:
	var root := Node3D.new()
	root.name = title
	root.position = pos
	root.set_meta("word_key", word)
	root.set_meta("learning_object", true)
	parent.add_child(root, true)
	var body := Area3D.new()
	body.name = "Interaction"
	body.collision_layer = 2
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cube := BoxShape3D.new()
	cube.size = area
	shape.shape = cube
	shape.position = centre
	body.add_child(shape)
	root.add_child(body)
	return root

## A vocabulary prefab at `pos` with its front (the prefab's -Z) toward `facing` (local x/z).
func _prefab(parent: Node3D, file: String, title: String, pos: Vector3, facing: Vector2, size := 1.0) -> Node3D:
	var node: Node3D = load(PROPS % file).instantiate()
	node.name = title
	parent.add_child(node, true)
	node.position = pos
	node.rotation.y = atan2(-facing.x, -facing.y)
	node.scale = Vector3.ONE * size
	return node

func _find_sign_template(school: Node3D) -> void:
	# The bake loads the town in the learner's language, so the sign may read its translation.
	var names := ["GENERAL CLASSROOM", "AULA GENERAL", "普通課室"]
	for node in school.get_node("ApprovedShell").find_children("*", "Label3D", true, false):
		if node.text in names:
			_sign_template = node
	assert(_sign_template != null, "campus: GENERAL CLASSROOM sign not found")

## A room sign in the classroom-sign style (English source text; translated at load from
## data/sign_translations.json), its lettering toward `facing`.
func _sign(parent: Node3D, text: String, pos: Vector3, facing: Vector2) -> Label3D:
	var label: Label3D = _sign_template.duplicate()
	# The template is already translated (sign_language.gd): drop its group and sign_* metas so the
	# copy is translated from its own English text, not shown as the template's sign.
	for group in label.get_groups():
		label.remove_from_group(group)
	for meta in label.get_meta_list():
		if str(meta).begins_with("sign_"):
			label.remove_meta(meta)
	label.name = text.capitalize() + " sign"
	label.text = text
	parent.add_child(label)
	label.position = pos
	label.rotation = Vector3(0, atan2(facing.x, facing.y), 0)
	return label

## A straight wall of thickness WALL_T along x (`along_x`) or z at `fixed`, from a0 to a1, height h,
## with door openings ([centre, width]) and, when `windows`, a glass band with mullions.
func _wall(game, parent: Node3D, title: String, along_x: bool, fixed: float, a0: float, a1: float, h: float, gaps := [], windows := false) -> void:
	var start := a0
	for gap in gaps:
		var g0: float = gap[0] - gap[1] * .5
		var g1: float = gap[0] + gap[1] * .5
		_wall_run(game, parent, title, along_x, fixed, start, g0, h, windows)
		_solid(game, parent, title + " header", _at(along_x, (g0 + g1) * .5, (DOOR_H + h) * .5, fixed), _span(along_x, g1 - g0, h - DOOR_H, WALL_T), C_WALL)
		for side in [g0, g1]:
			_part(game, parent, "Doorway trim", _at(along_x, side, DOOR_H * .5, fixed), _span(along_x, .12, DOOR_H, WALL_T + .06), C_TRIM)
		start = g1
	_wall_run(game, parent, title, along_x, fixed, start, a1, h, windows)

func _wall_run(game, parent: Node3D, title: String, along_x: bool, fixed: float, a0: float, a1: float, h: float, windows: bool) -> void:
	var length := a1 - a0
	if length < .02:
		return
	var mid := (a0 + a1) * .5
	if not windows or length < 2.0:
		_solid(game, parent, title, _at(along_x, mid, h * .5, fixed), _span(along_x, length, h, WALL_T), C_WALL)
		return
	_solid(game, parent, title + " base", _at(along_x, mid, .55, fixed), _span(along_x, length, 1.1, WALL_T), C_WALL)
	_solid(game, parent, title + " glass", _at(along_x, mid, 2.0, fixed), _span(along_x, length, 1.8, WALL_T * .5), C_GLASS, "window")
	_solid(game, parent, title + " top", _at(along_x, mid, (2.9 + h) * .5, fixed), _span(along_x, length, h - 2.9, WALL_T), C_WALL)
	var panes := maxi(1, int(round(length / 2.4)))
	for i in range(1, panes):
		_part(game, parent, "Mullion", _at(along_x, a0 + length * i / panes, 2.0, fixed), _span(along_x, .1, 1.8, WALL_T), C_TRIM)
	_part(game, parent, "Window sill", _at(along_x, mid, 1.07, fixed), _span(along_x, length, .06, WALL_T + .14), C_TRIM)

func _at(along_x: bool, a: float, y: float, fixed: float) -> Vector3:
	return Vector3(a, y, fixed) if along_x else Vector3(fixed, y, a)

func _span(along_x: bool, length: float, h: float, t: float) -> Vector3:
	return Vector3(length, h, t) if along_x else Vector3(t, h, length)

## A wing: floor, outer walls with windows, a courtyard wall with one doorway per room, room
## dividers, ceiling and roof, a walkway canopy along the courtyard and a sign over each doorway.
## rooms: [z0, z1, doorway z, sign]. Each room gets an empty node "Room n" for its contents.
func _wing(game, campus: Node3D, title: String, xs: Vector2, rooms: Array) -> Node3D:
	var wing := Node3D.new()
	wing.name = title
	campus.add_child(wing)
	var inner := xs.x
	var outer := xs.y
	var out := signf(outer - inner)
	var x0 := minf(inner, outer)
	var x1 := maxf(inner, outer)
	var cx := (x0 + x1) * .5
	var w := x1 - x0
	var z0 := WING_Z.x
	var z1 := WING_Z.y
	var cz := (z0 + z1) * .5
	var length := z1 - z0
	var t := WALL_T * .5
	_solid(game, wing, "Wing floor", Vector3(cx, FY - .1, cz), Vector3(w, .2, length), C_FLOOR)
	_wall(game, wing, "Outer wall", false, outer, z0, z1, WING_H, [], true)
	var doors := []
	for room in rooms:
		doors.append([room[2], DOOR_W])
	_wall(game, wing, "Courtyard wall", false, inner, z0, z1, WING_H, doors, false)
	_wall(game, wing, "Front wall", true, z0, x0 + t, x1 - t, WING_H, [], true)
	_wall(game, wing, "Rear wall", true, z1, x0 + t, x1 - t, WING_H, [], true)
	for i in range(1, rooms.size()):
		_wall(game, wing, "Room divider", true, rooms[i][0], x0 + t, x1 - t, WING_H)
	_part(game, wing, "Wing ceiling", Vector3(cx, WING_H - .03, cz), Vector3(w - WALL_T, .06, length - WALL_T), C_TRIM)
	_solid(game, wing, "Wing roof", Vector3(cx, WING_H + .12, cz), Vector3(w + .5, .24, length + .5), C_ROOF)
	# Walkway canopy along the courtyard (z 6..28), posts on the courtyard side.
	var canopy_x := inner - out * 1.05
	_part(game, wing, "Walkway canopy", Vector3(canopy_x, 3.7, 17.0), Vector3(1.9, .12, 22.0), C_TRIM)
	for z in [6.5, 12.0, 17.0, 22.5, 27.5]:
		_cyl(game, wing, "Canopy post", Vector3(inner - out * 1.9, 1.82, z), .08, 3.64, C_IRON, "", true)
	for i in rooms.size():
		var room := Node3D.new()
		room.name = "Room %d" % (i + 1)
		wing.add_child(room)
		_sign(wing, rooms[i][3], Vector3(inner - out * (t + .03), 3.15, rooms[i][2]), Vector2(-out, 0))
	return wing

## A classroom on Wing A: board on the +z wall at `board_z`, 3 x 3 desks facing it, a teacher's desk.
func _classroom(game, room: Node3D, board_z: float, second: bool) -> void:
	var board := _board(game, room, Vector3(21.0, 2.1, board_z - WALL_T * .5 - .04), Vector3(5.0, 2.0, .05), BOARD_COLOR, BOARD_FRAME)
	board.name = "Wing whiteboard"
	board.remove_meta("grammar_board")
	for r in 3:
		var z := board_z - 2.6 - r * 2.6
		for c in 3:
			var x := 18.0 + c * 3.0
			_prefab(room, "desk", "Desk", Vector3(x, FY, z), Vector2(0, -1))
			_prefab(room, "chair", "Chair", Vector3(x, FY, z - .95), Vector2(0, 1))
	_prefab(room, "desk", "Teacher desk", Vector3(25.6, FY, board_z - 1.9), Vector2(0, 1))
	_prefab(room, "notebook", "Notebook", Vector3(18.0, FY + .86, board_z - 2.6), Vector2(0, -1), .45)
	_prefab(room, "pencil", "Pencil", Vector3(21.3, FY + .86, board_z - 5.2), Vector2(1, 0), .35)
	if second:
		_prefab(room, "globe", "Globe", Vector3(25.6, FY + .86, board_z - 1.9), Vector2(0, -1), .55)
		_prefab(room, "backpack", "Backpack", Vector3(19.1, FY, board_z - 8.4), Vector2(0, -1), .6)
	else:
		_prefab(room, "book", "Book", Vector3(25.3, FY + .86, board_z - 1.9), Vector2(0, -1), .45)
		_prefab(room, "ruler", "Ruler", Vector3(24.1, FY + .86, board_z - 7.8), Vector2(1, 0), .4)

func _nurse(game, room: Node3D) -> void:
	_prefab(room, "bed", "Nurse bed", Vector3(25.9, FY, 14.6), Vector2(-1, 0), .85)
	_prefab(room, "bed", "Nurse bed", Vector3(25.9, FY, 10.6), Vector2(-1, 0), .85)
	_part(game, room, "Bed curtain", Vector3(25.6, 1.3, 12.6), Vector3(3.2, 2.2, .05), C_SKY)
	_prefab(room, "desk", "Nurse desk", Vector3(18.6, FY, 16.3), Vector2(0, -1))
	_prefab(room, "chair", "Nurse chair", Vector3(18.6, FY, 15.35), Vector2(0, 1))
	_prefab(room, "thermometer", "Thermometer", Vector3(18.2, FY + .86, 16.3), Vector2(0, -1), .3)
	_prefab(room, "bandage", "Bandage", Vector3(19.1, FY + .86, 16.4), Vector2(0, -1), .4)
	var cabinet := _solid(game, room, "Medicine cabinet", Vector3(22.2, .96, 16.55), Vector3(1.6, 1.8, .5), C_TRIM)
	_part(game, cabinet, "Cabinet cross", Vector3(0, .35, -.26), Vector3(.5, .14, .02), C_CORAL)
	_part(game, cabinet, "Cabinet cross", Vector3(0, .35, -.262), Vector3(.14, .5, .02), C_CORAL)
	_prefab(room, "first_aid_kit", "First aid kit", Vector3(22.2, 1.86, 16.55), Vector2(0, -1), .5)

func _restrooms(game, room: Node3D) -> void:
	# Three stalls on the rear wall (inner face z 27.875), partitions 1.8 deep.
	for x in [22.5, 24.1, 25.7]:
		_solid(game, room, "Stall partition", Vector3(x, 1.3, 26.97), Vector3(.06, 2.0, 1.8), C_SKY)
	for i in 3:
		var xc: float = [23.3, 24.9, 26.55][i]
		var toilet := _cyl(game, room, "Toilet", Vector3(xc, FY + .21, 27.25), .22, .42, C_WHITE, "toilet", true)
		_part(game, toilet, "Toilet tank", Vector3(0, .45, .42), Vector3(.5, .55, .2), C_WHITE)
		_part(game, toilet, "Toilet seat", Vector3(0, .22, 0), Vector3(.46, .04, .46), C_WOOD)
	# Basins along the divider (inner face z 17.125).
	_solid(game, room, "Basin counter", Vector3(19.0, FY + .42, 17.45), Vector3(5.0, .84, .6), C_TRIM)
	for x in [17.4, 19.0, 20.6]:
		_part(game, room, "Basin", Vector3(x, FY + .86, 17.45), Vector3(.6, .05, .42), C_SKY)
		var tap := _part(game, room, "Faucet", Vector3(x, FY + .97, 17.25), Vector3(.06, .2, .06), C_IRON, "faucet")
		_part(game, tap, "Faucet spout", Vector3(0, .08, .08), Vector3(.05, .04, .16), C_IRON)
	_part(game, room, "Soap", Vector3(21.3, FY + .93, 17.3), Vector3(.12, .16, .08), C_CORAL, "soap")
	_part(game, room, "Restroom mirror", Vector3(19.0, 1.9, 17.15), Vector3(4.6, 1.0, .03), Color("d9e8ee"), "mirror")

func _library(game, room: Node3D) -> void:
	for z in [-9.6, -7.4, -5.2, -3.0, -0.8]:
		_prefab(room, "bookshelf", "Library bookshelf", Vector3(-27.0, FY, z), Vector2(1, 0), .9)
	for spot in [Vector2(-21.5, -6.5), Vector2(-21.5, -2.0)]:
		var table := _solid(game, room, "Reading table", Vector3(spot.x, FY + .76, spot.y), Vector3(2.6, .06, 1.2), C_WOOD, "reading table")
		for lx in [-1.15, 1.15]:
			_part(game, table, "Table leg", Vector3(lx, -.38, 0), Vector3(.08, .72, 1.0), C_WOOD_DARK)
		for side in [-1.0, 1.0]:
			_prefab(room, "chair", "Library chair", Vector3(spot.x - .7, FY, spot.y + side * .95), Vector2(0, -side))
			_prefab(room, "chair", "Library chair", Vector3(spot.x + .7, FY, spot.y + side * .95), Vector2(0, -side))
		_prefab(room, "book", "Library book", Vector3(spot.x - .5, FY + .8, spot.y), Vector2(0, -1), .45)
	# Computer corner on the front wall (inner face z -12.075).
	var bench := _solid(game, room, "Computer desk", Vector3(-20.5, FY + .76, -11.5), Vector3(6.4, .06, .9), C_WOOD)
	for lx in [-3.0, 0.0, 3.0]:
		_part(game, bench, "Desk leg", Vector3(lx, -.38, 0), Vector3(.08, .72, .8), C_WOOD_DARK)
	for x in [-22.6, -20.5, -18.4]:
		_prefab(room, "computer", "Computer", Vector3(x, FY + .79, -11.7), Vector2(0, 1), .7)
		_prefab(room, "keyboard", "Keyboard", Vector3(x, FY + .79, -11.2), Vector2(0, 1), .55)
		_prefab(room, "mouse", "Mouse", Vector3(x + .55, FY + .79, -11.2), Vector2(0, 1), .3)
		_prefab(room, "stool", "Stool", Vector3(x, FY, -10.3), Vector2(0, -1), .7)

func _music(game, room: Node3D) -> void:
	_prefab(room, "piano", "Piano", Vector3(-26.4, FY, 12.4), Vector2(1, 0))
	_prefab(room, "drum", "Drum", Vector3(-23.6, FY, 13.9), Vector2(0, -1), .8)
	_prefab(room, "drum", "Drum", Vector3(-22.5, FY, 14.1), Vector2(0, -1), .65)
	_prefab(room, "microphone", "Microphone", Vector3(-20.6, FY, 13.4), Vector2(0, -1), .8)
	_prefab(room, "guitar", "Guitar", Vector3(-18.6, FY, 14.4), Vector2(0, -1), .8)
	var table := _solid(game, room, "Instrument table", Vector3(-22.0, FY + .76, 6.2), Vector3(4.0, .06, 1.0), C_WOOD)
	for lx in [-1.8, 1.8]:
		_part(game, table, "Table leg", Vector3(lx, -.38, 0), Vector3(.08, .72, .9), C_WOOD_DARK)
	var top := FY + .79
	_prefab(room, "violin", "Violin", Vector3(-23.5, top, 6.2), Vector2(0, -1), .4)
	_prefab(room, "trumpet", "Trumpet", Vector3(-22.4, top, 6.2), Vector2(0, -1), .45)
	# Flute: a silver tube with keys.
	var flute := _cyl(game, room, "Flute", Vector3(-21.3, top + .04, 6.2), .035, .9, Color("c9d3d6"), "flute")
	flute.rotation.z = PI / 2
	for k in 4:
		_part(game, flute, "Flute key", Vector3(0, -.25 + k * .15, .03), Vector3(.05, .03, .02), C_IRON)
	# Maracas: two balls on handles.
	var maracas := _word_root(room, "Maracas", "maracas", Vector3(-20.5, top, 6.1), Vector3(.5, .45, .5), Vector3(0, .2, 0))
	for m in 2:
		var offset := Vector3(-.12 + m * .26, 0, -.1 + m * .2)
		var ball: Node3D = game.sphere("Maraca head", Vector3.ZERO, .1, [C_CORAL, C_SUN][m])
		ball.reparent(maracas, false)
		ball.position = offset + Vector3(0, .28, 0)
		_cyl(game, maracas, "Maraca handle", offset + Vector3(0, .1, 0), .025, .2, C_WOOD)
	# Tambourine: a frame ring with jingles.
	var tambourine := _word_root(room, "Tambourine", "tambourine", Vector3(-20.2, top, 6.5), Vector3(.4, .12, .4), Vector3(0, .05, 0))
	_cyl(game, tambourine, "Tambourine head", Vector3(0, .04, 0), .17, .07, C_WOOD)
	for j in 5:
		var angle := j * TAU / 5
		_cyl(game, tambourine, "Jingle", Vector3(cos(angle) * .18, .04, sin(angle) * .18), .035, .02, Color("c9d3d6"))
	_part(game, tambourine, "Tambourine skin", Vector3(0, .078, 0), Vector3(.22, .005, .22), C_TRIM)
	# Xylophone on a low stand: coloured bars, longest on the left.
	var xylophone := _word_root(room, "Xylophone", "xylophone", Vector3(-18.6, FY, 9.6), Vector3(1.3, .9, .7), Vector3(0, .45, 0))
	_solid(game, xylophone, "Xylophone stand", Vector3(0, .32, 0), Vector3(1.2, .64, .55), C_WOOD_DARK)
	var bar_colors := [C_CORAL, Color("ef8a3c"), C_SUN, Color("8fd067"), C_BLUE, Color("7b5cc4"), Color("c45ab3")]
	for i in 7:
		_part(game, xylophone, "Xylophone bar", Vector3(-.5 + i * .165, .68, 0), Vector3(.13, .05, .5 - i * .04), bar_colors[i])
	for side in [-1.0, 1.0]:
		var mallet := _cyl(game, xylophone, "Mallet", Vector3(.25 * side, .73, -.38), .012, .35, C_WOOD)
		mallet.rotation.x = PI / 2
	for x in [-23.0, -21.0, -19.0]:
		_prefab(room, "chair", "Music chair", Vector3(x, FY, 9.6), Vector2(0, 1))

func _art(game, room: Node3D) -> void:
	for z in [18.6, 21.8, 25.0]:
		_prefab(room, "easel", "Easel", Vector3(-26.0, FY, z), Vector2(1, 0), .9)
	var table := _solid(game, room, "Art table", Vector3(-20.5, FY + .76, 22.5), Vector3(4.6, .06, 1.4), C_WOOD)
	for lx in [-2.1, 2.1]:
		_part(game, table, "Table leg", Vector3(lx, -.38, 0), Vector3(.08, .72, 1.2), C_WOOD_DARK)
	var top := FY + .79
	_prefab(room, "palette", "Palette", Vector3(-21.8, top, 22.4), Vector2(0, -1), .45)
	_prefab(room, "paintbrush", "Paintbrush", Vector3(-21.0, top, 22.2), Vector2(1, 0), .35)
	_prefab(room, "paint_tube", "Paint tube", Vector3(-20.2, top, 22.7), Vector2(0, -1), .3)
	_prefab(room, "paint_tube", "Paint tube", Vector3(-19.9, top, 22.4), Vector2(0, -1), .3)
	_prefab(room, "scissors", "Scissors", Vector3(-19.1, top, 22.6), Vector2(0, -1), .3)
	for spot in [Vector2(-22.0, 21.1), Vector2(-19.0, 21.1), Vector2(-22.0, 23.9), Vector2(-19.0, 23.9)]:
		_prefab(room, "stool", "Art stool", Vector3(spot.x, FY, spot.y), Vector2(0, 1), .7)
	# Paintings on the divider's north face (z 15.125).
	var art_colors := [[C_SKY, Color("8fd067")], [Color("f6c1c1"), C_BLUE], [C_SUN, C_CORAL]]
	for i in 3:
		var frame := _part(game, room, "Painting", Vector3(-25.0 + i * 3.4, 2.2, 15.16), Vector3(1.5, 1.1, .04), C_WOOD, "painting")
		_part(game, frame, "Painting canvas", Vector3(0, 0, .025), Vector3(1.32, .92, .01), art_colors[i][0])
		_part(game, frame, "Painting shape", Vector3(.1, -.12, .032), Vector3(.6, .4, .01), art_colors[i][1])
	# Paint sink by the rear wall.
	_solid(game, room, "Sink counter", Vector3(-16.2, FY + .42, 27.5), Vector3(1.8, .84, .6), C_TRIM)
	_part(game, room, "Art sink", Vector3(-16.2, FY + .86, 27.5), Vector3(.9, .05, .45), C_SKY, "sink")
	var tap := _part(game, room, "Faucet", Vector3(-16.2, FY + .97, 27.7), Vector3(.06, .2, .06), C_IRON, "faucet")
	_part(game, tap, "Faucet spout", Vector3(0, .08, -.08), Vector3(.05, .04, .16), C_IRON)

## A bank of seven lockers against a wing's courtyard wall (wall x `wall_x`, the bank's doors
## toward `side` = -1 (toward -x) or +1).
func _lockers(game, wing: Node3D, wall_x: float, side: float, z: float) -> void:
	var depth := .45
	var x := wall_x + side * (WALL_T * .5 + depth * .5)
	var bank := _word_root(wing, "Lockers", "locker", Vector3(x, 0, z), Vector3(depth + .05, 1.95, 3.6), Vector3(0, .975, 0))
	_solid(game, bank, "Locker body", Vector3(0, .95, 0), Vector3(depth, 1.9, 3.5), C_BLUE)
	var face := side * (depth * .5 + .01)
	for i in 7:
		var lz := -1.5 + i * .5
		_part(game, bank, "Locker handle", Vector3(face, 1.05, lz + .17), Vector3(.02, .16, .04), C_IRON)
		_part(game, bank, "Locker vent", Vector3(face, 1.65, lz), Vector3(.02, .05, .3), C_IRON)
		if i > 0:
			_part(game, bank, "Locker seam", Vector3(face, .95, lz - .25), Vector3(.02, 1.86, .03), C_IRON)

## The courtyard between the wings: paving, a play mat, slide, monkey bars, seesaw,
## merry-go-round, sandbox, benches and two trees.
func _courtyard(game, yard: Node3D) -> void:
	_part(game, yard, "Courtyard paving", Vector3(0, .02, 16.9), Vector3(28.6, .04, 22.2), C_STONE)
	for x in [-13.25, 13.25]:
		_part(game, yard, "Passage paving", Vector3(x, .02, -3.2), Vector3(2.2, .04, 18.0), C_STONE)
	_part(game, yard, "Play mat", Vector3(-6.0, .055, 18.0), Vector3(9.0, .03, 18.0), C_CORAL)
	# Slide: platform on four posts, ladder on -z, chute down toward +z.
	var slide := _word_root(yard, "Slide", "slide", Vector3(-6.0, .07, 12.0), Vector3(1.6, 2.0, 4.4), Vector3(0, 1.0, 1.0))
	for corner in [Vector2(-.6, -.6), Vector2(.6, -.6), Vector2(-.6, .6), Vector2(.6, .6)]:
		_cyl(game, slide, "Slide post", Vector3(corner.x, .85, corner.y), .06, 1.7, C_IRON, "", true)
	_part(game, slide, "Slide platform", Vector3(0, 1.6, 0), Vector3(1.4, .1, 1.4), C_SUN)
	var ladder := _word_root(slide, "Slide ladder", "ladder", Vector3(0, 0, -.8), Vector3(.8, 1.7, .2), Vector3(0, .85, 0))
	for lx in [-.35, .35]:
		_part(game, ladder, "Ladder rail", Vector3(lx, .85, 0), Vector3(.06, 1.7, .06), C_IRON)
	for r in 5:
		_part(game, ladder, "Ladder rung", Vector3(0, .3 + r * .3, 0), Vector3(.7, .05, .05), C_SUN)
	var chute := _part(game, slide, "Slide chute", Vector3(0, .85, 1.85), Vector3(.8, .06, 2.72), C_BLUE)
	chute.rotation.x = atan2(1.45, 2.3)
	for lx in [-.42, .42]:
		_part(game, chute, "Chute rail", Vector3(lx, .1, 0), Vector3(.05, .2, 2.72), C_BLUE)
	# Monkey bars: two end frames and rungs overhead.
	var bars := _word_root(yard, "Monkey bars", "monkey bars", Vector3(-6.0, .07, 22.0), Vector3(5.4, 2.3, 1.2), Vector3(0, 1.15, 0))
	for x in [-2.5, 2.5]:
		for z in [-.5, .5]:
			_cyl(game, bars, "Bars post", Vector3(x, 1.1, z), .06, 2.2, C_IRON, "", true)
	for z in [-.5, .5]:
		_part(game, bars, "Bars rail", Vector3(0, 2.2, z), Vector3(5.1, .07, .07), C_IRON)
	for i in 9:
		_part(game, bars, "Bars rung", Vector3(-2.0 + i * .5, 2.22, 0), Vector3(.05, .05, 1.0), C_SUN)
	# Seesaw.
	var seesaw := _word_root(yard, "Seesaw", "seesaw", Vector3(4.0, .04, 22.5), Vector3(3.8, 1.0, .7), Vector3(0, .5, 0))
	_solid(game, seesaw, "Seesaw pivot", Vector3(0, .22, 0), Vector3(.3, .44, .4), C_IRON)
	var plank := _part(game, seesaw, "Seesaw plank", Vector3(0, .5, 0), Vector3(3.6, .08, .32), C_SUN)
	plank.rotation.z = .12
	for px in [-1.55, 1.55]:
		_part(game, plank, "Seesaw handle", Vector3(px * .85, .2, 0), Vector3(.05, .35, .3), C_CORAL)
	# Merry-go-round.
	var ride := _word_root(yard, "Merry-go-round", "merry-go-round", Vector3(4.0, .04, 12.5), Vector3(3.0, 1.1, 3.0), Vector3(0, .55, 0))
	_cyl(game, ride, "Ride deck", Vector3(0, .2, 0), 1.4, .15, C_CORAL, "", true)
	_cyl(game, ride, "Ride hub", Vector3(0, .6, 0), .08, .8, C_IRON)
	for turn in [0.0, PI / 2]:
		var bar := _part(game, ride, "Ride bar", Vector3(0, .95, 0), Vector3(2.3, .05, .05), C_SUN)
		bar.rotation.y = turn
	for k in 4:
		var angle := k * PI / 2
		_part(game, ride, "Ride upright", Vector3(cos(angle) * 1.15, .62, sin(angle) * 1.15), Vector3(.05, .66, .05), C_SUN)
	# Sandbox with a bucket and a shovel.
	var sandbox := _word_root(yard, "Sandbox", "sandbox", Vector3(9.0, .04, 24.5), Vector3(3.2, .4, 3.2), Vector3(0, .15, 0))
	for edge in [[Vector3(0, .15, -1.53), Vector3(3.2, .3, .14)], [Vector3(0, .15, 1.53), Vector3(3.2, .3, .14)], [Vector3(-1.53, .15, 0), Vector3(.14, .3, 2.92)], [Vector3(1.53, .15, 0), Vector3(.14, .3, 2.92)]]:
		_solid(game, sandbox, "Sandbox frame", edge[0], edge[1], C_WOOD)
	_part(game, sandbox, "Sand", Vector3(0, .1, 0), Vector3(2.92, .2, 2.92), C_SAND)
	_cyl(game, yard, "Bucket", Vector3(8.4, .37, 24.0), .14, .22, C_CORAL, "bucket")
	var shovel := _part(game, yard, "Shovel", Vector3(9.6, .27, 25.0), Vector3(.12, .03, .55), C_BLUE, "shovel")
	_part(game, shovel, "Shovel blade", Vector3(0, 0, .3), Vector3(.22, .03, .2), C_BLUE)
	# Benches and trees.
	for spec in [[Vector3(10.6, .04, 9.0), Vector2(-1, 0)], [Vector3(10.6, .04, 17.0), Vector2(-1, 0)], [Vector3(-10.8, .04, 8.6), Vector2(1, 0)], [Vector3(0.0, .04, 27.4), Vector2(0, -1)]]:
		_prefab(yard, "bench", "Courtyard bench", spec[0], spec[1])
	for spot in [Vector2(10.0, 20.6), Vector2(-11.0, 25.5)]:
		_solid(game, yard, "Tree planter", Vector3(spot.x, .25, spot.y), Vector3(1.4, .5, 1.4), C_STONE)
		_cyl(game, yard, "Tree trunk", Vector3(spot.x, 1.45, spot.y), .16, 2.0, C_WOOD_DARK)
		var crown: Node3D = game.sphere("Tree crown", Vector3.ZERO, 1.3, C_LEAF)
		crown.reparent(yard, false)
		crown.position = Vector3(spot.x, 3.1, spot.y)

## The canteen: an open-fronted pavilion behind the courtyard (z 30..40) with a serving counter
## and four tables.
func _canteen(game, canteen: Node3D) -> void:
	var h := 3.6
	_solid(game, canteen, "Canteen floor", Vector3(0, FY - .1, 35.0), Vector3(24.0, .2, 10.0), C_FLOOR)
	_wall(game, canteen, "Canteen rear wall", true, 39.875, -12.0, 12.0, h)
	for x in [-11.875, 11.875]:
		_wall(game, canteen, "Canteen side wall", false, x, 34.0, 39.75, h)
	for x in [-11.85, -4.0, 4.0, 11.85]:
		_cyl(game, canteen, "Canteen post", Vector3(x, h * .5, 30.25), .12, h, C_IRON, "", true)
	_part(game, canteen, "Canteen ceiling", Vector3(0, h - .03, 35.0), Vector3(24.0, .06, 9.75), C_TRIM)
	_solid(game, canteen, "Canteen roof", Vector3(0, h + .12, 35.0), Vector3(24.6, .24, 10.6), C_ROOF)
	_part(game, canteen, "Canteen fascia", Vector3(0, 3.3, 29.74), Vector3(6.0, .6, .08), C_TRIM)
	_sign(canteen, "CAFETERIA", Vector3(0, 3.3, 29.69), Vector2(0, -1))
	# Serving counter on the rear wall, a menu board above it.
	_solid(game, canteen, "Serving counter", Vector3(0, FY + .48, 38.6), Vector3(10.0, .96, .8), C_WOOD)
	_part(game, canteen, "Counter top", Vector3(0, FY + .985, 38.6), Vector3(10.2, .05, .9), C_TRIM)
	_part(game, canteen, "Menu board", Vector3(0, 2.4, 39.72), Vector3(3.4, 1.2, .05), C_IRON)
	var top := FY + 1.01
	for i in 3:
		_part(game, canteen, "Tray", Vector3(-4.0 + i * .9, top + .015, 38.5), Vector3(.7, .03, .45), [C_CORAL, C_BLUE, C_SUN][i], "tray")
	_prefab(canteen, "plate", "Plate", Vector3(-1.2, top, 38.5), Vector2(0, -1), .4)
	_prefab(canteen, "bowl", "Bowl", Vector3(-.4, top, 38.5), Vector2(0, -1), .35)
	_prefab(canteen, "spoon", "Spoon", Vector3(.2, top, 38.4), Vector2(1, 0), .3)
	_prefab(canteen, "cup", "Cup", Vector3(.8, top, 38.5), Vector2(0, -1), .3)
	_prefab(canteen, "apple", "Apple", Vector3(1.6, top, 38.4), Vector2(0, -1), .22)
	_prefab(canteen, "apple", "Apple", Vector3(1.9, top, 38.6), Vector2(0, -1), .22)
	_prefab(canteen, "milk", "Milk", Vector3(2.7, top, 38.5), Vector2(0, -1), .3)
	_part(game, canteen, "Juice", Vector3(3.3, top + .1, 38.5), Vector3(.14, .2, .09), C_SUN, "juice")
	_prefab(canteen, "lunch", "Lunch", Vector3(4.1, top, 38.5), Vector2(0, -1), .45)
	# Tables with bench seats.
	for spot in [Vector2(-8.0, 33.4), Vector2(-3.0, 33.4), Vector2(3.0, 33.4), Vector2(8.0, 33.4)]:
		var table := _solid(game, canteen, "Canteen table", Vector3(spot.x, FY + .76, spot.y), Vector3(2.6, .06, 1.1), C_TRIM, "table")
		for lx in [-1.1, 1.1]:
			_part(game, table, "Table leg", Vector3(lx, -.38, 0), Vector3(.08, .72, .9), C_IRON)
		for side in [-1.0, 1.0]:
			_solid(game, canteen, "Bench seat", Vector3(spot.x, FY + .23, spot.y + side * .9), Vector3(2.4, .46, .35), C_WOOD)
	_prefab(canteen, "plate", "Plate", Vector3(-3.4, FY + .79, 33.3), Vector2(0, -1), .4)
	_prefab(canteen, "apple", "Apple", Vector3(-2.6, FY + .79, 33.5), Vector2(0, -1), .22)
	_prefab(canteen, "water_bottle", "Water bottle", Vector3(3.4, FY + .79, 33.3), Vector2(0, -1), .3)

## The sports court beside the pool (x -27..-14, z 30.5..58.5): blue surface, lines, two hoops.
func _court(game, court: Node3D) -> void:
	var cx := -20.5
	_part(game, court, "Court surface", Vector3(cx, .02, 44.5), Vector3(13.0, .04, 28.0), C_BLUE)
	for line in [[Vector3(cx - 6.2, .046, 44.5), Vector3(.1, .012, 27.0)], [Vector3(cx + 6.2, .046, 44.5), Vector3(.1, .012, 27.0)], [Vector3(cx, .046, 31.05), Vector3(12.5, .012, .1)], [Vector3(cx, .046, 57.95), Vector3(12.5, .012, .1)], [Vector3(cx, .046, 44.5), Vector3(12.3, .012, .1)]]:
		_part(game, court, "Court line", line[0], line[1], C_TRIM)
	_prefab(court, "basketball_hoop", "Basketball hoop", Vector3(cx, .04, 31.6), Vector2(0, 1))
	_prefab(court, "basketball_hoop", "Basketball hoop", Vector3(cx, .04, 57.4), Vector2(0, -1))
	_prefab(court, "basketball", "Basketball", Vector3(cx - 1.0, .04, 41.5), Vector2(0, -1), .35)
	_prefab(court, "soccer_ball", "Soccer ball", Vector3(cx + 1.5, .04, 47.0), Vector2(0, -1), .35)

## The outdoor pool behind the canteen: a raised basin (25 x 12 water) on a deck, lane ropes, a
## diving board, a ladder, a lifebuoy, loungers with towels and a shower hut.
func _pool(game, pool: Node3D) -> void:
	_part(game, pool, "Pool deck", Vector3(8.0, .04, 51.0), Vector3(40.0, .08, 16.0), C_STONE)
	var deck := .08
	var wall_h := .9
	var wy := deck + wall_h * .5
	for spec in [[Vector3(8.0, wy, 44.8), Vector3(25.8, wall_h, .4)], [Vector3(8.0, wy, 57.2), Vector3(25.8, wall_h, .4)], [Vector3(-4.7, wy, 51.0), Vector3(.4, wall_h, 12.0)], [Vector3(20.7, wy, 51.0), Vector3(.4, wall_h, 12.0)]]:
		_solid(game, pool, "Pool wall", spec[0], spec[1], C_TRIM)
	var cy := deck + wall_h + .04
	_part(game, pool, "Pool coping", Vector3(8.0, cy, 44.8), Vector3(26.6, .08, .55), C_STONE)
	_part(game, pool, "Pool coping", Vector3(8.0, cy, 57.2), Vector3(26.6, .08, .55), C_STONE)
	_part(game, pool, "Pool coping", Vector3(-4.7, cy, 51.0), Vector3(.55, .08, 11.85), C_STONE)
	_part(game, pool, "Pool coping", Vector3(20.7, cy, 51.0), Vector3(.55, .08, 11.85), C_STONE)
	_part(game, pool, "Pool water", Vector3(8.0, .82, 51.0), Vector3(25.0, .06, 12.0), C_WATER, "swimming pool")
	for z in [48.0, 51.0, 54.0]:
		_part(game, pool, "Lane rope", Vector3(8.0, .86, z), Vector3(25.0, .05, .06), C_CORAL)
	# Diving board at the west end.
	_solid(game, pool, "Diving stand", Vector3(-6.3, deck + .6, 51.0), Vector3(1.0, 1.2, .8), C_IRON)
	_solid(game, pool, "Diving board", Vector3(-4.9, deck + 1.24, 51.0), Vector3(3.2, .08, .6), C_BLUE, "diving board")
	# Pool ladder over the south wall.
	var ladder := _word_root(pool, "Pool ladder", "ladder", Vector3(12.0, 0, 44.45), Vector3(.8, 1.5, .3), Vector3(0, .75, 0))
	for lx in [-.3, .3]:
		_part(game, ladder, "Ladder rail", Vector3(lx, .75, 0), Vector3(.05, 1.4, .05), Color("c9d3d6"))
		_part(game, ladder, "Ladder hook", Vector3(lx, 1.42, .3), Vector3(.05, .05, .6), Color("c9d3d6"))
	for r in 3:
		_part(game, ladder, "Ladder rung", Vector3(0, .35 + r * .3, 0), Vector3(.6, .04, .05), Color("c9d3d6"))
	# Lifebuoy on a post.
	_solid(game, pool, "Lifebuoy post", Vector3(23.0, deck + .8, 45.3), Vector3(.12, 1.6, .12), C_WOOD)
	var buoy := _word_root(pool, "Lifebuoy", "lifebuoy", Vector3(23.0, 1.25, 45.2), Vector3(.9, .9, .2))
	var ring := MeshInstance3D.new()
	ring.name = "Lifebuoy ring"
	var torus := TorusMesh.new()
	torus.inner_radius = .26
	torus.outer_radius = .42
	ring.mesh = torus
	ring.material_override = game.material_for(C_CORAL)
	ring.rotation.x = PI / 2
	buoy.add_child(ring)
	for k in 4:
		var angle := PI / 4 + k * PI / 2
		var band := _part(game, buoy, "Lifebuoy band", Vector3(cos(angle) * .34, sin(angle) * .34, 0), Vector3(.1, .17, .18), C_TRIM)
		band.rotation.z = angle
	# Loungers with towels on the east deck.
	for i in 3:
		var x := 23.4 + i * 1.5
		_solid(game, pool, "Lounger", Vector3(x, deck + .18, 48.6), Vector3(.75, .36, 2.0), C_TRIM)
		var back := _part(game, pool, "Lounger back", Vector3(x, deck + .55, 49.4), Vector3(.75, .06, .8), C_TRIM)
		back.rotation.x = -.7
		if i < 2:
			_part(game, pool, "Towel", Vector3(x, deck + .375, 48.3), Vector3(.6, .03, 1.1), [C_CORAL, C_BLUE][i], "towel")
	# Shower hut (open toward -z) at the east end.
	_wall(game, pool, "Shower wall", true, 58.4, 21.6, 27.4, 2.6)
	for x in [21.6, 27.4]:
		_wall(game, pool, "Shower wall", false, x, 54.6, 58.275, 2.6)
	_solid(game, pool, "Shower roof", Vector3(24.5, 2.68, 56.5), Vector3(6.4, .16, 4.4), C_ROOF)
	for x in [23.2, 25.8]:
		var shower := _word_root(pool, "Shower", "shower", Vector3(x, deck, 58.1), Vector3(.5, 2.3, .5), Vector3(0, 1.15, -.1))
		_cyl(game, shower, "Shower pipe", Vector3(0, 1.1, 0), .04, 2.2, C_IRON)
		_part(game, shower, "Shower head", Vector3(0, 2.1, -.2), Vector3(.3, .06, .3), Color("c9d3d6"))
		_part(game, shower, "Shower arm", Vector3(0, 2.15, -.1), Vector3(.05, .05, .25), C_IRON)
	# The pool sign on two posts at the deck's south edge, toward the canteen.
	for x in [6.4, 9.6]:
		_cyl(game, pool, "Sign post", Vector3(x, 1.25, 43.4), .06, 2.5, C_IRON, "", true)
	_part(game, pool, "Pool sign board", Vector3(8.0, 2.2, 43.4), Vector3(3.6, .7, .08), C_BLUE)
	_sign(pool, "SWIMMING POOL", Vector3(8.0, 2.2, 43.35), Vector2(0, -1))

## The front lot: a flagpole before Wing B, a bike rack before Wing A and a bus stop by the bus.
func _front_lot(game, lot: Node3D) -> void:
	_solid(game, lot, "Flagpole base", Vector3(-18.5, .15, -15.0), Vector3(1.0, .3, 1.0), C_STONE)
	_cyl(game, lot, "Flagpole", Vector3(-18.5, 3.6, -15.0), .07, 6.6, C_IRON, "", true)
	var flag := _part(game, lot, "School flag", Vector3(-17.75, 6.2, -15.0), Vector3(1.4, .9, .03), C_BLUE, "flag")
	_part(game, flag, "Flag star", Vector3(0, 0, .02), Vector3(.3, .3, .01), C_SUN)
	# Bike rack: a rail and five hoops, two bicycles.
	_part(game, lot, "Bike rack rail", Vector3(25.0, .1, -15.0), Vector3(3.4, .06, .06), C_IRON)
	for i in 5:
		var hx := 23.6 + i * .7
		for dz in [-.25, .25]:
			_part(game, lot, "Bike rack leg", Vector3(hx, .4, -15.0 + dz), Vector3(.05, .8, .05), C_IRON)
		_part(game, lot, "Bike rack top", Vector3(hx, .8, -15.0), Vector3(.05, .05, .55), C_IRON)
	_prefab(lot, "bicycle", "Bicycle", Vector3(24.0, 0, -15.0), Vector2(1, 0), .7)
	_prefab(lot, "bicycle", "Bicycle", Vector3(25.4, 0, -15.0), Vector2(1, 0), .7)
	# Bus stop shelter beside the bus bay.
	var stop := _word_root(lot, "Bus stop", "bus stop", Vector3(-20.0, 0, -27.0), Vector3(3.2, 2.6, 1.4), Vector3(0, 1.3, 0))
	_solid(game, stop, "Shelter back", Vector3(0, 1.2, .6), Vector3(3.0, 2.0, .06), C_GLASS)
	_solid(game, stop, "Shelter roof", Vector3(0, 2.45, 0), Vector3(3.2, .1, 1.4), C_ROOF)
	for x in [-1.5, 1.5]:
		_part(game, stop, "Shelter post", Vector3(x, 1.2, .55), Vector3(.08, 2.4, .08), C_IRON)
	_solid(game, stop, "Shelter seat", Vector3(0, .45, .35), Vector3(2.4, .08, .4), C_WOOD)
	_part(game, stop, "Bus stop sign", Vector3(1.9, 2.0, -.5), Vector3(.5, .5, .04), C_SUN)
	_part(game, stop, "Bus stop pole", Vector3(1.9, 1.1, -.5), Vector3(.06, 2.2, .06), C_IRON)


# ------------------------------------------------------------------ one school building
## The front block, the wings and the canteen become one building round the playground (user,
## 14 Dec 2026: "all the structure should have a connection towards the middle playground ...
## different wings connected together"; docs/guides/TOWN_DESIGN_BRIEF.md "One school building").
## Front block: a corridor along the front wall (z -11.95..-9.1) that opens into both wings, and an
## entrance hall (x HALL) from the front door to a new door onto the playground; the two
## classrooms lie on either side. The gaps beside the block become link corridors, a covered
## walkway runs all round the playground, and the roofs, walls and brick base match.
const HALL := Vector2(-1.6, 2.0)
const CORRIDOR_Z := -9.0
const PART_T := .2
const ROOM_DOOR := [-6.2, 2.0]
const YARD_DOOR := Vector2(-1.1, 1.5)
const LINK_DOOR := Vector2(-11.4, -9.1)
const MAIN_H := 4.6
const C_PLASTER := Color("f2e6cf")
const C_BRICK := Color("b97e4a")

## Rooms: posters, plaques and the supplies table go to their new walls, the old divider gives way
## to the hall and corridor walls, and three openings are cut through the shell.
func one_building_rooms(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var objects: Node3D = school.get_node("RetainedLearningObjects")
	_find_sign_template(school)
	# The divider's posters keep their faces and move with the wall to the hall's west side.
	_shift(town, AABB(Vector3(-.2, 1.0, -3.2), Vector3(.155, 2.6, 8.6)), Transform3D(Basis(), Vector3(HALL.x, 0, 0)))
	_shift(town, AABB(Vector3(.095, .35, -3.25), Vector3(.255, 4.2, 8.8)), Transform3D(Basis(), Vector3(HALL.x, 0, 0)))
	# Months: along the side wall, out of the corridor, above the music corner.
	_shift(town, AABB(Vector3(-11.749, 1.6, -11.6), Vector3(.18, 2.0, 4.0)), Transform3D(Basis(), Vector3(0, 0, 2.9)))
	# The front wall's posters, notice board and pictures go to the corridor wall's classroom side.
	var south := Vector3(0, 0, CORRIDOR_Z + PART_T * .5 + 11.95)
	_shift(town, AABB(Vector3(-11.5, 1.6, -11.949), Vector3(9.5, 2.1, .2)), Transform3D(Basis(), south))
	_shift(town, AABB(Vector3(2.2, 1.6, -11.949), Vector3(9.0, 2.1, .2)), Transform3D(Basis(), south))
	# The continent chart beside them (it faced -x; now +z).
	var chart := Vector3(11.68, 2.3, -10.0)
	var quarter := Basis(Vector3.UP, PI / 2)
	var chart_to := Vector3(3.5, 2.3, CORRIDOR_Z + PART_T * .5 + .07)
	_shift(town, AABB(Vector3(11.5, 1.5, -11.1), Vector3(.249, 1.6, 2.2)), Transform3D(quarter, chart_to - quarter * chart))
	# The supplies table and what lies on it, into the classroom.
	_shift(town, AABB(Vector3(-10.3, .002, -11.5), Vector3(7.6, 1.59, 1.2)), Transform3D(Basis(), Vector3(.6, 0, 2.7)))
	# "CLASSROOM" over the classroom's new door, read from the hall.
	var plaque := Vector3(-6.4, 4.0, -11.91)
	_shift(town, AABB(Vector3(-8.2, 3.7, -11.949), Vector3(3.6, .7, .15)), Transform3D(quarter, Vector3(HALL.x + PART_T * .5 + .04, 3.35, ROOM_DOOR[0]) - quarter * plaque))
	var divider: Node3D = school.get_node("ApprovedShell/Center dividing wall")
	divider.free()
	var inner := Node3D.new()
	inner.name = "Inner walls"
	school.add_child(inner)
	for x in [HALL.x, HALL.y]:
		_inner_wall(game, inner, "Hall wall", false, x, CORRIDOR_Z, 5.55, [ROOM_DOOR])
	_inner_wall(game, inner, "Corridor wall", true, CORRIDOR_Z, -11.75, HALL.x + PART_T * .5, [])
	_inner_wall(game, inner, "Corridor wall", true, CORRIDOR_Z, HALL.y - PART_T * .5, 11.75, [])
	_sign(inner, "SCIENCE CLASSROOM", Vector3(HALL.y - PART_T * .5 - .03, 3.35, ROOM_DOOR[0]), Vector2(-1, 0))
	# Openings: the playground door and the two wing doors.
	_open(town, AABB(Vector3(YARD_DOOR.x, 0, 5.45), Vector3(YARD_DOOR.y - YARD_DOOR.x, DOOR_H, .95)))
	for side in [-1.0, 1.0]:
		var x0 := 11.6 if side > 0 else -12.4
		_open(town, AABB(Vector3(x0, 0, LINK_DOOR.x), Vector3(.8, DOOR_H, LINK_DOOR.y - LINK_DOOR.x)))
		_lining(game, inner, false, side * 11.95, LINK_DOOR, .5)
	_lining(game, inner, true, 5.74, YARD_DOOR, .5)
	# A light ceiling under the dark roof, up to the walls.
	_part(game, inner, "Ceiling", Vector3(0, 4.55, -3.2), Vector3(23.48, .06, 17.48), C_TRIM)
	# Lockers in the hall and along the corridor.
	_lockers(game, inner, HALL.y + .025, -1.0, 1.2)
	for x in [-6.2, 6.8]:
		var bank := Node3D.new()
		bank.name = "Corridor lockers"
		inner.add_child(bank, true)
		bank.position = Vector3(x, 0, CORRIDOR_Z + .025)
		bank.rotation.y = -PI / 2
		_lockers(game, bank, 0, -1.0, 0)
	print("one_building_rooms: corridor, hall and three openings; children of objects %d" % objects.get_child_count())

## The links beside the front block, the covered walkway round the playground and the canteen's sides.
func one_building_ring(town: Node3D, game) -> void:
	var campus: Node3D = town.get_node("Buildings/School/" + CAMPUS)
	var ring := Node3D.new()
	ring.name = "Links"
	campus.add_child(ring)
	for side in [-1.0, 1.0]:
		var cx: float = side * 13.25
		_solid(game, ring, "Link floor", Vector3(cx, -.055, -3.2), Vector3(2.5, .2, 18.0), C_FLOOR)
		var a := minf(side * 12.12, side * 14.375)
		_wall(game, ring, "Link front wall", true, -12.2, a, a + 2.255, MAIN_H, [], true)
		_part(game, ring, "Link ceiling", Vector3(cx, 4.45, -3.2), Vector3(2.26, .06, 17.7), C_TRIM)
		# The front block's old outside wall is the link's inner wall now: plaster over its brick.
		_part(game, ring, "Link inner wall", Vector3(side * 12.17, 2.24, -1.72), Vector3(.06, 4.4, 14.72), C_WALL)
		_solid(game, ring, "Link roof", Vector3(side * 13.225, MAIN_H + .12, -3.2), Vector3(2.05, .24, 18.4), C_ROOF)
		_solid(game, ring, "Link header", Vector3(cx, (DOOR_H + MAIN_H) * .5, 5.7), Vector3(2.25, MAIN_H - DOOR_H, .25), C_WALL)
		for x in [side * 12.17, side * 14.33]:
			_part(game, ring, "Doorway trim", Vector3(x, DOOR_H * .5, 5.7), Vector3(.1, DOOR_H, .31), C_TRIM)
		# The corner between a wing and the canteen: walls and a way out to the court or the pool.
		_wall(game, ring, "Corner wall", false, side * 14.5, 28.125, 30.125, 3.64)
		var b := minf(side * 12.0, side * 14.375)
		_wall(game, ring, "Corner wall", true, 30.0, b, b + 2.375, 3.64, [[side * 13.2, 1.7]])
		_part(game, ring, "Corner roof", Vector3(side * 13.5, 3.7, 29.9), Vector3(2.35, .12, .5), C_TRIM)
		_wall(game, ring, "Canteen window wall", false, side * 11.875, 30.4, 34.0, 3.6, [], true)
		_part(game, ring, "Side path", Vector3(side * 13.25, .02, 36.6), Vector3(1.9, .04, 12.8), C_STONE)
	# The walkway: behind the front block and before the canteen, joining the wings' own canopies.
	_part(game, ring, "Walkway canopy", Vector3(0, 3.7, 6.98), Vector3(24.9, .12, 1.9), C_TRIM)
	_part(game, ring, "Walkway canopy", Vector3(0, 3.7, 28.83), Vector3(29.2, .12, 1.64), C_TRIM)
	_part(game, ring, "Walkway paving", Vector3(0, .02, 29.0), Vector3(29.2, .04, 2.0), C_STONE)
	for x in [-11.4, -7.0, -3.0, 3.4, 7.0, 11.4]:
		_cyl(game, ring, "Canopy post", Vector3(x, 1.82, 7.78), .08, 3.64, C_IRON, "", true)
	for x in [-11.4, -5.6, 5.6, 11.4]:
		_cyl(game, ring, "Canopy post", Vector3(x, 1.82, 28.2), .08, 3.64, C_IRON, "", true)
	# The front block looks onto the playground: windows on its rear wall.
	for x in [-9.4, -5.0, 5.2, 9.4]:
		_part(game, ring, "Yard window glass", Vector3(x, 2.05, 5.92), Vector3(2.5, 1.6, .06), C_GLASS, "window")
		for y in [1.21, 2.89]:
			_part(game, ring, "Yard window rail", Vector3(x, y, 5.94), Vector3(2.74, .1, .14), C_TRIM)
		for dx in [-1.31, 0.0, 1.31]:
			_part(game, ring, "Yard window post", Vector3(x + dx, 2.05, 5.94), Vector3(.1, 1.58, .12), C_TRIM)
	print("one_building_ring: links, walkway, corners")

## One look: the wings get the front block's roof height, plaster and brick base, and the entrance
## hall a raised gable that shows from the street and from the playground.
func one_building_look(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var campus: Node3D = school.get_node(CAMPUS)
	var look := Node3D.new()
	look.name = "One roofline"
	campus.add_child(look)
	var roofs := 0
	for wing in [campus.get_node("Wing A"), campus.get_node("Wing B")]:
		wing.get_node("Wing roof").position.y += MAIN_H - WING_H
		roofs += 1
	var y := (WING_H + MAIN_H) * .5
	for side in [-1.0, 1.0]:
		var cx: float = side * 21.0
		for x in [side * 14.5, side * 27.5]:
			_part(game, look, "Wall top", Vector3(x, y, 7.9), Vector3(.25, MAIN_H - WING_H, 40.2), C_WALL)
		for z in [-12.2, 28.0]:
			_part(game, look, "Wall top", Vector3(cx, y, z), Vector3(12.75, MAIN_H - WING_H, .25), C_WALL)
		# Brick base: outside faces, and the courtyard faces between the doorways.
		_part(game, look, "Wing brick base", Vector3(side * 27.655, .5, 7.9), Vector3(.06, 1.0, 40.5), C_BRICK)
		for z in [-12.355, 28.155]:
			_part(game, look, "Wing brick base", Vector3(cx, .5, z), Vector3(13.25, 1.0, .06), C_BRICK)
		_part(game, look, "Wing brick base", Vector3(side * 13.25, .5, -12.355), Vector3(2.25, 1.0, .06), C_BRICK)
		var stops: Array = [5.85, 8.74, 11.26, 18.34, 20.86, 28.0] if side > 0 else [5.26, 16.14, 18.66, 28.0]
		for i in range(0, stops.size(), 2):
			_part(game, look, "Wing brick base", Vector3(side * 14.345, .5, (stops[i] + stops[i + 1]) * .5), Vector3(.06, 1.0, stops[i + 1] - stops[i]), C_BRICK)
	for spec in [[Vector3(0, .5, 40.03), Vector3(24.1, 1.0, .06)], [Vector3(-12.03, .5, 35.1), Vector3(.06, 1.0, 9.8)], [Vector3(12.03, .5, 35.1), Vector3(.06, 1.0, 9.8)]]:
		_part(game, look, "Canteen brick base", spec[0], spec[1], C_BRICK)
	# The hall's raised roof.
	_solid(game, look, "Hall gable wall", Vector3(0, 5.39, -3.2), Vector3(6.4, 1.1, 18.2), C_PLASTER)
	var ridge := _prism(game, look, "Hall gable roof", Vector3(0, 6.59, -3.2), Vector3(7.2, 1.3, 18.8), C_ROOF)
	var body := StaticBody3D.new()
	body.name = "Gable body"
	ridge.add_child(body)
	var shape := CollisionShape3D.new()
	shape.shape = ridge.mesh.create_convex_shape()
	body.add_child(shape)
	for z in [-12.33, 5.93]:
		_part(game, look, "Gable window", Vector3(0, 5.4, z), Vector3(4.4, .6, .06), C_GLASS, "window")
		for x in [-2.25, -.75, .75, 2.25]:
			_part(game, look, "Gable window post", Vector3(x, 5.4, z), Vector3(.1, .72, .1), C_TRIM)
	# Plaster on every wing and canteen wall (their own grey-blue wall material goes).
	var old: Material = campus.get_node("Wing A/Outer wall base").find_children("*", "MeshInstance3D", true, false)[0].material_override
	assert(old != null, "one_building_look: wing wall material not found")
	var fresh: Material = game.material_for(C_WALL)
	var plaster: Material = game.material_for(C_PLASTER)
	var count := 0
	for mesh in campus.find_children("*", "MeshInstance3D", true, false):
		if mesh.material_override == old or mesh.material_override == fresh:
			mesh.material_override = plaster
			count += 1
	print("one_building_look: %d roofs raised, %d walls in plaster" % [roofs, count])

## The school bus stays drivable while the closed school is not loaded: it moves to the town's vehicles.
func bus_to_town(town: Node3D, _game) -> void:
	var bus := town.get_node("RelocatedSites/School/SchoolBus") as Node3D
	var at := bus.global_transform
	bus.reparent(town.get_node("Vehicles"), false)
	bus.global_transform = at
	print("bus_to_town: ", town.get_path_to(bus), " ", bus.position)

func one_building_finish(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 5)
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "school")

## Balls and round posts with fewer sides (14 Dec 2026, phone speed): a poster's thumbnail face
## had as many triangles as a tree. Each keeps its size; its mesh is replaced, never changed, as
## other buildings may share it.
func lighter_rounds(town: Node3D, _game) -> void:
	var count := _lighter(town, ["Buildings/School", "Map facades/SCHOOL", "RelocatedSites/School"])
	print("lighter_rounds: %d round pieces" % count)

## The science room's door sign the size of the classroom's, and plaster over the last strip of the
## old outside wall beside each link's door.
func one_building_details(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	school.get_node("Inner walls/Science Classroom sign").pixel_size = .005
	var ring: Node3D = school.get_node(CAMPUS + "/Links")
	for side in [-1.0, 1.0]:
		_part(game, ring, "Link inner wall", Vector3(side * 12.17, 2.24, -11.74), Vector3(.06, 4.4, .66), C_WALL)
		_part(game, ring, "Link inner wall", Vector3(side * 12.17, 3.63, -10.245), Vector3(.06, 1.62, 2.33), C_WALL)

# -------------------------------------------------------- bigger school (14 Dec 2026)
# User, 14 Dec 2026: fewer walls in the front, taller ceilings, the court and the pool under the
# school's roof and the library inside it, while the closed school stays near the hospital's
# memory. Design: docs/guides/TOWN_DESIGN_BRIEF.md ("Bigger school and library").

## The sports hall's height and how far the front block's and wings' ceilings and roofs rise.
const HALL_H := 8.6
const LIFT := 1.5
## The library's whole site and facade (unit "library" until 14 Dec 2026) move into the sports
## hall by this much (town units); its entrance faces the hall (+z).
const LIBRARY_MOVE := Vector3(-19.5, 0, 235.84)
const POOL_MOVE := Vector3(-4, 0, 0)

## The front block opens up: the corridor walls and their lockers go, and the hall walls start
## where the rooms' desks do (z -3.3). In front of that one wide opening under a beam that keeps
## the CLASSROOM and SCIENCE CLASSROOM signs; the corridor's posters go back to the front wall.
func open_front(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var inner: Node3D = school.get_node("Inner walls")
	var back := Transform3D(Basis(), Vector3(0, 0, -3.05))   # corridor wall face (-8.9) to the front wall face (-11.95)
	_shift(town, AABB(Vector3(-11.5, 1.6, -8.95), Vector3(9.5, 2.1, .3)), back)
	_shift(town, AABB(Vector3(2.2, 1.6, -8.95), Vector3(9.0, 2.1, .3)), back)
	var gone: Array = []
	for node in inner.get_children():
		if node is Label3D or not node is Node3D:
			continue
		var at: Vector3 = node.position
		var corridor: bool = String(node.name).begins_with("Corridor lockers") or (absf(at.z - CORRIDOR_Z) < .15 and absf(at.x) > 2.1)
		if corridor or absf(at.x - HALL.x) < .2 or absf(at.x - HALL.y) < .2:
			gone.append(String(node.name))
			node.free()
	# The old doorways' trims were merged into the building's meshes.
	var cut := 0
	for x in [HALL.x, HALL.y]:
		cut += _cut_merged(town, AABB(Vector3(x - .15, .02, -12.05), Vector3(.3, 4.46, 8.6)))
	for x in [HALL.x, HALL.y]:
		_solid(game, inner, "Hall wall", Vector3(x, MAIN_H * .5, (-3.3 + 5.55) * .5), Vector3(PART_T, MAIN_H, 5.55 + 3.3), C_PLASTER)
		_solid(game, inner, "Hall beam", Vector3(x, (DOOR_H + MAIN_H) * .5, (-12.07 - 3.3) * .5), Vector3(PART_T, MAIN_H - DOOR_H, 12.07 - 3.3), C_PLASTER)
		_lining(game, inner, false, x, Vector2(-12.0, -3.3), PART_T + .06)
	print("open_front: freed %d %s; %d merged trims cut" % [gone.size(), gone, cut])

## Ceilings, roofs and wall tops of the front block and both wings LIFT higher: walls through the
## cut height stretch, what lies wholly above moves up, and small pieces across it (signs and
## lettering on the facade) stay. The canteen, courtyard and front lot keep their heights.
func taller_ceilings(town: Node3D, _game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var skip := [school.get_node(CAMPUS + "/Courtyard"), school.get_node(CAMPUS + "/Front lot")]
	var tally := {}
	for path in ["Buildings/School", "RelocatedSites/School", "Map facades/SCHOOL"]:
		for child in town.get_node(path).get_children():
			_raise(school, child, skip, tally)
	print("taller_ceilings: ", tally)

## The sports hall: the court, the pool (4 m west) and the library's new place under one HALL_H
## roof behind the canteen, with windowed outer walls and filled gaps above the lower roofs
## round it. The way in is the corner doors beside the canteen.
func sports_hall(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var campus: Node3D = school.get_node(CAMPUS)
	_shift_pool(town, [AABB(Vector3(-8.0, -.05, 43.0), Vector3(29.4, 4.05, 14.7)), AABB(Vector3(22.5, -.05, 44.9), Vector3(1.0, 3.05, .8))], Transform3D(Basis(), POOL_MOVE))
	var hall := Node3D.new()
	hall.name = "Sports hall"
	campus.add_child(hall)
	var h := HALL_H
	for r in [[-27.5, -14.5, 28.125, 30.0], [-27.5, -11.875, 30.0, 39.9], [-27.5, 15.38, 39.9, 43.12], [-27.5, 27.5, 43.12, 59.6], [12.0, 15.38, 30.0, 39.9]]:
		_block(game, hall, "Hall floor", true, Vector2(r[0], r[1]), Vector2(-.17, .03), Vector2(r[2], r[3]), C_FLOOR)
	_wall(game, hall, "Hall outer wall", false, -27.5, 28.125, 59.475, h, [], true)
	_wall(game, hall, "Hall outer wall", true, 59.6, -27.625, 27.625, h, [], true)
	_wall(game, hall, "Hall outer wall", false, 27.5, 43.12, 59.475, h, [], true)
	var plaster: Material = game.material_for(C_PLASTER)
	var grey: Material = game.material_for(C_WALL)
	for mesh in hall.find_children("*", "MeshInstance3D", true, false):
		if mesh.material_override == grey:
			mesh.material_override = plaster
	_block(game, hall, "Hall brick base", false, Vector2(-27.685, -27.625), Vector2(0, 1.0), Vector2(28.0, 59.725), C_BRICK)
	_block(game, hall, "Hall brick base", false, Vector2(-27.685, 27.685), Vector2(0, 1.0), Vector2(59.725, 59.785), C_BRICK)
	_block(game, hall, "Hall brick base", false, Vector2(27.625, 27.685), Vector2(0, 1.0), Vector2(43.0, 59.725), C_BRICK)
	# Above the lower roofs round the hall: the wing's rear wall, the corner, the canteen, the
	# library.
	for r in [[-27.625, -14.375, 6.1, 27.875, 28.125], [-14.625, -14.375, 3.64, 28.125, 30.0], [-14.625, -11.75, 3.64, 29.875, 30.125],
			[-12.0, -11.75, 3.6, 30.0, 39.9], [-11.875, 15.38, 3.6, 39.775, 40.025], [15.375, 15.625, 5.8, 39.9, 43.12], [15.38, 27.625, 5.8, 42.875, 43.125]]:
		_block(game, hall, "Hall upper wall", true, Vector2(r[0], r[1]), Vector2(r[2], h), Vector2(r[3], r[4]), C_PLASTER)
	# The passage between the canteen and the library, from the east corner door to the hall.
	_block(game, hall, "Passage wall", true, Vector2(14.375, 15.38), Vector2(0, 3.64), Vector2(29.875, 30.125), C_PLASTER)
	_block(game, hall, "Passage roof", true, Vector2(12.3, 15.38), Vector2(3.6, 3.84), Vector2(30.0, 39.9), C_ROOF)
	_block(game, hall, "Passage ceiling", false, Vector2(12.0, 15.38), Vector2(3.5, 3.56), Vector2(30.13, 39.775), C_TRIM)
	for r in [[-27.75, 27.75, 43.1, 59.85], [-11.75, 15.62, 39.75, 43.1], [-27.75, -14.5, 27.9, 43.1], [-14.5, -11.75, 29.9, 43.1]]:
		_block(game, hall, "Hall roof", true, Vector2(r[0], r[1]), Vector2(h, h + .24), Vector2(r[2], r[3]), C_ROOF)
	for r in [[-27.375, -14.625, 28.125, 43.36], [-14.625, -11.975, 30.1, 43.36], [-11.975, 15.38, 40.025, 43.36], [-27.375, 27.375, 43.36, 59.475]]:
		_block(game, hall, "Hall ceiling", false, Vector2(r[0], r[1]), Vector2(h - .06, h), Vector2(r[2], r[3]), C_TRIM)
	print("sports_hall: %d pieces" % hall.get_child_count())

## The library's site and facade move into the sports hall, whole; its old front walk and mat and
## its far stand-in (the school's covers it now) go.
func library_move(town: Node3D, _game) -> void:
	for path in ["RelocatedSites/Library", "Map facades/LIBRARY"]:
		var node: Node3D = town.get_node(path)
		var at := town.global_transform.affine_inverse() * node.global_transform
		at.origin += LIBRARY_MOVE
		node.global_transform = town.global_transform * at
	var site: Node3D = town.get_node("RelocatedSites/Library")
	var gone: Array = []
	for title in ["Far stand-in", "Library entrance mat", "Library path"]:
		var node := site.get_node_or_null(title)
		assert(node != null, "library_move: no %s" % title)
		gone.append(title)
		node.free()
	print("library_move: library at %s; freed %s" % [town.to_local(site.global_position), gone])

# ------------------------------------------------------------ ground up (15 Dec 2026)
## The school is rebuilt on one floor plan instead of the old building with wings, a hall and the
## library stuck to it (user, 15 Dec 2026). The parts go back to their state before the
## one-building steps (git: the school before "one_building_rooms", the library unit before it
## joined the school); the old walls, roofs, wings' shells, canteen shell and the library's whole
## outside go, and what was inside them moves into the rooms of the new plan:
##   front block (6.1 high)  computers | general classroom | hall | science room | music
##   corridor z 5.68..9.0     across the building
##   behind it               art (west), courtyard (open, middle), library / nurse / restrooms (east)
##   canteen                  z 32..43.95, between the courtyard and the pool hall
##   halls (8.6 high)        sports hall (west, the court), pool hall (north)
const ModularTown := preload("res://scripts/world/modular_town.gd")
const GU_SCHOOL := "adda298a:BonAdventure/scenes/town/school.scn"
const GU_LIBRARY := "26361a99:BonAdventure/scenes/town/library.scn"
const GU_LIBRARY_AT := Vector3(46.535, 0, 204.8)
const GU_H := 6.1
const GU_HALL_H := 8.6
const GU_X := 27.5
const GU_FRONT := -12.08
const GU_NORTH := 60.3
const GU_HALL := 1.9
const GU_LIBRARY_GONE := ["Library left wall", "Library right wall", "Library back wall", "Library front pier",
	"Library window", "Library front pier2", "Library window2", "Library lintel", "Library entrance mat",
	"Library door frame left", "Library door frame right", "Library door header", "Library roof", "Library fascia",
	"Library sign panel", "LIBRARY sign lettering", "Library path", "Library facade pilaster",
	"Library facade capital", "Library facade pilaster2", "Library facade capital2", "Library cornice",
	"Pitched roof left", "Pitched roof right", "Roof ridge", "Library entrance canopy", "Library canopy brace",
	"Library canopy brace2", "Library book-shaped inset", "Library book-shaped inset2", "Color band2", "Awning top2",
	"Library new storefront panel", "Library new storefront panel2", "Window pane3", "Window pane4",
	"Window mullion3", "Window mullion4", "Window sill4", "Window sill5", "Entrance pot3", "Entrance pot4",
	"LandscapeTree7", "Trimmed hedge3", "Trimmed hedge4", "Far stand-in"]
const GU_FACADE_KEEP := ["Brick entrance pier", "Canopy post", "@Node3D@26237", "@Node3D@26239",
	"School entrance canopy", "Canopy light soffit", "School sign frame", "School sign face", "Facade lettering",
	"Book icon page", "@Node3D@26247", "Book icon spine", "Wall lamp bracket", "Wall lamp hood", "Wall lamp glass",
	"@Node3D@26290", "@Node3D@26292", "@Node3D@26294", "Flower box", "@Node3D@26295", "School clock",
	"@Node3D@26335", "Clock hour hand", "Clock minute hand", "School planting", "School entrance paving",
	"Entry-area window glass"]

func ground_up(town: Node3D, game) -> void:
	var school_src := _git_scene(GU_SCHOOL)
	var library_src := _git_scene(GU_LIBRARY)
	school_src.get_node("RelocatedSites__School/SchoolBus").free()
	for pair in [["Buildings/School", "Buildings__School"], ["RelocatedSites/School", "RelocatedSites__School"],
			["Map facades/SCHOOL", "Map facades__SCHOOL"]]:
		_merge_part(town, school_src, school_src.get_node(pair[1]), town.get_node(pair[0]))
	_merge_part(town, library_src, library_src.get_node("RelocatedSites__Library"), town.get_node("RelocatedSites/Library"))
	ModularTown.restore_node_refs(town, school_src.get_meta("node_refs", []), true)
	ModularTown.restore_node_refs(town, library_src.get_meta("node_refs", []), true)
	school_src.free()
	library_src.free()
	var school: Node3D = town.get_node("Buildings/School")
	_find_sign_template(school)
	_gu_library(town, school)
	_gu_strip(town, school)
	_gu_fit(town, game, school)
	var plan := Node3D.new()
	plan.name = "Floor plan"
	school.add_child(plan)
	plan.owner = town
	_gu_shell(game, plan)
	_gu_rooms(game, plan)
	var plaster: Material = game.material_for(C_PLASTER)
	var grey: Material = game.material_for(C_WALL)
	for mesh in plan.find_children("*", "MeshInstance3D", true, false):
		if mesh.material_override == grey:
			mesh.material_override = plaster
	_gu_signs(school, plan)
	_gu_lights(town, school, plan)
	print("ground_up: %d lighter round pieces" % _lighter(town, ["Buildings/School", "Map facades/SCHOOL", "RelocatedSites/School", "RelocatedSites/Library"]))
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 6)
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "school")
	print("ground_up: floor plan %d pieces" % plan.get_child_count())

## A scene from git (`commit:path`), loaded fresh (never from the resource cache).
func _git_scene(spec: String) -> Node:
	var repo := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
	var file := "user://ground_up_%s.scn" % spec.get_slice(":", 0)
	var out: Array = []
	var code := OS.execute("sh", ["-c", "git -C '%s' show '%s' > '%s'" % [repo, spec, ProjectSettings.globalize_path(file)]], out, true)
	assert(code == 0, "ground_up: git show %s failed: %s" % [spec, out])
	var packed := ResourceLoader.load(file, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	assert(packed != null, "ground_up: cannot load %s" % spec)
	return packed.instantiate()

## Whether a node (or one below it) runs a script or is a scene instance: such town nodes stay and
## take the source's transform, so what holds them (doors, NPCs, games) keeps working.
func _live(node: Node) -> bool:
	if node.get_script() != null or node.scene_file_path != "":
		return true
	return node.get_children().any(func(child: Node) -> bool: return _live(child))

## The town part `dst` takes the source part's children: plain nodes are replaced, live ones keep
## their town node with the source's transform; town nodes the source lacks go.
func _merge_part(town: Node3D, src_root: Node, src: Node, dst: Node) -> void:
	var names := {}
	for child in src.get_children():
		names[child.name] = true
		var old := dst.get_node_or_null(NodePath(String(child.name)))
		if old != null and (_live(child) or _live(old)):
			if child is Node3D:
				old.transform = child.transform
				old.visible = child.visible
			for meta in child.get_meta_list():
				if String(meta).ends_with("__ref") or String(meta).ends_with("__refs"):
					old.set_meta(meta, child.get_meta(meta))
			# Script properties that point at nodes (a swing's seat) follow the source's pieces.
			var links := {}
			if old.get_script() != null:
				for property in child.get_property_list():
					if property.type == TYPE_OBJECT and property.usage & PROPERTY_USAGE_STORAGE:
						var target = child.get(property.name)
						if target is Node and child.is_ancestor_of(target):
							links[property.name] = child.get_path_to(target)
			if old.scene_file_path == "" and child.scene_file_path == "":
				_merge_part(town, src_root, child, old)
			for property in links:
				old.set(property, old.get_node_or_null(links[property]))
			continue
		if old != null:
			old.free()
		src.remove_child(child)
		dst.add_child(child)
		_own(child, src_root, town)
	for child in dst.get_children():
		if not names.has(child.name) and child.owner == town:
			child.free()

func _own(node: Node, from: Node, town: Node) -> void:
	if node.owner == from:
		node.owner = town
	for child in node.get_children():
		_own(child, from, town)

func _gu_free(parent: Node, titles: Array) -> int:
	var freed := 0
	for title in titles:
		var node := parent.get_node_or_null(NodePath(String(title)))
		if node != null:
			node.free()
			freed += 1
	return freed

## Frees every child of `parent` whose name is not in `keep`.
func _gu_keep(parent: Node, keep: Array) -> void:
	for child in parent.get_children():
		if not String(child.name) in keep:
			child.free()

## Moves a node by `by` (a school-local transform).
func _move_by(school: Node3D, node: Node3D, by: Transform3D) -> void:
	node.global_transform = school.global_transform * by * school.global_transform.affine_inverse() * node.global_transform

## A turn by `angle` about `from` that ends at `to` (school-local).
func _turn(angle: float, from: Vector3, to: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, angle), to) * Transform3D(Basis(), -from)

## The library's site moves into the east room; its outside goes.
func _gu_library(town: Node3D, school: Node3D) -> void:
	var library: Node3D = town.get_node("RelocatedSites/Library")
	library.global_transform = town.global_transform * Transform3D(Basis(), GU_LIBRARY_AT)
	var floor_at := _local_to(school, library.get_node("Library oak floor")).origin
	assert(floor_at.distance_to(Vector3(21.535, .02, 16.6)) < .01, "ground_up: library floor at %s" % floor_at)
	var freed := _gu_free(library, GU_LIBRARY_GONE)
	for child in library.get_children():
		if String(child.name).begins_with("Awning stripe") or String(child.name).begins_with("Entrance foliage"):
			child.free()
			freed += 1
	for child in town.get_node("Map facades/LIBRARY").get_children():
		child.free()
	print("ground_up: library outside, %d pieces freed" % freed)

## The old shell, wings' walls and canteen shell go; the facade keeps its front.
func _gu_strip(town: Node3D, school: Node3D) -> void:
	_gu_free(school.get_node("ApprovedShell"), ["Side wall", "@Node3D@2750", "@Node3D@2754", "@Node3D@2758",
		"@Node3D@2762", "@Node3D@2766", "Rear wall", "Front wall", "@Node3D@2776", "Entrance header", "Center dividing wall"])
	for child in school.get_node("MainRoof").get_children():
		child.free()
	var campus := school.get_node(CAMPUS)
	_gu_keep(campus.get_node("Wing A"), ["Room 3", "Room 4", "Lockers", "Water fountain"])
	_gu_keep(campus.get_node("Wing B"), ["Room 1", "Room 2", "Room 3", "Lockers"])
	_gu_free(campus.get_node("Courtyard"), ["Courtyard paving", "Passage paving", "@Node3D@3190"])
	_gu_free(campus.get_node("Canteen"), ["Canteen floor", "Canteen rear wall", "Canteen side wall", "@Node3D@3334",
		"Canteen post", "@Node3D@3341", "@Node3D@3345", "@Node3D@3349", "Canteen ceiling", "Canteen roof", "Canteen fascia"])
	var facade: Node3D = town.get_node("Map facades/SCHOOL")
	var kept := 0
	for child in facade.get_children():
		if String(child.name) in GU_FACADE_KEEP:
			kept += 1
			continue
		var box := _visual_box(school, child) if child is Node3D else AABB()
		var centre := box.get_center()
		if box.size != Vector3.ZERO and centre.z > -12.6 and centre.z < -12.2 and absf(centre.x) < 12.2 and centre.y < 4.0:
			kept += 1
			continue
		child.free()
	print("ground_up: facade keeps %d front pieces" % kept)

## Rooms' contents into the new plan.
func _gu_fit(town: Node3D, game, school: Node3D) -> void:
	# The posters on the old divider (x 0) hang on the hall's west wall.
	for title in ["Classroom poster el", "Classroom poster las", "Classroom poster family"]:
		_move_by(school, school.get_node(title), Transform3D(Basis(), Vector3(-GU_HALL, 0, 0)))
	# The classroom's plaque and upgrade sign go over its door from the hall.
	var quarter := Basis(Vector3.UP, PI / 2)
	var plaque := Vector3(-6.4, 4.0, -11.91)
	var over_door := Transform3D(quarter, Vector3(-GU_HALL + .14, 3.35, -6.2) - quarter * plaque)
	var site: Node3D = town.get_node("RelocatedSites/School")
	for title in ["Classroom plaque", "CLASSROOM upgrade sign"]:
		_move_by(school, site.get_node(title), over_door)
	# The two old door signs at the back of the classrooms (the new signs replace them).
	for label in school.get_node("ApprovedShell").find_children("*", "Label3D", false, false):
		if label != _sign_template:
			label.free()
	_sign_template.visible = false
	for light in school.get_node("ApprovedShell").find_children("*", "OmniLight3D", false, false):
		light.position.y = 5.1
	var campus := school.get_node(CAMPUS)
	var wing_a := campus.get_node("Wing A")
	var wing_b := campus.get_node("Wing B")
	_move_by(school, wing_b.get_node("Room 2"), _turn(PI, Vector3(-22.41, 0, 10.08), Vector3(21.0, 0, -3.3)))
	_move_by(school, wing_b.get_node("Room 3"), Transform3D(Basis(), Vector3(0, 0, -5.72)))
	_move_by(school, wing_b.get_node("Lockers"), _turn(PI / 2, Vector3(-14.375, 0, 9.0), Vector3(-7.0, 0, 8.875)))
	_move_by(school, wing_a.get_node("Lockers"), _turn(-PI / 2, Vector3(14.375, 0, 13.8), Vector3(9.0, 0, 8.875)))
	_move_by(school, wing_a.get_node("Water fountain"), _turn(-PI / 2, Vector3(14.375, 0, 17.2), Vector3(12.5, 0, 8.875)))
	_move_by(school, wing_a.get_node("Room 3"), Transform3D(Basis(), Vector3(0, 0, 15.12)))
	_move_by(school, wing_a.get_node("Room 4"), Transform3D(Basis(), Vector3(0, 0, 15.725)))
	for child in campus.get_node("Courtyard").get_children():
		_move_by(school, child, Transform3D(Basis(), Vector3(0, 0, 2.5)))
	var canteen := campus.get_node("Canteen")
	for child in canteen.get_children():
		if child.name != &"Cafeteria sign":
			_move_by(school, child, Transform3D(Basis(), Vector3(0, 0, 4.05)))
	var cafeteria: Node3D = canteen.get_node("Cafeteria sign")
	cafeteria.global_transform = school.global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(6.0, 3.3, 31.87))
	for child in campus.get_node("Pool").get_children():
		_move_by(school, child, Transform3D(Basis(), Vector3(-1.5, 0, 1.0)))

## A wall of thickness `t` from a0 to a1 at `fixed`, height h, with openings [centre, width(, top)].
func _gu_wall(game, parent: Node3D, title: String, along_x: bool, fixed: float, a0: float, a1: float, h: float, gaps := [], t := PART_T) -> void:
	var start := a0
	for gap in gaps:
		var g0: float = gap[0] - gap[1] * .5
		var g1: float = gap[0] + gap[1] * .5
		var top: float = gap[2] if gap.size() > 2 else DOOR_H
		_gu_run(game, parent, title, along_x, fixed, start, g0, 0, h, t)
		_gu_run(game, parent, title + " header", along_x, fixed, g0, g1, top, h, t)
		for side in [g0, g1]:
			_part(game, parent, "Doorway trim", _at(along_x, side, top * .5, fixed), _span(along_x, .12, top, t + .06), C_TRIM)
		_part(game, parent, "Doorway trim", _at(along_x, (g0 + g1) * .5, top - .04, fixed), _span(along_x, g1 - g0 + .12, .08, t + .06), C_TRIM)
		start = g1
	_gu_run(game, parent, title, along_x, fixed, start, a1, 0, h, t)

func _gu_run(game, parent: Node3D, title: String, along_x: bool, fixed: float, a0: float, a1: float, y0: float, y1: float, t: float) -> void:
	if a1 - a0 < .02 or y1 - y0 < .02:
		return
	_solid(game, parent, title, _at(along_x, (a0 + a1) * .5, (y0 + y1) * .5, fixed), _span(along_x, a1 - a0, y1 - y0, t), C_PLASTER)

## Floor, outer walls (windows, a brick base outside), roofs and ceilings.
func _gu_shell(game, plan: Node3D) -> void:
	var x := GU_X
	var out := x + WALL_T * .5
	_block(game, plan, "School floor", true, Vector2(-x, x), Vector2(-.25, -.005), Vector2(-12.2, GU_NORTH), C_FLOOR)
	_block(game, plan, "Courtyard paving", false, Vector2(-13.4, 15.47), Vector2(-.005, .02), Vector2(9.1, 31.9), C_STONE)
	# Front: windowed wings, the classrooms' plain walls (the facade hangs on them), the entrance.
	_wall(game, plan, "Front wall", true, GU_FRONT, -out, -11.88, GU_H, [], true)
	_wall(game, plan, "Front wall", true, GU_FRONT, 11.88, out, GU_H, [], true)
	for side in [-1.0, 1.0]:
		_solid(game, plan, "Front wall", Vector3(side * 6.84, GU_H * .5, GU_FRONT), Vector3(10.08, GU_H, WALL_T), C_PLASTER)
	_solid(game, plan, "Entrance header", Vector3(0, (3.5 + GU_H) * .5, GU_FRONT), Vector3(3.6, GU_H - 3.5, WALL_T), C_PLASTER)
	_wall(game, plan, "West wall", false, -x, GU_FRONT, 22.5, GU_H, [], true)
	_wall(game, plan, "West wall", false, -x, 22.5, GU_NORTH + WALL_T * .5, GU_HALL_H, [], true)
	_wall(game, plan, "East wall", false, x, GU_FRONT, 43.95, GU_H, [], true)
	_wall(game, plan, "East wall", false, x, 43.95, GU_NORTH + WALL_T * .5, GU_HALL_H, [], true)
	_wall(game, plan, "North wall", true, GU_NORTH, -out, out, GU_HALL_H, [], true)
	var brick := out + .03
	for side in [-1.0, 1.0]:
		_block(game, plan, "Brick base", false, Vector2(side * brick - .03, side * brick + .03), Vector2(0, 1.1), Vector2(-12.2, GU_NORTH + .16), C_BRICK)
		var wing: Vector2 = Vector2(11.88, brick + .03) * side
		_block(game, plan, "Brick base", false, Vector2(minf(wing.x, wing.y), maxf(wing.x, wing.y)), Vector2(0, 1.1), Vector2(GU_FRONT - .185, GU_FRONT - .125), C_BRICK)
	_block(game, plan, "Brick base", false, Vector2(-brick - .03, brick + .03), Vector2(0, 1.1), Vector2(GU_NORTH + .125, GU_NORTH + .185), C_BRICK)
	# Roofs (over the walls' outer faces) and ceilings (between their inner faces).
	var inner := x - WALL_T * .5
	for r in [[-27.75, 27.75, -12.45, 9.1, GU_H], [-27.75, -13.4, 9.1, 22.5, GU_H], [-27.75, -13.4, 22.5, 60.55, GU_HALL_H],
			[15.47, 27.75, 9.1, 43.85, GU_H], [-13.4, 15.47, 31.9, 43.85, GU_H], [-13.4, 27.75, 43.85, 60.55, GU_HALL_H]]:
		var h: float = r[4]
		_block(game, plan, "Roof", true, Vector2(r[0], r[1]), Vector2(h, h + .24), Vector2(r[2], r[3]), C_ROOF)
		var xs := Vector2(maxf(r[0], -inner), minf(r[1], inner))
		var zs := Vector2(maxf(r[2], GU_FRONT + WALL_T * .5), minf(r[3], GU_NORTH - WALL_T * .5))
		_block(game, plan, "Ceiling", false, xs, Vector2(h - .06, h), zs, C_TRIM)

## The walls between the rooms (docs/guides/TOWN_DESIGN_BRIEF.md, "School" floor plan).
func _gu_rooms(game, plan: Node3D) -> void:
	var inner := GU_X - WALL_T * .5
	var front := GU_FRONT + WALL_T * .5
	var corridor := 5.68
	var back := corridor - WALL_T * .5
	# Front block: computers | classroom | hall | science room | music.
	for side in [-11.88, 11.88]:
		_gu_wall(game, plan, "Room wall", false, side, front, back, GU_H, [], WALL_T)
	for side in [-GU_HALL, GU_HALL]:
		_gu_wall(game, plan, "Hall wall", false, side, front, back, GU_H, [[-6.2, 2.0]])
	_gu_wall(game, plan, "Corridor wall", true, corridor, -inner, inner, GU_H, [[-20.0, DOOR_W], [0.0, 3.6, 3.5], [20.0, DOOR_W]], WALL_T)
	_gu_wall(game, plan, "Corridor wall", true, 9.0, -inner, inner, GU_H, [[-20.0, DOOR_W], [1.0, 3.0], [21.535, 3.5]])
	# West: art, then the sports hall.
	_gu_wall(game, plan, "Art wall", false, -13.5, 9.1, 22.5, GU_H)
	_gu_wall(game, plan, "Art wall", true, 22.5, -inner, -13.6, GU_HALL_H)
	_gu_wall(game, plan, "Sports hall wall", false, -13.5, 22.5, 43.95, GU_HALL_H, [[27.0, 3.0]])
	_gu_wall(game, plan, "Sports hall wall", false, -13.5, 43.95, GU_NORTH - WALL_T * .5, GU_HALL_H, [[52.0, 3.0]])
	# East: library, nurse, restrooms.
	_gu_wall(game, plan, "East room wall", false, 15.57, 9.1, 24.3, GU_H)
	_gu_wall(game, plan, "East room wall", false, 15.57, 24.3, 32.5, GU_H, [[26.0, DOOR_W]])
	_gu_wall(game, plan, "East room wall", false, 15.57, 32.5, 43.85, GU_H, [[36.0, DOOR_W]])
	for z in [24.3, 32.5]:
		_gu_wall(game, plan, "East room wall", true, z, 15.67, inner, GU_H)
	# Canteen and pool hall.
	_gu_wall(game, plan, "Canteen wall", true, 32.0, -13.4, 15.47, GU_H, [[6.0, 3.0]])
	_gu_wall(game, plan, "Pool hall wall", true, 43.95, -13.4, inner, GU_HALL_H, [[-11.5, DOOR_W]])

func _gu_signs(school: Node3D, plan: Node3D) -> void:
	for s in [["COMPUTERS", Vector3(-20, 3.35, 5.84), Vector2(0, 1)], ["MUSIC", Vector3(20, 3.35, 5.84), Vector2(0, 1)],
			["ART", Vector3(-20, 3.35, 8.87), Vector2(0, -1)], ["LIBRARY", Vector3(21.535, 3.35, 8.87), Vector2(0, -1)],
			["NURSE", Vector3(15.44, 3.35, 26.0), Vector2(-1, 0)], ["RESTROOMS", Vector3(15.44, 3.35, 36.0), Vector2(-1, 0)],
			["SCIENCE CLASSROOM", Vector3(GU_HALL - .13, 3.35, -6.2), Vector2(-1, 0)]]:
		var label := _sign(plan, s[0], s[1], s[2])
		label.visible = true
	_sign_template.free()

func _gu_lights(town: Node3D, school: Node3D, plan: Node3D) -> void:
	var template: OmniLight3D = school.get_node("ApprovedShell").find_children("*", "OmniLight3D", false, false)[0]
	var count := 0
	for spot in [Vector3(-18, 5.1, 7.4), Vector3(0, 5.1, 7.4), Vector3(18, 5.1, 7.4), Vector3(-20, 5.1, -3),
			Vector3(20, 5.1, -3), Vector3(-20.5, 5.1, 15.8), Vector3(-6, 5.1, 38), Vector3(8, 5.1, 38),
			Vector3(21.5, 5.1, 28.4), Vector3(21.5, 5.1, 38.2), Vector3(-20.5, 7.6, 32), Vector3(-20.5, 7.6, 50),
			Vector3(0, 7.6, 52), Vector3(16, 7.6, 52)]:
		var light: OmniLight3D = template.duplicate()
		light.name = "Room light"
		plan.add_child(light, true)
		light.owner = town
		light.position = spot
		if spot.y > 7.0:
			light.omni_range *= 1.4
		count += 1
	print("ground_up: %d room lights" % count)

## Lighter round meshes (as lighter_rounds) under `paths`.
func _lighter(town: Node3D, paths: Array) -> int:
	var made := {}
	var count := 0
	for path in paths:
		for node: MeshInstance3D in town.get_node(path).find_children("*", "MeshInstance3D", true, false):
			var ball := node.mesh as SphereMesh
			var post := node.mesh as CylinderMesh
			if ball == null and post == null:
				continue
			var size: Vector3 = node.mesh.get_aabb().size * node.global_basis.get_scale().abs()
			var round_size := maxf(size.x, maxf(size.y, size.z) if ball != null else size.z)
			var sides := 14 if round_size < .7 else 20 if round_size < 2.0 else 28
			if node.mesh.radial_segments <= sides:
				continue
			var key := [node.mesh, sides]
			if not made.has(key):
				var light := node.mesh.duplicate() as PrimitiveMesh
				light.radial_segments = sides
				light.rings = sides / 2 if ball != null else 1
				made[key] = light
			node.mesh = made[key]
			count += 1
	return count

# -------------------------------------------------------- bigger-school helpers

## A box from x/y/z ranges (school-local), solid or not.
func _block(game, parent: Node3D, title: String, solid: bool, xs: Vector2, ys: Vector2, zs: Vector2, color: Color) -> Node3D:
	var pos := Vector3((xs.x + xs.y) * .5, (ys.x + ys.y) * .5, (zs.x + zs.y) * .5)
	var size := Vector3(xs.y - xs.x, ys.y - ys.x, zs.y - zs.x)
	return _solid(game, parent, title, pos, size, color) if solid else _part(game, parent, title, pos, size, color)

## Cuts `box` (school-local) out of the school's merged meshes; returns how many were cut.
func _cut_merged(town: Node3D, box: AABB) -> int:
	var school: Node3D = town.get_node("Buildings/School")
	var cut := 0
	for path in ["Buildings/School", "RelocatedSites/School", "Map facades/SCHOOL"]:
		for node in town.get_node(path).get_children():
			if not node is MeshInstance3D or not node.has_meta("baked_merge") or String(node.get_meta("baked_merge")) == "far":
				continue
			var at := _local_to(school, node)
			if node.mesh != null and node.mesh.get_surface_count() > 0 and _overlaps(at * node.mesh.get_aabb(), box):
				cut += int(_cut_mesh(node, at, box))
	return cut

## The pool's pieces whose origin lies in one of `boxes` (school-local) move by `by`, with their
## merged triangles (the deck stays).
func _shift_pool(town: Node3D, boxes: Array, by: Transform3D) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var moved: Array = []
	for node in school.get_node(CAMPUS + "/Pool").get_children():
		if not node is Node3D or node.name == &"Pool deck":
			continue
		var at := _local_to(school, node)
		if boxes.any(func(box: AABB) -> bool: return box.has_point(at.origin)):
			node.global_transform = school.global_transform * by * at
			moved.append(String(node.name))
	var triangles := 0
	for parent in [school, town.get_node("RelocatedSites/School")]:
		for node in parent.get_children():
			if node is MeshInstance3D and node.has_meta("baked_merge") and String(node.get_meta("baked_merge")) != "far":
				for box in boxes:
					triangles += _shift_triangles(node, _local_to(school, node), box, by)
	print("  pool: moved %d %s and %d merged triangles" % [moved.size(), moved, triangles])

## The cut height at a piece's centre (school-local): the front block's labels and lights up to
## 4.45 stay; the wings' ceilings start at 4.14.
func _raise_cut(centre: Vector3) -> float:
	return 4.45 if absf(centre.x) < 12.1 else 4.12

## Whether a piece (its centre, school-local) belongs to the front block or a wing.
func _raised(centre: Vector3) -> bool:
	if centre.z < -13.0 or absf(centre.x) > 28.3:
		return false
	return centre.z <= 6.45 or (absf(centre.x) >= 11.9 and centre.z <= 28.7)

func _raise(school: Node3D, node: Node, skip: Array, tally: Dictionary) -> void:
	if node in skip or String(node.get_meta("baked_merge", "")) == "far":
		return
	var up: Vector3 = school.global_basis * Vector3(0, LIFT, 0)
	if node is Node3D and node.has_meta("word_key"):
		# A word object moves whole or not at all.
		var box := _visual_box(school, node)
		if box.size != Vector3.ZERO and _raised(box.get_center()) and box.position.y >= _raise_cut(box.get_center()) - .02:
			node.global_position += up
			_count(tally, "word objects moved")
		return
	if node is MeshInstance3D and node.mesh != null and node.mesh.get_surface_count() > 0:
		var at := _local_to(school, node)
		if node.has_meta("baked_merge"):
			_raise_merged(node, at, tally)
		else:
			var box: AABB = at * node.mesh.get_aabb()
			var centre: Vector3 = box.get_center()
			if _raised(centre):
				var cut := _raise_cut(centre)
				if box.position.y >= cut - .02:
					node.global_position += up
					_count(tally, "meshes moved")
					return
				if box.end.y > cut and box.size.y >= .85:
					node.mesh = _stretched(node.mesh, at, cut)
					_count(tally, "meshes stretched")
	elif node is CollisionShape3D and node.shape != null:
		if _raise_shape(school, node, up):
			_count(tally, "shapes raised")
			return
	elif node is Label3D or node is Light3D:
		var origin := _local_to(school, node).origin
		if _raised(origin) and origin.y > _raise_cut(origin):
			node.global_position += up
			_count(tally, "labels and lights moved")
		return
	elif node is GeometryInstance3D:
		var box: AABB = _local_to(school, node) * node.get_aabb()
		if box.size != Vector3.ZERO and _raised(box.get_center()) and box.position.y >= _raise_cut(box.get_center()) - .02:
			node.global_position += up
			_count(tally, "other pieces moved")
			return
	for child in node.get_children():
		_raise(school, child, skip, tally)

func _count(tally: Dictionary, key: String) -> void:
	tally[key] = tally.get(key, 0) + 1

func _visual_box(school: Node3D, node: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for piece in [node] + node.find_children("*", "VisualInstance3D", true, false):
		if piece is VisualInstance3D and piece.get_aabb().size != Vector3.ZERO:
			var b: AABB = _local_to(school, piece) * piece.get_aabb()
			box = b if first else box.merge(b)
			first = false
	return box

## A copy of `mesh` with its vertices above `cut` (school-local y, through `at`) LIFT higher.
## Never changes the mesh itself: boxes of one size share theirs.
func _stretched(mesh: Mesh, at: Transform3D, cut: float) -> ArrayMesh:
	var lift := at.basis.inverse() * Vector3(0, LIFT, 0)
	var out := ArrayMesh.new()
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for v in vertices.size():
			if (at * vertices[v]).y > cut:
				vertices[v] += lift
		arrays[Mesh.ARRAY_VERTEX] = vertices
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.surface_set_material(s, mesh.surface_get_material(s))
	return out

## A merged mesh, piece by piece (vertices at one spot belong to one piece): each follows the
## rules of _raise.
func _raise_merged(node: MeshInstance3D, at: Transform3D, tally: Dictionary) -> void:
	var lift := at.basis.inverse() * Vector3(0, LIFT, 0)
	var mesh := ArrayMesh.new()
	var changed := 0
	for s in node.mesh.get_surface_count():
		var arrays := node.mesh.surface_get_arrays(s)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var count := vertices.size()
		var root := PackedInt32Array()
		root.resize(count)
		for v in count:
			root[v] = v
		var spots := {}
		for v in count:
			var key := Vector3i((vertices[v] * 500.0).round())
			if spots.has(key):
				_join(root, v, spots[key])
			else:
				spots[key] = v
		for i in range(0, indices.size() - 2, 3):
			_join(root, indices[i], indices[i + 1])
			_join(root, indices[i], indices[i + 2])
		var boxes := {}
		var local := PackedVector3Array()
		local.resize(count)
		for v in count:
			local[v] = at * vertices[v]
			var r := _find(root, v)
			boxes[r] = AABB(local[v], Vector3.ZERO) if not boxes.has(r) else (boxes[r] as AABB).expand(local[v])
		var stretched := {}
		var moved := {}
		for v in count:
			var r := _find(root, v)
			var box: AABB = boxes[r]
			var centre := box.get_center()
			if not _raised(centre):
				continue
			var cut := _raise_cut(centre)
			if box.position.y >= cut - .02:
				vertices[v] += lift
				moved[r] = true
			elif box.end.y > cut and box.size.y >= .85 and local[v].y > cut:
				vertices[v] += lift
				stretched[r] = true
		changed += moved.size() + stretched.size()
		tally["merged pieces moved"] = tally.get("merged pieces moved", 0) + moved.size()
		tally["merged pieces stretched"] = tally.get("merged pieces stretched", 0) + stretched.size()
		arrays[Mesh.ARRAY_VERTEX] = vertices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(s, node.mesh.surface_get_material(s))
	if changed > 0:
		node.mesh = mesh

func _find(root: PackedInt32Array, v: int) -> int:
	while root[v] != v:
		root[v] = root[root[v]]
		v = root[v]
	return v

func _join(root: PackedInt32Array, a: int, b: int) -> void:
	var ra := _find(root, a)
	var rb := _find(root, b)
	if ra != rb:
		root[maxi(ra, rb)] = mini(ra, rb)

## A collision shape by the rules of _raise: moved when wholly above the cut, taller when it is a
## tall piece across it. True when it moved (nothing below it to look at).
func _raise_shape(school: Node3D, node: CollisionShape3D, up: Vector3) -> bool:
	var at := _local_to(school, node)
	var points := PackedVector3Array()
	if node.shape is BoxShape3D:
		var full := at * AABB(-node.shape.size * .5, node.shape.size)
		var centre := full.get_center()
		if not _raised(centre):
			return false
		var cut := _raise_cut(centre)
		if full.position.y >= cut - .02:
			node.global_position += up
			return true
		if full.end.y > cut and full.size.y >= .85:
			var scale_y: float = at.basis.get_scale().y
			assert(absf(at.basis.y.normalized().y) > .999, "taller_ceilings: a tilted box shape across the cut")
			var cube := node.shape.duplicate() as BoxShape3D
			cube.size.y += LIFT / scale_y
			node.shape = cube
			node.global_position += up * .5
		return false
	var faces := node.shape is ConcavePolygonShape3D
	if faces:
		points = node.shape.get_faces()
	elif node.shape is ConvexPolygonShape3D:
		points = node.shape.points
	if points.is_empty():
		return false
	var box := AABB(at * points[0], Vector3.ZERO)
	for p in points:
		box = box.expand(at * p)
	var centre := box.get_center()
	if not _raised(centre):
		return false
	var cut := _raise_cut(centre)
	if box.position.y >= cut - .02:
		node.global_position += up
		return true
	if box.end.y > cut and box.size.y >= .85:
		var lift := at.basis.inverse() * Vector3(0, LIFT, 0)
		for i in points.size():
			if (at * points[i]).y > cut:
				points[i] += lift
		var shape := node.shape.duplicate()
		if faces:
			shape.set_faces(points)
		else:
			shape.points = points
		node.shape = shape
	return false

# -------------------------------------------------------- one-building helpers

## A solid inner wall of the front block, PART_T thick and up to the roof, with door openings.
func _inner_wall(game, parent: Node3D, title: String, along_x: bool, fixed: float, a0: float, a1: float, gaps: Array) -> void:
	var start := a0
	for gap in gaps + [null]:
		var g0: float = a1 if gap == null else gap[0] - gap[1] * .5
		_solid(game, parent, title, _at(along_x, (start + g0) * .5, MAIN_H * .5, fixed), _span(along_x, g0 - start, MAIN_H, PART_T), C_PLASTER)
		if gap == null:
			return
		start = gap[0] + gap[1] * .5
		_solid(game, parent, title + " header", _at(along_x, gap[0], (DOOR_H + MAIN_H) * .5, fixed), _span(along_x, gap[1], MAIN_H - DOOR_H, PART_T), C_PLASTER)
		_lining(game, parent, along_x, fixed, Vector2(g0, start), PART_T + .06)

## Trim round a doorway: both sides and under the header.
func _lining(game, parent: Node3D, along_x: bool, fixed: float, opening: Vector2, depth: float) -> void:
	for side in [opening.x + .04, opening.y - .04]:
		_part(game, parent, "Doorway trim", _at(along_x, side, DOOR_H * .5, fixed), _span(along_x, .1, DOOR_H, depth), C_TRIM)
	_part(game, parent, "Doorway trim", _at(along_x, (opening.x + opening.y) * .5, DOOR_H - .04, fixed), _span(along_x, opening.y - opening.x - .12, .1, depth), C_TRIM)

func _local_to(school: Node3D, node: Node3D) -> Transform3D:
	return school.global_transform.affine_inverse() * node.global_transform

## Everything standing in `box` (school-local) moves by `by`: the objects and posters whose origin
## lies in it, and their pieces that earlier bakes merged into the building's shared meshes.
func _shift(town: Node3D, box: AABB, by: Transform3D) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var site: Node3D = town.get_node("RelocatedSites/School")
	var moved: Array = []
	for parent in [school, school.get_node("RetainedLearningObjects"), site]:
		for node in parent.get_children():
			if not node is Node3D or node.has_meta("baked_merge") or node.name in [&"RetainedLearningObjects", &"ApprovedShell", &"MainRoof", StringName(CAMPUS)]:
				continue
			var at := _local_to(school, node)
			if box.has_point(at.origin):
				node.global_transform = school.global_transform * by * at
				moved.append(node.name)
	var triangles := 0
	for parent in [school, site]:
		for node in parent.get_children():
			if node is MeshInstance3D and node.has_meta("baked_merge") and String(node.get_meta("baked_merge")) != "far":
				triangles += _shift_triangles(node, _local_to(school, node), box, by)
	print("  moved %s and %d merged triangles" % [moved, triangles])

## keep_floor: big flat triangles at floor height (y 0) stay, so a box down to the floor moves
## what stands on it (lamp feet) but not the floor itself (library_turn, 16 Dec 2026).
func _shift_triangles(node: MeshInstance3D, at: Transform3D, box: AABB, by: Transform3D, keep_floor := false) -> int:
	var own := at.affine_inverse() * by * at
	var moved := 0
	var mesh := ArrayMesh.new()
	for s in node.mesh.get_surface_count():
		var arrays := node.mesh.surface_get_arrays(s)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var inside := {}
		var kept := {}
		for i in range(0, indices.size() - 2, 3):
			var whole := _whole_in(at, vertices, indices, i, box, keep_floor)
			for k in 3:
				(inside if whole else kept)[indices[i + k]] = true
			moved += int(whole)
		# The bake welds equal corners, so a moved piece can share a corner with a kept one:
		# the moved triangles get their own copy of such a corner.
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var tangents = arrays[Mesh.ARRAY_TANGENT]
		var copies := {}
		for v in inside.keys():
			if kept.has(v):
				var count := vertices.size()
				copies[v] = count
				for kind in Mesh.ARRAY_MAX:
					var data = arrays[kind]
					if data == null or kind == Mesh.ARRAY_INDEX:
						continue
					var width: int = data.size() / count
					for k in width:
						data.append(data[v * width + k])
					arrays[kind] = data
				vertices = arrays[Mesh.ARRAY_VERTEX]
				normals = arrays[Mesh.ARRAY_NORMAL]
				tangents = arrays[Mesh.ARRAY_TANGENT]
				inside.erase(v)
				inside[copies[v]] = true
		if not copies.is_empty():
			for i in range(0, indices.size() - 2, 3):
				var whole := _whole_in(at, vertices, indices, i, box, keep_floor)
				if whole:
					for k in 3:
						if copies.has(indices[i + k]):
							indices[i + k] = copies[indices[i + k]]
			arrays[Mesh.ARRAY_INDEX] = indices
		for v in inside:
			vertices[v] = own * vertices[v]
			normals[v] = (own.basis * normals[v]).normalized()
			if tangents != null:
				var t: Vector3 = own.basis * Vector3(tangents[v * 4], tangents[v * 4 + 1], tangents[v * 4 + 2])
				for k in 3:
					tangents[v * 4 + k] = t[k]
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_TANGENT] = tangents
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(s, node.mesh.surface_get_material(s))
	if moved > 0:
		node.mesh = mesh
	return moved

func _whole_in(at: Transform3D, vertices: PackedVector3Array, indices: PackedInt32Array, i: int, box: AABB, keep_floor: bool) -> bool:
	var p: Array[Vector3] = []
	for k in 3:
		p.append(at * vertices[indices[i + k]])
		if not box.has_point(p[k]):
			return false
	if keep_floor and absf(p[0].y) < .0015 and absf(p[1].y) < .0015 and absf(p[2].y) < .0015:
		return (p[1] - p[0]).cross(p[2] - p[0]).length() * .5 <= .5
	return true

## Cuts `box` (school-local) out of the front block's shell and facade: meshes and solid boxes.
func _open(town: Node3D, box: AABB) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var cut := [0, 0]
	var nodes: Array = school.get_children().filter(func(node): return node.has_meta("baked_merge"))
	for part in [school.get_node("ApprovedShell"), town.get_node("Map facades/SCHOOL")]:
		nodes.append_array(part.find_children("*", "MeshInstance3D", true, false))
		nodes.append_array(part.find_children("*", "CollisionShape3D", true, false))
	for node in nodes:
		if String(node.get_meta("baked_merge", "")) == "far":
			continue
		var at := _local_to(school, node)
		if node is MeshInstance3D and node.mesh != null and node.mesh.get_surface_count() > 0:
			if _overlaps(at * node.mesh.get_aabb(), box):
				cut[0] += int(_cut_mesh(node, at, box))
		elif node is CollisionShape3D and node.shape is BoxShape3D:
			var full := at * AABB(-node.shape.size * .5, node.shape.size)
			if not _overlaps(full, box):
				continue
			cut[1] += 1
			# What is left of the box: below/above, then the two sides along each flat axis.
			var rest: Array[AABB] = []
			for axis in [1, 0, 2]:
				var a0: float = full.position[axis]
				var a1: float = full.end[axis]
				var b0: float = maxf(a0, box.position[axis])
				var b1: float = minf(a1, box.end[axis])
				for range in [[a0, b0], [b1, a1]]:
					if range[1] - range[0] > .01:
						var piece := full
						piece.position[axis] = range[0]
						piece.size[axis] = range[1] - range[0]
						rest.append(piece)
				full.position[axis] = b0
				full.size[axis] = b1 - b0
			var body: Node3D = node.get_parent()
			var inverse := _local_to(school, body).affine_inverse()
			for piece in rest:
				var other := CollisionShape3D.new()
				other.name = "Cut shape"
				var cube := BoxShape3D.new()
				cube.size = piece.size
				other.shape = cube
				other.transform = inverse * Transform3D(Basis(), piece.get_center())
				body.add_child(other, true)
			body.remove_child(node)
			node.free()
	print("  opening %s: %d meshes, %d solid boxes cut" % [box, cut[0], cut[1]])

# Whether two boxes share more than a touching face (flat boxes count).
func _overlaps(a: AABB, b: AABB) -> bool:
	for axis in 3:
		if a.end[axis] <= b.position[axis] + .001 or a.position[axis] >= b.end[axis] - .001:
			return false
	return true

# `node`'s mesh without what lies in `box`: triangles are clipped plane by plane, every vertex
# value (colour, baked light, normal) interpolated along the cut. False when nothing was cut.
func _cut_mesh(node: MeshInstance3D, at: Transform3D, box: AABB) -> bool:
	var mesh := ArrayMesh.new()
	var changed := false
	for s in node.mesh.get_surface_count():
		var arrays := node.mesh.surface_get_arrays(s)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var source: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var count := vertices.size()
		var kept := PackedInt32Array()
		var corners: Array = []   # new vertices: old vertex -> share, each
		for i in range(0, source.size() - 2, 3):
			var polygon: Array = []
			for k in 3:
				polygon.append([at * vertices[source[i + k]], {source[i + k]: 1.0}])
			var outside: Array = []
			for axis in 3:
				for side in [-1.0, 1.0]:
					var edge: float = box.position[axis] if side < 0 else box.end[axis]
					var out: Array = []
					var rest: Array = []
					if polygon.all(func(c): return side * (c[0][axis] - edge) >= -.0005):
						out = polygon
					else:
						for k in polygon.size():
							var a: Array = polygon[k]
							var b: Array = polygon[(k + 1) % polygon.size()]
							var da: float = side * (a[0][axis] - edge)
							var db: float = side * (b[0][axis] - edge)
							(out if da > 0 else rest).append(a)
							if (da > 0) != (db > 0):
								var f := da / (da - db)
								var weights := {}
								for w in a[1]:
									weights[w] = weights.get(w, 0.0) + a[1][w] * (1.0 - f)
								for w in b[1]:
									weights[w] = weights.get(w, 0.0) + b[1][w] * f
								var c := [a[0].lerp(b[0], f), weights]
								out.append(c)
								rest.append(c)
					if out.size() > 2:
						outside.append(out)
					polygon = rest
			if polygon.size() < 3:
				kept.append_array(source.slice(i, i + 3))
				continue
			changed = true
			for out in outside:
				for k in range(1, out.size() - 1):
					for c in [out[0], out[k], out[k + 1]]:
						kept.append(count + corners.size())
						corners.append(c[1])
		for slot in Mesh.ARRAY_MAX:
			if arrays[slot] == null or slot == Mesh.ARRAY_INDEX:
				continue
			var values = arrays[slot]
			var stride: int = values.size() / count
			for weights in corners:
				for k in stride:
					var sum = null
					for v in weights:
						sum = values[v * stride + k] * weights[v] if sum == null else sum + values[v * stride + k] * weights[v]
					values.append(sum)
			arrays[slot] = values
		if kept.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = kept
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(mesh.get_surface_count() - 1, node.mesh.surface_get_material(s))
	if changed:
		node.mesh = mesh
	return changed

# ------------------------------------------------------------------ open plan (15 Dec 2026)

## The user's redrawn floor plan (docs/guides/TOWN_DESIGN_BRIEF.md, "School"): the music room moves
## into the old art room; the art set becomes the classroom's craft corner (the old computer room);
## the computers and their bookshelves join the library, which takes the old music and science rooms
## and the corridor beside them as one open space entered from the hall; the classroom gets glass
## toward the corridor and the hall; the cafeteria opens onto the playground; the pool hall wall
## gets two wide openings.
func open_plan(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var plan: Node3D = school.get_node("Floor plan")
	var rooms: Node3D = school.get_node(CAMPUS + "/Wing B")
	# Music: turned round into the old art room (x -27.4..-13.5, z 9.1..22.5).
	_move_by(school, rooms.get_node("Room 2"), _turn(PI, Vector3(20.5, 0, -3.4), Vector3(-20.5, 0, 15.8)))
	# Computers and bookshelves: turned round into the library's east end (the old music room).
	_move_by(school, rooms.get_node("Room 1"), _turn(PI, Vector3(-19.6, 0, -3.25), Vector3(19.6, 0, -3.25)))
	# Art: easels, table and stools to the classroom's west end; the sink under the corridor
	# window; the paintings on the west face of the classroom's side wall (x -11.88).
	var painting_z := [-9.5, -6.5, -3.5]
	for node: Node3D in rooms.get_node("Room 3").get_children():
		var at := _local_to(school, node).origin
		if node.get_meta("word_key", "") == "painting":
			var gap := at.z - 9.1
			_move_by(school, node, _turn(-PI / 2, at, Vector3(-12.005 - gap, at.y, painting_z.pop_front())))
		elif at.x > -17.0 and at.z > 21.0:
			_move_by(school, node, Transform3D(Basis(), Vector3(0, 0, -16.6)))
		else:
			_move_by(school, node, Transform3D(Basis(), Vector3(0, 0, -21.06)))
	# The corridor lockers beside the library go to the corridor's west end.
	_move_by(school, school.get_node(CAMPUS + "/Wing A/Lockers"), Transform3D(Basis(), Vector3(-23.5, 0, 0)))
	# Library: no wall between the old science and music rooms, none toward the corridor (a beam
	# stays), the corridor's end closed at x 2.7, glass toward the playground.
	_op_open(town, AABB(Vector3(11.7, .005, -11.95), Vector3(.36, 6.03, 17.55)))
	_op_open(town, AABB(Vector3(2.8, .005, 5.5), Vector3(24.575, 5.145, .36)))
	_op_open(town, AABB(Vector3(2.8, .005, 8.85), Vector3(12.87, 6.03, .25)))
	_op_open(town, AABB(Vector3(15.67, .005, 8.85), Vector3(11.705, 5.145, .25)))
	# (above the library floor: the old notice board on the library side)
	_op_open(town, AABB(Vector3(15.67, .5, 9.1), Vector3(11.705, 4.65, .3)))
	# What hung on the removed walls goes to the hall wall's library face (x 2.0).
	var learning: Node3D = school.get_node("RetainedLearningObjects")
	var chart: Node3D = learning.get_node("Continent chart")
	var at_chart := _local_to(school, chart.get_node("Continent chart board")).origin
	_move_by(school, chart, _turn(PI, at_chart, Vector3(2.0 + 11.755 - at_chart.x, at_chart.y, -10.0)))
	var plaque: Node3D = learning.get_node("Geography plaque")
	var at_plaque := _local_to(school, plaque).origin
	_move_by(school, plaque, _turn(-PI / 2, at_plaque, Vector3(2.0 + 5.555 - at_plaque.z, at_plaque.y, -2.5)))
	_gu_wall(game, plan, "Library wall", false, 2.7, 5.805, 8.9, GU_H)
	_wall(game, plan, "Library glass", true, 9.0, 2.8, 15.67, GU_H, [[5.0, DOOR_W]], true)
	_block(game, plan, "Beam trim", false, Vector2(2.8, GU_X - WALL_T * .5), Vector2(5.12, 5.18), Vector2(5.52, 5.84), C_TRIM)
	_block(game, plan, "Beam trim", false, Vector2(15.67, GU_X - WALL_T * .5), Vector2(5.12, 5.18), Vector2(8.87, 9.13), C_TRIM)
	_block(game, plan, "Wall end", false, Vector2(2.78, 2.86), Vector2(0, 5.15), Vector2(5.52, 5.84), C_TRIM)
	# Classroom: the side wall stops at z 0.4 (the music corner and months poster stay on it); glass
	# with a door toward the corridor; glass toward the entrance hall.
	_op_open(town, AABB(Vector3(-12.06, .005, .4), Vector3(.36, 6.03, 5.2)))
	_block(game, plan, "Wall end", false, Vector2(-12.03, -11.73), Vector2(0, GU_H - .06), Vector2(.35, .45), C_TRIM)
	_op_open(town, AABB(Vector3(-GU_X + WALL_T * .5, .005, 5.5), Vector3(GU_X - WALL_T * .5 - 11.88, 6.03, .36)))
	_wall(game, plan, "Classroom glass", true, 5.68, -GU_X + WALL_T * .5, -11.88, GU_H, [[-20.0, DOOR_W]], true)
	_op_open(town, AABB(Vector3(-2.03, .005, -11.95), Vector3(.26, 6.03, 4.68)))
	_wall(game, plan, "Classroom glass", false, -GU_HALL, -11.955, -7.27, GU_H, [], true)
	# Cafeteria: open to the playground under a beam, on three columns.
	_op_open(town, AABB(Vector3(-13.4, .025, 31.85), Vector3(28.87, 5.175, .3)))
	_block(game, plan, "Beam trim", false, Vector2(-13.4, 15.47), Vector2(5.17, 5.23), Vector2(31.87, 32.13), C_TRIM)
	for x in [-6.2, 1.0, 8.2]:
		_solid(game, plan, "Cafeteria column", Vector3(x, 2.6, 32.0), Vector3(.4, 5.2, .4), C_PLASTER)
	var cafeteria: Node3D = school.get_node(CAMPUS + "/Canteen/Cafeteria sign")
	cafeteria.global_transform = school.global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(6.0, 5.62, 31.84))
	# Pool hall: two wide openings from the cafeteria.
	for xs in [Vector2(-12.8, -3.0), Vector2(1.0, 12.0)]:
		_op_open(town, AABB(Vector3(xs.x, .005, 43.8), Vector3(xs.y - xs.x, 3.595, .3)))
		for side in [xs.x, xs.y]:
			_part(game, plan, "Doorway trim", Vector3(side, 1.8, 43.95), Vector3(.12, 3.6, PART_T + .06), C_TRIM)
		_part(game, plan, "Doorway trim", Vector3((xs.x + xs.y) * .5, 3.56, 43.95), Vector3(xs.y - xs.x + .12, .08, PART_T + .06), C_TRIM)
	# Signs: MUSIC over the old art door, CLASSROOM over the corridor door, LIBRARY at the hall.
	_sign_template = plan.get_node("Computers sign")
	for title in ["Music sign", "Art sign", "Library sign", "Science Classroom sign"]:
		plan.get_node(title).free()
	for s in [["MUSIC", Vector3(-20, 3.35, 8.87), Vector2(0, -1)], ["CLASSROOM", Vector3(-20, 3.35, 5.84), Vector2(0, 1)],
			["LIBRARY", Vector3(GU_HALL - .13, 3.35, -6.2), Vector2(-1, 0)]]:
		_sign(plan, s[0], s[1], s[2]).visible = true
	_sign_template.free()
	# A light over the old science room if none is near.
	var lights := plan.find_children("*", "OmniLight3D", false, false)
	var spot := Vector3(7, 5.1, -3)
	if not lights.any(func(light: OmniLight3D) -> bool: return light.position.distance_to(spot) < 5.0):
		var light: OmniLight3D = lights[0].duplicate()
		plan.add_child(light, true)
		light.owner = town
		light.position = spot
		print("open_plan: light added over the old science room")
	var plaster: Material = game.material_for(C_PLASTER)
	var grey: Material = game.material_for(C_WALL)
	for mesh in plan.find_children("*", "MeshInstance3D", true, false):
		if mesh.material_override == grey:
			mesh.material_override = plaster
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 7)
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "school")
	print("open_plan: floor plan %d pieces" % plan.get_child_count())

## Cuts `box` (school-local) out of the school's walls: merged meshes (school, site, library site,
## facade), the floor plan's own meshes and every solid box there (split into what is left).
func _op_open(town: Node3D, box: AABB) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var nodes: Array = []
	for path in ["Buildings/School", "RelocatedSites/School", "RelocatedSites/Library"]:
		nodes.append_array(town.get_node(path).get_children().filter(func(node): return node is MeshInstance3D and node.has_meta("baked_merge")))
	for part in [school.get_node("Floor plan"), school.get_node_or_null("ApprovedShell"), town.get_node("Map facades/SCHOOL")]:
		if part == null:
			continue
		nodes.append_array(part.find_children("*", "MeshInstance3D", true, false))
		nodes.append_array(part.find_children("*", "CollisionShape3D", true, false))
	var cut := [0, 0]
	for node in nodes:
		if String(node.get_meta("baked_merge", "")) == "far":
			continue
		var at := _local_to(school, node)
		if node is MeshInstance3D:
			if node.mesh != null and node.mesh.get_surface_count() > 0 and _overlaps(at * node.mesh.get_aabb(), box):
				cut[0] += int(_cut_mesh(node, at, box))
		elif node.shape is BoxShape3D and at.basis.is_equal_approx(Basis()):
			var full := at * AABB(-node.shape.size * .5, node.shape.size)
			if not _overlaps(full, box):
				continue
			cut[1] += 1
			var rest: Array[AABB] = []
			for axis in [1, 0, 2]:
				var a0: float = full.position[axis]
				var a1: float = full.end[axis]
				var b0: float = maxf(a0, box.position[axis])
				var b1: float = minf(a1, box.end[axis])
				for range in [[a0, b0], [b1, a1]]:
					if range[1] - range[0] > .01:
						var piece := full
						piece.position[axis] = range[0]
						piece.size[axis] = range[1] - range[0]
						rest.append(piece)
				full.position[axis] = b0
				full.size[axis] = b1 - b0
			var body: Node3D = node.get_parent()
			var inverse := _local_to(school, body).affine_inverse()
			for piece in rest:
				var other := CollisionShape3D.new()
				other.name = "Cut shape"
				var cube := BoxShape3D.new()
				cube.size = piece.size
				other.shape = cube
				other.transform = inverse * Transform3D(Basis(), piece.get_center())
				body.add_child(other, true)
				other.owner = town
			body.remove_child(node)
			node.free()
	print("  open_plan %s: %d meshes, %d solid boxes cut" % [box, cut[0], cut[1]])

## See-through room glass and a furnished library (15 Dec 2026, after `open_plan`). The classroom's
## glass and the library's glass become the shared see-through window (glass_windows.gd), so the
## classroom can be seen into from the corridor and the hall (user: "natural looking glass windows
## that you can look into the classroom"). The old library wall (z 8.9..9.1) kept its north face
## where open_plan opened it (the face lay on the edge of the cut): it is cut away here, so the
## reading room opens onto the library hall. Low bookcases under the front windows and a reading rug
## fill the big new library hall.
func open_plan_glass(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var plan: Node3D = school.get_node("Floor plan")
	var faces := 0
	for mesh in plan.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null or mesh.mesh.get_surface_count() == 0:
			continue
		var at := _local_to(school, mesh)
		var box: AABB = at * mesh.mesh.get_aabb()
		if absf(box.position.z - 8.9) > .01 or absf(box.size.z - .2) > .01:
			continue
		faces += int(_cut_mesh(mesh, at, AABB(Vector3(2.8, .005, 8.85), Vector3(12.87, 6.03, .4))))
		faces += int(_cut_mesh(mesh, at, AABB(Vector3(15.67, .005, 8.85), Vector3(11.705, 5.145, .4))))
	print("open_plan_glass: %d old wall faces cut" % faces)
	var windows := preload("res://scripts/buildings/glass_windows.gd")
	var made := 0
	for holder in plan.get_children():
		var title := String(holder.name)
		if not (title.begins_with("Library glass glass") or title.begins_with("Classroom glass glass")):
			continue
		for pane in holder.get_children():
			if pane is MeshInstance3D and pane.mesh is BoxMesh:
				made += int(windows.replace(pane, true) != null)
	print("open_plan_glass: %d see-through panes" % made)
	# Low bookcases (1 m, under the window band at 1.1 m) along the front wall of the library hall.
	var library := Node3D.new()
	library.name = "Library hall furniture"
	plan.add_child(library, true)
	library.owner = town
	var spines := [C_CORAL, C_BLUE, C_SUN, C_LEAF, Color("8e5bb5"), Color("e98aa4")]
	var n := 0
	for x0: float in [12.7, 16.2, 19.7, 23.2]:
		var case := _solid(game, library, "Low bookcase", Vector3(x0 + 1.5, .5, -11.68), Vector3(3.0, 1.0, .42), C_WOOD)
		for row in 2:
			var y := .3 + row * .42
			var x := x0 + .12
			while x < x0 + 2.85:
				var w := .07 + .03 * ((n * 7) % 3)
				var h := .26 + .04 * ((n * 5) % 3)
				_part(game, case, "Book", Vector3(x + w * .5 - (x0 + 1.5), y + h * .5 - .5, .19), Vector3(w, h, .08), spines[n % spines.size()])
				x += w + .015
				n += 1
	# A reading rug with floor cushions in the open floor between the bookcases and the tables.
	_part(game, library, "Reading rug", Vector3(16.5, .03, -6.5), Vector3(5.0, .02, 4.0), Color("f2a65a"))
	_part(game, library, "Reading rug border", Vector3(16.5, .025, -6.5), Vector3(5.4, .02, 4.4), C_BLUE)
	for spot: Vector3 in [Vector3(15.0, .14, -5.4), Vector3(18.0, .14, -5.4), Vector3(16.5, .14, -7.8)]:
		_part(game, library, "Floor cushion", spot, Vector3(.8, .22, .8), [C_SUN, C_LEAF, C_CORAL][int(spot.x) % 3])
	print("open_plan_glass: %d books on %d bookcases" % [n, 4])
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 8)
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "school")

## The two classroom panes `open_plan_glass` missed (15 Dec 2026): their holders took auto names
## ("@Node3D@…") because the names were taken. Found by place: the corridor run east of the door
## (z 5.68) and the hall pane (x -1.9).
func open_plan_glass_2(town: Node3D, _game) -> void:
	var plan: Node3D = town.get_node("Buildings/School/Floor plan")
	var windows := preload("res://scripts/buildings/glass_windows.gd")
	var made := 0
	for holder in plan.get_children():
		if not (holder is Node3D and String(holder.get_meta("word_key", "")) == "window"):
			continue
		var at: Vector3 = holder.position
		var corridor := absf(at.z - 5.68) < .01 and at.x > -27.0 and at.x < -11.88
		var hall := absf(at.x + 1.9) < .01 and at.z > -12.0 and at.z < -7.27
		if not (corridor or hall):
			continue
		for pane in holder.get_children():
			if pane is MeshInstance3D and pane.mesh is BoxMesh:
				made += int(windows.replace(pane, true) != null)
	print("open_plan_glass_2: %d see-through panes" % made)

## The interior finish (15 Dec 2026, user: the rooms looked unfinished beside the rest of the game):
## a floor finish and a wall colour band per room, boards behind the room signs (the mirrored STORY
## CORNER lettering moves to a wall), rugs, plants, drawn lamps, bunting, notice boards and
## pictures. Decoration only; built by scripts/buildings/school_interior.gd, loaded here so the
## game itself never loads it (docs/evidence/school-interior-20261215/).
func interior_finish(town: Node3D, game) -> void:
	load("res://scripts/buildings/school_interior.gd").new().build(town, game)
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 9)

## The SER / ESTAR poster (15 Dec 2026, user: Desk Dash teaches ser vs estar, and neither verb had
## an object in town): on the board wall right of the whiteboard, where the desks face. Two word
## cards side by side, built like the other classroom posters (each card one word root with its
## mesh, pick area and bound labels; poster_inspect_ui.gd opens the close-up from either):
## `to be (identity)` (ser: who or what something is) and `to be` (estar: where or how it is).
## The word labels come from words.json; the hint and example lines from phrases.json
## (posters.ser_* and posters.estar_*). The lettering is copied from the before / after poster.
const SER_ESTAR_POSTER := "Classroom poster ser estar"
const SER_ESTAR_CARDS := [
	{"name": "Verb ser", "word": "to be (identity)", "x": .72, "picture": "badge", "text": "ser"},
	{"name": "Verb estar", "word": "to be", "x": -.72, "picture": "house", "text": "estar"},
]

func ser_estar_poster(town: Node3D, game) -> void:
	var Palette := preload("res://scripts/core/game_palette.gd")
	var LiveLabels := preload("res://scripts/language/live_labels.gd")
	var school: Node3D = town.get_node("Buildings/School")
	var template: Node3D = school.get_node_or_null("Classroom poster before after")
	if template == null:
		push_error("school: the before / after poster (the template) was not found")
		return
	var poster := Node3D.new()
	poster.name = SER_ESTAR_POSTER
	school.add_child(poster)
	poster.owner = town
	# Poster frame: it faces local -Z (the room), local +X is the viewer's left.
	# The free wall between the whiteboard's edge (x -9.2) and the glass run (x -11.88) is 2.7 m wide.
	poster.position = Vector3(-10.58, 2.55, 5.515)
	poster.scale = Vector3.ONE * .82
	var width := 2.9
	var height := 1.95
	# Frame, paper and header are one mesh with its own draw (meta keep_own_draw): merged into the
	# room's baked meshes they would be missing from the close-up's copy.
	var header_colour: Color = Palette.accent("meadow", 2).lerp(Palette.INK, .45)
	var art = preload("res://scripts/buildings/supermarket_products.gd").new()
	art.begin()
	art.bx(Vector3(0, 0, .03), Vector3(width + .1, height + .1, .04), Palette.WOOD.to_html(false), 1)
	art.bx(Vector3.ZERO, Vector3(width, height, .02), Palette.CREAM.to_html(false))
	art.bx(Vector3(0, height * .5 - .22, -.02), Vector3(width - .1, .3, .02), header_colour.to_html(false))
	var backing := MeshInstance3D.new()
	backing.name = "Poster backing"
	backing.mesh = art.finish("School poster ser estar backing")
	backing.set_meta("keep_own_draw", true)
	poster.add_child(backing)
	var title_like: Label3D
	var word_like: Label3D
	for label: Label3D in template.find_children("*", "Label3D", true, false):
		if label.get_parent() == template:
			title_like = label
		elif label.has_meta("lexicon_text"):
			word_like = label
	var title := _poster_label(poster, title_like, Vector3(0, height * .5 - .22, -.05), .0052)
	LiveLabels.bind(title, {"phrase": "posters.title", "values": {
		"first": {"es": "SER", "en": "TO BE (WHO, WHAT)", "zh": "是"}, "second": {"es": "ESTAR", "en": "TO BE (WHERE, HOW)", "zh": "在"}}}, width - .4)
	var tints := [Palette.accent("sky", 0).lerp(Palette.CREAM, .35), Palette.SUN.lerp(Palette.CREAM, .6)]
	for k in SER_ESTAR_CARDS.size():
		var spec: Dictionary = SER_ESTAR_CARDS[k]
		var size := Vector3(1.34, 1.36, .02)
		var card := Node3D.new()
		card.name = spec.name
		poster.add_child(card)
		card.owner = town
		card.position = Vector3(spec.x, -.17, -.035)
		card.set_meta("word_key", spec.word)
		card.set_meta("assigned_zone", "school")
		var face := MeshInstance3D.new()
		face.name = "Card"
		face.mesh = game.shared_box_mesh(size)
		face.material_override = game.material_for(tints[k])
		card.add_child(face)
		var area := Area3D.new()
		area.name = "Pick"
		area.set_meta("object_name", spec.name)
		area.set_meta("word", spec.word)
		area.set_meta("root", card)
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		area.add_child(shape)
		card.add_child(area)
		var picture := MeshInstance3D.new()
		picture.name = "Picture"
		picture.mesh = _ser_estar_picture(art, spec.picture, Palette)
		picture.position = Vector3(0, .4, -.012)
		card.add_child(picture)
		var word := _poster_label(card, word_like, Vector3(0, .07, -.014), .0078)
		word.modulate = header_colour
		LiveLabels.bind(word, {"word": spec.word}, 1.2)
		var hint := _poster_label(card, word_like, Vector3(0, -.14, -.014), .0044)
		hint.modulate = Palette.TERM
		LiveLabels.bind(hint, {"phrase": "posters.title", "values": {
			"first": _poster_text(spec.text + "_hint_first"), "second": _poster_text(spec.text + "_hint_second")}}, 1.2)
		for row in 2:
			var line := _poster_label(card, word_like, Vector3(0, -.36 - row * .2, -.014), .0046)
			LiveLabels.bind(line, {"phrase": "posters.month_row", "values": {"number": "•", "month": _poster_text("%s_line_%d" % [spec.text, row + 1])}}, 1.22)

## One text of the poster, {language code: text}, from data/phrases.json ("posters").
func _poster_text(id: String) -> Dictionary:
	var text: Dictionary = preload("res://scripts/language/lexicon.gd").shared().phrases["posters." + id].duplicate()
	text.erase("note")
	return text

## A copy of poster label `like` (its font and look) under `parent`, unbound, facing the room.
func _poster_label(parent: Node3D, like: Label3D, at: Vector3, pixel: float) -> Label3D:
	var label := like.duplicate() as Label3D
	label.name = "Text"
	for meta in label.get_meta_list():
		label.remove_meta(meta)
	parent.add_child(label, true)
	label.position = at
	label.rotation = Vector3(0, PI, 0)
	label.pixel_size = pixel
	label.double_sided = false
	return label

## Card pictures, one mesh each (mesh kit; drawn facing local -Z, 0.5 m wide): a name badge with a
## face (who it is) and a house with a place pin (where it is).
func _ser_estar_picture(art, kind: String, Palette) -> ArrayMesh:
	art.begin()
	var hex := func(colour: Color) -> String: return colour.to_html(false)
	if kind == "badge":
		art.bx(Vector3(0, 0, 0), Vector3(.56, .4, .012), hex.call(Palette.TRIM))
		art.bx(Vector3(0, .16, -.008), Vector3(.56, .08, .006), hex.call(Palette.BLUE))
		art.cyl(Vector3(.14, -.02, -.008), Vector3(.2, .006, .2), hex.call(Palette.PIG), 0, Vector3(PI / 2, 0, 0), 12)
		for eye in [-.035, .035]:
			art.cyl(Vector3(.14 + eye, -.005, -.013), Vector3(.026, .004, .026), hex.call(Palette.INK), 0, Vector3(PI / 2, 0, 0), 6)
		for row in 2:
			art.bx(Vector3(-.12, .02 - row * .1, -.008), Vector3(.22, .035, .006), hex.call(Palette.INK_SOFT))
	else:
		art.bx(Vector3(0, -.07, 0), Vector3(.4, .26, .012), hex.call(Palette.TRIM))
		art.prism(Vector3(0, .13, 0), Vector3(.52, .18, .012), hex.call(Palette.CORAL))
		art.bx(Vector3(0, -.12, -.008), Vector3(.1, .16, .006), hex.call(Palette.WOOD))
		art.bx(Vector3(-.11, -.03, -.008), Vector3(.08, .08, .006), hex.call(Palette.BLUE_LIGHT))
		art.cyl(Vector3(.3, .08, -.004), Vector3(.13, .008, .13), hex.call(Palette.GREEN), 0, Vector3(PI / 2, 0, 0), 10)
		art.prism(Vector3(.3, -.02, -.004), Vector3(.1, .12, .008), hex.call(Palette.GREEN), 0, Vector3(0, 0, PI))
		art.cyl(Vector3(.3, .08, -.01), Vector3(.05, .006, .05), hex.call(Palette.TRIM), 0, Vector3(PI / 2, 0, 0), 8)
	return art.finish("School poster " + kind)

# ------------------------------------------------------------ cleanup (16 Dec 2026)
## The library turns a quarter (user, 16 Dec 2026: "rotate it 90 degree ... the back of the library
## should be on the left wall, and the NPC should be facing the entrance ... small computer lab next
## to it. carpet floor. a welcoming opening space next to the entrance"; the reading of it is in
## docs/guides/TOWN_DESIGN_BRIEF.md "School library (16 Dec 2026)"). Two swaps by a quarter turn:
## the library (desk, Rosa, category bookcases, reading tables, story seats; RelocatedSites/Library)
## comes out of the back reading room into the open hall by the entrance, its back wall (the desk
## and the BORROW & RETURN sign) on the hall's left wall (x 27.3, left as you walk in) and Rosa
## facing the entrance; the hall's older pieces (bookshelves, reading tables and chairs, lamps) go
## into the back room, which becomes a quiet reading room. The three tall bookcases that would stand
## in front of the street windows slide along the left wall instead. The computers stay where they
## were, behind the bookcase row (the computer lab); a carpet covers the library floor. Merged
## pieces move with their objects (_shift_triangles); the reading rug and floor cushions go.
const LT_HALL := Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(20.25, .03, -3.3))   # (x, z) -> (-z + 20.25, x - 3.3)
const LT_HALL_BOX := AABB(Vector3(12.4, -.001, -9.5), Vector3(14.85, 3.0, 11.9))
const LT_ROOM := Transform3D(Basis(Vector3.UP, PI / 2), Vector3(3.38, -.018, 18.0))    # (x, z) -> (z + 3.38, -x + 18)
const LT_ROOM_BOX := AABB(Vector3(15.72, .015, 9.3), Vector3(11.33, 3.985, 14.62))
const LT_WEST_CASES := AABB(Vector3(26.3, .015, 13.7), Vector3(.75, 3.985, 7.6))
const LT_WEST_SLIDE := Transform3D(Basis(), Vector3(0, -.018, -15.35))
const LT_ENTRANCE := Vector3(0, 0, -12.08)
## The library turn as it acts on the library site's own frame (RelocatedSites/Library), for checks
## written against the library's layout before 16 Dec 2026: old site-local point -> turned point.
static func library_turn_in_site(school: Node3D, site: Node3D) -> Transform3D:
	var school_from_site := school.global_transform.affine_inverse() * site.global_transform
	return school_from_site.affine_inverse() * LT_ROOM * school_from_site

func library_turn(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var library: Node3D = town.get_node("RelocatedSites/Library")
	var room: Node3D = school.get_node(CAMPUS + "/Wing B/Room 1")
	var finish: Node3D = school.get_node("Interior finish")
	var merged := func(parent: Node) -> Array:
		return parent.get_children().filter(func(node): return node is MeshInstance3D and node.has_meta("baked_merge") and String(node.get_meta("baked_merge")) != "far")
	# 1. The reading rug, its border and cushions, and the two reading-table rugs go.
	var furniture: Node3D = school.get_node("Floor plan/Library hall furniture")
	var gone := 0
	for node in furniture.get_children():
		if String(node.name).begins_with("Reading rug") or String(node.name).begins_with("Floor cushion"):
			node.free()
			gone += 1
	for title in ["Reading table rug", "Reading table rug 2"]:
		gone += _gu_free(finish, [title])
	var cut := 0
	for mesh in merged.call(school):
		var at := _local_to(school, mesh)
		for box: AABB in [AABB(Vector3(13.7, .005, -8.75), Vector3(5.6, .3, 4.5)), AABB(Vector3(19.5, .005, -6.2), Vector3(4.0, .02, 7.85))]:
			if _overlaps(at * mesh.mesh.get_aabb(), box):
				cut += int(_cut_mesh(mesh, at, box))
	print("library_turn: %d rug and cushion nodes freed, %d merged meshes cut" % [gone, cut])
	# 2. Who moves where, decided before anything moves.
	var to_room: Array = []
	for parent in [room, finish]:
		for node in parent.get_children():
			if node is Node3D and LT_HALL_BOX.has_point(_local_to(school, node).origin):
				to_room.append(node)
	var to_hall: Array = []
	var slide: Array = []
	var queue: Array = library.get_children()
	while not queue.is_empty():
		var node = queue.pop_front()
		if not node is Node3D or node.has_meta("baked_merge"):
			continue
		if node.name in [&"LibraryRefresh", &"CategoryShelves"]:
			queue.append_array(node.get_children())
			continue
		var origin := _local_to(school, node).origin
		if LT_WEST_CASES.has_point(origin) and String(node.name).begins_with("Bookcase"):
			slide.append(node)
		elif LT_ROOM_BOX.has_point(origin) and origin.y > .035:
			to_hall.append(node)
	# 3. Move: the hall's pieces into the room, the west bookcases along the wall, the library out.
	for node in to_room:
		_move_by(school, node, LT_HALL)
	var tris := [0, 0, 0]
	for parent in [school, town.get_node("RelocatedSites/School")]:
		for mesh in merged.call(parent):
			tris[0] += _shift_triangles(mesh, _local_to(school, mesh), LT_HALL_BOX, LT_HALL, true)
	for node in slide:
		_move_by(school, node, LT_WEST_SLIDE)
	for mesh in merged.call(library):
		tris[1] += _shift_triangles(mesh, _local_to(school, mesh), LT_WEST_CASES, LT_WEST_SLIDE)
	for node in to_hall:
		_move_by(school, node, LT_ROOM)
	for mesh in merged.call(library):
		tris[2] += _shift_triangles(mesh, _local_to(school, mesh), LT_ROOM_BOX, LT_ROOM)
	print("library_turn: %d hall pieces to the reading room, %d bookcases slid, %d library pieces to the hall; merged triangles %s" % [to_room.size(), slide.size(), to_hall.size(), tris])
	# 4. Rosa faces the entrance: her forward (data/npcs.json "facing", town x/z) after the turn,
	# turned onto the line to the front door.
	var rosa: Node3D = library.get_node("Librarian")
	var origin := _local_to(school, rosa).origin
	var forward := LT_ROOM.basis * Vector3(.243, 0, -.97)
	var look := LT_ENTRANCE - origin
	var turn := atan2(look.x, look.z) - atan2(forward.x, forward.z)
	_move_by(school, rosa, _turn(turn, origin, origin))
	forward = Basis(Vector3.UP, turn) * forward
	print("library_turn: Rosa at town %s facing %s" % [town.to_local(rosa.global_position), Vector2(forward.x, forward.z).normalized()])
	# 5. The framed prints (word objects with their own draw) go up over the reading room's bookshelves.
	var prints := library.find_children("Framed print*", "Node3D", true, false).filter(func(node): return not String(node.get_parent().name).begins_with("Framed print"))
	for node in prints:
		_move_by(school, node, Transform3D(Basis(), Vector3(0, .7, 0)))
	print("library_turn: %d framed prints raised" % prints.size())
	# 6. A warm carpet over the library floor (under the furniture, over the hall floor).
	var plan: Node3D = school.get_node("Floor plan")
	_part(game, plan, "Library carpet", Vector3(19.925, .017, -5.05), Vector3(14.65, .01, 12.7), Color("e8a27c"))
	_part(game, plan, "Library carpet border", Vector3(19.925, .0165, -5.05), Vector3(14.85, .009, 12.9), C_WOOD)
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 10)
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "school")

## The family relationship board moves onto the library side of the hall's east wall (user, 16 Dec
## 2026), and where it hung, the hall's west wall gets a window band into the general classroom
## (sill 1.1, top 2.9, as the other room glass). The library-side pictures it covers go; the
## classroom's TIME and DIRECTIONS posters (el, las) and their cork boards rise above the glass.
func family_board_glass(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var plan: Node3D = school.get_node("Floor plan")
	# 1. The library side of the east wall: the pictures there go.
	var face := AABB(Vector3(2.005, 1.15, -5.2), Vector3(.145, 3.35, 10.7))
	var cut := 0
	for parent in [school, town.get_node("RelocatedSites/School")]:
		for mesh in parent.get_children():
			if mesh is MeshInstance3D and mesh.has_meta("baked_merge") and String(mesh.get_meta("baked_merge")) != "far":
				var at := _local_to(school, mesh)
				if _overlaps(at * mesh.mesh.get_aabb(), face):
					cut += int(_cut_mesh(mesh, at, face))
	var freed: Array = []
	for node in school.get_node("Interior finish").get_children():
		if node is Node3D and face.has_point(_local_to(school, node).origin):
			freed.append(node.name)
			node.free()
	print("family_board_glass: %d meshes cut, freed %s" % [cut, freed])
	# 2. The board moves 3.8 m east, from the hall face of the west wall to the library face.
	_shift(town, AABB(Vector3(-1.81, .4, -3.2), Vector3(.21, 4.1, 8.7)), Transform3D(Basis(), Vector3(3.805, 0, -.99)))
	# 3. The classroom posters and their cork boards rise 1.9 m (above the glass).
	_shift(town, AABB(Vector3(-2.1, 1.0, -3.1), Vector3(.17, 2.6, 8.3)), Transform3D(Basis(), Vector3(0, 1.9, 0)))
	# 4. The window band through the wall, then the glass, mullions, sill, head and jambs.
	var z0 := -5.08
	var z1 := 5.5
	_op_open(town, AABB(Vector3(-2.04, 1.1, z0), Vector3(.28, 1.8, z1 - z0)))
	var length := z1 - z0
	var mid := (z0 + z1) * .5
	var glass := _solid(game, plan, "Classroom glass 2 glass", Vector3(-GU_HALL, 2.0, mid), Vector3(WALL_T * .5, 1.8, length), C_GLASS, "window")
	var panes := maxi(1, int(round(length / 2.4)))
	for i in range(1, panes):
		_part(game, plan, "Mullion", Vector3(-GU_HALL, 2.0, z0 + length * i / panes), Vector3(.2, 1.8, .1), C_TRIM)
	_part(game, plan, "Window sill", Vector3(-GU_HALL, 1.07, mid), Vector3(.2 + .14, .06, length), C_TRIM)
	_part(game, plan, "Window head", Vector3(-GU_HALL, 2.93, mid), Vector3(.2 + .06, .06, length + .12), C_TRIM)
	for z in [z0, z1]:
		_part(game, plan, "Window jamb", Vector3(-GU_HALL, 2.0, z), Vector3(.2 + .06, 1.8, .1), C_TRIM)
	var windows := preload("res://scripts/buildings/glass_windows.gd")
	var made := 0
	for pane in glass.get_children():
		if pane is MeshInstance3D and pane.mesh is BoxMesh:
			made += int(windows.replace(pane, true) != null)
	print("family_board_glass: %d see-through panes, %d mullions" % [made, panes - 1])
	# 5. The library opens onto the entrance hall: the 2 m door (z -7.2..-5.2) and the wall in front
	# of it become one 5.8 m opening, 3 m high. The continent chart that hung there and the
	# geography plaque (left in front of the board) go above it; the hall's boat picture goes.
	_shift(town, AABB(Vector3(2.02, 1.6, -11.0), Vector3(.2, 1.4, 2.0)), Transform3D(Basis(), Vector3(0, 1.8, 1.6)))
	_shift(town, AABB(Vector3(2.11, 2.4, -3.3), Vector3(.14, .6, 1.6)), Transform3D(Basis(), Vector3(0, 1.45, -3.8)))
	var finish: Node3D = school.get_node("Interior finish")
	var doorway := AABB(Vector3(1.7, .005, -11.0), Vector3(.45, 2.995, 5.8))
	for node in finish.get_children():
		if node is Node3D and doorway.has_point(_local_to(school, node).origin):
			node.free()
	for node in plan.get_children():
		if node is Node3D and String(node.name).begins_with("@") and doorway.has_point(_local_to(school, node).origin) and not node.has_meta("word_key"):
			if (node as Node3D).find_children("*", "CollisionShape3D", true, false).is_empty():
				node.free()
	_op_open(town, doorway)
	for z in [-11.0, -5.2]:
		_part(game, plan, "Doorway trim", Vector3(1.9, 1.5, z), Vector3(WALL_T + .06, 3.0, .12), C_TRIM)
	_part(game, plan, "Doorway trim", Vector3(1.9, 3.0, -8.1), Vector3(WALL_T + .06, .08, 5.92), C_TRIM)
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 11)
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "school")

## The school bus stop (user, 16 Dec 2026: "improve the busstop and allow user to sit there"): the
## plain plank becomes a bench (word "bench", so seating_controller.gd offers it and the bake keeps
## its own draw) with legs and a back rail, the shelter gets glass side panels, a timetable and a
## coral fascia.
func bus_stop_seat(town: Node3D, game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var stops := school.find_children("Bus stop", "Node3D", true, false)
	assert(stops.size() == 1, "bus_stop_seat: %d bus stops" % stops.size())
	var stop: Node3D = stops[0]
	var old := stop.get_node_or_null("Shelter seat") as Node3D
	if old != null:
		var box := _local_to(school, old) * AABB(Vector3(-1.25, -.06, -.22), Vector3(2.5, .12, .44))
		for mesh in school.get_children():
			if mesh is MeshInstance3D and mesh.has_meta("baked_merge") and String(mesh.get_meta("baked_merge")) != "far":
				var at := _local_to(school, mesh)
				if _overlaps(at * mesh.mesh.get_aabb(), box):
					_cut_mesh(mesh, at, box)
		old.free()
	var bench := _solid(game, stop, "Bench seat", Vector3(0, .46, .3), Vector3(2.4, .07, .44), C_WOOD, "bench")
	bench.set_meta("sit_enabled", true)
	bench.set_meta("sit_label", "bench")
	bench.set_meta("sit_forward", Vector3(0, 0, -1))
	_part(game, bench, "Bench back", Vector3(0, .34, .21), Vector3(2.4, .28, .05), C_WOOD)
	for x in [-1.05, 1.05]:
		_part(game, bench, "Bench leg", Vector3(x, -.24, 0), Vector3(.07, .42, .38), C_IRON)
	# The grey back becomes see-through glass, with two side panes.
	var back := stop.get_node_or_null("Shelter back") as Node3D
	if back != null:
		var box := _local_to(school, stop) * AABB(Vector3(-1.46, .18, .55), Vector3(2.92, 2.04, .1))
		for mesh in school.get_children():
			if mesh is MeshInstance3D and mesh.has_meta("baked_merge") and String(mesh.get_meta("baked_merge")) != "far":
				var at := _local_to(school, mesh)
				if _overlaps(at * mesh.mesh.get_aabb(), box):
					_cut_mesh(mesh, at, box)
		back.free()
	var windows := preload("res://scripts/buildings/glass_windows.gd")
	var panes: Array = [_solid(game, stop, "Shelter back glass", Vector3(0, 1.2, .6), Vector3(2.92, 2.0, .04), C_GLASS, "window")]
	for x in [-1.5, 1.5]:
		panes.append(_solid(game, stop, "Shelter side glass", Vector3(x, 1.25, .05), Vector3(.04, 1.9, 1.0), C_GLASS, "window"))
	for holder: Node3D in panes:
		for pane in holder.get_children():
			if pane is MeshInstance3D and pane.mesh is BoxMesh:
				windows.replace(pane, true)
	_part(game, stop, "Shelter back rail", Vector3(0, .2, .6), Vector3(2.92, .06, .06), C_IRON)
	_part(game, stop, "Shelter fascia", Vector3(0, 2.45, -.71), Vector3(3.24, .2, .04), C_CORAL)
	_part(game, stop, "Timetable", Vector3(-.9, 1.5, .56), Vector3(.6, .8, .03), C_TRIM)
	_part(game, stop, "Timetable header", Vector3(-.9, 1.84, .545), Vector3(.6, .12, .01), C_BLUE)
	print("bus_stop_seat: bench at %s" % town.to_local(bench.global_position))

## The library's reading spots to sit on (16 Dec 2026, docs/evidence/school-polish-20261216): the
## two story-corner poufs on the carpet and the reading room's four floor cushions have the word
## "cushion", not a seat word, so they get sit_enabled and seating_controller.gd offers them (no
## new pieces; the reading chairs are seats already by their word "chair"). A stool (word "stool")
## is offered only when one of its meshes is a seat top (at most 0.55 high, 0.3 across:
## seating_controller.gd add_seats()); the others are listed.
func reading_seats(town: Node3D, _game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var made: Array = []
	for node in town.get_node("RelocatedSites/Library").find_children("*", "Node3D", true, false):
		var title := String(node.name)
		if String(node.get_meta("word_key", "")) == "cushion" and (title.begins_with("Story seat cushion") or title.begins_with("Floor cushion")):
			node.set_meta("sit_enabled", true)
			made.append(title)
	var stools: Array = []
	for node in school.find_children("Stool*", "Node3D", true, false):
		if String(node.get_meta("word_key", "")) != "stool":
			continue
		var tops := 0
		var sizes: Array = []
		for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			if mesh.mesh == null:
				continue
			var size: Vector3 = (mesh.global_transform * mesh.get_aabb()).size
			sizes.append(size.snappedf(.01))
			tops += int(size.y <= .55 and minf(size.x, size.z) >= .3)
		if tops > 0:
			node.set_meta("sit_enabled", true)
			made.append(String(node.name))
		else:
			stools.append("%s %s" % [node.name, sizes])
	print("reading_seats: sit_enabled on %s; stools with no seat top: %s" % [made, stools])

## The bus stop (a word object, "bus stop", so the shell bake leaves its whole subtree) drew its
## roof, back rail and fascia on their own and its posts, sign, pole and timetable in runtime
## batches (16 Dec 2026, docs/evidence/school-polish-20261216): its plain opaque boxes become one
## vertex-coloured mesh under the word root. The part nodes and their collision stay; the glass
## panes and the bench (word "bench", a seat) are left as they are.
func bus_stop_merge(town: Node3D, _game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var stops := school.find_children("Bus stop", "Node3D", true, false)
	assert(stops.size() == 1, "bus_stop_merge: %d bus stops" % stops.size())
	var stop: Node3D = stops[0]
	var to_stop := stop.global_transform.affine_inverse()
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colours := PackedColorArray()
	var indices := PackedInt32Array()
	var finish: StandardMaterial3D = null
	var sources: Array = []
	for part in stop.get_children():
		if not part is Node3D or part is CollisionObject3D or part.has_meta("word_key") or not (part as Node3D).visible:
			continue
		for shape in part.get_children():
			var mesh := shape as MeshInstance3D
			if mesh == null or mesh.mesh == null or mesh.mesh.get_surface_count() != 1 or mesh.get_child_count() > 0 or not mesh.get_meta_list().is_empty():
				continue
			var material := mesh.material_override as StandardMaterial3D
			if material == null or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or material.albedo_texture != null \
					or material.vertex_color_use_as_albedo or material.metallic != 0.0 or material.emission_enabled:
				continue
			if finish == null:
				finish = StandardMaterial3D.new()
				finish.roughness = material.roughness
				finish.vertex_color_use_as_albedo = true
				finish.vertex_color_is_srgb = true
			elif not is_equal_approx(material.roughness, finish.roughness):
				continue
			var arrays: Array = mesh.mesh.surface_get_arrays(0)
			var place: Transform3D = to_stop * mesh.global_transform
			var start := vertices.size()
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var faces: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			for i in points.size():
				vertices.append(place * points[i])
				normals.append((place.basis * faces[i]).normalized())
				colours.append(material.albedo_color)
			var order = arrays[Mesh.ARRAY_INDEX]
			if order == null or (order as PackedInt32Array).is_empty():
				for i in points.size():
					indices.append(start + i)
			else:
				for i in order:
					indices.append(start + i)
			sources.append(mesh)
	assert(sources.size() >= 2, "bus_stop_merge: %d pieces" % sources.size())
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_INDEX] = indices
	var merged := ArrayMesh.new()
	merged.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	merged.surface_set_material(0, finish)
	var shell := MeshInstance3D.new()
	shell.name = "Bus stop merged boxes"
	shell.mesh = merged
	stop.add_child(shell)
	shell.owner = town
	var titles: Array = []
	for mesh: MeshInstance3D in sources:
		titles.append(String(mesh.get_parent().name))
		mesh.free()
	print("bus_stop_merge: %d boxes, %d triangles in one mesh: %s" % [sources.size(), indices.size() / 3, titles])

## Collision for the low rails the player walked through (16 Dec 2026, user;
## docs/evidence/rails-collision-20261216/NOTES.md): the bus stop's "Shelter back rail" (merged
## into "Bus stop merged boxes" by bus_stop_merge; its empty root keeps the box, under the
## "bus stop" word root) and the front lot's bike rack (rail and five hoops, one box under its
## rail). Boxes in world metres as the rails scan measured them.
func rail_solids(town: Node3D, _game) -> void:
	var Solids := preload("res://scripts/buildings/roof_solids.gd")
	var school: Node3D = town.get_node("Buildings/School")
	var rail := school.find_children("Shelter back rail", "Node3D", true, false)
	var rack := school.find_children("Bike rack rail", "Node3D", true, false)
	assert(rail.size() == 1 and rack.size() == 1, "rail_solids: %d shelter rails, %d bike racks" % [rail.size(), rack.size()])
	Solids.add_box(rail[0], "Shelter back rail", AABB(Vector3(-14.9, .22, 268.80), Vector3(3.80, .08, .08)))
	Solids.add_box(rack[0], "Bike rack", AABB(Vector3(43.65, 0.0, 283.27), Vector3(3.70, 1.07, .78)))
	print("SCHOOL rail_solids: 2 boxes")

## The school seats with no word sit (16 Dec 2026, docs/evidence/town-pass-a-20261216): the
## canteen's eight bench seats (0.6 m blocks) and the three wall benches of the interior finish (one
## mesh, later baked into the room) get sit_enabled; seating_controller.gd high_seat_top() seats them on top. A canteen bench
## faces its table and a wall bench faces away from its wall (sit_forward: the bench's own +z, as
## school_interior.gd _bench() places it). The lab and art stools (word "stool") are left alone: a
## seat is an Interactable and loses its word (area_vocabulary.gd drop_interactables), and these are
## the school's only stools (a design question in the evidence notes).
func high_seats(town: Node3D, _game) -> void:
	var school: Node3D = town.get_node("Buildings/School")
	var made := {"canteen bench": 0, "wall bench": 0}
	for node in school.find_children("*", "Node3D", true, false):
		if String(node.name).begins_with("Wall bench") and node.get_parent().name == &"Interior finish":
			node.set_meta("sit_enabled", true)
			node.set_meta("sit_forward", Vector3(0, 0, 1))
			# Its mesh goes into the room's baked mesh, so the seat is placed by hand: the top of
			# _bench()'s .08 plank at .43 (seating_controller.gd uses sit_position then).
			node.set_meta("sit_position", Vector3(0, .47, 0))
			made["wall bench"] += 1
	var canteen: Node3D = school.get_node(CAMPUS + "/Canteen")
	var tables: Array = canteen.get_children().filter(func(n: Node) -> bool: return String(n.get_meta("word_key", "")) == "table")
	for node in canteen.get_children():
		if node.has_meta("word_key") or node.get_child_count() == 0 or not node.get_child(0) is MeshInstance3D:
			continue
		var box: Mesh = node.get_child(0).mesh
		if not box is BoxMesh or not (box as BoxMesh).size.is_equal_approx(Vector3(2.4, .46, .35)):
			continue
		var nearest: Node3D = null
		for table: Node3D in tables:
			if nearest == null or table.global_position.distance_to(node.global_position) < nearest.global_position.distance_to(node.global_position):
				nearest = table
		var toward: Vector3 = node.global_basis.inverse() * (nearest.global_position - node.global_position)
		node.set_meta("sit_enabled", true)
		node.set_meta("sit_forward", Vector3(0, 0, signf(toward.z)))
		made["canteen bench"] += 1
	assert(made["canteen bench"] == 8 and made["wall bench"] == 3, "high_seats: %s" % made)
	print("SCHOOL high_seats: sit_enabled on %s" % made)

## The refresh (user, 21 Dec 2026: "improve the layout and look of the school"; record:
## docs/guides/TOWN_DESIGN_BRIEF.md "School refresh"). Layout first, with whatever earlier bakes
## merged into the shared meshes: the old craft table and its easel leave the library's entrance
## for the classroom's craft corner, the instruments along the classroom wall join the music room,
## and the green rug goes under the discovery table. Then scripts/buildings/school_refresh.gd.
func school_refresh(town: Node3D, game) -> void:
	# Craft table (z -7.8) with easel, palette, brush, scissors, ruler and paint: onto the play rug.
	# (Things that stand on the floor have their origin at y 0, outside the boxes, so the floor
	# itself never moves; they are named.)
	var school: Node3D = town.get_node("Buildings/School")
	var things: Node3D = school.get_node("RetainedLearningObjects")
	var by := _turn(0.0, Vector3(7.8, 0, -7.8), Vector3(-20.0, 0, 1.9))
	_shift(town, AABB(Vector3(2.6, .03, -8.6), Vector3(8.7, 2.4, 1.5)), by)
	_move_by(school, things.get_node("Easel"), by)
	# Piano, guitar, violin, microphone, trumpet, drum, sheet music and their table: to the music
	# room's inner wall, turned round so their backs stay against a wall.
	by = _turn(PI, Vector3(-10.85, 0, -4.5), Vector3(-14.5, 0, 15.6))
	var row := AABB(Vector3(-11.6, .03, -9.0), Vector3(1.45, 2.4, 8.9))
	for title in ["Piano", "Guitar", "Violin", "Microphone"]:
		var thing: Node3D = things.get_node(title)
		if not row.has_point(_local_to(school, thing).origin):
			_move_by(school, thing, by)
	_shift(town, row, by)
	# The discovery rug (merged): under the magnet and magnifying glass table.
	_shift(town, AABB(Vector3(3.3, -.002, -6.9), Vector3(7.8, .036, 2.8)), Transform3D(Basis(), Vector3(-.5, 0, 2.3)))
	# Reading room: eight legs were left of two tables taken out long ago; the rugs they stood on
	# go under the tables that are there now.
	var library: Node3D = town.get_node("RelocatedSites/Library")
	var legs := 0
	for node in library.get_children():
		if node is MeshInstance3D and node.has_meta("baked_merge") and String(node.get_meta("baked_merge")) != "far":
			for x in [17.6, 19.1, 23.6, 25.1]:
				for z in [15.6, 16.1]:
					legs += int(_cut_mesh(node, _local_to(school, node), AABB(Vector3(x, -.1, z), Vector3(.55, .95, .4 if z < 16 else .55))))
	print("  reading room: old table legs, %d cuts" % legs)
	_move_by(school, library.get_node("CosyRoom/Reading table rug 1"), Transform3D(Basis(), Vector3(1.72, 0, 2.1)))
	_move_by(school, library.get_node("CosyRoom/Reading table rug 2"), Transform3D(Basis(), Vector3(.22, 0, 2.1)))
	load("res://scripts/buildings/school_refresh.gd").new().refresh(town, game)
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "school", 11)

## One family of soft furniture in every room (user, 23 Dec 2026: scripts/buildings/soft_seats.gd).
func soft_canteen(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/soft_seats.gd").new(town).school()

## Library, classrooms, nurse, corridor and canteen redrawn (23 Dec 2026: scripts/buildings/school_rooms.gd).
func soft_rooms(town: Node3D, game) -> void:
	preload("res://scripts/buildings/school_rooms.gd").new().build(town, game)

## Soft tiled roof in the town's roof colours (24 Dec 2026; scripts/buildings/town_roofs.gd).
func soft_roof(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/town_roofs.gd").unit(town, "school")

## Faces nobody can see go out of the merged pieces and small ones join up, which pays for the roof
## (24 Dec 2026; scripts/buildings/unseen_faces.gd).
func unseen_faces(town: Node3D, _game) -> void:
	const Unseen := preload("res://scripts/buildings/unseen_faces.gd")
	Unseen.trim(town, [town.get_node("Buildings/School")])
	Unseen.gather(town, town.get_node("Buildings/School"))
