extends GutTest

var _condor: CondorView


func before_each() -> void:
	_condor = add_child_autofree(CondorView.new())
	_condor.set_process(false)
	_condor.size = Vector2(680, 900)
	_condor.sky = Rect2(0, 0, 680, 150)


func test_it_is_in_the_sky_when_the_field_opens() -> void:
	assert_true(_condor.is_seen())
	assert_true(_condor.sky.has_point(_condor.pose().at))


func test_it_glides_across_leaves_and_comes_back_the_other_way() -> void:
	var first := _condor.pose()
	_condor.advance(1.0)
	var way := signf(_condor.pose().at.x - first.at.x)
	assert_eq(first.flip, way > 0.0, "it flies where it looks")
	var waited := 0.0
	while _condor.is_seen() and waited < 60.0:
		_condor.advance(0.5)
		waited += 0.5
	assert_false(_condor.is_seen())
	while not _condor.is_seen() and waited < 60.0:
		_condor.advance(0.5)
		waited += 0.5
	var back := _condor.pose()
	_condor.advance(1.0)
	assert_eq(signf(_condor.pose().at.x - back.at.x), -way)
	assert_eq(_condor.pose().flip, not first.flip)


func test_it_never_covers_what_is_above_the_sky() -> void:
	for i in 400:
		_condor.advance(0.25)
		if _condor.is_seen():
			var p := _condor.pose()
			assert_true(p.at.y - p.size.y / 2.0 >= -0.5 and p.at.y <= 150.0)


func test_it_sweeps_over_the_field_once_and_goes_back_to_the_sky() -> void:
	var usual: Vector2 = _condor.pose().size
	_condor.sweep()
	_condor.advance(CondorView.SWEEP_TIME / 2.0)
	assert_gt(_condor.pose().at.y, 150.0, "over the field")
	assert_gt(_condor.pose().size.x, usual.x * 1.5, "closer")
	_condor.advance(CondorView.SWEEP_TIME)
	assert_true(not _condor.is_seen() or _condor.pose().at.y <= 150.0)
