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
const VINES: Array[Texture2D] = [
	preload("res://src/art/vine-0.svg"),
	preload("res://src/art/vine-1.svg"),
	preload("res://src/art/vine-2.svg"),
]
## A piece as it is drawn (before turning), dry and wet.
const PIECES := {
	1: [preload("res://src/art/end-dry.svg"), preload("res://src/art/end-wet.svg")],
	5: [preload("res://src/art/straight-dry.svg"), preload("res://src/art/straight-wet.svg")],
	3: [preload("res://src/art/bend-dry.svg"), preload("res://src/art/bend-wet.svg")],
	7: [preload("res://src/art/tee-dry.svg"), preload("res://src/art/tee-wet.svg")],
}


static func ground(on: CanvasItem, box: Rect2, odd: bool) -> void:
	on.draw_texture_rect(SOIL[1 if odd else 0], box, false)


static func rock(on: CanvasItem, centre: Vector2, s: float) -> void:
	_centred(on, ROCK, centre, s)


## The channels of a piece. Dry and wet differ in width, edge and marks too, not only in colour.
static func channel(
	on: CanvasItem, centre: Vector2, s: float, mask: int, angle: float, wet: bool
) -> void:
	for base: int in PIECES:
		for times in 4:
			if Field.turn(base, times) == mask:
				on.draw_set_transform(centre, times * PI / 2.0 + angle)
				_centred(on, PIECES[base][1 if wet else 0], Vector2.ZERO, s)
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


## The Andes, with a condor over them and the stream that comes down to the toma at `x`.
static func mountains(on: CanvasItem, size: Vector2, x: float, cell: float) -> void:
	var tall := size.x * 130.0 / 680.0
	on.draw_texture_rect(ANDES, Rect2(0, size.y - tall, size.x, tall), false)
	# The stream winds down and widens.
	var bank := PackedVector2Array()
	var water := PackedVector2Array()
	for side: int in [-1, 1]:
		for i in 25:
			var down := (i if side < 0 else 24 - i) / 24.0
			var mid := x + sin(down * 9.0) * 9.0 * (1.0 - down)
			var half := lerpf(2.0, cell * 0.09, down)
			var y := size.y - tall * 0.5 * (1.0 - down) + (2.0 if down == 1.0 else 0.0)
			bank.append(Vector2(mid + side * (half + 2.5), y))
			water.append(Vector2(mid + side * half, y))
	on.draw_colored_polygon(bank, WATER)
	on.draw_colored_polygon(water, STREAM)
	# In the open sky, beside the count.
	on.draw_texture_rect(CONDOR_FLYING, Rect2(size.x - 172, -62, 140, 84), false)


## A solved field, on the trail and in the calendar; with grapes if no hints were used.
static func solved_mark(on: CanvasItem, centre: Vector2, radius: float, grapes: bool) -> void:
	vine(on, centre, radius * 2.2, 2 if grapes else 1)


static func _centred(on: CanvasItem, art: Texture2D, centre: Vector2, side: float) -> void:
	on.draw_texture_rect(art, Rect2(centre, Vector2.ZERO).grow(side / 2.0), false)
