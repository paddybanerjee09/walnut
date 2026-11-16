extends Control

const FRAME_SIZE := Vector2(1280, 720)
const DeskCoins = preload("res://cinematics/intro/shots/desk_coins.gd")
const WINDOW := preload("res://assets/staging/cinematics/intro/shot-02/02-02-glance-v2.png")
const SIGH := preload("res://assets/staging/cinematics/intro/shot-02/02-03-sigh-v2.png")
const FOCUS := preload("res://assets/staging/cinematics/intro/shot-02/02-04-resume-v2.png")
const STARTLE := preload("res://assets/staging/cinematics/intro/animation/desk-startle.png")
const COIN_POSES := preload("res://assets/staging/cinematics/intro/animation/desk-coin-poses.svg")
const CELL := Vector2(266, 218)
const POSE_COUNT := 7
const PLACEMENT_POSE := POSE_COUNT - 1

@onready var room: TextureRect = $Frame/Room
@onready var plate: ShaderMaterial = room.material as ShaderMaterial
@onready var coins: DeskCoins = $Frame/Coins
@onready var coin_pose: Sprite2D = $Frame/CoinPose


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	coin_pose.texture = COIN_POSES


func show_pose(pose: Texture2D) -> void:
	room.texture = pose


func reach_for_coin(duration: float) -> void:
	var index := coins.stacked
	plate.set_shader_parameter(&"animating_pickup", true)
	var motion := create_tween()
	for pose in range(POSE_COUNT):
		motion.tween_callback(_show_coin_pose.bind(index, pose))
		motion.tween_interval(duration / POSE_COUNT)
	motion.tween_callback(_finish_coin)


func _show_coin_pose(index: int, pose: int) -> void:
	coin_pose.region_rect = Rect2(Vector2(index, pose) * CELL, CELL)
	coin_pose.show()
	coins.show_pickup_pose(pose)


func _finish_coin() -> void:
	coin_pose.hide()
	plate.set_shader_parameter(&"animating_pickup", false)
	coins.finish_pickup()


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	$Frame.scale = Vector2.ONE * fit
	$Frame.position = (size - FRAME_SIZE * fit) * 0.5
