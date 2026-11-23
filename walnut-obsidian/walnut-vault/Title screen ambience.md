# Title screen ambience

The title valley in `res://scenes/titlescreen.tscn` animates through shaders and lightweight nodes. No artwork was changed or added. Each region is measured in pixels of `assets/title-screen/valley.png`, so the motion stays registered during the Shot 0 push in the [[Cinematic introduction]].

| Effect | Implementation |
| --- | --- |
| Canopy sway | `scenes/titlescreen_valley.gdshader` warps the crown in a slow gust with a quicker rustle, up to 3 px at the outer edge. The treehouse, deck, and trunk are masked out. |
| Foreground rustle | Green foliage and the purple and red flowers in the lower left shift up to 1.6 px. Masked boxes hold the fences, path rails, trunk, and steps still. |
| Cloud drift | Upper sky clouds drift horizontally, with nearer clouds moving farther for parallax. The band around the canopy and the clouds along the horizon stay fixed. |
| River and falls | Glints and faint ripples travel downstream on the river's cyan pixels. Streaks run down the waterfall. |
| Doorway glow | The dark doorway interior takes a flickering Amber `#FDAF29` light. |
| Magic motes | `scenes/titlescreen_ambience.gd` creates two additive `CPUParticles2D` emitters around the tree and over the valley. Motes twinkle in Butter Yellow, Primrose, Pale Mint, and Orchid. |
| Falling leaves | Up to seven vector leaves fall from the canopy, swaying and tumbling. They use Fern Green, Soft Lime, Moss Green, Lichen, and Marigold fills with a Forest Green outline. |
| Wordmark | `scenes/titlescreen_wordmark.gdshader` floats the title 4 px over 4.2 seconds and sweeps a gleam across the gold faces every 5.5 seconds. The vertex offset leaves Shot 0's slide tween untouched. |

Strengths are exposed as shader uniforms on the Background and Wordmark materials, and as constants in the ambience script.

Verified in Godot 4.7.2 on desktop: the title runs without errors, the effects animate, and they follow the push into the doorway after the player starts. Phone and browser exports remain untested. The shader cost is a full-screen pass with a few noise lookups.
