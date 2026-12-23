extends CanvasLayer
## Screen-wide transitions shared by every scene.
##
## Use a black dip between places that don't connect on screen, such as the
## valley doorway and the room inside. Use a crossfade between beats of one
## sequence that change camera or plate.

const DEFAULT_FADE_OUT := 0.45
const DEFAULT_FADE_IN := 0.6

var _black: ColorRect
var _snapshot: TextureRect
var _black_tween: Tween
var _going_dark := false
var _snapshot_tween: Tween


func _ready() -> void:
	layer = 128
	process_mode = Node.PROCESS_MODE_ALWAYS
	_snapshot = _make_overlay(TextureRect.new()) as TextureRect
	_snapshot.stretch_mode = TextureRect.STRETCH_SCALE
	_snapshot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_snapshot.hide()
	_black = _make_overlay(ColorRect.new()) as ColorRect
	_black.color = Color.BLACK
	_black.modulate.a = 0.0
	_black.hide()


## Fades the whole screen to black. Await it before swapping scenes.
func fade_to_black(duration: float = DEFAULT_FADE_OUT) -> void:
	await _fade_black(1.0, duration)


## Reveals the screen from black. Await it to know when the view is clear.
func fade_from_black(duration: float = DEFAULT_FADE_IN) -> void:
	await _fade_black(0.0, duration)


## Changes scene behind a dip to black. Returns the error if it couldn't.
func change_scene(path: String) -> Error:
	await fade_to_black()
	var result := get_tree().change_scene_to_file(path)
	if result != OK:
		push_error("Unable to open %s: %s" % [path, error_string(result)])
	fade_from_black()
	return result


## True from the start of a fade to black until the screen starts to clear.
func is_going_dark() -> bool:
	return _going_dark


## Shows black at once, for scenes that already faded out on their own.
func cover() -> void:
	if _black_tween:
		_black_tween.kill()
	_going_dark = true
	_black.modulate.a = 1.0
	_black.show()


## Holds the last drawn frame on top and dissolves it into whatever the caller
## draws next. Call it immediately before making the change.
func crossfade(duration: float = 0.5) -> void:
	# Headless runs have no drawn frame to hold.
	if DisplayServer.get_name() == "headless":
		return
	var frame := get_viewport().get_texture().get_image()
	if frame == null or frame.is_empty():
		return
	if _snapshot_tween:
		_snapshot_tween.kill()
	_snapshot.texture = ImageTexture.create_from_image(frame)
	_snapshot.modulate.a = 1.0
	_snapshot.show()
	_snapshot_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_snapshot_tween.tween_property(_snapshot, "modulate:a", 0.0, duration)
	_snapshot_tween.tween_callback(_clear_snapshot)


## Returns when the fade ends or another one replaces it.
func _fade_black(alpha: float, duration: float) -> void:
	_going_dark = alpha > 0.0
	if _black_tween:
		_black_tween.kill()
	_black.show()
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_black_tween = tween
	_black_tween.tween_property(_black, "modulate:a", alpha, duration)
	if alpha <= 0.0:
		_black_tween.tween_callback(_black.hide)
	# A killed tween never emits finished, which would leave the caller waiting.
	while tween.is_valid():
		await get_tree().process_frame


func _clear_snapshot() -> void:
	_snapshot.hide()
	_snapshot.texture = null


func _make_overlay(overlay: Control) -> Control:
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	return overlay
