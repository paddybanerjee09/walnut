class_name BackpackSlot
extends Button
## One square in the backpack. Shows an item and how many there are.

var item: Item

@onready var _icon: TextureRect = $Icon
@onready var _count: Label = $Count


## Pass null for an empty slot.
func show_item(new_item: Item, count: int = 0) -> void:
	item = new_item
	disabled = item == null
	focus_mode = Control.FOCUS_NONE if disabled else Control.FOCUS_ALL
	tooltip_text = item.title if item else ""
	_icon.texture = item.icon if item else null
	_icon.self_modulate = item.tint if item else Color.WHITE
	_count.text = str(count)
	_count.visible = count > 1
