extends GutTest


## Every way to lay the pieces so that all are wet, stopping at two.
func _count(f: Field) -> int:
	var masks := PackedByteArray()
	masks.resize(f.n * f.n)
	return _place(f, masks, 0, 0)


func _place(f: Field, masks: PackedByteArray, cell: int, found: int) -> int:
	if found > 1:
		return found
	if cell == f.n * f.n:
		return found + (1 if f.wet(masks).count(1) == f.pieces() else 0)
	var seen := {}
	for times in 4:
		var m := Field.turn(f.solution[cell], times)
		if seen.has(m):
			continue
		seen[m] = true
		var up := cell >= f.n and masks[cell - f.n] & 4 != 0
		var left := cell % f.n > 0 and masks[cell - 1] & 2 != 0
		if (m & 1 != 0) != up or (m & 8 != 0) != left:
			continue
		if m & 2 and cell % f.n == f.n - 1 or m & 4 and cell / f.n == f.n - 1:
			continue
		masks[cell] = m
		found = _place(f, masks, cell + 1, found)
	masks[cell] = 0
	return found


func test_agrees_with_brute_force() -> void:
	var rng := Mulberry32.new(7)
	var several := 0
	for i in 160:
		var f := Generator.generate(4 if i % 2 else 5, i % 3, rng)
		var one := _count(f) == 1
		several += 0 if one else 1
		assert_eq(Logic.measure(f).solved, one, "%s" % f.text())
	assert_gt(several, 0, "the sample has boards with more than one solution")


func test_every_step_is_true_and_the_steps_finish_the_board() -> void:
	var rng := Mulberry32.new(11)
	for i in 40:
		var f := Generator.generate(6, i % 4, rng)
		if not Logic.measure(f).solved:
			continue
		var done := {}
		for step in Logic.explain(f, PackedInt32Array()):
			done[step.cell] = true
			assert_between(step.technique, 1, 3)
		assert_eq(done.size(), f.pieces())


func test_a_corner_bend_is_settled_by_the_border() -> void:
	var f := Field.parse("44/39", "44/39", 0)
	var first := Logic.explain(f, PackedInt32Array())[0]
	assert_eq(first.cell, 2)
	assert_eq(first.technique, 1)
	assert_eq(first.reason, &"BORDER")


func test_settled_cells_are_not_explained_again() -> void:
	var f := Generator.generate(5, 0, Mulberry32.new(3))
	for step in Logic.explain(f, PackedInt32Array([0, 1, 2])):
		assert_gt(step.cell, 2)


func test_grades() -> void:
	assert_eq(Logic.grade({"solved": false}), &"")
	var easy := {"solved": true, "technique": 1, "seconds": 0, "rounds": 3, "opening": 0.4}
	assert_eq(Logic.grade(easy), &"easy")
	easy.technique = 2
	easy.seconds = 1
	assert_eq(Logic.grade(easy), &"medium")
	easy.seconds = 2
	assert_eq(Logic.grade(easy), &"hard")
	easy.technique = 3
	assert_eq(Logic.grade(easy), &"hard")
