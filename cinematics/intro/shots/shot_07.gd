extends Control

signal finished

const FRAME_SIZE := Vector2(1280, 720)
const BEAT := 2.5

@export var play_ambience_preview := true

@export var plates: Array[Texture2D]

@onready var frame: Control = $Frame
@onready var picture: TextureRect = $Frame/Picture
@onready var player: TextureRect = $Frame/PlayerReaction
@onready var ambience: AudioStreamPlayer = $Ambience


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	_set_view(0, Vector2(-42, -24), Vector2(1.06, 1.06))
	if play_ambience_preview:
		ambience.play()
		create_tween().tween_property(ambience, "volume_db", 4.0, 2.0).from(-32.0)
	var shot := create_tween()
	shot.tween_property(picture, "position", Vector2(-12, -18), BEAT)
	shot.tween_callback(_set_view.bind(1, Vector2(-16, -28), Vector2(1.08, 1.08)))
	shot.tween_property(picture, "position", Vector2(-73, -24), BEAT)
	shot.tween_callback(_set_view.bind(2, Vector2.ZERO, Vector2.ONE))
	shot.tween_property(picture, "scale", Vector2(1.10, 1.10), BEAT)
	shot.tween_callback(_show_reaction)
	shot.tween_property(picture, "position", Vector2(-123, -29), BEAT).set_trans(Tween.TRANS_SINE)
	shot.parallel().tween_property(player, "scale", Vector2.ONE * 1.06, BEAT).set_trans(Tween.TRANS_SINE)
	shot.parallel().tween_property(player, "position:x", 174.0, BEAT).set_trans(Tween.TRANS_SINE)
	shot.tween_callback(finished.emit)


func _set_view(index: int, offset: Vector2, magnification: Vector2) -> void:
	picture.texture = plates[index]
	picture.position = offset
	picture.scale = magnification
	picture.pivot_offset = FRAME_SIZE * 0.5 if index == 2 else Vector2.ZERO


func _show_reaction() -> void:
	_set_view(1, Vector2(-150, -39), Vector2.ONE * 1.18)
	player.show()


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5
