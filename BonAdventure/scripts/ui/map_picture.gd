extends Control
## A piece of the drawn town map with round corners and a white rim: a place's little picture in
## the journal (vocabulary_book.gd, 24 Dec 2026). The piece is cut at run time from
## assets/maps/town_map.png with data/town_map.json, so it follows a newly baked map.
const BonStyle := preload("res://scripts/ui/bon_style.gd")
const GuideArrow := preload("res://scripts/ui/guide_arrow.gd")
const IMAGE := "res://assets/maps/town_map.png"
## Room around a building's own picture, as a share of its size.
const ROOM := 0.12

var map: Texture2D
## What to show, 0 to 1 on the map; draws nothing without an area.
var part := Rect2()
var radius := 10.0
var rim := 3.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func show_part(texture: Texture2D, piece: Rect2) -> void:
	if map == texture and part == piece:
		return
	map = texture
	part = piece
	queue_redraw()

## The piece with a building's own picture (a key of town_map.json "pictures"); empty if it has none.
static func building(id: String) -> Rect2:
	var r: Array = GuideArrow.data().get("pictures", {}).get(id, [])
	return Rect2(r[0], r[1], r[2], r[3]).grow_individual(r[2] * ROOM, r[3] * ROOM, r[2] * ROOM, r[3] * ROOM) if r.size() == 4 else Rect2()

## The piece round a spot: [x, z, width] in town metres.
static func spot(at: Array) -> Rect2:
	var frame: Dictionary = GuideArrow.data().get("frame", {})
	if frame.is_empty():
		return Rect2()
	var wide := float(frame.west) - float(frame.east)
	var tall := float(frame.north) - float(frame.south)
	var middle := Vector2((float(frame.west) - float(at[0])) / wide, (float(frame.north) - float(at[1])) / tall)
	var width := float(at[2]) / wide
	return Rect2(middle - Vector2(width, width) * 0.5, Vector2(width, width))

func _draw() -> void:
	if map == null or not part.has_area() or size.x < 1.0 or size.y < 1.0:
		return
	# Widened or heightened to this control's shape, then kept inside the map.
	var pixels := map.get_size()
	var cut := Rect2(part.position * pixels, part.size * pixels)
	var shape := size.x / size.y
	var wanted := Vector2(maxf(cut.size.x, cut.size.y * shape), maxf(cut.size.y, cut.size.x / shape))
	wanted *= minf(1.0, minf(pixels.x / wanted.x, pixels.y / wanted.y))
	cut = Rect2(cut.get_center() - wanted * 0.5, wanted)
	cut.position = cut.position.clamp(Vector2.ZERO, pixels - cut.size)
	var round_by := minf(radius, minf(size.x, size.y) * 0.5)
	var outline := PackedVector2Array()
	var spots := PackedVector2Array()
	var inner := Rect2(Vector2.ZERO, size).grow(-round_by)
	for corner in 4:
		var middle: Vector2 = [inner.position, Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)][corner]
		for i in 7:
			var point := middle + Vector2.from_angle(PI + (corner + i / 6.0) * PI * 0.5) * round_by
			outline.append(point)
			spots.append((cut.position + point / size * cut.size) / pixels)
	draw_colored_polygon(outline, Color.WHITE, spots, map)
	var edge := BonStyle.flat(Color.WHITE, roundi(round_by), maxi(1, roundi(rim)), false, BonStyle.SKY_EDGE)
	edge.draw_center = false
	draw_style_box(edge, Rect2(Vector2.ZERO, size))
