extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const DialogueWindow = preload("res://cinematics/intro/dialogue/dialogue_window.gd")
const VillageStage = preload("res://cinematics/intro/shots/village_stage.gd")

const LINES: Array[Dictionary] = [
	{"speaker": "Owl", "text": "Be not afraid."},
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
@onready var stage: VillageStage = $Frame/VillageStage
@onready var ambience: AudioStreamPlayer = $Ambience
@onready var dialogue: DialogueWindow = $DialogueWindow

var camera_tween: Tween


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	stage.scale = Vector2.ONE * 1.50
	stage.position = Vector2(-340.0, -430.0)
	stage.show_player()
	stage.land_owl()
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
			_move_camera(1.55, Vector2(-371.0, -456.0), 4.5)
		3:
			stage.turn_player(true)
			_move_camera(1.70, Vector2(-419.0, -544.0), 2.7)
		5:
			stage.turn_player(false)
			_move_camera(1.66, Vector2(-441.0, -519.0), 4.0)
		7:
			_move_camera(1.72, Vector2(-485.0, -557.0), 4.0)


func _move_camera(zoom: float, offset: Vector2, duration: float) -> void:
	# A line can arrive while the camera is still travelling. Easing in again
	# from rest would stall it for a beat, so carry on at speed and ease out.
	var interrupted := camera_tween != null and camera_tween.is_running()
	if camera_tween:
		camera_tween.kill()
	camera_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	camera_tween.set_ease(Tween.EASE_OUT if interrupted else Tween.EASE_IN_OUT)
	camera_tween.tween_property(stage, "scale", Vector2.ONE * zoom, duration)
	camera_tween.tween_property(stage, "position", offset, duration)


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
