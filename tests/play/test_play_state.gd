extends GutTest

## 2x2: toma top left, then right, down, and left to the only vine.
var _f: Field
var _s: PlayState


func before_each() -> void:
	_f = Field.parse("2c/29", "46/29", 0)
	_s = PlayState.start(_f)


func _solve(s: PlayState) -> void:
	for cell in s.field.n * s.field.n:
		while s.masks[cell] != s.field.solution[cell]:
			s.turn(cell)


func test_starts_as_the_field_says() -> void:
	assert_eq(_s.masks, _f.start)
	assert_true(_s.is_untouched())
	assert_false(_s.is_solved())
	assert_eq(_s.watered_vines(), 0)


func test_a_tap_turns_clockwise() -> void:
	assert_true(_s.turn(0))
	assert_eq(_s.masks[0], 8)
	assert_false(_s.is_untouched())


func test_solved_when_all_is_wet() -> void:
	_solve(_s)
	assert_true(_s.is_solved())
	assert_eq(_s.watered_vines(), 1)


func test_rocks_and_pinned_pieces_do_not_turn() -> void:
	var s := PlayState.start(Field.parse("20/00", "10/00", 0))
	assert_false(s.turn(3))
	s.toggle_pin(3)
	assert_eq(s.pinned[3], 0)
	_s.toggle_pin(0)
	assert_false(_s.turn(0))
	assert_eq(_s.masks[0], 4)
	_s.toggle_pin(0)
	assert_true(_s.turn(0))


func test_undo_covers_turns_and_pins() -> void:
	assert_false(_s.undo())
	_s.turn(0)
	_s.toggle_pin(1)
	assert_true(_s.undo())
	assert_eq(_s.pinned[1], 0)
	assert_true(_s.undo())
	assert_true(_s.is_untouched())
	assert_false(_s.can_undo())


func test_restart() -> void:
	_s.turn(0)
	_s.toggle_pin(1)
	_s.hint()
	_s.restart()
	assert_true(_s.is_untouched())
	assert_false(_s.can_undo())
	assert_false(_s.hints_used)


func test_a_wrong_pin_is_the_first_hint() -> void:
	_s.toggle_pin(1)
	var h := _s.hint()
	assert_eq(h.kind, &"free")
	assert_eq(h.cell, 1)
	_s.apply(h)
	assert_eq(_s.pinned[1], 0)
	assert_true(_s.hints_used)


func test_a_hint_turns_the_piece_and_pins_it_in_one_undo() -> void:
	var h := _s.hint()
	assert_eq(h.kind, &"turn")
	assert_ne(_s.masks[h.cell], _f.solution[h.cell], "it is about a piece that is wrong")
	_s.apply(h)
	assert_eq(_s.masks[h.cell], _f.solution[h.cell])
	assert_eq(_s.pinned[h.cell], 1)
	_s.undo()
	assert_true(_s.is_untouched())


func test_hints_alone_solve_every_kind_of_field() -> void:
	var library := BoardLibrary.new()
	for day in 14:
		var s := PlayState.start(library.daily(day))
		var steps := 0
		while not s.is_solved() and steps < 100:
			s.apply(s.hint())
			steps += 1
		assert_true(s.is_solved(), "day %d" % day)
		assert_null(s.hint())


func test_saved_and_back() -> void:
	_s.turn(0)
	_s.toggle_pin(1)
	_s.hint()
	var data: Dictionary = JSON.parse_string(JSON.stringify(_s.to_dict()))
	var again := PlayState.from_dict(_f, data)
	assert_eq(again.masks, _s.masks)
	assert_eq(again.pinned, _s.pinned)
	assert_true(again.hints_used)


func test_nonsense_opens_clean() -> void:
	for data: Dictionary in [
		{},
		{"masks": "x"},
		{"masks": [1, 2], "pins": []},
		{"masks": [15, 6, 2, 9], "pins": []},
		{"masks": [4, 6, 2, "a"], "pins": []},
		{"masks": [3, 6, 2, 9], "pins": []},
	]:
		assert_true(PlayState.from_dict(_f, data).is_untouched(), str(data))
	var odd := PlayState.from_dict(_f, {"masks": [8, 6, 2, 9], "pins": [1, 9, -1, "a", 2.0]})
	assert_eq(odd.masks[0], 8)
	assert_eq(Array(odd.pinned), [0, 1, 1, 0])
