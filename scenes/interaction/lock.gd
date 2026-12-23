class_name Lock
extends Interactable
## Something that opens with an item, such as a door. Clicking it asks the
## backpack for help, or tries the item in hand. Stays open in this profile.

signal opened
## Emitted when the player interacts after it is already open.
signal passed

@export var lock_id: StringName
@export var opens_with: Item
@export var uses_up_item := true


func _ready() -> void:
	super()
	interacted.connect(_on_interacted)


func is_open() -> bool:
	return lock_id in Profiles.current.unlocked


## Returns false, and takes nothing, when the item is no help here.
func try_item(item: StringName) -> bool:
	var profile := Profiles.current
	if is_open() or item != opens_with.id or profile.item_count(item) == 0:
		return false
	if uses_up_item:
		profile.remove_item(item)
	profile.mark_unlocked(lock_id)
	opened.emit()
	return true


func _on_interacted() -> void:
	if is_open():
		passed.emit()
		return
	var held := Profiles.current.in_hand
	if held.is_empty():
		Backpack.open(get_tree(), self)
		return
	Profiles.current.hold(&"")
	if not try_item(held):
		var player := Player.active(get_tree())
		if player:
			player.shake_head()
