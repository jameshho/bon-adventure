extends "res://scripts/buildings/supermarket_products.gd"
## Soft kit (22 Dec 2026, docs/guides/COMPONENTS.md "Soft props"): the rounded parts for furniture
## and street wood, on top of the shop goods' mesh kit (begin(), soft_box, cyl, ball, lathe, finish()).
## A prop is one or two meshes with its colours in the vertices and the kit's shared MATTE finish:
## no textures, no materials of its own, so every copy draws in one batch. It ends beside the
## plush characters: no knife edges, tapered legs, nothing thinner than 4 cm.
##   var kit := preload("res://scripts/world/soft_kit.gd").new()
##   kit.begin(); kit.puff_box(...); kit.taper_leg(...); var mesh: ArrayMesh = kit.finish("Stool")
##   kit.dress_bench(seat, back, legs)   # a street bench made of plain boxes gets slats and iron feet
## Users: chair and desk (scripts/buildings/furniture_props.gd), the street benches (base.gd
## soft_benches, natural_town_layout.gd bench()).
const Palette := preload("res://scripts/core/game_palette.gd")

var _bench := {}

static func hex(colour: Color) -> String:
	return colour.to_html(false)

## Rounder than soft_box: two steps round every edge and a true round corner. 108 triangles.
## `roundness` is a share of half the thinnest side (cushions .8, table tops .6).
func puff_box(c: Vector3, s: Vector3, tint: String, f := MATTE, r := Vector3.ZERO, roundness := .8) -> void:
	var h := s * .5
	var b := minf(s.x, minf(s.y, s.z)) * .5 * clampf(roundness, .05, .98)
	var inner := h - Vector3.ONE * b
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var ids := PackedInt32Array()
	for a in 3:
		var u := (a + 1) % 3
		var w := (a + 2) % 3
		var us := [-h[u], -inner[u], inner[u], h[u]]
		var ws := [-h[w], -inner[w], inner[w], h[w]]
		for sa in [-1.0, 1.0]:
			# A 4 x 4 grid on this face; its outer rows bend halfway round to the next face.
			var first := verts.size()
			for i in 4:
				for j in 4:
					var p := Vector3.ZERO
					p[a] = sa * h[a]
					p[u] = us[i]
					p[w] = ws[j]
					var q := p.clamp(-inner, inner)
					var n := (p - q).normalized()
					verts.append(q + n * b)
					norms.append(n)
			var out := Vector3.ZERO
			out[a] = sa
			for i in 3:
				for j in 3:
					var k := first + i * 4 + j
					_face(ids, verts, k, k + 4, k + 5, out)
					_face(ids, verts, k, k + 5, k + 1, out)
	_emit(c, r, verts, norms, ids, tint, f)

## Round leg standing on the floor, `width` at the top and three quarters of it at the floor. 32 triangles.
func taper_leg(x: float, z: float, height: float, width := .12, tint := "b97f4a", f := MATTE) -> void:
	cyl(Vector3(x, height * .5, z), Vector3(width, height, width), tint, f, Vector3(PI, 0, 0), 8, .75)

## `count` soft planks side by side along z, together `s` in size, `gap` apart; `r` turns the
## whole set about `c` (r.x = -PI / 2 stands them up as a backrest). 44 triangles a plank.
func slats(c: Vector3, s: Vector3, count: int, gap: float, tint: String, f := MATTE, r := Vector3.ZERO) -> void:
	var turn := Basis.from_euler(r)
	var plank := (s.z - gap * (count - 1)) / count
	for k in count:
		var z := -s.z * .5 + plank * .5 + k * (plank + gap)
		soft_box(c + turn * Vector3(0, 0, z), Vector3(s.x, s.y, plank), tint, f, r, .7)

# ------------------------------------------------------------------------------ street bench
# Parts of the 2 m park bench (natural_town_layout.gd bench()): each mesh is drawn about its old
# box's centre and stays within its size, so the word root, collider and seat stay where they are.

## Seat (box 2.0 x .13 x .55): three planks, top at the old height.
func bench_seat() -> void:
	slats(Vector3(0, .015, 0), Vector3(2.0, .1, .55), 3, .025, hex(Palette.WOOD))

## Back (box 2.0 x .65 x .12): two planks leaning back on two iron posts that reach the feet.
func bench_back() -> void:
	const LEAN := .12
	for k in 2:
		soft_box(Vector3(0, -.13 + k * .285, .0 + k * .034), Vector3(2.0, .23, .09), hex(Palette.WOOD), MATTE, Vector3(LEAN, 0, 0), .7)
	for x in [-.7, .7]:
		soft_box(Vector3(x, -.12, .07), Vector3(.1, .76, .07), hex(Palette.COBALT), MATTE, Vector3(LEAN, 0, 0), .6)

## One iron foot (box .12 x .46 x .5): a bar under the planks on two legs.
func bench_foot() -> void:
	soft_box(Vector3(0, .215, 0), Vector3(.12, .08, .54), hex(Palette.COBALT), MATTE, Vector3.ZERO, .6)
	for z in [-.18, .18]:
		soft_box(Vector3(0, -.02, z), Vector3(.12, .42, .11), hex(Palette.COBALT), MATTE, Vector3.ZERO, .6)

## Gives a bench of plain boxes (Main.box() roots) these meshes; every bench shares the same three.
func dress_bench(seat: Node3D, back: Node3D, feet: Array) -> void:
	if _bench.is_empty():
		for part in ["bench_seat", "bench_back", "bench_foot"]:
			begin()
			call(part)
			_bench[part] = finish("Soft " + part.replace("_", " "))
	for entry in [[seat, "bench_seat"], [back, "bench_back"], [feet[0], "bench_foot"], [feet[1], "bench_foot"]]:
		var view := (entry[0] as Node3D).find_children("*", "MeshInstance3D", false, false)[0] as MeshInstance3D
		view.mesh = _bench[entry[1]]
		view.material_override = null
