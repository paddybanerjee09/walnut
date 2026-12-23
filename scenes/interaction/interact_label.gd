class_name InteractLabel
extends Label
## The dark brown label above something the player can interact with, with a
## triangle pointing down at it. See the UI bible.

const BROWN := Color("#341C02")
const CREAM := Color("#F1DDBA")
const FONT := preload("res://assets/staging/fonts/Rye-Regular.ttf")
const TRIANGLE := Vector2(18, 10)


func _init() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = BROWN
	box.set_corner_radius_all(8)
	box.set_content_margin_all(8)
	box.content_margin_left = 14
	box.content_margin_right = 14
	add_theme_stylebox_override(&"normal", box)
	add_theme_font_override(&"font", FONT)
	add_theme_font_size_override(&"font_size", 20)
	add_theme_color_override(&"font_color", CREAM)
	# Above the furniture and the front wall. Clicks pass on to the target.
	z_index = 20
	mouse_filter = Control.MOUSE_FILTER_PASS


## Centres the label above x in the parent.
func point_at(words: String, x: float) -> void:
	text = words
	size = get_minimum_size()
	position = Vector2(x - size.x / 2.0, -size.y - TRIANGLE.y)
	queue_redraw()


func _draw() -> void:
	var middle := size.x / 2.0
	draw_colored_polygon([
		Vector2(middle - TRIANGLE.x / 2.0, size.y - 1.0),
		Vector2(middle + TRIANGLE.x / 2.0, size.y - 1.0),
		Vector2(middle, size.y + TRIANGLE.y),
	], BROWN)
