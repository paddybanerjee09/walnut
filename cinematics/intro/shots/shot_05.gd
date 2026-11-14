extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const RISE := preload("res://assets/staging/cinematics/intro/shot-05/05-03-rise-v2.png")
const ROOM := preload("res://assets/staging/cinematics/intro/shot-05/05-02-room.png")
const WINDOW := preload("res://assets/staging/cinematics/intro/shot-05/05-04-window.png")
const REACTION := preload("res://assets/staging/cinematics/intro/shot-05/05-05-reaction.png")
const OPEN_DOOR := preload("res://assets/staging/cinematics/intro/shot-05/05-06-door.png")
const CHAIR_FEET := Vector2(696.0, 632.0)
const WINDOW_FEET := Vector2(219.0, 594.0)
const DOOR_FEET := Vector2(429.0, 389.0)

@onready var frame: Control = $Frame
@onready var room: TextureRect = $Frame/Room
@onready var player: AnimatedSprite2D = $Frame/Player
@onready var village: TextureRect = $Frame/FrozenFestival
@onready var fade: ColorRect = $Frame/Fade
@onready var footstep: AudioStreamPlayer = $Footstep
@onready var door: AudioStreamPlayer = $Door


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	var shot := create_tween().set_parallel()
	shot.tween_callback(_show_room.bind(RISE)).set_delay(0.72)
	shot.tween_callback(_start_walk.bind(CHAIR_FEET, 1.94, &"walk_w")).set_delay(1.5)
	shot.tween_property(player, "position", WINDOW_FEET, 1.5).from(CHAIR_FEET).set_delay(1.5)
	shot.tween_property(player, "scale", Vector2.ONE * 1.79, 1.5).from(Vector2.ONE * 1.94).set_delay(1.5)
	shot.tween_callback(_show_room.bind(WINDOW)).set_delay(3.0)
	shot.tween_callback(village.show).set_delay(4.0)
	shot.tween_callback(village.hide).set_delay(5.5)
	shot.tween_callback(_show_room.bind(REACTION)).set_delay(5.5)
	shot.tween_callback(_start_walk.bind(WINDOW_FEET, 1.79, &"walk_ne")).set_delay(6.5)
	shot.tween_property(player, "position", DOOR_FEET, 1.68).from(WINDOW_FEET).set_delay(6.5)
	shot.tween_property(player, "scale", Vector2.ONE * 1.37, 1.68).from(Vector2.ONE * 1.79).set_delay(6.5)
	shot.tween_callback(_open_door).set_delay(7.96)
	shot.tween_property(player, "modulate:a", 0.0, 0.28).from(1.0).set_delay(8.18)
	shot.tween_property(fade, "modulate:a", 1.0, 0.5).from(0.0).set_delay(8.5)
	for time in [1.60, 1.97, 2.33, 2.69, 6.62, 7.0, 7.38, 7.76, 8.13]:
		shot.tween_callback(footstep.play).set_delay(time)
	shot.tween_callback(finished.emit).set_delay(9.0)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _show_room(texture: Texture2D) -> void:
	player.hide()
	player.stop()
	room.texture = texture


func _start_walk(feet: Vector2, sprite_scale: float, animation: StringName) -> void:
	room.texture = ROOM
	player.position = feet
	player.scale = Vector2.ONE * sprite_scale
	player.show()
	player.play(animation, 1.4)


func _open_door() -> void:
	room.texture = OPEN_DOOR
	player.play(&"walk_n", 1.2)
	door.play()
