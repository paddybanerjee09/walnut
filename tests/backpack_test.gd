extends SceneTree
## Checks the backpack panel over the treehouse, with a throwaway profile. Run with:
## godot --headless --path . --script res://tests/backpack_test.gd

const DIRECTORY := "user://backpack_test"
const POTIONS: Array[StringName] = [&"potion_speed", &"potion_strength", &"potion_invisible"]

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var profiles := root.get_node(^"Profiles")
	profiles.directory = DIRECTORY
	_clear()
	profiles.create("sample", "Sample", &"owl")
	_check(profiles.open("sample"), "a throwaway profile opens")
	var profile: Variant = profiles.current

	for file in ResourceLoader.list_directory("res://scenes/backpack/items"):
		var item: Variant = load("res://scenes/backpack/items/" + file)
		_check(item.id == file.get_basename() and item.icon != null and item.title != "" and item.description != "", "%s is complete" % file)

	change_scene_to_file("res://scenes/treehouse.tscn")
	await _wait()
	await _press(&"open_backpack")
	var panel := root.get_node_or_null(^"Backpack")
	_check(panel != null and paused, "B opens the backpack and pauses")
	if panel == null:
		quit(1)
		return
	_check(current_scene.is_visible_in_tree(), "the room stays visible behind it")
	_check(_shown(panel, "%QuestRow") == [&"booklet"], "the booklet is in the quest row")
	_check(_shown(panel, "%Grid").is_empty(), "the other slots start empty")
	_check(panel.get_node(^"%NameLabel").text == "Booklet", "the first item is selected")
	_check(not panel.get_node(^"%Pager").visible, "one page needs no page buttons")

	profile.add_item(&"coin", 7)
	profile.add_item(&"key")
	for potion in POTIONS:
		profile.add_item(potion)
	_check(_shown(panel, "%Grid") == [&"coin"] + POTIONS, "new items appear while it is open")
	_check(_shown(panel, "%QuestRow") == [&"booklet", &"key"], "the key joins the quest row")
	var coin_slot: Button = panel.get_node(^"%Grid").get_child(0)
	_check(coin_slot.get_node(^"Count").visible and coin_slot.get_node(^"Count").text == "7", "coins stack")
	coin_slot.pressed.emit()
	_check(panel.get_node(^"%NameLabel").text == "Coin", "pressing a slot shows its item")
	profile.remove_item(&"coin", 7)
	_check(panel.get_node(^"%NameLabel").text == "Booklet", "spending the selected item moves the selection")

	# The settings resource is shared, so work on a copy.
	var settings: Variant = panel.settings.duplicate()
	panel.settings = settings
	settings.limit_enabled = true
	settings.slot_count = 20
	panel._refresh()
	_check(panel.get_node(^"%PageLabel").text == "1/2", "20 slots make two pages")
	_check(panel.get_node(^"%PreviousButton").disabled, "there is nothing before page 1")
	panel.get_node(^"%NextButton").pressed.emit()
	_check(panel.get_node(^"%PageLabel").text == "2/2" and panel.get_node(^"%NextButton").disabled, "the next button turns the page")
	_check(_visible_slots(panel) == 8, "the last page shows the 8 slots left over")
	await _swipe(panel, 200)
	_check(panel.get_node(^"%PageLabel").text == "1/2", "swiping right goes back")
	await _swipe(panel, -30)
	_check(panel.get_node(^"%PageLabel").text == "1/2", "a small drag does nothing")
	await _swipe(panel, -200)
	_check(panel.get_node(^"%PageLabel").text == "2/2", "swiping left goes on")
	settings.slot_count = 1
	panel._refresh()
	_check(_shown(panel, "%Grid") == POTIONS, "a lower limit never hides items")
	_check(settings.slots_shown(1, 12) == 1, "the limit can be one slot")
	settings.limit_enabled = false
	_check(settings.slots_shown(0, 12) == 12 and settings.slots_shown(13, 12) == 24, "without a limit, pages are added as needed")

	await _press(&"open_backpack")
	_check(root.get_node_or_null(^"Backpack") == null and not paused, "B closes it and unpauses")
	await _press(&"open_backpack")
	await _press(&"ui_cancel")
	_check(root.get_node_or_null(^"Backpack") == null and not paused, "Esc closes it")

	await _press(&"open_backpack")
	await _press(&"open_map")
	await create_timer(1.0).timeout
	_check(root.get_node_or_null(^"WorldMap") == null, "the map stays shut while the backpack is open")
	await _press(&"open_backpack")
	await _press(&"open_map")
	await _press(&"open_backpack")
	await create_timer(1.0).timeout
	_check(root.get_node_or_null(^"WorldMap") != null and root.get_node_or_null(^"Backpack") == null, "the backpack stays shut while the map opens")

	profiles.save()
	_clear()
	print("Backpack: %s" % ("all passed" if failures == 0 else "%d failed" % failures))
	quit(mini(failures, 1))


func _shown(panel: Node, container: String) -> Array:
	var ids := []
	for slot in panel.get_node(container).get_children():
		if slot.visible and slot.item:
			ids.append(slot.item.id)
	return ids


func _visible_slots(panel: Node) -> int:
	return panel.get_node(^"%Grid").get_children().filter(func(slot: Control) -> bool: return slot.visible).size()


func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
		await _wait()


func _swipe(panel: Node, distance: float) -> void:
	var start: Vector2 = panel.get_node(^"%Grid").get_global_rect().get_center()
	for down: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.pressed = down
		event.position = start if down else start + Vector2(distance, 0)
		root.push_input(event, true)
		await _wait()


func _wait() -> void:
	for i in 3:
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
