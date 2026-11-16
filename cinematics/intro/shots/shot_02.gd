extends Control

signal finished

const DeskStage = preload("res://cinematics/intro/shots/desk_stage.gd")

var play_festival_preview := true

@onready var stage: DeskStage = $DeskStage
@onready var festival: AudioStreamPlayer = $Festival


func _ready() -> void:
	stage.coins.hold_stack(4)
	if play_festival_preview:
		festival.play(14.0)
	var shot := create_tween().set_parallel()
	shot.tween_callback(stage.show_pose.bind(DeskStage.Pose.GLANCE)).set_delay(0.7)
	shot.tween_callback(stage.show_pose.bind(DeskStage.Pose.SIGH)).set_delay(1.4)
	shot.tween_callback(stage.show_pose.bind(DeskStage.Pose.REACH)).set_delay(2.6)
	shot.tween_callback(_finish).set_delay(3.5)


func _finish() -> void:
	festival.stop()
	finished.emit()
