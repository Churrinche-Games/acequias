class_name Logic
extends RefCounted
## Solves a field the way a person would, easiest technique first, never guessing. It proves that a
## field has one solution, grades it and gives the hints.
## Each piece keeps the set of positions still possible, as bits: bit m is set if it can be m.

## From these on a field takes more finding: few pieces settled at the start, or many rounds of
## deductions. Measured on random fields (tools/boards/measure.gd).
const FEW_AT_START := 0.2
const MANY_ROUNDS := 9

## For each side, the set of all positions open to it, and of those closed to it.
static var _open := _sets(true)
static var _closed := _sets(false)

var _f: Field
var _cells := PackedInt32Array()
var _can := PackedInt32Array()
var _broken := false
## Per cell, the hardest technique that has narrowed it, and why.
var _technique := PackedInt32Array()
var _reason: Array[StringName] = []
var _steps: Array[LogicStep] = []
## Connected parts: each cell's part, and per part its size and its ways out.
var _part := PackedInt32Array()
var _part_size := PackedInt32Array()
var _exits := PackedInt32Array()


## Everything that follows once `settled` pieces are known, in order. The last pieces are missing if
## the field needs guessing.
static func explain(f: Field, settled: PackedInt32Array) -> Array[LogicStep]:
	var l := Logic.new()
	l._begin(f)
	for cell in settled:
		l._can[cell] = 1 << f.solution[cell]
	l._run(3)
	return l._steps


## solved: it needs no guessing (so its solution is the only one). technique: the hardest needed.
## seconds: how often technique 2 was. rounds: how many times the plain deductions went around.
## opening: the share of pieces settled at once.
static func measure(f: Field) -> Dictionary:
	var l := Logic.new()
	l._begin(f)
	var out := l._run(3)
	out.solved = not l._broken and l._steps.size() == f.pieces()
	return out


## "" for a field that needs guessing.
static func grade(m: Dictionary) -> StringName:
	if not m.solved:
		return &""
	if m.technique == 3 or m.seconds > 1:
		return &"hard"
	if m.technique == 2 or m.opening < FEW_AT_START or m.rounds >= MANY_ROUNDS:
		return &"medium"
	return &"easy"


static func _sets(open: bool) -> PackedInt32Array:
	var out := PackedInt32Array([0, 0, 0, 0])
	for k in 4:
		for m in 16:
			if (m >> k & 1 == 1) == open:
				out[k] |= 1 << m
	return out


static func _single(positions: int) -> bool:
	return positions & (positions - 1) == 0


func _begin(f: Field) -> void:
	_f = f
	_can.resize(f.n * f.n)
	_technique.resize(f.n * f.n)
	_reason.resize(f.n * f.n)
	for cell in f.n * f.n:
		if f.is_rock(cell):
			continue
		_cells.append(cell)
		for times in 4:
			_can[cell] |= 1 << Field.turn(f.solution[cell], times)


func _run(hardest: int) -> Dictionary:
	var out := {"technique": 1, "seconds": 0, "rounds": 0, "opening": 0.0}
	while not _broken:
		if _look_around():
			out.rounds += 1
			if out.rounds == 1:
				out.opening = float(_steps.size()) / _cells.size()
		elif _look_at_parts():
			out.technique = maxi(out.technique, 2)
			out.seconds += 1
		elif not _broken and hardest == 3 and _try_out():
			out.technique = 3
		else:
			break
	return out


## Technique 1, once for every piece at the same time. True if something changed.
func _look_around() -> bool:
	var now := _can.duplicate()
	var changed := false
	for cell in _cells:
		if _single(_can[cell]):
			continue
		var left := _can[cell]
		var by_neighbour := false
		for k in 4:
			var to := _f.neighbour(cell, k)
			var before := left
			if to < 0:
				left &= _closed[k]
				continue
			var back := (k + 2) % 4
			if _can[to] & _open[back] == 0:
				left &= _closed[k]
			elif _can[to] & _closed[back] == 0:
				left &= _open[k]
			by_neighbour = by_neighbour or left != before
		if left != _can[cell]:
			now[cell] = left
			changed = true
			_blame(cell, 1, &"NEIGHBOUR" if by_neighbour else &"BORDER")
	var old := _can
	_can = now
	for cell in _cells:
		if _can[cell] != old[cell]:
			_note(cell, old)
	return changed


## Technique 2: a position that would close a loop, or cut a part of the field off. Stops at the
## first piece it narrows.
func _look_at_parts() -> bool:
	if not _join_parts():
		_broken = true
		return false
	for cell in _cells:
		if _single(_can[cell]):
			continue
		var own := 0
		for k in 4:
			own += 1 if _maybe_joined(cell, k) else 0
		for m in range(1, 15):
			if not _can[cell] >> m & 1:
				continue
			var why := _bad_join(cell, m, own)
			if why:
				_can[cell] &= ~(1 << m)
				_blame(cell, 2, why)
				_note(cell, _can, _members(cell))
				return true
	return false


func _bad_join(cell: int, mask: int, own: int) -> StringName:
	var joined := PackedInt32Array([_part[cell]])
	var size := _part_size[_part[cell]]
	var ways_out := _exits[_part[cell]] - own
	for k in 4:
		if not mask >> k & 1 or _surely_joined(cell, k):
			continue
		var to := _f.neighbour(cell, k)
		if to < 0:
			continue
		if joined.has(_part[to]):
			return &"LOOP"
		joined.append(_part[to])
		size += _part_size[_part[to]]
		# The way from there back to here is used up.
		ways_out += _exits[_part[to]] - 1
	return &"SEAL" if ways_out <= 0 and size < _cells.size() else &""


## Technique 3: a position that leads to a contradiction a few steps later.
func _try_out() -> bool:
	for cell in _cells:
		if _single(_can[cell]):
			continue
		for m in range(1, 15):
			if not _can[cell] >> m & 1:
				continue
			var trial := Logic.new()
			trial._begin(_f)
			trial._can = _can.duplicate()
			trial._can[cell] = 1 << m
			trial._run(2)
			if trial._broken:
				_can[cell] &= ~(1 << m)
				_blame(cell, 3, &"TRY")
				_note(cell, _can)
				return true
	return false


func _surely_joined(cell: int, k: int) -> bool:
	var to := _f.neighbour(cell, k)
	if to < 0:
		return false
	return _can[cell] & _closed[k] == 0 or _can[to] & _closed[(k + 2) % 4] == 0


func _maybe_joined(cell: int, k: int) -> bool:
	var to := _f.neighbour(cell, k)
	if to < 0 or _surely_joined(cell, k):
		return false
	return _can[cell] & _open[k] != 0 and _can[to] & _open[(k + 2) % 4] != 0


## Finds the parts already joined for certain. False if there is a loop or a cut-off part.
func _join_parts() -> bool:
	var count := _can.size()
	_part.resize(count)
	_part_size.resize(count)
	_exits.resize(count)
	for cell in count:
		_part[cell] = cell
	for cell in _cells:
		for k: int in [1, 2]:
			if _surely_joined(cell, k):
				var a := _root(cell)
				var b := _root(_f.neighbour(cell, k))
				if a == b:
					return false
				_part[a] = b
	_part_size.fill(0)
	_exits.fill(0)
	for cell in _cells:
		_part[cell] = _root(cell)
		_part_size[_part[cell]] += 1
	for cell in _cells:
		for k in 4:
			if _maybe_joined(cell, k):
				_exits[_part[cell]] += 1
	for cell in _cells:
		if _part[cell] == cell and _exits[cell] == 0 and _part_size[cell] < _cells.size():
			return false
	return true


func _root(cell: int) -> int:
	while _part[cell] != cell:
		cell = _part[cell]
	return cell


## The pieces of this cell's part and of the parts around it.
func _members(cell: int) -> PackedInt32Array:
	var parts := {_part[cell]: true}
	for k in 4:
		var to := _f.neighbour(cell, k)
		if to >= 0:
			parts[_part[to]] = true
	var out := PackedInt32Array()
	for other in _cells:
		if other != cell and parts.has(_part[other]) and _single(_can[other]):
			out.append(other)
	return out


func _blame(cell: int, technique: int, reason: StringName) -> void:
	if technique >= _technique[cell]:
		if _reason[cell] != &"NEIGHBOUR" or technique > 1:
			_reason[cell] = reason
		_technique[cell] = technique


## Writes the step down if the piece has just one position left. `known` is what was settled before.
func _note(cell: int, known: PackedInt32Array, because := PackedInt32Array()) -> void:
	if _can[cell] == 0:
		_broken = true
		return
	if not _single(_can[cell]):
		return
	var s := LogicStep.new()
	s.cell = cell
	s.technique = _technique[cell]
	s.reason = _reason[cell]
	s.because = because
	if because.is_empty() and s.technique == 1:
		for k in 4:
			var to := _f.neighbour(cell, k)
			if to >= 0 and _single(known[to]):
				s.because.append(to)
	_steps.append(s)
