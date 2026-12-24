extends RefCounted
## The park inside the ring road as Boston's Public Garden (user, 23 Dec 2026: "the whole park should
## feel like boston public garden. and adjust the trails and fountains to fit it").
## Plan and sources: docs/evidence/boston-garden-20261223/README.md. Base step `boston_garden`
## (base.gd). Town coordinates: +X west, +Z north.
##
## - One walk network: every route in ROUTES has the same width (the axis a little wider). The routes
##   are joined into one shape, its inner corners rounded, then laid on the saved lawn relief triangle
##   by triangle, so nothing floats, overlaps or ends in a point. verify.gd in the evidence folder
##   fails on a loose end, a part that is not joined to the rest and two walks side by side.
## - Everything that stands still (paving, granite edging, bed stones, lamps, chains, fence, gates) is
##   merged by colour in the vertices into one mesh per CELL square: one draw each.
## - Flowers are MultiMeshes of small meshes (baked_multimesh.gd), one set per ZONES entry.
## - Which statue stands on the plaza is one line in scenes/landmarks/washington.tscn (no bake needed).
const FOUNTAINS := [Vector2(79, 127.5), Vector2(79, 150.5)]
const EAST_CIRCLE := Vector2(-78.5, 139)
const WALK := 3.0
const AXIS := 4.0
## Walk centrelines (town x, z), drawn as smooth curves through these points:
## name -> [points, width, straight].
const ROUTES := {
	"Arlington gate walk": [[[95.0, 139], [63.0, 139]], AXIS, true],
	"Bridge promenade": [[[43.0, 139], [1.9, 139]], AXIS, true],
	"Charles gate walk": [[[-41.9, 139], [-104.0, 139]], AXIS, true],
	"North fountain gate arm": [[[91.0, 139], [88.0, 142.6], [84.6, 147.4], [79, 150.5]], WALK, false],
	"South fountain gate arm": [[[91.0, 139], [88.0, 135.4], [84.6, 130.6], [79, 127.5]], WALK, false],
	"North fountain statue arm": [[[79, 150.5], [72.5, 151.6], [66.0, 150.4], [60.4, 147.3]], WALK, false],
	"South fountain statue arm": [[[79, 127.5], [72.5, 126.4], [66.0, 127.6], [60.4, 130.7]], WALK, false],
	"North cross walk": [[[53, 149.6], [53, 165.6]], WALK, true],
	"South cross walk": [[[53, 128.4], [53, 111.9]], WALK, true],
	"Lawn cross walk": [[[28, 163.6], [28, 108.6]], WALK, true],
	"North garden walk": [[[95.0, 166], [89, 164.6], [79.4, 162.2], [70, 162.7], [62, 164.7], [53, 165.6], [40, 165.6], [28, 163.6], [18.5, 160.2], [10.0, 155.5]], WALK, false],
	"North fountain garden link": [[[79, 150.5], [79.4, 162.2]], WALK, true],
	"South garden walk": [[[79, 127.5], [77.2, 121.4], [72.2, 116.2], [66.0, 113.4], [53, 111.9], [40, 111.0], [28, 108.6], [17.5, 105.0], [9.8, 103.6]], WALK, false],
	"Playground link": [[[62, 164.7], [62, 172.1]], WALK, true],
	"Farm link": [[[66, 113.4], [66, 109.6]], WALK, true],
	"School gate walk": [[[10, 192.0], [10.4, 184.5], [8.0, 177.0], [2.9, 170.4]], WALK, false],
	"North lawn walk": [[[10.4, 184.5], [20.5, 179.6], [30.0, 172.8], [38.5, 165.7]], WALK, false],
	"Home gate walk": [[[0, 73.0], [-0.4, 79.5], [-3.6, 85.8], [-9.0, 91.0]], WALK, false],
	"Picnic lawn walk": [[[-2.0, 83.4], [4.5, 87.2], [12.5, 87.0], [20.5, 88.6], [26.0, 97.0], [28, 108.6]], WALK, false],
	"Restaurant gate walk": [[[-45, 73.0], [-45.2, 81], [-43.0, 90], [-39.3, 98.9]], WALK, false],
	"Northeast garden walk": [[[-79, 192.0], [-78.0, 188.7], [-71.5, 186.2], [-63.5, 181.5], [-57.4, 173.0], [-55.4, 160], [-58.2, 148.5], [-59.0, 139]], WALK, false],
	"Zoo walk": [[[-78, 126.6], [-78.5, 139]], WALK, true],
	"Chapel walk": [[[-78.5, 139], [-77.2, 148], [-77.2, 158], [-79.0, 168.7]], WALK, false],
	"Gazebo link": [[[-90.5, 139], [-93.4, 142.4], [-95.0, 148.3]], WALK, false],
	"Swan boat landing walk": [[[-50.3, 127], [-47.2, 127]], WALK, true],
}
## The only places where a walk may end, and what it meets there. verify.gd checks each one.
const ENDS := {
	"ring road, Arlington gate": [95.0, 139], "ring road, west crossing": [95.0, 166], "ring road, school crossing": [10, 192.0],
	"ring road, chapel crossing": [-79, 192.0], "ring road, home crossing": [0, 73.0], "ring road, restaurant crossing": [-45, 73.0],
	"ring road, east gate": [-104.0, 139], "bridge, west end": [1.9, 139], "bridge, east end": [-41.9, 139], "playground": [62, 172.1],
	"farm gate": [66, 109.6], "zoo gate": [-78, 126.6], "chapel door": [-79, 168.7], "gazebo": [-95, 148.3], "swan boat dock": [-47.2, 127]}
const RING_WIDTH := 3.2
var garden: Node3D

static func signed_area(shape: PackedVector2Array) -> float:
	var sum := 0.0
	for i in shape.size(): sum += shape[i].cross(shape[(i + 1) % shape.size()])
	return sum * 0.5

static func width_of(title: String) -> float:
	return ROUTES[title][1] if ROUTES.has(title) else (RING_WIDTH if title == "Statue ring" else WALK)
