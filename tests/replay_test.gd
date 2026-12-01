extends "res://tests/test_case.gd"


func test_replay_preserves_quick_turns_and_ignores_live_input() -> void:
	var trip := TripReplay.new(Vector2i(24, 24), 121)
	trip.turn(Vector2i.UP)
	trip.turn(Vector2i.LEFT)
	trip.turn(Vector2i.DOWN)
	trip.tick()
	var first_body := trip.session.dragon.body.duplicate()
	trip.tick()

	var replay := trip.playback()
	replay.turn(Vector2i.RIGHT)
	replay.tick()
	assert_eq(replay.session.dragon.body, first_body)
	replay.tick()
	assert_eq(replay.session.dragon.body, trip.session.dragon.body)
	assert_eq(replay.session.dragon.heading, trip.session.dragon.heading)
	assert_eq(replay.session.cargo, trip.session.cargo)
	assert_eq(replay.session.score, trip.session.score)
	assert_eq(replay.session.over, trip.session.over)

	var final_body := replay.session.dragon.body.duplicate()
	replay.tick()
	assert_eq(replay.session.dragon.body, final_body)
	assert_eq(replay.tick_index, 2)


func test_replay_reproduces_wall_crash() -> void:
	var trip := TripReplay.new(Vector2i(24, 24), 987)
	trip.turn(Vector2i.RIGHT)
	for i in 11:
		trip.tick()
	assert_true(trip.session.over)
	assert_eq(trip.session.dragon.body[0], Vector2i(23, 12))

	var replay := trip.playback()
	for i in trip.total_ticks:
		replay.tick()
	assert_eq(replay.session.dragon.body, trip.session.dragon.body)
	assert_eq(replay.session.cargo, trip.session.cargo)
	assert_eq(replay.session.score, trip.session.score)
	assert_true(replay.session.over)
	assert_eq(replay.tick_index, trip.total_ticks)


func test_golden_replay_matches_known_ending() -> void:
	var path := "res://tests/fixtures/golden_trip.json"
	assert_true(FileAccess.file_exists(path))
	if not FileAccess.file_exists(path):
		return

	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_true(parsed is Dictionary)
	if not parsed is Dictionary:
		return

	var data: Dictionary = parsed
	var grid := Vector2i(int(data.grid[0]), int(data.grid[1]))
	var replay := TripReplay.new(grid, int(data.seed))
	assert_eq(data.level, TripReplay.LEVEL_ID)
	replay.playing = true
	replay.total_ticks = int(data.total_ticks)

	for entry in data.turns:
		(
			replay
			. turns
			. append(
				{
					"tick": int(entry.tick),
					"direction": Vector2i(int(entry.direction[0]), int(entry.direction[1])),
				}
			)
		)

	for i in replay.total_ticks:
		replay.tick()

	var expected: Dictionary = data.expected
	var expected_body: Array[Vector2i] = []
	for cell in expected.body:
		expected_body.append(Vector2i(int(cell[0]), int(cell[1])))

	assert_eq(replay.session.dragon.body, expected_body)
	assert_eq(replay.session.score, int(expected.score))
	assert_eq(replay.session.over, expected.over)
	assert_eq(replay.session.cargo, Vector2i(int(expected.cargo[0]), int(expected.cargo[1])))
	assert_eq(replay.tick_index, replay.total_ticks)
