extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.dragon.turn(Vector2i.RIGHT)
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_track_inside_a_tunnel() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_cargo_starts_on_unoccupied_track() -> void:
	for seed_value in range(20):
		var session := Session.new(Vector2i(10, 10), seed_value)
		assert_true(session.cargo != Session.NO_CARGO)
		assert_true(not session.board.is_solid(session.cargo))
		assert_true(not session.dragon.body.has(session.cargo))
		assert_eq(session.score, 0)


func test_collecting_cargo_grows_and_scores() -> void:
	var session := Session.new(Vector2i(10, 10))
	var previous_tail: Vector2i = session.dragon.body.back()
	var previous_length := session.dragon.body.size()
	session.cargo = Vector2i(6, 5)
	session.dragon.turn(Vector2i.RIGHT)

	session.tick()

	assert_eq(session.score, 1)
	assert_eq(session.dragon.body.size(), previous_length + 1)
	assert_eq(session.dragon.body.back(), previous_tail)
	assert_true(session.cargo != Session.NO_CARGO)
	assert_true(not session.board.is_solid(session.cargo))
	assert_true(not session.dragon.body.has(session.cargo))


func test_moving_without_cargo_keeps_length_and_score() -> void:
	var session := Session.new(Vector2i(10, 10))
	var previous_length := session.dragon.body.size()
	session.cargo = Vector2i(1, 1)
	session.dragon.turn(Vector2i.RIGHT)

	session.tick()

	assert_eq(session.score, 0)
	assert_eq(session.dragon.body.size(), previous_length)
	assert_eq(session.cargo, Vector2i(1, 1))


func test_same_seed_repeats_cargo_placement() -> void:
	var first := Session.new(Vector2i(10, 10), 42)
	var second := Session.new(Vector2i(10, 10), 42)
	assert_eq(first.cargo, second.cargo)

	first.cargo = Vector2i(6, 5)
	second.cargo = Vector2i(6, 5)
	first.tick()
	second.tick()

	assert_eq(first.cargo, second.cargo)


func test_hitting_a_tunnel_ends_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	for y in range(1, 5):
		session.board.tiles[Vector2i(5, y)] = "track"
	session.dragon.turn(Vector2i.UP)
	for i in 4:
		session.tick()
		assert_true(not session.over)
	session.tick()
	assert_true(session.over)
	assert_eq(session.dragon.body[0], Vector2i(5, 0))


func test_biting_the_body_ends_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.dragon.turn(Vector2i.UP)
	session.dragon.body = [
		Vector2i(5, 4),
		Vector2i(5, 5),
		Vector2i(4, 5),
		Vector2i(3, 5),
		Vector2i(3, 4),
		Vector2i(3, 3),
		Vector2i(4, 3),
		Vector2i(5, 3),
		Vector2i(6, 3),
	]
	session.tick()
	assert_true(session.over)


func test_chasing_the_tail_into_the_cell_it_leaves_is_safe() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.dragon.turn(Vector2i.UP)
	session.dragon.body = [
		Vector2i(5, 4),
		Vector2i(5, 5),
		Vector2i(4, 5),
		Vector2i(3, 5),
		Vector2i(3, 4),
		Vector2i(3, 3),
		Vector2i(4, 3),
		Vector2i(5, 3),
	]
	session.tick()
	assert_true(not session.over)
	assert_eq(session.dragon.body[0], Vector2i(5, 3))


func test_a_crashed_session_stays_still() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.dragon.turn(Vector2i.UP)
	for i in 5:
		session.tick()
	var body := session.dragon.body
	session.tick()
	assert_eq(session.dragon.body, body)


func test_filling_the_available_track_leaves_no_cargo() -> void:
	var session := Session.new(Vector2i(10, 10))
	var pickup := Vector2i(6, 5)

	# Leave only the train's cells and the pickup cell open.
	for cell in session.board.tiles:
		if not session.dragon.body.has(cell) and cell != pickup:
			session.board.tiles[cell] = "tunnel"
	session.cargo = pickup
	session.dragon.turn(Vector2i.RIGHT)

	session.tick()

	assert_eq(session.score, 1)
	assert_eq(session.dragon.body.size(), 5)
	assert_eq(session.cargo, Session.NO_CARGO)
