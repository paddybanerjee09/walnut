extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const DURATION := 6.0
const POSE_BLEND := 0.08
const POSES: Array[Texture2D] = [
	preload("res://assets/staging/cinematics/intro/shot-01/01-01-opening-coins-v3.png"),
	preload("res://assets/staging/cinematics/intro/shot-01/01-02-reach-v2.png"),
	preload("res://assets/staging/cinematics/intro/shot-01/01-03-lift-v1.png"),
	preload("res://assets/staging/cinematics/intro/shot-01/01-04-place-v2.png"),
	preload("res://assets/staging/cinematics/intro/shot-01/01-05-build-v1.png"),
	preload("res://assets/staging/cinematics/intro/shot-01/01-06-nudge-v2.png"),
	preload("res://assets/staging/cinematics/intro/shot-01/01-07-release-v1.png"),
]
const POSE_TIMES: Array[float] = [0.0, 1.0, 1.47, 2.12, 3.24, 4.5, 5.15]
const CONTACT_TIMES: Array[float] = [2.17, 3.29, 4.55]

var play_festival_preview := true

@onready var frame: Control = $Frame
@onready var room: TextureRect = $Frame/Room
@onready var incoming_pose: TextureRect = $Frame/IncomingPose
@onready var festival: AudioStreamPlayer = $Festival
@onready var coin: AudioStreamPlayer = $Coin


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	room.texture = POSES[0]
	incoming_pose.hide()
	if play_festival_preview:
		festival.play(8.0)
	var shot := create_tween().set_parallel()
	for index in range(1, POSES.size()):
		var time := POSE_TIMES[index]
		shot.tween_callback(_begin_pose.bind(POSES[index])).set_delay(time)
		shot.tween_property(incoming_pose, "modulate:a", 1.0, POSE_BLEND).from(0.0).set_delay(time)
		shot.tween_callback(_end_pose).set_delay(time + POSE_BLEND)
	for time in CONTACT_TIMES:
		shot.tween_callback(coin.play).set_delay(time)
	shot.tween_callback(_finish).set_delay(DURATION)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _begin_pose(pose: Texture2D) -> void:
	incoming_pose.texture = pose
	incoming_pose.modulate.a = 0.0
	incoming_pose.show()


func _end_pose() -> void:
	room.texture = incoming_pose.texture
	incoming_pose.hide()


func _finish() -> void:
	festival.stop()
	coin.stop()
	finished.emit()
