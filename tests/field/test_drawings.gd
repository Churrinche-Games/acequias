extends GutTest
## A vine stands in the middle of its round pool, however the piece is turned (Juan, 2026-12-22).

const MIDDLE := Vector2(100, 100)


func _box(art: String) -> Rect2:
	var image := Image.new()
	image.load_svg_from_string(FileAccess.get_file_as_string("res://src/art/%s.svg" % art))
	return Rect2(image.get_used_rect())


func test_the_pool_is_in_the_middle_of_its_cell() -> void:
	for art: String in ["end", "end-water"]:
		var box := _box(art)
		assert_almost_eq(box.get_center().x, MIDDLE.x, 1.0, art)
		# It opens up, so its round side is measured downwards.
		assert_almost_eq(box.end.y - MIDDLE.y, box.size.x / 2.0, 1.0, art)


func test_the_vines_stand_in_the_middle_of_the_pool() -> void:
	for art: String in ["vine-0", "vine-1", "vine-2"]:
		assert_lt(_box(art).get_center().distance_to(MIDDLE), 5.0, art)
