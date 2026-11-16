# Cinematic introduction continuity revision

This revision follows the user's shot-by-shot review of [[Cinematic introduction]]. `cinematics/intro/data/intro_manifest.json` tracks the active assets and previous artwork. `asset-manifest.json` records provenance. Player artwork uses the supplied `PlayerRefImage.png` and [[08-art-bible]].

[[Cinematic introduction animation frames]] records the subsequent revision to the Player’s poses and the Owl’s wingbeats.

| Shots | Revision |
| --- | --- |
| 1–2 | A shared room plate keeps the desk in the front-right corner and the backpack on the open floor beside the chair. The treehouse grade uses the first original Shot 1 image as its color target. Seven individual coins retain their shape and size as Player moves them onto the stack. Short synthesized clinks mark placement. |
| 3–5 | The festival and frozen views retain the same village layout. Shot 4 starts on the same coin stack and scatters it with a mystical tone and a soft rumble. In Shot 5 the room stays fixed behind Player. Player keeps the same scale across the room, then recedes after stepping through the doorway. The jamb stays in place, the windows show blue sky, and the doorway reveals grey storm clouds. |
| 7 and Player portraits | Shared Player illustrations carry the chestnut fringe, simple eyes, rounded ears, leaf band, forest hood, and dark trousers between poses and shots. Shot 7 uses the worried expression. The dialogue portraits match the on-screen character. |
| 8–10 | Shot 8 cuts from the village to a view behind the standing Player, with 8B and 8C removed. A distant hoot precedes the approach. Visible wing strokes accompany the flight sound, and the Owl touches down behind Player with a feather rustle. Shot 9 starts from that staging. Owl says “Be not afraid.” and Player turns in shock on “W-what happened?” The conversation holds their eyeline. Shot 10 pushes into the same Owl. |
| 11 | Packing uses localized arm motion and cloth sounds with a stationary backpack. The revised outfit restores the reference's split tabard and tapered dark trousers. Player changes expression, posture, and gesture through the conversation. Owl’s final “Except you.” cuts to Player’s confused face and pushes closer before the fade into gameplay. |

The title sequence runs 0 → 1 → 2 → 3 → 4 → 5 → 7 → 8 → 9 → 10 → 11. Shot 6 remains a standalone superseded scene. The first-time playback gate and physical mobile and browser exports remain open.

Play now loads the opening shot, then requests each upcoming scene and the final gameplay scene in the background. In fresh headless Godot processes, loading the intro resource took 5.73 seconds before the change and 0.27 seconds after it. This measures `ResourceLoader` time on the development machine.

Verification covered the title's Play button through the return to gameplay in the Godot editor and all eleven transitions in a headless run. Desktop captures checked the coin stack, door, Owl flight and eyeline, and final Player reaction. With the camera held still, the backpack region was pixel-identical across measured packing rustles. Sampled wall and floor colors in the revised treehouse shots were within six RGB values per channel of the sample from the original Shot 1 opening.
