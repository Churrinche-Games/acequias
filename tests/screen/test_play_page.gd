extends "res://tests/screen/screen_test_base.gd"


func test_hint_shows_then_applies() -> void:
	var app := _app()
	_press(app, "Hint")
	assert_not_null(app.play_page().field_view().hint)
	assert_true(app.play_page().state().is_untouched())
	_press(app, "Do it")
	assert_null(app.play_page().field_view().hint)
	assert_eq(app.play_page().state().pinned.count(1), 1)


func test_a_tap_puts_the_hint_away() -> void:
	var app := _app()
	_press(app, "Hint")
	app.play_page().tap(3)
	assert_null(app.play_page().field_view().hint)
	assert_not_null(_button(app, "Hint"))


func test_hints_alone_solve_a_board_without_grapes() -> void:
	var app := _app()
	for i in 60:
		if app.sheet():
			break
		app.play_page().press_hint()
	assert_not_null(app.sheet())
	assert_false(GameStore.new(path).trail_grapes(0))
	assert_true(GameStore.new(path).trail_solved(0))


func test_restart_asks_first() -> void:
	var app := _app()
	app.play_page().tap(3)
	_press(app, "Restart")
	assert_false(app.play_page().state().is_untouched())
	_press(app.sheet(), "Restart")
	assert_true(app.play_page().state().is_untouched())


func test_undo_button() -> void:
	var app := _app()
	assert_true(_button(app, "Undo").disabled)
	app.play_page().tap(3)
	_press(app, "Undo")
	assert_true(app.play_page().state().is_untouched())


func test_keyboard() -> void:
	var page := _app().play_page()
	page.key(KEY_RIGHT)
	page.key(KEY_DOWN)
	page.key(KEY_RIGHT)
	assert_eq(page.field_view().cursor, 5)
	assert_eq(page.state().masks[5], page.state().field.start[5])
	page.key(KEY_SPACE)
	assert_eq(page.state().masks[5], Field.turn(page.state().field.start[5], 1))
	page.key(KEY_P)
	assert_eq(page.state().pinned[5], 1)
	page.key(KEY_U)
	assert_eq(page.state().pinned[5], 0)


func test_a_pinned_piece_stays_until_it_is_freed() -> void:
	var page := _app().play_page()
	page.pin(5)
	page.tap(5)
	assert_eq(page.state().masks[5], page.state().field.start[5])
	page.pin(5)
	page.tap(5)
	assert_ne(page.state().masks[5], page.state().field.start[5])


func test_restart_and_settings_wait_for_the_vines() -> void:
	var app := _app()
	app.instant_win = false
	_solve(app)
	_press(app, "Restart")
	assert_null(app.sheet())
	app.show_settings()
	assert_null(app.sheet())
	app.play_page().field_view().finish_greening()
	assert_string_contains(_texts(app.sheet()), "The vineyard is green!")
