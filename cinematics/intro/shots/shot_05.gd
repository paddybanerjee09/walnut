extends Control

signal finished

enum WalkPose { RISE, FIRST_STEP, NEXT_STEP, WINDOW, REACTION, DOOR_STEP, APPROACH, THRESHOLD }

const FRAME_SIZE := Vector2(1280.0, 720.0)
const CEL := Vector2(348, 470)
const PLATE_TO_FRAME := FRAME_SIZE / Vector2(1672, 941)
const WALK_ORIGINS: Array[Vector2] = [
	Vector2(646, 215), Vector2(398, 184), Vector2(190, 186),
	Vector2(145, 177), Vector2(143, 176), Vector2(165, 172),
]
const FESTIVAL_START := 4.0
const FESTIVAL_END := FESTIVAL_START + 3.5
const DeskStage = preload("res://cinematics/intro/shots/desk_stage.gd")
const OPEN_DOOR_WITH_KNOB := preload("res://assets/staging/cinematics/intro/shot-05/05-11-left-knob.png")
const STORM_SKY := preload("res://assets/staging/cinematics/intro/shot-06/06-01-overcast-sky.png")

@onready var frame: Control = $Frame
@onready var actor: Sprite2D = $Frame/WalkPose
@onready var village: TextureRect = $Frame/FrozenFestival
@onready var fade: ColorRect = $Frame/Fade
@onready var footstep: AudioStreamPlayer = $Footstep
@onready var door: AudioStreamPlayer = $Door
@onready var desk: DeskStage = $DeskStage


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	desk.room_art.set_shader_parameter(&"open_door_plate", OPEN_DOOR_WITH_KNOB)
	desk.room_art.set_shader_parameter(&"storm_sky", STORM_SKY)
	desk.show_pose(DeskStage.Pose.SIGH)
	desk.coins.hold_scattered()
	var shot := create_tween().set_parallel()
	shot.tween_callback(_rise_from_desk).set_delay(0.72)
	shot.tween_callback(_step_pose.bind(WalkPose.FIRST_STEP)).set_delay(1.5)
	shot.tween_callback(_step_pose.bind(WalkPose.NEXT_STEP)).set_delay(2.24)
	shot.tween_callback(_step_pose.bind(WalkPose.WINDOW)).set_delay(3.0)
	shot.tween_callback(village.show).set_delay(FESTIVAL_START)
	shot.tween_callback(village.hide).set_delay(FESTIVAL_END)
	shot.tween_callback(_show_room_pose.bind(WalkPose.REACTION)).set_delay(FESTIVAL_END)
	shot.tween_callback(_step_pose.bind(WalkPose.DOOR_STEP)).set_delay(FESTIVAL_END + 1.0)
	shot.tween_callback(_approach_door).set_delay(FESTIVAL_END + 1.72)
	shot.tween_callback(_open_door).set_delay(FESTIVAL_END + 2.46)
	shot.tween_callback(_cross_doorway).set_delay(FESTIVAL_END + 2.61)
	shot.tween_callback(_reach_threshold).set_delay(FESTIVAL_END + 2.78)
	shot.tween_callback(actor.hide).set_delay(FESTIVAL_END + 2.96)
	shot.tween_property(fade, "modulate:a", 1.0, 0.5).from(0.0).set_delay(FESTIVAL_END + 3.0)
	shot.tween_callback(finished.emit).set_delay(FESTIVAL_END + 3.5)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _show_pose(pose: WalkPose, origin: Vector2, magnification: float = 1.0) -> void:
	actor.region_rect = Rect2(Vector2(pose * CEL.x, 0.0), CEL)
	actor.position = origin
	actor.scale = Vector2.ONE * magnification
	actor.show()


func _show_room_pose(pose: WalkPose) -> void:
	_show_pose(pose, WALK_ORIGINS[pose])


func _step_pose(pose: WalkPose) -> void:
	_show_room_pose(pose)
	footstep.play()


func _rise_from_desk() -> void:
	desk.player_pose.hide()
	_show_room_pose(WalkPose.RISE)


func _approach_door() -> void:
	_door_step(WalkPose.APPROACH, Vector2(89, 397), Vector2(485, 753), 1.38)


func _open_door() -> void:
	desk.room_art.set_shader_parameter(&"door_open", true)
	_door_step(WalkPose.THRESHOLD, Vector2(55, 318), Vector2(551, 697), 1.73)
	door.play()


func _cross_doorway() -> void:
	_door_step(WalkPose.APPROACH, Vector2(89, 397), Vector2(551, 604), 1.14)


func _reach_threshold() -> void:
	_door_step(WalkPose.THRESHOLD, Vector2(55, 318), Vector2(550, 519), 1.0)


func _door_step(pose: WalkPose, source_foot: Vector2, screen_foot: Vector2, magnification: float) -> void:
	_show_pose(pose, (screen_foot - source_foot * magnification) * PLATE_TO_FRAME, magnification)
	footstep.play()
