# Feature Registry

## Title screen

- Status: Any key, mouse click, tap, or gamepad button starts the opening shot of the [[Cinematic introduction]]. A pulsing "Press anywhere to start your adventure" prompt replaces the Play button.
- Skip flag: `skip_intro` on the TitleScreen root (`res://scenes/titlescreen.gd`) is on by default during development. When it is on, starting dips through black straight into the profile's last walking scene, or the playable [[Treehouse interior]] for a new profile. Profiles that have seen the intro always do this. Turn it off in the Inspector to watch the [[Cinematic introduction]].
- Startup scene: `res://scenes/titlescreen.tscn`. The title layout targets the project's 1280 × 720 viewport.
- Art: The valley follows the supplied treehouse reference, with the original lettering omitted. The title scene frames the top 1536 × 864 pixels of the original valley image for 16:9. The separate medieval wordmark uses pointed gold lettering with a deep pine teal outline. See [[08-art-bible]] and `asset-manifest.json` for palette and provenance.
- [[Title screen ambience]] records the canopy sway, cloud drift, river glints, doorway glow, magic motes, falling leaves, and wordmark gleam.
- The prototype track `WalnutProjectSongProto1.mp3` replaces the earlier looping Ogg track. The title's Music player loops it through `parameters/looping`. Starting carries it into the opening shot and fades it out over the three-second transition.

## Profiles and backpack

- [[Profiles]] records the separate saved playthroughs. The data and saving work with one test profile; there is no profile screen yet.
- [[Backpack]] records the backpack. The panel (B or the button beside Map) shows items, quest items and pages.
- [[Interactions]] records labels, walking over to things, pickups, locks and close-ups. The treehouse has coins, potions, and a key for the door.

## Scene transitions

- [[Scene transitions]] records the shared `SceneFader`, where the intro dips through black or crossfades, and the motion smoothing in the cinematic shots.

## World map

- Status: Press M or the temporary Map (M) button in the treehouse to open a _Shadow Fight 2_ style map over the running scene. Chapter 1 lists five boilerplate levels, and only the treehouse has a scene.
- [[World map]] records the layout, level data, unlock rule, opening behaviour, and open issues.
- Art: The map background is a 1920 × 1080 Seedream 5.0 Flash placeholder: a flat, washed-out, coffee-stained parchment map, mostly Analog, Lascaux, Green Tea, and Meltwater Pulse tones. Rye (headings, OFL from Google Fonts) and Caligo (body and buttons, the project-wide UI default per the UI bible) are the map's fonts. The UI draws from the Lascaux, Bonfire, Daybreak, Planetarium, and Morning Glory Pool palettes, and eight CC BY icons from game-icons.net. See `asset-manifest.json`.

## Player character

- [[Player character placeholder]] records the staged eight-direction idle and walk atlas, camera, and Godot animation resource.
- [[Treehouse player movement]] records the playable character's size, 320-pixel-per-second walk speed, WASD and touch controls, collisions, and wooden footsteps after the intro.
- [[South-facing player sprites]] records the proportion and fabric revision for the south idle and walk loops.

## Treehouse

- [[Treehouse interior]] records the standalone room, furniture layout and collisions, and translucent windowed front wall.

## Cinematic introduction

- [[Cinematic introduction]] records the title sequence through the treehouse handoff after Shot 11. Shot 5 cuts directly to the overcast sky in Shot 7.
- [[Cinematic introduction handoff]] maps user prompts to the implemented shots and records playback, commits, and open work.
- [[Cinematic introduction continuity revision]] records the revised treehouse staging, Player design, Owl encounter, and Play loading behavior.
- [[Cinematic introduction animation frames]] records the drawn coin, packing, reaction, doorway, and Owl poses used during playback.
- [[Cinematic intro room and poses]] records the shared treehouse background, held poses, and dialogue portraits.
- [[Cinematic intro Player redraw]] records the character cels and continuity across Shots 1–5.
