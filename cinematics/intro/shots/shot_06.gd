extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const SKY_DURATION := 2.5
const DESCENT_DURATION := 4.0
const STEP_INTERVAL := 0.30
# Foot contacts in the 1280 × 720 framing of the exterior plate.
const PLANKS := [
	Vector2(696, 309), Vector2(658, 344), Vector2(620, 382),
	Vector2(581, 419), Vector2(542, 458), Vector2(503, 498),
	Vector2(464, 537), Vector2(426, 575), Vector2(386, 614),
]
const GROUND := Vector2(334, 659)
# Boot contact within each cropped drawing, in texture pixels.
const BOOTS := [Vector2(85, 797), Vector2(86, 797), Vector2(197, 797)]

@export var poses: Array[Texture2D]

@onready var frame: Control = $Frame
@onready var sky: TextureRect = $Frame/Sky
@onready var player: Sprite2D = $Frame/Player
@onready var ambience: AudioStreamPlayer = $Ambience
@onready var footstep: AudioStreamPlayer = $Footstep


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	ambience.play()
	var opening := create_tween().set_parallel()
	opening.tween_property(ambience, "volume_db", 4.0, 2.0).from(-32.0)
	opening.tween_property(sky, "position", Vector2(-9.0, -12.0), SKY_DURATION)
	opening.tween_property(ambience, "volume_db", -32.0, 0.18).set_delay(SKY_DURATION + DESCENT_DURATION - 0.18)
	opening.tween_callback(_descend).set_delay(SKY_DURATION)


func _descend() -> void:
	sky.hide()
	player.show()
	_show_pose(2)
	var descent := create_tween()
	descent.tween_callback(_show_pose.bind(0))
	descent.tween_property(player, "position", Vector2(746, 279), 0.35)
	descent.tween_callback(_land.bind(1, 1.02))
	for index in PLANKS.size():
		descent.tween_interval(0.07)
		descent.tween_callback(_show_pose.bind(0))
		descent.tween_property(player, "position", PLANKS[index], STEP_INTERVAL - 0.07).set_trans(Tween.TRANS_SINE)
		descent.tween_callback(_land.bind(1, 0.96 + 0.08 * (index % 2)))
	descent.tween_callback(_show_pose.bind(0))
	descent.tween_property(player, "position", GROUND, STEP_INTERVAL)
	descent.tween_callback(_land.bind(2, 0.90))
	descent.tween_interval(DESCENT_DURATION - 0.35 - STEP_INTERVAL * (PLANKS.size() + 1))
	descent.tween_callback(_finish)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _show_pose(index: int) -> void:
	player.texture = poses[index]
	player.offset = -BOOTS[index]


func _land(index: int, pitch: float) -> void:
	_show_pose(index)
	footstep.pitch_scale = pitch
	footstep.play()


func _finish() -> void:
	ambience.stop()
	finished.emit()
