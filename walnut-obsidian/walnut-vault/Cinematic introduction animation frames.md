# Cinematic introduction animation frames

The frame revision follows the staging in [[Cinematic introduction continuity revision]]. The shared desk view keeps the backpack on the floor beside the chair. The character poses preserve the hood, ears, fringe, leaf circlet, and cloak clasp from the existing art.

[[Cinematic intro room and poses]] records the later changes to the room, held poses, and dialogue portraits.

| Shots | Artwork and playback |
| --- | --- |
| 1–2 | Each of four coin pickups uses seven drawn arm poses. The coin follows the registered grip from pickup through contact, and the clink plays on the placement frame. The completed stack holds through the glance, sigh, and return, which use complete seated character illustrations. |
| 4–5 | A complete startled pose follows the festival. The seated look toward the window carries into Shot 5 with the scattered coins. The rise, window reaction, and footfalls through the door use intact character drawings. |
| 7–10 | The worried reaction holds on a single complete painting. Owl uses drawn wing poses and a folded landing pose. Player turns toward Owl with complete directional sprites and a drawn southeast startle. |
| 11 | Four registered frames show the hand positions as Player tucks an item into the backpack. The dialogue uses complete neutral, worried, shocked, and confused poses. The last line pushes in on the confused pose. |

The new assets live in `assets/staging/cinematics/intro/animation/`. See `cinematics/intro/data/intro_manifest.json` for runtime assets by shot and `asset-manifest.json` for the drawing references.

Desktop Godot renders cover the coin pickups, the seated reactions, the doorway, Owl’s flight, the packing frames, and the finale close-up. A smoke run from the title's Play button passed all eleven shots, both dialogue sequences, and the return to gameplay. Mobile and browser exports remain untested.
