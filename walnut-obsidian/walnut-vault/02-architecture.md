# Technical architecture

## Autoloads

- `SceneFader` (`res://scenes/transitions/scene_fader.gd`) draws black dips and crossfades above every scene. See [[Scene transitions]].
- `Profiles` (`res://scenes/profiles/profile_store.gd`) loads and saves the playthrough. `Profiles.current` holds the backpack and progress. See [[Profiles]].
- `_mcp_game_helper` belongs to the Godot AI editor plugin.

## Overlays

The [[World map]] opens above the running scene instead of replacing it. `WorldMap.open()` adds the map to the root and pauses the tree, and the map runs with `process_mode` Always. Future menus that should keep the scene underneath can follow the same pattern. Close-ups do too; see [[Interactions]]. The [[Backpack]] does, but leaves the scene visible and skips the fade.

## Input actions

| Action | Default binding | Used by |
| --- | --- | --- |
| `move_left`, `move_right`, `move_up`, `move_down` | A, D, W, S | Player movement |
| `open_backpack` | B | Opens and closes the [[Backpack]] |
| `open_map` | M | Opens and closes the [[World map]] |

## Physics interpolation

`physics/common/physics_interpolation` is on so the player moves smoothly on high-refresh displays. The title and every cinematic scene root set `physics_interpolation_mode` to Off because their tweens move nodes outside the physics step. New scenes animated by tweens should do the same.
