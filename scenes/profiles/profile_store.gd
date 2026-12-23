extends Node
## Loads and saves profiles, one JSON file each. Autoloaded as `Profiles`.
##
## `current` is the profile being played. It saves by itself at the end of any
## frame in which it changed. A failed save is tried again on the next change.

signal profile_opened(profile: Profile)

## Stands in for the profile screen, which will choose who is playing.
const TEST_ID := "test"
const TEST_PASSWORD := "walnut123"

## Tests point this at a folder of their own before adding the node.
var directory := "user://profiles"
var current: Profile

## `current` has changes that aren't on disk yet.
var _dirty := false
var _save_queued := false


func _ready() -> void:
	if open(TEST_ID, TEST_PASSWORD):
		return
	for path in _files(TEST_ID):
		_set_aside(path)
	create(TEST_ID, "Test", &"owl", TEST_PASSWORD)
	if not open(TEST_ID, TEST_PASSWORD):
		# Nothing can be written here, so play on without a file for now.
		_use(_new_profile(TEST_ID, "Test", &"owl", TEST_PASSWORD))
		_dirty = true


func _exit_tree() -> void:
	save()


## Every profile on this device.
func list() -> Array[Profile]:
	var profiles: Array[Profile] = []
	if not DirAccess.dir_exists_absolute(directory):
		return profiles
	var ids: Array[String] = []
	for file in DirAccess.get_files_at(directory):
		# A crash halfway through a save can leave only the .bak.
		var id := file.trim_suffix(".bak").trim_suffix(".json")
		if id.is_valid_ascii_identifier() and id not in ids:
			ids.append(id)
			var profile := _read(id)
			if profile:
				profiles.append(profile)
	return profiles


## Adds a new profile. Returns null if the id is taken or the file can't be written.
func create(id: String, nickname: String, picture: StringName, password: String = "") -> Profile:
	if not id.is_valid_ascii_identifier() or not _files(id).is_empty():
		return null
	var profile := _new_profile(id, nickname, picture, password)
	return profile if _write(profile) == OK else null


## Makes a profile current. Returns false when it can't be read, the password
## is wrong, or the current profile has changes that can't be saved, and leaves
## the current profile alone.
func open(id: String, password: String = "") -> bool:
	if not save():
		return false
	var profile := _read(id)
	if profile == null or not profile.accepts_password(password):
		return false
	_use(profile)
	return true


## Writes unsaved changes now. Normally there is no need to call this.
## Returns false if there are still unsaved changes afterwards.
func save() -> bool:
	if _dirty and _write(current) == OK:
		_dirty = false
	return not _dirty


func _use(profile: Profile) -> void:
	if current:
		current.changed.disconnect(_on_changed)
	current = profile
	current.changed.connect(_on_changed)
	profile_opened.emit(current)


func _new_profile(id: String, nickname: String, picture: StringName, password: String) -> Profile:
	var profile := Profile.new()
	profile.id = id
	profile.nickname = nickname
	profile.picture = picture
	profile.password = password
	profile.backpack = Profile.STARTING_ITEMS.duplicate()
	return profile


## Queues by its own flag, because _dirty stays true after a failed save.
func _on_changed() -> void:
	_dirty = true
	if not _save_queued:
		_save_queued = true
		_autosave.call_deferred()


func _autosave() -> void:
	_save_queued = false
	save()


func _path(id: String) -> String:
	return directory.path_join(id + ".json")


## The save and its backup, whichever exist, newest first.
func _files(id: String) -> Array[String]:
	var paths: Array[String] = [_path(id), _path(id) + ".bak"]
	return paths.filter(func(path: String) -> bool: return FileAccess.file_exists(path))


## Falls back to the previous save if the latest one is damaged.
func _read(id: String) -> Profile:
	if not id.is_valid_ascii_identifier():
		return null
	for path in _files(id):
		var profile := _parse(path, id)
		if profile:
			return profile
		push_warning("Unable to read the profile at %s." % path)
	return null


## Returns null when the file is damaged or belongs to another profile.
func _parse(path: String, id: String) -> Profile:
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return null
	var profile := Profile.from_dict(json.data)
	return profile if profile and profile.id == id else null


## Writes beside the old save and then swaps, so a crash can't leave half a file.
## Only a readable save replaces the backup.
func _write(profile: Profile) -> Error:
	var path := _path(profile.id)
	var text := JSON.stringify(profile.to_dict(), "\t", false)
	DirAccess.make_dir_recursive_absolute(directory)
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		push_error("Unable to save the profile: %s" % error_string(FileAccess.get_open_error()))
		return FileAccess.get_open_error()
	file.store_string(text)
	file.close()
	# A full disk reports no error, so read the file back to be sure.
	var result := OK if FileAccess.get_file_as_string(path + ".tmp") == text else ERR_FILE_CANT_WRITE
	if result == OK and FileAccess.file_exists(path):
		result = DirAccess.rename_absolute(path, path + ".bak") if _parse(path, profile.id) else _set_aside(path)
	if result == OK:
		result = DirAccess.rename_absolute(path + ".tmp", path)
	if result != OK:
		DirAccess.remove_absolute(path + ".tmp")
		push_error("Unable to save the profile: %s" % error_string(result))
	return result


## Keeps an unreadable save for recovery instead of overwriting it.
func _set_aside(path: String) -> Error:
	var stamp := int(Time.get_unix_time_from_system())
	while FileAccess.file_exists("%s.unreadable-%d" % [path, stamp]):
		stamp += 1
	return DirAccess.rename_absolute(path, "%s.unreadable-%d" % [path, stamp])
