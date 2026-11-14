extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const DialogueWindow = preload("res://cinematics/intro/dialogue/dialogue_window.gd")

const LINES: Array[Dictionary] = [
	{"speaker": "Owl", "text": "Fear not."},
	{"speaker": "Owl", "emotion": "perplexed", "text": "How strange..."},
	{"speaker": "Owl", "text": "You appear to be the only one not turned into a statue."},
	{"speaker": "Player", "emotion": "shocked", "text": "W-what happened?"},
	{"speaker": "Player", "emotion": "shocked", "text": "This can't be real. Am I dreaming?"},
	{"speaker": "Owl", "text": "There is a lot you don't know..."},
	{"speaker": "Owl", "text": "But if you're the only one unaffected by the curse, then I suppose it is your burden to find out."},
	{"speaker": "Owl", "text": "Your journey has only begun."},
]

@export var play_ambience_preview: bool = true
@export var player_portrait: Texture2D
@export var player_shocked_portrait: Texture2D
@export var owl_portrait: Texture2D
@export var owl_perplexed_portrait: Texture2D

@onready var frame: Control = $Frame
@onready var picture: TextureRect = $Frame/Picture
@onready var ambience: AudioStreamPlayer = $Ambience
@onready var dialogue: DialogueWindow = $DialogueWindow

var camera_tween: Tween


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	dialogue.line_started.connect(_reframe_for_line)
	dialogue.finished.connect(_finish_dialogue)
	if play_ambience_preview:
		ambience.play(24.0)
	dialogue.start(LINES, {
		"Player": {"default": player_portrait, "shocked": player_shocked_portrait},
		"Owl": {"default": owl_portrait, "perplexed": owl_perplexed_portrait},
	})


func _reframe_for_line(index: int, _line: Dictionary) -> void:
	match index:
		0:
			_move_camera(1.08, Vector2(-76.0, -16.0), 4.5)
		3:
			_move_camera(1.15, Vector2(-106.0, -36.0), 2.7)
		5:
			_move_camera(1.21, Vector2(-255.0, -42.0), 4.0)
		7:
			_move_camera(1.24, Vector2(-286.0, -58.0), 4.0)


func _move_camera(zoom: float, offset: Vector2, duration: float) -> void:
	if camera_tween:
		camera_tween.kill()
	camera_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	camera_tween.tween_property(picture, "scale", Vector2.ONE * zoom, duration)
	camera_tween.tween_property(picture, "position", offset, duration)


func _finish_dialogue() -> void:
	var ending := create_tween()
	ending.tween_interval(1.0)
	if play_ambience_preview:
		ending.parallel().tween_property(ambience, "volume_db", -40.0, 1.0)
		ending.tween_callback(ambience.stop)
	ending.tween_callback(finished.emit)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5
