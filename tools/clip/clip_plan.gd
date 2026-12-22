extends RefCounted
## The gameplay clip's script: a field already begun; each piece that turns sends the water further,
## from the toma on; the last one, and the vineyard greens. Captions for a muted autoplay.
## Nothing is random, so every run is the same.

## The trail board played, a 5x5, and how many of its pieces are already right when the clip starts.
const BOARD := 8
const START_PIECES := 5
## Seconds: the first tap, between the taps on one piece, and before the next piece.
const FIRST_AT := 0.8
const TAP_EVERY := 0.28
const PIECE_EVERY := 0.75
## The longest the vines and the condor take.
const GREENING := 2.4
const LENGTH := 18.0
const CAPTIONS: Array[Dictionary] = [
	{
		"from": 0.0,
		"to": 4.2,
		"es": "El agua baja de los Andes",
		"en": "Water comes down from the Andes"
	},
	{
		"from": 4.4,
		"to": 8.6,
		"es": "Girá las piezas del canal",
		"en": "Turn the pieces of the channel"
	},
	{"from": 8.8, "to": 12.8, "es": "Que no quede nada seco", "en": "Leave nothing dry"},
	{"from": 13.0, "to": 15.6, "es": "¡Reverdece la viña!", "en": "And the vineyard turns green!"},
]


static func field() -> Field:
	return BoardLibrary.new().trail(BOARD)


## Every turn that solves the field, piece by piece, in the order the water reaches them.
static func _turns() -> Array[PackedInt32Array]:
	var f := field()
	var out: Array[PackedInt32Array] = []
	for cell in f.flow(f.solution):
		var taps := PackedInt32Array()
		var mask := f.start[cell]
		while mask != f.solution[cell]:
			mask = Field.turn(mask, 1)
			taps.append(cell)
		out.append(taps)
	return out


## The cells turned before the clip, once per quarter turn.
static func start_turns() -> PackedInt32Array:
	var out := PackedInt32Array()
	for taps in _turns().slice(0, START_PIECES):
		out.append_array(taps)
	return out


## Every tap in order: {"at", "cell"}.
static func moves() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var at := FIRST_AT
	for taps in _turns().slice(START_PIECES):
		for cell in taps:
			out.append({"at": at, "cell": cell})
			at += TAP_EVERY
		if not taps.is_empty():
			at += PIECE_EVERY - TAP_EVERY
	return out


## The caption on screen at time t; {} between captions.
static func caption_at(t: float) -> Dictionary:
	for c: Dictionary in CAPTIONS:
		if t >= float(c.from) and t < float(c.to):
			return c
	return {}
