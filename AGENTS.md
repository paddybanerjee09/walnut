# Walnut — AI Development Instructions

## Project
Walnut is a 2D educational RPG built with Godot.

## Before Working
1. Inspect the relevant project files.
2. Read the project memory index if available.
3. Identify dependencies before modifying systems.
4. Explain the implementation plan.

## Coding Standards
- Follow existing GDScript conventions.
- Prefer typed GDScript.
- Reuse existing scenes and systems.
- Avoid unnecessary architectural changes.
- Never overwrite human-created artwork.

## Validation
- Check for GDScript errors.
- Run relevant tests.
- Verify scene and resource references.
- Report any behavior that cannot be tested.

## Documentation
After completing a feature:
- Update the relevant Obsidian notes.
- Update the feature registry.
- Summarize modified files and remaining issues.

## Git
- Use descriptive commits.
- Do not push or merge without approval.
- Never commit secrets.
- Commit early and commit often. Do not commit in large chunks. Commit between features, or even every iteration of a feature.

## Art
- ALWAYS follow the art bible in obsidian when generating art
- Refer to past artwork colour palettes through the feature registry when generating similar assets
- NEVER overwrite assets labeled as human made

## Assets
- Identity Assets: Characters, music, scenes, backgrounds, etc. Will be primarily human generated or acquired from online libraries
- Secondary Assets: Particles, items, UI, etc. Preference towards human made/library assets, but AI generation is allowed for this
- AI Generated Assets: Some identity assets will be temporarily AI generated. Always reference the art bible and past work. Only CODEX has authorization to generate images with the OpenAI models. Use gpt-image-2.6-sunburst for backgorunds and characters, while using gpt-image-2.6-flare for secondary assets that can be generated quickly with few revisions. Use godot shaders and particles for ambient effects. 

## Asset sourcing protocol

All AI agents working on Walnut must follow these rules:

1. Search the local `asset-libraries/` before searching online.
2. Only source assets from providers listed in `asset-sources.yaml`.
3. For sources requiring pack-level approval, only use explicitly approved packs.
4. Verify the individual asset's license before importing.
5. Record the asset's original URL, creator, license, attribution requirements, and intended usage in `asset-manifest.json`.
6. All imported artwork must follow the Walnut Art Bible, including perspective, shape language, palette, and visual consistency.
7. Identity assets may only be placeholders unless explicitly approved.
8. Never download or import assets from unknown sources.
9. Place new assets in staging before promoting them to production.
10. Do not introduce assets with incompatible commercial-use terms.
