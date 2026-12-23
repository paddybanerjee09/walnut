extends Node
## Loads and saves profiles, one JSON file each. Autoloaded as `Profiles`.
##
## `current` is the profile being played. It saves by itself at the end of any
## frame in which it changed.

signal profile_opened(profile: Profile)

## Stands in for the profile screen, which will choose who is playing.
const TEST_ID := "test"
const TEST_PASSWORD := "walnut123"

## Tests point this at a folder of their own before adding the node.
var directory := "user://profiles"
var current: Profile

var _dirty := false


func _ready() -> void:
	if open(TEST_ID, TEST_PASSWORD):
		return
	if FileAccess.file_exists(_path(TEST_ID)):
		_set_aside(TEST_ID)
	create(TEST_ID, "Test", &"owl", TEST_PASSWORD)
	open(TEST_ID, TEST_PASSWORD)


func _exit_tree() -> void:
	save()


## Every profile on this device.
func list() -> Array[Profile]:
	var profiles: Array[Profile] = []
	if not DirAccess.dir_exists_absolute(directory):
		return profiles
	for file in DirAccess.get_files_at(directory):
		var id := file.get_basename()
		if file.get_extension() == "json" and id.is_valid_ascii_identifier():
			var profile := _read(id)
			if profile:
				profiles.append(profile)
	return profiles


## Adds a new profile. Returns null if the id is taken or the file can't be written.
func create(id: String, nickname: String, picture: StringName, password: String = "") -> Profile:
	if not id.is_valid_ascii_identifier() or FileAccess.file_exists(_path(id)):
		return null
	var profile := Profile.new()
	profile.id = id
	profile.nickname = nickname
	profile.picture = picture
	profile.password = password
	profile.backpack = Profile.STARTING_ITEMS.duplicate()
	return profile if _write(profile) == OK else null


## Makes a profile current. Returns false when it can't be read or the
## password is wrong, and leaves the current profile alone.
func open(id: String, password: String = "") -> bool:
	save()
	var profile := _read(id)
	if profile == null or not profile.accepts_password(password):
		return false
	if current:
		current.changed.disconnect(_on_changed)
	current = profile
	current.changed.connect(_on_changed)
	profile_opened.emit(current)
	return true


## Writes unsaved changes now. Normally there is no need to call this.
func save() -> void:
	if _dirty and _write(current) == OK:
		_dirty = false


func _on_changed() -> void:
	if not _dirty:
		save.call_deferred()
	_dirty = true


func _path(id: String) -> String:
	return directory.path_join(id + ".json")


## Falls back to the previous save if the latest one is damaged.
func _read(id: String) -> Profile:
	if not id.is_valid_ascii_identifier():
		return null
	for path: String in [_path(id), _path(id) + ".bak"]:
		if not FileAccess.file_exists(path):
			continue
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(path)) == OK and json.data is Dictionary:
			var profile := Profile.from_dict(json.data)
			if profile and profile.id == id:
				return profile
		push_warning("Unable to read the profile at %s." % path)
	return null


## Writes beside the old save and then swaps, so a crash can't leave half a file.
func _write(profile: Profile) -> Error:
	var path := _path(profile.id)
	DirAccess.make_dir_recursive_absolute(directory)
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		push_error("Unable to save the profile: %s" % error_string(FileAccess.get_open_error()))
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(profile.to_dict(), "\t", false))
	var result := file.get_error()
	file.close()
	if result == OK and FileAccess.file_exists(path):
		result = DirAccess.rename_absolute(path, path + ".bak")
	if result == OK:
		result = DirAccess.rename_absolute(path + ".tmp", path)
	if result != OK:
		push_error("Unable to save the profile: %s" % error_string(result))
	return result


## Keeps an unreadable save for recovery instead of overwriting it.
func _set_aside(id: String) -> void:
	var stamp := int(Time.get_unix_time_from_system())
	for suffix: String in ["", ".bak"]:
		var path := _path(id) + suffix
		if FileAccess.file_exists(path):
			DirAccess.rename_absolute(path, "%s.unreadable-%d" % [path, stamp])
