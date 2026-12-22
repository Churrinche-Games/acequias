extends GutTest

const TRAIL := {4: 6, 5: 14, 6: 20, 7: 25, 8: 20, 9: 15}
const WEEK: Array[int] = [5, 6, 6, 7, 7, 8, 9]

var _library := BoardLibrary.new()
var _all: Array[Field] = []
var _grades: Array[StringName] = []


func before_all() -> void:
	for i in _library.trail_count():
		_all.append(_library.trail(i))
		_grades.append(_library.trail_grade(i))
	for day in BoardLibrary.DAYS:
		_all.append(_library.daily(day))
		_grades.append(_library.daily_grade(day))


func test_trail_sizes() -> void:
	assert_eq(_library.trail_count(), 100)
	var sizes := {}
	var last := 0
	for i in _library.trail_count():
		var n := _library.trail(i).n
		assert_true(n >= last)
		last = n
		sizes[n] = sizes.get(n, 0) + 1
	assert_eq(sizes, TRAIL)


## Solved by logic also means that the solution is the only one.
func test_every_board_is_fair_and_graded_right() -> void:
	assert_eq(_all.size(), 828)
	var wrong := PackedInt32Array()
	for i in _all.size():
		var grade := Logic.grade(Logic.measure(_all[i]))
		if grade == &"" or grade != _grades[i]:
			wrong.append(i)
	assert_eq(wrong.size(), 0)


func test_every_board_is_a_whole_network_that_starts_unsolved() -> void:
	var bad := 0
	for f in _all:
		var wrong := 0
		for cell in f.n * f.n:
			wrong += 1 if f.start[cell] != f.solution[cell] else 0
			var turned := range(4).any(
				func(t: int) -> bool: return Field.turn(f.solution[cell], t) == f.start[cell]
			)
			if not turned or f.solution[cell] == 15:
				bad += 1
		if (
			wrong * 3 < f.pieces() * 2
			or f.wet(f.solution).count(1) != f.pieces()
			or f.toma >= f.n
			or f.is_rock(f.toma)
			or (f.n < 6 and f.pieces() < f.n * f.n)
		):
			bad += 1
	assert_eq(bad, 0)


func test_no_board_is_repeated() -> void:
	var seen := {}
	for f in _all:
		seen[f.text()] = true
	assert_eq(seen.size(), 828)


func test_trail_difficulty_order() -> void:
	assert_eq(_library.trail_grade(0), &"easy")
	for i in _library.trail_count():
		if _library.trail_grade(i) == &"hard":
			assert_gt(_library.trail(i).n, 6)
			if i + 1 < _library.trail_count():
				assert_eq(_library.trail_grade(i + 1), &"easy", "after hard board %d" % i)


func test_daily_week() -> void:
	for day in BoardLibrary.DAYS:
		if _library.daily(day).n != WEEK[day % 7]:
			fail_test("day %d has the wrong size" % day)
		if day % 7 == 6 and _library.daily_grade(day) != &"hard":
			fail_test("Sunday %d is not hard" % day)
	assert_eq(BoardLibrary.DAYS, 728)


func test_day_numbers() -> void:
	assert_eq(BoardLibrary.day_number(2027, 1, 4), 0)
	assert_eq(BoardLibrary.day_number(2027, 3, 1), 56)
	assert_eq(BoardLibrary.day_number(2026, 12, 19), -16)


func test_days_before_and_after_the_list() -> void:
	assert_eq(_library.daily(-16).n, 8, "Saturday 2026-12-19")
	assert_eq(_library.daily(728).text(), _library.daily(0).text())
	assert_eq(_library.daily_grade(-1), &"hard", "a Sunday")


func test_dates_go_back_and_forth() -> void:
	assert_eq(BoardLibrary.date_of(0), {"year": 2027, "month": 1, "day": 4, "weekday": 0})
	for day in range(-800, 1600, 37):
		var d := BoardLibrary.date_of(day)
		assert_eq(BoardLibrary.day_number(d.year, d.month, d.day), day)
