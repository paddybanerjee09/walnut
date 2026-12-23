# World map

The world map at `res://scenes/map/world_map.tscn` shows one chapter's levels on a parchment map. Its layout follows the _Shadow Fight 2_ map: a resource bar across the top, level medallions joined by a trail, a side panel for the selected level, and a chapter strip along the bottom.

Press **M** or the temporary **Map (M)** button in the treehouse to open it. Press **M**, **Esc**, or **Back** to close it.

## Layout

| Part | What it shows |
| --- | --- |
| Resource bar | Player level and experience, energy, coins, and gems. Coins and gems come from the [[Backpack]]; the rest are placeholder values. |
| Back button | Closes the map. |
| Map | `assets/staging/map/world-map.png` covers the screen. It is a 1920 × 1080 Seedream 5.0 Flash placeholder: a flat, washed-out parchment map with coffee stains. See [[#Map background]]. Medallions sit on landmarks, and a dashed trail joins them in level order. |
| Medallions | Orange with the level number when available, sage green with a tick when complete, and taupe with a padlock when locked. The selected medallion pulses with an amber halo. |
| Side panel | Level name, lesson subject, description, one square per lesson, difficulty bar, coin reward, and the action button. |
| Chapter strip | Chapter title and five page dots. Only Chapter 1 exists. |

The action button reads **Enter!** for a level with a scene, **You are here** for the scene under the map, **Coming soon** for a level without a scene, and **Locked** for a locked level.

## Chapter 1 levels

These levels are boilerplate drawn from the intro. Only the treehouse has a scene.

| # | Level | Subject | Difficulty | Reward | Landmark on the map |
| --- | --- | --- | --- | --- | --- |
| 1 | The Treehouse | Counting coins | Easy | 10 | Treehouse icon, lower left |
| 2 | Festival Village | Market maths | Easy | 20 | Village with bunting, upper left |
| 3 | Whispering Woods | Reading trail signs | Medium | 30 | Ringed forest with signposts, lower middle |
| 4 | Owl's Hollow | Riddles and logic | Medium | 40 | Round owl-oak emblem, right of the river |
| 5 | Frostpeak Pass | Weather and seasons | Hard | 60 | Frozen lake under the snowy peaks, top middle |

## Data

- `MapLevel` (`res://scenes/map/map_level.gd`) holds one level: id, title, subject, description, map position, difficulty, coin reward, lesson count, and scene path. `map_position` is a fraction of the map image, so a medallion stays on its landmark at any screen size.
- `MapChapter` (`res://scenes/map/map_chapter.gd`) holds a chapter title and its ordered levels.
- `res://scenes/map/chapters/chapter_1.tres` holds Chapter 1. Edit levels in the Inspector, or add a level by appending a `MapLevel` to `levels`.
- A level unlocks once the level before it appears in the current profile's `completed_levels`. See [[Profiles]]. Player level, experience and energy are still static placeholders.

## Map background

The current background was generated on 2026-11-24 with Seedream 5.0 Flash Edit (`bytedance/seedream/v5/flash/edit`) on fal. The user asked for a flatter, more 2D map that looks washed out, coffee-stained and damaged. The previous map was the only reference image, used as a layout guide. The prompt asked for flat inked map symbols, faded watercolour washes, coffee rings, fold creases, and ragged edges, with a calm right quarter for the side panel.

Two runs made four options. The first run kept the old map's three-quarter view, so a second run told the model to re-illustrate the map instead. Its first image was used. The landmarks moved slightly, so the medallion positions in `chapter_1.tres` moved with them. `asset-manifest.json` holds the full prompt and request id.

The 2026-11-23 version was a three-quarter-view valley in the title screen's style. It replaced an earlier user-supplied parchment map whose source and licence were never verified.

## Fonts

The map theme, `res://scenes/ui/parchment_theme.tres`, is shared with the [[Backpack]]. It uses two SIL OFL fonts from Google Fonts, staged in `assets/staging/fonts/` with their licence files:

- **Rye** is a Victorian woodtype face for headings. It covers the level title, Lessons, the chapter title, the resource and reward numbers, and the medallion numbers. Labels opt in with the `HeadingLabel` theme type variation. `MapMarker` draws its number with `get_theme_font(&"font", &"HeadingLabel")`.
- **Caligo** is the theme's `default_font` and the Button font, following the UI bible (Caligo is the primary UI font and is also the project-wide default via `gui/theme/custom_font`). It covers buttons, the subject, description, difficulty, and medallion names. It replaced IM Fell English on 2026-12-06; body sizes were tuned for IM Fell and may need another pass.

The temporary **Map (M)** button in the treehouse still uses Godot's default font.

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

Rendered frames confirmed the layout at 1280 × 720. On 2026-11-24 a rendered frame confirmed the new background, the medallion positions, and both fonts. Mouse clicks on the medallions, touch input, and phone or browser exports remain untested.

## Open issues

- The map background is an AI placeholder. Identity art should eventually be human-made or approved.
- The orange medallions and buttons are brighter than the faded map. They may need muting to match it.
- The wooden signposts in the Whispering Woods carry faint scribbles that read as text up close.
- The side panel has no level portrait yet, unlike the _Shadow Fight 2_ panel.
- The chapter dots don't switch chapters.
