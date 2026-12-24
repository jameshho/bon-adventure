extends "res://scripts/buildings/homes_kit.gd"
## The chapel's inside redrawn (23 Dec 2026, user: "all the interiors actually need a upgrade for
## consistency and better looks"; docs/evidence/homes-looks-20261223). Used once by the chapel step
## `soft_rooms`. Town coordinates; the floor is .15, the chancel .45. The roof is not touched here.
const F := .15
var oak := hexm(Palette.WOOD, Palette.CREAM, .26)
var oak_light := hexm(Palette.WOOD, Palette.CREAM, .46)
var oak_dark := hexm(Palette.WOOD, Palette.WOOD_DARK, .35)
var dusk := hexm(Palette.INK_SOFT, Palette.STONE, .25)
var dusk_deep := hexm(Palette.INK, Palette.STONE, .22)
var rose := hexm(Palette.TERRACOTTA, Palette.PIG, .4)
var honey := hexm(Palette.SUN, Palette.CREAM, .42)
var sage := hexm(Palette.accent("meadow", 0).lerp(Palette.STONE, .4), Palette.INK_SOFT, .15)
var lead := hexm(Palette.IRON, Palette.STONE, .2)

func build(the_town: Node3D, main) -> void:
	start(the_town, main, the_town.get_node("RelocatedSites/Chapel"), "Soft chapel")
	pews()
	windows()
	chancel()
	walls()
	slim()
	done("CHAPEL soft rooms")

## Rounded pews with a rose cushion, panelled back and hymn books standing in a rack.
func pews() -> void:
	for k in 8:
		var node: Node3D = part.get_node("Pew" + ("" if k == 0 else str(k + 1)))
		var at := at_town(node).origin
		copy_at(node, "Chapel pew", Transform3D(Basis.IDENTITY, Vector3(at.x, F, at.z)), func() -> void:
			for x in [-1.79, 1.79]:
				soft(Vector3(x, .46, 0), Vector3(.1, .92, .6), oak_dark, S, .6)
				puff(Vector3(x, .95, -.03), Vector3(.14, .13, .66), oak, S, .8)
			plain(Vector3(0, .4, .05), Vector3(3.5, .08, .46), oak)
			plain(Vector3(0, .2, -.08), Vector3(3.5, .1, .06), oak_dark)
			puff(Vector3(0, .465, .06), Vector3(3.4, .1, .42), rose, S, .9)
			soft(Vector3(0, .8, -.24), Vector3(3.5, .62, .07), oak, S, .5)
			puff(Vector3(0, 1.1, -.24), Vector3(3.56, .1, .13), oak_dark, S, .8)
			for i in 4:
				panel_back(Vector3(-1.29 + i * .86, .78, -.279), Vector2(.74, .38))
			plain(Vector3(0, .6, -.34), Vector3(3.3, .035, .13), oak_dark)
			plain(Vector3(0, .71, -.405), Vector3(3.3, .035, .025), oak_dark)
			for i in 3:
				for j in 2:
					plain(Vector3(-1.1 + i * 1.1 + j * .075, .72, -.345), Vector3(.055, .2, .1), [dusk, rose][(i + j) % 2]))

## A sunk panel on the back of a pew (facing -z).
func panel_back(c: Vector3, s: Vector2) -> void:
	_quad([c + Vector3(s.x * .5, -s.y * .5, 0), c + Vector3(-s.x * .5, -s.y * .5, 0), c + Vector3(-s.x * .5, s.y * .5, 0), c + Vector3(s.x * .5, s.y * .5, 0)], Vector3(0, 0, -1), oak_light)

## Twelve garish checker windows become a sunrise over the sea in leaded glass, in six calm colours.
func windows() -> void:
	var glass: StandardMaterial3D = null
	var facade: Node3D = town.get_node("Map facades/CHAPEL")
	var shared := {}
	for top: Node in [part, facade]:
		for node in top.find_children("Stained glass window*", "Node3D", true, false):
			if not node.has_meta("word_key"): continue
			var box := boxed(node)
			var along_x := box.size.x > box.size.z
			var w := (box.size.x if along_x else box.size.z) * .5
			var c := box.get_center()
			var h := box.size.y
			var key := "Glass %.2f %.2f" % [w, h]
			if not shared.has(key):
				frame = Transform3D.IDENTITY
				kit.begin()
				_sunrise(w, h)
				var mesh: ArrayMesh = kit.finish(key)
				if glass == null:
					glass = (mesh.surface_get_material(0) as StandardMaterial3D).duplicate()
					glass.resource_name = ""
					glass.cull_mode = BaseMaterial3D.CULL_DISABLED
					glass.emission_enabled = true
					glass.emission = Color(hexm(Palette.CREAM_DEEP, Palette.SUN, .1))
					glass.emission_energy_multiplier = .2
				for s in mesh.get_surface_count(): mesh.surface_set_material(s, glass)
				shared[key] = mesh
			put(node, shared[key], Transform3D(Basis.IDENTITY if along_x else Basis(Vector3.UP, PI * .5), Vector3(c.x, box.position.y, c.z)))
	# The rose window over the door in the same glass colours.
	var soft_glass := {"2f5fc4": Color(dusk), "efb23a": Color(honey), "2f9a5c": Color(sage), "8653c9": Color(hexm(Palette.accent("sky", 0), Palette.STONE, .3)), "d03a3f": Color(rose), "2b2b33": Color(lead)}
	for view: MeshInstance3D in facade.find_children("*", "MeshInstance3D", true, false):
		if view.get_meta("baked_merge", "") != "shell" or view.mesh == null: continue
		var old: ArrayMesh = view.mesh
		var again := ArrayMesh.new()
		again.resource_name = old.resource_name
		var changed := 0
		for s in old.get_surface_count():
			var arrays := old.surface_get_arrays(s)
			var paint := old.surface_get_material(s) as StandardMaterial3D
			for hex in soft_glass:
				if paint == null or not paint.emission_enabled or not _tint_in(paint.emission, [hex]): continue
				paint = paint.duplicate()
				paint.resource_name = ""
				paint.emission = soft_glass[hex]
				var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
				for k in colours.size(): colours[k] = Color(soft_glass[hex], colours[k].a)
				arrays[Mesh.ARRAY_COLOR] = colours
				changed += 1
				break
			again.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			again.surface_set_material(s, paint)
		if changed > 0: view.mesh = again
		print("  rose window colours changed ", changed)

func _sunrise(r: float, h: float) -> void:
	var spring := h - r
	var arch := func(inset: float) -> PackedVector2Array:
		var a := r - inset
		var points := PackedVector2Array([Vector2(-a, inset), Vector2(a, inset)])
		for i in 13: points.append(Vector2(cos(PI * i / 12.0) * a, spring + sin(PI * i / 12.0) * a))
		return points
	var outer: PackedVector2Array = arch.call(0.0)
	var inner: PackedVector2Array = arch.call(r * .2)
	var sky_light := hexm(Palette.accent("sky", 0), Palette.CREAM, .55)
	var pale := hexm(Palette.CREAM_DEEP, Palette.SUN, .14)
	# Both faces: a border of blue and sage, rays, the sun, three waves.
	clipped(outer, outer, 0, dusk)
	var sun := Vector2(0, h * .43)
	var far := h
	for k in 12:
		var a := PI * k / 12.0
		var b := PI * (k + 1) / 12.0
		var ray := PackedVector2Array([sun, sun + Vector2(cos(a), sin(a)) * far, sun + Vector2(cos(b), sin(b)) * far])
		for z in [-.012, .012]: clipped(ray, inner, z, [pale, sky_light, hexm(Palette.PIG, Palette.CREAM, .35)][k % 3])
	var disc_points := PackedVector2Array(range(17).map(func(i): return sun + Vector2(cos(PI * i / 16.0), sin(PI * i / 16.0)) * r * .46))
	for z in [-.016, .016]: clipped(disc_points, inner, z, honey)
	for k in 3:
		var top := sun.y * (1.0 - k * .33)
		var wave := PackedVector2Array([Vector2(-r, 0), Vector2(r, 0)])
		for i in 9:
			var x := r - i * r * .25
			wave.append(Vector2(x, top + sin(i * PI * .5 + k * 1.4) * .035 - (.0 if k > 0 else .02)))
		for z in [-.02 - k * .002, .02 + k * .002]: clipped(wave, inner, z, [hexm(Color(dusk), Palette.WHITEWASH, .35), sage, dusk_deep][k])
	# Leads.
	for z in [-.03, .03]:
		var border := Array(inner)
		border.append(inner[0])
		line(border, .028, z, lead)
		for k in range(1, 12, 1):
			var dir := Vector2(cos(PI * k / 12.0), sin(PI * k / 12.0))
			var reach := r * .46
			while Geometry2D.is_point_in_polygon(sun + dir * (reach + .04), inner) and reach < h: reach += .04
			line([sun + dir * r * .46, sun + dir * reach], .018, z, lead)
		var rim := Array(disc_points)
		line(rim, .022, z, lead)
		for i in 5:
			line([Vector2([-1, 1][i % 2] * r * .8, sun.y * (.2 + .17 * i)), Vector2([-1, 1][i % 2] * r, sun.y * (.2 + .17 * i))], .018, z, lead)

func chancel() -> void:
	# The dark red cloth behind the altar: a dusk blue niche with gold rays round the cross.
	repaint([-80.2, 1.4, 183.5, -77.8, 4.6, 183.75], {"7d2631": Color(dusk_deep)})
	piece("Altar rays", func() -> void:
		wall(Vector3(-79, 0, 183.62), Vector2(0, -1))
		var c := Vector2(0, 3.32)
		for k in 16:
			var a := TAU * (k + .5) / 16.0
			var dir := Vector2(cos(a), sin(a))
			var side := Vector2(-dir.y, dir.x)
			var reach: float = [.92, .7][k % 2]
			flat([c + dir * .34 - side * .03, c + dir * reach, c + dir * .34 + side * .03], .0, brass))
	redraw(part.get_node("Aisle runner"), func() -> void:
		frame = Transform3D(Basis.IDENTITY, -base)
		soft_rug(Vector3(-79, F, 174.8), Vector2(1.5, 10.8), oak_light, rose, honey))
	redraw(part.get_node("Altar"), func() -> void:
		wall(Vector3(-79, .45, 183.15), Vector2(0, -1))
		plain(Vector3(0, .06, .45), Vector3(2.12, .12, .82), oak_dark)
		plain(Vector3(0, .46, .45), Vector3(2.0, .8, .74), oak)
		for k in 3:
			var x := (k - 1) * .64
			soft(Vector3(x, .46, .83), Vector3(.56, .64, .05), oak_light, S, .7)
			flat([Vector2(x - .17, .24), Vector2(x + .17, .24), Vector2(x + .17, .56), Vector2(x + .12, .66), Vector2(x, .72), Vector2(x - .12, .66), Vector2(x - .17, .56)], .862, dusk)
		plain(Vector3(0, .47, .866), Vector3(.045, .3, .012), brass)
		plain(Vector3(0, .53, .866), Vector3(.18, .045, .012), brass)
		puff(Vector3(0, .93, .45), Vector3(2.24, .1, .9), oak, S, .7)
		plain(Vector3(0, .985, .45), Vector3(1.3, .012, .92), white)
		panel(-.65, .74, .65, .98, .915, white)
		panel(-.65, .74, .65, .775, .92, brass))
	for title in ["Altar flowers", "Altar flowers2"]:
		var node: Node3D = part.get_node(title)
		var at := at_town(node).origin
		copy_at(node, "Altar bunch", Transform3D(Basis.IDENTITY, Vector3(at.x, 1.5, at.z)), func() -> void:
			for k in 7:
				var a := k * 2.4
				var r := .05 + .028 * k
				ball(Vector3(cos(a) * r, .14 - .01 * k, sin(a) * r), Vector3(.21, .2, .21), sage, 6)
			for k in 9:
				var a := k * 2.4 + .7
				var r := .04 + .025 * k
				ball(Vector3(cos(a) * r, .27 - .017 * k, sin(a) * r), Vector3(.13, .12, .13), [white, rose, honey][k % 3], 6))
	# The organ: an oak case with a stepped crown of brass pipes.
	redraw(part.get_node("Chapel pipe organ"), func() -> void:
		wall(Vector3(-73.02, F, 180.1), Vector2(-1, 0))
		plain(Vector3(0, .06, .37), Vector3(1.72, .12, .7), oak_dark)
		plain(Vector3(0, .6, .34), Vector3(1.6, 1.1, .64), oak)
		for x in [-.38, .38]: soft(Vector3(x, .5, .67), Vector3(.66, .7, .05), oak_light, S, .7)
		soft(Vector3(0, .95, .86), Vector3(1.5, .08, .4), oak_dark, S, .5)
		plain(Vector3(0, 1.005, .9), Vector3(1.34, .04, .26), white)
		for k in 14:
			if k % 7 in [2, 6]: continue
			plain(Vector3(-.6 + k * .09, 1.035, .84), Vector3(.045, .03, .14), lead)
		plain(Vector3(0, 1.42, .3), Vector3(1.6, .56, .5), oak)
		soft(Vector3(0, 1.4, .6), Vector3(.76, .42, .04), oak_light, S, .5)
		plain(Vector3(0, 1.42, .63), Vector3(.5, .3, .012), white)
		puff(Vector3(0, 1.73, .32), Vector3(1.74, .1, .66), oak_dark, S, .8)
		for k in 9:
			var high: float = .75 + .17 * (4 - absi(k - 4))
			disc(Vector3(-.66 + k * .165, 1.76 + high * .5, .3), Vector3(.135, high, .135), brass, 8)
			panel(-.66 + k * .165 - .035, 1.92, -.66 + k * .165 + .035, 2.0, .37, oak_dark)
		plain(Vector3(0, 2.2, .4), Vector3(1.6, .1, .06), oak_dark)
		for x in [-.84, .84]:
			soft(Vector3(x, 1.4, .3), Vector3(.12, 2.8, .5), oak, S, .6)
			ball(Vector3(x, 2.87, .3), Vector3(.18, .18, .18), brass, 7))

## Boards and grooves on the plain wainscot; a painted dusk band and stone flags in the aisle would be louder: left out.
func walls() -> void:
	repaint([-85.1, .1, 169.2, -72.9, 1.2, 183.9], {"b97e4a": Color(oak_light), "b97f4a": Color(oak_light), "7a4a22": Color(oak)})
	print("  wainscot parts ", retint(part, {"b97f4a": Color(oak_light), "7a4a22": Color(oak)}, ["Wainscot", "wainscot"]))
	piece("Wainscot boards", func() -> void:
		var dark := hexm(Color(oak_light), Palette.WOOD_DARK, .35)
		for side in [[Vector3(-73, F, 175), Vector2(-1, 0), 5.6], [Vector3(-85, F, 175), Vector2(1, 0), 5.6]]:
			wall(side[0], side[1])
			var n := int(side[2] * 2 / .5)
			for k in n:
				var x: float = -side[2] + (k + .5) * .5
				panel(x - .01, .2, x + .01, .93, .062, dark))
