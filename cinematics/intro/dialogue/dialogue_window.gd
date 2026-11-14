extends Control

signal line_started(index: int, line: Dictionary)
signal finished

const CHARACTERS_PER_SECOND := 35.0
const MINIMUM_LINE_SECONDS := 2.0
const SECONDS_PER_CHARACTER := 0.05

@onready var panel: Panel = $Panel
@onready var portrait_frame: Panel = $Panel/PortraitFrame
@onready var portrait: TextureRect = $Panel/PortraitFrame/Portrait
@onready var speaker_name: Label = $Panel/SpeakerName
@onready var body: Label = $Panel/Body
@onready var continue_button: Button = $Panel/Continue

var _lines: Array = []
var _portraits: Dictionary = {}
var _line_index := -1
var _character_count := 0
var _elapsed := 0.0
var _minimum_duration := 0.0


func _ready() -> void:
	continue_button.pressed.connect(advance)
	resized.connect(_layout)
	set_process(false)
	set_process_input(false)
	_layout()


func start(lines: Array, portraits: Dictionary = {}) -> void:
	_lines = lines
	_portraits = portraits
	_line_index = -1
	show()
	set_process(true)
	set_process_input(true)
	_layout()
	_next_line()


func advance() -> void:
	if _line_index < 0:
		return
	if body.visible_characters < _character_count:
		body.visible_characters = _character_count
		return
	_next_line()


func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch != null and touch.device != InputEvent.DEVICE_ID_EMULATION:
		if _touch_hits_continue(touch.position):
			get_viewport().set_input_as_handled()
			if touch.pressed:
				advance()
		return
	# Native touch is handled above. Godot may also dispatch a mouse event for the tap.
	var mouse_button := event as InputEventMouseButton
	if mouse_button != null and mouse_button.device == InputEvent.DEVICE_ID_EMULATION:
		if _touch_hits_continue(mouse_button.position):
			get_viewport().set_input_as_handled()
		return

	var gamepad := event as InputEventJoypadButton
	var gamepad_confirm := gamepad != null and gamepad.button_index == JOY_BUTTON_A
	if gamepad_confirm or event.is_action(&"ui_accept"):
		get_viewport().set_input_as_handled()
		if (gamepad_confirm and event.is_pressed()) or event.is_action_pressed(&"ui_accept"):
			advance()


func _touch_hits_continue(viewport_position: Vector2) -> bool:
	var button_position := continue_button.make_canvas_position_local(viewport_position)
	return Rect2(Vector2.ZERO, continue_button.size).has_point(button_position)


func _process(delta: float) -> void:
	_elapsed += delta
	if body.visible_characters < _character_count:
		body.visible_characters = mini(floori(_elapsed * CHARACTERS_PER_SECOND), _character_count)
	if _elapsed >= _minimum_duration and body.visible_characters == _character_count:
		_next_line()


func _next_line() -> void:
	_line_index += 1
	if _line_index == _lines.size():
		_line_index = -1
		_lines = []
		_portraits = {}
		portrait.texture = null
		hide()
		set_process(false)
		set_process_input(false)
		finished.emit()
		return

	var line: Dictionary = _lines[_line_index]
	var speaker: String = line["speaker"]
	var emotion: String = line.get("emotion", "default")
	var speaker_portraits: Dictionary = _portraits.get(speaker, {})
	portrait.texture = speaker_portraits.get(emotion, speaker_portraits.get("default")) as Texture2D
	speaker_name.text = speaker
	body.text = line["text"]
	body.visible_characters = 0
	_character_count = body.text.length()
	_elapsed = 0.0
	_minimum_duration = MINIMUM_LINE_SECONDS + SECONDS_PER_CHARACTER * _character_count
	line_started.emit(_line_index, line)


func _layout() -> void:
	var safe_area := Rect2(Vector2.ZERO, size)
	if OS.has_feature("mobile"):
		var screen_area := Rect2(DisplayServer.get_display_safe_area())
		var safe_intersection := safe_area.intersection(get_screen_transform().affine_inverse() * screen_area)
		if safe_intersection.has_area():
			safe_area = safe_intersection

	var margin := minf(safe_area.size.x, safe_area.size.y) * 0.035
	safe_area = safe_area.grow(-margin)
	var width := safe_area.size.x
	var preferred_height := safe_area.size.y * 0.3
	var inset := minf(width, preferred_height) * 0.075
	var portrait_size := minf(preferred_height * 0.68, width * 0.23)
	var button_side := clampf(width * 0.085, 48.0, 106.0)
	var body_left := 2.5 * inset + portrait_size
	var body_width := maxf(1.0, width - button_side - body_left + 0.25 * inset)

	var font_size := clampi(roundi(width * 0.025), 16, 28)
	var body_font := body.get_theme_font(&"font")
	var line_height := body_font.get_height(font_size)
	var spacing := body.get_theme_constant(&"line_spacing")
	var panel_height := preferred_height
	for line: Dictionary in _lines:
		var text_size := body_font.get_multiline_string_size(line["text"], HORIZONTAL_ALIGNMENT_LEFT, body_width, font_size)
		var line_count := ceilf(text_size.y / line_height)
		var text_height := text_size.y + line_count * spacing + 4.0
		panel_height = maxf(panel_height, text_height + 2.0 * inset)
	panel_height = minf(panel_height, safe_area.size.y)
	panel.position = Vector2(safe_area.position.x, safe_area.end.y - panel_height)
	panel.size = Vector2(width, panel_height)

	portrait_frame.position = Vector2(inset, inset)
	portrait_frame.size = Vector2.ONE * portrait_size
	speaker_name.position = Vector2(inset, inset + portrait_size)
	speaker_name.size = Vector2(portrait_size, preferred_height - portrait_size - 2.0 * inset)
	speaker_name.add_theme_font_size_override(&"font_size", clampi(roundi(portrait_size * 0.18), 13, 23))

	continue_button.size = Vector2(button_side, minf(button_side, maxf(48.0, preferred_height * 0.48)))
	continue_button.position = Vector2(panel.size.x - continue_button.size.x, 0.0)
	body.position = Vector2(body_left, inset)
	body.size = Vector2(body_width, panel_height - 2.0 * inset)
	body.add_theme_font_size_override(&"font_size", font_size)
