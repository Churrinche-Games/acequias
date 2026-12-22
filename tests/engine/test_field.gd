extends GutTest

## 2x2: toma top left, water goes right, down, and left to a vine.
const SMALL := "2c/29"


func test_turn_is_clockwise() -> void:
	assert_eq(Field.turn(1, 1), 2)
	assert_eq(Field.turn(8, 1), 1)
	assert_eq(Field.turn(0b0111, 1), 0b1110)
	assert_eq(Field.turn(3, 4), 3)


func test_text_goes_back_and_forth() -> void:
	var f := Field.parse(SMALL, "4c/29", 0)
	assert_eq(f.n, 2)
	assert_eq(f.text(), SMALL)
	assert_eq(f.start_text(), "4c/29")


func test_water_needs_both_pieces_open_to_each_other() -> void:
	var f := Field.parse(SMALL, SMALL, 0)
	assert_eq(Array(f.wet(f.solution)), [1, 1, 1, 1])
	var masks := f.solution.duplicate()
	masks[1] = 3
	assert_eq(Array(f.wet(masks)), [1, 0, 0, 0], "the second piece has its back to the water")


func test_water_does_not_leave_the_field_or_cross_rocks() -> void:
	var f := Field.parse("20/00", "20/00", 0)
	assert_eq(Array(f.wet(PackedByteArray([2, 0, 0, 0]))), [1, 0, 0, 0])
	assert_eq(f.neighbour(0, 0), -1)
	assert_eq(f.neighbour(0, 1), -1, "a rock")


func test_vines_are_the_ends_but_the_toma() -> void:
	var f := Field.parse(SMALL, SMALL, 0)
	assert_eq(Array(f.vines()), [2])
	assert_eq(f.pieces(), 4)
