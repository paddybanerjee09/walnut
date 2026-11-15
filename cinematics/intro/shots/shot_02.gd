extends Control

signal finished

const GLANCE := preload("res://assets/staging/cinematics/intro/shot-02/02-02-glance-v2.png")
const SIGH := preload("res://assets/staging/cinematics/intro/shot-02/02-03-sigh-v2.png")
const RESUME := preload("res://assets/staging/cinematics/intro/shot-02/02-04-resume-v2.png")

var play_festival_preview := true

@onready var stage: Control = $DeskStage
@onready var festival: AudioStreamPlayer = $Festival


func _ready() -> void:
	stage.coins.hold_stack(4)
	if play_festival_preview:
		festival.play(14.0)
	var shot := create_tween().set_parallel()
	shot.tween_callback(stage.show_head.bind(GLANCE)).set_delay(0.7)
	shot.tween_callback(stage.show_head.bind(SIGH)).set_delay(1.4)
	shot.tween_callback(stage.show_head.bind(RESUME)).set_delay(2.6)
	shot.tween_callback(_finish).set_delay(3.5)


func _finish() -> void:
	festival.stop()
	finished.emit()
