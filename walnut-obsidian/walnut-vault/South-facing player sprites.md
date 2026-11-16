# South-facing player sprites

The playable atlas in [[Player character placeholder]] uses one 256 × 256 cell size and a shared 0.5× display scale. The original south source plate had a fuller hood and cape and a taller walk silhouette than its southeast and southwest neighbors.

All twelve south-facing frames were reworked from the original art. The hood and cape proportions bring the silhouette closer to the diagonal views. The paint-over redraws the folds along the hood opening and cape while retaining the face, costume details, and stride poses.

| South loop | Original average silhouette | Revised average silhouette |
| --- | ---: | ---: |
| Idle | 128.5 × 191.25 px | 109.5 × 190.75 px |
| Walk | 125 × 195.375 px | 109.75 × 186.875 px |

The silhouette measurements count pixels at or above 50% opacity. The twelve boot contact rows match their original frames. The other seven rows are pixel-identical to the previous atlas. The revisions are recorded in `asset-manifest.json`.

Desktop Godot playback verified walking and returning to idle in all eight directions, with four idle and eight walk frames per direction. Touch devices and browser exports were outside this check.
