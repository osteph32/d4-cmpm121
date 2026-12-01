## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const GRID := Vector2i(24, 24)
const TICK_SECONDS := 0.2
const CAMERA_OFFSET := Vector3(0, 18, 14)
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var trip := TripReplay.new(GRID)
var session: Session = trip.session
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var camera := Camera3D.new()
var cargo_model := MeshInstance3D.new()
var score_label := Label.new()
var _clock := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()
	_build_stage()
	_build_cargo()
	_build_hud()
	session.cargo_collected.connect(_on_cargo_collected)
	session.crashed.connect(_on_crashed)
	_draw_dragon()
	_draw_cargo()
	_update_score(session.score)


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	if session.over:
		if event is InputEventKey and event.pressed:
			if event.keycode == KEY_R:
				_watch_replay()
			elif event.keycode == KEY_ENTER:
				_restart()
		return
	if trip.playing:
		return
	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			trip.turn(DIRECTIONS[action])


func _process(delta: float) -> void:
	if session.over:
		return

	if not trip.playing and not session.dragon.started:
		return

	_clock += delta
	while _clock >= TICK_SECONDS and not session.over:
		_clock -= TICK_SECONDS
		trip.tick()
		_draw_dragon()


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	add_child(Stage.new(session.board.tiles, meshes))
	add_child(camera)
	var board_center := Vector3(GRID.x / 2.0, 0, GRID.y / 2.0)
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.look_at(board_center)
	camera.make_current()


func _build_cargo() -> void:
	cargo_model.mesh = meshes["cargo"]
	add_child(cargo_model)


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	hud.add_child(score_label)
	score_label.position = Vector2(20, 20)
	score_label.add_theme_font_size_override("font_size", 24)
	score_label.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Session emits this after updating growth, score, and cargo placement.
func _on_cargo_collected(total: int) -> void:
	_update_score(total)
	_draw_cargo()


func _update_score(total: int) -> void:
	var instructions := "Watching replay" if trip.playing else "Arrow keys to steer"
	score_label.text = ("Cargo Train Game\nCargo collected: %d\n%s" % [total, instructions])


func _on_crashed() -> void:
	var message := "Replay finished!" if trip.playing else "The train derailed!"
	score_label.text = (
		"%s\nCargo collected: %d\nR: Watch replay | Enter: New run" % [message, session.score]
	)


func _restart() -> void:
	_set_trip(TripReplay.new(GRID))


func _watch_replay() -> void:
	_set_trip(trip.playback())


func _set_trip(next_trip: TripReplay) -> void:
	trip = next_trip
	session = trip.session
	session.cargo_collected.connect(_on_cargo_collected)
	session.crashed.connect(_on_crashed)

	for segment in segments:
		segment.queue_free()
	segments.clear()

	_clock = 0.0
	_draw_dragon()
	_draw_cargo()
	_update_score(session.score)


func _draw_cargo() -> void:
	cargo_model.visible = session.cargo != Session.NO_CARGO
	if cargo_model.visible:
		cargo_model.position = _center(session.cargo)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)
