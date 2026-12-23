# Backpack

Status: designed with the user on 2026-12-22. Only the saved contents exist, in [[Profiles]]. The panel, button, pickups and item use are not built.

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
- With the limit on and the backpack full, items stay where they are and the button shakes. Items other than quest items can be put down in walking scenes.
- The button sits next to the Map button and uses the Game Icons backpack. B opens and closes the panel. The button is hidden on the title, in cinematics and on the map.
- Every action has to work without reading. Each item has a place for a voice clip.

## Interacting

- **Walking scenes:** hovering shows the label and a click walks the player over. On touchscreens the first tap shows the label and the second walks. Movement input cancels the walk.
- **Close-up scenes:** items go straight into the backpack.
- **Using items:** mainly, clicking something locked opens the backpack to ask what could help. Players can also take an item in hand first. A wrong item is never used up.

## Treehouse

- Seven coins on the desk, collected in a close-up.
- Three potions on the floor.
- A key half-hidden near the front wall. It opens the door and is used up. Nothing lies beyond the door until the next scene exists.

## Left out

Combining items, shops, earning gems, voiceovers and potion effects.

## Devices

Computers first, then tablets, then phones, all in landscape. Dragging is never required.
