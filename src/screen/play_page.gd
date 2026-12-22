class_name PlayPage
extends Page
## A board being played: the board, a line of text (the lesson or the hint) and the tools.

## After every move.
signal changed
signal solved
## The vines are green: time for the win sheet.
signal celebrated
signal sounded(effect: StringName)
signal restart_pressed

## How many steps the water and the vines' notes have.
const WATERS := 5
const VINE_NOTES := 10
const COUNT_H := 42.0
const TEXT_H := 156.0
## The mountains above the field.
const PEAKS_H := 130.0
## More sky for the condor where there is height to spare.
const SKY_H := 70.0
## Everything but the board, gaps included.
const CHROME := HEADER_H + COUNT_H + TEXT_H + PEAKS_H + BUTTON_H + GAP * 6

var _state: PlayState
var _lesson: String
var _view: FieldView
var _peaks: Control
var _condor: CondorView
var _count: Label
var _text: Label
var _undo: Button
var _hint: Button
## Channels with water after the last move.
var _wet := 0


func setup(state: PlayState, title: String, lesson: String) -> void:
	_state = state
	_lesson = lesson
	_add_header(title, true)
	_add_spacer()
	_count = _new_label("")
	_count.custom_minimum_size = Vector2(0, COUNT_H)
	add_child(_count)
	_view = FieldView.new()
	_view.setup(state.field)
	_view.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_view.tapped.connect(tap)
	_view.held.connect(pin)
	_view.vine_greened.connect(_sound_vine)
	_view.greened.connect(celebrated.emit)
	# The mountains stand right on the field.
	var land := VBoxContainer.new()
	land.add_theme_constant_override("separation", 0)
	land.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(land)
	var peaks := Control.new()
	peaks.custom_minimum_size = Vector2(0, PEAKS_H)
	peaks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	peaks.draw.connect(
		func() -> void:
			var cell := peaks.size.x / state.field.n
			Drawings.mountains(peaks, peaks.size, (state.field.toma + 0.5) * cell, cell)
	)
	land.add_child(peaks)
	land.add_child(_view)
	_peaks = peaks
	_condor = CondorView.new()
	# A child of the mountains, drawn over the field too: it isn't cut at their edge.
	_condor.z_index = 1
	peaks.add_child(_condor)
	for part: Control in [peaks, _view]:
		part.resized.connect(
			func() -> void:
				_condor.size = peaks.size + Vector2(0, _view.size.y)
				_condor.sky = Rect2(Vector2.ZERO, peaks.size)
		)
	# A plain Control keeps the text's height from pushing the page: before its first layout, a
	# wrapping label asks for a line per word.
	var text_box := Control.new()
	text_box.custom_minimum_size = Vector2(0, TEXT_H)
	add_child(text_box)
	_text = _new_label("", 28)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	text_box.add_child(_text)
	_add_spacer()
	var tools := _add_row(BUTTON_H)
	_undo = _new_button(tr("UNDO"), undo)
	_hint = _new_button(tr("HINT"), press_hint)
	for b: Button in [_undo, _hint, _new_button(tr("RESTART"), restart_pressed.emit)]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tools.add_child(b)
	_view.locked = state.is_solved()
	_refresh()
	_view.settle()


## The board is square and as large as fits.
func fit(room: Vector2) -> void:
	var side := maxf(0.0, minf(room.x, room.y - CHROME))
	_view.custom_minimum_size = Vector2(side, side)
	_peaks.custom_minimum_size.y = PEAKS_H + clampf(room.y - CHROME - side, 0.0, SKY_H)


func state() -> PlayState:
	return _state


func field_view() -> FieldView:
	return _view


func tap(cell: int) -> void:
	if _view.locked or _state.field.is_rock(cell):
		return
	if _state.turn(cell):
		sounded.emit(&"turn")
		_sound_water()
		_moved()
	else:
		sounded.emit(&"stuck")


func pin(cell: int) -> void:
	if not _view.locked and _state.toggle_pin(cell):
		sounded.emit(&"pin")
		_moved()


func undo() -> void:
	if not _view.locked and _state.undo():
		sounded.emit(&"undo")
		_moved()


## Greens the vines of a solved field; `at_once` skips the show.
func celebrate(at_once: bool) -> void:
	_view.green()
	_condor.sweep()
	if at_once:
		_view.finish_greening()


func restart() -> void:
	_state.restart()
	_view.locked = false
	_moved()


## The first press explains the next step, the second takes it.
func press_hint() -> void:
	if _view.locked:
		return
	if _view.hint:
		_state.apply(_view.hint)
		sounded.emit(&"turn" if _view.hint.kind == &"turn" else &"pin")
		_sound_water()
		_moved()
		return
	_view.hint = _state.hint()
	sounded.emit(&"hint")
	_refresh()
	changed.emit()


## True if there was a hint to put away.
func close_hint() -> bool:
	if _view.hint == null:
		return false
	_view.hint = null
	_refresh()
	return true


func key(code: Key) -> void:
	var n := _state.field.n
	var arrows := {
		KEY_LEFT: Vector2i.LEFT,
		KEY_RIGHT: Vector2i.RIGHT,
		KEY_UP: Vector2i.UP,
		KEY_DOWN: Vector2i.DOWN
	}
	if arrows.has(code):
		# The first arrow only shows where the cursor is.
		if _view.cursor < 0:
			_view.cursor = 0
			return
		var at: Vector2i = Vector2i(_view.cursor % n, _view.cursor / n) + arrows[code]
		at = at.clamp(Vector2i.ZERO, Vector2i(n - 1, n - 1))
		_view.cursor = at.y * n + at.x
		return
	match code:
		KEY_SPACE, KEY_ENTER:
			if _view.cursor >= 0:
				tap(_view.cursor)
		KEY_P:
			if _view.cursor >= 0:
				pin(_view.cursor)
		KEY_U:
			undo()
		KEY_H:
			press_hint()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed:
		return
	if event.keycode == KEY_Z and event.is_command_or_control_pressed():
		undo()
	else:
		key(event.keycode)


## The fuller the field, the fuller the sound.
static func water_sound(wet: int, pieces: int) -> StringName:
	return StringName("water_%d" % clampi(ceili(float(wet) * WATERS / pieces), 1, WATERS))


## The notes climb to the top one with any number of vines; when there are more vines than notes,
## some have none (&"").
static func vine_sound(index: int, count: int) -> StringName:
	var note := (index + 1) * VINE_NOTES / count
	return StringName("vine_%d" % note) if note > index * VINE_NOTES / count else &""


func _sound_water() -> void:
	var now := _state.wet().count(1)
	if now > _wet:
		sounded.emit(water_sound(now, _state.field.pieces()))


func _sound_vine(index: int) -> void:
	var note := vine_sound(index, _state.field.vines().size())
	if note:
		sounded.emit(note)


func _moved() -> void:
	_view.hint = null
	_refresh()
	var done := _state.is_solved()
	_view.locked = done
	changed.emit()
	if done:
		solved.emit()


func _refresh() -> void:
	_view.show_state(_state.masks, _state.pinned)
	_view.marked = _state.left_dry()
	_wet = _state.wet().count(1)
	_count.text = tr("CHANNELS_COUNT") % [_wet, _state.field.pieces()]
	_undo.disabled = not _state.can_undo()
	_hint.text = tr("HINT_APPLY" if _view.hint else "HINT")
	var key := _lesson
	if _view.hint:
		key = _view.hint.text_key
	elif not _view.marked.is_empty():
		key = "LEFT_DRY"
	_text.text = tr(key) if key else ""
