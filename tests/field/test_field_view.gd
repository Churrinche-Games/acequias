extends GutTest

var _view: FieldView
var _log: Array = []


func before_each() -> void:
	_log = []
	_view = add_child_autofree(FieldView.new())
	_view.size = Vector2(200, 200)
	_view.setup(Field.parse("2c/29", "46/29", 0))
	_view.tapped.connect(func(c: int) -> void: _log.append(["tap", c]))
	_view.held.connect(func(c: int) -> void: _log.append(["hold", c]))
	_view.greened.connect(func() -> void: _log.append(["greened"]))
	_view.vine_greened.connect(func(i: int) -> void: _log.append(["vine", i]))


func _press(at: Vector2, down: bool, button := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = down
	e.position = at
	_view._gui_input(e)


func _move(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	_view._gui_input(e)


func test_tap() -> void:
	_press(Vector2(150, 50), true)
	_view.advance(0.1)
	_press(Vector2(150, 50), false)
	assert_eq(_log, [["tap", 1]])


func test_a_long_press_pins_and_does_not_turn() -> void:
	_press(Vector2(150, 50), true)
	_view.advance(FieldView.HOLD_TIME + 0.05)
	assert_eq(_log, [["hold", 1]], "at once, without waiting for the release")
	_view.advance(1.0)
	_press(Vector2(150, 50), false)
	assert_eq(_log, [["hold", 1]])


func test_the_right_button_pins() -> void:
	_press(Vector2(50, 150), true, MOUSE_BUTTON_RIGHT)
	_press(Vector2(50, 150), false, MOUSE_BUTTON_RIGHT)
	assert_eq(_log, [["hold", 2]])


func test_sliding_off_the_piece_does_nothing() -> void:
	_press(Vector2(50, 50), true)
	_move(Vector2(150, 50))
	_view.advance(1.0)
	_move(Vector2(50, 50))
	_press(Vector2(50, 50), false)
	assert_eq(_log, [])


func test_outside_and_locked() -> void:
	_press(Vector2(250, 50), true)
	_press(Vector2(250, 50), false)
	_view.locked = true
	_press(Vector2(50, 50), true)
	_view.advance(1.0)
	_press(Vector2(50, 50), false)
	assert_eq(_log, [])


func test_a_turned_piece_swings_from_where_it_was() -> void:
	_view.show_state(PackedByteArray([8, 6, 2, 9]), PackedByteArray([0, 0, 0, 0]))
	assert_lt(_view.swing(0), 0.0)
	assert_eq(_view.swing(1), 0.0)
	_view.advance(1.0)
	assert_eq(_view.swing(0), 0.0)


func test_vines_green_one_by_one_then_it_says_so_once() -> void:
	_view.show_state(PackedByteArray([2, 12, 2, 9]), PackedByteArray([0, 0, 0, 0]))
	_view.green()
	assert_true(_view.is_greening())
	_view.advance(10.0)
	_view.advance(10.0)
	assert_eq(_log, [["vine", 0], ["greened"]])
	assert_false(_view.is_greening())


func test_a_tap_skips_the_greening() -> void:
	_view.locked = true
	_view.green()
	_press(Vector2(50, 50), true)
	assert_eq(_log.back(), ["greened"])
	assert_false(_view.is_greening())


func test_nearer_vines_green_first() -> void:
	var library := BoardLibrary.new()
	var f := library.trail(90)
	_view.setup(f)
	_view.show_state(f.solution, f.start.duplicate())
	var order := _view.vines_in_order()
	assert_eq(order.size(), f.vines().size())
	var flow := f.flow(f.solution)
	for i in range(1, order.size()):
		assert_gt(flow.find(order[i]), flow.find(order[i - 1]))


func test_the_grapes_wait_for_the_water() -> void:
	_view.show_state(PackedByteArray([4, 12, 2, 9]), PackedByteArray([0, 0, 0, 0]))
	_view.settle()
	_view.show_state(PackedByteArray([2, 12, 2, 9]), PackedByteArray([0, 0, 0, 0]))
	_view.green()
	_view.advance(0.05)
	assert_eq(_log, [], "the water is still on its way")
	_view.advance(1.0)
	assert_eq(_log[0], ["vine", 0])


func test_skipping_the_greening_fills_the_channels_too() -> void:
	_view.locked = true
	_view.show_state(PackedByteArray([2, 12, 2, 9]), PackedByteArray([0, 0, 0, 0]))
	_view.green()
	_view.finish_greening()
	assert_false(_view.is_moving())
