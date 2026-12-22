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


## Juan's board, 2026-12-22: every vine has water and nothing leaks, but six channels are dry. It
## looked finished and the game said nothing.
func test_all_vines_wet_with_dry_channels_says_what_is_missing() -> void:
	_solve_first(1)
	var masks := [
		[9, 6, 6, 10, 12, 4],
		[5, 6, 9, 2, 13, 5],
		[10, 3, 12, 4, 3, 13],
		[9, 3, 7, 13, 2, 9],
		[6, 10, 9, 5, 2, 12],
		[3, 10, 8, 3, 10, 9],
	]
	var flat: Array = []
	for row: Array in masks:
		flat.append_array(row)
	GameStore.new(path).save_progress(App.day_id(TODAY + 1), {"masks": flat, "pins": []})
	_day = TODAY + 1
	var app := _app()
	app.open_day(_day)
	var page := app.play_page()
	assert_eq(Array(page.state().masks), flat, "the saved board is this day's")
	assert_false(page.state().is_solved())
	assert_string_contains(_texts(app), "Channels with water: 30 of 36")
	assert_string_contains(_texts(app), "still dry")
	assert_eq(Array(page.field_view().marked), [0, 1, 6, 12, 18, 19])
	page.tap(0)
	assert_string_contains(_texts(app), "still dry")
	_solve(app)
	assert_eq(page.field_view().marked.size(), 0)
	assert_string_contains(_texts(app), "The vineyard is green!")


func test_nothing_is_marked_while_vines_are_dry() -> void:
	var app := _app()
	assert_eq(app.play_page().field_view().marked.size(), 0)
	assert_eq(_texts(app).find("still dry"), -1)


func test_the_condor_sweeps_over_a_solved_field() -> void:
	var app := _app()
	app.instant_win = false
	var condor: CondorView = app.page().find_children("*", "CondorView", true, false)[0]
	assert_false(condor.is_sweeping())
	_solve(app)
	assert_true(condor.is_sweeping())


func test_sheets_cover_the_condor() -> void:
	var app := _app()
	var condor: CondorView = app.page().find_children("*", "CondorView", true, false)[0]
	app.show_settings()
	assert_gt(app.sheet().z_index, condor.z_index)


func test_the_condor_has_the_whole_sky() -> void:
	var app := _app()
	await wait_process_frames(3)
	var condor: CondorView = app.page().find_children("*", "CondorView", true, false)[0]
	assert_almost_eq(condor.sky.size.x, app.play_page().field_view().size.x, 1.0)
	assert_gt(condor.sky.size.y, 100.0)
	assert_gt(condor.size.y, condor.sky.size.y + 500.0, "and the field, for the sweep")
