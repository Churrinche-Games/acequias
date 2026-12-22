extends "res://tests/screen/screen_test_base.gd"

var _played: Array[StringName] = []


func _listen(app: App) -> void:
	_played = []
	app.sound.played.connect(func(effect: StringName) -> void: _played.append(effect))


func _only(prefix: String) -> Array[StringName]:
	return _played.filter(func(e: StringName) -> bool: return e.begins_with(prefix))


func test_every_effect_has_its_files() -> void:
	for effect: StringName in App.EFFECT_FILES:
		for file: String in App.EFFECT_FILES[effect]:
			assert_true(ResourceLoader.exists("res://src/sound/%s.wav" % file), file)
	assert_true(ResourceLoader.exists("res://src/sound/tonada.ogg"))


func test_every_file_is_used() -> void:
	var used := ["tonada.ogg"]
	for files: Array in App.EFFECT_FILES.values():
		for file: String in files:
			used.append(file + ".wav")
	for file in DirAccess.get_files_at("res://src/sound"):
		if not file.ends_with(".import"):
			assert_has(used, file)


func test_music_plays() -> void:
	assert_true(_app().sound.is_music_playing())


func test_the_hands_sounds() -> void:
	var app := _app()
	_listen(app)
	var page := app.play_page()
	page.pin(5)
	page.tap(5)
	page.undo()
	page.press_hint()
	assert_eq(_played, [&"pin", &"stuck", &"undo", &"hint"] as Array[StringName])
	page.tap(5)
	assert_true(_played.has(&"turn"))


func test_water_sounds_only_when_it_reaches_more_channels() -> void:
	var app := _app()
	_listen(app)
	var page := app.play_page()
	var s := page.state()
	for cell in s.field.n * s.field.n:
		for i in 4:
			if s.is_solved():
				break
			var before := s.wet().count(1)
			_played = []
			page.tap(cell)
			var more := s.wet().count(1) > before
			assert_eq(_only("water").size(), 1 if more else 0)


func test_water_grows_with_the_wet_share() -> void:
	assert_eq(PlayPage.water_sound(1, 16), &"water_1")
	assert_eq(PlayPage.water_sound(8, 16), &"water_3")
	assert_eq(PlayPage.water_sound(15, 16), &"water_5")
	assert_eq(PlayPage.water_sound(16, 16), &"water_5")


func test_a_hint_that_brings_water_sounds_like_it() -> void:
	var app := _app()
	_listen(app)
	var page := app.play_page()
	for i in 60:
		if page.state().is_solved():
			break
		page.press_hint()
	assert_eq(_only("water").back(), &"water_5")


## Any number of vines climbs the whole scale, and no note repeats.
func test_vine_notes_climb_to_the_top() -> void:
	for count in [1, 2, 5, 10, 17, 30]:
		var notes: Array[StringName] = []
		for i in count:
			var note := PlayPage.vine_sound(i, count)
			if note:
				notes.append(note)
		assert_eq(notes.size(), mini(count, 10), "%d vines" % count)
		assert_eq(notes[-1], &"vine_10")
		for i in range(1, notes.size()):
			assert_gt(int(notes[i].get_slice("_", 1)), int(notes[i - 1].get_slice("_", 1)))


func test_the_vines_and_then_the_win() -> void:
	var app := _app()
	app.instant_win = false
	_solve(app)
	_listen(app)
	app.play_page().field_view().advance(5.0)
	assert_not_null(app.sheet())
	assert_eq(_only("vine").back(), &"vine_10")
	assert_eq(_played[-1], &"win")


func test_switches_and_mute() -> void:
	_solve_first(1)
	var app := _app()
	assert_true(app.sound.music_on and app.sound.effects_on)
	app.toggle_mute()
	assert_false(app.sound.music_on or app.sound.effects_on)
	assert_true(GameStore.new(path).settings().muted)
	app.toggle_mute()
	app.show_settings()
	for check: CheckButton in app.sheet().find_children("*", "CheckButton", true, false):
		if check.text == "Music":
			check.button_pressed = false
	assert_false(app.sound.music_on)
	assert_true(app.sound.effects_on)
	assert_false(GameStore.new(path).settings().music)
