extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const GLANCE := preload("res://assets/staging/cinematics/intro/shot-02/02-02-glance-v2.png")
const SIGH := preload("res://assets/staging/cinematics/intro/shot-02/02-03-sigh-v2.png")
const RESUME := preload("res://assets/staging/cinematics/intro/shot-02/02-04-resume-v2.png")

var play_festival_preview := true

@onready var frame: Control = $Frame
@onready var pose_overlay: TextureRect = $Frame/PoseOverlay
@onready var festival: AudioStreamPlayer = $Festival


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	# Shot 1 starts this same recording at 8 seconds and plays for 6.
	if play_festival_preview:
		festival.play(14.0)
	var shot := create_tween().set_parallel()
	shot.tween_callback(_show_pose.bind(GLANCE)).set_delay(0.7)
	shot.tween_callback(_show_pose.bind(SIGH)).set_delay(1.4)
	shot.tween_callback(_show_pose.bind(RESUME)).set_delay(2.1)
	shot.tween_callback(_finish).set_delay(3.0)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _show_pose(pose: Texture2D) -> void:
	pose_overlay.texture = pose


func _finish() -> void:
	festival.stop()
	finished.emit()
