class_name Interactable
extends Control
## An area the player can click. Hovering shows what will happen. On
## touchscreens the first tap shows it and the second tap does it.
##
## In a walking scene the player walks over first. In a close-up, where the
## scene with the player is paused, it happens at once.

signal interacted

enum Action { PICK_UP, INVESTIGATE, READ, ENTER }

const ACTION_NAMES := ["pick up", "investigate", "read", "enter"]

## The touchscreen target waiting for its second tap.
static var _tapped: Interactable

@export var action: Action = Action.INVESTIGATE
## Where the player's feet go, measured from this node's top left corner.
@export var stand_at := Vector2.ZERO
@export var enabled := true:
	set(value):
		enabled = value
		mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
		if not enabled:
			_hide_label()

var _label: InteractLabel


func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_show_label)
	mouse_exited.connect(_on_mouse_exited)


func _input(event: InputEvent) -> void:
	if _tapped == self and event is InputEventScreenTouch and event.pressed:
		if not Rect2(Vector2.ZERO, size).has_point(make_input_local(event).position):
			_hide_label()


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	accept_event()
	var is_touch: bool = event.device == InputEvent.DEVICE_ID_EMULATION
	if is_touch and _tapped != self:
		if is_instance_valid(_tapped):
			_tapped._hide_label()
		_show_label()
		_tapped = self
		return
	interact()


## Walks the player over if they are here, then emits `interacted`.
func interact() -> void:
	if not enabled:
		return
	_hide_label()
	var player := Player.active(get_tree())
	if player and not await player.walk_to(get_global_transform() * stand_at, get_global_rect().get_center()):
		return
	if enabled:
		interacted.emit()


func _show_label() -> void:
	if not enabled:
		return
	if _label == null:
		_label = InteractLabel.new()
		add_child(_label)
	_label.point_at(ACTION_NAMES[action], size.x / 2.0)
	_label.show()


func _hide_label() -> void:
	if _tapped == self:
		_tapped = null
	if _label:
		_label.hide()


func _on_mouse_exited() -> void:
	if _tapped != self:
		_hide_label()
