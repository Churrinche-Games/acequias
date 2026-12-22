class_name FieldView
extends Control
## Draws a field and turns touches into taps (turn) and long presses (pin).

signal tapped(cell: int)
signal held(cell: int)
## Once solved: each vine's grapes, counting from 0; then, once, all of them.
signal vine_greened(index: int)
signal greened

const HOLD_TIME := 0.4
const SWING_TIME := 0.12
## The greening: from one vine to the next (less when there are many), one vine, and a last look.
const GREEN_EVERY := 0.13
const GREEN_ALL := 1.4
const GREEN_TIME := 0.35
const GREEN_HOLD := 0.6
## Over everything a hint is not about.
const SHADE := Color("#3f3128", 0.55)

## The hint on show, or null.
var hint: Hint:
	set(value):
		hint = value
		queue_redraw()
## Pieces to point out.
var marked := PackedInt32Array():
	set(value):
		marked = value
		queue_redraw()
## The keyboard's cell, or -1.
var cursor := -1:
	set(value):
		cursor = value
		queue_redraw()
## A solved field takes no taps.
var locked := false

var _field: Field
var _masks: PackedByteArray
var _pinned: PackedByteArray
var _water := WaterFlow.new()
## Cells still swinging to their place: how far they have to go, in radians.
var _swings := {}
var _pressed_cell := -1
var _pressed_for := 0.0
var _order := PackedInt32Array()
## Seconds into the greening; -1 before it.
var _green_age := -1.0
var _greening := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(false)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func setup(f: Field) -> void:
	_field = f
	_masks = f.start.duplicate()
	_pinned.resize(f.n * f.n)
	_water.settle(f, _masks)
	queue_redraw()


func show_state(masks: PackedByteArray, pinned: PackedByteArray) -> void:
	for cell in masks.size():
		if masks[cell] == _masks[cell]:
			continue
		if masks[cell] == Field.turn(_masks[cell], 1):
			_swings[cell] = -PI / 2.0
		elif _masks[cell] == Field.turn(masks[cell], 1):
			_swings[cell] = PI / 2.0
	_masks = masks.duplicate()
	_pinned = pinned.duplicate()
	_water.run(_field, _masks)
	set_process(true)
	queue_redraw()


## Everything in place at once: a field that opens as it was left.
func settle() -> void:
	_swings.clear()
	_water.settle(_field, _masks)
	queue_redraw()


## Whether a piece or the water is on its way.
func is_moving() -> bool:
	return not _swings.is_empty() or _water.is_moving()


func cell_size() -> float:
	return minf(size.x, size.y) / _field.n if _field else 0.0


## The cell under a point in local coordinates, or -1 outside.
func cell_at(local: Vector2) -> int:
	var s := cell_size()
	var side := s * _field.n
	if local.x < 0 or local.y < 0 or local.x >= side or local.y >= side:
		return -1
	return int(local.y / s) * _field.n + int(local.x / s)


## How far a piece still has to swing.
func swing(cell: int) -> float:
	return _swings.get(cell, 0.0)


func _gui_input(event: InputEvent) -> void:
	if _field == null:
		return
	if locked:
		_pressed_cell = -1
		if event is InputEventMouseButton and event.pressed:
			finish_greening()
		return
	if event is InputEventMouseMotion:
		if _pressed_cell >= 0 and cell_at(event.position) != _pressed_cell:
			_pressed_cell = -1
	elif event is InputEventMouseButton:
		var cell := cell_at(event.position)
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed and cell >= 0:
				held.emit(cell)
		elif event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_pressed_cell = cell
			_pressed_for = 0.0
			set_process(true)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			var pressed := _pressed_cell
			_pressed_cell = -1
			if pressed >= 0:
				tapped.emit(pressed)


## The vines, in the order the water reaches them.
func vines_in_order() -> PackedInt32Array:
	var out := PackedInt32Array()
	for cell in _field.flow(_masks):
		if _field.is_vine(cell):
			out.append(cell)
	return out


## The grapes come out, one vine after another.
func green() -> void:
	_order = vines_in_order()
	_green_age = 0.0
	_greening = true
	set_process(true)


func is_greening() -> bool:
	return _greening


func finish_greening() -> void:
	if _greening:
		_greening = false
		_green_age = _green_length()
		settle()
		queue_redraw()
		greened.emit()


func _green_step() -> float:
	return minf(GREEN_EVERY, GREEN_ALL / maxi(1, _order.size()))


func _green_length() -> float:
	return _order.size() * _green_step() + GREEN_TIME + GREEN_HOLD


## Moves everything on by dt seconds (every frame; tests call it directly).
func advance(dt: float) -> void:
	for cell: int in _swings.keys():
		_swings[cell] = move_toward(_swings[cell], 0.0, PI / 2.0 * dt / SWING_TIME)
		if _swings[cell] == 0.0:
			_swings.erase(cell)
	if _pressed_cell >= 0:
		_pressed_for += dt
		if _pressed_for >= HOLD_TIME:
			var cell := _pressed_cell
			_pressed_cell = -1
			held.emit(cell)
	# The grapes wait for the water.
	var late := dt - _water.time_left()
	_water.advance(dt)
	if _greening and late > 0.0:
		var before := ceili(_green_age / _green_step())
		_green_age += late
		for i in range(before, mini(ceili(_green_age / _green_step()), _order.size())):
			vine_greened.emit(i)
		if _green_age >= _green_length():
			finish_greening()
	queue_redraw()


func _process(delta: float) -> void:
	advance(delta)
	set_process(_greening or _pressed_cell >= 0 or is_moving())


func _cell_rect(cell: int) -> Rect2:
	var s := cell_size()
	return Rect2(Vector2(cell % _field.n, cell / _field.n) * s, Vector2(s, s))


func _draw() -> void:
	if _field == null:
		return
	var s := cell_size()
	for cell in _field.n * _field.n:
		Drawings.ground(self, _cell_rect(cell), (cell % _field.n + cell / _field.n) % 2 == 1)
	for cell in _field.n * _field.n:
		if not _field.is_rock(cell):
			Drawings.channel(self, _cell_rect(cell).get_center(), s, _masks[cell], swing(cell))
	for cell in _field.n * _field.n:
		if not _field.is_rock(cell):
			_draw_water(cell, _cell_rect(cell).get_center(), s)
	for cell in _field.n * _field.n:
		var box := _cell_rect(cell)
		if _field.is_rock(cell):
			Drawings.rock(self, box.get_center(), s)
		elif cell == _field.toma:
			Drawings.toma(self, box.get_center(), s)
		elif _field.is_vine(cell):
			_draw_vine(cell, box.get_center(), s)
		if _pinned[cell] and _green_age < 0.0:
			Drawings.pin(self, box.position, s)
	var side := s * _field.n
	draw_rect(Rect2(0, 0, side, side), Drawings.INK, false, maxf(3.0, s * 0.05))
	if hint == null:
		for cell in marked:
			draw_rect(_cell_rect(cell).grow(-s * 0.05), Drawings.ACCENT, false, maxf(3.0, s * 0.05))
	_draw_hint(s)
	if cursor >= 0:
		draw_rect(_cell_rect(cursor).grow(-s * 0.05), Drawings.INK, false, maxf(3.0, s * 0.06))


func _draw_water(cell: int, centre: Vector2, s: float) -> void:
	var level := _water.level(cell)
	if level == 1.0:
		Drawings.water(self, centre, s, _masks[cell], swing(cell))
	elif level > 0.0:
		Drawings.water_front(self, centre, s, _masks[cell], _water.entry(cell), level)
	elif _water.left_over(cell) > 0.0:
		Drawings.water(self, centre, s, _masks[cell], swing(cell), _water.left_over(cell))


func _draw_vine(cell: int, centre: Vector2, s: float) -> void:
	var i := _order.find(cell)
	var age := (
		(_green_age - i * _green_step()) / GREEN_TIME if _green_age >= 0.0 and i >= 0 else 0.0
	)
	if age <= 0.0:
		Drawings.vine(self, centre, s, 1 if _water.level(cell) == 1.0 else 0)
		return
	# A little overshoot.
	var t := minf(age, 1.0) - 1.0
	Drawings.vine(self, centre, s, 2, 1.0 + 0.66 * t * t * t + 0.36 * t * t)


func _draw_hint(s: float) -> void:
	if hint == null:
		return
	for cell in _field.n * _field.n:
		if cell != hint.cell and not hint.because.has(cell):
			draw_rect(_cell_rect(cell), SHADE)
	var box := _cell_rect(hint.cell).grow(-s * 0.05)
	draw_rect(box, Drawings.ACCENT, false, maxf(4.0, s * 0.08))
