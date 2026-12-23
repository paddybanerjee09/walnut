# Project decisions

- [[Cinematic introduction handoff#User direction and resulting changes|Cinematic shot revisions]] records the title image reuse, silent dialogue and sigh, frozen festival, and omission of the descent.
- [[Scene transitions]] — 2026-11-21. Cut directly between connected shots, crossfade within a sequence, and dip through black between places that don't connect on screen.
- [[Cinematic introduction handoff#Where to continue|Cinematic dialogue timing and audio]] records the timing formula, approval trail, and shared audio cues.
- [[World map]] — 2026-11-23. The map opens as a paused overlay so the scene underneath keeps its state. Level data lives in `MapLevel` resources so designers can edit it in the Inspector. The `feature/world-map` branch starts from `feature/scene-transitions`, because the map uses `SceneFader` and the playable treehouse, and `nightly` has neither yet.
- [[World map]] — 2026-11-24. The map uses Rye for headings and IM Fell English for body text for a rustic, steampunk feel. The user approved adding Google Fonts (OFL fonts only) to `asset-sources.yaml`.
- [[Backpack]] — 2026-12-22. One backpack holds puzzle and quest items for the whole story. Coins are items, not a separate currency. Quest items ignore the slot limit so nobody gets stuck.
- [[Profiles]] — 2026-12-22. Each child gets a separate saved profile, like a Minecraft world. Built with one test profile first; the profile screen comes later.
- [[World map]] — 2026-12-06. Caligo is the default UI font project-wide (`gui/theme/custom_font`), following the UI bible. The world map uses it for body text and buttons; Rye stays on `HeadingLabel` titles because Roman, the bible's title font, is not licensed for commercial use. Caligo's license is still unverified.
