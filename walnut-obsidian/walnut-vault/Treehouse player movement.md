# Treehouse player movement

The final shot of the [[Cinematic introduction]] loads the playable [[Treehouse interior]]. Play from the title screen to see the handoff, or run `res://scenes/treehouse.tscn` directly with F6.

The player starts facing south on the open floor. WASD moves in eight directions, and touchscreens show a thumbstick in the lower left. The Input Map and thumbstick both feed the same movement logic. Cardinal and diagonal movement travel at 320 pixels per second on open floor. The player reaches full speed in about 0.18 seconds and stops in about 0.13 seconds, set by `acceleration` and `deceleration` on the player. Physics interpolation keeps the motion smooth on displays faster than 60 Hz. The room fades up from black after the intro, as described in [[Scene transitions]].

The reusable scene at `res://scenes/player/player.tscn` uses the existing [[Player character placeholder]] loops. The idle loop faces the most recent input direction. The character's feet define its collision footprint and its sorting position relative to furniture.

The playable sprite uses its full frame size, twice its original width and height, with a 24-pixel collision radius centered at its feet.

The existing CC0 wooden step from Shot 5 plays twice per walk cycle with subtle pitch variation. Turning while walking preserves the walk cycle, and coming to a stop or pushing into an obstacle stops new steps from playing. Provenance is recorded in `asset-manifest.json`.
