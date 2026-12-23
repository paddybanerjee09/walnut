extends SceneTree
## Checks saving and loading profiles in a throwaway folder. Run with:
## godot --headless --path . --script res://tests/profile_test.gd

const Store := preload("res://scenes/profiles/profile_store.gd")
const DIRECTORY := "user://profile_test"

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_clear()
	var store := _new_store()
	_check(store.current != null and store.current.id == "test", "a test profile is created")
	_check(store.current.backpack == {&"booklet": 1}, "a new backpack holds only the booklet")

	var profile: Profile = store.current
	profile.add_item(&"coin", 7)
	profile.add_item(&"potion_speed")
	profile.remove_item(&"coin", 2)
	_check(not profile.remove_item(&"coin", 6), "spending more than you have fails")
	_check(profile.item_count(&"coin") == 5, "a failed spend takes nothing")
	profile.mark_collected(&"desk_coin_1")
	profile.mark_collected(&"desk_coin_1")
	profile.mark_unlocked(&"treehouse_door")
	profile.put_down.append({"item": &"potion_speed", "count": 1, "scene": "res://a.tscn", "position": Vector2(3.5, -2)})
	profile.complete_level(&"treehouse")
	profile.visit("res://scenes/treehouse.tscn")
	profile.mark_intro_seen()
	await process_frame
	await process_frame
	var before := profile.to_dict()
	# Read the file without freeing the first store, so only autosave wrote it.
	var second := _new_store()
	_check(second.current.to_dict() == before, "everything survives a reload")
	_check(second.current.backpack.keys() == [&"booklet", &"coin", &"potion_speed"], "item order survives")
	_check(second.current.collected.size() == 1, "a pickup is recorded once")
	second.free()

	_check(store.create("sibling", "Sib", &"fox") != null, "a second profile is created")
	_check(store.create("sibling", "Sib", &"fox") == null, "an id can't be taken twice")
	_check(store.create("../oops", "X", &"fox") == null, "an id can't leave the folder")
	_check(store.list().size() == 2, "both profiles are listed")
	_check(store.open("sibling"), "no password means no lock")
	_check(store.current.completed_levels.is_empty() and store.current.item_count(&"coin") == 0, "profiles don't share progress")
	store.current.add_item(&"coin", 1)
	_check(not store.open("test", "wrong"), "a wrong password is refused")
	_check(store.current.id == "sibling", "a refused password keeps the current profile")
	_check(store.open("test", "walnut123"), "the right password opens")
	_check(store.current.item_count(&"coin") == 5, "the first profile is untouched")
	_check(store.open("sibling") and store.current.item_count(&"coin") == 1, "switching saves first")
	store.open("test", "walnut123")
	store.current.add_item(&"gem")
	store.free()

	_overwrite("test.json", "{ half a fi")
	store = _new_store()
	_check(store.current.item_count(&"coin") == 5 and store.current.item_count(&"gem") == 0, "a damaged save falls back to the previous one")
	store.current.add_item(&"coin")
	store.save()
	_check(store._parse(DIRECTORY.path_join("test.json.bak"), "test") != null, "a damaged save never replaces the good backup")
	_check(_unreadable().size() == 1, "the damaged save is kept")
	store.free()

	_overwrite("test.json", '{"version": 99}')
	_overwrite("test.json.bak", "")
	store = _new_store()
	_check(store.current.backpack == {&"booklet": 1}, "an unreadable save starts fresh")
	_check(_unreadable().size() == 3, "unreadable saves are kept")

	# A folder where the temporary file goes makes every save fail.
	var blocker := DIRECTORY.path_join("test.json.tmp")
	print("Save errors are expected below.")
	DirAccess.make_dir_absolute(blocker)
	store.current.add_item(&"coin")
	await _wait()
	_check(not store.save(), "a failed save is reported")
	_check(not store.open("sibling") and store.current.id == "test", "switching is refused while changes can't be saved")
	DirAccess.remove_absolute(blocker)
	store.current.add_item(&"gem")
	await _wait()
	var saved: Profile = store._read("test")
	_check(saved.item_count(&"coin") == 1 and saved.item_count(&"gem") == 1, "autosave recovers after a failed save")

	DirAccess.rename_absolute(DIRECTORY.path_join("sibling.json"), DIRECTORY.path_join("sibling.json.bak"))
	_check(store.list().size() == 2, "a profile with only its backup is listed")
	_check(store.create("sibling", "New", &"owl") == null, "and its id is still taken")
	store.free()
	_clear()

	DirAccess.make_dir_recursive_absolute(blocker)
	store = _new_store()
	_check(store.current != null and store.current.item_count(&"booklet") == 1, "the game still starts when nothing can be saved")
	DirAccess.remove_absolute(blocker)
	store.current.add_item(&"coin")
	await _wait()
	_check(store._read("test") != null and store._read("test").item_count(&"coin") == 1, "and saves once it can")
	store.free()

	_clear()
	print("Profiles: %s" % ("all passed" if failures == 0 else "%d failed" % failures))
	quit(mini(failures, 1))


func _new_store() -> Node:
	var store := Store.new()
	store.directory = DIRECTORY
	root.add_child(store)
	return store


func _wait() -> void:
	for i in 2:
		await process_frame


func _unreadable() -> Array:
	return Array(DirAccess.get_files_at(DIRECTORY)).filter(func(file: String) -> bool: return "unreadable" in file)


func _overwrite(file_name: String, text: String) -> void:
	var file := FileAccess.open(DIRECTORY.path_join(file_name), FileAccess.WRITE)
	file.store_string(text)


func _clear() -> void:
	if DirAccess.dir_exists_absolute(DIRECTORY):
		for file in DirAccess.get_files_at(DIRECTORY):
			DirAccess.remove_absolute(DIRECTORY.path_join(file))
		DirAccess.remove_absolute(DIRECTORY)


func _check(passed: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if passed else "FAIL", what])
	if not passed:
		failures += 1
