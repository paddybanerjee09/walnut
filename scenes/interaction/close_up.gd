class_name CloseUp
extends CanvasLayer
## A close view of a table or puzzle, shown over the paused walking scene.
## Interactables inside it work at once, because nobody has to walk. Give any
## backpack button inside a higher layer than this one, or it draws behind.

const FADE := 0.3


## Does nothing if something else already paused the game.
static func open(tree: SceneTree, scene_path: String) -> void:
	if tree.paused or WorldMap.is_opening():
		return
	SceneFader.crossfade(FADE)
	tree.root.add_child((load(scene_path) as PackedScene).instantiate())
	tree.paused = true


func _ready() -> void:
	name = &"CloseUp"
	%BackButton.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	SceneFader.crossfade(FADE)
	get_tree().paused = false
	queue_free()
