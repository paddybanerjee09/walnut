extends Control

signal finished

const FRAME_SIZE := Vector2(1280, 720)
const VillageStage = preload("res://cinematics/intro/shots/village_stage.gd")

@export var play_ambience_preview := true

@onready var frame: Control = $Frame
@onready var stage: VillageStage = $Frame/VillageStage
@onready var ambience: AudioStreamPlayer = $Ambience
@onready var hoot: AudioStreamPlayer2D = $Hoot
@onready var wings: AudioStreamPlayer = $Wings
@onready var landing: AudioStreamPlayer = $Landing


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	if play_ambience_preview:
		ambience.play(10.0)

	# 8A establishes the frozen crowd. 8D cuts straight behind the standing Player.
	stage.scale = Vector2.ONE * 1.10
	stage.position = Vector2(-20, -34)
	var shot := create_tween()
	shot.tween_property(stage, "position", Vector2(-102, -38), 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	shot.tween_callback(_cut_behind_player)
	shot.tween_interval(0.45)
	shot.tween_callback(hoot.play)
	shot.tween_interval(1.25)
	shot.tween_callback(wings.play)
	shot.tween_method(stage.set_owl_flight, 0.0, 1.0, 1.48)
	shot.tween_callback(stage.land_owl)
	shot.tween_callback(landing.play)
	shot.tween_interval(1.6)
	shot.tween_callback(finished.emit)


func _cut_behind_player() -> void:
	stage.scale = Vector2.ONE * 1.06
	stage.position = Vector2(-25, -35)
	stage.show_player()


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5
