class_name Drawings
extends RefCounted
## Every drawing of the game, in one place. The art is made by tools/art/build.mjs into src/art/.
## `s` is always the side of a cell.

const INK := Color("#4a3b2e")
const PAPER := Color("#f1e6d6")
const WATER := Color("#234f70")
const STREAM := Color("#a9cfdd")
const ACCENT := Color("#b5532a")

const SOIL: Array[Texture2D] = [
	preload("res://src/art/soil.svg"), preload("res://src/art/soil-odd.svg")
]
const ROCK: Texture2D = preload("res://src/art/rock.svg")
const TOMA: Texture2D = preload("res://src/art/toma.svg")
const ANDES: Texture2D = preload("res://src/art/mountains.svg")
const CONDOR: Texture2D = preload("res://src/art/condor.svg")
const CONDOR_FLYING: Texture2D = preload("res://src/art/condor-flying.svg")
const CONDOR_SHADOW: Texture2D = preload("res://src/art/condor-shadow.svg")
## The mountains' drawing is 680 wide and this tall; the snow of each peak ends here (field.mjs).
const ANDES_H := 130.0
const SPRINGS: Array[Vector2] = [
	Vector2(120, 78), Vector2(279, 56), Vector2(422, 80), Vector2(563, 70)
]
const VINES: Array[Texture2D] = [
	preload("res://src/art/vine-0.svg"),
	preload("res://src/art/vine-1.svg"),
	preload("res://src/art/vine-2.svg"),
]
## A piece as it is drawn (before turning): the channel, and the water that fills it.
const PIECES := {
	1: [preload("res://src/art/end.svg"), preload("res://src/art/end-water.svg")],
	5: [preload("res://src/art/straight.svg"), preload("res://src/art/straight-water.svg")],
	3: [preload("res://src/art/bend.svg"), preload("res://src/art/bend-water.svg")],
	7: [preload("res://src/art/tee.svg"), preload("res://src/art/tee-water.svg")],
}
## The water's width with and without its dark edge, and a pool's radius as a
## share of that width (field.mjs draws them on 200).
const WATER_W := 0.3
const STREAM_W := 0.265
const POOL_R := 0.74


static func ground(on: CanvasItem, box: Rect2, odd: bool) -> void:
	on.draw_texture_rect(SOIL[1 if odd else 0], box, false)


static func rock(on: CanvasItem, centre: Vector2, s: float) -> void:
	_centred(on, ROCK, centre, s)


## A piece's channel: stone banks and a dry bed, always the same size.
static func channel(on: CanvasItem, centre: Vector2, s: float, mask: int, angle: float) -> void:
	_piece(on, centre, s, mask, angle, 0, Color.WHITE)


## The water that fills a piece's channel; `left` is what remains of it as it drains.
static func water(
	on: CanvasItem, centre: Vector2, s: float, mask: int, angle: float, left := 1.0
) -> void:
	_piece(on, centre, s, mask, angle, 1, Color(1, 1, 1, left))


## Water coming into a piece from side `from`; level: how far it got, 0 to 1.
static func water_front(
	on: CanvasItem, centre: Vector2, s: float, mask: int, from: int, level: float
) -> void:
	var ways: Array[PackedVector2Array] = []
	for to in 4:
		if to != from and mask >> to & 1:
			ways.append(_way(from, to))
	var ends := ways.is_empty()
	if ends:
		ways.append(PackedVector2Array([Vector2(Field.STEP[from]) * 0.5, Vector2.ZERO]))
	# In an end, first the way in and then the pool.
	var along := minf(level * 2.0, 1.0) if ends else level
	var pool := maxf(level * 2.0 - 1.0, 0.0) * POOL_R if ends else 0.0
	for layer: Array in [[WATER, WATER_W], [STREAM, STREAM_W]]:
		var width: float = layer[1] * s
		for way in ways:
			var line := _part(way, along)
			for i in line.size():
				line[i] = centre + line[i] * s
			if line.size() > 1:
				on.draw_polyline(line, layer[0], width, true)
			# A round front, but not beyond the piece.
			if along < 0.85 or ends:
				on.draw_circle(line[-1], width / 2.0, layer[0], true, -1, true)
		if pool > 0.0:
			on.draw_circle(centre, width * pool, layer[0], true, -1, true)


## The middle of the channel from one side to another, with the piece's centre at zero.
static func _way(from: int, to: int) -> PackedVector2Array:
	var a := Vector2(Field.STEP[from]) * 0.5
	var b := Vector2(Field.STEP[to]) * 0.5
	if (from + 2) % 4 == to:
		return PackedVector2Array([a, b])
	var out := PackedVector2Array()
	for i in 13:
		var angle := i / 12.0 * PI / 2.0
		# A quarter of a circle around the corner between both sides.
		out.append(a + b - b * cos(angle) - a * sin(angle))
	return out


static func _part(way: PackedVector2Array, share: float) -> PackedVector2Array:
	var at := clampf(share, 0.0, 1.0) * (way.size() - 1)
	var out := way.slice(0, int(at) + 1)
	if at > int(at):
		out.append(way[int(at)].lerp(way[int(at) + 1], at - int(at)))
	return out


static func _piece(
	on: CanvasItem, centre: Vector2, s: float, mask: int, angle: float, layer: int, tint: Color
) -> void:
	for base: int in PIECES:
		for times in 4:
			if Field.turn(base, times) == mask:
				on.draw_set_transform(centre, times * PI / 2.0 + angle)
				var box := Rect2(Vector2.ZERO, Vector2.ZERO).grow(s / 2.0)
				on.draw_texture_rect(PIECES[base][layer], box, false, tint)
				on.draw_set_transform(Vector2.ZERO)
				return


## stage: 0 bare, 1 in leaf, 2 with grapes.
static func vine(on: CanvasItem, centre: Vector2, s: float, stage: int, grown := 1.0) -> void:
	_centred(on, VINES[stage], centre, s * grown)


## Where the water comes in from above.
static func toma(on: CanvasItem, centre: Vector2, s: float) -> void:
	_centred(on, TOMA, centre, s)


static func pin(on: CanvasItem, corner: Vector2, s: float) -> void:
	var at := corner + Vector2(s, s) * 0.13
	on.draw_circle(at, s * 0.1, PAPER, true, -1, true)
	on.draw_circle(at, s * 0.075, INK, true, -1, true)
	on.draw_circle(at, s * 0.03, PAPER, true, -1, true)


## The Andes, and the stream that comes out of the snow of the nearest peak and runs down its slope to
## the toma at `x`.
static func mountains(on: CanvasItem, size: Vector2, x: float, cell: float) -> void:
	var scale := size.x / 680.0
	var top := size.y - ANDES_H * scale
	on.draw_texture_rect(ANDES, Rect2(0, top, size.x, ANDES_H * scale), false)
	var spring := SPRINGS[0]
	for other in SPRINGS:
		if absf(other.x * scale - x) < absf(spring.x * scale - x):
			spring = other
	var from := Vector2(0, top) + spring * scale
	var bank := PackedVector2Array()
	var water := PackedVector2Array()
	for side: int in [-1, 1]:
		for i in 31:
			var down := (i if side < 0 else 30 - i) / 30.0
			var mid := (
				lerpf(from.x, x, smoothstep(0.0, 1.0, down)) + sin(down * 13.0) * 4.0 * (1.0 - down)
			)
			var y := lerpf(from.y, size.y + 2.0, down)
			var half := lerpf(0.8, cell * 0.05, down * down)
			bank.append(Vector2(mid + side * (half + lerpf(1.0, cell * 0.02, down)), y))
			water.append(Vector2(mid + side * half, y))
	on.draw_colored_polygon(bank, WATER)
	on.draw_colored_polygon(water, STREAM)


static func condor(on: CanvasItem, at: Vector2, size: Vector2, lean: float, flip: bool) -> void:
	on.draw_set_transform(at, -lean if flip else lean, Vector2(-1 if flip else 1, 1))
	on.draw_texture_rect(CONDOR_FLYING, Rect2(-size / 2.0, size), false)
	on.draw_set_transform(Vector2.ZERO)


static func condor_shadow(
	on: CanvasItem, at: Vector2, size: Vector2, lean: float, flip: bool
) -> void:
	on.draw_set_transform(at, -lean if flip else lean, Vector2(-1 if flip else 1, 1))
	on.draw_texture_rect(CONDOR_SHADOW, Rect2(-size / 2.0, size), false, Color(1, 1, 1, 0.28))
	on.draw_set_transform(Vector2.ZERO)


## A solved field, on the trail and in the calendar; with grapes if no hints were used.
static func solved_mark(on: CanvasItem, centre: Vector2, radius: float, grapes: bool) -> void:
	# The vine's foot is in the middle of its drawing, so it fills the upper half.
	var side := radius * 2.7
	vine(on, centre + Vector2(0, side * 0.25), side, 2 if grapes else 1)


static func _centred(on: CanvasItem, art: Texture2D, centre: Vector2, side: float) -> void:
	on.draw_texture_rect(art, Rect2(centre, Vector2.ZERO).grow(side / 2.0), false)
