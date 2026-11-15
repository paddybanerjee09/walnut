extends Control
## All seven coins use the same silhouette at this camera angle.

const LOOSE := [Vector2(994, 490), Vector2(1023, 479), Vector2(1046, 495),
	Vector2(1070, 482), Vector2(1117, 486), Vector2(1148, 467), Vector2(1154, 495)]
const SCATTERED := [Vector2(990, 493), Vector2(1023, 481), Vector2(1039, 494),
	Vector2(1076, 492), Vector2(1116, 483), Vector2(1149, 466), Vector2(1153, 494)]
const STACK := Vector2(1087, 491)
const RIM := Color("633211")
const FACE := Color("f6c64a")
const EDGE := Color("b87317")
const SHINE := Color("ffdf81")

var stacked := 0
var carried := -1
var carry_position := Vector2.ZERO
var scatter_started := false
var scatter_progress := 0.0


func stack_next(duration: float) -> void:
	carried = stacked
	_carry(0.0)
	var movement := create_tween()
	movement.tween_method(_carry, 0.0, 1.0, duration)
	await movement.finished
	stacked += 1
	carried = -1
	queue_redraw()


func hold_stack(count: int) -> void:
	stacked = count
	queue_redraw()


func scatter(duration: float) -> void:
	scatter_started = true
	create_tween().tween_method(_scatter, 0.0, 1.0, duration)


func hold_scattered() -> void:
	scatter_started = true
	_scatter(1.0)


func _carry(progress: float) -> void:
	var destination := STACK - Vector2(0, stacked * 3.5)
	carry_position = LOOSE[carried].lerp(destination, smoothstep(0.0, 1.0, progress))
	carry_position.y -= sin(progress * PI) * 22.0
	queue_redraw()


func _scatter(progress: float) -> void:
	scatter_progress = progress
	queue_redraw()


func _draw() -> void:
	for index in range(LOOSE.size()):
		if index == carried:
			continue
		var start: Vector2 = STACK - Vector2(0, index * 3.5) if index < stacked else LOOSE[index]
		if not scatter_started:
			_coin(start)
			continue
		var phase := clampf((scatter_progress - 0.035 * (stacked - 1 - index)) / 0.78, 0.0, 1.0) if index < stacked else scatter_progress
		var coin_position := start.lerp(SCATTERED[index], 1.0 - pow(1.0 - phase, 2.0))
		if index < stacked:
			coin_position.y -= absf(sin(phase * PI * 2.0)) * (1.0 - phase) * (8.0 + index * 2.0)
		_coin(coin_position, sin(phase * TAU) * (1.0 - phase) * 0.36 if index < stacked else 0.0)
	if carried >= 0:
		_coin(carry_position)


func _coin(center: Vector2, tilt: float = 0.0) -> void:
	draw_set_transform(center + Vector2(0.7, 3.0), 0.0, Vector2(1.0, 0.34))
	draw_circle(Vector2.ZERO, 15.0, Color(0.33, 0.14, 0.06, 0.22), true, -1.0, true)
	draw_set_transform(center + Vector2(0, 2.6), tilt, Vector2(1.0, 0.43))
	draw_circle(Vector2.ZERO, 15.4, RIM, true, -1.0, true)
	draw_circle(Vector2.ZERO, 13.9, EDGE, true, -1.0, true)
	draw_set_transform(center, tilt, Vector2(1.0, 0.40))
	draw_circle(Vector2.ZERO, 15.4, RIM, true, -1.0, true)
	draw_circle(Vector2.ZERO, 14.1, FACE, true, -1.0, true)
	draw_arc(Vector2.ZERO, 11.7, 3.35, 5.68, 14, SHINE, 1.4, true)
	draw_set_transform(Vector2.ZERO)
