# World map

The world map at `res://scenes/map/world_map.tscn` shows one chapter's levels on a parchment map. Its layout follows the _Shadow Fight 2_ map: a resource bar across the top, level medallions joined by a trail, a side panel for the selected level, and a chapter strip along the bottom.

Press **M** or the temporary **Map (M)** button in the treehouse to open it. Press **M**, **Esc**, or **Back** to close it.

## Layout

| Part | What it shows |
| --- | --- |
| Resource bar | Player level and experience, energy, coins, and gems. All five are placeholder values. |
| Back button | Closes the map. |
| Map | `assets/staging/map/world-map.png` covers the screen. It is a 1920 × 1080 Seedream 5.0 Flash placeholder in the title valley's style. See [[#Map background]]. Medallions sit on landmarks, and a dashed trail joins them in level order. |
| Medallions | Orange with the level number when available, sage green with a tick when complete, and taupe with a padlock when locked. The selected medallion pulses with an amber halo. |
| Side panel | Level name, lesson subject, description, one square per lesson, difficulty bar, coin reward, and the action button. |
| Chapter strip | Chapter title and five page dots. Only Chapter 1 exists. |

The action button reads **Enter!** for a level with a scene, **You are here** for the scene under the map, **Coming soon** for a level without a scene, and **Locked** for a locked level.

## Chapter 1 levels

These levels are boilerplate drawn from the intro. Only the treehouse has a scene.

| # | Level | Subject | Difficulty | Reward | Landmark on the map |
| --- | --- | --- | --- | --- | --- |
| 1 | The Treehouse | Counting coins | Easy | 10 | Treehouse, lower left |
| 2 | Festival Village | Market maths | Easy | 20 | Village with bunting, left |
| 3 | Whispering Woods | Reading trail signs | Medium | 30 | Dense forest with signposts, lower middle |
| 4 | Owl's Hollow | Riddles and logic | Medium | 40 | Base of the hollow oak, right of the river |
| 5 | Frostpeak Pass | Weather and seasons | Hard | 60 | Lake under the snowy peaks |

## Data

- `MapLevel` (`res://scenes/map/map_level.gd`) holds one level: id, title, subject, description, map position, difficulty, coin reward, lesson count, and scene path. `map_position` is a fraction of the map image, so a medallion stays on its landmark at any screen size.
- `MapChapter` (`res://scenes/map/map_chapter.gd`) holds a chapter title and its ordered levels.
- `res://scenes/map/chapters/chapter_1.tres` holds Chapter 1. Edit levels in the Inspector, or add a level by appending a `MapLevel` to `levels`.
- A level unlocks once the level before it appears in `WorldMap.completed_levels`. That list and the resource bar values are static variables that reset when the game restarts. The save system should replace them.

## Map background

The background was generated on 2026-11-23 with Seedream 5.0 Flash Edit (`bytedance/seedream/v5/flash/edit`) on fal. The title screen's `valley.png` was the only reference image, used for style. The prompt described the landmark positions and the art bible's style rules, and kept the right quarter calm because the side panel covers it. The run made two options. The second was used first, and the user switched to the first, finding it more visually pleasing. `asset-manifest.json` holds the full prompt and request id.

It replaces the earlier user-supplied parchment map, whose source and licence were never verified. That file was removed from the project.

## Opening and closing

`WorldMap.open(get_tree())` dips to black, adds the map to the root on canvas layer 50, and pauses the tree. The scene underneath keeps its state, including the player's position. Closing dips to black, unpauses, and frees the map.

Entering a different level dips to black and changes scene. Run directly with F6, the map is the current scene and Back opens the treehouse.

The temporary button lives in `res://scenes/ui/map_button.tscn` on canvas layer 10. It handles the `open_map` input action, which is bound to the physical M key.

## Validation

Validated in Godot 4.7.2 on 2026-11-23 with a scripted run against the treehouse. The run covered these cases:

- Pressing M opened the map and paused the tree.
- A locked level showed a disabled Locked button.
- Pressing M again closed the map, unpaused the tree, and kept the player's position.
- Completing the treehouse unlocked Festival Village and drew its trail solid.
- You are here closed the map.
- Back from the standalone map opened the treehouse.

Rendered frames confirmed the layout at 1280 × 720. Mouse clicks on the medallions, touch input, and phone or browser exports remain untested.

## Open issues

- The map background is an AI placeholder. Identity art should eventually be human-made or approved.
- The wooden signposts in the Whispering Woods carry faint scribbles that read as text up close.
- The side panel has no level portrait yet, unlike the _Shadow Fight 2_ panel.
- The chapter dots don't switch chapters.
