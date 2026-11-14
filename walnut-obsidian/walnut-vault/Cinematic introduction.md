# Cinematic introduction

The approved storyboard runs from the valley title into Player's treehouse, the festival and its disappearance, the Owl encounter, and a return to the treehouse. Follow [[08-art-bible]] and use the supplied Treehouse, Player, Owl, and dialogue UI references. Keep the cinematic scenes isolated from [[Treehouse interior]].

## Shot 0

Run the project with F5 and click Play to start Shot 0. For standalone preview, open `res://cinematics/intro/shots/shot_00.tscn` and press F6. The scene uses the existing title layout and valley texture. The wordmark and Play slide in opposite directions from 0.2 to 1.2 seconds while the background holds. Both controls clear the frame before the valley pushes to the doorway. The scene emits `finished` at 3 seconds and holds its camera position until Shot 1 is available. The scene fits a 16:9 composition inside the available viewport and scales it uniformly.

Validated the live Play button and doorway framing in Godot 4.7 on desktop with Godot AI MCP. A fixed-step check verified the opening layout, slide order, camera target, and single completion signal at 1280 × 720, 960 × 720, 1560 × 720, and 390 × 844. Native phone and browser exports have yet to be tested. Shot 0 is silent pending cinematic audio, and Shot 1 is pending asset and implementation approvals. Save integration and the final gameplay handoff are pending separate approval.

## Asset review and handoff

`res://cinematics/intro/data/intro_manifest.json` records the scene and asset progress. Shot 0 reuses the title assets. The trial doorway image was superseded when Paddy requested a zoom into the existing valley and is excluded from the project. Keep revisions traceable and stage new assets before production use. Present each new image for explicit approval individually. Request separate permission to implement each shot after all its required generated images have been approved.

Shot 1 opens on the approved full illustration (`01-01`, revision 3), with Player seated at the desk and loose coins within reach. Draw Player, chair, desk, and tabletop coins together throughout the coin-stacking sequence. Use the approved opening and Player reference to align each frame. The backpack is a separate prop.

Frame `01-02` shows Player reaching toward the first coin and is approved and staged. Frame `01-03` shows Player lifting that coin and is pending review. The next planned action is placing it on the tabletop.

### Open production decisions

- The dialogue formula gives 30.25 seconds for Shot 9 and 123.85 seconds for Shot 11 before action and holds. The approved plan keeps the script and timing formula and uses the shorter timings.
- Shot 6's ladder is planned for a side of the treehouse landing outside the title framing.
- Cinematic music, ambience, and sound effects still need sourcing and provenance. The existing Ogg is documented for title-screen use.
