## Records inputs in order before each simulation tick.
class_name TripReplay
extends RefCounted

const LEVEL_ID := "default_yard_v1"

var grid_size: Vector2i
var random_seed: int
var level_id := LEVEL_ID
var session: Session
var tick_index := 0
var total_ticks := 0
var playing := false
var turns: Array[Dictionary] = []
var _next_turn := 0


func _init(size: Vector2i, seed_value: int = 121) -> void:
	grid_size = size
	random_seed = seed_value
	session = Session.new(grid_size, random_seed)


func turn(direction: Vector2i) -> void:
	if playing or session.over:
		return
	turns.append({"tick": tick_index, "direction": direction})
	session.dragon.turn(direction)


func tick() -> void:
	if session.over or (playing and tick_index >= total_ticks):
		return
	if playing:
		while _next_turn < turns.size() and turns[_next_turn].tick == tick_index:
			session.dragon.turn(turns[_next_turn].direction)
			_next_turn += 1
	session.tick()
	tick_index += 1
	if not playing:
		total_ticks = tick_index


func playback() -> TripReplay:
	var replay := TripReplay.new(grid_size, random_seed)
	replay.level_id = level_id
	replay.turns = turns.duplicate(true)
	replay.total_ticks = total_ticks
	replay.playing = true
	return replay
