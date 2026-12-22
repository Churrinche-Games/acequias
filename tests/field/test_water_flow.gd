extends GutTest
## A 4x1-ish field is enough: the toma at the top left, a channel to the right and down.

var _f: Field
var _water: WaterFlow


func before_each() -> void:
	# toma (right) - bend (left, down) - end (up); bottom left: an end that never joins.
	_f = Field.parse("2c/21", "2c/21", 0)
	_water = WaterFlow.new()


func _solved() -> Field:
	return BoardLibrary.new().trail(90)


func test_a_field_opens_with_its_water_in_place() -> void:
	_water.settle(_f, PackedByteArray([2, 12, 2, 1]))
	assert_eq(_water.level(0), 1.0)
	assert_eq(_water.level(3), 1.0)
	assert_eq(_water.level(2), 0.0)
	assert_false(_water.is_moving())


func test_water_runs_from_piece_to_piece() -> void:
	_water.settle(_f, PackedByteArray([1, 12, 2, 1]))
	assert_eq(_water.level(0), 1.0, "the toma always has water")
	_water.run(_f, PackedByteArray([2, 12, 2, 1]))
	assert_true(_water.is_moving())
	assert_eq(_water.level(1), 0.0)
	_water.advance(WaterFlow.WAIT + WaterFlow.STEP * 0.5)
	assert_almost_eq(_water.level(1), 0.5, 0.01)
	assert_eq(_water.level(3), 0.0, "not before the piece it comes from is full")
	assert_eq(_water.entry(1), 3, "it comes in from the left")
	assert_eq(_water.entry(3), 0)
	_water.advance(WaterFlow.STEP)
	assert_eq(_water.level(1), 1.0)
	assert_almost_eq(_water.level(3), 0.5, 0.01)
	_water.advance(WaterFlow.STEP)
	assert_false(_water.is_moving())


func test_cut_off_water_drains_away() -> void:
	_water.settle(_f, PackedByteArray([2, 12, 2, 1]))
	_water.run(_f, PackedByteArray([2, 9, 2, 1]))
	assert_eq(_water.level(1), 1.0, "still joined to the toma")
	assert_eq(_water.level(3), 0.0)
	assert_eq(_water.left_over(3), 1.0)
	_water.advance(WaterFlow.DRAIN / 2)
	assert_almost_eq(_water.left_over(3), 0.5, 0.01)
	_water.advance(1.0)
	assert_eq(_water.left_over(3), 0.0)
	assert_false(_water.is_moving())


func test_another_move_does_not_start_the_water_over() -> void:
	_water.settle(_f, PackedByteArray([1, 12, 2, 1]))
	_water.run(_f, PackedByteArray([2, 12, 2, 1]))
	_water.advance(WaterFlow.WAIT + WaterFlow.STEP * 0.5)
	_water.run(_f, PackedByteArray([2, 12, 4, 1]))
	assert_almost_eq(_water.level(1), 0.5, 0.01)


## However big the field, nobody waits for the water.
func test_the_longest_run_is_short() -> void:
	var f := _solved()
	var none := PackedByteArray()
	none.resize(f.n * f.n)
	_water.settle(f, none)
	_water.run(f, f.solution)
	assert_between(_water.time_left(), 0.3, WaterFlow.WAIT + WaterFlow.LONGEST + 0.01)
	_water.advance(_water.time_left() + 0.001)
	assert_false(_water.is_moving())
	for cell in f.n * f.n:
		if not f.is_rock(cell):
			assert_eq(_water.level(cell), 1.0)


## Quick taps, each adding a piece before the water got to the last one, don't pile up.
func test_quick_taps_do_not_leave_the_water_behind() -> void:
	var f := _solved()
	var masks := f.start.duplicate()
	_water.settle(f, masks)
	for cell in f.flow(f.solution):
		while masks[cell] != f.solution[cell]:
			masks[cell] = Field.turn(masks[cell], 1)
			_water.run(f, masks)
	assert_lte(_water.time_left(), WaterFlow.WAIT + WaterFlow.LONGEST + 0.01)
