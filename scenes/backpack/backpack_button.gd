extends CanvasLayer
## On-screen backpack button. Pressing it or the open_backpack key (B) shows
## the backpack over the current scene.


func _ready() -> void:
	$Button.pressed.connect(_open_backpack)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"open_backpack"):
		get_viewport().set_input_as_handled()
		_open_backpack()


func _open_backpack() -> void:
	Backpack.open(get_tree())
