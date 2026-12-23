extends SceneTree
## Plays through the treehouse with simulated clicks and a throwaway profile:
## coins, potions, key, door, and the slot limit. Run with:
## godot --headless --path . --script res://tests/treehouse_test.gd

const DIRECTORY := "user://treehouse_test"
const TREEHOUSE := "res://scenes/treehouse.tscn"
const TOUCH := InputEvent.DEVICE_ID_EMULATION

var failures := 0
var profiles: Node
var profile: Variant
var room: Node
var player: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	profiles = root.get_node(^"Profiles")
	profiles.directory = DIRECTORY
	_clear()
	profiles.create("sample", "Sample", &"owl")
	_check(profiles.open("sample"), "a throwaway profile opens")
	profile = profiles.current
	await _enter_room()

	# Labels and walking.
	var potion := room.get_node(^"SpeedPotion")
	var spot: Control = potion.get_node(^"Interactable")
	_move_mouse(_middle(spot))
	await _wait()
	_check(spot._label != null and spot._label.visible and spot._label.text == "pick up", "hovering shows the label")
	_move_mouse(Vector2(640, 20))
	await _wait()
	_check(not spot._label.visible, "moving away hides it")
	_click(_middle(spot))
	await _wait()
	_check(profile.item_count(&"potion_speed") == 0, "the player has to walk over first")
	await _until(func() -> bool: return profile.item_count(&"potion_speed") == 1)
	_check(profile.item_count(&"potion_speed") == 1, "walking over picks the potion up")
	_check(&"treehouse_potion_speed" in profile.collected, "the pickup is remembered")

	spot = room.get_node(^"StrengthPotion/Interactable")
	_click(_middle(spot), TOUCH)
	await create_timer(0.3).timeout
	_check(spot._label.visible and player._path.is_empty(), "the first tap only shows the label")
	_click(_middle(spot), TOUCH)
	await _wait()
	_check(not player._path.is_empty(), "the second tap starts walking")
	Input.action_press(&"move_right")
	await _wait()
	Input.action_release(&"move_right")
	await create_timer(0.4).timeout
	_check(player._path.is_empty() and profile.item_count(&"potion_strength") == 0, "moving by hand cancels the walk")

	# The door, before and after finding the key.
	var door: Control = room.get_node(^"Door")
	_click(_middle(door))
	await _until(func() -> bool: return _panel() != null)
	_check(_panel() != null and _panel().get_node(^"%Title").text == "What could help here?", "the locked door asks the backpack")
	_choose(&"potion_speed")
	_panel().get_node(^"%UseButton").pressed.emit()
	await _wait()
	_check(_panel() != null and profile.item_count(&"potion_speed") == 1 and not door.is_open(), "a wrong item is kept and can be retried")
	_panel().close()
	await _wait()

	await _open_backpack()
	_choose(&"potion_speed")
	_panel().get_node(^"%UseButton").pressed.emit()
	await _wait()
	_check(profile.in_hand == &"potion_speed" and room.get_node(^"BackpackButton/Hand").visible, "Use takes an item in hand")
	_click(_middle(door))
	await _until(func() -> bool: return profile.in_hand == &"")
	_check(profile.item_count(&"potion_speed") == 1 and not door.is_open() and _panel() == null, "a wrong item in hand is put away, not lost")

	_click(_middle(room.get_node(^"Key/Interactable")))
	await _until(func() -> bool: return profile.item_count(&"key") == 1)
	_check(profile.item_count(&"key") == 1, "the key can be reached")

	# The desk close-up.
	_click(_middle(room.get_node(^"DeskSpot")))
	await _until(func() -> bool: return root.has_node(^"CloseUp"))
	_check(root.has_node(^"CloseUp") and paused, "the desk opens a close-up")
	if not root.has_node(^"CloseUp"):
		quit(1)
		return
	var close_up := root.get_node(^"CloseUp")
	_check(close_up.get_node(^"BackpackButton").layer > close_up.layer, "the backpack button shows above the close-up")
	for i in range(1, 7):
		_click(_middle(close_up.get_node("Root/DeskCoin%d/Interactable" % i)))
		await _wait()
	_check(profile.item_count(&"coin") == 6, "coins are collected at once")
	_check(room.get_node(^"Desk/Coins").get_children().filter(func(coin: Node2D) -> bool: return coin.visible).size() == 1, "the desk in the room matches")
	await _press(&"open_backpack")
	_check(_panel() != null, "the backpack opens over a close-up")
	await _press(&"ui_cancel")
	_check(_panel() == null and root.has_node(^"CloseUp") and paused, "closing it returns to the close-up")
	await _press(&"ui_cancel")
	_check(not root.has_node(^"CloseUp") and not paused, "Esc leaves the close-up")

	_click(_middle(door))
	await _until(func() -> bool: return _panel() != null)
	_choose(&"key")
	_panel().get_node(^"%UseButton").pressed.emit()
	await _wait()
	_check(door.is_open() and profile.item_count(&"key") == 0, "the key opens the door and is used up")
	_check(_panel() == null and room.get_node(^"OpenDoor").visible and not door.enabled, "the door stands open and leads nowhere yet")

	# The slot limit and putting things down.
	var settings: Variant = load("res://scenes/backpack/backpack_settings.tres")
	settings.limit_enabled = true
	settings.slot_count = 2
	spot = room.get_node(^"InvisiblePotion/Interactable")
	_click(_middle(spot))
	await _until(func() -> bool: return player._path.is_empty())
	await _wait()
	_check(profile.item_count(&"potion_invisible") == 0 and is_instance_valid(spot), "a full backpack leaves the item there")
	_check(settings.has_room_for(profile, load("res://scenes/backpack/items/coin.tres")), "more of a stack still fits")
	_check(settings.has_room_for(profile, load("res://scenes/backpack/items/key.tres")), "quest items still fit")
	await _open_backpack()
	_choose(&"booklet")
	_check(not _panel().get_node(^"%PutDownButton").visible, "quest items can't be put down")
	_choose(&"coin")
	_check(_panel().get_node(^"%PutDownButton").visible, "other items can")
	_panel().get_node(^"%PutDownButton").pressed.emit()
	await _wait()
	_check(profile.item_count(&"coin") == 0 and profile.put_down.size() == 1, "putting down leaves the whole stack")

	# Come back as if the game had restarted.
	profiles.save()
	profiles.open("sample")
	profile = profiles.current
	await _enter_room()
	_check(room.get_node_or_null(^"SpeedPotion") == null and room.get_node_or_null(^"Key") == null, "collected items stay gone")
	_check(room.get_node_or_null(^"StrengthPotion") != null, "items left behind are still there")
	_check(room.get_node(^"OpenDoor").visible, "the door stays open")
	var dropped := room.get_children().filter(func(node: Node) -> bool: return "put_down" in node and not node.put_down.is_empty())
	_check(dropped.size() == 1 and dropped[0].count == 6, "the coins are where they were put down")
	if dropped.size() == 1:
		_click(_middle(dropped[0].get_node(^"Interactable")))
		await _until(func() -> bool: return profile.item_count(&"coin") == 6)
	_check(profile.item_count(&"coin") == 6 and profile.put_down.is_empty(), "and can be picked up again")

	# Fades that meet. Loop the door back to this room, as it leads nowhere yet.
	var fader := root.get_node(^"SceneFader")
	var map: Variant = load("res://scenes/map/world_map.gd")
	room.next_scene = TREEHOUSE
	map.open(self)
	room._leave()
	await _until(func() -> bool: return root.has_node(^"WorldMap"))
	_check(root.has_node(^"WorldMap") and current_scene == room and not map.is_opening(), "the door waits while the map opens")
	if root.has_node(^"WorldMap"):
		root.get_node(^"WorldMap").close()
	await _until(func() -> bool: return not root.has_node(^"WorldMap"))
	room._leave()
	map.open(self)
	_check(not map.is_opening(), "the map stays shut while leaving through the door")
	var old_room := room.get_instance_id()
	await _until(func() -> bool: return current_scene != null and current_scene.get_instance_id() != old_room)
	_check(current_scene != null and current_scene.get_instance_id() != old_room and not paused, "the door leads on")
	map.open(self)
	fader.fade_to_black(0.1)
	await _until(func() -> bool: return not map.is_opening())
	_check(not map.is_opening() and root.has_node(^"WorldMap"), "an interrupted fade doesn't lock the map")
	if root.has_node(^"WorldMap"):
		root.get_node(^"WorldMap").close()
	await _until(func() -> bool: return not root.has_node(^"WorldMap"))
	await create_timer(0.6).timeout

	profiles.save()
	_clear()
	print("Treehouse: %s" % ("all passed" if failures == 0 else "%d failed" % failures))
	quit(mini(failures, 1))


func _enter_room() -> void:
	change_scene_to_file(TREEHOUSE)
	await create_timer(0.3).timeout
	room = current_scene
	player = room.get_node(^"Player")


func _panel() -> Node:
	return root.get_node_or_null(^"Backpack")


func _open_backpack() -> void:
	await _press(&"open_backpack")


func _choose(item: StringName) -> void:
	for slot in _panel().get_node(^"%QuestRow").get_children() + _panel().get_node(^"%Grid").get_children():
		if slot.item and slot.item.id == item:
			slot.pressed.emit()


func _middle(control: Control) -> Vector2:
	return control.get_global_transform_with_canvas() * (control.size / 2.0)


func _move_mouse(to: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = to
	event.global_position = to
	root.push_input(event, true)


func _click(at: Vector2, device: int = 0) -> void:
	_move_mouse(at)
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.device = device
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = at
		event.global_position = at
		root.push_input(event, true)


func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
		await _wait()


func _until(done: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while not done.call() and Time.get_ticks_msec() < deadline:
		await process_frame


func _wait() -> void:
	for i in 3:
		await physics_frame
		await process_frame


func _clear() -> void:
	if DirAccess.dir_exists_absolute(DIRECTORY):
		for file in DirAccess.get_files_at(DIRECTORY):
			DirAccess.remove_absolute(DIRECTORY.path_join(file))
		DirAccess.remove_absolute(DIRECTORY)


func _check(passed: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if passed else "FAIL", what])
	if not passed:
		failures += 1
