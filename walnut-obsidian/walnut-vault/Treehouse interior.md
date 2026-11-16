# Treehouse interior

Open `res://scenes/treehouse.tscn` in Godot and run the current scene with F6. The background, bed, desk, chair, and front wall use separate textures in `res://assets/staging/treehouse/`.

The background is framed from the top of the back wall down to the floor edge. The bed sits flush with the right wall in the back corner. The chair is tucked behind the desk. The translucent front wall matches the back wall's on-screen dimensions and has an arched window across from the closed door.

The floor perimeter and all three furniture footprints use static collision on physics layer 1. The furniture sorts at its front edges and the player sorts from their feet. The player spawns on the open floor when the intro ends and when the room is run directly. See [[Treehouse player movement]] for controls and footsteps.
