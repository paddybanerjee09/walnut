extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const TOPPLE := preload("res://assets/staging/cinematics/intro/shot-04/04-01-topple.png")
const SETTLE := preload("res://assets/staging/cinematics/intro/shot-04/04-02-settle.png")
const QUESTION := preload("res://assets/staging/cinematics/intro/shot-04/04-03-question.png")

@onready var frame: Control = $Frame
@onready var pose: TextureRect = $Frame/Room/PoseOverlay
@onready var coin: AudioStreamPlayer = $Coin


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	var shot := create_tween().set_parallel()
	shot.tween_callback(_show_pose.bind(TOPPLE)).set_delay(0.1)
	shot.tween_callback(_tap.bind(0.94)).set_delay(0.12)
	shot.tween_callback(_tap.bind(1.12)).set_delay(0.24)
	shot.tween_callback(_tap.bind(0.83)).set_delay(0.44)
	shot.tween_callback(_show_pose.bind(SETTLE)).set_delay(0.6)
	shot.tween_callback(_show_pose.bind(QUESTION)).set_delay(1.7)
	shot.tween_callback(finished.emit).set_delay(4.0)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _show_pose(texture: Texture2D) -> void:
	pose.texture = texture


func _tap(pitch: float) -> void:
	coin.pitch_scale = pitch
	coin.play()
