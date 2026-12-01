extends SceneTree

const Roads = preload("res://game/scripts/world_map_road_utils.gd")


func _initialize() -> void:
	_test_four_lane_corridors()
	_test_one_way_carriageways()
	_test_tagged_width_validation()
	_test_default_class_widths()
	print("WorldMapRoadUtils: lane counts, four-lane widths, one-way carriageways and OSM width validation passed")
	quit()


func _test_four_lane_corridors() -> void:
	var props := {"lanes": "4", "lanes:forward": "2", "lanes:backward": "2"}
	assert(Roads.road_lane_count(props) == 4)
	assert(is_equal_approx(Roads.road_width("primary", props), 15.6),
		"A two-by-two road must provide four 3.5 m lanes plus 1.6 m total margins")


func _test_one_way_carriageways() -> void:
	var props := {"lanes": "2", "oneway": "yes"}
	assert(Roads.road_is_oneway(props))
	assert(is_equal_approx(Roads.road_width("trunk", props), 8.6),
		"A separated two-lane one-way carriageway must be sized independently")
	var reverse := {"lanes": "2", "oneway": "-1"}
	assert(Roads.road_is_oneway(reverse))


func _test_tagged_width_validation() -> void:
	var valid := {"lanes": "4", "width": "15.5"}
	assert(is_equal_approx(Roads.road_width("primary", valid), 15.5),
		"A plausible surveyed OSM width must be preserved")
	var contradictory := {"lanes": "2", "width": "5"}
	assert(is_equal_approx(Roads.road_width("primary", contradictory), 8.6),
		"A 5 m width tag must not squeeze two driving lanes")


func _test_default_class_widths() -> void:
	assert(is_equal_approx(Roads.road_width("service"), 3.6))
	assert(is_equal_approx(Roads.road_width("residential"), 5.5))
	assert(is_equal_approx(Roads.road_width("footway"), 1.8))
