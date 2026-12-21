extends RefCounted
## The school's interior finish (15 Dec 2026; docs/guides/TOWN_DESIGN_BRIEF.md "School interior
## finish", docs/evidence/school-interior-20261215/). Called by step `interior_finish` of
## scripts/buildings/school.gd, which loads this file only in a bake. Decoration only: no word
## keys, no pick areas, no lights; the floor plan, doors, word objects, NPCs and games stay.
## - Floors: one finish per room instead of the single pale slab (the slab keeps its collision);
##   six lit meshes, kept out of the shell and light bake (FLOOR_GROUP).
## - Walls: a colour band (dado) per room up to the window sills, with a cap rail on plain walls.
## - Signs: a board behind every room sign, lettering sized by world_sign.gd, single-sided; the
##   STORY CORNER lettering, left in mid-air and mirrored when its wall went, moves to a wall.
## - Furnishing: rugs, plants, floor lamps, drawn ceiling lamps, bunting, notice boards and
##   pictures, each one mesh from the mesh kit (supermarket_products.gd) shared by its copies.
## Coordinates are school-local (see school.gd); everything stands under "Interior finish".
const Palette := preload("res://scripts/core/game_palette.gd")
const Art := preload("res://scripts/buildings/supermarket_products.gd")
const WorldSign := preload("res://scripts/world/world_sign.gd")
const FIGURE_LAYER: int = preload("res://scripts/characters/house_characters.gd").FIGURE_LAYER
const ROOT := "Interior finish"
## Walls' inner faces (school.gd: outer walls x ±27.5, front z -12.08, north z 60.3, 0.25 thick).
const X := 27.375
const FRONT := -11.955
const NORTH := 60.175
const CEILING := 6.04
## Dado: height (the window sills start at 1.04), thickness, cap rail.
const DADO_H := 1.04
const DADO_T := .02
## Floor finishes lie with their top at y 0 (the front block's "Floor" word root has its top there).
const FLOOR_T := .05

var game
var town: Node3D
var school: Node3D
var room: Node3D
var art
var meshes := {}
var counts := {}

# Colours: mixes of the game palette's named colours (scripts/core/game_palette.gd).
var oak := Palette.WOOD.lerp(Palette.CREAM, .5)
var oak_joint := Palette.WOOD.lerp(Palette.CREAM, .28)
var maple := Palette.WOOD.lerp(Palette.SUN, .2).lerp(Palette.CREAM, .5)
var hall_tile := Palette.STONE.lerp(Palette.CREAM, .4)
var hall_line := Palette.INK_SOFT.lerp(Palette.CREAM, .3)
var canteen_tile := Palette.CREAM_DEEP
var canteen_tile_2 := Palette.accent("coral", 0).lerp(Palette.CREAM, .25)
var nurse_floor := Palette.MINT.lerp(Palette.CREAM, .45)
var rest_floor := Palette.accent("sky", 0).lerp(Palette.CREAM, .45)
var sand := Palette.STONE.lerp(Palette.SUN, .12).lerp(Palette.CREAM, .25)
var terracotta := Palette.WOOD.lerp(Palette.CORAL, .35)
var school_red := Palette.accent("coral", 2).lerp(Palette.OUTLINE, .35)
var board_green := Palette.accent("meadow", 2).lerp(Palette.INK, .45)

func build(loaded_town: Node3D, main) -> void:
	town = loaded_town
	game = main
	school = town.get_node("Buildings/School")
	art = Art.new()
	room = Node3D.new()
	room.name = ROOT
	school.add_child(room)
	room.owner = town
	_floors()
	_dados()
	_signs()
	_hall()
	_classroom()
	_library()
	_music()
	_nurse_and_restrooms()
	_canteen()
	_halls()
	print("school interior_finish: %s; %d shared meshes" % [counts, meshes.size()])

# ------------------------------------------------------------------------------- floors

func _floors() -> void:
	# The pale slab under everything keeps its collision and loses its mesh; the front block's
	# floor (word "floor", approved 24 x 18: never resized) and the reading room's own floor (word
	# "floor", snapped to the stone colour on 26 Nov) turn oak.
	var slab: Node3D = school.get_node("Floor plan/School floor")
	for mesh in slab.find_children("*", "MeshInstance3D", false, false):
		mesh.free()
	for floor_node in [school.get_node("ApprovedShell/Floor"), town.get_node("RelocatedSites/Library/Library oak floor")]:
		for mesh: MeshInstance3D in floor_node.find_children("*", "MeshInstance3D", false, false):
			mesh.material_override = game.material_for(oak)
	# Each area's finish is one mesh, lit like those two floors. They stay out of the shell and
	# light bake (group FLOOR_GROUP): baked piece by piece, the canteen and the hall doorways came
	# out half baked and half lit, in triangles.
	_floor("Front floor finish", func() -> void:
		_slab(-27.5, -12.0, -12.2, 5.8, oak)
		_slab(12.0, 27.5, -12.2, 5.8, oak)
		_slab(2.7, 27.5, 5.8, 9.0, oak)
		_slab(-27.5, 2.7, 5.8, 9.0, hall_tile)
		# Entrance hall: tiles laid over the oak; teal lines along the corridor.
		_slab(-1.9, 1.9, -12.2, 5.805, hall_tile, .012)
		for z in [6.15, 8.55]:
			_slab(-27.3, 2.5, z - .06, z + .06, hall_line, .006)
		_joints([[-27.3, -2.05, FRONT, 5.5], [2.05, X, FRONT, 5.5], [2.85, X, 5.9, 8.85]]))
	_floor("Music room floor finish", func() -> void:
		_slab(-27.5, -13.5, 9.0, 22.5, oak)
		_joints([[-27.3, -13.65, 9.15, 22.35]]))
	_floor("East rooms floor finish", func() -> void:
		_slab(15.57, 27.5, 9.0, 24.3, oak)
		_slab(15.57, 27.5, 24.3, 32.5, nurse_floor)
		_slab(15.57, 27.5, 32.5, 43.95, rest_floor)
		_checker(15.67, 32.6, 6, 6, Vector2(11.705 / 6, 11.25 / 6), Palette.accent("sky", 0).lerp(Palette.CREAM, .1)))
	_floor("Canteen floor finish", func() -> void:
		_slab(-13.5, 15.57, 9.0, 32.0, Palette.STONE)
		_slab(-13.5, 15.57, 32.0, 43.95, canteen_tile)
		_checker(-13.4, 32.13, 14, 6, Vector2(28.87 / 14, 11.72 / 6), canteen_tile_2))
	_floor("Sports hall floor finish", func() -> void:
		_slab(-27.5, -13.5, 22.5, 60.3, maple)
		# Gym mats on the free floor in front of the court.
		for m in [[-22.6, Palette.BLUE], [-20.4, Palette.CORAL], [-18.2, Palette.BLUE]]:
			_slab(m[0] - 1.0, m[0] + 1.0, 24.1, 27.1, m[1], .05))
	_floor("Pool hall floor finish", func() -> void:
		_slab(-13.5, 27.5, 43.95, 60.3, sand))

const FLOOR_GROUP := "school_floor_finish"

func _floor(title: String, draw: Callable) -> void:
	art.begin()
	draw.call()
	var node := _flat(title, art.finish("School " + title.to_lower()), Vector3.ZERO)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group(FLOOR_GROUP, true)
	_count("floor meshes")

## A floor piece from x0..x1, z0..z1: `top` 0 is the floor itself (5 cm deep), above 0 a layer on it.
func _slab(x0: float, x1: float, z0: float, z1: float, colour: Color, top := 0.0) -> void:
	var deep := FLOOR_T if top == 0.0 else top
	art.bx(Vector3((x0 + x1) * .5, top - deep * .5, (z0 + z1) * .5), Vector3(x1 - x0, deep, z1 - z0), _hex(colour))

## Board joints across the wood floors, every 1.6 m; areas are [x0, x1, z0, z1].
func _joints(areas: Array) -> void:
	for area in areas:
		var z: float = area[2] + 1.2
		while z < area[3]:
			_slab(area[0], area[1], z - .015, z + .015, oak_joint, .005)
			z += 1.6

## Every other tile of a cols x rows board from (x, z), in `colour`.
func _checker(x: float, z: float, cols: int, rows: int, size: Vector2, colour: Color) -> void:
	for i in cols:
		for j in rows:
			if (i + j) % 2 == 0:
				_slab(x + i * size.x, x + (i + 1) * size.x, z + j * size.y, z + (j + 1) * size.y, colour, .006)

# ------------------------------------------------------------------------------- walls

## Colour bands, room by room: [along x, wall face, which way the room lies (+1 / -1), from, to,
## cap rail, door gaps [centre, width]].
## Every room's wall runs: title -> [band colour, [[along x, face, side it faces, from, to, cap rail, door gaps]]].
func _wall_plans() -> Dictionary:
	var teal := Palette.INK_SOFT.lerp(Palette.CREAM, .45)
	var sky := Palette.accent("sky", 0).lerp(Palette.CREAM, .2)
	var sage := Palette.accent("meadow", 0).lerp(Palette.STONE, .35)
	var rose := Palette.PIG.lerp(Palette.CREAM, .15)
	var sun := Palette.SUN.lerp(Palette.CREAM, .55)
	var aqua := Palette.INK_SOFT.lerp(Palette.MINT, .6)
	var panel := Palette.WOOD.lerp(Palette.CREAM, .3)
	var door := 2.52
	return {
		"Hall": [teal, [[false, -1.775, 1, FRONT, -7.27, false], [false, -1.8, 1, -5.14, 5.555, true],
			[false, 1.8, -1, FRONT, 5.555, true, [[-6.2, 2.12]]],
			[true, 5.805, 1, -X, -11.88, false, [[-20.0, door]]], [true, 5.805, 1, -11.88, 2.6, true, [[0.0, 3.72]]],
			[true, 8.9, -1, -X, 2.6, true, [[-20.0, door], [1.0, 3.12]]], [false, -X, 1, 5.805, 8.9, false], [false, 2.6, -1, 5.805, 8.9, true]]],
		"Classroom": [sky, [[true, FRONT, 1, -X, -11.88, false], [true, FRONT, 1, -11.88, -2.025, true], [false, -X, 1, FRONT, 5.555, false],
			[true, 5.555, -1, -X, -11.88, false, [[-20.0, door]]], [true, 5.555, -1, -11.88, -2.0, true],
			[false, -12.005, -1, FRONT, .35, true], [false, -11.755, 1, FRONT, .35, true],
			[false, -2.025, -1, FRONT, -7.27, false], [false, -2.0, -1, -5.14, 5.555, true]]],
		"Library": [sage, [[true, FRONT, 1, 2.0, 11.88, true], [true, FRONT, 1, 11.88, X, false], [false, X, -1, FRONT, 8.87, false],
			[false, 2.0, 1, FRONT, 5.555, true, [[-6.2, 2.12]]], [false, 2.8, 1, 5.84, 8.875, true],
			[true, 8.875, -1, 2.8, 15.67, false, [[5.0, door]]]]],
		"Music": [rose, [[true, 9.1, 1, -X, -13.6, true, [[-20.0, door]]], [false, -X, 1, 9.1, 22.4, false],
			[false, -13.6, -1, 9.1, 22.4, true], [true, 22.4, -1, -X, -13.6, true]]],
		"Nurse": [Palette.MINT, [[false, 15.67, 1, 24.4, 32.4, true, [[26.0, door]]], [true, 24.4, 1, 15.67, X, true],
			[true, 32.4, -1, 15.67, X, true], [false, X, -1, 24.4, 32.4, false]]],
		"Restrooms": [Palette.accent("sky", 0), [[false, 15.67, 1, 32.6, 43.85, true, [[36.0, door]]], [true, 32.6, 1, 15.67, X, true],
			[true, 43.85, -1, 15.67, X, true], [false, X, -1, 32.6, 43.85, false]]],
		"Canteen": [sun, [[false, -13.4, 1, 32.13, 43.85, true], [false, 15.47, -1, 32.13, 43.85, true, [[36.0, door]]],
			[true, 43.85, -1, -13.4, 15.47, true, [[-7.9, 9.92], [6.5, 11.12]]]]],
		"Sports hall": [panel, [[false, -X, 1, 22.6, NORTH, false], [true, NORTH, -1, -X, -13.6, false],
			[false, -13.6, -1, 22.6, NORTH, true, [[27.0, 3.12], [52.0, 3.12]]], [true, 22.6, 1, -X, -13.6, true]]],
		"Pool hall": [aqua, [[true, 44.05, 1, -13.4, X, true, [[-7.9, 9.92], [6.5, 11.12]]], [false, -13.4, 1, 44.05, NORTH, true, [[52.0, 3.12]]],
			[false, X, -1, 44.05, NORTH, false], [true, NORTH, -1, -13.4, X, false]]],
	}

func _dados() -> void:
	var plans := _wall_plans()
	for title in plans:
		for w in plans[title][1]:
			var start: float = w[3]
			for gap in (w[6] if w.size() > 6 else []):
				_dado(title, w[0], w[1], w[2], start, gap[0] - gap[1] * .5, plans[title][0], w[5])
				start = gap[0] + gap[1] * .5
			_dado(title, w[0], w[1], w[2], start, w[4], plans[title][0], w[5])

func _dado(title: String, along_x: bool, face: float, side: int, a0: float, a1: float, colour: Color, cap: bool) -> void:
	if a1 - a0 < .05:
		return
	var across := Vector2(face, face + side * DADO_T)
	var along := Vector2(a0, a1)
	_box(title + " wall band", along if along_x else across, Vector2(0, DADO_H), across if along_x else along, colour)
	if cap:
		across = Vector2(face, face + side * .045)
		_box(title + " wall rail", along if along_x else across, Vector2(DADO_H, DADO_H + .06), across if along_x else along, Palette.TRIM)

# ------------------------------------------------------------------------------- signs

func _signs() -> void:
	var plan: Node3D = school.get_node("Floor plan")
	var deep_sky := Palette.accent("sky", 2)
	# Room signs that exist: a board behind each, world-sign lettering, one side only.
	for s in [[plan.get_node("Classroom sign"), deep_sky], [plan.get_node("Library sign"), board_green],
			[plan.get_node("Music sign"), Palette.accent("rose", 2)], [plan.get_node("Nurse sign"), Palette.accent("coral", 2)],
			[plan.get_node("Restrooms sign"), Palette.INK], [school.get_node("Campus/Canteen/Cafeteria sign"), Palette.accent("coral", 2)]]:
		_board_sign(s[0], s[1])
	# New ones over doors and areas that had none (texts that data/sign_translations.json has).
	for s in [["SPORTS", Vector3(-13.385, 3.35, 27.0), Vector2(1, 0), Palette.accent("meadow", 2)],
			["SPORTS", Vector3(-13.385, 3.35, 52.0), Vector2(1, 0), Palette.accent("meadow", 2)],
			["WELCOME", Vector3(0, 4.35, 5.54), Vector2(0, -1), school_red],
			["ART", Vector3(-12.02, 3.75, -6.5), Vector2(-1, 0), Palette.TERM],
			["COMPUTERS", Vector3(20.5, 5.63, 5.54), Vector2(0, -1), Palette.INK]]:
		var label := WorldSign.make(room, String(s[0]).capitalize() + " sign", s[0], s[1], {"read": 9.0, "colour": Palette.CREAM})
		label.rotation.y = atan2(s[2].x, s[2].y)
		label.shaded = false
		_board_sign(label, s[3])
	# The hall's classroom word plaque had small dark lettering on a pale plate (the main hall's,
	# over the front door, stays: its Spanish name is too long for the plate at this size):
	# the plate takes the sign colour and the lettering the world-sign size. Word roots untouched.
	for s in [["Classroom plaque", "CLASSROOM upgrade sign", deep_sky]]:
		var plaque: Node3D = town.get_node("RelocatedSites/School/" + s[0])
		var wide := 0.0
		for mesh: MeshInstance3D in plaque.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = game.material_for(s[2])
			var size: Vector3 = (mesh.global_transform * mesh.get_aabb()).size
			wide = maxf(wide, maxf(size.x, size.z))
		var lettering := town.get_node("RelocatedSites/School/" + s[1]) as Label3D
		var spec := {"read": 9.0, "em": .24, "colour": Palette.CREAM}
		if wide > .3:
			spec.fit_width = wide - .16
		WorldSign.restyle(lettering, spec)
		lettering.double_sided = false
	# The pool's sign has its own board; its back shows from the pool side.
	(school.get_node("Campus/Pool/Swimming Pool sign") as Label3D).double_sided = false
	# STORY CORNER: its wall went with the open plan, so the lettering hung in the opening and read
	# mirrored from the library hall. It moves to the east wall over the story corner, on a board.
	var story := town.get_node("RelocatedSites/Library/STORY CORNER sign lettering") as Label3D
	story.global_transform = school.global_transform * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(X - .05, 3.5, 11.4))
	_board_sign(story, story.get_meta("sign_board", board_green))

## A framed board behind `label`, wide enough for its text in every language; the lettering
## becomes a single-sided world sign read from 9 m.
func _board_sign(label: Label3D, colour: Color) -> void:
	var english := str(label.get_meta("sign_english", label.text))
	var spec := {"read": 9.0, "em": .3, "colour": Palette.CREAM, "board": colour}
	WorldSign.restyle(label, spec)
	var width := 0.0
	for lang in ["en"] + WorldSign.SignLanguage.Lexicon.shared().playable_codes():
		width = maxf(width, WorldSign.text_width(label, WorldSign.SignLanguage.say(english, lang)))
	var scale := school.global_basis.get_scale().x
	width = width / scale + .36
	var height := .3 * WorldSign.LINE_HEIGHT + .2
	var at := school.global_transform.affine_inverse() * label.global_transform
	var out := at.basis.z.normalized()
	var board := _flat(english.capitalize() + " sign board", _mesh("sign board %.2f %s" % [width, _hex(colour)], func() -> void:
		art.bx(Vector3(0, 0, -.012), Vector3(width + .12, height + .12, .024), _hex(Palette.WOOD), Art.SATIN)
		art.bx(Vector3(0, 0, .004), Vector3(width, height, .016), _hex(colour))), at.origin + out * .028, atan2(out.x, out.z))
	label.global_transform = school.global_transform * Transform3D(at.basis, at.origin + out * .046)
	label.double_sided = false
	# The board is in school units, the fit in world metres.
	spec.fit_width = (width - .16) * scale
	WorldSign.restyle(label, spec)
	board.set_meta("sign_board_of", english)
	_count("sign boards")

# ------------------------------------------------------------------------------- rooms

func _hall() -> void:
	var runner := Palette.CORAL.lerp(Palette.STONE, .35)
	_flat("Hall runner", _mesh("hall runner", func() -> void:
		art.bx(Vector3(0, .004, 0), Vector3(1.9, .008, 15.6), _hex(runner))
		for side in [-1.0, 1.0]:
			art.bx(Vector3(side * .78, .009, 0), Vector3(.1, .004, 15.6), _hex(Palette.CREAM_DEEP))), Vector3(0, .012, -3.5))
	for z in [-7.0, 0.5]:
		_pendant(Vector3(0, CEILING, z))
	for x in [-22.0, -11.0, 0.0]:
		_pendant(Vector3(x, CEILING, 7.35))
	_flat("Trophy cabinet", _mesh("trophy cabinet", func() -> void:
		art.bx(Vector3(0, .95, -.2), Vector3(2.0, 1.9, .06), _hex(Palette.WOOD_DARK), Art.SATIN)
		for y in [.03, .68, 1.3, 1.87]:
			art.bx(Vector3(0, y, 0), Vector3(2.0, .06, .44), _hex(Palette.WOOD), Art.SATIN)
		for side in [-1.0, 1.0]:
			art.bx(Vector3(side * .97, .95, 0), Vector3(.06, 1.9, .44), _hex(Palette.WOOD), Art.SATIN)
		for k in 6:
			var c := Vector3(-.62 + (k % 3) * .62, .71 + (k / 3) * .62, .02)
			var gold := _hex(Palette.SUN if k % 2 == 0 else Palette.STONE.lerp(Palette.TRIM, .5))
			art.cyl(c + Vector3(0, .04, 0), Vector3(.2, .08, .2), _hex(Palette.IRON), Art.SATIN, Vector3.ZERO, 8)
			art.cyl(c + Vector3(0, .16, 0), Vector3(.05, .16, .05), gold, Art.SATIN, Vector3.ZERO, 6)
			art.cyl(c + Vector3(0, .33, 0), Vector3(.24, .2, .24), gold, Art.SATIN, Vector3(PI, 0, 0), 8, .45)
		for k in 3:
			art.bx(Vector3(-.6 + k * .6, .28, .02), Vector3(.34, .42, .26), _hex([Palette.BLUE, Palette.CORAL, Palette.LEAF_DARK][k]), Art.SATIN)),
		Vector3(1.56, 0, 2.2), -PI / 2, Vector3(2.0, 1.9, .5))
	_plant(Vector3(1.42, 0, 3.75), 1.2)
	_plant(Vector3(1.42, 0, -4.4), 1.0)
	_wall_piece("notice", Vector3(1.78, 1.95, -2.2), Vector2(-1, 0))
	_wall_piece("boat", Vector3(1.78, 2.0, -9.6), Vector2(-1, 0))
	# Corridor: a notice board between two pictures on the classroom's wall, a bench under it.
	_wall_piece("notice", Vector3(-6.8, 1.95, 5.83), Vector2(0, 1))
	_wall_piece("hills", Vector3(-9.6, 2.0, 5.83), Vector2(0, 1))
	_wall_piece("shapes", Vector3(-4.0, 2.0, 5.83), Vector2(0, 1))
	_bench(Vector3(-6.8, 0, 6.08), 0.0, 2.4)
	_plant(Vector3(2.15, 0, 6.3), 1.1)
	_plant(Vector3(-26.9, 0, 7.35), 1.1)

func _classroom() -> void:
	for at in [Vector3(-6.5, CEILING, -5.0), Vector3(-6.5, CEILING, 2.0), Vector3(-20.0, CEILING, -7.0), Vector3(-20.0, CEILING, 1.0)]:
		_pendant(at)
	_rug("Board rug", Vector3(-6.5, 0, 4.15), Vector2(6.6, 1.7), [Palette.accent("sky", 1), Palette.accent("sky", 0), Palette.CREAM], true)
	_bunting(Vector3(-11.5, 4.55, 5.5), Vector3(-2.3, 4.55, 5.5))
	_flat("Wall clock", _clock(), Vector3(-2.75, 3.2, 5.53), PI)
	_plant(Vector3(-11.2, 0, 4.9), 1.2)
	_plant(Vector3(-2.62, 0, -11.3), 1.0)
	# Craft corner: a rug under the art table, a reading nook in the front corner, paintings on a line.
	_rug("Art table rug", Vector3(-20.5, 0, -4.28), Vector2(6.2, 4.6), [Palette.accent("coral", 1), Palette.accent("coral", 0), Palette.CREAM], false)
	_round_rug(Vector3(-15.4, 0, -9.2), 3.6, [Palette.accent("meadow", 1), Palette.CREAM_DEEP, Palette.SUN])
	for b in [[Vector3(-16.5, 0, -8.5), Palette.CORAL], [Vector3(-14.4, 0, -8.1), Palette.BLUE], [Vector3(-15.0, 0, -10.2), Palette.SUN]]:
		_flat("Beanbag", _mesh("beanbag " + _hex(b[1]), func() -> void:
			art.ball(Vector3(0, .24, 0), Vector3(.95, .5, .95), _hex(b[1]), Art.SATIN, Vector3.ZERO, 10)
			art.ball(Vector3(0, .5, -.05), Vector3(.55, .3, .5), _hex(b[1].lerp(Palette.CREAM, .25)), Art.SATIN, Vector3.ZERO, 8)), b[0])
	# (Not on the wall at x -12: check_building_access.gd walks a line 1 m from it.)
	_low_shelf(Vector3(-X + .25, 0, 2.0), Vector2(1, 0))
	_low_shelf(Vector3(-22.5, 0, FRONT + .25), Vector2(0, 1))
	_rug("Craft play rug", Vector3(-20.0, 0, 2.2), Vector2(7.0, 3.4), [Palette.accent("teal", 1), Palette.accent("teal", 0), Palette.CREAM], true)
	_floor_lamp(Vector3(-12.6, 0, -11.3))
	_plant(Vector3(-26.8, 0, -11.35), 1.2)
	_plant(Vector3(-26.8, 0, 4.95), 1.0)
	# Children's paintings pegged on a line above the west windows.
	var sheets := [Palette.SUN, Palette.accent("sky", 1), Palette.CORAL_LIGHT, Palette.LEAF, Palette.PIG, Palette.BLUE_LIGHT, Palette.SUN, Palette.accent("rose", 1)]
	_flat("Painting line", _mesh("painting line", func() -> void:
		art.bx(Vector3(0, 0, 0), Vector3(13.0, .015, .015), _hex(Palette.WOOD_DARK))
		for k in sheets.size():
			var x := -5.6 + k * 1.6
			art.bx(Vector3(x, -.36, 0), Vector3(.62, .7, .012), _hex(Palette.TRIM))
			art.bx(Vector3(x, -.3, .008), Vector3(.46, .34, .006), _hex(sheets[k]))
			art.cyl(Vector3(x + .08 * (k % 3 - 1), -.56, .008), Vector3(.2, .006, .2), _hex(sheets[(k + 3) % sheets.size()]), Art.MATTE, Vector3(PI / 2, 0, 0), 8)), Vector3(-X + .06, 3.95, -3.5), PI / 2)

func _library() -> void:
	for x in [7.0, 14.5, 21.5]:
		for z in [-6.5, 0.5]:
			_pendant(Vector3(x, CEILING, z))
	_rug("Reading table rug", Vector3(21.5, 0, 0), Vector2(3.9, 3.3), [Palette.accent("sky", 1), Palette.accent("sky", 0), Palette.CREAM], false)
	_rug("Reading table rug 2", Vector3(21.5, 0, -4.5), Vector2(3.9, 3.3), [Palette.accent("coral", 1), Palette.accent("coral", 0), Palette.CREAM], false)
	_rug("Discovery rug", Vector3(7.2, 0, -5.5), Vector2(7.6, 2.6), [Palette.accent("meadow", 1), Palette.accent("meadow", 0), Palette.CREAM], true)
	_rug("Computer rug", Vector3(20.5, 0, 4.0), Vector2(6.6, 1.5), [Palette.INK_SOFT, Palette.MINT, Palette.CREAM], true)
	_floor_lamp(Vector3(24.1, 0, -2.25))
	_floor_lamp(Vector3(13.2, 0, -4.4))
	for at in [Vector3(2.6, 0, -11.3), Vector3(11.6, 0, -11.3), Vector3(26.7, 0, 7.9), Vector3(3.25, 0, 8.35), Vector3(14.9, 0, 8.3)]:
		_plant(at, 1.2 if at.x < 12.0 else 1.0)
	_bunting(Vector3(2.4, 4.4, -11.9), Vector3(14.8, 4.4, -11.9))
	_bunting(Vector3(14.8, 4.4, -11.9), Vector3(27.2, 4.4, -11.9))
	_wall_piece("notice", Vector3(2.02, 1.95, 1.4), Vector2(1, 0))
	_wall_piece("boat", Vector3(2.02, 2.0, 4.1), Vector2(1, 0))
	_wall_piece("hills", Vector3(2.02, 2.0, -4.3), Vector2(1, 0))

func _music() -> void:
	for z in [12.5, 19.0]:
		_pendant(Vector3(-20.5, CEILING, z))
	_rug("Stage rug", Vector3(-20.9, 0, 19.2), Vector2(10.6, 4.0), [Palette.accent("rose", 1), Palette.PIG, Palette.CREAM], true)
	_rug("Music chairs rug", Vector3(-19.6, 0, 14.9), Vector2(6.6, 2.6), [Palette.accent("sky", 1), Palette.accent("sky", 0), Palette.CREAM], true)
	_bunting(Vector3(-27.2, 4.5, 22.34), Vector3(-13.8, 4.5, 22.34))
	for z in [12.2, 15.2, 18.2]:
		_wall_piece("notes", Vector3(-13.62, 2.2, z), Vector2(-1, 0))
	_wall_piece("notice", Vector3(-24.5, 1.95, 9.12), Vector2(0, 1))
	_plant(Vector3(-14.2, 0, 21.8), 1.2)
	_plant(Vector3(-26.8, 0, 9.7), 1.0)
	_floor_lamp(Vector3(-14.25, 0, 9.75))

func _nurse_and_restrooms() -> void:
	_pendant(Vector3(21.5, CEILING, 28.4))
	_pendant(Vector3(21.5, CEILING, 38.2))
	_round_rug(Vector3(20.6, 0, 28.0), 3.2, [Palette.INK_SOFT.lerp(Palette.MINT, .5), Palette.CREAM, Palette.MINT])
	_wall_piece("hills", Vector3(19.4, 2.0, 24.42), Vector2(0, 1))
	# A height chart: bands of colour with tick marks (no lettering).
	_flat("Height chart", _mesh("height chart", func() -> void:
		art.bx(Vector3(0, 0, .01), Vector3(.5, 1.9, .02), _hex(Palette.TRIM))
		for k in 6:
			art.bx(Vector3(-.09, -.8 + k * .3, .022), Vector3(.2, .26, .006), _hex([Palette.CORAL_LIGHT, Palette.SUN, Palette.LEAF, Palette.BLUE_LIGHT, Palette.PIG, Palette.MINT][k]))
		for k in 13:
			art.bx(Vector3(.14 - (.05 if k % 2 else 0.0), -.9 + k * .15, .022), Vector3(.16 if k % 2 == 0 else .08, .016, .006), _hex(Palette.INK))), Vector3(22.6, 1.15, 24.42), 0.0)
	_plant(Vector3(16.25, 0, 31.85), 1.0)
	# Restrooms: a darker tile row on the band, a mat at the basins, a plant, a picture.
	var row := Palette.accent("sky", 1)
	_box("Restroom tile row", Vector2(15.67, 15.67 + DADO_T + .004), Vector2(.72, .84), Vector2(37.3, 43.85), row)
	_box("Restroom tile row", Vector2(15.67, 15.67 + DADO_T + .004), Vector2(.72, .84), Vector2(32.6, 34.7), row)
	_box("Restroom tile row", Vector2(15.67, X), Vector2(.72, .84), Vector2(32.6, 32.6 + DADO_T + .004), row)
	_box("Restroom tile row", Vector2(15.67, X), Vector2(.72, .84), Vector2(43.85 - DADO_T - .004, 43.85), row)
	_rug("Basin mat", Vector3(19.0, 0, 34.35), Vector2(4.4, 1.1), [Palette.accent("sky", 1), Palette.accent("sky", 0), Palette.CREAM], true)
	_wall_piece("boat", Vector3(15.69, 2.0, 40.4), Vector2(1, 0))
	_plant(Vector3(16.25, 0, 41.9), 1.0)

func _canteen() -> void:
	for x in [-8.0, -3.0, 3.0, 8.0]:
		_pendant(Vector3(x, CEILING, 37.45))
	_bunting(Vector3(-13.36, 4.4, 32.5), Vector3(-13.36, 4.4, 43.7))
	_bunting(Vector3(15.43, 4.4, 43.7), Vector3(15.43, 4.4, 32.5))
	for p in [["fruit", 34.6], ["hills", 37.6], ["fruit", 40.6]]:
		_wall_piece(p[0], Vector3(-13.38, 2.1, p[1]), Vector2(1, 0))
	_wall_piece("notice", Vector3(15.45, 1.95, 40.6), Vector2(-1, 0))
	_flat("Wall clock", _clock(), Vector3(0, 4.0, 43.82), PI)
	_plant(Vector3(-12.85, 0, 32.8), 1.2)
	_plant(Vector3(14.9, 0, 32.8), 1.2)
	_plant(Vector3(14.85, 0, 43.25), 1.0)

func _halls() -> void:
	# Sports hall: wall bars and a bench on the south wall, pennants over the windows and between
	# the doors, a scoreboard (lamps, no lettering) on the north wall.
	var bars := _mesh("wall bars", func() -> void:
		for side in [-1.0, 1.0]:
			art.bx(Vector3(side * .5, 1.35, .07), Vector3(.08, 2.7, .14), _hex(Palette.WOOD), Art.SATIN)
		for k in 9:
			art.bx(Vector3(0, .3 + k * .28, .1), Vector3(1.0, .05, .05), _hex(Palette.WOOD.lerp(Palette.CREAM, .3)), Art.SATIN))
	for x in [-26.2, -24.9, -23.6]:
		_flat("Wall bars", bars, Vector3(x, 0, 22.62), 0.0)
	_bench(Vector3(-16.6, 0, 22.95), 0.0, 3.0)
	var tints := [Palette.BLUE, Palette.CORAL, Palette.SUN, Palette.accent("meadow", 1)]
	var n := 0
	for z in [30.0, 35.0, 40.0, 45.0, 50.0, 55.0]:
		_pennant(Vector3(-X + .02, 5.6, z), Vector2(1, 0), tints[n % 4])
		n += 1
	for z in [32.0, 37.0, 42.0, 47.0]:
		_pennant(Vector3(-13.62, 5.6, z), Vector2(-1, 0), tints[n % 4])
		n += 1
	_flat("Scoreboard", _mesh("scoreboard", func() -> void:
		art.bx(Vector3(0, 0, .04), Vector3(3.2, 1.3, .08), _hex(Palette.IRON), Art.SATIN)
		for side in [-1.0, 1.0]:
			art.bx(Vector3(side * .9, .1, .085), Vector3(1.0, .7, .01), _hex(Palette.INK))
			art.bx(Vector3(side * .9, -.45, .085), Vector3(1.0, .14, .01), _hex(Palette.BLUE if side < 0 else Palette.CORAL))
			for k in 3:
				art.bx(Vector3(side * .9 - .3 + k * .3, .1, .092), Vector3(.2, .4, .006), _hex(Palette.SUN))), Vector3(-20.5, 5.6, NORTH - .02), PI)
	# Pool hall: pennants, life rings on the walls, a bench and plants on the deck.
	n = 0
	for z in [46.5, 49.0, 55.0, 57.5]:
		_pennant(Vector3(-13.38, 5.6, z), Vector2(1, 0), [Palette.accent("sky", 1), Palette.INK_SOFT, Palette.SUN][n % 3])
		n += 1
	var ring := _mesh("life ring", func() -> void:
		art.ring(Vector3(0, 0, .06), Vector3(.8, .12, .8), _hex(Palette.CORAL), Art.SATIN, Vector3(PI / 2, 0, 0), .55, 12)
		for k in 4:
			var a := PI / 4 + k * PI / 2
			art.bx(Vector3(cos(a) * .3, sin(a) * .3, .06), Vector3(.14, .22, .14), _hex(Palette.TRIM), Art.SATIN, Vector3(0, 0, a - PI / 2)))
	_flat("Life ring", ring, Vector3(-1.0, 2.0, 44.07), 0.0)
	_flat("Life ring", ring, Vector3(-13.38, 2.0, 47.6), PI / 2)
	_bench(Vector3(-12.95, .08, 56.3), PI / 2, 3.0)
	_plant(Vector3(-12.8, .08, 59.55), 1.3)
	_plant(Vector3(26.75, .08, 44.7), 1.3)
	_plant(Vector3(-2.3, .08, 44.75), 1.1)

# ------------------------------------------------------------------------------- pieces

## A chunky potted plant `h` metres high (as the library's), one mesh per height; stops the player.
func _plant(at: Vector3, h: float) -> void:
	_flat("Potted plant", _mesh("plant %.1f" % h, func() -> void:
		art.cyl(Vector3(0, .22, 0), Vector3(.52, .44, .52), _hex(terracotta), Art.SATIN, Vector3.ZERO, 10, .8)
		art.cyl(Vector3(0, .45, 0), Vector3(.56, .06, .56), _hex(terracotta.lerp(Palette.CREAM, .2)), Art.SATIN, Vector3.ZERO, 10)
		art.cyl(Vector3(0, .45 + (h - .5) * .3, 0), Vector3(.05, (h - .5) * .6, .05), _hex(Palette.WOOD_DARK), Art.MATTE, Vector3.ZERO, 6)
		for k in 5:
			var a := TAU * k / 5.0
			var r := .19 if k % 2 == 0 else .13
			art.ball(Vector3(sin(a) * r, h - .25 + (k % 3) * .08, cos(a) * r), Vector3(.36, .3, .36), _hex(Palette.LEAF_DARK if k % 2 else Palette.GREEN), Art.SATIN, Vector3.ZERO, 6)
		art.ball(Vector3(0, h - .06, 0), Vector3(.38, .32, .38), _hex(Palette.LEAF), Art.SATIN, Vector3.ZERO, 6)), at, at.x + at.z, Vector3(.56, h, .56))
	_count("plants")

## A floor lamp with a pale shade (drawn only: no light), as the library's.
func _floor_lamp(at: Vector3) -> void:
	_flat("Floor lamp", _mesh("floor lamp", func() -> void:
		art.cyl(Vector3(0, .03, 0), Vector3(.42, .06, .42), _hex(Palette.WOOD_DARK), Art.SATIN, Vector3.ZERO, 10)
		art.cyl(Vector3(0, .8, 0), Vector3(.06, 1.5, .06), _hex(Palette.WOOD), Art.SATIN, Vector3.ZERO, 6)
		art.cyl(Vector3(0, 1.62, 0), Vector3(.5, .36, .5), _hex(Palette.CREAM), Art.MATTE, Vector3.ZERO, 10, .62)), at, 0.0, Vector3(.44, 1.8, .44))
	_count("floor lamps")

## A ceiling lamp on a cable, hung from `at` (drawn only: the rooms' light is baked).
func _pendant(at: Vector3) -> void:
	_flat("Ceiling lamp", _mesh("ceiling lamp", func() -> void:
		art.bx(Vector3(0, -.65, 0), Vector3(.03, 1.3, .03), _hex(Palette.IRON))
		art.cyl(Vector3(0, -1.4, 0), Vector3(.8, .26, .8), _hex(Palette.CREAM), Art.MATTE, Vector3.ZERO, 10, .45)
		art.cyl(Vector3(0, -1.535, 0), Vector3(.6, .02, .6), _hex(Palette.CREAM.lerp(Palette.SUN, .35)), Art.MATTE, Vector3.ZERO, 10)), at)
	_count("ceiling lamps")

## A string of flags from `a` to `b`, the flags toward the room on the left of a -> b.
func _bunting(a: Vector3, b: Vector3) -> void:
	var length := a.distance_to(b)
	var count := int(length / .6)
	var dir := (b - a).normalized()
	var tints := [Palette.accent("rose", 1), Palette.SUN, Palette.accent("sky", 1), Palette.LEAF, Palette.CORAL]
	var sag := .3
	_flat("Bunting", _mesh("bunting %.1f" % length, func() -> void:
		for k in count:
			var t := float(k) / count
			var t2 := float(k + 1) / count
			var y := -sag * 4.0 * t * (1.0 - t)
			var y2 := -sag * 4.0 * t2 * (1.0 - t2)
			var x := (t - .5) * length + length / count * .5
			art.bx(Vector3(x, (y + y2) * .5, 0), Vector3(length / count + .01, .014, .014), _hex(Palette.WOOD_DARK), Art.MATTE, Vector3(0, 0, atan2(y2 - y, length / count)))
			art.prism(Vector3(x, (y + y2) * .5 - .17, 0), Vector3(.34, .32, .012), _hex(tints[k % tints.size()]), Art.MATTE, Vector3(0, 0, PI))), (a + b) * .5, atan2(-dir.z, dir.x))
	_count("bunting strings")

## A striped rug `size` (x, z); `along` runs the stripes along its length.
func _rug(title: String, at: Vector3, size: Vector2, tints: Array, along: bool) -> void:
	_flat(title, _mesh("rug %s %s %s" % [size, _hex(tints[0]), along], func() -> void:
		art.bx(Vector3(0, .008, 0), Vector3(size.x, .016, size.y), _hex(tints[0]))
		var run: float = size.x if along else size.y
		var stripes := maxi(3, int(run / .8) | 1)
		for k in stripes:
			var p := -run * .5 + run * (k + .5) / stripes
			var long := Vector3(run / stripes * .55, .006, size.y - .3) if along else Vector3(size.x - .3, .006, run / stripes * .55)
			art.bx(Vector3(p, .018, 0) if along else Vector3(0, .018, p), long, _hex(tints[1 + k % 2]))), at)
	_count("rugs")

func _round_rug(at: Vector3, across: float, tints: Array) -> void:
	_flat("Round rug", _mesh("round rug %.1f %s" % [across, _hex(tints[0])], func() -> void:
		art.cyl(Vector3(0, .007, 0), Vector3(across, .014, across), _hex(tints[0]), Art.MATTE, Vector3.ZERO, 26)
		art.cyl(Vector3(0, .016, 0), Vector3(across * .86, .006, across * .86), _hex(tints[1]), Art.MATTE, Vector3.ZERO, 26)
		art.cyl(Vector3(0, .021, 0), Vector3(across * .5, .006, across * .5), _hex(tints[0]), Art.MATTE, Vector3.ZERO, 20)
		art.cyl(Vector3(0, .026, 0), Vector3(across * .26, .006, across * .26), _hex(tints[2]), Art.MATTE, Vector3.ZERO, 16)), at)
	_count("rugs")

## A plain bench (no word): a seat on two legs, `length` long.
func _bench(at: Vector3, yaw: float, length: float) -> void:
	_flat("Wall bench", _mesh("bench %.1f" % length, func() -> void:
		art.bx(Vector3(0, .43, 0), Vector3(length, .08, .42), _hex(Palette.WOOD), Art.SATIN)
		for side in [-1.0, 1.0]:
			art.bx(Vector3(side * (length * .5 - .25), .2, 0), Vector3(.1, .4, .38), _hex(Palette.IRON), Art.SATIN)), at, yaw, Vector3(length, .5, .42))

## A low open shelf with coloured boxes and books, its back to the wall, facing `facing`.
func _low_shelf(at: Vector3, facing: Vector2) -> void:
	_flat("Low shelf", _mesh("low shelf", func() -> void:
		art.bx(Vector3(0, .5, -.19), Vector3(3.0, 1.0, .04), _hex(Palette.WOOD_DARK), Art.SATIN)
		for y in [.03, .5, .97]:
			art.bx(Vector3(0, y, 0), Vector3(3.0, .06, .42), _hex(Palette.WOOD), Art.SATIN)
		for x in [-1.47, -.5, .5, 1.47]:
			art.bx(Vector3(x, .5, 0), Vector3(.06, 1.0, .42), _hex(Palette.WOOD), Art.SATIN)
		var boxes := [Palette.CORAL, Palette.SUN, Palette.BLUE, Palette.LEAF, Palette.accent("rose", 1), Palette.INK_SOFT]
		for k in 6:
			art.bx(Vector3(-.98 + (k % 3) * .98, .23 + (k / 3) * .47, .04), Vector3(.7, .3, .3), _hex(boxes[k]), Art.SATIN)), at, atan2(facing.x, facing.y), Vector3(3.0, 1.0, .45))

## A felt pennant on the wall (halls): a band with a pointed end, hung high.
func _pennant(at: Vector3, facing: Vector2, colour: Color) -> void:
	_flat("Pennant", _mesh("pennant " + _hex(colour), func() -> void:
		art.bx(Vector3(0, .62, .02), Vector3(1.3, .08, .05), _hex(Palette.WOOD), Art.SATIN)
		art.bx(Vector3(0, 0, .012), Vector3(1.1, 1.2, .012), _hex(colour))
		art.prism(Vector3(0, -.9, .012), Vector3(1.1, .6, .012), _hex(colour), Art.MATTE, Vector3(0, 0, PI))
		art.cyl(Vector3(0, .05, .022), Vector3(.5, .008, .5), _hex(Palette.TRIM), Art.MATTE, Vector3(PI / 2, 0, 0), 5)), at, atan2(facing.x, facing.y))
	_count("pennants")

func _clock() -> ArrayMesh:
	return _mesh("wall clock", func() -> void:
		art.cyl(Vector3(0, 0, .03), Vector3(.8, .06, .8), _hex(Palette.WOOD), Art.SATIN, Vector3(PI / 2, 0, 0), 16)
		art.cyl(Vector3(0, 0, .062), Vector3(.68, .006, .68), _hex(Palette.TRIM), Art.MATTE, Vector3(PI / 2, 0, 0), 16)
		art.bx(Vector3(.07, .07, .07), Vector3(.05, .26, .008), _hex(Palette.INK), Art.MATTE, Vector3(0, 0, -PI / 4))
		art.bx(Vector3(0, .13, .07), Vector3(.035, .3, .008), _hex(Palette.INK)))

## A notice board or framed picture flat on a wall, its face toward `facing`. Kinds: notice,
## hills, boat, shapes, fruit, notes (pictures only: nothing to translate).
func _wall_piece(kind: String, at: Vector3, facing: Vector2) -> void:
	var mesh := _mesh("wall " + kind, _draw_wall_piece.bind(kind))
	_flat(kind.capitalize() + (" board" if kind == "notice" else " picture"), mesh, at, atan2(facing.x, facing.y))
	_count("wall pieces")

func _draw_wall_piece(kind: String) -> void:
	if kind == "notice":
		art.bx(Vector3(0, 0, .02), Vector3(2.0, 1.2, .04), _hex(Palette.WOOD), Art.SATIN)
		art.bx(Vector3(0, 0, .044), Vector3(1.84, 1.04, .008), _hex(Palette.STONE.lerp(Palette.WOOD, .35)))
		var notes := [Palette.TRIM, Palette.SKY, Palette.PIG, Palette.MINT, Palette.SUN.lerp(Palette.CREAM, .4), Palette.TRIM, Palette.CORAL_LIGHT]
		for k in notes.size():
			var c := Vector3(-.68 + (k % 4) * .45, .22 - (k / 4) * .46 + .04 * (k % 2), .052)
			art.bx(c, Vector3(.34, .4 - .08 * (k % 3), .006), _hex(notes[k]), Art.MATTE, Vector3(0, 0, .06 * (k % 3 - 1)))
			art.cyl(c + Vector3(0, .15 - .04 * (k % 3), .006), Vector3(.05, .012, .05), _hex(Palette.CORAL if k % 2 else Palette.BLUE), Art.SATIN, Vector3(PI / 2, 0, 0), 6)
		return
	art.bx(Vector3(0, 0, .02), Vector3(1.3, 1.0, .04), _hex(Palette.WOOD), Art.SATIN)
	art.bx(Vector3(0, 0, .044), Vector3(1.14, .84, .008), _hex(Palette.TRIM))
	match kind:
		"hills":
			art.bx(Vector3(0, .06, .05), Vector3(1.0, .58, .006), _hex(Palette.SKY))
			art.cyl(Vector3(.28, .16, .056), Vector3(.22, .006, .22), _hex(Palette.SUN), Art.MATTE, Vector3(PI / 2, 0, 0), 10)
			art.prism(Vector3(-.2, -.1, .056), Vector3(.7, .4, .006), _hex(Palette.LEAF_DARK))
			art.prism(Vector3(.2, -.14, .06), Vector3(.6, .3, .006), _hex(Palette.LEAF))
			art.bx(Vector3(0, -.29, .058), Vector3(1.0, .12, .008), _hex(Palette.GREEN))
		"boat":
			art.bx(Vector3(0, .1, .05), Vector3(1.0, .5, .006), _hex(Palette.SKY))
			art.bx(Vector3(0, -.25, .05), Vector3(1.0, .2, .006), _hex(Palette.BLUE_LIGHT))
			art.prism(Vector3(0, -.14, .058), Vector3(.5, .14, .006), _hex(Palette.CORAL), Art.MATTE, Vector3(0, 0, PI))
			art.prism(Vector3(.04, .12, .058), Vector3(.3, .36, .006), _hex(Palette.TRIM))
			art.bx(Vector3(-.12, .08, .058), Vector3(.02, .44, .006), _hex(Palette.WOOD_DARK))
		"shapes":
			art.bx(Vector3(-.3, .1, .05), Vector3(.34, .34, .006), _hex(Palette.CORAL))
			art.cyl(Vector3(.2, .12, .05), Vector3(.38, .006, .38), _hex(Palette.BLUE), Art.MATTE, Vector3(PI / 2, 0, 0), 12)
			art.prism(Vector3(-.05, -.2, .05), Vector3(.4, .3, .006), _hex(Palette.SUN))
		"fruit":
			art.bx(Vector3(0, 0, .05), Vector3(1.0, .7, .006), _hex(Palette.CREAM_DEEP))
			art.cyl(Vector3(-.24, -.04, .056), Vector3(.36, .006, .36), _hex(Palette.CORAL), Art.MATTE, Vector3(PI / 2, 0, 0), 12)
			art.bx(Vector3(-.2, .17, .058), Vector3(.14, .06, .006), _hex(Palette.LEAF_DARK), Art.MATTE, Vector3(0, 0, .5))
			art.cyl(Vector3(.24, -.06, .056), Vector3(.34, .006, .34), _hex(Palette.TERM), Art.MATTE, Vector3(PI / 2, 0, 0), 12)
			art.cyl(Vector3(.24, -.06, .06), Vector3(.05, .006, .05), _hex(Palette.LEAF_DARK), Art.MATTE, Vector3(PI / 2, 0, 0), 6)
		"notes":
			art.bx(Vector3(0, 0, .05), Vector3(1.0, .7, .006), _hex(Palette.CREAM))
			for k in 5:
				art.bx(Vector3(0, -.16 + k * .08, .056), Vector3(.9, .012, .004), _hex(Palette.INK))
			for k in 4:
				var c := Vector3(-.3 + k * .2, -.16 + [.0, .12, .04, .2][k], .06)
				art.cyl(c, Vector3(.1, .006, .08), _hex(Palette.INK), Art.MATTE, Vector3(PI / 2, 0, .4), 8)
				art.bx(c + Vector3(.04, .14, 0), Vector3(.014, .28, .004), _hex(Palette.INK))

# ------------------------------------------------------------------------------- helpers

func _hex(colour: Color) -> String:
	return colour.to_html(false)

func _count(key: String) -> void:
	counts[key] = counts.get(key, 0) + 1

## A mesh-kit mesh made once and shared by every copy.
func _mesh(key: String, draw: Callable) -> ArrayMesh:
	if not meshes.has(key):
		art.begin()
		draw.call()
		meshes[key] = art.finish("School " + key)
	return meshes[key]

## A mesh under "Interior finish" at `at`, turned `yaw`; `block` (width, height, depth) adds a body
## that stops only the player, as the library's plants and lamps have.
func _flat(title: String, mesh: Mesh, at: Vector3, yaw := 0.0, block := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = mesh
	room.add_child(node, true)
	node.position = at
	node.rotation.y = yaw
	if block != Vector3.ZERO:
		var body := StaticBody3D.new()
		body.name = "Blocker"
		body.collision_layer = FIGURE_LAYER
		body.collision_mask = 0
		var shape := CollisionShape3D.new()
		var cube := BoxShape3D.new()
		cube.size = block
		shape.shape = cube
		shape.position = Vector3(0, block.y * .5, 0)
		body.add_child(shape)
		node.add_child(body)
	return node

## A plain box (Main's box(), no collision) from x/y/z ranges.
func _box(title: String, xs: Vector2, ys: Vector2, zs: Vector2, colour: Color) -> Node3D:
	var size := Vector3(absf(xs.y - xs.x), absf(ys.y - ys.x), absf(zs.y - zs.x))
	var part: Node3D = game.box(title, Vector3.ZERO, size, colour, "", false)
	part.reparent(room, false)
	part.position = Vector3((xs.x + xs.y) * .5, (ys.x + ys.y) * .5, (zs.x + zs.y) * .5)
	_count("boxes")
	return part
