extends Control

signal coin_placed

enum Pose { REST, GLANCE, SIGH, REACH, STARTLE, PLACE }

const FRAME_SIZE := Vector2(1280, 720)
const DeskCoins = preload("res://cinematics/intro/shots/desk_coins.gd")
const CEL := Vector2(232, 513)

@onready var frame: Control = $Frame
@onready var room_art: ShaderMaterial = $Frame/Room.material as ShaderMaterial
@onready var coins: DeskCoins = $Frame/Coins
@onready var player_pose: Sprite2D = $Frame/PlayerPose


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	show_pose(Pose.REST)


func show_pose(pose: Pose) -> void:
	player_pose.region_rect = Rect2(Vector2(pose * CEL.x, 0.0), CEL)
	player_pose.show()


func reach_for_coin(duration: float) -> void:
	show_pose(Pose.REACH)
	coins.lift_next()
	var motion := create_tween()
	motion.tween_interval(duration * 0.45)
	motion.tween_callback(_place_coin)
	motion.tween_interval(duration * 0.55)
	motion.tween_callback(show_pose.bind(Pose.REST))


func _place_coin() -> void:
	show_pose(Pose.PLACE)
	coins.finish_pickup()
	coin_placed.emit()


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5
