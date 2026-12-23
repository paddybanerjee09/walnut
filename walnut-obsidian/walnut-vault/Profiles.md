# Profiles

A profile is one child's separate playthrough, with its own [[Backpack]] and progress. Nothing is shared between profiles. `GLOSSARY.md` at the repo root defines the terms.

There is no profile screen yet. The game always opens one test profile, `test`, with the password `walnut123`.

## Code

- `Profile` (`res://scenes/profiles/profile.gd`) holds one profile's data. Change it through its methods, such as `add_item()` or `mark_collected()`, so it saves.
- `Profiles` (`res://scenes/profiles/profile_store.gd`) is the autoload that lists, creates, opens and saves profiles. `Profiles.current` is the one being played.

## Saved data

Each profile is a JSON file at `user://profiles/<id>.json`.

| Section | Contents |
| --- | --- |
| `version` | Layout version, currently 1. Raise it when the layout changes and upgrade old files in `Profile.from_dict()`. |
| `identity` | `id`, `nickname`, `picture`, `password` |
| `backpack` | Item id to count, in the order the items were first picked up |
| `world` | `collected` pickup ids, `put_down` items with their scene and position, `unlocked` locks |
| `progress` | `completed_levels`, `last_scene`, `intro_seen` |

## Behaviour

- **Saving:** a changed profile saves at the end of the frame, and again on exit if anything is left. Each save is read back before it replaces the old one, because a full disk reports no error.
- **Failed saves:** the changes stay in memory and are tried again on the next change, on switching profiles and on exit. Switching is refused until they are saved. If nothing can be written at the first launch, the game plays on without a file.
- **Damaged saves:** each save keeps the one before it as `.bak`, which loads if the latest is damaged. The next save then renames the damaged file with `.unreadable-<time>` and leaves the good `.bak` alone. If neither can be read, both are renamed with `.unreadable-<time>` and the test profile starts fresh.
- **Resuming:** the title continues in `last_scene`, at that scene's normal entrance. Any scene containing the player records itself as `last_scene`.
- **Intro:** a profile sees the intro once. `skip_intro` on the title screen is on during development and skips it for everyone. To see the intro again, turn that off and delete the profile's file and its `.bak`.
- **Password:** it keeps siblings out of each other's games and is not real security. An empty password means no lock.

## Before the profile screen ships

- Hash passwords. They are stored as plain text while there is only the test one.
- Ask for a nickname, not a real name. Everything stays on the device.
- Allow up to six profiles, and require a hold and a confirmation to delete one.

## Tests

`godot --headless --path . --script res://tests/profile_test.gd`

Validated in Godot 4.7.2 on 2026-12-22 without a display: the tests, a title to treehouse to map run repeated after a restart, and the intro's handoff to the treehouse. Phones, tablets and browser exports remain untested.
