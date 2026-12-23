extends CanvasLayer
## Temporary on-screen map button. Pressing it or the open_map key (M) shows
## the world map over the current scene.


func _ready() -> void:
	$Button.pressed.connect(_open_map)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"open_map"):
		get_viewport().set_input_as_handled()
		_open_map()


func _open_map() -> void:
	WorldMap.open(get_tree())
