extends GutTest
## The gameplay clip's script (tools/clip): water moves at once, then the last turn and the greening,
## with short captions in both languages (docs: kit gameplay-clip.md).

const Plan := preload("res://tools/clip/clip_plan.gd")


## Plays the moves on the rules; the times of the first new water, the win and the last move.
func _play() -> Dictionary:
	var s := PlayState.start(Plan.field())
	for cell in Plan.start_turns():
		s.turn(cell)
	var wet := s.wet().count(1)
	var out := {"water": -1.0, "win": -1.0, "last": -1.0}
	for move: Dictionary in Plan.moves():
		assert_gt(float(move.at), float(out.last), "in order")
		assert_false(s.is_solved(), "no move after the win")
		out.last = move.at
		s.turn(move.cell)
		if s.wet().count(1) > wet and out.water < 0.0:
			out.water = move.at
		if s.is_solved():
			out.win = move.at
	return out


func test_water_moves_within_two_seconds() -> void:
	assert_between(float(_play().water), 0.0, 2.0)


func test_the_last_move_wins_with_time_for_the_vines_and_the_sheet() -> void:
	var played := _play()
	assert_eq(played.win, played.last)
	assert_lt(float(played.win) + Plan.GREENING + 2.0, Plan.LENGTH)


func test_the_clip_is_15_to_30_seconds() -> void:
	assert_between(Plan.LENGTH, 15.0, 30.0)


func test_captions_are_short_in_both_languages_and_never_overlap() -> void:
	var last_end := 0.0
	for c: Dictionary in Plan.CAPTIONS:
		assert_gte(float(c.from), last_end)
		assert_gt(float(c.to), float(c.from))
		assert_lte(float(c.to), Plan.LENGTH)
		last_end = c.to
		for lang in ["es", "en"]:
			assert_between(String(c[lang]).length(), 1, 34)


func test_caption_at_picks_the_caption_showing_then() -> void:
	var first: Dictionary = Plan.CAPTIONS[0]
	assert_eq(Plan.caption_at(float(first.from)), first)
	assert_eq(Plan.caption_at(Plan.LENGTH + 1.0), {})
