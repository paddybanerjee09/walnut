# Cinematic intro Player redraw

Shots 1, 2, 4, and 5 use replacement cels drawn on transparency. The previous atlases carried traces of the room painting around the character outline and varied the hood color between walking poses. The replacement cels use a common palette for the hood, cloak, chestnut fringe, leaf band, clasp, trousers, and boots.

| Cels | Registration and continuity |
| --- | --- |
| Seated | Six 232 × 513 cels in `seated-poses-redraw.png`. The shared desk stage holds the finished stack into Shot 2. Shot 4 opens on the reach pose from the end of Shot 2, then shares the seated window look and scattered coins with the opening of Shot 5. |
| Standing | Eight 348 × 470 cels in `standing-poses-redraw.png`. The rise, window eyeline, walk and exit keep their established action beats and footstep cues. |
| Festival | Shot 3 is the Player's point of view. It shares the village layout with the frozen window view in Shot 5. |

The atlases are in `assets/staging/cinematics/intro/continuity/`. `cinematics/intro/data/intro_manifest.json` lists the active resources by shot. The treehouse plate, door and window treatments, and festival assets keep the staging recorded in [[Cinematic intro room and poses]].

The get-up cel has one arm extending toward the table and one tucked by the waist. The single-cel correction keeps the boot anchors and leaves the other seven standing atlas cells byte-identical in decoded RGBA.

Godot 4.7 rendered paired originals and redraws at 1280 × 720 and 30 fps. Across 42 sampled frame pairs from Shots 1–5, every difference was within the old or redrawn Player silhouette, allowing two texture pixels for filtering. The ten samples without a visible Player were pixel-identical. The seated pose and coin layout matched exactly at the 1→2 cut, from the last desk view in Shot 2 to the opening of Shot 4, and at the 4→5 cut. Repeating all 15 Shot 5 samples with the corrected get-up cel passed the same checks. The Walnut editor imported both atlases. Mobile and web exports were outside this check.
