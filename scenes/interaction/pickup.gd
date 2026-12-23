class_name Pickup
extends Node2D
## An item lying in the world. Its origin is where it touches the ground.

const SETTINGS := preload("res://scenes/backpack/backpack_settings.tres")
const CLICK_MARGIN := 14.0

@export var item: Item
@export_range(1, 99) var count := 1
## Must be unique across the game. Saved so the item doesn't come back.
@export var id: StringName
## Replaces the item's icon while it lies in the world.
@export var picture: Texture2D
@export var picture_size := 56.0

## The profile's record of this item, when the player put it down here.
var put_down: Dictionary = {}

@onready var _target: Interactable = $Interactable
@onready var _picture: TextureRect = $Interactable/Picture


func _ready() -> void:
	if put_down.is_empty() and id in Profiles.current.collected:
		queue_free()
		return
	_picture.texture = picture if picture else item.icon
	_picture.self_modulate = item.tint
	_target.size = Vector2.ONE * (picture_size + CLICK_MARGIN * 2.0)
	_target.position = Vector2(-_target.size.x / 2.0, CLICK_MARGIN - _target.size.y)
	_target.stand_at = -_target.position
	_target.interacted.connect(collect)


## Moves the item into the backpack, or shakes the backpack when it is full.
func collect() -> void:
	if is_queued_for_deletion():
		return
	var profile := Profiles.current
	var button := BackpackButton.active(get_tree())
	if not SETTINGS.has_room_for(profile, item):
		if button:
			button.shake()
		return
	if put_down.is_empty():
		profile.mark_collected(id)
	else:
		profile.forget_put_down(put_down)
	profile.add_item(item.id, count)
	if button:
		button.receive(item, _picture.get_global_transform_with_canvas() * (_picture.size / 2.0))
	queue_free()
