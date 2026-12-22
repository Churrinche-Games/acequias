extends GutTest


func test_boards_are_whole_networks_without_crosses() -> void:
	var rng := Mulberry32.new(5)
	for i in 60:
		var n := 4 + i % 6
		var rocks := i % 4 if n > 5 else 0
		var f := Generator.generate(n, rocks, rng)
		assert_eq(f.pieces(), n * n - rocks)
		assert_eq(f.wet(f.solution).count(1), f.pieces())
		var ends := 0
		var wrong := 0
		for cell in n * n:
			assert_ne(f.solution[cell], 15)
			for k in 4:
				ends += f.solution[cell] >> k & 1
			wrong += 1 if f.start[cell] != f.solution[cell] else 0
		assert_eq(ends, 2 * (f.pieces() - 1), "no loops")
		assert_true(f.toma < n and f.solution[f.toma] > 0, "the toma is a piece of the top row")
		assert_gte(wrong * 3, f.pieces() * 2)
		assert_lt(f.wet(f.start).count(1), f.pieces())


func test_same_seed_same_board() -> void:
	var a := Generator.generate(7, 3, Mulberry32.new(9))
	var b := Generator.generate(7, 3, Mulberry32.new(9))
	assert_eq(a.text() + a.start_text(), b.text() + b.start_text())
