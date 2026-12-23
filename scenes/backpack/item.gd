class_name Item
extends Resource
## Something the player can carry. One file per item in FOLDER, named after its id.

const FOLDER := "res://scenes/backpack/items"

@export var id: StringName
@export var title: String
## One short, friendly sentence.
@export_multiline var description: String
@export var icon: Texture2D
## Colours white placeholder icons. Leave white for finished art.
@export var tint := Color.WHITE
## Needed for the story, so it always fits in the backpack.
@export var is_quest_item := false
@export var pickup_sound: AudioStream
## Reads the title and description aloud. Empty until voiceovers exist.
@export var voice: AudioStream


## Returns null for an id with no item file.
static func find(item_id: StringName) -> Item:
	var path := FOLDER.path_join(item_id + ".tres")
	if not ResourceLoader.exists(path):
		push_warning("There is no item called %s." % item_id)
		return null
	return load(path) as Item
