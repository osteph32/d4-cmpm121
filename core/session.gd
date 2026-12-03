## One run: movement, collect cargo, train grows, and score increases.
class_name Session
extends RefCounted

signal cargo_collected(score: int)
signal crashed

const NO_CARGO := Vector2i(-1, -1)

var board: Board
var dragon: Dragon
var cargo := NO_CARGO
var score := 0
var over := false
var _rng := RandomNumberGenerator.new()


func _init(grid_size: Vector2i, random_seed: int = 121) -> void:
	board = Board.seeded(grid_size, random_seed)
	dragon = Dragon.new(grid_size)
	_rng.seed = random_seed
	_spawn_cargo()


func tick() -> void:
	if over:
		return
	var previous_tail: Vector2i = dragon.body.back()
	dragon.tick()

	var head := dragon.body[0]
	if board.is_solid(head) or (head != previous_tail and dragon.body.find(head, 1) != -1):
		over = true
		crashed.emit()
		return

	if cargo != NO_CARGO and head == cargo:
		dragon.body.append(previous_tail)
		score += 1
		_spawn_cargo()
		cargo_collected.emit(score)


func _spawn_cargo() -> void:
	var available: Array[Vector2i] = []

	for x in board.size.x:
		for y in board.size.y:
			var cell := Vector2i(x, y)
			if not board.is_solid(cell) and not dragon.body.has(cell):
				available.append(cell)

	cargo = NO_CARGO
	if not available.is_empty():
		cargo = available[_rng.randi_range(0, available.size() - 1)]
