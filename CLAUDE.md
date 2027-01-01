# PARADOX: The 100th Door

First-person psychological mystery in **Godot 4.8, GDScript, Forward+**. Mac first. 100 doors in 5 worlds are planned. World 2 (doors 021-040) is planned in `docs/level_design_world2.md` and is complete: its scene, the way into it, Doors 021-040 and its end card are built.
World 3 (doors 041-060) is planned in `docs/level_design_world3.md` and is complete: its scene, the way into it, Doors 041-060, the lift to rings 2, 3 and 4, and its end card are built.
World 4 (doors 061-080) is planned in `docs/level_design_world4.md` and is complete: its scene, the way into it, saving, replay, the Doors tab, Doors 061-080 and its end card are built.
World 5 (doors 081-100) is planned in `docs/level_design_world5.md` and is complete: its scene, the way into it, saving, replay, the Doors tab, Doors 081-100, the four endings, the final card and the credits are built.
All 100 doors are playable.

Read `docs/story_bible.md` before writing any story, level or dialogue. It holds the ending. Do not contradict it.

## Commands

```sh
godot --headless --path . --import                    # after adding or changing assets
godot --headless res://tests/run_tests.tscn -- world=1   # World 1: rules and a full playthrough (about 9 min)
godot --headless res://tests/run_tests.tscn -- world=1 only=14   # one door, from the flags that lead to it
godot --headless res://tests/run_tests.tscn -- world=2   # World 2 only (Doors 021-040 so far)
godot --headless res://tests/run_tests.tscn -- world=3   # World 3 only (about 12 min; `only=41` for one door)
godot --headless res://tests/run_tests.tscn -- world=4   # World 4 only (about 9 min; `only=61` for one door)
godot --headless res://tests/run_tests.tscn -- world=5   # World 5 only (about 9 min; `only=81` for one door)
godot --headless res://tests/run_tests.tscn -- help     # every door finished by following "Show me the next step" (about 25 min; `only=41`, `from=41`, `talk`, `mess`)
godot --headless res://tests/run_tests.tscn -- shared    # data, save format, menus, keys (seconds)
godot --headless res://tests/run_tests.tscn -- bridge    # replay and the worlds meeting (about 1 min)
godot --headless res://tests/run_tests.tscn              # everything, before a release (about 80 min)
GODOT=godot tests/shoot.sh /tmp/shots corridor,desk   # pictures on Linux, needs xvfb
godot res://tests/shots.tscn -- /tmp/shots corridor   # pictures on a Mac
tools/build_release.sh                                   # the Mac .dmg and Windows Setup.exe, into builds/ (needs NSIS)
godot --path . -s res://tools/store_art.gd               # remake the app icons and the itch.io cover (opens a window)
godot --headless res://tools/build_world_01.tscn      # REBUILDS the World 1 scene, see the warning below
timeout 120 godot --headless res://tools/build_world_02.tscn   # REBUILDS the World 2 scene (ruins.tscn), same warning
timeout 120 godot --headless res://tools/build_world_03.tscn   # REBUILDS the World 3 scene (prison.tscn), same warning
timeout 120 godot --headless res://tools/build_world_04.tscn   # REBUILDS the World 4 scene (timeline.tscn), same warning
timeout 120 godot --headless res://tools/build_world_05.tscn   # REBUILDS the World 5 scene (final.tscn), same warning
```
On a Mac `godot` is usually `/Applications/Godot.app/Contents/MacOS/Godot`.

Releases: presets are in `export_presets.cfg`, the installer in `tools/installer/windows.nsi`, the players' note in `docs/HOW_TO_OPEN.txt`. The version number is in `project.godot`, `export_presets.cfg`, `windows.nsi` and `build_release.sh`; change all four together. Tests, tools and docs are left out of the build; a new kind of data file needs adding to the presets' include filter.

## How it fits together

- `GameState.flags` is the single source of truth. World objects rebuild themselves from flags in `_ready()`, so saving is only flags + items + clues + position.
- Conditions are strings: `"flag:power_on"`, `"item:archive_card"`, joined with commas for "and".
- "Doors" (pause and main menu) replays a finished door. `Replay` (scripts/saving/replay.gd, data/replay.json) starts from the flags set before the door was first opened, keeps the real progress aside, writes no save while it runs, and puts everything back after (evidence found is kept). A new door needs an entry in data/replay.json.
- The endings are played by `ThresholdRoom` (Door 100). Which have been seen is `GameState.endings` (`Endings`, scripts/core/endings.gd), saved per player and kept through replays, never in flags. `world5_complete` marks the game as finished. The final card and credits are `FinalCard`; the credits' text is `data/credits.json`.
- What a new player is told (the intro, the tips in Doors 1 to 3, the stuck reminder, How to play) is in `data/guide.json`, shown by `IntroView`, `Tips` and `Guide` in scripts/ui. What a player has been shown is kept in `profiles.json` (`Profiles.has_seen`), not in the save, so New game does not repeat it. With `SaveManager.player` 0 (tests, tools) nothing is shown.
- "Show me the next step" (H) is `StepHelp` (scripts/ui/step_help.gd). Every room or close-up screen with something to do has a `help_step()` that names only the next single move, worked out from how things stand now, so it still works after mistakes, Undo and Again. A puzzle calls `EventBus.puzzle_failed` when the player fails. The setting is `step_help`. It never chooses an ending in Door 100.
- The Goal line on screen is the current objective's `text` in `data/levels/`. Write it as a plain instruction (at least two words, no question, no answer given away); the `hint` must say more than the goal.
- Systems talk through `EventBus` signals, not to each other.
- Anything usable extends `Interactable` and overrides `use()`. It needs a StaticBody3D with a shape below it.
- Text lives in `data/`, not in scripts: `levels/`, `terminals/`, `clues.json`, `items.json`, `voice_lines.json`.
- Full-screen views extend `Overlay`. Shared colours and widgets are in `UiKit`.
- Puzzle rules go in `scripts/puzzles/` with no drawing code. The view goes in `scripts/ui/`.

## Adding a door

1. Choose the memory of Mara's behind it (story bible), then the puzzle.
2. Add `data/levels/door_XXX.json` with objectives, conditions and hints.
3. Build the room from the pieces in `tools/build_kit.gd` or in the editor.
4. Extend the playthrough in `tests/run_tests.gd` so it walks through the new door.
5. Every puzzle must also be possible with touch (no hover, no keyboard-only steps, big enough targets).
6. Each room must run smoothly on a MacBook Air M4 on the Fast setting (keep lights, shadows and materials light).
7. No two doors in the same world may use the same puzzle.
8. Include the door's own sounds and E.V.A. recordings, made with `tools/asset_gen/audio.py` in the same voice and settings as her other lines (`bf_emma`, `en-gb`, speed 0.82). Add each line to `data/voice_lines.json`, then make just that one: `python3 tools/asset_gen/audio.py eva_xxx`. Setup: `brew install ffmpeg vorbis-tools`, `pip3 install numpy scipy kokoro-onnx`, and the model files in `~/kokoro-models` (outside the project, or set `KOKORO_DIR`). (A line marked `"child": true` in voice_lines.json is made with the child recipe instead.)
9. Give the room its `help_step()` and check it with `-- help only=XXX` (and `mess` to play badly first). `help` walks the door using nothing but the helper.
10. Run the tests and look at pictures of the room before calling it done.

## Rules

- `tools/build_world_02.gd` overwrites `ruins.tscn` in the same way, and `tools/build_world_03.gd` overwrites `prison.tscn`, and `tools/build_world_04.gd` overwrites `timeline.tscn`, and `tools/build_world_05.gd` overwrites `final.tscn`.
- A `MultiMesh` built by a headless builder keeps no positions. Use `scatter()` in `tools/ruin_kit.gd` (`scripts/worlds/scatter.gd`).
- Several people can play on one computer. `Profiles` (scripts/saving/profiles.gd) keeps the list; each player's save is `player_<id>.json` and `SaveManager.player` says whose it is. Settings are shared.
- Any tool or test that loads the game must set `SaveManager.root` to its own folder first: the worlds save by themselves.
- Which world the player is in is worked out from the flags (`Worlds.current()`, list in `data/worlds.json`), never saved. A replay therefore switches world by itself.
- `tools/build_world_01.gd` overwrites `laboratory.tscn`. Once anything in that scene is moved by hand, edit the scene and stop running the builder.
- Yellow is Mara's colour. Nothing else in the world is yellow.
- E.V.A. never lies. She leaves things out.
- One change at a time. Do not refactor working systems while adding a feature.
- If the save format changes, raise `SaveManager.VERSION` and handle old saves in `_upgrade()`.
- Godot rewrites `project.godot` on import and leaves out settings that match its defaults (`default_bus_layout`, `forward_plus`, the 4096 shadow atlas). That is expected, not a lost setting.
- Texture `.import` files use VRAM compression (`compress/mode=2`) on purpose, for 3D. Do not switch them back to lossless.
- New textures: run `tools/fix_imports.sh`, then import again.
