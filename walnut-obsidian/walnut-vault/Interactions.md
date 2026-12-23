# Interactions

How the player picks things up, opens things and looks closely. Everything is in `res://scenes/interaction/`. `GLOSSARY.md` at the repo root defines the terms.

## Behaviour

- **Mouse:** hovering shows the label and a click acts. **Touch:** the first tap shows the label and the second acts.
- **Walking scenes:** the player walks over first, around the furniture. Moving by hand cancels it. If they can't get there, they stop and shake their head.
- **Close-up scenes:** it happens at once.

## Pieces

| Piece | Use it for |
| --- | --- |
| `Interactable` | Any clickable area. Set the label's `action` and `stand_at`, the spot for the player's feet, then connect `interacted`. |
| `Pickup` (`pickup.tscn`) | An item in the world. Set `item` and a unique `id`, which is saved so the item doesn't come back. |
| `Lock` | Something an item opens. Set `lock_id` and `opens_with`. Clicking it opens the [[Backpack]] to ask what could help, or tries the item in hand. |
| `WalkingScene` | The root of any scene the player walks in. Set `walk_area` to the floor and its walls. It maps the floor from the static bodies and restores put-down items. |
| `CloseUp` | The root of a close view. Open it with `CloseUp.open(get_tree(), path)`. Give its backpack button a higher canvas layer than its own. |

`Player.walk_to()` does the walking and `Player.shake_head()` the gentle no.

Labels follow [[09-ui-bible]], except that they use Rye because Roman is not licensed for commercial use.

## Tests

`godot --headless --path . --script res://tests/treehouse_test.gd` plays through the [[Treehouse interior]] with simulated clicks and taps.
