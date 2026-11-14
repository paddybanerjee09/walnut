extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)

var play_festival_preview := true

@onready var frame: Control = $Frame
@onready var window_view: TextureRect = $Frame/WindowView
@onready var festival: AudioStreamPlayer = $Festival


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	if play_festival_preview:
		festival.play(17.0)
	var shot := create_tween()
	shot.tween_interval(1.0)
	shot.tween_property(window_view, "position:x", -48.0, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	shot.tween_interval(1.0)
	await shot.finished
	festival.stop()
	finished.emit()


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5
