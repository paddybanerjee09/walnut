extends Control

signal finished

const DeskAudio = preload("res://cinematics/intro/shots/desk_audio.gd")
const DeskStage = preload("res://cinematics/intro/shots/desk_stage.gd")
const PICKUP_TIMES: Array[float] = [0.7, 1.95, 3.2, 4.45]
const HANDLE_TIME := 0.70

var play_festival_preview := true

@onready var stage: DeskStage = $DeskStage
@onready var festival: AudioStreamPlayer = $Festival
@onready var coin: AudioStreamPlayer = $Coin


func _ready() -> void:
	coin.stream = DeskAudio.clink()
	if play_festival_preview:
		festival.play(8.0)
	var shot := create_tween().set_parallel()
	var contact_time := HANDLE_TIME * DeskStage.PLACEMENT_POSE / DeskStage.POSE_COUNT
	for index in range(PICKUP_TIMES.size()):
		var time := PICKUP_TIMES[index]
		shot.tween_callback(stage.reach_for_coin.bind(HANDLE_TIME)).set_delay(time)
		shot.tween_callback(_clink.bind(index)).set_delay(time + contact_time)
	shot.tween_callback(_finish).set_delay(6.0)


func _clink(index: int) -> void:
	coin.pitch_scale = 0.96 + index * 0.035
	coin.play()


func _finish() -> void:
	festival.stop()
	finished.emit()
