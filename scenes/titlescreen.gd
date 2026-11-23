extends Control

const INTRO_CINEMATIC := "res://cinematics/intro/intro_cinematic.tscn"
const TREEHOUSE := "res://scenes/treehouse.tscn"
const PROMPT_DIM := 0.6
const PROMPT_PULSE := 1.4

## Skips the intro cinematic and starts in the treehouse. Turn off to watch it.
@export var skip_intro := true

## Shot 0 instances this scene for its opening frame and turns this off.
var accepts_start := true
var starting_intro := false
var prompt_pulse: Tween

@onready var music: AudioStreamPlayer = $Music
@onready var start_prompt: Label = $Menu/StartPrompt


func _ready() -> void:
	prompt_pulse = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	prompt_pulse.tween_property(start_prompt, "modulate:a", PROMPT_DIM, PROMPT_PULSE)
	prompt_pulse.tween_property(start_prompt, "modulate:a", 1.0, PROMPT_PULSE)


func _input(event: InputEvent) -> void:
	if accepts_start and _is_start_press(event):
		get_viewport().set_input_as_handled()
		_start_adventure()


func _is_start_press(event: InputEvent) -> bool:
	if event is InputEventKey or event is InputEventJoypadButton:
		return event.is_pressed() and not event.is_echo()
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		return event.is_pressed()
	return false


func _start_adventure() -> void:
	if starting_intro:
		return

	starting_intro = true
	if skip_intro:
		_skip_to_treehouse()
		return

	var scene := load(INTRO_CINEMATIC) as PackedScene
	var intro := scene.instantiate() if scene != null else null
	if intro == null:
		starting_intro = false
		push_error("Unable to load the intro.")
		return

	if music.playing:
		intro.title_music_position = music.get_playback_position()
	intro.title_prompt_alpha = start_prompt.modulate.a
	var result := get_tree().change_scene_to_node(intro)
	if result != OK:
		intro.free()
		starting_intro = false
		push_error("Unable to start the intro: %s" % error_string(result))


func _skip_to_treehouse() -> void:
	var fade := create_tween()
	fade.tween_property(music, "volume_db", -40.0, SceneFader.DEFAULT_FADE_OUT)
	await SceneFader.fade_to_black()
	var result := get_tree().change_scene_to_file(TREEHOUSE)
	if result != OK:
		starting_intro = false
		push_error("Unable to open the treehouse: %s" % error_string(result))
	SceneFader.fade_from_black()
