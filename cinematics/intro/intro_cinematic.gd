extends Control

const OPENING: PackedScene = preload("res://cinematics/intro/shots/shot_00.tscn")
const ORDINARY_DAY: PackedScene = preload("res://cinematics/intro/shots/shot_01.tscn")


func _ready() -> void:
	var opening := OPENING.instantiate()
	opening.connect(&"finished", _start_ordinary_day.bind(opening), CONNECT_ONE_SHOT)
	add_child(opening)


func _start_ordinary_day(opening: Node) -> void:
	opening.queue_free()
	add_child(ORDINARY_DAY.instantiate())
