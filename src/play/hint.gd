class_name Hint
extends RefCounted
## What the hint button shows: a piece, why, and the pieces that explain it.

## turn (to its place, and pin it) or free (a pinned piece that is wrong).
var kind: StringName
var cell: int
var because: PackedInt32Array
var text_key: String


static func from_step(step: LogicStep) -> Hint:
	var h := Hint.new()
	h.kind = &"turn"
	h.cell = step.cell
	h.because = step.because
	h.text_key = "HINT_%s" % step.reason
	return h


static func wrong_pin(at: int) -> Hint:
	var h := Hint.new()
	h.kind = &"free"
	h.cell = at
	h.text_key = "HINT_WRONG_PIN"
	return h
