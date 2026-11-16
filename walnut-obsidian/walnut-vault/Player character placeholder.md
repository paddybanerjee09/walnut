# Player character placeholder

The staged player character uses the approved hooded adventurer design and the elevated three-quarter gameplay camera described in [[08-art-bible]]. The generation brief targeted a 40° downward view and the Morning Glory Pool, Daybreak, and In Memoriam palettes.

The atlas at `assets/staging/player/main-character-spritesheet.png` is a transparent 3072 × 2048 PNG. Each frame occupies a 256 × 256 cell. The nominal idle silhouette is 192 px tall for display at 96 px. The frame placement lines up the hood center horizontally and the bottom of the boots near y = 225.

Rows from top to bottom are S, SW, W, NW, N, NE, E, and SE. Columns 1–4 are idle in playback order. Columns 5–12 are walk in playback order.

The adjacent `main-character-frames.tres` can be loaded into an `AnimatedSprite2D`. It contains the loops `idle_<direction>` at 4 FPS and `walk_<direction>` at 10 FPS, with lowercase compass abbreviations.

The placeholder atlas is now used by the playable treehouse character. See [[Treehouse player movement]] for controls and animation behavior. The generation prompts and source plate identifiers are in `asset-manifest.json`.

[[South-facing player sprites]] records the revision to the four south idle frames and eight south walk frames.
