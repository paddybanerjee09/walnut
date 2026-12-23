# Backpack

Status: built, and playable in the [[Treehouse interior]]. The contents are saved by [[Profiles]], and [[Interactions]] covers picking up and using items in the world.

The backpack holds the puzzle and quest items the player carries through the whole story. `GLOSSARY.md` defines the terms.

## Contents

- Coins, gems and potions are stackable items. The [[World map]] shows the coin and gem counts from the backpack. Energy is not an item.
- Each potion gets the player past one kind of obstacle and is used up when it works. Potions have no effect until a level needs them.
- Quest items have their own row and always fit.
- A new profile starts with the booklet from Shot 11.

## Panel

- Its own scene, shown over the dimmed, paused scene without a black dip. Slots on the left; picture, name, short friendly description and Use button on the right.
- 12 slots per page, with left and right buttons, a page marker, and swiping on touchscreens.
- The slot total and whether the limit applies are Inspector settings. The limit is off by default, and pages are added as needed.
- With the limit on and the backpack full, items stay where they are and the button shakes. Items other than quest items can then be put down in walking scenes, a whole stack at a time.
- The button sits next to the Map button and uses the Game Icons backpack. B opens and closes the panel. The button is hidden on the title, in cinematics and on the map.
- Every action has to work without reading. Each item has a place for a voice clip.

## Code

Everything is in `res://scenes/backpack/`.

- `Backpack.open(get_tree())` shows the panel. It does nothing if the game is already paused or the map is opening.
- `backpack_button.tscn` is the on-screen button. Add it to every walking scene and close-up. It also handles the `open_backpack` action (B).
- `items/<id>.tres` holds one item: id, title, description, icon, tint, whether it's a quest item, and a voice clip. To add an item, duplicate one and make the file name match its id.
- `backpack_settings.tres` holds `limit_enabled` and `slot_count`. A limit lower than the number of items carried still shows them all.
- The panel and the map share `res://scenes/ui/parchment_theme.tres`.

The booklet, key, coin and gem use tinted Game Icons as placeholders. The potions use the team's art. Item descriptions are placeholder text. See `asset-manifest.json`.

## Tests

`godot --headless --path . --script res://tests/backpack_test.gd`

Validated in Godot 4.7.2 on 2026-12-22 with the tests and rendered frames at 1280 × 720. Swiping was tested with simulated touches. Phones, tablets and browser exports remain untested.

## Interacting

- **Walking scenes:** hovering shows the label and a click walks the player over. On touchscreens the first tap shows the label and the second walks. Movement input cancels the walk.
- **Close-up scenes:** items go straight into the backpack.
- **Using items:** mainly, clicking something locked opens the backpack to ask what could help. Players can also press Use first to take an item in hand; it shows beside the button, and clicking it puts it away. A wrong item is never used up.

## Treehouse

- Seven coins on the desk, collected in a close-up.
- Three potions on the floor.
- A key half-hidden near the front wall. It opens the door and is used up. Nothing lies beyond the door until the next scene exists.

## Left out

Combining items, shops, earning gems, voiceovers and potion effects.

## Devices

Computers first, then tablets, then phones, all in landscape. Dragging is never required.
