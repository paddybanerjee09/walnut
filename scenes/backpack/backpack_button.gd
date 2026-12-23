class_name BackpackButton
extends CanvasLayer
## On-screen backpack button. Pressing it or the open_backpack key (B) shows
## the backpack over the current scene. New items fly into it, and the item in
## hand shows beside it.

const FLY_TIME := 0.45
const FLY_SIZE := 64.0

@onready var _button: Button = $Button
@onready var _hand: Button = $Hand
@onready var _hand_icon: TextureRect = $Hand/Icon
@onready var _sound: AudioStreamPlayer = $PickupSound


## The button in use now, or null. A paused scene's button doesn't count.
static func active(tree: SceneTree) -> BackpackButton:
	for node in tree.get_nodes_in_group(&"backpack_button"):
		if node.can_process() and not node.is_queued_for_deletion():
			return node as BackpackButton
	return null


func _ready() -> void:
	add_to_group(&"backpack_button")
	_button.pressed.connect(_open_backpack)
	_button.pivot_offset = _button.size / 2.0
	_hand.pressed.connect(func() -> void: Profiles.current.hold(&""))
	Profiles.current.hand_changed.connect(_show_hand)
	_show_hand()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"open_backpack"):
		get_viewport().set_input_as_handled()
		_open_backpack()


## Flies a picture of the item from a point on the screen into the backpack.
func receive(item: Item, from: Vector2) -> void:
	if item.pickup_sound:
		_sound.stream = item.pickup_sound
		_sound.play()
	var picture := TextureRect.new()
	picture.texture = item.icon
	picture.self_modulate = item.tint
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.size = Vector2.ONE * FLY_SIZE
	picture.pivot_offset = picture.size / 2.0
	picture.position = from - picture.size / 2.0
	add_child(picture)
	var goal := _button.position + _button.size / 2.0 - picture.size / 2.0
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(picture, "position", goal, FLY_TIME)
	tween.parallel().tween_property(picture, "scale", Vector2.ONE * 0.4, FLY_TIME)
	tween.tween_callback(picture.queue_free)
	tween.tween_property(_button, "scale", Vector2.ONE * 1.18, 0.09)
	tween.tween_property(_button, "scale", Vector2.ONE, 0.16)


## Says no: the backpack is full.
func shake() -> void:
	var tween := create_tween()
	for angle: float in [0.12, -0.12, 0.08, -0.08, 0.0]:
		tween.tween_property(_button, "rotation", angle, 0.07)


func _open_backpack() -> void:
	Backpack.open(get_tree())


func _show_hand() -> void:
	var held := Profiles.current.in_hand
	var item := Item.find(held) if not held.is_empty() else null
	_hand.visible = item != null
	if item:
		_hand_icon.texture = item.icon
		_hand_icon.self_modulate = item.tint
		_hand.tooltip_text = "Put away: %s" % item.title
