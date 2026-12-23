# Scene transitions

The `SceneFader` autoload at `res://scenes/transitions/scene_fader.gd` draws screen-wide transitions above every scene on canvas layer 128.

## When to use each transition

| Transition | Use it when | Call |
| --- | --- | --- |
| Hard cut | Both shots show the same place or a direct point of view, such as Player glancing at the window and the festival view through it. | None |
| Crossfade | One sequence changes plate or camera, such as the beats of the Shot 7 montage. | `SceneFader.crossfade(duration)` immediately before the change |
| Black dip | The two places don't connect on screen, such as the valley doorway and the room inside. | `await SceneFader.fade_to_black()`, swap, then `SceneFader.fade_from_black()` |

Starting a black fade replaces the one running, and whoever was awaiting the old one carries on at once. `SceneFader.is_going_dark()` is true from the start of a fade to black until the screen starts to clear. The [[World map]] won't open during that time, and the treehouse door waits while the map is opening.

`await SceneFader.change_scene(path)` does the whole black dip into another scene file, and returns the error if it couldn't open.

`SceneFader.cover()` shows black at once for scenes that already faded out themselves. The crossfade holds the last drawn frame on top and dissolves it, so pose changes on one camera should stay hard cuts to avoid ghosting.

## Cinematic introduction

`BLACK_DIPS` in `res://cinematics/intro/intro_cinematic.gd` lists the dips by incoming shot.

| Cut | Transition |
| --- | --- |
| Shot 0 doorway → Shot 1 desk | 0.5 s to black, 0.7 s up |
| Shot 5 rear door → Shot 7 sky | Shot 5's own fade, then 0.8 s up |
| Shot 7 worried face → Shot 8 village | 0.5 s to black, 0.7 s up |
| Shot 10 → Shot 11 | Unchanged. Both shots already fade through black. |
| Shot 11 → playable [[Treehouse interior]] | Shot 11's own fade, then 0.9 s up |

The festival, sky, and Owl cuts stay hard because they share a place or a point of view.

## Motion smoothing

- Shot 0 grows its doorway push geometrically, so the zoom reads at an even pace.
- Shot 7 eases each pan and dissolves between plates over 0.45 s. The final worried-face beat pushes in slightly instead of holding still.
- Shot 8 eases its opening pan.
- Shots 9 and 11 ease out instead of restarting from rest when a new dialogue line interrupts a camera move.
- Shot 11 dissolves from the stow pose into the conversation framing.
- See [[Treehouse player movement]] for the player's acceleration and physics interpolation.

## Validation

Validated in Godot 4.7.2 on 2026-11-21. A headless run started from a simulated key press and played through to the treehouse without errors, with black at each listed dip. Rendered frame grabs confirmed the doorway push, the dip into the room, the Shot 7 dissolves, and the fade-up into the village. Phone and browser exports remain untested. The crossfade reads the screen back once per call, which may cost a frame on slow phones.
