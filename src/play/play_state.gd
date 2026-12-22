class_name PlayState
extends RefCounted
## A field being played: how each piece is turned, the pinned ones, undo and hints.

var field: Field
var masks: PackedByteArray
## 1 for each pinned piece: it doesn't turn until it is freed.
var pinned := PackedByteArray()
var hints_used := false

## [masks, pinned] before each move.
var _history: Array[Array] = []


static func start(f: Field) -> PlayState:
	var s := PlayState.new()
	s.field = f
	s.masks = f.start.duplicate()
	s.pinned.resize(f.n * f.n)
	return s


## A quarter turn clockwise. False if the piece can't turn.
func turn(cell: int) -> bool:
	if field.is_rock(cell) or pinned[cell]:
		return false
	_remember()
	masks[cell] = Field.turn(masks[cell], 1)
	return true


func toggle_pin(cell: int) -> bool:
	if field.is_rock(cell):
		return false
	_remember()
	pinned[cell] = 1 - pinned[cell]
	return true


func undo() -> bool:
	if _history.is_empty():
		return false
	var last: Array = _history.pop_back()
	masks = last[0]
	pinned = last[1]
	return true


func can_undo() -> bool:
	return not _history.is_empty()


func restart() -> void:
	masks = field.start.duplicate()
	pinned.fill(0)
	hints_used = false
	_history.clear()


func is_untouched() -> bool:
	return masks == field.start and pinned.count(1) == 0


func wet() -> PackedByteArray:
	return field.wet(masks)


## With water in every piece there are no loops or leaks: the ends are just enough for that.
func is_solved() -> bool:
	return wet().count(1) == field.pieces()


func watered_vines() -> int:
	var water := wet()
	var count := 0
	for cell in field.vines():
		count += water[cell]
	return count


## The dry pieces, once every vine has water: what is missing in a field that looks finished.
func left_dry() -> PackedInt32Array:
	var out := PackedInt32Array()
	if watered_vines() < field.vines().size():
		return out
	var water := wet()
	for cell in water.size():
		if not water[cell] and not field.is_rock(cell):
			out.append(cell)
	return out


## The next piece a person could settle; a wrong pin comes first. Null once solved.
func hint() -> Hint:
	if is_solved():
		return null
	hints_used = true
	var settled := PackedInt32Array()
	for cell in pinned.size():
		if not pinned[cell]:
			continue
		if masks[cell] != field.solution[cell]:
			return Hint.wrong_pin(cell)
		settled.append(cell)
	for step in Logic.explain(field, settled):
		if masks[step.cell] != field.solution[step.cell]:
			return Hint.from_step(step)
	return null


func apply(h: Hint) -> void:
	_remember()
	if h.kind == &"free":
		pinned[h.cell] = 0
	else:
		masks[h.cell] = field.solution[h.cell]
		pinned[h.cell] = 1


func to_dict() -> Dictionary:
	var pins: Array[int] = []
	for cell in pinned.size():
		if pinned[cell]:
			pins.append(cell)
	return {"masks": Array(masks), "pins": pins, "hints": hints_used}


## Undo history is not kept. Pieces that aren't this field's give a fresh start.
static func from_dict(f: Field, data: Dictionary) -> PlayState:
	var s := PlayState.start(f)
	var saved: Variant = data.get("masks")
	if not saved is Array or saved.size() != f.n * f.n:
		return s
	var turned := PackedByteArray()
	for cell in f.n * f.n:
		var mask := _number(saved[cell])
		var fits := false
		for times in 4:
			fits = fits or Field.turn(f.solution[cell], times) == mask
		if not fits:
			return s
		turned.append(mask)
	s.masks = turned
	var pins: Variant = data.get("pins")
	for item: Variant in pins if pins is Array else []:
		var cell := _number(item)
		if cell >= 0 and cell < f.n * f.n and not f.is_rock(cell):
			s.pinned[cell] = 1
	s.hints_used = data.get("hints") is bool and data.hints
	return s


static func _number(value: Variant) -> int:
	return int(value) if value is int or value is float else -1


func _remember() -> void:
	_history.append([masks.duplicate(), pinned.duplicate()])
