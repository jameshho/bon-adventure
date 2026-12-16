extends RefCounted
## Finishing kit for rooms and outside walls (15 Dec 2026; docs/guides/TOWN_DESIGN_BRIEF.md
## "Restaurant, barn and airport finish", docs/evidence/interiors-restaurants-barn-airport-20261215/).
## Used by one step each in restaurants.gd, burger.gd, taqueria.gd, barn.gd and airport.gd, which
## load this file only in a bake. The technique is the school's (scripts/buildings/school_interior.gd):
## every piece is one mesh from the mesh kit (supermarket_products.gd) shared by its copies, flat
## pieces have no collision and standing ones stop only the player (figure layer). Decoration only:
## no word keys, no pick areas, no lights, no lettering.
##   var kit := preload("res://scripts/buildings/room_finish.gd").new(town, game, part, "Room finish")
##   kit.plant(Vector3(x, floor, z), 1.2)        # positions are TOWN coordinates (+X west, +Z north)
##   kit.picture("hills", Vector3(x, y, wall_z), Vector2(0, 1))   # facing = the wall's normal (x, z)
## Outside pieces (window, door, wall lamp, downpipe, vent) follow the exterior pass's single
## style (BUILDING_DESIGN_BLUEPRINT.md "Exterior pass"): shared window and door components,
## Palette colours, nothing stacked.
const Palette := preload("res://scripts/core/game_palette.gd")
const Art := preload("res://scripts/buildings/supermarket_products.gd")
const FIGURE_LAYER: int = preload("res://scripts/characters/house_characters.gd").FIGURE_LAYER
const WINDOW := preload("res://scenes/props/window.tscn")
const DOOR := preload("res://scenes/props/door.tscn")
## Floor finishes stay out of the shell and light bake (as the school's): baked piece by piece a
## large floor can come out half baked and half lit.
const FLOOR_GROUP := "room_floor_finish"

var game
var town: Node3D
var root: Node3D
var art
var label := ""
var meshes := {}
var counts := {}

var terracotta := Palette.WOOD.lerp(Palette.CORAL, .35)

## `part` is the unit's part node the pieces are saved under; `title` names their holder, whose
## own space is the town's.
func _init(loaded_town: Node3D, main, part: Node3D, title: String) -> void:
	town = loaded_town
	game = main
	art = Art.new()
	label = String(part.name)
	root = Node3D.new()
	root.name = title
	part.add_child(root)
	root.owner = town
	root.global_transform = town.global_transform

func report() -> String:
	return "%s: %s; %d shared meshes" % [root.name, counts, meshes.size()]

# ------------------------------------------------------------------------------- helpers

func hex(colour: Color) -> String:
	return colour.to_html(false)

func count(key: String) -> void:
	counts[key] = counts.get(key, 0) + 1

static func yaw_of(facing: Vector2) -> float:
	return atan2(facing.x, facing.y)

## A mesh-kit mesh made once and shared by every copy.
func mesh(key: String, draw: Callable) -> ArrayMesh:
	if not meshes.has(key):
		art.begin()
		draw.call()
		meshes[key] = art.finish("%s %s" % [label, key])
	return meshes[key]

## A mesh under the holder at `at` (town coordinates), turned `yaw`; `block` (width, height, depth)
## adds a body that stops only the player.
func flat(title: String, shape: Mesh, at: Vector3, yaw := 0.0, block := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = shape
	root.add_child(node, true)
	node.owner = town
	node.position = at
	node.rotation.y = yaw
	if block != Vector3.ZERO:
		var body := StaticBody3D.new()
		body.name = "Blocker"
		body.collision_layer = FIGURE_LAYER
		body.collision_mask = 0
		var shape_node := CollisionShape3D.new()
		var cube := BoxShape3D.new()
		cube.size = block
		shape_node.shape = cube
		shape_node.position = Vector3(0, block.y * .5, 0)
		body.add_child(shape_node)
		node.add_child(body)
		body.owner = town
		shape_node.owner = town
	return node

# ------------------------------------------------------------------------------- floors and walls

## A floor finish laid on the floor at height `y`: `draw` adds slabs with slab() and checker()
## in town x/z; one mesh, no shadow, kept out of the bake (FLOOR_GROUP).
func floor_finish(title: String, y: float, draw: Callable) -> MeshInstance3D:
	art.begin()
	_floor_y = y
	draw.call()
	var node := flat(title, art.finish("%s %s" % [label, title.to_lower()]), Vector3.ZERO)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group(FLOOR_GROUP, true)
	count("floor finishes")
	return node

var _floor_y := 0.0

## A layer `thick` high lying on the floor (inside floor_finish()), `lift` above it.
func slab(x0: float, x1: float, z0: float, z1: float, colour: Color, thick := .006, lift := 0.0) -> void:
	art.bx(Vector3((x0 + x1) * .5, _floor_y + lift + thick * .5, (z0 + z1) * .5), Vector3(absf(x1 - x0), thick, absf(z1 - z0)), hex(colour))

## Every other tile of a cols x rows board over x0..x1, z0..z1 (inside floor_finish()).
func checker(x0: float, x1: float, z0: float, z1: float, cols: int, rows: int, colour: Color, lift := .006) -> void:
	var w := (x1 - x0) / cols
	var d := (z1 - z0) / rows
	for i in cols:
		for j in rows:
			if (i + j) % 2 == 0:
				slab(x0 + i * w, x0 + (i + 1) * w, z0 + j * d, z0 + (j + 1) * d, colour, .004, lift)

## A wall band (wainscot) from `a` to `b` along a wall face (town x/z at the face; a.y = its
## bottom), `high` tall, looking toward `facing`: the band, upright joints every `joint` (0 = none),
## an accent row near the top and a cap rail. One mesh per run.
func band(title: String, a: Vector3, b: Vector3, facing: Vector2, high: float, colour: Color, accent = null, rail = null, joint := 0.0) -> void:
	var length := Vector2(b.x - a.x, b.z - a.z).length()
	if length < .05:
		return
	var yaw := yaw_of(facing)
	# The mesh runs along its local X; put its start at whichever end has local x 0.
	var along := Vector3(cos(yaw), 0, -sin(yaw))
	var start := a if (b - a).dot(along) > 0.0 else b
	var key := "band %.2f %.2f %s %s %s %.2f" % [length, high, hex(colour), accent, rail, joint]
	flat(title, mesh(key, func() -> void:
		art.bx(Vector3(length * .5, high * .5, .01), Vector3(length, high, .02), hex(colour))
		if joint > 0.0:
			var x := joint
			while x < length - .05:
				art.bx(Vector3(x, high * .5, .021), Vector3(.012, high, .004), hex(colour.lerp(Palette.STONE, .45)))
				x += joint
		if accent != null:
			art.bx(Vector3(length * .5, high - .2, .022), Vector3(length, .12, .006), hex(accent))
		if rail != null:
			art.bx(Vector3(length * .5, high + .03, .022), Vector3(length, .06, .045), hex(rail), Art.SATIN)), start, yaw)
	count("wall bands")

# ------------------------------------------------------------------------------- warmth

## A chunky potted plant `h` high; stops the player.
func plant(at: Vector3, h := 1.2, pot = null) -> void:
	var pot_colour: Color = terracotta if pot == null else pot
	flat("Potted plant", mesh("plant %.1f %s" % [h, hex(pot_colour)], func() -> void:
		art.cyl(Vector3(0, .22, 0), Vector3(.52, .44, .52), hex(pot_colour), Art.SATIN, Vector3.ZERO, 10, .8)
		art.cyl(Vector3(0, .45, 0), Vector3(.56, .06, .56), hex(pot_colour.lerp(Palette.CREAM, .2)), Art.SATIN, Vector3.ZERO, 10)
		art.cyl(Vector3(0, .45 + (h - .5) * .3, 0), Vector3(.05, (h - .5) * .6, .05), hex(Palette.WOOD_DARK), Art.MATTE, Vector3.ZERO, 6)
		for k in 5:
			var a := TAU * k / 5.0
			var r := .19 if k % 2 == 0 else .13
			art.ball(Vector3(sin(a) * r, h - .25 + (k % 3) * .08, cos(a) * r), Vector3(.36, .3, .36), hex(Palette.LEAF_DARK if k % 2 else Palette.GREEN), Art.SATIN, Vector3.ZERO, 6)
		art.ball(Vector3(0, h - .06, 0), Vector3(.38, .32, .38), hex(Palette.LEAF), Art.SATIN, Vector3.ZERO, 6)), at, at.x + at.z, Vector3(.56, h, .56))
	count("plants")

## A ceiling lamp hung `drop` below `at` (drawn only: the rooms' light is baked): a wide shade in
## `shade` with a warm disc under it.
func pendant(at: Vector3, drop := 1.3, shade := Palette.CREAM, across := .8) -> void:
	flat("Ceiling lamp", mesh("pendant %.2f %s %.2f" % [drop, hex(shade), across], func() -> void:
		art.bx(Vector3(0, -drop * .5, 0), Vector3(.03, drop, .03), hex(Palette.IRON))
		art.cyl(Vector3(0, -drop - .1, 0), Vector3(across, .26, across), hex(shade), Art.SATIN, Vector3.ZERO, 10, .45)
		art.cyl(Vector3(0, -drop - .235, 0), Vector3(across * .75, .02, across * .75), hex(Palette.CREAM.lerp(Palette.SUN, .35)), Art.MATTE, Vector3.ZERO, 10)), at)
	count("ceiling lamps")

## A striped rug `size` (x, z) with a border; `along` runs the stripes along x.
func rug(title: String, at: Vector3, size: Vector2, tints: Array, along := true) -> void:
	flat(title, mesh("rug %s %s %s" % [size, hex(tints[0]), along], func() -> void:
		art.bx(Vector3(0, .008, 0), Vector3(size.x, .016, size.y), hex(tints[0]))
		var run: float = size.x if along else size.y
		var stripes := maxi(3, int(run / .8) | 1)
		for k in stripes:
			var p := -run * .5 + run * (k + .5) / stripes
			var long := Vector3(run / stripes * .55, .006, size.y - .3) if along else Vector3(size.x - .3, .006, run / stripes * .55)
			art.bx(Vector3(p, .018, 0) if along else Vector3(0, .018, p), long, hex(tints[1 + k % 2]))), at)
	count("rugs")

## A plain carpet `size` (x, z) with a contrasting border line.
func carpet(title: String, at: Vector3, size: Vector2, colour: Color, line: Color) -> void:
	flat(title, mesh("carpet %s %s" % [size, hex(colour)], func() -> void:
		art.bx(Vector3(0, .007, 0), Vector3(size.x, .014, size.y), hex(colour))
		for side in [-1.0, 1.0]:
			art.bx(Vector3(0, .016, side * (size.y * .5 - .18)), Vector3(size.x - .24, .005, .08), hex(line))
			art.bx(Vector3(side * (size.x * .5 - .18), .016, 0), Vector3(.08, .005, size.y - .24), hex(line))), at)
	count("rugs")

## A string of flags from `a` to `b`, hanging `sag` low in the middle.
func bunting(a: Vector3, b: Vector3, tints: Array, sag := .3) -> void:
	var length := a.distance_to(b)
	var flags := int(length / .6)
	var dir := (b - a).normalized()
	flat("Bunting", mesh("bunting %.1f %s" % [length, hex(tints[0])], func() -> void:
		for k in flags:
			var t := float(k) / flags
			var t2 := float(k + 1) / flags
			var y := -sag * 4.0 * t * (1.0 - t)
			var y2 := -sag * 4.0 * t2 * (1.0 - t2)
			var x := (t - .5) * length + length / flags * .5
			art.bx(Vector3(x, (y + y2) * .5, 0), Vector3(length / flags + .01, .014, .014), hex(Palette.WOOD_DARK), Art.MATTE, Vector3(0, 0, atan2(y2 - y, length / flags)))
			art.prism(Vector3(x, (y + y2) * .5 - .17, 0), Vector3(.34, .32, .012), hex(tints[k % tints.size()]), Art.MATTE, Vector3(0, 0, PI))), (a + b) * .5, atan2(-dir.z, dir.x))
	count("bunting strings")

func clock(at: Vector3, facing: Vector2, rim := Palette.WOOD, across := .8) -> void:
	flat("Wall clock", mesh("clock %s %.1f" % [hex(rim), across], func() -> void:
		art.cyl(Vector3(0, 0, .03), Vector3(across, .06, across), hex(rim), Art.SATIN, Vector3(PI / 2, 0, 0), 16)
		art.cyl(Vector3(0, 0, .062), Vector3(across * .85, .006, across * .85), hex(Palette.TRIM), Art.MATTE, Vector3(PI / 2, 0, 0), 16)
		art.bx(Vector3(across * .09, across * .09, .07), Vector3(.05, across * .32, .008), hex(Palette.INK), Art.MATTE, Vector3(0, 0, -PI / 4))
		art.bx(Vector3(0, across * .16, .07), Vector3(.035, across * .38, .008), hex(Palette.INK))), at, yaw_of(facing))
	count("clocks")

## A framed picture flat on a wall, `size` wide and high, its face toward `facing`. Pictures only
## (nothing to translate). Kinds: hills, boat, fruit, pizza, burger, soda, plane, beach, peaks,
## city, herbs, horse, notice (a cork board with notes).
func picture(kind: String, at: Vector3, facing: Vector2, size := Vector2(1.3, 1.0), frame := Palette.WOOD) -> void:
	flat(kind.capitalize() + (" board" if kind == "notice" else " picture"), mesh("picture %s %s %s" % [kind, size, hex(frame)], _draw_picture.bind(kind, size, frame)), at, yaw_of(facing))
	count("pictures")

func _draw_picture(kind: String, size: Vector2, frame: Color) -> void:
	var w := size.x
	var h := size.y
	art.bx(Vector3(0, 0, .02), Vector3(w, h, .04), hex(frame), Art.SATIN)
	var iw := w - .16
	var ih := h - .16
	if kind == "notice":
		art.bx(Vector3(0, 0, .044), Vector3(iw, ih, .008), hex(Palette.STONE.lerp(Palette.WOOD, .35)))
		var notes := [Palette.TRIM, Palette.SKY, Palette.PIG, Palette.MINT, Palette.SUN.lerp(Palette.CREAM, .4), Palette.TRIM, Palette.CORAL_LIGHT]
		for k in notes.size():
			var c := Vector3(-iw * .37 + (k % 4) * iw * .245, ih * .21 - (k / 4) * ih * .44 + .04 * (k % 2), .052)
			art.bx(c, Vector3(iw * .18, ih * (.38 - .08 * (k % 3)), .006), hex(notes[k]), Art.MATTE, Vector3(0, 0, .06 * (k % 3 - 1)))
			art.cyl(c + Vector3(0, ih * .13, .006), Vector3(.05, .012, .05), hex(Palette.CORAL if k % 2 else Palette.BLUE), Art.SATIN, Vector3(PI / 2, 0, 0), 6)
		return
	art.bx(Vector3(0, 0, .044), Vector3(iw, ih, .008), hex(Palette.TRIM))
	var pw := iw - .12
	var ph := ih - .12
	var z := .05
	var disc := Vector3(PI / 2, 0, 0)
	match kind:
		"hills":
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.SKY))
			art.cyl(Vector3(pw * .28, ph * .22, z + .006), Vector3(ph * .3, .006, ph * .3), hex(Palette.SUN), Art.MATTE, disc, 10)
			art.prism(Vector3(-pw * .2, -ph * .18, z + .006), Vector3(pw * .7, ph * .55, .006), hex(Palette.LEAF_DARK))
			art.prism(Vector3(pw * .2, -ph * .25, z + .01), Vector3(pw * .6, ph * .42, .006), hex(Palette.LEAF))
			art.bx(Vector3(0, -ph * .42, z + .008), Vector3(pw, ph * .16, .008), hex(Palette.GREEN))
		"boat":
			art.bx(Vector3(0, ph * .14, z), Vector3(pw, ph * .72, .006), hex(Palette.SKY))
			art.bx(Vector3(0, -ph * .36, z), Vector3(pw, ph * .28, .006), hex(Palette.BLUE_LIGHT))
			art.prism(Vector3(0, -ph * .2, z + .008), Vector3(pw * .5, ph * .2, .006), hex(Palette.CORAL), Art.MATTE, Vector3(0, 0, PI))
			art.prism(Vector3(pw * .04, ph * .17, z + .008), Vector3(pw * .3, ph * .5, .006), hex(Palette.TRIM))
			art.bx(Vector3(-pw * .12, ph * .12, z + .008), Vector3(.02, ph * .62, .006), hex(Palette.WOOD_DARK))
		"fruit":
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.CREAM_DEEP))
			art.cyl(Vector3(-pw * .24, -ph * .06, z + .006), Vector3(ph * .5, .006, ph * .5), hex(Palette.CORAL), Art.MATTE, disc, 12)
			art.bx(Vector3(-pw * .2, ph * .24, z + .008), Vector3(.14, .06, .006), hex(Palette.LEAF_DARK), Art.MATTE, Vector3(0, 0, .5))
			art.cyl(Vector3(pw * .24, -ph * .08, z + .006), Vector3(ph * .48, .006, ph * .48), hex(Palette.TERM), Art.MATTE, disc, 12)
			art.cyl(Vector3(pw * .24, -ph * .08, z + .01), Vector3(.05, .006, .05), hex(Palette.LEAF_DARK), Art.MATTE, disc, 6)
		"pizza":
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.accent("meadow", 2)))
			art.cyl(Vector3(0, 0, z + .006), Vector3(ph * .82, .006, ph * .82), hex(Palette.WOOD.lerp(Palette.SUN, .45)), Art.MATTE, disc, 16)
			art.cyl(Vector3(0, 0, z + .01), Vector3(ph * .68, .006, ph * .68), hex(Palette.SUN.lerp(Palette.CREAM, .35)), Art.MATTE, disc, 16)
			for k in 6:
				var a := TAU * k / 6.0 + .3
				art.cyl(Vector3(cos(a) * ph * .2, sin(a) * ph * .2, z + .014), Vector3(ph * .13, .006, ph * .13), hex(Palette.CORAL), Art.MATTE, disc, 8)
			art.cyl(Vector3(0, 0, z + .014), Vector3(ph * .1, .006, ph * .1), hex(Palette.LEAF_DARK), Art.MATTE, disc, 6)
		"burger":
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.SUN.lerp(Palette.CREAM, .45)))
			var bun := hex(Palette.WOOD.lerp(Palette.SUN, .35))
			art.cyl(Vector3(0, ph * .12, z + .006), Vector3(pw * .62, .006, ph * .5), bun, Art.MATTE, disc, 14)
			art.bx(Vector3(0, -ph * .02, z + .01), Vector3(pw * .68, ph * .09, .006), hex(Palette.LEAF_DARK))
			art.bx(Vector3(0, -ph * .1, z + .012), Vector3(pw * .64, ph * .1, .006), hex(Palette.WOOD_DARK))
			art.bx(Vector3(0, -ph * .17, z + .014), Vector3(pw * .66, ph * .05, .006), hex(Palette.SUN))
			art.bx(Vector3(0, -ph * .27, z + .01), Vector3(pw * .62, ph * .13, .006), bun)
		"soda":
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.accent("sky", 0)))
			art.bx(Vector3(0, -ph * .08, z + .006), Vector3(pw * .3, ph * .6, .006), hex(Palette.CORAL))
			art.bx(Vector3(0, -ph * .08, z + .01), Vector3(pw * .3, ph * .14, .006), hex(Palette.TRIM))
			art.bx(Vector3(0, ph * .24, z + .01), Vector3(pw * .34, ph * .05, .006), hex(Palette.TRIM))
			art.bx(Vector3(pw * .05, ph * .34, z + .012), Vector3(.03, ph * .2, .006), hex(Palette.SUN), Art.MATTE, Vector3(0, 0, -.25))
		"plane":
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.accent("sky", 0)))
			art.cyl(Vector3(-pw * .3, ph * .25, z + .006), Vector3(ph * .3, .006, ph * .22), hex(Palette.TRIM), Art.MATTE, disc, 10)
			art.cyl(Vector3(pw * .28, -ph * .28, z + .006), Vector3(ph * .36, .006, ph * .24), hex(Palette.TRIM), Art.MATTE, disc, 10)
			art.bx(Vector3(0, 0, z + .01), Vector3(pw * .56, ph * .12, .006), hex(Palette.TRIM), Art.MATTE, Vector3(0, 0, .3))
			art.prism(Vector3(-pw * .02, 0, z + .014), Vector3(ph * .2, ph * .62, .006), hex(Palette.BLUE), Art.MATTE, Vector3(0, 0, .3 - PI / 2))
			art.prism(Vector3(-pw * .24, -ph * .03, z + .014), Vector3(ph * .12, ph * .26, .006), hex(Palette.CORAL), Art.MATTE, Vector3(0, 0, .3 - PI / 2))
		"beach":
			art.bx(Vector3(0, ph * .2, z), Vector3(pw, ph * .6, .006), hex(Palette.SKY))
			art.bx(Vector3(0, -ph * .16, z), Vector3(pw, ph * .16, .006), hex(Palette.BLUE_LIGHT))
			art.bx(Vector3(0, -ph * .37, z), Vector3(pw, ph * .26, .006), hex(Palette.SUN.lerp(Palette.CREAM, .5)))
			art.cyl(Vector3(-pw * .28, ph * .26, z + .006), Vector3(ph * .26, .006, ph * .26), hex(Palette.SUN), Art.MATTE, disc, 10)
			art.bx(Vector3(pw * .2, -ph * .12, z + .008), Vector3(.03, ph * .5, .006), hex(Palette.WOOD_DARK))
			art.prism(Vector3(pw * .2, ph * .16, z + .012), Vector3(pw * .42, ph * .2, .006), hex(Palette.CORAL))
		"peaks":
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.SKY))
			art.prism(Vector3(-pw * .18, -ph * .1, z + .006), Vector3(pw * .6, ph * .8, .006), hex(Palette.INK_SOFT))
			art.prism(Vector3(-pw * .18, ph * .18, z + .01), Vector3(pw * .18, ph * .24, .006), hex(Palette.TRIM))
			art.prism(Vector3(pw * .22, -ph * .2, z + .008), Vector3(pw * .5, ph * .6, .006), hex(Palette.INK))
			art.bx(Vector3(0, -ph * .44, z + .012), Vector3(pw, ph * .12, .006), hex(Palette.LEAF_DARK))
		"city":
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.CORAL_LIGHT.lerp(Palette.CREAM, .4)))
			art.cyl(Vector3(pw * .22, ph * .12, z + .006), Vector3(ph * .34, .006, ph * .34), hex(Palette.SUN), Art.MATTE, disc, 10)
			var heights := [.5, .8, .4, .66, .34, .58]
			for k in heights.size():
				art.bx(Vector3(-pw * .42 + k * pw * .168, -ph * .5 + ph * heights[k] * .5, z + .01), Vector3(pw * .15, ph * heights[k], .006), hex(Palette.INK if k % 2 else Palette.INK_SOFT))
		"herbs":
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.CREAM_DEEP))
			for k in 3:
				var x := (k - 1) * pw * .3
				art.bx(Vector3(x, -ph * .28, z + .006), Vector3(pw * .18, ph * .24, .006), hex(terracotta))
				art.cyl(Vector3(x, ph * .04, z + .008), Vector3(pw * .22, .006, ph * .4), hex([Palette.LEAF_DARK, Palette.GREEN, Palette.LEAF][k]), Art.MATTE, disc, 8)
		"horse":
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.SUN.lerp(Palette.CREAM, .55)))
			art.ring(Vector3(0, -ph * .02, z + .01), Vector3(ph * .62, .02, ph * .7), hex(Palette.IRON), Art.SATIN, disc, .62, 12)
			art.bx(Vector3(0, -ph * .33, z + .012), Vector3(ph * .3, ph * .2, .03), hex(Palette.SUN.lerp(Palette.CREAM, .55)))
		"routes":
			# A route map: sea, a few lands, dots for towns and straight flight lines between them.
			art.bx(Vector3(0, 0, z), Vector3(pw, ph, .006), hex(Palette.SKY))
			for land in [[-.3, .12, .34, .5], [-.12, -.2, .2, .34], [.16, .14, .3, .42], [.36, -.16, .2, .3], [.02, .3, .16, .16]]:
				art.cyl(Vector3(pw * land[0], ph * land[1], z + .006), Vector3(pw * land[2], .006, ph * land[3]), hex(Palette.LEAF), Art.MATTE, disc, 10)
			var towns := [Vector2(-.3, .16), Vector2(-.1, -.2), Vector2(.14, .2), Vector2(.36, -.14), Vector2(.02, .3), Vector2(-.36, -.05)]
			for link in [[0, 1], [0, 2], [1, 3], [2, 3], [2, 4], [5, 1], [0, 4]]:
				var p0 := Vector2(towns[link[0]].x * pw, towns[link[0]].y * ph)
				var p1 := Vector2(towns[link[1]].x * pw, towns[link[1]].y * ph)
				var mid := (p0 + p1) * .5
				art.bx(Vector3(mid.x, mid.y, z + .012), Vector3(p0.distance_to(p1), .02, .004), hex(Palette.INK), Art.MATTE, Vector3(0, 0, (p1 - p0).angle()))
			for town_at in towns:
				art.cyl(Vector3(town_at.x * pw, town_at.y * ph, z + .016), Vector3(.1, .006, .1), hex(Palette.CORAL), Art.MATTE, disc, 8)
	return

## A round floor inlay `across` wide: a ring, an eight-point compass star and a centre disc.
func medallion(at: Vector3, across: float, ring: Color, star: Color, ground: Color) -> void:
	flat("Floor compass", mesh("medallion %.1f %s" % [across, hex(ring)], func() -> void:
		art.cyl(Vector3(0, .004, 0), Vector3(across, .008, across), hex(ring), Art.MATTE, Vector3.ZERO, 28)
		art.cyl(Vector3(0, .007, 0), Vector3(across * .9, .008, across * .9), hex(ground), Art.MATTE, Vector3.ZERO, 28)
		for k in 8:
			var long := across * (.42 if k % 2 == 0 else .26)
			art.prism(Vector3(sin(k * PI / 4) * long * .5, .013, cos(k * PI / 4) * long * .5), Vector3(across * .13, long, .006), hex(star if k % 2 == 0 else ring), Art.MATTE, Vector3(PI / 2, k * PI / 4, 0))
		art.cyl(Vector3(0, .018, 0), Vector3(across * .14, .008, across * .14), hex(ring), Art.MATTE, Vector3.ZERO, 12)), at)
	count("floor inlays")

# ------------------------------------------------------------------------------- furnishing

## A plain bench (no word): a seat on two legs, `length` long; stops the player.
func bench(at: Vector3, yaw: float, length: float, seat := Palette.WOOD) -> void:
	flat("Wall bench", mesh("bench %.1f %s" % [length, hex(seat)], func() -> void:
		art.bx(Vector3(0, .43, 0), Vector3(length, .08, .42), hex(seat), Art.SATIN)
		for side in [-1.0, 1.0]:
			art.bx(Vector3(side * (length * .5 - .25), .2, 0), Vector3(.1, .4, .38), hex(Palette.IRON), Art.SATIN)), at, yaw, Vector3(length, .5, .42))
	count("benches")

## A luggage trolley (no word), its handle at local -z; `bags` puts two cases on it. Stops the player.
func trolley(at: Vector3, yaw: float, bags := false) -> void:
	flat("Baggage trolley", mesh("trolley %s" % bags, func() -> void:
		var steel := hex(Palette.STONE.lerp(Palette.TRIM, .55))
		art.bx(Vector3(0, .2, .05), Vector3(.62, .05, .95), steel, Art.SATIN)
		art.bx(Vector3(0, .25, .5), Vector3(.62, .14, .04), steel, Art.SATIN)
		for side in [-1.0, 1.0]:
			art.bx(Vector3(side * .29, .62, -.42), Vector3(.04, .84, .04), steel, Art.SATIN, Vector3(-.12, 0, 0))
			art.cyl(Vector3(side * .27, .08, .36), Vector3(.14, .05, .14), hex(Palette.IRON), Art.SATIN, Vector3(0, 0, PI / 2), 8)
			art.cyl(Vector3(side * .27, .08, -.3), Vector3(.14, .05, .14), hex(Palette.IRON), Art.SATIN, Vector3(0, 0, PI / 2), 8)
		art.bx(Vector3(0, 1.04, -.47), Vector3(.66, .05, .05), hex(Palette.BLUE), Art.SATIN)
		art.bx(Vector3(0, .72, -.44), Vector3(.58, .3, .03), hex(Palette.BLUE), Art.SATIN, Vector3(-.12, 0, 0))
		if bags:
			art.bx(Vector3(0, .42, .08), Vector3(.52, .38, .72), hex(Palette.CORAL), Art.SATIN)
			art.bx(Vector3(0, .42, .08), Vector3(.53, .06, .73), hex(Palette.OUTLINE.lerp(Palette.CORAL, .4)), Art.SATIN)
			art.bx(Vector3(0, .74, .02), Vector3(.44, .26, .5), hex(Palette.SUN), Art.SATIN)
			art.bx(Vector3(0, .89, .02), Vector3(.16, .04, .05), hex(Palette.IRON), Art.SATIN)), at, yaw, Vector3(.66, 1.05, 1.0))
	count("trolleys")

## A kitchen extractor hood on a wall, `width` wide, its underside at `at.y`.
func hood(at: Vector3, facing: Vector2, width: float, rise: float) -> void:
	flat("Extractor hood", mesh("hood %.1f %.1f" % [width, rise], func() -> void:
		var steel := hex(Palette.STONE.lerp(Palette.TRIM, .6))
		art.bx(Vector3(0, .09, .36), Vector3(width, .18, .72), steel, Art.SATIN)
		art.bx(Vector3(0, .012, .36), Vector3(width - .16, .02, .56), hex(Palette.IRON), Art.SATIN)
		art.bx(Vector3(0, .36, .26), Vector3(width * .7, .36, .5), steel, Art.SATIN)
		art.bx(Vector3(0, .54 + (rise - .54) * .5, .2), Vector3(.5, rise - .54, .38), steel, Art.SATIN)
		art.bx(Vector3(0, .165, .725), Vector3(width, .03, .012), hex(Palette.IRON), Art.SATIN)), at, yaw_of(facing))
	count("kitchen pieces")

## A wall shelf `length` long with jars and tins (kind "jars") or stacked plates and bowls ("plates").
func wall_shelf(kind: String, at: Vector3, facing: Vector2, length: float, wood := Palette.WOOD) -> void:
	flat("Wall shelf", mesh("shelf %s %.1f %s" % [kind, length, hex(wood)], func() -> void:
		art.bx(Vector3(0, 0, .15), Vector3(length, .05, .3), hex(wood), Art.SATIN)
		for side in [-1.0, 1.0]:
			art.prism(Vector3(side * (length * .5 - .12), -.13, .12), Vector3(.22, .22, .04), hex(Palette.IRON), Art.SATIN, Vector3(0, PI / 2, PI))
		var n := int(length / .34)
		var tints := [Palette.CORAL, Palette.SUN, Palette.LEAF_DARK, Palette.TRIM, Palette.TERM, Palette.INK_SOFT]
		for k in n:
			var x := -length * .5 + .2 + k * (length - .4) / maxf(n - 1, 1)
			if kind == "jars":
				var tall := .26 + .06 * (k % 3)
				art.cyl(Vector3(x, .025 + tall * .5, .15), Vector3(.18, tall, .18), hex(tints[k % tints.size()].lerp(Palette.CREAM, .25)), Art.SATIN, Vector3.ZERO, 8)
				art.cyl(Vector3(x, .045 + tall, .15), Vector3(.19, .04, .19), hex(Palette.WOOD_DARK), Art.SATIN, Vector3.ZERO, 8)
			elif k % 2 == 0:
				for p in 4:
					art.cyl(Vector3(x, .04 + p * .03, .15), Vector3(.26, .024, .26), hex(Palette.TRIM), Art.SATIN, Vector3.ZERO, 10)
			else:
				art.cyl(Vector3(x, .1, .15), Vector3(.24, .15, .24), hex(tints[k % tints.size()].lerp(Palette.CREAM, .3)), Art.SATIN, Vector3(PI, 0, 0), 10, .55)), at, yaw_of(facing))
	count("kitchen pieces")

## A rail on a wall with hanging pans and ladles, `length` long.
func utensil_rail(at: Vector3, facing: Vector2, length: float) -> void:
	flat("Utensil rail", mesh("utensil rail %.1f" % length, func() -> void:
		var steel := hex(Palette.STONE.lerp(Palette.TRIM, .5))
		art.bx(Vector3(0, 0, .05), Vector3(length, .03, .03), steel, Art.SATIN)
		var n := int(length / .42)
		for k in n:
			var x := -length * .5 + .25 + k * (length - .5) / maxf(n - 1, 1)
			art.bx(Vector3(x, -.14, .05), Vector3(.025, .26, .02), hex(Palette.IRON), Art.SATIN)
			if k % 3 == 2:
				art.cyl(Vector3(x, -.33, .05), Vector3(.12, .03, .12), steel, Art.SATIN, Vector3(PI / 2, 0, 0), 8)
			else:
				var across := .3 if k % 3 == 0 else .22
				art.cyl(Vector3(x, -.27 - across * .5, .055), Vector3(across, .05, across), hex(Palette.IRON if k % 3 == 0 else Palette.WOOD.lerp(Palette.CORAL, .5)), Art.SATIN, Vector3(PI / 2, 0, 0), 10)), at, yaw_of(facing))
	count("kitchen pieces")

## A pot rack hung from the ceiling at `at`, `length` long along local x, `drop` below it.
func pot_rack(at: Vector3, yaw: float, length: float, drop: float) -> void:
	flat("Pot rack", mesh("pot rack %.1f %.1f" % [length, drop], func() -> void:
		var copper := hex(Palette.WOOD.lerp(Palette.CORAL, .5))
		for side in [-1.0, 1.0]:
			art.bx(Vector3(side * (length * .5 - .1), -drop * .5, 0), Vector3(.025, drop, .025), hex(Palette.IRON))
		art.bx(Vector3(0, -drop, 0), Vector3(length, .04, .5), hex(Palette.IRON), Art.SATIN)
		var n := int(length / .5)
		for k in n:
			var x := -length * .5 + .3 + k * (length - .6) / maxf(n - 1, 1)
			var z := .18 if k % 2 == 0 else -.18
			art.bx(Vector3(x, -drop - .1, z), Vector3(.02, .2, .02), hex(Palette.IRON))
			art.cyl(Vector3(x, -drop - .3, z), Vector3(.3 - .05 * (k % 2), .2, .3 - .05 * (k % 2)), copper if k % 3 else hex(Palette.IRON), Art.SATIN, Vector3.ZERO, 10, .85)), at, yaw)
	count("kitchen pieces")

## A stack of feed sacks; stops the player.
func sacks(at: Vector3, yaw: float) -> void:
	flat("Feed sacks", mesh("feed sacks", func() -> void:
		var burlap := Palette.STONE.lerp(Palette.WOOD, .25)
		for k in 5:
			var c := Vector3(-.36 + (k % 2) * .72 if k < 4 else 0.0, .15 + (k / 2) * .28, .04 * (k % 3))
			art.soft_box(c, Vector3(.7, .3, .46), hex(burlap.lerp(Palette.CREAM, .12 * (k % 3))), Art.MATTE, Vector3(0, .12 * (k % 2), 0))
			art.bx(c + Vector3(0, 0, .234), Vector3(.3, .14, .006), hex([Palette.CORAL, Palette.LEAF_DARK, Palette.BLUE][k % 3]))), at, yaw, Vector3(1.4, .9, .5))
	count("barn pieces")

## A tack board on a wall: a plank with pegs holding a bridle, a coiled rope and two horseshoes.
func tack_board(at: Vector3, facing: Vector2) -> void:
	flat("Tack board", mesh("tack board", func() -> void:
		var disc := Vector3(PI / 2, 0, 0)
		art.bx(Vector3(0, 0, .02), Vector3(2.2, .16, .04), hex(Palette.WOOD_DARK), Art.SATIN)
		for x in [-.85, -.25, .35, .9]:
			art.cyl(Vector3(x, 0, .09), Vector3(.05, .12, .05), hex(Palette.WOOD), Art.SATIN, disc, 6)
		# Bridle: two leather loops and a bit.
		art.ring(Vector3(-.85, -.3, .07), Vector3(.42, .03, .56), hex(Palette.WOOD_DARK.lerp(Palette.OUTLINE, .4)), Art.SATIN, disc, .82, 10)
		art.ring(Vector3(-.85, -.42, .09), Vector3(.3, .03, .34), hex(Palette.WOOD_DARK), Art.SATIN, disc, .8, 10)
		art.bx(Vector3(-.85, -.6, .09), Vector3(.24, .03, .03), hex(Palette.STONE.lerp(Palette.TRIM, .5)), Art.SATIN)
		# Rope coil.
		for k in 3:
			art.ring(Vector3(-.25, -.3 - k * .02, .07 + k * .02), Vector3(.5 - k * .05, .05, .5 - k * .05), hex(Palette.STONE.lerp(Palette.SUN, .25)), Art.MATTE, disc, .72, 12)
		# Horseshoes.
		for x in [.35, .9]:
			art.ring(Vector3(x, -.2, .07), Vector3(.28, .03, .32), hex(Palette.IRON), Art.SATIN, disc, .6, 10)
			art.bx(Vector3(x, -.34, .07), Vector3(.12, .1, .05), hex(Palette.WOOD_DARK), Art.SATIN)), at, yaw_of(facing))
	count("barn pieces")

## A saddle on a wall bracket.
func saddle_rack(at: Vector3, facing: Vector2) -> void:
	flat("Saddle rack", mesh("saddle rack", func() -> void:
		var leather := Palette.WOOD_DARK.lerp(Palette.CORAL, .2)
		art.bx(Vector3(0, -.1, .3), Vector3(.1, .08, .6), hex(Palette.WOOD), Art.SATIN)
		art.prism(Vector3(0, -.3, .16), Vector3(.34, .34, .08), hex(Palette.WOOD), Art.SATIN, Vector3(0, PI / 2, PI))
		art.soft_box(Vector3(0, .06, .34), Vector3(.52, .2, .62), hex(leather), Art.SATIN)
		art.soft_box(Vector3(0, .2, .1), Vector3(.3, .2, .12), hex(leather.lerp(Palette.OUTLINE, .3)), Art.SATIN)
		art.soft_box(Vector3(0, .17, .6), Vector3(.4, .16, .1), hex(leather.lerp(Palette.OUTLINE, .3)), Art.SATIN)
		for side in [-1.0, 1.0]:
			art.soft_box(Vector3(side * .27, -.14, .34), Vector3(.05, .42, .36), hex(leather.lerp(Palette.OUTLINE, .15)), Art.SATIN)
			art.ring(Vector3(side * .3, -.46, .34), Vector3(.16, .03, .2), hex(Palette.STONE.lerp(Palette.TRIM, .5)), Art.SATIN, Vector3(PI / 2, PI / 2, 0), .6, 8)
		art.bx(Vector3(0, .13, .34), Vector3(.54, .02, .3), hex(Palette.CORAL.lerp(Palette.CREAM, .2)))), at, yaw_of(facing))
	count("barn pieces")

## A storm lantern hung on a wall hook (drawn only).
func lantern(at: Vector3, facing: Vector2) -> void:
	flat("Hook lantern", mesh("hook lantern", func() -> void:
		art.bx(Vector3(0, .26, .09), Vector3(.03, .03, .18), hex(Palette.IRON), Art.SATIN)
		art.bx(Vector3(0, .17, .17), Vector3(.02, .16, .02), hex(Palette.IRON))
		art.cyl(Vector3(0, .08, .17), Vector3(.2, .04, .2), hex(Palette.IRON), Art.SATIN, Vector3.ZERO, 8)
		art.cyl(Vector3(0, -.06, .17), Vector3(.16, .24, .16), hex(Palette.SUN.lerp(Palette.CREAM, .5)), Art.MATTE, Vector3.ZERO, 8)
		art.cyl(Vector3(0, -.2, .17), Vector3(.2, .05, .2), hex(Palette.IRON), Art.SATIN, Vector3.ZERO, 8)), at, yaw_of(facing))
	count("barn pieces")

# ------------------------------------------------------------------------------- outside walls

## A window from the shared component on a solid wall face at `at` (the pane's centre on the
## face), looking out along `facing`: opaque glass, a preset frame and sill.
## style: 1 HOUSE, 2 SHOPFRONT, 3 CIVIC, 4 ARCHED (glass_window.gd FrameStyle); accent = a palette
## family or ""; `arch` adds the half disc on top; `outside` false = a window seen from the room.
func window(title: String, at: Vector3, facing: Vector2, size: Vector2, style := 1, accent := "", outside := true, arch := false) -> Node3D:
	var pane: Node3D = WINDOW.instantiate()
	pane.name = title
	pane.width = size.x
	pane.height = size.y
	pane.shape = 1 if arch else 0
	pane.see_through = false
	pane.outside = 1 if outside else 0
	pane.frame_style = style
	pane.frame_accent = accent
	var out := Vector3(facing.x, 0, facing.y).normalized()
	pane.transform = Transform3D(Basis(Vector3.UP, yaw_of(facing)), at + out * .005)
	root.add_child(pane, true)
	pane.owner = town
	count("windows")
	return pane

## A closed service door from the shared door component (never opens) on a solid wall face:
## `at` is the floor point on the face under the door's middle.
func service_door(title: String, at: Vector3, facing: Vector2, size: Vector2, leaf: Color, frame := Palette.TRIM) -> Node3D:
	var door: Node3D = DOOR.instantiate()
	door.name = title
	door.width = size.x
	door.height = size.y
	door.wall_thickness = .06
	door.interactive = false
	door.leaf_name = title + " leaf"
	door.leaf_color = leaf
	door.frame_color = frame
	door.frame_width = .1
	door.handle_color = Palette.IRON
	var out := Vector3(facing.x, 0, facing.y).normalized()
	door.transform = Transform3D(Basis(Vector3.UP, yaw_of(facing)), at + out * .046)
	root.add_child(door, true)
	door.owner = town
	count("service doors")
	return door

## A wall lamp (drawn only): iron bracket, cream shade.
func wall_lamp(at: Vector3, facing: Vector2) -> void:
	flat("Wall lamp", mesh("wall lamp", func() -> void:
		art.bx(Vector3(0, 0, .02), Vector3(.16, .3, .04), hex(Palette.IRON), Art.SATIN)
		art.bx(Vector3(0, .06, .14), Vector3(.04, .04, .24), hex(Palette.IRON), Art.SATIN)
		art.cyl(Vector3(0, .0, .26), Vector3(.3, .08, .3), hex(Palette.IRON), Art.SATIN, Vector3.ZERO, 8, .5)
		art.cyl(Vector3(0, -.14, .26), Vector3(.22, .22, .22), hex(Palette.CREAM.lerp(Palette.SUN, .25)), Art.MATTE, Vector3.ZERO, 8, .8)), at, yaw_of(facing))
	count("wall lamps")

## A downpipe from the ground at `at` up `height`, on the wall face.
func downpipe(at: Vector3, facing: Vector2, height: float, colour := Palette.TRIM) -> void:
	flat("Downpipe", mesh("downpipe %.2f %s" % [height, hex(colour)], func() -> void:
		art.cyl(Vector3(0, height * .5 + .1, .09), Vector3(.12, height - .2, .12), hex(colour), Art.SATIN, Vector3.ZERO, 8)
		art.cyl(Vector3(0, .12, .16), Vector3(.12, .24, .12), hex(colour), Art.SATIN, Vector3(.9, 0, 0), 8)
		art.bx(Vector3(0, height - .06, .09), Vector3(.24, .16, .2), hex(colour), Art.SATIN)
		var y := .9
		while y < height - .3:
			art.bx(Vector3(0, y, .075), Vector3(.2, .05, .15), hex(colour.lerp(Palette.STONE, .5)), Art.SATIN)
			y += 1.6), at, yaw_of(facing))
	count("downpipes")

## A louvred vent on the wall, `size` wide and high, centred at `at`.
func vent(at: Vector3, facing: Vector2, size := Vector2(.7, .5)) -> void:
	flat("Wall vent", mesh("vent %s" % size, func() -> void:
		art.bx(Vector3(0, 0, .02), Vector3(size.x, size.y, .04), hex(Palette.TRIM), Art.SATIN)
		var n := int((size.y - .08) / .09)
		for k in n:
			art.bx(Vector3(0, -size.y * .5 + .09 + k * (size.y - .12) / maxf(n - 1, 1), .045), Vector3(size.x - .1, .035, .03), hex(Palette.STONE), Art.SATIN, Vector3(.5, 0, 0))), at, yaw_of(facing))
	count("vents")

## Drops the triangles lying wholly inside `zone` (town coordinates) from the merged meshes
## (baked_merge shell, area or room) under `parts`: a fixed slab that the merge swallowed, which
## a shared door now replaces. Returns how many went.
static func remove_baked(the_town: Node3D, parts: Array, zone: AABB) -> int:
	var gone := 0
	for part in parts:
		for node in (part as Node).find_children("*", "MeshInstance3D", true, false):
			var merged := node.mesh as ArrayMesh
			if merged == null or not ["shell", "area", "room"].has(node.get_meta("baked_merge", "")):
				continue
			var to_town: Transform3D = the_town.global_transform.affine_inverse() * (node as Node3D).global_transform
			if not zone.intersects(to_town * node.get_aabb()):
				continue
			var surfaces := []
			var touched := false
			for s in merged.get_surface_count():
				var arrays := merged.surface_get_arrays(s)
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				var kept := PackedInt32Array()
				for t in indices.size() / 3:
					var inside := true
					for k in 3:
						inside = inside and zone.has_point(to_town * vertices[indices[t * 3 + k]])
					if inside:
						gone += 1
						touched = true
					else:
						kept.append_array(PackedInt32Array([indices[t * 3], indices[t * 3 + 1], indices[t * 3 + 2]]))
				arrays[Mesh.ARRAY_INDEX] = kept
				surfaces.append([arrays, merged.surface_get_material(s), merged.surface_get_name(s), merged.surface_get_format(s)])
			if not touched:
				continue
			merged = merged.duplicate()
			merged.clear_surfaces()
			for entry in surfaces:
				if (entry[0][Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
					continue
				merged.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, entry[0])
				merged.surface_set_material(merged.get_surface_count() - 1, entry[1])
				merged.surface_set_name(merged.get_surface_count() - 1, entry[2])
			node.mesh = merged
	return gone
