> [!WARNING]
> **SPOILERS.** This design document gives away the story and the puzzle solutions of PARADOX: The 100th Door. If you want to play the game, play it first.

# Level design: World 2, Doors 021 to 040 (The Lost Civilization)

The plan, with an "as built" note under each finished door. Read `story_bible.md` first. Nothing here may contradict it, and every clue below points at it without saying it aloud. The rules from `level_design.md` still hold (one memory per door, E.V.A. never lies, yellow is Mara's, scary rooms never fail the player). This file only adds what is new for World 2.

## What World 2 is for

The bible says: **the ancient symbols are Mara's childhood drawings, grown into a world.** So the ruins are not old. They are a child's crayon pictures, made big and made of stone by the machine. Walking up through them, the player slowly sees that.

- **Where it is planted.** The carvings repeat the made-up letters from Door 009. Every pillar has two small handprints at child height. Stone edges have a waxy shine. Walls have a faint paper grain. The higher the player climbs, the more the stone looks like paper and crayon.
- **Where it pays off.** Door 040. After the Guardian, the Archive turns back into what it always was, and the player sees it plainly. It cannot be walked past.
- **Not revealed here** (save for later worlds): the Administrator and the password (World 3), that the Stranger and the child are the same person (World 4, only a glimpse of the yellow coat in Door 037), what Door 100 costs (World 5, only one echo of it in Door 028).
- **The player is still Voss.** Nobody says so. E.V.A. says "you always" at most once in the whole world (Door 028).

## Rules for this batch

- **Simple.** Every puzzle takes 2 to 5 minutes and is understood the moment it is on screen. The goal is always a picture, never a sentence. **No reading and no decoding.** The carved symbols are scenery and story. No puzzle ever asks the player to work out what a symbol says.
- **Door 040 is the one harder room**, about 6 to 10 minutes, in three stages of one rule.
- **A mix of rooms.** Ten puzzle rooms (022, 023, 026, 028, 030, 032, 034, 035, 038, 040), six short story rooms (021, 025, 029, 033, 036, 039) and four scary rooms (024, 027, 031, 037).
- **No puzzle copies a World 1 puzzle or another World 2 puzzle.** The table "Puzzle kinds" below lists all 20 kinds side by side.
- **Touch.** Every puzzle is taps on big targets (crosshair use presses in the room, or big buttons in an overlay). Nothing needs a drag, a hover, a keyboard step, a quick reaction or standing on an exact spot. Scary rooms only need walking forward.
- **Scary rooms never fail or hurt.** The worst outcome is that the moment plays again. A Settings switch, **Calm scares** (off by default), turns every sting into a soft sound and removes the one jump-cut.
- **Yellow** appears only as Mara's: her crayon line, her coat, a stub of her crayon, her handprint. The ruins use slate grey, blue-grey, moss green, brick red-brown and pale marble. **Fire here is cold white-blue "moon fire", never orange or yellow.** The test suite checks this (see "Tests").
- **Unlocking** follows the old pattern: `door_0XX_open` lights the arch's eye, using the arch sets `door_0XX_entered`, and each door's `complete` flag is the next door's `door_0XX_open`. Door 040's `complete` flag is `door_041_open`, which World 3 picks up.
- **Hints.** Every door has three objectives (open it, do the thing, leave) with a short and a long journal hint each, as in World 1.
- **Sounds and voice.** Each door has its own sounds and one E.V.A. line (same voice and settings as always: `bf_emma`, `en-gb`, speed 0.82), made one at a time with `tools/asset_gen/audio.py`.

## At a glance

| Door | Title | Kind | Memory (Mara) | Puzzle kind | Time |
|---|---|---|---|---|---|
| 021 | The First Drawing | Story | Age 4. Her first crayon sun, on the study wall | None: take the clay sun, set it in the gate | 1-2 min |
| 022 | Goodnight Lamps | Puzzle | Bedtime: one lamp for each toy, tucked in | Toggle grid (tap a lamp, its neighbours flip) | 2-3 min |
| 023 | The Stone Gate | Puzzle | A cushion fort. "Move the big one, Daddy" | Sliding blocks | 3-4 min |
| 024 | The Watchers | **Scary** | Eyes she drew to keep monsters off. They began to look back | Statues turn when unseen | 2-3 min |
| 025 | Paper Boats | Story | Rain in the gutter, a boat, a long walk | None: launch the boat and follow it | 1-2 min |
| 026 | The Broken Mural | Puzzle | She tore her best drawing. He mended it overnight | Jigsaw | 2-3 min |
| 027 | The Black Gallery | **Scary** | The night walk to his study, following her yellow arrows | None: follow the line in the dark | 2 min |
| 028 | The Ferryman | Puzzle | The bedtime story with the rabbit, the fox and the lettuce | River crossing with rules | 2-3 min |
| 029 | Shoulders | Story | Lost at the fair. He lifted her up | None: walk through the crowd, be lifted | 1-2 min |
| 030 | The Rolling Stone | Puzzle | Racing pebbles down the park hill | Place ramps, then let the stone run | 3-4 min |
| 031 | The Narrowing | **Scary** | The nightmare where the room shrinks | None: keep walking as the walls close | 2 min |
| 032 | The Seesaw | Puzzle | The playground seesaw. He always sat nearer the middle | Weighing: find the heavy stone | 3 min |
| 033 | The Night Garden | Story | Flowers picked for him from the roof garden | None: put the last flower in the vase | 1-2 min |
| 034 | One Line | Puzzle | The kitchen table game: draw the house without lifting the crayon | One-stroke tracing | 2-3 min |
| 035 | The Rings | Puzzle | Her stacking-ring toy, age three | Tower of rings (three poles) | 3-4 min |
| 036 | Crayons | Story | Her crayon box. The yellow one worn to a stub | None: take the stub | 1-2 min |
| 037 | Where Are You | **Scary** | Calling for him across the empty hall | None: walk toward the voice | 2-3 min |
| 038 | Two Walls | Puzzle | Her picture hung beside the real thing | Spot the differences (4) | 2-3 min |
| 039 | Pinned | Story | He pinned every drawing up. The last one, "so you won't forget" | None: pin the last drawing | 1-2 min |
| 040 | The Guardian of the Archive | Final challenge | The tall man she drew to keep her pictures safe | Beam and sliding mirrors, three stages | 6-10 min |

Mara is between three and seven. As in World 1 the ages drift, they are not a timeline. A full run of World 2 is about 65 to 75 minutes of play.

---

## The world as one scene

World 2 is **its own scene**: `scenes/worlds/world_02_ruins/ruins.tscn`, root script `scripts/worlds/world_02.gd`, built by `tools/build_world_02.gd` (with `tools/build_world_02.tscn`). It is not a corridor.

**Shape: a hill climbed in four terraces.** Each terrace is a round open court about 32 m across, under a huge pale moon and a sky of white crayon-dot stars. Five arches in each court's outer wall are the five doors. Stairs lead from one terrace up to the next. You can see the summit and the Archive from the first step, and the whole world is one view.

| Terrace | Doors | Look | What the stone does |
|---|---|---|---|
| I. The Outer Court | 021-025 | Slate and moss. Carvings are wobbly lines | Looks old, but the lines wobble like a child's |
| II. The River Terrace | 026-030 | Channels of black still water, brick-coloured walls | Water has a wax shine. Murals show tape marks |
| III. The Moving Halls | 031-035 | Pale marble, wide slabs, sliding walls | Stone folds like paper. Edges are torn, not cut |
| IV. The Archive | 036-040 | Shelves of rolled sheets, tall lamps | Paper grain everywhere. Pillars are rolled paper |

**Rooms.** Behind each arch a short bent stair goes down into the hill to that door's room. The rooms sit under the court in a pinwheel so none overlap, and the bend means the player never sees a room before entering it. Rooms are built in groups, like World 1's (`Room021_...`). Door 040's hall is bigger and sits under the summit.

**Gating.** The stairs between terraces are blocked by a stone slab that slides open when the last door of that terrace is done (`door_026_open`, `door_031_open`, `door_036_open`). The arch lamps stay dark until their `door_0XX_open` flag.

**Light and speed (MacBook Air M4, Fast setting).**
- One moon `DirectionalLight3D` with shadows **off** on Fast, so the courts cost almost nothing. Fake soft shadow shapes (dark transparent quads) go under pillars and statues.
- At most two real lights in any room. Everything else is emissive material, light shafts made of unlit transparent meshes, and dim ambient.
- Each terrace and each room is a group. Only the current terrace and the room being entered are `visible`. The arch triggers swap them.
- Budget: under 400 nodes in a room, under 1,500 in a court, under 12,000 for the whole scene (World 1's lab is about 5,900). A test counts real lights per room and nodes per group.
- New textures: slate, moss, brick, marble, wax shine, paper grain, crayon scribble. Run `tools/fix_imports.sh`, then import again (VRAM compression stays on).
- The builder rule is the same as World 1's. Once anything in `ruins.tscn` is moved by hand, edit the scene and stop running the builder. Until then, the builder is the way to change it.

**Kit.** New pieces (pillar, arch, stair, carved relief, rubble, rolled-paper shelf, moon-fire lamp, water channel) go in a new `tools/ruin_kit.gd`. `tools/build_kit.gd` is not changed, so World 1's builder cannot break.

**Scripts, shared where it counts.** World 2 gets its own `world_02.gd`. It copies the few things `world_01.gd` does. We do **not** refactor `world_01.gd` to share code. That can be done after World 5.

---

## Getting there from the World 1 end card

1. After Door 020's record, the end card appears as today. Its last line now depends on the data: if `data/worlds.json` lists World 2, the card says **"World 2: The Lost Civilization"** and shows a big **"Go on"** button above "Back to the menu". Otherwise it still says "World 2 is coming". The "N doors left" line uses the level files, so it drops from 80 to 60 on its own.
2. Pressing "Go on" sets `world2_started`, fades to black over about a second, shows no text, then loads the ruins scene. It autosaves at the arrival spot, so the first save of World 2 is already in World 2.
3. E.V.A.'s arrival line plays in the dark: *"The signal is different here. Stay near the light."* The player stands on a landing at the foot of terrace I. The moon is up. Door 021's arch is straight ahead, lamp lit. The first objective is "Walk to the first arch".
4. **The way back is closed.** The story only goes forward. Any finished door in either world is reachable through **Doors**.
5. **If the player quits at the card**, "Continue" from the menu goes straight back to the card. The rule is derived from flags: `world1_complete` is set and `world2_started` is not, so show the end card. The same rule at the end of World 2 (`world2_complete` without `world3_started`) shows the World 2 card.
6. **Old saves** that stopped in the Door 020 core with `world1_complete` already set behave the same way. No old save breaks.

`data/worlds.json` (new) is the single list of worlds: id, title, scene path, door range, `entry_flag` (none for World 1), `done_flag`, and `card_title`. `GameRoot` picks its world from that file by looking at the flags. It does not hard-code a scene. That is the one change to shared code in `scripts/core/game_root.gd`, plus a small `change_world()` with the fade.

---

## Saving, replay and Doors across both worlds

**Which world am I in?** Always derived from flags: the highest world whose `entry_flag` is set. So:
- **Saving needs no format change** and `SaveManager.VERSION` stays at 1. A save is still flags, items, clues, play time and position. Position means "where in the current world's scene". If we ever add a save field, that is when `VERSION` goes up and `_upgrade()` gets a case. This plan does not need one.
- **Autosave.** World 2 does not keep a hand-written list of flags (World 1's `AUTOSAVE_FLAGS` is easy to forget). `world_02.gd` autosaves whenever a flag named in any World 2 level's objectives or its `complete` flag is set. Data-driven, so a new door can't miss it. World 1 keeps its list, untouched.
- **Play time** keeps adding up over both worlds. The card shows total time, and the World 2 card also shows "This world".

**Evidence.** Each clue in `data/clues.json` gets a `"world"` field (default 1, so nothing in World 1 changes). The journal groups clues by world. The cards say "Evidence 11 of 11" for the world just finished (World 1's number stays what it was), and the all-evidence ending (D) still counts every world.

**Replay (the "Play a door again" system) across worlds.**
- `data/replay.json` entries gain `"world"` (default 1). World 2 entries have `entry`, `items`, and a landing spot instead of the corridor's `z` and `side`: `"at": [x, y, z]`, `"yaw": degrees`, which is the foot of that door's arch.
- A replay still starts from the flags set before the door was first opened. Because the world is derived from flags, **a World 1 door replayed from a World 2 save loads World 1, and Back to my game loads World 2 again.** The world swap comes free with the scene reload `Replay` already does. Show a short fade for it.
- Nothing is written to the save during a replay, and evidence found during one is kept, exactly as now. `Replay.finish_delay` and `Replay.leave` already skip the end cards, so replaying Door 020 or Door 040 never shows a card or starts the next world.
- Real progress is kept aside in `Replay._backup`. A save is never written while it runs, so quitting mid-replay loses nothing.
- A new door needs an entry in `data/replay.json` (as today). The test that checks every level file has one and that entries are in order is extended to 021-040.

**The Doors screen.** `DoorsPanel` gets two big touch tabs at the top: **World 1** and **World 2**. The World 2 tab always shows; its doors stay locked until the player has gone on to World 2. Each tab is the same tile grid (5 by 4 tiles of 210 by 132 px, so 20 doors fit with no scrolling). Finished doors are replayable, others stay locked, as today. The pause menu and the main menu already have a Doors button. The HUD label "Replaying Door NNN" is unchanged.

---

## Tests: one per world

The full test takes about 20 minutes, mostly World 1's playthrough and the replay tests. Building World 2 must not pay for that. **Step 0 of the build is to split the tests, with no change in behaviour.**

**Layout**

| File | Holds |
|---|---|
| `tests/run_tests.gd` | Thin runner. Reads `world=` and `only=`, runs the chosen suites, prints per-suite totals. `RUN_LIMIT` is per suite |
| `tests/lib/test_base.gd` | The helpers: `check`, `walk`, `use`, `_until`, `_frames`, `_start`, `_quick`, `_progress_at` |
| `tests/suites/shared.gd` | Menus, keys, settings, the save format, audio files exist, data lint, yellow lint, replay data order across all worlds |
| `tests/suites/world_01.gd` | Today's World 1 playthrough, `_test_route`, `_door_001` to `_door_020` |
| `tests/suites/world_02.gd` | The World 2 playthrough, one `_door_0XX` each, and the puzzle rule tests |
| `tests/suites/bridge.gd` | Card to arrival, save and load on both sides of it, replay across worlds, the Doors tabs, and one World 2 door replayed |

**Commands** (the old `only=14` still works, and `only=27` is understood to mean World 2)

```sh
godot --headless res://tests/run_tests.tscn -- world=2            # World 2 only (target 8-10 min)
godot --headless res://tests/run_tests.tscn -- world=2 only=27    # one World 2 door from its own flags (about a minute)
godot --headless res://tests/run_tests.tscn -- world=1            # World 1 only (what is left of today's 20 min)
godot --headless res://tests/run_tests.tscn -- shared             # the quick shared checks (target 2 min)
godot --headless res://tests/run_tests.tscn -- bridge             # worlds meet (target 3-5 min)
godot --headless res://tests/run_tests.tscn                       # everything, before a release
```

**How it works while building World 2.** Each World 2 door starts from the canned flag set `_progress_at(N)`. The World 2 test never walks World 1. Per door the test does: open the arch, check the objective list and hints exist, play the puzzle by its rules (the shortest answer comes from the puzzle script's own `par()` or `solution()`, as in Door 020), check the exit flag, the save, the replay entry, and where the crosshair finds each use point. Scary rooms check that the "caught" case resets and that the exit still works.

**The rule for the build.** Building a World 2 door runs `world=2 only=N`. A chapter's last door runs `world=2`. Anything that touches shared code (`player.gd`, `game_root.gd`, `replay.gd`, `doors_panel.gd`, `ending.gd`, the journal) also runs `shared` and `bridge`. `world=1` runs once after the shared-code steps, to prove World 1 is untouched. The full run is for before a release.

**New automatic checks (in `shared`).**
- **Yellow lint.** Every material hue in the World 2 scene is checked. Yellow is allowed only on nodes in the group `mara_yellow`.
- **Light and size budget.** Real lights per room (2 at most) and nodes per room and per court.
- **Voice lines.** Every `eva_0XX` line in `data/voice_lines.json` has an `.ogg`.
- **World 1 stays the same.** `world_01.gd` and `laboratory.tscn` must not change in the World 2 commits. (A simple check that their files are untouched by the build, or the `world=1` run.)

**Split first.** Step 0 moves tests only. The sum of passes across the new suites must equal today's 1663 (plus any new shared checks). Measure and note each suite's time, and set `RUN_LIMIT` from it.

---

## Look and sound

- **Palette.** Slate and blue-grey stone, moss green, brick red-brown, pale marble, white-blue moon fire, white stars. A single **yellow crayon line** is Mara's: it appears in the memory (a trail in 027, a handprint in 036, the sun in 021), nowhere else. Whatever is yellow glows a little, so it reads in the dark.
- **Symbols.** About a dozen carved shapes: sun with legs, rabbit, house, door, boat, eye, flower, tall man with a lamp for a head, spiral, stars. Several come from Door 009's alphabet. They return on lintels, floors, pillars and in every puzzle's picture. They never say anything.
- **Ambient loops.** Wind over stone (terrace I), still water and distant drips (II), slow stone shifting (III), a deep paper-and-air hush (IV). Each room has its own quiet bed. Made with `tools/asset_gen/audio.py`.
- **Every door's sounds** are named in its entry below. They are new files, not reused World 1 sounds.

---

## Door by door

### Door 021: The First Drawing (story, 1-2 min)
- **Memory.** Mara, four. Her first crayon picture, a sun with legs, drawn on the study wall. Nobody shouted.
- **Room.** The arrival landing and a bare gate. A clay sun sits in a child's-height niche. A yellow crayon sun with legs is scratched on the gate, the only yellow in the court.
- **Do.** Take the clay sun, set it in the gate's round hollow. The gate opens, and the first arch's eye lights.
- **Journal.** "Walk to the first arch." "Take the clay sun." "Set it in the gate."
- **E.V.A.** "The signal is different here. Stay near the light." *Leaves out:* that it is Mara's signal.
- **Sounds.** Wind on stone, clay lifted from a niche, a soft stone grind.
- **Clue.** `evidence_first_sun` (the crayon sun, found low on the gate, "age 4"). Shows how a kid's sun grew into an arch.

### Door 021 as built
- The gate is a stone in the first arch, in the court wall. The clay sun is on a stand beside it, and the "age 4" scratch is low on the left post, so it can still be read after the gate has gone down.
- Coming within a few steps of the arch counts as "Walk to the first arch" (`door_021_entered`). Behind the gate is only a shallow alcove.
- The planned E.V.A. line for 021 is the arrival line, which already plays. `eva_021` is a new line, as the gate opens: "That was the first one."
- Scripts `sun_gate.gd`, `sun_niche.gd`. Sounds `clay_lift`, `gate_grind`; the wind is the court's.

### Door 022: Goodnight Lamps (puzzle, 2-3 min)
- **Memory.** Bedtime. She gave each of nine toys a lamp and tucked them in one by one. When one woke, the ones beside it stirred too.
- **Room.** A small court with nine moon-fire lamps in a 3 by 3 floor grid, each a large stone brazier you can tap. The toy carved at each lamp's foot is just decoration.
- **Puzzle: toggle grid.** Tapping a lamp flips it and the four lamps beside it (up, down, left, right). The goal is picture-only: a carved panel shows all nine lit. The start is chosen so that the shortest answer is 5 taps. Each lamp needs pressing at most once, which the long hint says.
- **Rules.** `lamp_grid.gd` (grid, `press(i)`, `solved()`, `par()`), data in `data/lamp_grid.json`. A search proves the layout is solvable and gives the par, as `JugsPuzzle.par()` does.
- **Journal.** "Light all nine lamps." Hint 1: "Pressing a lamp also changes the ones beside it." Hint 2: "You never need to press the same lamp twice."
- **E.V.A.** "Somebody lit these before you. A long time ago." *Leaves out:* who.
- **Sounds.** A soft whoomph for each lamp (cold flame), a tuning-fork chime when all nine are lit.
- **Touch.** Nine big stone lamps, 1 m wide.

### Door 022 as built
- A sunk, open court down a bent stair from the second arch. All nine lamps are pressed in the room; the panel on the far wall shows the goal.
- The third objective, "Go back up to the court", finishes the door (`door_023_open`). Every room behind an arch works this way (`ROOMS` in `world_02.gd`).
- Rooms and stairs are built by `stair_room()` in `tools/ruin_kit.gd`. A room is only drawn when the player is at its arch or beyond it.
- Rules `lamp_grid.gd`, data `data/lamp_grid.json`. Sounds `lamp_whoomph`, `fork_chime`, `bed_lamps`.

### Door 023: The Stone Gate (puzzle, 3-4 min)
- **Memory.** A cushion fort in the living room. The big cushion was jammed in the doorway. "Move the big one, Daddy."
- **Room.** A wall of stone slabs set in a frame like a drawer: a 4 by 5 tray with six blocks. The biggest is a carved sun-stone. The tray has one gap along the bottom edge.
- **Puzzle: sliding blocks.** Tap a block, then tap the empty space beside it, and it slides one step. Free the sun-stone through the gap at the bottom. Blocks never move on their own. A move counter shows the player's moves and the fewest possible.
- **Rules.** `stone_slide.gd` (blocks, `can_move`, `move`, `solved()`, `par()`), layout in `data/stone_slide.json`. A breadth-first search picks a layout whose shortest answer is about 14 to 18 moves.
- **Journal.** "Slide the sun-stone out through the gap." Hints: "Move the small stones first." "Clear the gap before you move the big stone."
- **E.V.A.** "Some of these stones are meant to move." *Leaves out:* who put them there.
- **Sounds.** Heavy stone on stone, a deep boom when the sun-stone drops out.

### Door 023 as built
- The tray is in the far wall of a moss court behind the third arch. Six stones; the shortest answer is 17 moves. A test proves it.
- Tapping a chosen stone again lets it go, and after each slide nothing is chosen.
- A load after the door is done shows the sun-stone already out.
- Rules `stone_slide.gd`, data `data/stone_slide.json`. Sounds `stone_slide`, `stone_boom`, `bed_gate`.
- The arch to Door 024 lights when this door is done. Its room is not built.

### Door 024: The Watchers (scary, 2-3 min)
- **Memory.** Age six. She drew a row of big eyes on the bedroom wall to keep the monsters out. Then the eyes began to look at her.
- **Room.** A long hall of eight tall stone figures with eyes for faces, four down each side. A pale arch at the far end.
- **What happens.** Whenever a figure is out of the player's view (behind the camera or beyond the edge of the screen), it turns its head a little toward the player. A figure in view never moves. The player walks to the far arch. Looking away costs nothing, but each turned head is a visible, quiet shock when the player turns round. If every head is turned fully at the player (never when seen), the lights flicker for a second, all heads snap back to the start, and the player keeps walking from where they stand.
- **Never fails.** No figure ever moves toward the player. The hall can always be walked through.
- **Journal.** "Walk to the far arch." Hint: "They only turn when you are not looking."
- **E.V.A.** "I would keep them in sight." *Leaves out:* what happens if you don't.
- **Sounds.** Stone grinding very quietly behind you, a low held breath, a flicker thump.
- **Clue.** None. The hall is the scare.

### Door 024 as built
- A long roofless hall behind the fourth arch. A head counts as seen if it or the body just below it is on screen; walls and figures do not hide one another.
- Heads take 3 seconds unseen to turn fully. When all eight have, the light goes for a second (not with Calm scares).
- **Calm scares** is now in Settings (off by default). It swaps every sting for a soft sigh, including World 1's, and keeps these lights on.
- Rules `watcher_rules.gd`, room `watcher_hall.gd`. Sounds `watcher_grind`, `held_breath`, `flicker_thump`, `soft_sigh`, `bed_watchers`.

### Door 025: Paper Boats (story, 1-2 min)
- **Memory.** Rain. She folded a boat, floated it down the gutter, and followed it to the end of the street.
- **Room.** The end of terrace I. A paper boat sits on a step. A narrow stone channel runs through a long arcade to the stair that climbs to the next terrace.
- **Do.** Take the boat, set it in the channel. It floats on by itself, slowly. The player follows it. Rain falls (only in this room). At the end, the boat tips over a lip and the slab at the head of the stair slides open.
- **Journal.** "Take the paper boat." "Put it in the water." "Follow it."
- **E.V.A.** "Follow it. I would." *Leaves out:* where it leads.
- **Sounds.** Rain on stone, a paper crumple, a tiny splash.
- **Clue.** `evidence_boat` (MARA, in wobbly crayon on the boat's side).
- **Unlocks.** `door_026_open` and the terrace II stair.

### Door 025 as built
- The arcade runs out from the fifth arch and climbs 4 m to terrace II, which is now built: brick court, two black channels, arches 026-030.
- The slab opens once the boat has tipped into the basin and the player has walked most of the arcade.
- "MARA" is read from the boat's side where it comes to rest, so the evidence cannot be lost by taking the boat.
- Each court is only drawn when the player is near it (`_terraces()` in `world_02.gd`).
- Scripts `boat_run.gd`, `boat_step.gd`, `boat_channel.gd`, `boat_side.gd`. Sounds `paper_crumple`, `boat_splash`, `rain_ruin`.

### Door 026: The Broken Mural (puzzle, 2-3 min)
- **Memory.** She tore her favourite drawing in a temper. In the morning it was taped back together.
- **Room.** A big wall in a brick-red hall. A mural of her first sun with legs (Door 021) is cracked into six pieces. A tray under it holds the six loose pieces. Tape marks are carved into the wall.
- **Puzzle: jigsaw.** Tap a piece in the tray, then tap its place on the wall. A right piece clicks in and stays. A wrong piece drops back into the tray with a soft thud. No rotation. The finished picture is the only goal. Pieces are cut so the picture makes them obvious.
- **Rules.** `mural_pieces.gd` (piece to slot map, `place(piece, slot)`, `solved()`), `data/mural.json`. The view is in the room, with big targets.
- **Journal.** "Put the mural back together." Hint: "Start with the edges." Hint: "The wrong piece will not stay."
- **E.V.A.** "Someone mended this once. With tape." *Leaves out:* who.
- **Sounds.** Stone clicks, a torn-paper rip when a piece falls back, a warm chord when done.
- **Clue.** `evidence_tape` (a strip of tape across the mural's crack, in his handwriting: "Mended. E.").

### Door 026 as built
- The sixth arch of terrace II has a stone gate, like the arches below, and the hall lies down a stair behind it.
- Six pieces, three by two, stand in one row on a ledge. Tap a piece (tap again to put it back), then its place.
- The picture is the sun with legs, with a cloud, birds, a house and a flower, so every piece is its own.
- The strip of tape appears over a crack only once the mural is whole, and can be read at any time after.
- Rules `mural_pieces.gd` (`data/mural.json`), scripts `mural_room.gd`, `mural_piece.gd`, `mural_slot.gd`, `mural_tape.gd`. Sounds `mural_click`, `paper_rip`, `warm_chord`, `bed_mural`.

### Door 027: The Black Gallery (scary, 2 min)
- **Memory.** The night walk. She was not allowed to wake him, so she drew yellow arrows on the floor from her room to his study and followed them in the dark.
- **Room.** A long, wide hall of pillars. The light goes out. The flashlight does not work here (it flickers off the moment the door closes). The only things visible are a thin **yellow chalk line** on the floor, glowing a little, and, now and then, the edges of pillars.
- **What happens.** The player follows the line to a pale door at the far end, about 60 m, round pillars and three gentle turns. Whispers pass by on either side, and the line sometimes brightens when the player strays. Something taller than a person passes between pillars twice at the edge of sight. It never comes closer. Nothing ever attacks.
- **Never fails.** If the player steps off the line, the line brightens and brings them back. There is no way to fall.
- **Journal.** "Follow the line." Hint: "It is the only thing you can see."
- **E.V.A.** "I have no light in here. Follow the line." *Leaves out:* that she knows whose line it is.
- **Sounds.** Dry footsteps that are not the player's, soft breath, a far door.
- **Yellow.** Only the line.

### Door 027 as built
- The eighth stone on the terrace, then a stair down to a roofed hall 58 m long with three turns in the line.
- Inside, the torch is put out and the moonlight goes with it. Both come back on the way out.
- The pale door at the far end fades out and comes back at the arch in the court, so nobody walks the dark twice.
- The tall shape crosses twice, well off the line. Nothing in the room is a sting, so Calm scares changes nothing.
- Rules `chalk_line.gd` (`data/gallery.json`), scripts `gallery_hall.gd`, `gallery_door.gd`. Sounds `gallery_whisper`, `dry_step`, `gallery_breath`, `far_door`, `bed_gallery`.

### Door 028: The Ferryman (puzzle, 2-3 min)
- **Memory.** The bedtime story he told her: a ferryman with a boat that holds only one passenger, a rabbit, a fox and a lettuce. She always corrected his rules.
- **Room.** A black stone river between two banks in a brick hall. A stone boat, a stone ferryman (small, faceless) at the oar, and three stone figures, a rabbit, a fox and a lettuce, on the near bank.
- **Puzzle: river crossing.** Tap a figure to put it on the boat, tap the far bank to cross, tap a figure to put it off. The boat carries at most one figure and always needs the ferryman. If the ferryman leaves the fox with the rabbit, or the rabbit with the lettuce, the stone eats and the figures snap back to where they were before that crossing (no punishment, one soft growl).
- **Rules.** `ferry_puzzle.gd` (banks, rules as pairs, `cross()`, `unsafe()`, `solved()`, `par()` = 7), `data/ferry.json`.
- **Journal.** "Get all three across." Hint: "Never leave the fox with the rabbit." Hint: "You may bring one back."
- **E.V.A.** "You always rowed back first." *Leaves out:* that she means he told it.
- **Sounds.** Slow oar in black water, a stone growl, a sigh when all three are across.
- **Clue.** None. A faint foreshadow: the ferryman cannot leave the far bank until someone takes his oar. He never needs to (nothing is explained).

### Door 028 as built
- The river, banks, boat and figures are on one great stone table in a brick hall. A river as wide as the hall would have put the far bank out of reach (2.1 m).
- Tap a figure to board it or put it ashore. Tap the other bank to row there. A bad crossing is rowed, growled at and rowed back.
- The crossings are kept only while the game runs; once all three are over, that is saved.
- The ferryman stays on the far bank with his oar. Nothing explains it.
- Rules `ferry_puzzle.gd` (`data/ferry.json`), scripts `ferry_room.gd`, `ferry_figure.gd`, `ferry_bank.gd`. Sounds `oar_water`, `stone_growl`, `ferry_sigh`, `bed_ferry`.

### Door 029: Shoulders (story, 1-2 min)
- **Memory.** The fair, age five. She lost his hand in the crowd and cried. He found her and lifted her onto his shoulders.
- **Room.** A big market square of stone figures, hundreds of them, children's drawings of people. Faint music in the distance.
- **Do.** Walk through the crowd toward a small stone figure in a yellow coat (the only yellow), standing alone. When the player reaches it, the camera lifts to a height of 2.4 m and the whole square opens out below, with the way up the terrace lit. The lift is the whole story. Walk to the stair.
- **Journal.** "Find the small figure in the crowd." "Walk to the stair."
- **E.V.A.** "Up here you can see the whole city." *Leaves out:* whose shoulders.
- **Sounds.** A crowd murmur, a distant carousel tune, rustling cloth as the camera rises.
- **Clue.** `evidence_mitten` (a small yellow mitten on the figure's hand).

### Door 029 as built
- The square is down the stair behind the ninth arch, 26 by 12 m, under the open sky, with a little over 200 stone people.
- Reaching the small figure raises the eye to 2.4 m over about three seconds. It stays up while the player is in the square.
- "The stair" is the one back to the court: two tall lamps light over its doorway when the eye is lifted.
- The mitten is looked at by tapping the small figure.
- The crowd is three batched meshes and one body of posts, so it costs little. Their places are kept by `scatter.gd`, because a MultiMesh built headless keeps none. Scripts `fair_square.gd`, `fair_child.gd`. Sounds `cloth_rise`, `bed_fair`.

### Door 030: The Rolling Stone (puzzle, 3-4 min)
- **Memory.** The park hill. She and he raced pebbles down chalk tracks she drew, with leaves for ramps.
- **Room.** A tall stone board on the wall, 6 columns by 5 rows of slots, like a pinball board. A stone ball waits at the top left. A bowl waits at the bottom right. A tray holds three ramps (two leaning one way, one the other) and one bridge.
- **Puzzle: place and run.** Tap a piece in the tray, tap a slot to place it. Tap a placed piece to take it back. Press **Roll** and the stone rolls cell by cell: it falls down, a ramp bends it sideways, a bridge carries it over one empty cell. It either drops in the bowl or falls out the bottom. No timing, no hurry. The run is slow enough to watch, and a failed run just resets the stone.
- **Rules.** `rolling_stone.gd` (grid, pieces, `place`, `run()` returns the path, `solved()`), `data/rolling_stone.json`. A search finds the single layout that works.
- **Journal.** "Get the stone into the bowl." Hint: "A ramp pushes the stone sideways." Hint: "Press Roll to try."
- **E.V.A.** "It will roll where you let it." *Leaves out:* that she can see the answer.
- **Sounds.** A stone ball on slate, a ramp clack, a bowl ring.

### Door 030 as built

Terrace III (the Moving Halls) and the stair up to it from the River Terrace were built as part of this door. The rack of loose pieces is left of the board and the Roll knob is right of it. Three wedges are carved in place, four pieces are loose, and there is one solution.

### Door 031: The Narrowing (scary, 2 min)
- **Memory.** The nightmare where the room slowly shrank and she could not call for him.
- **Room.** A long white-marble hall, wide and empty. A lit door at the far end.
- **What happens.** As the player walks, the side walls slide in, slowly, quietly. By the middle of the hall they are a few steps apart, and at the end they are just wider than the player's shoulders. The ceiling comes down to head height. The lit door is always at the end. The player can walk the whole way at a normal speed and the walls stop a hand's width from the player. At the door, everything slides back out with a long breath.
- **Never fails.** The walls stop before they touch. There is no timer. The player can stand still and nothing closes further.
- **Journal.** "Walk to the lit door." Hint: "Keep walking. It stops."
- **E.V.A.** "Keep walking. It stops." *Leaves out:* why it started.
- **Sounds.** Marble sliding on marble, a pressure in the ears (a low rising tone), the breath out.

### Door 031 as built

The walls and ceiling close by how far the player has come, so standing still or walking back closes nothing. They stop 9 cm outside the player and never push. Leaving the hall before the door resets it. The finished flag is `narrow_crossed` (`hall_crossed` belongs to Door 020).

### Door 032: The Seesaw (puzzle, 3 min)
- **Memory.** The playground seesaw. She was light, so he always sat nearer the middle.
- **Room.** A stone seesaw in a pale hall with two stone pans. A shelf holds nine stone pebbles, all alike except that one is heavier.
- **Puzzle: weighing.** Put pebbles in the left and right pans (tap a pebble, tap a pan). Press **Weigh**: the seesaw tips to the heavier side, or stays level. After three weighings, the pans reset and the pebbles go back on the shelf, so the player cannot just try every pair. Name the heavy pebble by tapping it when it is on the shelf.
- **Rules.** `seesaw_puzzle.gd` (nine weights, `weigh(left, right)`, `guess(i)`, a weighing limit). Two weighings are enough for nine; three is generous. A test proves it.
- **Journal.** "Find the heavy stone." Hint: "Weigh several at once, not one at a time." Hint: "Split them into three groups."
- **E.V.A.** "One of them is heavier. They always are." *Leaves out:* who the heavy one stands for.
- **Sounds.** A creak and a thump on each weighing, a small bell for the right pebble.

### Door 032 as built

A pebble is named by picking it up and putting it on the bell beside the shelf, because tapping a shelf pebble already picks it up. The heavy one is chosen at random. A wrong name picks a new heavy pebble and gives the three weighings back.

### Door 033: The Night Garden (story, 1-2 min)
- **Memory.** The roof garden at the lab. She picked flowers there to give him, though she was not allowed.
- **Room.** A walled garden of stone flowers under a moon. Each flower is a flat crayon flower on a stalk, in white, blue and pink. One flower is missing from a stone vase, and its stalk is cut.
- **Do.** Find the loose flower (it lies in the grass, low), set it in the vase. The garden's lamps all turn toward the vase. The next arch opens.
- **Journal.** "Find the last flower." "Put it in the vase."
- **E.V.A.** "These were picked for someone." *Leaves out:* that he never knew where they came from.
- **Sounds.** Night insects, a soft chime for each flower that turns, a vase ring.
- **Clue.** `evidence_flower` (a pressed flower, with a note card: "for Daddy").

### Door 033 as built

The flower is picked up and carried as an item. The pressed flower and its card lean against the foot of the vase's plinth. The garden has four lamps.

### Door 034: One Line (puzzle, 2-3 min)
- **Memory.** The kitchen-table game: draw the house without lifting the crayon. He always got it wrong first.
- **Room.** A huge mosaic on the floor of a marble hall: a house shape of nine glowing stone lines joining five points. One point glows (the start).
- **Puzzle: one-stroke tracing.** Tap a point that is joined to where the line ends. The line draws to it and lights. Tap the point you came from to take a step back. Every line must be drawn once, never twice. The finished house, drawn once, is the goal.
- **Rules.** `one_stroke.gd` (points, lines, `go(to)`, `back()`, `solved()`), `data/one_stroke.json`. The shape has exactly two points where an odd number of lines meet, so the start is one and the end is the other. The test proves a path exists from the lit start.
- **Journal.** "Draw every line once." Hint: "Start at the glowing point." Hint: "Do not use the same line twice. Step back if you get stuck."
- **E.V.A.** "One line. No lifting. She was strict about that." *Leaves out:* what the rule was for.
- **Sounds.** A crayon-scratch on stone for every line, a long bright note at the end.
- **Yellow.** The line you draw is white. Only the very first point glows yellow, as she did.

### Door 034 as built

Undrawn lines are pale stone and drawn ones light up white. A white ring marks the point the line has reached. The house is about 2.6 m wide and the player walks round it to reach each point.

### Door 035: The Rings (puzzle, 3-4 min)
- **Memory.** Her stacking-ring toy, age three. She would not let anyone move two rings at once.
- **Room.** A tall room with a stone table. Three poles stand on it, and four stone rings of different sizes sit on the left pole, largest at the bottom.
- **Puzzle: tower of rings.** Tap a pole to lift its top ring, tap another pole to set it down. A ring never goes on a smaller one (it hovers and returns). Move the whole stack to the right pole. The shortest answer is 15 moves, and a move counter shows it.
- **Rules.** `ring_tower.gd` (poles, rings, `lift`, `drop`, `solved()`, `par()`), no JSON needed. The par is proved by a search, not by a formula.
- **Journal.** "Move all four rings to the right pole." Hint: "A big ring can never sit on a small one." Hint: "Move the small ring first, and keep moving it."
- **E.V.A.** "Biggest at the bottom. Some rules do not change." *Leaves out:* that she has been counting.
- **Sounds.** Ring clack, a hollow ring-down on the pole, a rising chime for each ring.
- **Unlocks.** `door_036_open` and the terrace IV stair (the slab slides back).

### Door 035 as built

A bigger ring sent onto a smaller one hovers over it and goes back to its own pole, which is not counted as a move. The slab opens a few steps south of the third terrace that end at a wall, because terrace IV is not built yet. Door 027's gallery walls were lowered to 3.6 m so they no longer rise into the rooms above.

### Door 036: Crayons (story, 1-2 min)
- **Memory.** Her crayon box. Every colour was whole except the yellow, worn to a stub.
- **Room.** A big stone box the size of a table, lid open, filled with huge crayons, each as tall as the player's knee. They are white, blue, pink, green, red-brown and grey. In the corner is one very small thing: a **yellow stub**, worn to a point.
- **Do.** Take the stub. It stays in the inventory. The huge crayons slowly start to draw on the walls by themselves (just slow strokes, a flower, a boat, a house), then stop.
- **Journal.** "Look in the crayon box." "Take the yellow stub."
- **E.V.A.** "That one is nearly gone." *Leaves out:* how long it has been in use.
- **Sounds.** Wax on stone, a soft scratch, rolling crayons.
- **Clue.** `evidence_crayon_stub` (item and clue). It is the only usable item in World 2: it is shown in the inventory and is used in Door 039.
- **Yellow.** The stub is the only yellow in the room.

### Door 036 as built

Terrace IV (the Archive) was built as part of this door: its court, the arches for 036 to 040 (040 is still sealed) and the long stair and bridge south from terrace III. The sky now follows the player, so the moon stays in view from the far terrace. Door 034's walls were lowered to 3 m so the stair can pass over them. The stub is never used up, because replaying Door 039 needs it.

### Door 037: Where Are You (scary, 2-3 min)
- **Memory.** A party at the lab. She lost him in an empty hall and called for him.
- **Room.** Three big, empty, echoing chambers one after the other, joined by arches. A child's voice calls "Daddy?" from somewhere ahead.
- **What happens.** The voice comes from a different arch each time and moves as the player nears it. Each chamber is empty except for a small wet footprint. In the third chamber, a long bridge crosses a dark drop (railed, safe). At its far end, for about three seconds, a small figure in a **yellow raincoat** stands with its back to the player, then steps out of view. The bridge ends at a lit door.
- **Never fails.** The voice never leads the player wrong. The arch that opens is always on the way.
- **Journal.** "Follow the voice." Hint: "It is calling from the next arch."
- **E.V.A.** "I am not the one calling you." *Leaves out:* who is.
- **Sounds.** A girl's voice with room echo (a child-voice recipe for Mara is chosen at build time, and never used for E.V.A.), wet footsteps, a bridge groan.
- **Notes.** This is the only room where the yellow figure appears in World 2.

### Door 037 as built

Each dividing wall has three arches and only the one on the way opens. The child's voice is Kokoro `bf_lily` (en-gb, speed 0.78), raised in pitch by 1.3 with a long hall echo; E.V.A.'s voice is not used for it. It calls every six seconds, with a subtitle. The figure is seen once, from the bridge.

### Door 038: Two Walls (puzzle, 2-3 min)
- **Memory.** An art show at nursery. Her picture of the tower hung beside the photograph of the real tower. She had added things.
- **Room.** Two matching walls facing each other across a hall. On the left, a pinned sheet: her **crayon drawing** of the city. On the right, the **stone copy**, as a carved relief. The copy is not the same as the drawing.
- **Puzzle: spot the differences.** Four details are different between the two. Tap a difference on either wall and a glowing ring marks it on both. Tapping something that is the same does nothing. When all four are found, the stone wall opens.
- **Rules.** `two_walls.gd` (a list of difference spots, `tap(point)`, `found`), `data/two_walls.json`. The differences are big shapes (a missing door, a window turned into a moon, a boat added, a figure taller), not small colour changes.
- **Journal.** "Find the four differences." Hint: "Look at the drawing, then the stone." Hint: "Something is missing, something is added."
- **E.V.A.** "Look carefully. Both were made by the same hand." *Leaves out:* whose.
- **Sounds.** A pencil-on-paper sound for the drawing, stone for the relief, a ring for each difference.
- **Clue.** `evidence_two_walls` (the drawing, with a corner note: "my city. mine.").

### Door 038 as built

- The drawing is on the left wall and the stone copy on the right. Pointing anywhere on either picture is a tap; only the four differences answer, with a ring on both walls.
- The stone copy sinks into the floor when all four are found, showing a lit doorway shape behind it. The way out is still the stair.
- The note "my city. mine." is a slip on the drawing's corner, read by tapping it. That files the evidence.

### Door 039: Pinned (story, 1-2 min)
- **Memory.** He pinned every drawing on his wall. The last one, she said, was "so you won't forget me".
- **Room.** A long hall of pinned sheets, hundreds, each a flat crayon picture of a place in World 2. One pin is empty at the end of the row, and under it is a blank sheet.
- **Do.** Pick up the blank sheet and the crayon stub (the yellow stub from Door 036), draw a line with it (a single press), pin the sheet up. The drawing is only a small yellow figure at a door. The arch to the Archive opens.
- **Journal.** "Take the blank sheet." "Use the stub." "Pin it up."
- **E.V.A.** "Some things are worth keeping." *Leaves out:* what happens to things that are not.
- **Sounds.** Paper flutter, a crayon scratch, a pin press.
- **Clue.** `evidence_pinned` (the sheet, with a line in her hand: "FOR DADDY SO YOU WONT FORGET").

### Door 039 as built

- The ledge under the empty pin does two presses: take the sheet, then use the stub on it. The pin above it does the third.
- The journal has one objective for all three presses (every door has three); its hint names them in order.
- The drawing is a door and a small figure, both in yellow, with her words under them.

### Door 040: The Guardian of the Archive (final challenge, 6-10 min)
- **Memory.** After tearing the mural (Door 026), she drew a tall man in a long coat with a lamp for a head to keep her pictures safe. He would stand at the Archive door and let nobody take them.
- **Room.** In three parts.
  1. **The approach (about a minute, no puzzle).** A wide hall, taller than any room so far. The **Guardian**, a stone giant three times the player's height, sits on a dais, head lowered, lamp dark. The player crosses the hall slowly. His head turns to follow, always slowly. He never rises until the stages begin.
  2. **The hall of mirrors (the puzzle, three stages).**
  3. **The Archive (the reveal).** A round door behind the dais, and the Archive behind it.

**Puzzle: beam and sliding mirrors.** The floor is a 7 by 7 grid of stone slabs, and the Guardian is the light. A beam leaves his lamp-head along the row or column he faces. Four stone mirrors stand on rails, each on its own row or column, each fixed at one angle (like "/" or like "\"), each able to slide along its rail to any of five stops. Tap a mirror, then tap a stop, and it slides there. The beam bends 90 degrees at every mirror and shows its whole path as a thin white line on the floor, redrawn as the player moves a mirror. Crystals sit in the walls. A crystal glows when the beam hits it and lets the beam pass through. Pillars block it.
- **Stage 1.** He faces north. Two mirrors matter, one crystal. 
- **Stage 2.** He turns east and rises a little. Three mirrors, two crystals in one path.
- **Stage 3.** He turns west and stands. Four mirrors, three crystals, and a pillar in the way.
- Each stage resets the mirrors to a new layout. Each is solved when every crystal is lit at once. A move counter shows moves and the fewest possible for the stage. Nothing fails. The beam just goes where it goes. When he stands, the Guardian's head turns slowly toward the player and the lamp brightens, which is the "scary" beat, and he never moves after that.
- **Rules.** `mirror_hall.gd` (grid, mirrors with rails and angles, crystals, pillars, `slide(mirror, stop)`, `trace()` returns the beam path, `solved()`, `par()` per stage), `data/mirror_hall.json`. A search over (mirror positions) finds the layouts, as in Door 020, and the test checks all three stages are solvable and have a unique par.
- **Touch.** Mirrors and stops are large targets. The beam is drawn, so no one has to imagine it.

**The reveal (cannot be missed).** The round door cannot be passed without the stages, and the Archive is a single room the player must walk through to the far door. When the third stage is solved:
1. The Guardian kneels, lowers his lamp, and the round door rolls open. The player must walk in (the only way on).
2. As they enter, the camera is held for about eight seconds. The carved symbols on every wall quietly turn to what they are: crayon on paper. The stone grain fades to paper grain, edges curl, the huge pillars become rolled sheets. The whole hall is one huge drawing, with a signature low in a corner in wobbly letters: **MARA**.
3. In the middle, on a stand, lies the great sheet, **her drawing of the whole city**. The city is the one the player just climbed. In its corner is a very small drawing of **Door 001**, seen from outside, with a tiny figure knocking. The player can walk up to it.
4. `evidence_archive` opens at once as a document, like World 1's record. The player must close it to go on.
5. E.V.A.: *"I could have told you. I did not think you would believe me."* *Leaves out:* the rest.
6. Then `world2_complete` and `door_041_open` are set, it saves, and the end card shows (the Guardian door is replayable from Doors; a replay skips the card).

- **Journal.** "Wake the Guardian's light." Hints per stage: "The beam bends at every mirror." "Slide a mirror until the beam reaches the crystal." "A crystal passes the beam on." Then "Go into the Archive."
- **E.V.A.** Before the puzzle: *"He is only doing what he was drawn to do."* After: the line above.
- **Sounds.** The Guardian: slow stone motion, a deep breath of lamp flame, mirror slides, a crystal chord for each lit crystal, the paper-turn sound in the Archive, a long soft exhale.
- **After the card.** The World 2 card says what the World 1 card does for World 2, "World 2 is complete.", with total time, "This world" time and evidence, "World 3 is coming" and the doors left (40). The sky behind the card has one thin grey rectangle at its edge and a small white cursor blinking in it. It is never explained.

### Door 040 as built

- The hall runs straight out from the court, to the player's left as they come down the stair. The beam starts at the foot of the dais and comes onto the floor from the side he faces.
- Every stage has one path of light that solves it (the test checks all 625 settings). The fewest moves are 2, 3 and 4, and a slab at the near left corner keeps the count. Not every mirror matters in stages 1 and 2.
- The journal has seven objectives, one for each step, with a hint each. Other doors have three.
- The great sheet opens by itself when the player comes within about two metres, and the far door stays covered until it has been closed. The door is finished at the far door: three knocks, a breath out, the lights go down, then the card.
- Saves now note the time each world was begun (save version 2), so the card can show this world's time. A game that was already in World 2 shows only the total.
- The card says 60 doors left (the plan's "(40)" above was a slip).

---

## Puzzle kinds side by side

| Kind | Door | Not the same as |
|---|---|---|
| Lookup password | 001 | |
| Tile routing | 002 | |
| Ordering and arithmetic | 003 | |
| Load balancing | 004 | |
| Measuring with two buckets | 005 | |
| Shadow alignment | 006 | |
| Rhythm | 007 | |
| Deduction from statements | 008 | |
| Hidden-object search | 009 | |
| Layout matching | 010 | |
| Memory pairs | 012 | |
| Tilt board (slides until it hits something) | 014 | 023: blocks move one step at a time, no momentum |
| Linked dials | 015 | |
| Tuning by signal | 018 | |
| Turn-based route past cameras | 020 | |
| **Toggle grid** | 022 | none |
| **Sliding blocks** | 023 | 014, see above |
| **Jigsaw** | 026 | 010 (no room to match) and 012 (no memory) |
| **River crossing** | 028 | 005 (the rule is who can sit together, not amounts) |
| **Place and run** | 030 | 014 (you place pieces first, the stone has no player push) |
| **Weighing** | 032 | 008 (you test, you are not given statements) |
| **One-stroke tracing** | 034 | 002 (you draw, you do not turn tiles) |
| **Tower of rings** | 035 | 005 (rings, not amounts) |
| **Spot the differences** | 038 | 009 (compare two images, nothing is hidden) |
| **Beam and sliding mirrors** | 040 | 006 (a beam path, no shadows), 002 (mirrors slide, no tiles turn) |

---

## Evidence ledger (World 2)

Nine pieces of evidence, none needed to go on except the one in Door 040. They are placed low or high in the rooms, as World 1's were, and the World 2 card says "Look up" if some are missing.

| Clue id | Door | Where | Points at |
|---|---|---|---|
| `evidence_first_sun` | 021 | Low on the gate | The symbols start as a child's drawing |
| `evidence_boat` | 025 | The boat's side | Her name on the world |
| `evidence_tape` | 026 | The mural's crack | His hand, "E." |
| `evidence_mitten` | 029 | The lost figure's hand | The yellow coat, World 4 |
| `evidence_flower` | 033 | By the vase | "for Daddy" |
| `evidence_crayon_stub` | 036 | The crayon box | Yellow is hers |
| `evidence_two_walls` | 038 | Under the drawing | Her words: "my city. mine." |
| `evidence_pinned` | 039 | The last sheet | "So you won't forget" |
| `evidence_archive` | 040 | The great sheet | The reveal |

## E.V.A.: what she says and leaves out

Twenty lines, one per door, all short and all true, listed in each door's entry above. Ids are `eva_021` ... `eva_040`, plus one extra at the arrival (`eva_arrival`), and two at Door 040 (before and after the reveal). She says "you always" only once, in 028. In 037 she says she is *not* the one calling, which is true and leaves out who is.

---

## Build order

Each step ends with something you can play. One change at a time, and no changes to finished doors.

0. **Split the tests.** No new content. The pass counts must add up to today's. Note each suite's time. Commit.
1. **The bridge.** `data/worlds.json`, `GameRoot` picking the world, the card's "Go on" button, the empty ruins scene with only the landing and Door 021's arch, `world2_started`, the Doors tabs, `replay.json`'s `world` field and landing spots, the journal's world field. Tests: `bridge` and `shared`. Then one `world=1` run to prove World 1 is the same. Commit.
2. **Terrace I shell and Door 021.** Court, arches, stairs, the room kit, the sky and moon. Door 021 playable and its replay entry. Run `world=2 only=21`.
3. **Doors 022 to 025**, one commit each, each with `world=2 only=N`, its sounds and its E.V.A. line (`python3 tools/asset_gen/audio.py eva_0XX`). Pictures of every room (`tests/shots.gd` views named `w2_0XX_...`). A full `world=2` run when the terrace is done.
4. **Terrace II, Doors 026 to 030.** Same way.
5. **Terrace III, Doors 031 to 035.** Same way. Check that the three scary rooms so far (024, 027, 031) are different from each other and play with Calm scares on.
6. **Terrace IV, Doors 036 to 039.** Same way.
7. **Door 040**, in three commits: the approach and Guardian, the three stages and their rules, the Archive reveal and the World 2 card. A full `world=2` run, then `bridge`, then once `all`. Then commit and push.

After each door: update this file with "### Door 0XX as built", and update CLAUDE.md ("Doors 001-0XX are playable").

## Decisions

These were open in the first draft. Each is now settled.

| Question | Decision |
|---|---|
| Can the player go back to World 1 in the story? | **No.** Doors replays it, and that is enough. |
| Is Calm scares needed? | **Yes.** One Settings switch, off by default. It softens every sting and removes the one jump-cut. |
| Should 022 and 023 be two doors in a row? | **Yes.** They are different enough, and the scary room that follows breaks them up. |
| Should the Guardian ever move toward the player? | **No.** He turns and looks. Anything more makes a failure state. |
| Does Door 040's replay skip the reveal? | **No**, only the end card. The reveal is part of the door. |
| When does `doors_left()` reach zero? | It counts level files, so it falls by itself. The World 2 card must say 60 after Door 040. |
