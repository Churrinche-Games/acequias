extends "res://tests/screen/screen_test_base.gd"
## Presses sent through the viewport, as the engine does it.


func _mouse(app: App, at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	e.pressed = down
	e.position = at
	e.global_position = at
	app.get_viewport().push_input(e, true)


func _cell(app: App, cell: int) -> Vector2:
	var view := app.play_page().field_view()
	var n := app.play_page().state().field.n
	return (
		view.global_position + (Vector2(cell % n, cell / n) + Vector2(0.5, 0.5)) * view.cell_size()
	)


func test_tap_and_hold_on_the_field() -> void:
	var app := _app()
	await wait_process_frames(3)
	var state := app.play_page().state()
	_mouse(app, _cell(app, 5), true)
	_mouse(app, _cell(app, 5), false)
	assert_eq(state.masks[5], Field.turn(state.field.start[5], 1))
	_mouse(app, _cell(app, 6), true)
	await wait_seconds(FieldView.HOLD_TIME + 0.2)
	_mouse(app, _cell(app, 6), false)
	assert_eq(state.pinned[6], 1)
	assert_eq(state.masks[6], state.field.start[6])


func test_pick_a_board_on_the_trail() -> void:
	_solve_first(3)
	var app := _app()
	await wait_process_frames(4)
	var trail: TrailView = app.page().find_children("*", "TrailView", true, false)[0]
	_mouse(app, trail.global_position + trail.spot(1), true)
	_mouse(app, trail.global_position + trail.spot(1), false)
	assert_not_null(app.play_page())
	assert_string_contains(_texts(app), "Farm 2")


func test_pick_a_day_in_the_calendar() -> void:
	_solve_first(1)
	var app := _app()
	app.show_calendar()
	await wait_process_frames(3)
	var month: MonthView = app.page().find_children("*", "MonthView", true, false)[0]
	var at := month.global_position + month._cell(TODAY).get_center()
	_mouse(app, at, true)
	_mouse(app, at, false)
	assert_not_null(app.play_page())
