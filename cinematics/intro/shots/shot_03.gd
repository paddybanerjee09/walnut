extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const DANCE_STEP := preload("res://assets/staging/cinematics/intro/shot-03/03-02-dance-step.png")
const DANCE_LANDING := preload("res://assets/staging/cinematics/intro/shot-03/03-03-dance-landing.png")

var play_festival_preview := true

@onready var frame: Control = $Frame
@onready var window_view: TextureRect = $Frame/WindowView
@onready var dancers: TextureRect = $Frame/WindowView/Dancers
@onready var festival: AudioStreamPlayer = $Festival


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	if play_festival_preview:
		festival.play(17.5)
	var shot := create_tween()
	var dance := create_tween()
	for beat in range(3):
		dance.tween_interval(0.42)
		dance.tween_callback(_set_dance_pose.bind(DANCE_STEP))
		dance.tween_interval(0.38)
		dance.tween_callback(_set_dance_pose.bind(DANCE_LANDING))
		dance.tween_interval(0.43)
		dance.tween_callback(_set_dance_pose.bind(null))
	shot.tween_interval(1.0)
	shot.tween_property(window_view, "position:x", -48.0, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	shot.tween_interval(1.0)
	await shot.finished
	festival.stop()
	finished.emit()


func _set_dance_pose(pose: Texture2D) -> void:
	dancers.texture = pose


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5
