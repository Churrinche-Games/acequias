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
	vine(on, centre, radius * 2.2, 2 if grapes else 1)


static func _centred(on: CanvasItem, art: Texture2D, centre: Vector2, side: float) -> void:
	on.draw_texture_rect(art, Rect2(centre, Vector2.ZERO).grow(side / 2.0), false)
