extends Control

const RADIUS := 64.0
const TRAVEL := 40.0
const DEAD_ZONE := 12.0

var direction := Vector2.ZERO
var touch_index := -1
var thumb_offset := Vector2.ZERO


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS, Color(0.09, 0.15, 0.13, 0.52), true, -1.0, true)
	draw_arc(center, RADIUS, 0.0, TAU, 64, Color(0.94, 0.85, 0.65, 0.72), 2.0, true)
	draw_circle(center + thumb_offset, 22.0, Color(0.94, 0.85, 0.65, 0.80), true, -1.0, true)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return

	if event is InputEventScreenTouch:
		var local_touch := make_input_local(event) as InputEventScreenTouch
		if touch_index == -1 and event.pressed:
			if local_touch.position.distance_to(size * 0.5) > RADIUS:
				return
			touch_index = event.index
			_move_thumb(local_touch.position)
		elif event.index == touch_index and (not event.pressed or event.canceled):
			_release_thumb()
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == touch_index:
		var local_drag := make_input_local(event) as InputEventScreenDrag
		_move_thumb(local_drag.position)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	# A finger lifted while the tree is paused never reaches _input().
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		_release_thumb()


func _move_thumb(local_position: Vector2) -> void:
	thumb_offset = (local_position - size * 0.5).limit_length(TRAVEL)
	direction = thumb_offset.normalized() if thumb_offset.length() > DEAD_ZONE else Vector2.ZERO
	queue_redraw()


func _release_thumb() -> void:
	touch_index = -1
	thumb_offset = Vector2.ZERO
	direction = Vector2.ZERO
	queue_redraw()
