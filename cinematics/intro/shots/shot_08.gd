extends Control

signal finished

const FRAME_SIZE := Vector2(1280, 720)
const WIDE := preload("res://assets/staging/cinematics/intro/shot-08/08-01-frozen-village.png")
const APPROACH := preload("res://assets/staging/cinematics/intro/shot-08/08-02-approach.png")
const NEXT_STEP := preload("res://assets/staging/cinematics/intro/shot-08/08-04-next-step.png")

@export var play_ambience_preview := true

@onready var frame: Control = $Frame
@onready var picture: TextureRect = $Frame/Picture
@onready var ambience: AudioStreamPlayer = $Ambience
@onready var hoot: AudioStreamPlayer = $Hoot
@onready var wings: AudioStreamPlayer = $Wings
@onready var landing: AudioStreamPlayer = $Landing
@onready var owl_landing: TextureRect = $Frame/OwlLanding


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	if play_ambience_preview:
		ambience.play(10.0)
	var owl_art := owl_landing.material as ShaderMaterial
	owl_art.set_shader_parameter(&"base_plate", APPROACH)
	_view(WIDE, 1.11, Vector2(-20, -35))
	var shot := create_tween()
	shot.tween_property(picture, "position", Vector2(-109, -40), 3.0)
	shot.tween_callback(_view.bind(APPROACH, 1.10, Vector2(-56, -63)))
	shot.tween_property(picture, "position", Vector2(-73, -40), 3.0)
	shot.parallel().tween_callback(_pose.bind(NEXT_STEP)).set_delay(1.15)
	shot.tween_callback(_view.bind(WIDE, 1.42, Vector2(-292, -151)))
	shot.tween_property(picture, "position", Vector2(-328, -170), 3.0)
	shot.tween_callback(_view.bind(NEXT_STEP, 1.0, Vector2.ZERO))
	shot.tween_callback(hoot.play)
	shot.tween_interval(2.0)
	shot.tween_callback(wings.play)
	shot.tween_interval(1.15)
	shot.tween_callback(owl_landing.show)
	shot.tween_property(owl_landing, "position", Vector2.ZERO, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	shot.tween_callback(landing.play)
	shot.tween_interval(1.5)
	shot.tween_callback(finished.emit)


func _view(texture: Texture2D, magnification: float, offset: Vector2) -> void:
	_pose(texture)
	picture.scale = Vector2.ONE * magnification
	picture.position = offset


func _pose(texture: Texture2D) -> void:
	picture.texture = texture


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5
