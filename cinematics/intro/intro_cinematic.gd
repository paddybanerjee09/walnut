extends Control

const SHOTS: Array[PackedScene] = [
	preload("res://cinematics/intro/shots/shot_00.tscn"),
	preload("res://cinematics/intro/shots/shot_01.tscn"),
	preload("res://cinematics/intro/shots/shot_02.tscn"),
	preload("res://cinematics/intro/shots/shot_03.tscn"),
	preload("res://cinematics/intro/shots/shot_04.tscn"),
	preload("res://cinematics/intro/shots/shot_05.tscn"),
	preload("res://cinematics/intro/shots/shot_07.tscn"),
	preload("res://cinematics/intro/shots/shot_08.tscn"),
	preload("res://cinematics/intro/shots/shot_09.tscn"),
	preload("res://cinematics/intro/shots/shot_10.tscn"),
	preload("res://cinematics/intro/shots/shot_11.tscn"),
]
const SKY_INDEX := 6
const OWL_GAZE_INDEX := 9
const TREEHOUSE := "res://scenes/treehouse.tscn"

@onready var festival: AudioStreamPlayer = $Festival
@onready var ominous: AudioStreamPlayer = $Ominous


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
	if index >= SKY_INDEX and index <= OWL_GAZE_INDEX:
		shot.play_ambience_preview = false
	if index == SKY_INDEX:
		ominous.play()
		create_tween().tween_property(ominous, "volume_db", 4.0, 2.0).from(-32.0)
	if index == OWL_GAZE_INDEX:
		create_tween().tween_property(ominous, "volume_db", -40.0, 4.0)
	if index == OWL_GAZE_INDEX + 1:
		ominous.stop()
	shot.connect(&"finished", _on_shot_finished.bind(index, shot), CONNECT_ONE_SHOT)
	add_child(shot)


func _on_shot_finished(index: int, shot: Node) -> void:
	if index + 1 == SHOTS.size():
		var result := get_tree().change_scene_to_file(TREEHOUSE)
		if result != OK:
			push_error("Unable to load the treehouse after the intro: %s" % error_string(result))
		return
	shot.queue_free()
	_start_shot(index + 1)
