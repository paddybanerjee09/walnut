# Cinematic introduction

The approved storyboard runs from the valley title into Player's treehouse, the festival and its disappearance, the Owl encounter, and a return to the treehouse. Follow [[08-art-bible]] and use the supplied Treehouse, Player, Owl, and dialogue UI references. Keep the cinematic scenes isolated from [[Treehouse interior]].

See [[Cinematic introduction continuity revision]] for staging and [[Cinematic introduction animation frames]] for the current motion and poses. [[Cinematic introduction handoff]] preserves the original production and approval history.

## Shot 0

Run the project with F5 and press any key, click, or tap to start Shot 0. For standalone preview, open `res://cinematics/intro/shots/shot_00.tscn` and press F6. The scene uses the existing title layout and valley texture. The wordmark and start prompt slide in opposite directions from 0.2 to 1.2 seconds while the background holds. Both clear the frame before the valley pushes to the doorway. At 3 seconds the intro dips through black into the approved Shot 1. See [[Scene transitions]]. In a standalone preview Shot 0 holds its final framing.

Starting resumes the title music at its current playback position and fades it out over the three-second transition. The standalone Shot 0 preview is silent.

Validated the original Play button and doorway framing in Godot 4.7 on desktop with Godot AI MCP. A fixed-step check verified the opening layout, slide order, camera target, and single completion signal at 1280 × 720, 960 × 720, 1560 × 720, and 390 × 844. Native phone and browser exports have yet to be tested. Persistent save completion and existing-save bypass remain pending.

## Shot 1

Open `res://cinematics/intro/shots/shot_01.tscn` and press F6 to review the six-second shot. It opens on Player already seated with loose coins on the desk, then shows the reach, lift, placement, buildup, final nudge, and withdrawal. Player, chair, desk, and coins share each illustration. The backpack sits on the floor as a separate prop. Distant festival chatter runs under the shot and soft coin contacts coincide with placement, buildup, and the final adjustment.

The user approved the opening, reach, and lift. The user-authorized reviewer approved the remaining frames and backpack after size and count revisions to the coins. The user then approved the complete shot. When sequencing later shots, carry the festival ambience through Shot 3 and stop it on the first frame of Shot 4.

## Shot 2

The approved shot lasts 3.5 seconds and follows Shot 1 from the title. Player pauses, glances at the left-wall window, holds the silent sigh from 1.4 to 2.6 seconds, and turns back to the loose coin. The desk sits in the front-right corner and the bed sits below its own window, separated from the wall trim. Festival ambience continues across the cut. For a standalone preview, open `res://cinematics/intro/shots/shot_02.tscn` and press F6.

Dialogue is text only, shown in the dialogue boxes defined by the production specification. Play vocal reactions such as Shot 2's sigh through character animation. The festival and other environmental sounds may accompany the action.

## Shot 3

The approved festival shot follows Shot 2 from the title. From inside the left-wall window, look down over a built-out village with dancers, vendors, and visitors. Hold the view for one second, pan gently for two, and hold for one more. Festival ambience continues across the cut. The illustration establishes the layout for Shot 5, where the same villagers freeze in place and look slightly grey. For standalone playback, open `res://cinematics/intro/shots/shot_03.tscn` and press F6.

The dance circle and ribbon carriers cycle through three poses while the window, village, and market stalls stay aligned. The reviewer approved both added poses.

## Shot 4

The approved four-second shot follows the festival. The music and crowd bed cut at the transition. The seven coins tip and settle by 0.6 seconds with three short taps. Player freezes, then looks toward the left-wall window in silence. Open `res://cinematics/intro/shots/shot_04.tscn` and press F6 for standalone playback.

## Shot 5

The approved eleven-second shot follows Shot 4 from the title. Player rises from the desk, crosses to the left window, and sees the village from 4.0 to 7.5 seconds. The villagers hold still with slightly desaturated colors as the handheld ribbons flutter. Player then turns and exits through the rear door. Creaking floorboards and the door accompany the walk. Open `res://cinematics/intro/shots/shot_05.tscn` and press F6 for standalone playback.

Player's walks use five illustrated poses. The additional approach pose at 9.22 seconds shows Player facing the closed door. Footsteps are cued with the illustrated footfalls, including the step across the threshold. The hood matches the preceding shot's olive color across the rise, window reaction, and walking frames. The open-door poses use the original-size brass knob on the viewer-left flat face.

## Shot 7

The approved shot follows Shot 5 from the title. The cut skips the former descent and opens on the overcast sky for 2.5 seconds. The supplied `ominoustonalambience.wav` starts on the first frame and fades up during the sky pan. Three more 2.5-second beats show the withered crops, push in on the broken glass, and pan to Player’s worried face. The beats ease in and out and dissolve into each other, and the shot dips through black into the village. Open `res://cinematics/intro/shots/shot_07.tscn` and press F6 for standalone playback.

## Shots 8–11

The village entrance shows the same motionless statues in Shots 8A and 8C. Player advances in two illustrated poses, and Owl lands behind Player after the distant hoot and wing sounds. The ominous track continues uninterrupted from Shot 7 through the encounter and fades under Owl’s close-up in Shot 10.

In Shots 9 and 11 the shared RPG dialogue panel shows speaker names and portraits, without voice audio. A press reveals the current line, then a second press advances it. The original text and auto-advance timing give about 30 seconds and 124 seconds of dialogue respectively. Shot 11 opens with packing, returns to the room with Player facing Owl, and ends on a two-second reaction and one-second fade into the existing treehouse gameplay scene.

## Treehouse continuity

Use [[Treehouse interior]], the original treehouse reference, and the approved cinematic frames together when setting each camera. In the original room view, the bed sits at the back-right with its arched window on the rear wall. The door is on the left end of that wall. The desk sits at the front-right with its long edge parallel to the front and rear walls, and the chair faces it from the bed side. The front wall has its own arched window opposite the door. The left-wall window used for the festival view is a separate opening. Show both the bed window and the festival window when the camera includes both walls. Keep the backpack on the floor beside the chair and carry the same coin positions and stack heights through angle changes.

## Asset review and handoff

See [[Cinematic introduction handoff]] for the prompt history, shot changes, validation, and remaining work.

`res://cinematics/intro/data/intro_manifest.json` records scene and asset progress. Shot 0 reuses the title assets. The earlier trial doorway image was superseded by the title valley zoom. Paddy delegated frame and shot approvals for Shots 8–11 to the reviewing agent.

### Dialogue duration

- The dialogue formula gives 30.25 seconds for Shot 9 and 123.85 seconds for Shot 11 before action and holds. The approved plan keeps the script and timing formula and uses the shorter timings.
