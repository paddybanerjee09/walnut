# Treehouse interior

Open `res://scenes/treehouse.tscn` in Godot and run the current scene with F6. The background, bed, desk, chair, and front wall use separate textures in `res://assets/staging/treehouse/`.

The background is framed from the top of the back wall down to the floor edge. The bed sits flush with the right wall in the back corner. The chair is tucked behind the desk. The translucent front wall matches the back wall's on-screen dimensions and has an arched window across from the closed door.

## Things to find

- **Coins:** clicking the desk opens `res://scenes/treehouse/desk_close_up.tscn`, where seven coins are picked up one by one. The desk in the room shows the ones left. The tabletop is a flat placeholder.
- **Potions:** speed, strength and invisible, on the floor.
- **Key:** half-hidden behind the front wall. It opens the door and is used up.
- **Door:** stays open in that profile and leads nowhere yet. Set `next_scene` on the Treehouse root when the next scene exists. The open door is a placeholder shape over the painted one.

See [[Interactions]] for how these work.

## Room

The floor perimeter and all three furniture footprints use static collision on physics layer 1. The furniture sorts at its front edges and the player sorts from their feet. The player spawns on the open floor when the intro ends and when the room is run directly. See [[Treehouse player movement]] for controls and footsteps.
