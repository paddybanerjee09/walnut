class_name MapMarker
extends Control
## A medallion on the world map. Draws itself so it needs no artwork yet.

signal selected(marker: MapMarker)

enum State { LOCKED, AVAILABLE, COMPLETED }

const RADIUS := 24.0
const HIT_RADIUS := 34.0
const OUTLINE := Color("#34211A")
const RIM := Color("#EACD87")
const FILLS := {
	State.LOCKED: Color("#918571"),
	State.AVAILABLE: Color("#F48B37"),
	State.COMPLETED: Color("#59803F"),
}
const HALO := Color("#FDAF29")
const PADLOCK := preload("res://assets/staging/map/icons/padlock.svg")
const CHECK := preload("res://assets/staging/map/icons/check-mark.svg")

var level: MapLevel
var number := 1
var state := State.LOCKED:
	set(value):
		state = value
		queue_redraw()
var is_selected := false:
	set(value):
		is_selected = value
		_update_halo()
		queue_redraw()

var _halo := 0.0
var _halo_tween: Tween
var _name_label: Label


func _ready() -> void:
	size = Vector2.ONE * HIT_RADIUS * 2.0
	pivot_offset = size / 2.0
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_name_label = Label.new()
	_name_label.text = level.title if level else ""
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.add_theme_color_override(&"font_color", Color("#34211A"))
	_name_label.add_theme_color_override(&"font_outline_color", Color("#F1DDBA"))
	_name_label.add_theme_constant_override(&"outline_size", 6)
	_name_label.add_theme_font_size_override(&"font_size", 18)
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_name_label)
	_name_label.reset_size()
	_name_label.position = Vector2((size.x - _name_label.size.x) / 2.0, size.y - 4.0)


## Centers the marker on a point in its parent's space.
func place_at(point: Vector2) -> void:
	position = point - size / 2.0


func center() -> Vector2:
	return position + size / 2.0


func _has_point(point: Vector2) -> bool:
	return point.distance_to(size / 2.0) <= HIT_RADIUS


func _gui_input(event: InputEvent) -> void:
	var pressed: bool = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) \
			or event is InputEventScreenTouch
	if pressed and event.is_pressed():
		accept_event()
		selected.emit(self)


func _draw() -> void:
	var middle := size / 2.0
	if is_selected:
		draw_circle(middle, RADIUS + 6.0 + _halo * 5.0, Color(HALO, 0.55 - _halo * 0.35))
	draw_circle(middle + Vector2(0, 3), RADIUS + 3.0, Color(OUTLINE, 0.35))
	draw_circle(middle, RADIUS + 3.0, OUTLINE)
	draw_circle(middle, RADIUS, RIM)
	draw_circle(middle, RADIUS - 4.0, FILLS[state])

	var icon: Texture2D = null
	match state:
		State.LOCKED:
			icon = PADLOCK
		State.COMPLETED:
			icon = CHECK
	if icon:
		var icon_size := Vector2.ONE * 26.0
		draw_texture_rect(icon, Rect2(middle - icon_size / 2.0, icon_size), false, Color("#F1DDBA"))
	else:
		var font := get_theme_font(&"font", &"HeadingLabel")
		var text := str(number)
		var font_size := 22
		var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var baseline := middle + Vector2(-text_size.x / 2.0, font.get_ascent(font_size) - text_size.y / 2.0)
		draw_string_outline(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 5, OUTLINE)
		draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("#FFFDF8"))


func _update_halo() -> void:
	if _halo_tween:
		_halo_tween.kill()
		_halo_tween = null
	_halo = 0.0
	if not is_selected or not is_inside_tree():
		return
	_halo_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_halo_tween.tween_method(_set_halo, 0.0, 1.0, 0.9)
	_halo_tween.tween_method(_set_halo, 1.0, 0.0, 0.9)


func _set_halo(value: float) -> void:
	_halo = value
	queue_redraw()
