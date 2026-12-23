extends SceneTree
## Shared by the tests in this folder. Each one extends this file and fills in
## _run() and _wait(). Autoloads and game classes that use them don't exist yet
## when this compiles, so don't name them here.

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


## Override with the checks, ending in _finish().
func _run() -> void:
	pass


## Override with how long this test needs for a change to take effect.
func _wait() -> void:
	await process_frame


func _check(passed: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if passed else "FAIL", what])
	if not passed:
		failures += 1


func _finish(title: String) -> void:
	print("%s: %s" % [title, "all passed" if failures == 0 else "%d failed" % failures])
	quit(mini(failures, 1))


func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
		await _wait()


## Deletes a throwaway profile folder.
func _clear(directory: String) -> void:
	if DirAccess.dir_exists_absolute(directory):
		for file in DirAccess.get_files_at(directory):
			DirAccess.remove_absolute(directory.path_join(file))
		DirAccess.remove_absolute(directory)
