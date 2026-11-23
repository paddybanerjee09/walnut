# Technical architecture

## Autoloads

- `SceneFader` (`res://scenes/transitions/scene_fader.gd`) draws black dips and crossfades above every scene. See [[Scene transitions]].
- `_mcp_game_helper` belongs to the Godot AI editor plugin.

## Physics interpolation

`physics/common/physics_interpolation` is on so the player moves smoothly on high-refresh displays. The title and every cinematic scene root set `physics_interpolation_mode` to Off because their tweens move nodes outside the physics step. New scenes animated by tweens should do the same.
