extends RefCounted
## The look of a shop's closed front door (24 Dec 2026, docs/evidence/shop-fronts-20261224):
## loading_entrance.gd draws its leaves and fixed parts with this when its `look` is "shop"
## (data/buildings.json, closed.entrances). Same boxes, bodies and moves as the plain doors; only the
## merged mesh differs: a rounded frame round tall panes, a panel at the foot, a long brass handle.
const Kit := preload("res://scripts/world/soft_kit.gd")
const Palette := preload("res://scripts/core/game_palette.gd")
const PANE := Color("8fb4c4")
const GLINT := Color("aecbd6")

## One leaf filling `box` (leaf space); `latch` = the side its handle is on (-1, 1).
static func leaf(box: AABB, latch: float, colour: Color) -> ArrayMesh:
	var kit := Kit.new()
	kit.begin()
	var c := box.get_center()
	var w := box.size.x
	var h := box.size.y
	var y := box.position.y
	var main := colour.to_html(false)
	var deep := colour.darkened(.12).to_html(false)
	var bar := .15
	for side in [-1.0, 1.0]:
		kit.soft_box(Vector3(c.x + side * (w * .5 - bar * .5 - .004), y + h * .5, c.z), Vector3(bar, h, .08), main, Kit.MATTE, Vector3.ZERO, .35)
	kit.bx(Vector3(c.x, y + h - bar * .5, c.z), Vector3(w - bar, bar, .072), main)
	kit.bx(Vector3(c.x, y + .36, c.z), Vector3(w - bar, .72, .07), main)
	kit.soft_box(Vector3(c.x, y + .38, c.z), Vector3(w - bar * 2 - .14, .42, .1), deep, Kit.MATTE, Vector3.ZERO, .5)
	kit.bx(Vector3(c.x, y + (h - bar + .7) * .5, c.z), Vector3(w - bar * 1.6, h - bar - .7, .03), PANE.to_html(false))
	# Two slanting glints on the glass, and a slim bar across it.
	var a := y + .78
	var b := y + h - bar - .06
	for face in [-1.0, 1.0]:
		for g in [[-.26, .16], [.02, .06]]:
			var x: float = c.x + g[0] * w
			var z: float = c.z + face * .018
			var wide: float = g[1] * w
			var lean := w * .2
			kit.tri(Vector3(x, a, z), Vector3(x + wide, a, z), Vector3(x + wide + lean, b, z), GLINT.to_html(false), Kit.MATTE, Vector3(0, 0, face))
			kit.tri(Vector3(x, a, z), Vector3(x + wide + lean, b, z), Vector3(x + lean, b, z), GLINT.to_html(false), Kit.MATTE, Vector3(0, 0, face))
		var hx := c.x + latch * (w * .5 - bar * .5)
		kit.cyl(Vector3(hx, y + 1.2, c.z + face * .055), Vector3(.05, .8, .05), Palette.WOOD.lerp(Palette.SUN, .5).to_html(false), Kit.MATTE, Vector3.ZERO, 6)
	return kit.finish("Shop door leaf")

## The fixed parts: whitewash jambs and head, and a barred pane over the leaves.
static func frame(width: float, height: float, leaf_height: float, depth: float) -> ArrayMesh:
	var kit := Kit.new()
	kit.begin()
	var snow := Palette.WHITEWASH.to_html(false)
	for side in [-1.0, 1.0]:
		kit.soft_box(Vector3(side * (width * .5 + .03), height * .5, 0), Vector3(.12, height, depth), snow, Kit.MATTE, Vector3.ZERO, .3)
	kit.bx(Vector3(0, leaf_height + .05, 0), Vector3(width, .1, depth), snow)
	var top := height - leaf_height - .1
	if top > .1:
		kit.bx(Vector3(0, leaf_height + .1 + top * .5, 0), Vector3(width, top, .05), PANE.to_html(false))
		var n := roundi(width / 1.2)
		for k in range(1, n):
			kit.bx(Vector3(-width * .5 + width * k / n, leaf_height + .1 + top * .5, 0), Vector3(.055, top, .1), snow)
	return kit.finish("Shop door frame")
