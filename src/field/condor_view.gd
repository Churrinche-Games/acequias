class_name CondorView
extends Control
## The condor: it glides across the sky now and then, and sweeps over the field when it is solved.
## Condors soar, so it never flaps; it only rises, sinks and leans.

const PASS_TIME := 15.0
const AWAY_TIME := 5.0
const SWEEP_TIME := 1.8
const WIDTH := 150.0
const SWEEP_WIDTH := 380.0
const SHAPE := 0.6

## Where it glides, in this control's coordinates.
var sky := Rect2()

## It is already on its way when the field opens.
var _age := PASS_TIME * 0.3
var _sweep_age := -1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func sweep() -> void:
	_sweep_age = 0.0


func is_sweeping() -> bool:
	return _sweep_age >= 0.0


func is_seen() -> bool:
	return is_sweeping() or fposmod(_age, PASS_TIME + AWAY_TIME) < PASS_TIME


## at: its middle. size. lean: in radians. flip: it looks right (the drawing looks left).
func pose() -> Dictionary:
	if is_sweeping():
		var t := _sweep_age / SWEEP_TIME
		var from := Vector2(size.x + SWEEP_WIDTH * 0.5, sky.end.y + (size.y - sky.end.y) * 0.75)
		var to := Vector2(-SWEEP_WIDTH * 0.5, sky.end.y + (size.y - sky.end.y) * 0.2)
		var at := from.lerp(to, t) + Vector2(0, sin(t * PI) * 60.0)
		return {
			"at": at, "size": Vector2(1, SHAPE) * SWEEP_WIDTH, "lean": 0.12 - t * 0.2, "flip": false
		}
	var trip := int(_age / (PASS_TIME + AWAY_TIME))
	var gone := fposmod(_age, PASS_TIME + AWAY_TIME) / PASS_TIME
	var right := trip % 2 == 1
	# Every other trip is farther away: smaller and lower.
	var wide := WIDTH * (0.72 if right else 1.0)
	var x := lerpf(-wide, sky.size.x + wide, gone if right else 1.0 - gone)
	var top := wide * SHAPE * 0.6
	var y := top + (sky.size.y * (0.5 if right else 0.42) - top) * (0.5 + 0.5 * sin(gone * 7.0))
	return {
		"at": sky.position + Vector2(x, maxf(y, top)),
		"size": Vector2(1, SHAPE) * wide,
		"lean": cos(gone * 7.0) * 0.09,
		"flip": right,
	}


## Moves it on by dt seconds (every frame; tests call it directly).
func advance(dt: float) -> void:
	if is_sweeping():
		_sweep_age += dt
		if _sweep_age >= SWEEP_TIME:
			_sweep_age = -1.0
			# Out of sight for a while.
			_age = (
				(floorf(_age / (PASS_TIME + AWAY_TIME)) + 1.0) * (PASS_TIME + AWAY_TIME) - AWAY_TIME
			)
	else:
		_age += dt
	queue_redraw()


func _process(delta: float) -> void:
	advance(delta)


func _draw() -> void:
	if is_seen():
		var p := pose()
		if is_sweeping():
			Drawings.condor_shadow(self, p.at + Vector2(-26, 70), p.size * 0.8, p.lean, p.flip)
		Drawings.condor(self, p.at, p.size, p.lean, p.flip)
