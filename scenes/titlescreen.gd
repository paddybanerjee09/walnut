extends Control

const INTRO_CINEMATIC := "res://cinematics/intro/intro_cinematic.tscn"

@onready var music: AudioStreamPlayer = $Music

var starting_intro := false


func _on_play_pressed() -> void:
	if starting_intro:
		return

	starting_intro = true
	var scene := load(INTRO_CINEMATIC) as PackedScene
	var intro := scene.instantiate() if scene != null else null
	if intro == null:
		starting_intro = false
		push_error("Unable to load the intro.")
		return

	if music.playing:
		intro.title_music_position = music.get_playback_position()
	var result := get_tree().change_scene_to_node(intro)
	if result != OK:
		intro.free()
		starting_intro = false
		push_error("Unable to start the intro: %s" % error_string(result))
