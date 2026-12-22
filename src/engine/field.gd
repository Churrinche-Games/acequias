class_name Field
extends RefCounted
## A vineyard: an N×N grid of channel pieces, the one way they all join, and how they start.
## A piece is its open sides as bits: up 1, right 2, down 4, left 8. 0 is a rock.

const STEP: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var n: int
var solution: PackedByteArray
var start: PackedByteArray
## The piece in the top row where the water comes in.
var toma: int

## cell * 4 + side: the piece there, or -1 at the border and at rocks.
var _neighbours := PackedInt32Array()


static func make(size: int, solved: PackedByteArray, begins: PackedByteArray, at: int) -> Field:
	var f := Field.new()
	f.n = size
	f.solution = solved
	f.start = begins
	f.toma = at
	f._neighbours.resize(size * size * 4)
	for cell in size * size:
		for k in 4:
			var to := Vector2i(cell % size, cell / size) + STEP[k]
			var inside := to.x >= 0 and to.y >= 0 and to.x < size and to.y < size
			var other := to.y * size + to.x
			f._neighbours[cell * 4 + k] = other if inside and solved[other] else -1
	return f


## Rows of hexadecimal digits split by "/".
static func parse(solved: String, begins: String, at: int) -> Field:
	return make(solved.get_slice("/", 0).length(), _masks(solved), _masks(begins), at)


func text() -> String:
	return _text(solution)


func start_text() -> String:
	return _text(start)


## A piece after some quarter turns clockwise.
static func turn(mask: int, times: int) -> int:
	for i in times:
		mask = (mask << 1 | mask >> 3) & 15
	return mask


func neighbour(cell: int, side: int) -> int:
	return _neighbours[cell * 4 + side]


## 1 for each piece the water reaches with the pieces turned like this.
func wet(masks: PackedByteArray) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(n * n)
	for cell in flow(masks):
		out[cell] = 1
	return out


## The pieces the water reaches, nearest to the toma first.
func flow(masks: PackedByteArray) -> PackedInt32Array:
	var order := PackedInt32Array([toma])
	var seen := PackedByteArray()
	seen.resize(n * n)
	seen[toma] = 1
	var i := 0
	while i < order.size():
		var cell := order[i]
		i += 1
		for k in 4:
			var to := neighbour(cell, k)
			if to < 0 or seen[to] or not masks[cell] >> k & 1:
				continue
			if masks[to] >> (k + 2) % 4 & 1:
				seen[to] = 1
				order.append(to)
	return order


func is_rock(cell: int) -> bool:
	return solution[cell] == 0


## Vines grow where a channel ends.
func is_vine(cell: int) -> bool:
	return cell != toma and solution[cell] in [1, 2, 4, 8]


func vines() -> PackedInt32Array:
	var out := PackedInt32Array()
	for cell in n * n:
		if is_vine(cell):
			out.append(cell)
	return out


## How many cells aren't rocks.
func pieces() -> int:
	return n * n - solution.count(0)


static func _masks(rows: String) -> PackedByteArray:
	var out := PackedByteArray()
	for digit in rows.replace("/", ""):
		out.append(digit.hex_to_int())
	return out


func _text(masks: PackedByteArray) -> String:
	var rows := PackedStringArray()
	for r in n:
		var row := ""
		for c in n:
			row += "%x" % masks[r * n + c]
		rows.append(row)
	return "/".join(rows)
