# Treehouse interior

Open `res://scenes/treehouse.tscn` in Godot and run the current scene with F6. The background, bed, desk, chair, and front wall use separate textures in `res://assets/staging/treehouse/`.

The background is framed from the top of the back wall down to the floor edge. The bed sits against the back wall on the right, across from the desk. The chair is tucked behind the desk. The translucent front wall matches the back wall's on-screen dimensions and has an arched window across from the closed door.

The floor perimeter and all three furniture footprints use static collision on physics layer 1. The furniture sorts at its front edges, so a future player can sort with it using a node origin at its feet.
