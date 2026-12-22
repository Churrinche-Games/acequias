extends SceneTree
## Writes src/boards/boards.json: the trail and the daily boards, each with the grade its place
## asks for. Every place has its own seed, so the file is the same on every run and machine.
##   $GODOT --headless --path . -s tools/boards/build_boards.gd [-- --out <path>]

const WEEK := [
	[5, "easy"],
	[6, "easy"],
	[6, "medium"],
	[7, "medium"],
	[7, "medium"],
	[8, "medium"],
	[9, "hard"],
]
## Size, how many, the opening, and the grades that repeat after it.
const TRAIL := [
	[4, 6, "EEEEEM", "E"],
	[5, 14, "EEEEM", "EM"],
	[6, 20, "EEEM", "EMM"],
	[7, 25, "EEEM", "EMMH"],
	[8, 20, "EEEM", "EMMH"],
	[9, 15, "EEEM", "EMMH"],
]
const GRADES := {"E": "easy", "M": "medium", "H": "hard"}
const SEED := 20270104

var _places: Array = []
var _made: Array = []


func _init() -> void:
	for group: Array in TRAIL:
		for i: int in group[1]:
			var opening: String = group[2]
			var letter: String = opening[i] if i < opening.length() else group[3][(i - opening.length()) % group[3].length()]
			_places.append([group[0], GRADES[letter], _rocks(group[0], i)])
	var trail_size := _places.size()
	for day in BoardLibrary.DAYS:
		var weekday: Array = WEEK[day % 7]
		_places.append([weekday[0], weekday[1], _rocks(weekday[0], day / 7)])
	_made.resize(_places.size())
	var task := WorkerThreadPool.add_group_task(_make.bind(0), _places.size())
	WorkerThreadPool.wait_for_group_task_completion(task)
	var again := _replace_repeats()
	var data := {"trail": _made.slice(0, trail_size), "daily": _made.slice(trail_size)}
	var args := OS.get_cmdline_user_args()
	var out := args[1] if args.size() == 2 and args[0] == "--out" else BoardLibrary.PATH
	var file := FileAccess.open(out, FileAccess.WRITE)
	if file == null:
		printerr("can't write ", out)
		quit(1)
		return
	file.store_string(_json(data))
	file.close()
	print("wrote %d trail and %d daily boards (%d repeats remade)" % [
		trail_size, BoardLibrary.DAYS, again
	])
	quit()


func _make(place: int, attempt: int) -> void:
	var rng := Mulberry32.new(SEED + place * 7919 + attempt * 104729)
	var wanted: String = _places[place][1]
	while true:
		var f := Generator.generate(_places[place][0], _places[place][2], rng)
		if String(Logic.grade(Logic.measure(f))) == wanted:
			_made[place] = [f.text(), f.start_text(), f.toma, wanted]
			return


## Every second field from 6x6 on has rocks.
static func _rocks(n: int, i: int) -> int:
	return n - 4 if n >= 6 and i % 2 == 1 else 0


func _replace_repeats() -> int:
	var seen := {}
	var again := 0
	for place in _made.size():
		var attempt := 1
		while seen.has(_made[place][0]):
			_make(place, attempt)
			attempt += 1
			again += 1
		seen[_made[place][0]] = true
	return again


## One board per line, so changes show in a diff.
func _json(data: Dictionary) -> String:
	var parts := PackedStringArray()
	for key: String in data:
		var lines := PackedStringArray()
		for entry: Array in data[key]:
			lines.append(JSON.stringify(entry))
		parts.append('"%s": [\n%s\n]' % [key, ",\n".join(lines)])
	return "{%s}\n" % ",\n".join(parts)
