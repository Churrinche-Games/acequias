extends "res://tests/screen/screen_test_base.gd"


func test_first_launch_opens_the_first_board_with_its_lesson() -> void:
	var app := _app()
	assert_not_null(app.play_page())
	assert_eq(app.play_page().state().field.text(), BoardLibrary.new().trail(0).text())
	assert_string_contains(_texts(app), "comes down from the mountains")


func test_later_launches_open_home() -> void:
	_solve_first(1)
	var app := _app()
	assert_null(app.play_page())
	assert_not_null(_button(app, "Water farm 2"))


func test_solving_opens_the_next_board() -> void:
	var app := _app()
	_solve(app)
	assert_string_contains(_texts(app), "The vineyard is green!")
	assert_string_contains(_texts(app), "earned a bunch of grapes")
	_press(app.sheet(), "Next farm")
	assert_null(app.sheet())
	assert_string_contains(_texts(app), "No channel can stay dry")
	assert_true(GameStore.new(path).trail_grapes(0))


func test_a_solved_board_takes_no_more_moves() -> void:
	var app := _app()
	_solve(app)
	var before := app.play_page().state().masks.duplicate()
	app.play_page().tap(0)
	app.play_page().pin(0)
	assert_eq(app.play_page().state().masks, before)
	assert_eq(app.play_page().state().pinned.count(1), 0)


func test_progress_survives_a_restart_of_the_app() -> void:
	_solve_first(3)
	var app := _app()
	_press(app, "Water farm 4")
	app.play_page().pin(2)
	var again := _app()
	_press(again, "Water farm 4")
	assert_eq(again.play_page().state().pinned[2], 1)


func test_closed_boards_cannot_be_opened() -> void:
	_solve_first(2)
	var app := _app()
	app.open_trail(5)
	assert_null(app.play_page())
	app.open_trail(2)
	assert_not_null(app.play_page())


func test_the_last_board_says_thanks() -> void:
	_solve_first(99)
	var app := _app()
	_press(app, "Water farm 100")
	_solve(app)
	assert_string_contains(_texts(app.sheet()), "last farm")
	assert_null(_button(app.sheet(), "Next farm"))
	_press(app.sheet(), "Back to the map")
	assert_string_contains(_texts(app), "You watered every farm")


func test_language_change_keeps_the_board() -> void:
	var app := _app()
	app.play_page().pin(3)
	app.change_language("es")
	assert_eq(app.play_page().state().pinned[3], 1)
	assert_string_contains(_texts(app.play_page()), "El agua baja")


func test_every_text_exists_in_both_languages() -> void:
	var keys := PackedStringArray()
	var file := FileAccess.open("res://src/i18n/strings.csv", FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 3:
			continue
		keys.append(row[0])
		assert_false(row[1].is_empty() or row[2].is_empty(), row[0])
		assert_eq(row[1].count("%"), row[2].count("%"), row[0])
	for why in ["BORDER", "NEIGHBOUR", "LOOP", "SEAL", "TRY", "WRONG_PIN"]:
		assert_true(keys.has("HINT_%s" % why))


func test_play_build_has_no_support() -> void:
	_solve_first(1)
	var app := _app()
	app.show_settings()
	assert_null(_button(app.sheet(), "Support"))
	assert_not_null(_button(app.sheet(), "More games"))
	var itch := _app(Vector2i(720, 1280), &"itch")
	itch.show_settings()
	assert_not_null(_button(itch.sheet(), "Support"))


func test_every_text_the_code_asks_for_exists() -> void:
	var known := FileAccess.get_file_as_string("res://src/i18n/strings.csv")
	var wanted := RegEx.create_from_string('tr\\(\\s*"([A-Z_]+)"')
	for folder: String in ["res://src/screen", "res://src/play"]:
		for file in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd"):
				continue
			for found in wanted.search_all(FileAccess.get_file_as_string(folder.path_join(file))):
				var key := found.get_string(1)
				if not key.begins_with("KIT_"):
					assert_string_contains(known, "\n%s," % key)


func test_a_win_tells_a_fact_about_the_acequias() -> void:
	var app := _app()
	_solve(app)
	assert_string_contains(_texts(app.sheet()), app.tr("FACT_1"))
	app.open_trail(1)
	_solve(app)
	assert_string_contains(_texts(app.sheet()), app.tr("FACT_2"))


func test_every_fact_has_its_text() -> void:
	for i in range(1, App.FACTS + 1):
		assert_ne(tr("FACT_%d" % i), "FACT_%d" % i)


func test_more_games_opens_the_sites_page() -> void:
	var app := _app()
	app.show_settings()
	var opened: Array[String] = []
	KitLinks.opener = func(url: String) -> void: opened.append(url)
	_button(app.sheet(), "More games").pressed.emit()
	KitLinks.opener = OS.shell_open
	assert_eq(
		opened,
		(
			["https://churrinche-games.github.io/mas-juegos/?game=acequias&store=play&lang=en"]
			as Array[String]
		)
	)
