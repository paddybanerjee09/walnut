class_name BackpackSettings
extends Resource
## How much the backpack holds. Edit backpack_settings.tres in the Inspector.

## Off means no limit: pages are added as the backpack fills.
@export var limit_enabled := false
## Slots across all pages. A stack takes one, and quest items take none.
@export_range(1, 120) var slot_count := 24


## Never fewer than are in use, so lowering the limit can't hide anything.
func slots_shown(used: int, per_page: int) -> int:
	if limit_enabled:
		return maxi(slot_count, used)
	return maxi(ceili(used / float(per_page)), 1) * per_page


## Quest items always fit, and so does more of something already carried.
func has_room_for(profile: Profile, item: Item) -> bool:
	if not limit_enabled or item.is_quest_item or profile.item_count(item.id) > 0:
		return true
	var used := 0
	for id in profile.backpack:
		var carried := Item.find(id)
		if carried and not carried.is_quest_item:
			used += 1
	return used < slot_count
