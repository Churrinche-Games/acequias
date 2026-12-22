extends SceneTree
## Frames of the condor to review: a pass over the mountains, then the win.
##   $GODOT --path . -s tools/shots/motion.gd -- <out_dir> <board index>
## Needs a window. Writes 000.png… at 12 frames per second (540x960).

const PATH := "user://shots/motion.json"


func _initialize() -> void:
	_run.call_deferred(OS.get_cmdline_user_args())


func _run(args: PackedStringArray) -> void:
	DirAccess.make_dir_recursive_absolute(args[0])
	DirAccess.remove_absolute(PATH)
	var store := GameStore.new(PATH)
	store.set_setting("language", "es")
	for i in int(args[1]):
		store.solve_trail(i, true)
	var view := SubViewport.new()
	view.size = Vector2i(540, 960)
	view.size_2d_override = Vector2i(720, 1280)
	view.size_2d_override_stretch = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var app: App = load("res://src/screen/app.tscn").instantiate()
	app.store_path = PATH
	view.add_child(app)
	app.open_trail(int(args[1]))
	var play := app.play_page()
	var s := play.state()
	var moves: Array[int] = []
	for cell in s.field.flow(s.field.solution):
		var m := s.masks[cell]
		while m != s.field.solution[cell]:
			m = Field.turn(m, 1)
			moves.append(cell)
	# All but the last turns are made before the first frame.
	while moves.size() > 6:
		play.tap(moves.pop_front())
	play.field_view().set_process(false)
	play._condor.set_process(false)
	await process_frame
	for i in 84:
		if i >= 24 and i % 5 == 0 and not moves.is_empty():
			play.tap(moves.pop_front())
			play.field_view().set_process(false)
		play.field_view().advance(1.0 / 12.0)
		play._condor.advance(1.0 / 12.0)
		await process_frame
		await process_frame
		view.get_texture().get_image().save_png(args[0].path_join("%03d.png" % i))
	quit()
