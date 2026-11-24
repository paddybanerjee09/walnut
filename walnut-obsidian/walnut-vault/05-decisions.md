# Project decisions

- [[Cinematic introduction handoff#User direction and resulting changes|Cinematic shot revisions]] records the title image reuse, silent dialogue and sigh, frozen festival, and omission of the descent.
- [[Scene transitions]] — 2026-11-21. Cut directly between connected shots, crossfade within a sequence, and dip through black between places that don't connect on screen.
- [[Cinematic introduction handoff#Where to continue|Cinematic dialogue timing and audio]] records the timing formula, approval trail, and shared audio cues.
- [[World map]] — 2026-11-23. The map opens as a paused overlay so the scene underneath keeps its state. Level data lives in `MapLevel` resources so designers can edit it in the Inspector. The `feature/world-map` branch starts from `feature/scene-transitions`, because the map uses `SceneFader` and the playable treehouse, and `nightly` has neither yet.
- [[World map]] — 2026-11-24. The map uses Rye for headings and IM Fell English for body text for a rustic, steampunk feel. The user approved adding Google Fonts (OFL fonts only) to `asset-sources.yaml`.
