extends "res://tests/screen/screen_test_base.gd"


func test_daily_and_streak() -> void:
	_solve_first(1)
	var store := GameStore.new(path)
	store.solve_day(TODAY - 1, false, true)
	var app := _app()
	assert_string_contains(_texts(app), "Mon, December 21")
	assert_string_contains(_texts(app), "Streak: 1 day")
	_press(app, "Play")
	assert_eq(app.play_page().state().field.n, 5)
	_solve(app)
	assert_string_contains(_texts(app.sheet()), "Streak: 2 days")


func test_a_board_opened_before_midnight_counts_for_its_day() -> void:
	_solve_first(1)
	var app := _app()
	_press(app, "Play")
	_day = TODAY + 1
	_solve(app)
	assert_eq(GameStore.new(path).streak(TODAY), 1)


func test_a_past_day_gives_no_streak() -> void:
	_solve_first(1)
	GameStore.new(path).first_day(TODAY - 5)
	var app := _app()
	app.open_day(TODAY - 2)
	_solve(app)
	assert_eq(GameStore.new(path).streak(TODAY), 0)
	assert_true(GameStore.new(path).day_solved(TODAY - 2))


func test_days_out_of_range_stay_closed() -> void:
	_solve_first(1)
	var app := _app()
	app.open_day(TODAY + 1)
	assert_null(app.play_page())
	app.open_day(TODAY - 1)
	assert_null(app.play_page(), "before the first launch")


func test_a_new_day_refreshes_home() -> void:
	_solve_first(1)
	var app := _app()
	_day = TODAY + 1
	app.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert_string_contains(_texts(app), "Tue, December 22")


func test_calendar_page() -> void:
	_solve_first(1)
	GameStore.new(path).first_day(TODAY - 30)
	var app := _app()
	_press(app, "Calendar")
	assert_not_null(app.calendar_page())
	assert_string_contains(_texts(app), "December 2026")
	app.calendar_page().turn(-1)
	assert_string_contains(_texts(app), "November 2026")
	app.calendar_page().turn(-1)
	assert_string_contains(_texts(app), "November 2026", "nothing before the first launch")
	app.calendar_page().day_picked.emit(TODAY - 20)
	assert_not_null(app.play_page())


## The win is written down at once, not when the show ends.
func test_leaving_while_the_vines_green_keeps_the_win() -> void:
	_solve_first(1)
	var app := _app()
	app.instant_win = false
	app.open_trail(1)
	_solve(app)
	assert_true(app.play_page().field_view().is_greening())
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_null(app.play_page())
	assert_true(GameStore.new(path).trail_solved(1))
	assert_eq(GameStore.new(path).progress("t1"), {})
