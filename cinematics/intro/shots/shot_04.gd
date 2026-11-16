extends Control

signal finished

const DeskAudio = preload("res://cinematics/intro/shots/desk_audio.gd")
const DeskStage = preload("res://cinematics/intro/shots/desk_stage.gd")

@onready var stage: DeskStage = $DeskStage
@onready var coin: AudioStreamPlayer = $Coin
@onready var curse: AudioStreamPlayer = $Curse


func _ready() -> void:
	stage.show_pose(DeskStage.Pose.REACH)
	stage.coins.hold_stack(4)
	coin.stream = DeskAudio.clink()
	curse.stream = DeskAudio.curse()
	var shot := create_tween().set_parallel()
	shot.tween_callback(_collapse).set_delay(0.1)
	shot.tween_callback(_tap.bind(0.89)).set_delay(0.24)
	shot.tween_callback(_tap.bind(1.05)).set_delay(0.37)
	shot.tween_callback(_tap.bind(0.94)).set_delay(0.55)
	shot.tween_callback(stage.show_pose.bind(DeskStage.Pose.SIGH)).set_delay(1.3)
	shot.tween_callback(finished.emit).set_delay(4.0)


func _collapse() -> void:
	stage.show_pose(DeskStage.Pose.STARTLE)
	stage.coins.scatter(0.65)
	curse.play()


func _tap(pitch: float) -> void:
	coin.pitch_scale = pitch
	coin.play()
