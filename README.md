# PARADOX: The 100th Door

## [▶ Walk through the doors](https://sirisaritharani-droid.github.io/paradox-the-100th-door/)
## [⬇ Download free on itch.io](https://siri-games.itch.io/paradox-the-100th-door)

For Mac and Windows.

> There are 100 doors. You have already opened 99. Do not open the last one.

A first-person psychological mystery puzzle game. You wake in a dark laboratory with no memory of your name, and the only way on is through the next door.

![A long laboratory corridor with Door 002 lit in green](docs/screenshots/door-002-corridor.jpg)

| Door 006 | Door 010 |
|---|---|
| ![A lamp throwing shadow shapes onto a screen](docs/screenshots/door-006-shadows.jpg) | ![A doll's house on a table, inside a room laid out like it](docs/screenshots/door-010-dollhouse.jpg) |

> [!WARNING]
> **Spoilers.** This README gives nothing important away, but the rest of the repository does. The design documents in [`docs/`](docs/), the text in [`data/`](data/) and the tests reveal the story and every puzzle solution. If you want to play, play first.

## Tech stack

- **Godot 4.8** with the Forward+ renderer
- **GDScript** for the game, the tools and the tests
- **JSON** for doors, dialogue and puzzle data
- **Python** for generating textures and audio

## Features

- 100 doors across five worlds, each world with its own look
- Puzzles of many kinds, with no two alike within a world
- **Show me the next step**: a helper that lights up the next single move when you are stuck. It never does the move for you, and there is no skip button.
- A **Doors** map to replay any finished door without touching your real progress
- **Player profiles**, so several people can share one computer, each with their own save
- A short intro and in-game tips for new players, plus a journal with hints
- Autosave, and a Fast graphics setting for lighter machines

## How the project is organised

```
assets/     fonts, textures, materials, audio
data/       doors, dialogue, clues and puzzle setups (JSON)
scenes/     menus, the player and one scene per world
scripts/    core, puzzles, interaction, ui, saving, narrative, worlds
site/       the website, published with GitHub Pages
tests/      headless test suites and a screenshot tool
tools/      world builders, asset generators, release script
docs/       story bible and level design (spoilers)
```

**Autoloads** hold the shared systems, which talk through signals on `EventBus` instead of calling each other:

| Autoload | Job |
|---|---|
| `EventBus` | Signals between systems |
| `GameState` | The flags that are the single source of truth |
| `LevelManager` | Loads the door data, tracks the current objective |
| `Inventory`, `Journal` | Items carried, clues found |
| `SaveManager`, `Replay` | Saving, and replaying a finished door |
| `SceneManager`, `Settings`, `Audio`, `Narrative` | Scene changes, options, sound, voice lines |

**Data-driven doors.** Each door has a file, `data/levels/door_XXX.json`, listing its objectives, the condition that completes each one (such as `flag:power_on` or `item:archive_card`) and a hint. World objects rebuild themselves from `GameState.flags`, so a save is just flags, items, clues and position.

**Puzzle rules are kept apart from drawing.** Rules live in `scripts/puzzles/` with no rendering code; the views are in `scripts/ui/`.

**Tests.** The suites in [`tests/suites/`](tests/suites/) run headless. They cover puzzle rules, save format and menus, play through each world, check replay across worlds, and finish doors using only the "Show me the next step" helper.

## Run it from source

1. Download [Godot 4.8](https://godotengine.org/download) (the standard version, not .NET).
2. Clone this repository.
3. Open Godot, choose **Import**, select `project.godot`, and press the play button.

| Key | Action |
|---|---|
| W A S D, mouse | Move, look |
| E | Use or pick up |
| J / I | Journal and hints / inventory |
| H | Show me the next step |
| F | Flashlight |
| Shift / Ctrl or C | Run / crouch |
| Esc | Pause |

## Run the tests

On a Mac, `godot` is usually `/Applications/Godot.app/Contents/MacOS/Godot`. Import once first.

```sh
godot --headless --path . --import

godot --headless res://tests/run_tests.tscn -- shared    # data, saves, menus, keys (under a minute)
godot --headless res://tests/run_tests.tscn -- world=1   # play through one world, 1 to 5 (about 10 min each)
godot --headless res://tests/run_tests.tscn -- bridge    # replay and moving between worlds (about 1 min)
godot --headless res://tests/run_tests.tscn -- help      # finish every door by following the helper (about 25 min)
godot --headless res://tests/run_tests.tscn              # everything (about 80 min)
```

## How it was made

This game was built with [Claude Code](https://claude.com/claude-code).

- **My part:** I came up with the idea, decided the features and changes (the replay map, player profiles, simpler puzzles, the "Show me the next step" helper with no skipping, and the new-player intro), play-tested the game and reported problems, and released it on itch.io.
- **Claude Code's part:** it wrote the code, the content and the assets.

[`CLAUDE.md`](CLAUDE.md) holds the project instructions Claude Code worked from.

## License

The code is under the [MIT License](LICENSE). The story, art, audio and other game content are **not** covered by it. Fonts and third-party work keep their own licenses. Details are in [ASSET_LICENSES.md](ASSET_LICENSES.md).
