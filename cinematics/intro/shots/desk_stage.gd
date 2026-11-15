extends Control

const FRAME_SIZE := Vector2(1280, 720)
const DeskCoins = preload("res://cinematics/intro/shots/desk_coins.gd")
const HEAD_SIZE := Vector2(173.0, 184.0)
const CLASP := Vector2(988.0, 367.0)
const EXPRESSIONS = {
	&"neutral": preload("res://assets/staging/cinematics/intro/player-revision/head-neutral.svg"),
	&"worried": preload("res://assets/staging/cinematics/intro/player-revision/head-worried.svg"),
	&"shocked": preload("res://assets/staging/cinematics/intro/player-revision/head-shocked.svg"),
}

@onready var room: TextureRect = $Frame/Room
@onready var coins: DeskCoins = $Frame/Coins
@onready var picture: ShaderMaterial = room.material as ShaderMaterial
@onready var head: TextureRect = $Frame/Head


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	show_head(&"neutral")


func show_head(expression: StringName, look_to_window := false, angle := 0.0) -> void:
	head.texture = EXPRESSIONS[expression]
	head.flip_h = look_to_window
	head.size = HEAD_SIZE
	head.pivot_offset = HEAD_SIZE * Vector2(0.39 if look_to_window else 0.61, 0.93)
	head.position = CLASP - head.pivot_offset
	head.rotation = deg_to_rad(angle)


func reach_for_coin(duration: float) -> void:
	var motion := create_tween()
	motion.tween_method(_move_hand, 0.0, 1.0, duration * 0.45).set_trans(Tween.TRANS_SINE)
	motion.tween_method(_move_hand, 1.0, 0.0, duration * 0.55).set_trans(Tween.TRANS_SINE)
	coins.stack_next(duration)


func _move_hand(reach: float) -> void:
	picture.set_shader_parameter(&"reach", reach)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	$Frame.scale = Vector2.ONE * fit
	$Frame.position = (size - FRAME_SIZE * fit) * 0.5
