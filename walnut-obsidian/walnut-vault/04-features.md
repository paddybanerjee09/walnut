# Feature Registry

## Title screen

- Status: Initial screen implemented; Play gives button feedback and leaves the player on the title screen until gameplay is wired up.
- Startup scene: `res://scenes/titlescreen.tscn`. The title layout targets the project's 1280 × 720 viewport.
- Art: The valley follows the supplied treehouse reference, with the original lettering omitted. The title scene frames the top 1536 × 864 pixels of the original valley image for 16:9. The separate medieval wordmark uses pointed gold lettering with a deep pine teal outline. See [[08-art-bible]] and `asset-manifest.json` for palette and provenance.
- Audio: The supplied Ogg track starts when the scene opens and loops.

## Player character

- [[Player character placeholder]] records the staged eight-direction idle and walk atlas, camera, and Godot animation resource.

## Treehouse

- [[Treehouse interior]] records the standalone room, furniture layout and collisions, and translucent windowed front wall.

## Cinematic introduction

- [[Cinematic introduction]] records the validated standalone Shot 0, asset approvals, and remaining integration work.
