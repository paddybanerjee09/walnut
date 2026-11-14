extends Control

const SHOTS: Array[PackedScene] = [
	preload("res://cinematics/intro/shots/shot_00.tscn"),
	preload("res://cinematics/intro/shots/shot_01.tscn"),
	preload("res://cinematics/intro/shots/shot_02.tscn"),
	preload("res://cinematics/intro/shots/shot_03.tscn"),
	preload("res://cinematics/intro/shots/shot_04.tscn"),
	preload("res://cinematics/intro/shots/shot_05.tscn"),
	preload("res://cinematics/intro/shots/shot_07.tscn"),
]

@onready var festival: AudioStreamPlayer = $Festival


func _ready() -> void:
	_start_shot(0)


func _start_shot(index: int) -> void:
	var shot := SHOTS[index].instantiate()
	if index == 1:
		festival.play(8.0)
	if index >= 1 and index <= 3:
		shot.play_festival_preview = false
	if index == 4:
		festival.stop()
	shot.connect(&"finished", _on_shot_finished.bind(index, shot), CONNECT_ONE_SHOT)
	add_child(shot)


func _on_shot_finished(index: int, shot: Node) -> void:
	if index + 1 == SHOTS.size():
		festival.stop()
		return
	shot.queue_free()
	_start_shot(index + 1)
