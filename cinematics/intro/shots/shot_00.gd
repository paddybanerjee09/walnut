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

@onready var frame: Control = $Frame
@onready var background: TextureRect = $Frame/TitleScreen/Background
@onready var menu: VBoxContainer = $Frame/TitleScreen/Menu
@onready var wordmark: TextureRect = $Frame/TitleScreen/Menu/Wordmark
@onready var play_button: Button = $Frame/TitleScreen/Menu/PlayButton
@onready var music: AudioStreamPlayer = $Frame/TitleScreen/Music


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	play_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_button.focus_mode = Control.FOCUS_NONE
	if title_music_position >= 0.0:
		music.play(title_music_position)
		var fade := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		fade.tween_property(music, "volume_linear", 0.0, TITLE_HOLD + SLIDE_DURATION + PUSH_DURATION)
		fade.tween_callback(music.stop)

	# Let the title's container finish its normal layout before moving its children.
	await get_tree().process_frame
	var wordmark_start := menu.position + wordmark.position
	var button_start := menu.position + play_button.position
	wordmark.reparent(frame, false)
	play_button.reparent(frame, false)
	wordmark.position = wordmark_start
	play_button.position = button_start

	var opening := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var wordmark_end := -wordmark.size.y - OFFSCREEN_MARGIN
	var button_end := FRAME_SIZE.y + OFFSCREEN_MARGIN
	opening.tween_property(wordmark, "position:y", wordmark_end, SLIDE_DURATION).set_delay(TITLE_HOLD)
	opening.tween_property(play_button, "position:y", button_end, SLIDE_DURATION).set_delay(TITLE_HOLD)
	opening.chain().tween_method(_push_to_doorway, 0.0, 1.0, PUSH_DURATION)
	await opening.finished
	finished.emit()


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _push_to_doorway(progress: float) -> void:
	background.scale = Vector2.ONE * lerpf(1.0, END_ZOOM, progress)
	background.position = (FRAME_SIZE * 0.5 - DOORWAY * END_ZOOM) * progress
