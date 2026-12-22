class_name Generator
extends RefCounted
## Random fields: a network that reaches every piece with no loops and no crosses, then turned about.


static func generate(n: int, rocks: int, rng: Mulberry32) -> Field:
	while true:
		var solved := _network(n, rocks, rng)
		var top := PackedInt32Array()
		for cell in n if solved else 0:
			if solved[cell]:
				top.append(cell)
		if not top.is_empty():
			var toma := top[_below(top.size(), rng)]
			return Field.make(n, solved, _turned(solved, rocks, rng), toma)
	return null


## Empty if the rocks leave some cell out of reach.
static func _network(n: int, rocks: int, rng: Mulberry32) -> PackedByteArray:
	var masks := PackedByteArray()
	masks.resize(n * n)
	var free := range(n * n)
	free = Mulberry32.shuffle(free, rng).slice(rocks)
	var open := {}
	for cell: int in free:
		open[cell] = true
	var growing := PackedInt32Array([free[0]])
	open.erase(free[0])
	while not growing.is_empty():
		# Mostly on from the newest piece: long channels. Now and then a branch from an older one.
		var last := growing.size() - 1
		var i := last if rng.next_float() < 0.6 else _below(last + 1, rng)
		var cell := growing[i]
		var ways: Array[int] = []
		for k in 4:
			var to := _step(cell, k, n)
			if to >= 0 and open.has(to):
				ways.append(k)
		var ends := 0
		for k in 4:
			ends += masks[cell] >> k & 1
		if ways.is_empty() or ends == 3:
			growing.remove_at(i)
			continue
		var side := ways[_below(ways.size(), rng)]
		var next := _step(cell, side, n)
		masks[cell] |= 1 << side
		masks[next] |= 1 << (side + 2) % 4
		open.erase(next)
		growing.append(next)
	return masks if open.is_empty() else PackedByteArray()


## At least two thirds of the pieces end up wrong.
static func _turned(solved: PackedByteArray, rocks: int, rng: Mulberry32) -> PackedByteArray:
	while true:
		var out := solved.duplicate()
		var wrong := 0
		for cell in solved.size():
			out[cell] = Field.turn(solved[cell], _below(4, rng))
			wrong += 1 if out[cell] != solved[cell] else 0
		if wrong * 3 >= (solved.size() - rocks) * 2:
			return out
	return PackedByteArray()


static func _step(cell: int, side: int, n: int) -> int:
	var to := Vector2i(cell % n, cell / n) + Field.STEP[side]
	return -1 if to.x < 0 or to.y < 0 or to.x >= n or to.y >= n else to.y * n + to.x


static func _below(count: int, rng: Mulberry32) -> int:
	return int(rng.next_float() * count)
