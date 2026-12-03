extends "res://tests/test_case.gd"

const TEST_PATH := "user://replay_store_test.json"


func test_saved_trip_loads_with_the_same_ending() -> void:
	var trip := TripReplay.new(Vector2i(24, 24), 987)
	trip.turn(Vector2i.UP)
	for i in 48:
		if trip.session.over:
			break
		trip.tick()
	trip.turn(Vector2i.LEFT)
	if not trip.session.over:
		for i in 48:
			if trip.session.over:
				break
			trip.tick()

	assert_eq(ReplayStore.save_trip(trip, TEST_PATH), OK)
	var replay := ReplayStore.load_trip(TEST_PATH)
	assert_true(replay != null)
	if replay != null:
		for i in replay.total_ticks:
			replay.tick()
		assert_eq(replay.session.dragon.body, trip.session.dragon.body)
		assert_eq(replay.session.cargo, trip.session.cargo)
		assert_eq(replay.session.score, trip.session.score)
		assert_true(replay.session.over)

	DirAccess.remove_absolute(TEST_PATH)


func test_invalid_recording_is_rejected() -> void:
	var file := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string('{"version": 1}')
	file.close()
	assert_true(ReplayStore.load_trip(TEST_PATH) == null)
	DirAccess.remove_absolute(TEST_PATH)
