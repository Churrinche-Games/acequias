class_name Drawings
extends RefCounted
## Every drawing of the game, in one place. These are plain stand-ins: the final art replaces what is
## in here and nothing else. `s` is always the side of a cell.

const INK := Color("#4a3b2e")
const PAPER := Color("#f1e6d6")
const EARTH: Array[Color] = [Color("#dcc6a3"), Color("#d6bf9a")]
const DRY := Color("#a58a68")
const CRACK := Color("#7d654a")
const WATER := Color("#3f87b5")
const FOAM := Color("#cfe6f2")
const LEAF := Color("#5f8b3a")
const GRAPE := Color("#6b3a78")
const STONE := Color("#b3a99c")
const SNOW := Color("#fbf7f0")
const ACCENT := Color("#b5532a")


static func ground(on: CanvasItem, box: Rect2, odd: bool) -> void:
	on.draw_rect(box, EARTH[1 if odd else 0])


static func rock(on: CanvasItem, centre: Vector2, s: float) -> void:
	var points := PackedVector2Array()
	for i in 7:
		var far := s * (0.36 if i % 2 else 0.30)
		points.append(centre + Vector2.from_angle(TAU * i / 7.0 + 0.3) * far)
	on.draw_colored_polygon(points, STONE)
	points.append(points[0])
	on.draw_polyline(points, INK, maxf(2.0, s * 0.03), true)


## The channels of a piece. Dry and wet differ in width, edge and marks too, not only in colour.
static func channel(
	on: CanvasItem, centre: Vector2, s: float, mask: int, angle: float, wet: bool
) -> void:
	var bank := s * (0.36 if wet else 0.26)
	var bed := s * (0.25 if wet else 0.19)
	for layer: Array in [[bank, INK if wet else CRACK], [bed, WATER if wet else DRY]]:
		on.draw_circle(centre, layer[0] / 2.0, layer[1], true, -1, true)
		for k in 4:
			if mask >> k & 1:
				on.draw_line(centre, centre + _way(k, angle) * s * 0.5, layer[1], layer[0])
	for k in 4:
		if not mask >> k & 1:
			continue
		var way := _way(k, angle)
		var side := way.orthogonal() * bed
		if wet:
			on.draw_line(
				centre + way * s * 0.08, centre + way * s * 0.44, FOAM, maxf(1.5, s * 0.035), true
			)
		else:
			for step: float in [0.2, 0.38]:
				var at := centre + way * s * step
				on.draw_line(at - side * 0.4, at + side * 0.25, CRACK, maxf(1.0, s * 0.025), true)


## stage: 0 bare, 1 in leaf, 2 with grapes.
static func vine(on: CanvasItem, centre: Vector2, s: float, stage: int, grown := 1.0) -> void:
	var thick := maxf(2.0, s * 0.055)
	var foot := centre + Vector2(0, s * 0.24)
	var fork := centre + Vector2(0, -s * 0.02)
	on.draw_line(foot, fork, INK, thick * 1.4, true)
	for x: float in [-0.2, 0.0, 0.2]:
		on.draw_line(fork, centre + Vector2(x, -0.24) * s, INK, thick, true)
	if stage == 0:
		return
	for spot: Vector2 in [
		Vector2(-0.2, -0.14), Vector2(0.2, -0.14), Vector2(0, -0.26), Vector2(0, -0.06)
	]:
		var at := centre + spot * s
		on.draw_circle(at, s * 0.155 * grown, INK, true, -1, true)
		on.draw_circle(at, s * 0.125 * grown, LEAF, true, -1, true)
	if stage == 2:
		for spot: Vector2 in [
			Vector2(-0.08, 0.0),
			Vector2(0.08, 0.0),
			Vector2(0, 0.0),
			Vector2(-0.04, 0.09),
			Vector2(0.04, 0.09),
			Vector2(0, 0.17)
		]:
			on.draw_circle(centre + spot * s, s * 0.055 * grown, GRAPE, true, -1, true)


## Where the water comes in from above.
static func toma(on: CanvasItem, centre: Vector2, s: float) -> void:
	on.draw_line(centre + Vector2(0, -s * 0.5), centre, INK, s * 0.2)
	on.draw_line(centre + Vector2(0, -s * 0.5), centre, WATER, s * 0.12)
	on.draw_circle(centre, s * 0.25, INK, true, -1, true)
	on.draw_circle(centre, s * 0.2, WATER, true, -1, true)
	on.draw_circle(centre, s * 0.09, FOAM, true, -1, true)


static func pin(on: CanvasItem, corner: Vector2, s: float) -> void:
	var at := corner + Vector2(s, s) * 0.16
	on.draw_circle(at, s * 0.1, INK, true, -1, true)
	on.draw_circle(at, s * 0.065, PAPER, true, -1, true)


## The Andes, with the stream that comes down to the toma at `x`.
static func mountains(on: CanvasItem, size: Vector2, x: float, cell: float) -> void:
	var peaks: Array[Vector2] = [
		Vector2(0.12, 0.35),
		Vector2(0.32, 0.05),
		Vector2(0.55, 0.25),
		Vector2(0.76, 0.0),
		Vector2(0.93, 0.3)
	]
	for p in peaks:
		var top := p * size
		var half := (size.y - top.y) * 0.95
		on.draw_colored_polygon(
			PackedVector2Array(
				[
					top,
					Vector2(minf(size.x, top.x + half), size.y),
					Vector2(maxf(0, top.x - half), size.y)
				]
			),
			DRY
		)
		var cap := size.y * 0.24
		on.draw_colored_polygon(
			PackedVector2Array(
				[
					top,
					top + Vector2(cap * 0.9, cap),
					top + Vector2(0, cap * 0.7),
					top + Vector2(-cap * 0.9, cap)
				]
			),
			SNOW
		)
	var stream := PackedVector2Array(
		[Vector2(x, size.y * 0.45), Vector2(x + cell * 0.12, size.y * 0.65), Vector2(x, size.y)]
	)
	on.draw_polyline(stream, INK, cell * 0.2, true)
	on.draw_polyline(stream, WATER, cell * 0.12, true)


## A solved field, on the trail and in the calendar; with grapes if no hints were used.
static func solved_mark(on: CanvasItem, centre: Vector2, radius: float, grapes: bool) -> void:
	vine(on, centre, radius * 2.0, 2 if grapes else 1)


static func _way(side: int, angle: float) -> Vector2:
	return Vector2.UP.rotated(side * PI / 2.0 + angle)
