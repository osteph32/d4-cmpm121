extends "res://tests/test_case.gd"

var board := Board.bordered(Vector2i(6, 4))


func test_border_is_solid() -> void:
	assert_true(board.is_solid(Vector2i(0, 2)))
	assert_true(board.is_solid(Vector2i(5, 3)))


func test_inside_is_open() -> void:
	assert_eq(board.kind_at(Vector2i(2, 2)), "station")
	assert_eq(board.kind_at(Vector2i(2, 1)), "track")
	assert_true(not board.is_solid(Vector2i(2, 2)))
	assert_true(not board.is_solid(Vector2i(2, 1)))


func test_off_the_board_counts_as_tunnel() -> void:
	assert_true(board.is_solid(Vector2i(-1, 9)))


func test_seeded_same_seed_same_map() -> void:
	assert_eq(Board.seeded(Vector2i(28, 28), 7).tiles, Board.seeded(Vector2i(28, 28), 7).tiles)
	assert_ne(Board.seeded(Vector2i(28, 28), 7).tiles, Board.seeded(Vector2i(28, 28), 8).tiles)


func test_seeded_start_is_clear() -> void:
	for seed_value in [0, 7, 121, 99999]:
		var generated := Board.seeded(Vector2i(28, 28), seed_value)
		var start := _dragon_start(Vector2i(28, 28))
		assert_true(not generated.is_solid(start))
		for i in Dragon.SPAWN_LENGTH:
			assert_true(not generated.is_solid(start - Vector2i(i, 0)))


func test_seeded_every_open_cell_reachable_from_start() -> void:
	for seed_value in [0, 7, 121, 99999]:
		var generated := Board.seeded(Vector2i(28, 28), seed_value)
		var start := _dragon_start(Vector2i(28, 28))
		var seen := {start: true}
		var frontier: Array[Vector2i] = [start]
		while not frontier.is_empty():
			var cell: Vector2i = frontier.pop_back()
			for dir: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var next := cell + dir
				if (
					generated.tiles.has(next)
					and not generated.is_solid(next)
					and not seen.has(next)
				):
					seen[next] = true
					frontier.append(next)
		var open := 0
		for cell in generated.tiles:
			if not generated.is_solid(cell):
				open += 1
				assert_true(seen.has(cell))
		assert_true(open > 0)


func _dragon_start(grid_size: Vector2i) -> Vector2i:
	@warning_ignore("integer_division")
	return grid_size / 2


func test_every_kind_has_rules() -> void:
	for cell in board.tiles:
		assert_true(board.tiles[cell] in Board.TILES)
