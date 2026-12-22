extends SceneTree
## Store screenshots: the game's scenes at the stores' sizes, in one language.
##   $GODOT --path . -s tools/shots/screenshots.gd -- <out_dir> <es|en> [WxH ...]
## Writes <out_dir>/<store lang>-<W>x<H>-<n>-<scene>.png: the store language is the folder's name
## (es-419, en-US) and n the scene's place in the store, from 1. With --all, also the scenes that
## don't go in the stores (for reviews). Each shot is rendered at the device's pixel size whatever
## this machine's screen is. Needs a window (no --headless).

const BASE := Vector2(720, 1280)
## In the order they go in the stores.
const SCENES: Array[StringName] = [&"play", &"green", &"trail", &"calendar"]
const EXTRA: Array[StringName] = [&"lesson", &"hint", &"big", &"half", &"big_solved", &"almost", &"win", &"settings"]
## Phone 9:16 (also Play's tablet slots), a tall phone at Play's 2:1 limit, a 4:3 tablet in
## portrait (the game is portrait-locked), and a 16:9 desktop window.
const SIZES: Array[Vector2i] = [
	Vector2i(1080, 1920), Vector2i(1080, 2160), Vector2i(1536, 2048), Vector2i(1920, 1080)
]
const PATH := "user://shots/store.json"
## 2026-12-23, a Wednesday.
const TODAY := -12


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var sizes: Array[Vector2i] = []
	var scenes := SCENES.duplicate()
	for a in args.slice(2):
		if a.begins_with("--only="):
			scenes.assign(a.trim_prefix("--only=").split(","))
			continue
		if a == "--all":
			scenes.append_array(EXTRA)
			continue
		sizes.append(Vector2i(int(a.get_slice("x", 0)), int(a.get_slice("x", 1))))
	if sizes.is_empty():
		sizes = SIZES
	DirAccess.make_dir_recursive_absolute(args[0])
	_run.call_deferred(args[0], args[1], sizes, scenes)


func _run(out: String, language: String, sizes: Array[Vector2i], scenes: Array) -> void:
	for px in sizes:
		for i in scenes.size():
			var image := await _shot(px, language, scenes[i])
			image.convert(Image.FORMAT_RGB8)
			image.save_png(out.path_join("%s-%dx%d-%d-%s.png" % [out.get_file(), px.x, px.y, i + 1, scenes[i]]))
	quit()


func _shot(px: Vector2i, language: String, scene: StringName) -> Image:
	DirAccess.remove_absolute(PATH)
	var store := GameStore.new(PATH)
	store.set_setting("language", language)
	store.first_day(TODAY - 40)
	if scene != &"lesson":
		for i in 85 if scene.begins_with("big") else 63:
			store.solve_trail(i, i % 3 != 1)
		for day in range(TODAY - 30, TODAY):
			if day % 6 != 0:
				store.solve_day(day, day % 2 == 0, true)
	var view := SubViewport.new()
	view.size = px
	var scale := minf(px.x / BASE.x, px.y / BASE.y)
	view.size_2d_override = Vector2i((Vector2(px) / scale).round())
	view.size_2d_override_stretch = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var app: App = load("res://src/screen/app.tscn").instantiate()
	app.store_path = PATH
	app.store_override = &"play"
	app.today_source = func() -> int: return TODAY
	app.instant_win = true
	view.add_child(app)
	await process_frame
	_act(app, scene)
	for i in 8:
		await process_frame
	var image := view.get_texture().get_image()
	view.queue_free()
	await process_frame
	return image


func _act(app: App, scene: StringName) -> void:
	match scene:
		&"green":
			app.instant_win = false
			app.open_trail(63)
			_solve(app)
			app.play_page().field_view().set_process(false)
			app.play_page().field_view().advance(0.9)
			app.play_page()._condor.set_process(false)
			app.play_page()._condor.advance(0.75)
		&"settings":
			app.show_settings()
		&"play", &"hint":
			app.open_trail(63)
			for i in 22 if scene == &"play" else 8:
				app.play_page().press_hint()
				app.play_page().press_hint()
			if scene == &"hint":
				app.play_page().press_hint()
		&"big":
			app.open_trail(85)
		&"half":
			app.open_trail(8)
			_water_up_to(app, 0.6)
		&"big_solved":
			app.instant_win = false
			app.open_trail(85)
			_solve(app)
			app.play_page().field_view().set_process(false)
			app.play_page().field_view().advance(2.0)
		&"almost":
			# Every vine wet and six channels dry, on 2026-12-22.
			var masks := [9, 6, 6, 10, 12, 4, 5, 6, 9, 2, 13, 5, 10, 3, 12, 4, 3, 13]
			masks.append_array([9, 3, 7, 13, 2, 9, 6, 10, 9, 5, 2, 12, 3, 10, 8, 3, 10, 9])
			GameStore.new(PATH).save_progress(App.day_id(-13), {"masks": masks, "pins": []})
			app._store = GameStore.new(PATH)
			app.open_day(-13)
		&"calendar":
			app.show_calendar()
		&"win":
			app.open_day(TODAY)
			_solve(app)


## Sets the pieces nearest the toma until this share of them is wet.
func _water_up_to(app: App, share: float) -> void:
	var s := app.play_page().state()
	for cell in s.field.flow(s.field.solution):
		if s.wet().count(1) >= s.field.pieces() * share:
			return
		while s.masks[cell] != s.field.solution[cell]:
			app.play_page().tap(cell)


func _solve(app: App) -> void:
	var s := app.play_page().state()
	for cell in s.field.n * s.field.n:
		while s.masks[cell] != s.field.solution[cell] and not s.is_solved():
			app.play_page().tap(cell)
