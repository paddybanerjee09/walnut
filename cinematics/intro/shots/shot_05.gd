extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const FESTIVAL_START := 4.0
const FESTIVAL_END := FESTIVAL_START + 3.5
const RISE := preload("res://assets/staging/cinematics/intro/shot-05/05-03-rise-v2.png")
const WINDOW := preload("res://assets/staging/cinematics/intro/shot-05/05-04-window.png")
const REACTION := preload("res://assets/staging/cinematics/intro/shot-05/05-05-reaction.png")
const OPEN_DOOR := preload("res://assets/staging/cinematics/intro/shot-05/05-06-door.png")
const FIRST_STEP := preload("res://assets/staging/cinematics/intro/shot-05/05-07-walk-window.png")
const NEXT_STEP := preload("res://assets/staging/cinematics/intro/shot-05/05-08-approach-window.png")
const DOOR_STEP := preload("res://assets/staging/cinematics/intro/shot-05/05-09-walk-door.png")
const DOOR_APPROACH := preload("res://assets/staging/cinematics/intro/shot-05/05-12-approach-door.png")
const THRESHOLD := preload("res://assets/staging/cinematics/intro/shot-05/05-10-threshold.png")
# Sampled from the lit hood in Shot 4's final pose.
const HOOD_GREEN := Vector3(136.0, 148.0, 57.0) / 255.0

@onready var frame: Control = $Frame
@onready var room: TextureRect = $Frame/Room
@onready var village: TextureRect = $Frame/FrozenFestival
@onready var knob: TextureRect = $Frame/Knob
@onready var fade: ColorRect = $Frame/Fade
@onready var footstep: AudioStreamPlayer = $Footstep
@onready var door: AudioStreamPlayer = $Door


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	var shot := create_tween().set_parallel()
	shot.tween_callback(_show_pose.bind(RISE, Rect2(875, 280, 208, 205), Vector3(87, 114, 77))).set_delay(0.72)
	shot.tween_callback(_step_pose.bind(FIRST_STEP, Rect2(646, 245, 160, 162), Vector3(65, 97, 60))).set_delay(1.5)
	shot.tween_callback(_step_pose.bind(NEXT_STEP, Rect2(345, 248, 157, 165), Vector3(161, 144, 50))).set_delay(2.24)
	shot.tween_callback(_step_pose.bind(WINDOW, Rect2(227, 234, 153, 154), Vector3(58, 95, 62))).set_delay(3.0)
	shot.tween_callback(village.show).set_delay(FESTIVAL_START)
	shot.tween_callback(village.hide).set_delay(FESTIVAL_END)
	shot.tween_callback(_show_pose.bind(REACTION, Rect2(215, 229, 169, 164), Vector3(70, 104, 59))).set_delay(FESTIVAL_END)
	shot.tween_callback(_step_pose.bind(DOOR_STEP, Rect2(295, 236, 157, 158), Vector3(132, 134, 47))).set_delay(FESTIVAL_END + 1.0)
	shot.tween_callback(_step_pose.bind(DOOR_APPROACH, Rect2(442, 297, 98, 103), Vector3(140, 137, 49))).set_delay(FESTIVAL_END + 1.72)
	shot.tween_callback(_open_door).set_delay(FESTIVAL_END + 2.46)
	shot.tween_callback(_show_pose.bind(OPEN_DOOR, Rect2(), Vector3.ZERO)).set_delay(FESTIVAL_END + 2.96)
	shot.tween_property(fade, "modulate:a", 1.0, 0.5).from(0.0).set_delay(FESTIVAL_END + 3.0)
	shot.tween_callback(finished.emit).set_delay(FESTIVAL_END + 3.5)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _show_pose(texture: Texture2D, hood: Rect2, source_green: Vector3) -> void:
	room.texture = texture
	var palette := room.material as ShaderMaterial
	palette.set_shader_parameter(&"hood_bounds", Vector4(hood.position.x, hood.position.y, hood.end.x, hood.end.y))
	palette.set_shader_parameter(&"source_green", source_green / 255.0)
	palette.set_shader_parameter(&"hood_green", HOOD_GREEN)


func _step_pose(texture: Texture2D, hood: Rect2, source_green: Vector3) -> void:
	_show_pose(texture, hood, source_green)
	footstep.play()


func _open_door() -> void:
	_step_pose(THRESHOLD, Rect2(533, 204, 88, 86), Vector3(142, 143, 48))
	knob.show()
	door.play()
