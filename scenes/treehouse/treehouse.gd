extends WalkingScene
## The treehouse: coins on the desk, potions, and a key for the front door.

const DESK := "res://scenes/treehouse/desk_close_up.tscn"

## Where the door leads. Leave empty until the next scene exists.
@export_file("*.tscn") var next_scene: String

@onready var _door: Lock = $Door
@onready var _open_door: Node2D = $OpenDoor
@onready var _desk_coins: Node2D = $Desk/Coins


func _ready() -> void:
	super()
	$DeskSpot.interacted.connect(func() -> void: CloseUp.open(get_tree(), DESK))
	_door.opened.connect(_on_door_opened)
	_door.passed.connect(_leave)
	Profiles.current.changed.connect(_show_desk_coins)
	_show_desk_coins()
	_show_door()


func _on_door_opened() -> void:
	$DoorCreak.play()
	_show_door()


func _show_door() -> void:
	_open_door.visible = _door.is_open()
	if _door.is_open():
		_door.enabled = not next_scene.is_empty()


func _leave() -> void:
	if WorldMap.is_opening():
		return
	_door.enabled = false
	await SceneFader.fade_to_black()
	var result := get_tree().change_scene_to_file(next_scene)
	if result != OK:
		_door.enabled = true
		push_error("Unable to open %s: %s" % [next_scene, error_string(result)])
	SceneFader.fade_from_black()


## The small coins on the desk match the ones left in the close-up.
func _show_desk_coins() -> void:
	for coin: Node2D in _desk_coins.get_children():
		coin.visible = StringName(coin.name.to_snake_case()) not in Profiles.current.collected
