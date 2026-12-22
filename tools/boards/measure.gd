extends SceneTree
## How hard random fields are, per size: what the grade limits in Logic are based on.
##   $GODOT --headless --path . -s tools/boards/measure.gd

const COUNT := 400


func _init() -> void:
	for n in range(4, 10):
		for rocks: int in [0] if n < 6 else [0, n - 4]:
			var rng := Mulberry32.new(n * 100 + rocks)
			var openings: Array[float] = []
			var rounds: Array[int] = []
			var grades := {&"": 0, &"easy": 0, &"medium": 0, &"hard": 0}
			var began := Time.get_ticks_msec()
			for i in COUNT:
				var m := Logic.measure(Generator.generate(n, rocks, rng))
				grades[Logic.grade(m)] += 1
				openings.append(m.opening)
				rounds.append(m.rounds)
			openings.sort()
			rounds.sort()
			print("%dx%d, %d rocks: opening %.2f/%.2f/%.2f  rounds %d/%d/%d (10%%, half, 90%%)  %s  %d ms each" % [
				n, n, rocks, openings[COUNT / 10], openings[COUNT / 2], openings[COUNT * 9 / 10],
				rounds[COUNT / 10], rounds[COUNT / 2], rounds[COUNT * 9 / 10], grades,
				(Time.get_ticks_msec() - began) / COUNT
			])
	quit()
