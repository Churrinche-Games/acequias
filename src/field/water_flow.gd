class_name WaterFlow
extends RefCounted
## How the water looks on its way: it runs into the channels it has just reached, one piece after
## another, and drains from the ones that were cut off. Only for the eyes: the rules know at once
## what is wet, so nobody has to wait for it.

## Seconds: to fill a piece (less when the way is long), the longest run, what a turned piece takes to
## reach its place, and to drain.
const STEP := 0.1
const LONGEST := 0.7
const WAIT := 0.12
const DRAIN := 0.25

var _wet := PackedByteArray()
## Pieces being filled: {"in": side, "from": the piece before, "wait": seconds, "time": to fill it,
## "level": 0 to 1}.
var _filling := {}
## Pieces draining: how much is left, 1 to 0.
var _draining := {}


## Everything in place, with no show.
func settle(field: Field, masks: PackedByteArray) -> void:
	_wet = field.wet(masks)
	_filling.clear()
	_draining.clear()


func run(field: Field, masks: PackedByteArray) -> void:
	var before := _wet
	var old := _filling
	_wet = field.wet(masks)
	_filling = {}
	var parents := _parents(field, masks)
	var depth := {}
	for cell: int in parents:
		var from: int = parents[cell].from
		var moving: bool = (
			old.has(cell) and old[cell].from == from and old[cell].in == parents[cell].in
		)
		if moving:
			_filling[cell] = old[cell]
		elif not before[cell]:
			depth[cell] = int(depth.get(from, 0)) + 1
			_filling[cell] = {"in": parents[cell].in, "from": from, "level": 0.0}
	var deepest := 1
	for cell: int in depth:
		deepest = maxi(deepest, depth[cell])
	var step := minf(STEP, LONGEST / deepest)
	for cell: int in depth:
		var from: int = _filling[cell].from
		_filling[cell].time = step
		# After the piece it comes from, which is always earlier in this loop.
		_filling[cell].wait = _left(from) if _filling.has(from) else WAIT
	# Quick taps add to a run that is still going: the whole of it speeds up.
	var hurry := (WAIT + LONGEST) / maxf(WAIT + LONGEST, time_left())
	for cell: int in _filling:
		_filling[cell].wait *= hurry
		_filling[cell].time *= hurry
	for cell in _wet.size():
		if _wet[cell]:
			_draining.erase(cell)
		elif before[cell]:
			_draining[cell] = float(old[cell].level) if old.has(cell) else 1.0


func advance(dt: float) -> void:
	for cell: int in _filling.keys():
		var f: Dictionary = _filling[cell]
		var into := dt - float(f.wait)
		f.wait = maxf(0.0, -into)
		if into > 0.0:
			f.level += into / float(f.time)
			if f.level > 0.9999:
				_filling.erase(cell)
	for cell: int in _draining.keys():
		_draining[cell] -= dt / DRAIN
		if _draining[cell] <= 0.0:
			_draining.erase(cell)


func is_moving() -> bool:
	return not _filling.is_empty() or not _draining.is_empty()


## Until the last piece is full.
func time_left() -> float:
	var out := 0.0
	for cell: int in _filling:
		out = maxf(out, _left(cell))
	return out


## How full a piece is, 0 to 1.
func level(cell: int) -> float:
	if _filling.has(cell):
		return _filling[cell].level
	return float(_wet[cell])


## The side the water comes in from, or -1 when the piece isn't filling.
func entry(cell: int) -> int:
	return _filling[cell].in if _filling.has(cell) else -1


## What is left of the water in a piece that was cut off, 1 to 0.
func left_over(cell: int) -> float:
	return _draining.get(cell, 0.0)


func _left(cell: int) -> float:
	var f: Dictionary = _filling[cell]
	return float(f.wait) + float(f.time) * (1.0 - float(f.level))


## Every wet piece but the toma, nearest first: the piece the water comes from and the side it comes in.
static func _parents(field: Field, masks: PackedByteArray) -> Dictionary:
	var out := {}
	for cell in field.flow(masks):
		for k in 4:
			var to := field.neighbour(cell, k)
			if to < 0 or to == field.toma or out.has(to) or not masks[cell] >> k & 1:
				continue
			var side := (k + 2) % 4
			if masks[to] >> side & 1:
				out[to] = {"from": cell, "in": side}
	return out
