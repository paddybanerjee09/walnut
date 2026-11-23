extends Control

## The preview holds on the doorway after emitting finished.
signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
# Center of the arched entrance in the title's 1280 x 720 crop.
const DOORWAY := Vector2(310.0, 370.0)
const TITLE_HOLD := 0.2
const SLIDE_DURATION := 1.0
const PUSH_DURATION := 1.8
const END_ZOOM := 3.2
const OFFSCREEN_MARGIN := 16.0

var title_music_position := -1.0
var title_prompt_alpha := 1.0

@onready var frame: Control = $Frame
@onready var background: TextureRect = $Frame/TitleScreen/Background
@onready var menu: VBoxContainer = $Frame/TitleScreen/Menu
@onready var wordmark: TextureRect = $Frame/TitleScreen/Menu/Wordmark
@onready var title: Control = $Frame/TitleScreen
@onready var start_prompt: Label = $Frame/TitleScreen/Menu/StartPrompt
@onready var music: AudioStreamPlayer = $Frame/TitleScreen/Music


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	# Hold the prompt where the title left it while it slides away.
	title.accepts_start = false
	title.prompt_pulse.kill()
	start_prompt.modulate.a = title_prompt_alpha
	if title_music_position >= 0.0:
		music.play(title_music_position)
		var fade := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		fade.tween_property(music, "volume_linear", 0.0, TITLE_HOLD + SLIDE_DURATION + PUSH_DURATION)
		fade.tween_callback(music.stop)

	# Let the title's container finish its normal layout before moving its children.
	await get_tree().process_frame
	var wordmark_start := menu.position + wordmark.position
	var prompt_start := menu.position + start_prompt.position
	wordmark.reparent(frame, false)
	start_prompt.reparent(frame, false)
	wordmark.position = wordmark_start
	start_prompt.position = prompt_start

	var opening := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var wordmark_end := -wordmark.size.y - OFFSCREEN_MARGIN
	var prompt_end := FRAME_SIZE.y + OFFSCREEN_MARGIN
	opening.tween_property(wordmark, "position:y", wordmark_end, SLIDE_DURATION).set_delay(TITLE_HOLD)
	opening.tween_property(start_prompt, "position:y", prompt_end, SLIDE_DURATION).set_delay(TITLE_HOLD)
	opening.chain().tween_method(_push_to_doorway, 0.0, 1.0, PUSH_DURATION)
	await opening.finished
	finished.emit()


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _push_to_doorway(progress: float) -> void:
	# Grow the zoom geometrically so the push reads at an even pace instead of
	# rushing at the end, and carry the doorway to the center at the same rate.
	var zoom := pow(END_ZOOM, progress)
	var travel := (zoom - 1.0) / (END_ZOOM - 1.0)
	background.scale = Vector2.ONE * zoom
	background.position = DOORWAY.lerp(FRAME_SIZE * 0.5, travel) - DOORWAY * zoom
