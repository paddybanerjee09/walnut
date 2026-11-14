extends Control

const INTRO_CINEMATIC := "res://cinematics/intro/intro_cinematic.tscn"

var starting_intro := false


func _on_play_pressed() -> void:
	if starting_intro:
		return

	starting_intro = true
	var result := get_tree().change_scene_to_file(INTRO_CINEMATIC)
	if result != OK:
		starting_intro = false
		push_error("Unable to start the intro: %s" % error_string(result))
