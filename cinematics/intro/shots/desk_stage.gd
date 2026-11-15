extends Control

const FRAME_SIZE := Vector2(1280, 720)

@onready var room: TextureRect = $Frame/Room
@onready var coins: Control = $Frame/Coins
@onready var picture: ShaderMaterial = room.material as ShaderMaterial


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()


func show_head(texture: Texture2D) -> void:
	picture.set_shader_parameter(&"head_pose", texture)
	picture.set_shader_parameter(&"change_head", true)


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
