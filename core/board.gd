## The ground the dragon moves over: one tile kind per cell (Type Object).
## Rules ask what a kind means, never which kind it is, so a new kind is a new
## row in TILES plus a piece of the same name in tools/build_art.py.
class_name Board
extends RefCounted

## What each tile kind means to the rules.
const TILES := {
	"track": {"solid": false},
	"station": {"solid": false},
	"tunnel": {"solid": true},
}

var size: Vector2i
var tiles := {}  # Vector2i cell -> tile kind name


## A track yard ringed by tunnels, with a station platform: the default until you
## load levels from text files.
static func bordered(grid_size: Vector2i) -> Board:
	var board := Board.new()
	board.size = grid_size
	for x in grid_size.x:
		for y in grid_size.y:
			var edge := x == 0 or y == 0 or x == grid_size.x - 1 or y == grid_size.y - 1
			board.tiles[Vector2i(x, y)] = (
				"tunnel" if edge else ("station" if y == 2 and x >= 2 and x <= 4 else "track")
			)
	return board


static func seeded(grid_size: Vector2i, seed_value: int) -> Board:
	var board := Board.new()
	board.size = grid_size
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for x in grid_size.x:
		for y in grid_size.y:
			var edge := x == 0 or y == 0 or x == grid_size.x - 1 or y == grid_size.y - 1
			var roll := rng.randf()
			board.tiles[Vector2i(x, y)] = (
				"tunnel" if edge else ("station" if roll < 0.28 else "track")
			)
	for x in range(1, grid_size.x - 1):
		for y in range(1, grid_size.y - 1):
			var cell := Vector2i(x, y)
			if rng.randf() >= 0.05 or _has_tunnel_neighbor(board, cell):
				continue
			board.tiles[cell] = "tunnel"
	@warning_ignore("integer_division")
	var start: Vector2i = grid_size / 2
	for i in Dragon.SPAWN_LENGTH:
		board.tiles[start - Vector2i(i, 0)] = "track"
	_clear_unreachable(board, start)
	return board


static func _has_tunnel_neighbor(board: Board, cell: Vector2i) -> bool:
	for dir: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if board.kind_at(cell + dir) == "tunnel":
			return true
	return false


static func _clear_unreachable(board: Board, start: Vector2i) -> void:
	var reachable := {start: true}
	var frontier: Array[Vector2i] = [start]
	while not frontier.is_empty():
		var cell: Vector2i = frontier.pop_back()
		for dir: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + dir
			if board.tiles.has(next) and not board.is_solid(next) and not reachable.has(next):
				reachable[next] = true
				frontier.append(next)
	for cell in board.tiles:
		if not board.is_solid(cell) and not reachable.has(cell):
			board.tiles[cell] = "tunnel"


func kind_at(cell: Vector2i) -> String:
	return tiles.get(cell, "tunnel")  # off the board counts as tunnel


func is_solid(cell: Vector2i) -> bool:
	return TILES[kind_at(cell)].solid
