extends RefCounted
## The warehouse redrawn inside and its walls outside (23 Dec 2026, docs/evidence/civic-redraw-20261223):
## warm walls over panelled lower walls, wooden roof beams and posts, blue roller doors, a slab floor in
## one draw, a wooden reception desk with a parcel mark, a leafy plant. Step `warehouse_redraw` of
## warehouse.gd; tools: civic_kit.gd. The yellow lines, racks, belts, posters and Stack & Pack are untouched.
const Civic := preload("res://scripts/buildings/civic_kit.gd")
const Palette := preload("res://scripts/core/game_palette.gd")
const FLOOR := .15

var k
var wood := Civic.mix(Palette.WOOD, Palette.CREAM, .2)
var wood_light := Civic.mix(Palette.WOOD, Palette.CREAM, .45)
var wood_deep := Civic.mix(Palette.WOOD, Palette.BROWN, .3)
var cream := Civic.mix(Palette.TRIM, Palette.WALL_CREAM, .3)
var blue := Civic.mix(Palette.accent("sky", 1), Palette.accent("teal", 1), .3)
var blue_light := Civic.mix(Palette.accent("sky", 0), Palette.STONE, .25)
var navy := Civic.mix(Palette.COBALT_DEEP, Palette.INK, .35)

func build(town: Node3D, game) -> void:
	k = Civic.new(town, game, ["Warehouse"], "Warehouse redraw")
	var hall := Color(cream).lerp(Palette.WALL_CREAM, .5)
	k.cut([
		[-58.0, .1, 221.0, -28.0, .2, 235.2, ["9c9f9d", "d6cfc2"]],
		[-58.0, .1, 221.0, -28.0, 1.5, 235.2, ["7e8d9b", "f7cf3f"]],
		[-56.3, 1.2, 230.5, -52.7, 1.35, 231.8, ["c9b79c"]],
	])
	k.paint([
		[[-51.5, 1.4, 220.7, -27.8, 8.1, 235.4], {"dff3f4": hall, "d2d6da": hall.lerp(Palette.WOOD, .16), "5b6670": Color(wood), "7b8591": Color(wood_deep)}],
		[[-50.3, .3, 220.7, -41.3, 4.3, 221.15], {"949da5": Color(blue).lerp(Palette.INK_SOFT, .22)}],
	])
	var outside := Palette.TRIM.lerp(Palette.WALL_CREAM, .35)
	k.paint([[[-51.5, -.3, 220.6, -27.8, 8.9, 235.5], {"a9b1ba": outside.lerp(Palette.WOOD, .2)}]])
	for title in ["Hall wainscot", "Hall safety line"]:
		k.bare(k.parts[0].get_node("Architecture/" + title))
	for node in k.parts[0].get_node("Architecture").get_children():
		if not node is Node3D: continue
		var at: Vector3 = k.to_town(node).origin
		if (at.x < -50.7 or at.x > -28.6) and absf(at.y - 4.07) < .1 and (absf(at.z - 225.8) < .1 or absf(at.z - 230.4) < .1):
			k.tint(node, Color(wood))
		elif String(node.name).begins_with("Roof truss chord"):
			k.tint(node, Color(wood))
		elif String(node.name).begins_with("Roll-up door") and node.has_meta("word_key") or String(node.name) in ["Roll-up door A", "Roll-up door B"]:
			k.tint(node, Color(blue))
		elif String(node.name).begins_with("Hall lining"):
			k.tint(node, hall)
		elif String(node.name).begins_with("Hall divider wall"):
			k.tint(node, Color(blue).lerp(Palette.STONE, .25))
		elif node.get_child_count() > 0:
			k.recolour(node, {"c3c9cf": outside})
	_floors()
	_walls()
	_reception()
	_work_table()
	k.done()

func _floors() -> void:
	var slab := Palette.STONE.lerp(Palette.TRIM, .3).lerp(Palette.WOOD, .08)
	k.tiles("Hall floor", [[-51.0, 221.1, -28.3, 235.0]], FLOOR + .004, 2.4, slab, slab.lerp(Palette.BROWN, .22))
	var tile := Palette.SANDY_PAVING.lerp(Palette.TRIM, .3)
	k.tiles("Reception floor", [[-57.7, 221.1, -51.3, 235.0]], FLOOR + .004, .9, tile, Palette.STONE.lerp(tile, .4), Color(blue).lerp(Palette.STONE, .4), "corners")

func _walls() -> void:
	k.piece("Panelled lower walls", func() -> void:
		for run in [[Vector3(-39.65, FLOOR, 235.0), Vector2(0, -1), 22.6], [Vector3(-28.3, FLOOR, 228.05), Vector2(-1, 0), 13.8], [Vector3(-51.0, FLOOR, 222.3), Vector2(1, 0), 2.4], [Vector3(-51.0, FLOOR, 230.15), Vector2(1, 0), 9.7],
				[Vector3(-50.6, FLOOR, 221.1), Vector2(0, 1), .8], [Vector3(-45.8, FLOOR, 221.1), Vector2(0, 1), 1.2], [Vector3(-34.85, FLOOR, 221.1), Vector2(0, 1), 13.0]]:
			k.wall(run[0], run[1])
			k.panels(-run[2] * .5, run[2] * .5, 1.2, blue, blue_light, wood, 2.2)
		for run in [[Vector3(-54.5, FLOOR, 235.0), Vector2(0, -1), 6.4], [Vector3(-57.7, FLOOR, 222.45), Vector2(1, 0), 2.7], [Vector3(-57.7, FLOOR, 228.3), Vector2(1, 0), 3.0], [Vector3(-57.7, FLOOR, 233.9), Vector2(1, 0), 2.2],
				[Vector3(-57.0, FLOOR, 221.1), Vector2(0, 1), 1.4], [Vector3(-52.7, FLOOR, 221.1), Vector2(0, 1), 2.8], [Vector3(-51.3, FLOOR, 222.25), Vector2(-1, 0), 2.3], [Vector3(-51.3, FLOOR, 230.2), Vector2(-1, 0), 9.6]]:
			k.wall(run[0], run[1])
			k.panels(-run[2] * .5, run[2] * .5, 1.0, blue, blue_light, wood, 1.4)
		for z in [[223.2, 4.2], [232.65, 4.7]]:   # caps on the two low dividers
			k.wall(Vector3(-40.0, 1.37, z[0]), Vector2(1, 0))
			k.plain(Vector3.ZERO, Vector3(z[1], .06, .28), wood))

## Three blue panels between posts, the middle one with a parcel tied with string.
func _reception() -> void:
	k.dress(k.parts[0].get_node("Reception/Reception desk"), func() -> void:
		k.wall(Vector3(-54.5, FLOOR, 230.78), Vector2(0, -1))
		k.desk(-1.6, 1.6, 1.15, .9, wood, blue, wood_light, wood_deep, 3)
		k.raised(Vector3(0, .56, .03), .52, .42, .05, Civic.mix(Palette.WOOD, Palette.CREAM, .55))
		k.face(Vector3(0, .56, .083), .07, .4, wood_deep)
		k.face(Vector3(0, .56, .085), .5, .06, wood_deep))
	# Pot and leaves are two word objects: the whole plant is drawn once, the ball under it goes.
	k.bare(k.parts[0].get_node("Reception/Plant leaves"))
	k.dress(k.parts[0].get_node("Reception/Plant pot"), func() -> void: k.plant(Vector3(-57.25, FLOOR, 230.0), 1.75, cream, wood_deep))
	k.recolour(k.parts[0].get_node("Reception/Receptionist chair"), {"3a3f47": Color(navy), "7b8591": Color(wood_deep)})

func _work_table() -> void:
	k.recolour(k.parts[0].get_node("Hall/Work table"), {"c9b48f": Color(wood_light), "6b7580": Color(wood_deep)})
