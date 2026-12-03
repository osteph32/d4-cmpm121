class_name ReplayStore
extends RefCounted

const SAVE_PATH := "user://last_trip.json"
const MAX_TICKS := 100000


static func save_trip(trip: TripReplay, path: String = SAVE_PATH) -> Error:
	if not trip.session.over:
		return ERR_INVALID_DATA

	var inputs: Array = []
	for entry in trip.turns:
		var direction: Vector2i = entry.direction
		inputs.append({"tick": entry.tick, "direction": [direction.x, direction.y]})

	var data := {
		"version": 1,
		"level": trip.level_id,
		"grid": [trip.grid_size.x, trip.grid_size.y],
		"seed": trip.random_seed,
		"total_ticks": trip.total_ticks,
		"turns": inputs,
	}
	if not _valid(data):
		return ERR_INVALID_DATA

	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	return file.get_error()


static func load_trip(path: String = SAVE_PATH) -> TripReplay:
	if not FileAccess.file_exists(path):
		return null

	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not _valid(data):
		return null

	var replay := TripReplay.new(Vector2i(int(data.grid[0]), int(data.grid[1])), int(data.seed))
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

	# Verify that the recording ends at its recorded crash.
	for i in replay.total_ticks:
		replay.tick()
	if not replay.session.over or replay.tick_index != replay.total_ticks:
		return null
	return replay.playback()


static func _valid(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	if data.get("version") != 1 or data.get("level") != TripReplay.LEVEL_ID:
		return false
	if not _pair(data.get("grid")) or int(data.grid[0]) < 1 or int(data.grid[1]) < 1:
		return false
	if not _integer(data.get("seed")) or abs(data.seed) > 2147483647:
		return false
	if (
		not _integer(data.get("total_ticks"))
		or data.total_ticks < 1
		or data.total_ticks > MAX_TICKS
	):
		return false
	return _valid_turns(data.get("turns"), int(data.total_ticks))


static func _valid_turns(inputs: Variant, total_ticks: int) -> bool:
	if not inputs is Array or inputs.is_empty():
		return false

	var previous_tick := -1
	for entry in inputs:
		if not entry is Dictionary or not _integer(entry.get("tick")):
			return false
		if entry.tick < 0 or entry.tick < previous_tick or entry.tick >= total_ticks:
			return false
		if (
			not _pair(entry.get("direction"))
			or abs(entry.direction[0]) + abs(entry.direction[1]) != 1
		):
			return false
		previous_tick = int(entry.tick)
	return true


static func _integer(value: Variant) -> bool:
	if value is int:
		return true
	if value is float:
		return is_finite(value) and value == floor(value)
	return false


static func _pair(value: Variant) -> bool:
	return value is Array and value.size() == 2 and _integer(value[0]) and _integer(value[1])
