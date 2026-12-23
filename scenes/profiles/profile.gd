class_name Profile
extends RefCounted
## One child's separate playthrough: who they are, what's in their backpack,
## and what they have changed in the world. ProfileStore writes it to disk.
##
## Change it through its methods so `changed` fires and the store saves.

signal changed
signal hand_changed

## Raise this when the saved layout changes, and upgrade old files in from_dict().
const VERSION := 1
const STARTING_ITEMS: Dictionary[StringName, int] = {&"booklet": 1}

var id := ""
var nickname := ""
var picture: StringName
## Plain text on purpose while it is only a placeholder. Hash it before
## children can set their own. Empty means the profile has no password.
var password := ""

## Item id to count, in the order the items were first picked up.
var backpack: Dictionary[StringName, int] = {}
## Ids of the pickups already taken, so they don't reappear.
var collected: Array[StringName] = []
## Items left in the world: {item, count, scene, position}.
var put_down: Array[Dictionary] = []
var unlocked: Array[StringName] = []

var completed_levels: Array[StringName] = []
var last_scene := ""
var intro_seen := false

## The item the player is about to use on something. Not saved.
var in_hand: StringName


## Returns null when the data is damaged or comes from a newer version.
static func from_dict(data: Dictionary) -> Profile:
	var version: Variant = data.get("version")
	if not (version is float or version is int) or int(version) < 1 or int(version) > VERSION:
		return null
	for section: String in ["identity", "backpack", "world", "progress"]:
		if not data.get(section) is Dictionary:
			return null

	var identity: Dictionary = data.identity
	var world: Dictionary = data.world
	var progress: Dictionary = data.progress
	var profile := Profile.new()
	profile.id = str(identity.get("id", ""))
	profile.nickname = str(identity.get("nickname", ""))
	profile.picture = StringName(str(identity.get("picture", "")))
	profile.password = str(identity.get("password", ""))
	for item: String in data.backpack:
		var count := int(data.backpack[item])
		if count > 0:
			profile.backpack[StringName(item)] = count
	profile.collected = _to_names(world.get("collected"))
	profile.unlocked = _to_names(world.get("unlocked"))
	var dropped: Variant = world.get("put_down")
	if dropped is Array:
		for entry: Variant in dropped:
			if entry is Dictionary and entry.get("position") is Array and entry.position.size() == 2:
				profile.put_down.append({
					"item": StringName(str(entry.get("item", ""))),
					"count": int(entry.get("count", 1)),
					"scene": str(entry.get("scene", "")),
					"position": Vector2(entry.position[0], entry.position[1]),
				})
	profile.completed_levels = _to_names(progress.get("completed_levels"))
	profile.last_scene = str(progress.get("last_scene", ""))
	profile.intro_seen = progress.get("intro_seen", false) == true
	return profile


func to_dict() -> Dictionary:
	var dropped: Array[Dictionary] = []
	for entry in put_down:
		var position: Vector2 = entry.position
		dropped.append({
			"item": entry.item,
			"count": entry.count,
			"scene": entry.scene,
			"position": [position.x, position.y],
		})
	return {
		"version": VERSION,
		"identity": {
			"id": id,
			"nickname": nickname,
			"picture": picture,
			"password": password,
		},
		"backpack": backpack,
		"world": {
			"collected": collected,
			"put_down": dropped,
			"unlocked": unlocked,
		},
		"progress": {
			"completed_levels": completed_levels,
			"last_scene": last_scene,
			"intro_seen": intro_seen,
		},
	}


func accepts_password(attempt: String) -> bool:
	return password.is_empty() or attempt == password


func item_count(item: StringName) -> int:
	return backpack.get(item, 0)


func add_item(item: StringName, count: int = 1) -> void:
	if item.is_empty() or count <= 0:
		return
	backpack[item] = item_count(item) + count
	changed.emit()


## Takes items out, or changes nothing and returns false when there are too few.
func remove_item(item: StringName, count: int = 1) -> bool:
	var left := item_count(item) - count
	if count <= 0 or left < 0:
		return false
	if left == 0:
		backpack.erase(item)
	else:
		backpack[item] = left
	if left == 0 and in_hand == item:
		hold(&"")
	changed.emit()
	return true


## Pass an empty name to put the item in hand away.
func hold(item: StringName) -> void:
	if in_hand != item and (item.is_empty() or item_count(item) > 0):
		in_hand = item
		hand_changed.emit()


## Moves a whole stack into the world. Returns its record, or an empty one.
func put_down_item(item: StringName, scene: String, position: Vector2) -> Dictionary:
	var count := item_count(item)
	if not remove_item(item, count):
		return {}
	var entry := {"item": item, "count": count, "scene": scene, "position": position}
	put_down.append(entry)
	changed.emit()
	return entry


func forget_put_down(entry: Dictionary) -> void:
	put_down.erase(entry)
	changed.emit()


func mark_collected(pickup: StringName) -> void:
	_add_once(collected, pickup)


func mark_unlocked(lock: StringName) -> void:
	_add_once(unlocked, lock)


func complete_level(level: StringName) -> void:
	_add_once(completed_levels, level)


func visit(scene_path: String) -> void:
	if last_scene != scene_path:
		last_scene = scene_path
		changed.emit()


func mark_intro_seen() -> void:
	if not intro_seen:
		intro_seen = true
		changed.emit()


func _add_once(list: Array[StringName], entry: StringName) -> void:
	if entry not in list:
		list.append(entry)
		changed.emit()


static func _to_names(values: Variant) -> Array[StringName]:
	var names: Array[StringName] = []
	if values is Array:
		for value: Variant in values:
			names.append(StringName(str(value)))
	return names
