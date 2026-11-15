extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const FESTIVAL_START := 4.0
const FESTIVAL_END := FESTIVAL_START + 3.5
const DeskStage = preload("res://cinematics/intro/shots/desk_stage.gd")
const RISE := preload("res://assets/staging/cinematics/intro/shot-05/05-03-rise-v2.png")
const WINDOW := preload("res://assets/staging/cinematics/intro/shot-05/05-04-window.png")
const REACTION := preload("res://assets/staging/cinematics/intro/shot-05/05-05-reaction.png")
const OPEN_DOOR_WITH_KNOB := preload("res://assets/staging/cinematics/intro/shot-05/05-11-left-knob.png")
const FIRST_STEP := preload("res://assets/staging/cinematics/intro/shot-05/05-07-walk-window.png")
const NEXT_STEP := preload("res://assets/staging/cinematics/intro/shot-05/05-08-approach-window.png")
const DOOR_STEP := preload("res://assets/staging/cinematics/intro/shot-05/05-09-walk-door.png")
const DOOR_APPROACH := preload("res://assets/staging/cinematics/intro/shot-05/05-12-approach-door.png")
const THRESHOLD := preload("res://assets/staging/cinematics/intro/shot-05/05-10-threshold.png")
const APPROACH_MASK := preload("res://assets/staging/cinematics/intro/shot-05/approach-player-mask.svg")
const THRESHOLD_MASK := preload("res://assets/staging/cinematics/intro/shot-05/threshold-player-mask.svg")
const STORM_SKY := preload("res://assets/staging/cinematics/intro/shot-06/06-01-overcast-sky.png")
const NEUTRAL_HEAD := preload("res://assets/staging/cinematics/intro/player-revision/head-neutral.svg")
const SHOCKED_HEAD := preload("res://assets/staging/cinematics/intro/player-revision/head-shocked.svg")

@onready var frame: Control = $Frame
@onready var room_art: ShaderMaterial = $Frame/Room.material as ShaderMaterial
@onready var village: TextureRect = $Frame/FrozenFestival
@onready var fade: ColorRect = $Frame/Fade
@onready var footstep: AudioStreamPlayer = $Footstep
@onready var door: AudioStreamPlayer = $Door
@onready var seated_desk: DeskStage = $SeatedDesk


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	room_art.set_shader_parameter(&"open_door_plate", OPEN_DOOR_WITH_KNOB)
	room_art.set_shader_parameter(&"storm_sky", STORM_SKY)
	seated_desk.show_head(&"worried", true, -4.0)
	seated_desk.coins.hold_scattered()
	var shot := create_tween().set_parallel()
	shot.tween_callback(_rise_from_desk).set_delay(0.72)
	shot.tween_callback(_step_pose.bind(FIRST_STEP, Rect2(518, 241, 409, 626), Rect2(646, 245, 160, 162), Vector3(65, 97, 60))).set_delay(1.5)
	shot.tween_callback(_step_pose.bind(NEXT_STEP, Rect2(234, 236, 388, 633), Rect2(345, 248, 157, 165), Vector3(161, 144, 50))).set_delay(2.24)
	shot.tween_callback(_step_pose.bind(WINDOW, Rect2(178, 223, 280, 595), Rect2(227, 234, 153, 154), Vector3(58, 95, 62))).set_delay(3.0)
	shot.tween_callback(village.show).set_delay(FESTIVAL_START)
	shot.tween_callback(village.hide).set_delay(FESTIVAL_END)
	shot.tween_callback(_react_to_village).set_delay(FESTIVAL_END)
	shot.tween_callback(_step_pose.bind(DOOR_STEP, Rect2(221, 220, 287, 615), Rect2(295, 236, 157, 158), Vector3(132, 134, 47))).set_delay(FESTIVAL_END + 1.0)
	shot.tween_callback(_approach_door).set_delay(FESTIVAL_END + 1.72)
	shot.tween_callback(_open_door).set_delay(FESTIVAL_END + 2.46)
	shot.tween_callback(_leave_room).set_delay(FESTIVAL_END + 2.96)
	shot.tween_property(fade, "modulate:a", 1.0, 0.5).from(0.0).set_delay(FESTIVAL_END + 3.0)
	shot.tween_callback(finished.emit).set_delay(FESTIVAL_END + 3.5)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _show_pose(texture: Texture2D, bounds: Rect2, hood: Rect2, source_green: Vector3) -> void:
	room_art.set_shader_parameter(&"pose_plate", texture)
	room_art.set_shader_parameter(&"pose_bounds", _box(bounds))
	room_art.set_shader_parameter(&"hood_bounds", _box(hood))
	room_art.set_shader_parameter(&"source_green", source_green / 255.0)
	room_art.set_shader_parameter(&"use_cutout", false)
	room_art.set_shader_parameter(&"source_foot", Vector2.ZERO)
	room_art.set_shader_parameter(&"head_bounds", Vector4.ZERO)
	room_art.set_shader_parameter(&"old_head_bounds", Vector4.ZERO)
	_place_player(Vector2.ZERO, 1.0)


func _step_pose(texture: Texture2D, bounds: Rect2, hood: Rect2, source_green: Vector3) -> void:
	_show_pose(texture, bounds, hood, source_green)
	footstep.play()


func _box(rect: Rect2) -> Vector4:
	return Vector4(rect.position.x, rect.position.y, rect.end.x, rect.end.y)


func _show_head(texture: Texture2D, bounds: Rect2, old_bounds: Rect2, flipped := false) -> void:
	room_art.set_shader_parameter(&"player_head", texture)
	room_art.set_shader_parameter(&"head_bounds", _box(bounds))
	room_art.set_shader_parameter(&"old_head_bounds", _box(old_bounds))
	room_art.set_shader_parameter(&"head_flipped", flipped)


func _rise_from_desk() -> void:
	seated_desk.hide()
	_show_pose(RISE, Rect2(838, 268, 382, 590), Rect2(875, 280, 208, 205), Vector3(87, 114, 77))
	_show_head(NEUTRAL_HEAD, Rect2(903, 292, 193, 182), Rect2(878, 287, 192, 179), true)


func _react_to_village() -> void:
	_show_pose(REACTION, Rect2(172, 215, 285, 601), Rect2(215, 229, 169, 164), Vector3(70, 104, 59))
	_show_head(SHOCKED_HEAD, Rect2(205, 237, 168, 154), Rect2(210, 240, 156, 132))


func _set_cutout(mask: Texture2D, source_foot: Vector2) -> void:
	room_art.set_shader_parameter(&"pose_mask", mask)
	room_art.set_shader_parameter(&"source_foot", source_foot)
	room_art.set_shader_parameter(&"use_cutout", true)


func _place_player(foot: Vector2, magnification: float) -> void:
	room_art.set_shader_parameter(&"screen_foot", foot)
	room_art.set_shader_parameter(&"pose_scale", magnification)


func _approach_door() -> void:
	_step_pose(DOOR_APPROACH, Rect2(378, 289, 222, 414), Rect2(442, 297, 98, 103), Vector3(140, 137, 49))
	_set_cutout(APPROACH_MASK, Vector2(467, 686))
	_place_player(Vector2(485, 753), 1.38)


func _open_door() -> void:
	_step_pose(THRESHOLD, Rect2(495, 201, 162, 338), Rect2(533, 204, 88, 86), Vector3(142, 143, 48))
	_set_cutout(THRESHOLD_MASK, Vector2(550, 519))
	_place_player(Vector2(551, 697), 1.73)
	room_art.set_shader_parameter(&"door_open", true)
	var exit_walk := create_tween().set_trans(Tween.TRANS_SINE)
	exit_walk.tween_method(_step_through_door, 0.0, 1.0, 0.50)
	door.play()


func _step_through_door(progress: float) -> void:
	_place_player(Vector2(551, 697).lerp(Vector2(550, 519), progress), lerpf(1.73, 1.0, progress))


func _leave_room() -> void:
	room_art.set_shader_parameter(&"pose_bounds", Vector4.ZERO)
