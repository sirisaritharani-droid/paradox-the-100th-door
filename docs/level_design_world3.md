> [!WARNING]
> **SPOILERS.** This design document gives away the story and the puzzle solutions of PARADOX: The 100th Door. If you want to play the game, play it first.
> Door 060 gives away World 3's reveal.

# Level design: World 3, Doors 041 to 060 (The Digital Prison)

Planning only. No code yet. Read `story_bible.md` first. Nothing here may contradict it. The rules in `level_design.md` and `level_design_world2.md` still hold (one memory per door, E.V.A. never lies, yellow is Mara's, scary rooms never fail the player). This file only adds what is new for World 3.

## What World 3 is for

The bible says: **the Administrator's password is the player's own.** The Administrator is the part of Voss that decided to forget, left running as a program. So World 3 is a prison inside the computer, and the warden is the player.

- **Where it is planted.** The Administrator shuts doors the player has just opened, but never hurts them. His voice is Voss's voice, flattened. His files say "at your request". In Door 055 Mara plays at being the Administrator with her father.
- **Where it pays off.** Door 060. The password box takes the player's own password, the one typed at Door 001 (`MARA7`).
- **Not revealed here:** that the Stranger and the child are the same person (World 4; one glimpse of a yellow coat in Door 057), and what Door 100 costs (World 5).
- **The player is still Voss.** Nobody says the name in World 3 until Door 060.
- **The idea of a fake memory.** The prison holds copies of Mara's memories with small things changed, so the player stops trusting them. The real one is always the one with something of hers in it.

## Rules for this batch

- **Simple.** Every puzzle takes 2 to 5 minutes and is understood the moment it is on screen (044 and 046 are gentle ones, about a minute or two). The goal is always a picture. **No reading and no decoding.** "Hacking" here means moving, copying and deleting things you can see, never typing code.
- **Door 060 is the one harder room**, about 6 to 10 minutes, three stages of one rule.
- **A mix of rooms.** Ten puzzle rooms counting 060 (042, 044, 046, 048, 050, 052, 054, 056, 058, 060), six short story rooms (041, 045, 047, 051, 055, 059) and four scary rooms (043, 049, 053, 057).
- **No puzzle copies one from World 1, World 2 or this world.** See "Puzzle kinds".
- **Every note is clear on the first read.** Short sentences, everyday words, no riddles, no abbreviations. The exact text of each note is written below and is what goes in `clues.json`.
- **Touch.** Every puzzle is taps on big targets. No drag, hover, keyboard step, quick reaction or exact standing spot. Every puzzle has a **Start again** button, and a wrong move never costs progress from an earlier stage.
- **Scary rooms never fail or hurt.** Calm scares works as in World 2. No strobing or fast flashing anywhere, glitches included.
- **Yellow** appears only as Mara's. The prison uses ink blue, steel grey, cold white, teal, and a dull red for the Administrator's lens. No amber screens, no orange warning lights.
- **Unlocking.** As before: `door_0XX_open` lights the door's lamp, `door_0XX_entered` is set on going in, and each door's `complete` flag is the next door's `door_0XX_open`. Door 040 already sets `door_041_open`. Door 060's `complete` flag is `door_061_open`.
- **Hints.** Three objectives per door (open it, do the thing, leave), each with a short and long journal hint. Door 060 has one per step.
- **Sounds and voice.** Each door has its own sounds and one E.V.A. line (`bf_emma`, `en-gb`, speed 0.82), made one at a time with `tools/asset_gen/audio.py`.

## At a glance

| Door | Title | Kind | Memory (Mara) | Puzzle kind | Time |
|---|---|---|---|---|---|
| 041 | Switch On | Story | Age 3. On his knee, pressing the computer's big button | None: switch it on | 1-2 min |
| 042 | Copycat | Puzzle | She copied everything he did | Two walkers, one mirrored | 3-4 min |
| 043 | Live Feed | **Scary** | The little light on his camera came on at night | None: walk past the screens | 2 min |
| 044 | Tidy Up | Puzzle | Tidying toys she did not want to lose | Jump and remove, gentle | 1-2 min |
| 045 | Keep This One | Story | She sang into his recorder | None: restore the recording | 1-2 min |
| 046 | Spilt Paint | Puzzle | Her paint water running across the table | Colour flood, gentle | 1-2 min |
| 047 | Birthdays | Story | A photograph every birthday | None: walk the frames | 1-2 min |
| 048 | Keeping Watch | Puzzle | She set three dolls to watch over her | Placing watchers so nothing is hidden | 3-4 min |
| 049 | Deleting | **Scary** | The dream where the floor was rubbed out | None: keep walking | 2 min |
| 050 | That Never Happened | Puzzle | Her made-up bedtime stories | Pick the fake moving scene | 3 min |
| 051 | The Original | Story | He made copies of her drawings, to be safe | None: find the real one | 1-2 min |
| 052 | Copy and Paste | Puzzle | Mending the block road for her wooden train | Fill a gap with copied shapes | 3-4 min |
| 053 | The Wrong Goodnight | **Scary** | The night she thought it was not really him | None: leave the room | 2 min |
| 054 | Bead Tray | Puzzle | Sorting her beads by colour | Turning 2 by 2 blocks | 3-4 min |
| 055 | The Boss Chair | Story | She sat in his chair and made him ask nicely | None: sit, take the badge | 1-2 min |
| 056 | Which Rabbit | Puzzle | She knew her rabbit from the shop's copy | Follow the real one | 2-3 min |
| 057 | Lockdown | **Scary** | Doors shutting one by one as the lab closed for the night | None: walk to the last open door | 2-3 min |
| 058 | End Over End | Puzzle | Rolling her long block into the toy box | Rolling block | 3-4 min |
| 059 | The Last File | Story | "Will you remember?" | None: restore one file | 2 min |
| 060 | The Administrator | Final challenge | Catch me: he moved the chairs to stop her slipping past | Delete tiles to trap him, three stages | 6-10 min |

Mara is between three and seven. A full run is about 65 to 75 minutes.

---

## The world as one scene

`scenes/worlds/world_03_prison/prison.tscn`, root script `scripts/worlds/world_03.gd`, built by `tools/build_world_03.gd` (with its `.tscn`), new pieces in `tools/prison_kit.gd`. `build_kit.gd` and `ruin_kit.gd` are not changed.

**Shape: a round cell block.** Four ring walkways stacked around an open shaft, with a tall tower up the middle. Each ring has five cell doors. A single lens at the top of the tower turns slowly toward the player. From the bottom the player can see every ring, and the lens. A lift on the tower takes the player up a ring when its five doors are done.

| Ring | Doors | Name | Look |
|---|---|---|---|
| 1 | 041-045 | Saved | Calm, clean, soft teal light, everything squared off |
| 2 | 046-050 | Deleted | Missing tiles, half-drawn walls, grey blocks where things were |
| 3 | 051-055 | Copies | The same chair, lamp and door repeated, never quite the same |
| 4 | 056-060 | Locked | Bars of white light, heavy doors, close to the lens |

- **Rooms** lie behind each cell door, outward from the ring, behind a short bent passage. Rings are 8 m apart and rooms are under 7 m tall, so none overlap. Door 060's room is at the top of the tower.
- **Gating.** The lift moves up when `door_046_open`, `door_051_open` and `door_056_open` are set.
- **Speed (MacBook Air M4, Fast).** No sun or moon light. At most two real lights per room and per ring. The rest is emissive and unlit material. Only the current ring and the room being entered are visible. Screens are flat animated shaders or simple unlit scenes, never a second camera. Budgets as World 2: under 400 nodes a room, 1,500 a ring, 12,000 in all.

---

## Getting there, saving, replay, players, Doors

**Go on.** Add world 3 to `data/worlds.json`: title "The Digital Prison", the scene, `entry_flag` `world3_started`, `done_flag` `world3_complete`, doors 41 to 60, `arrival`, and `missing_hint` "Something is still hidden in the cells behind you. Look at the screens." `ending.gd` already shows **Go on** when the next world's scene exists and calls `Worlds.begin`, so the World 2 card gets the button from the data. A save sitting on the World 2 card gets it too. The blinking cursor on that card stays; it now has somewhere to lead.

**Arrival.** Pressing Go on fades to black, loads the prison and saves at the arrival spot, at the foot of the tower. E.V.A. (`eva_arrival3`): *"I can see less in here. Keep talking to me in your head."* The first objective is "Walk to the first cell door". There is no way back except **Doors**.

**Saving.** No new save fields, so no change to `SaveManager.VERSION`. `world_starts["3"]` is noted by `Worlds.begin` as before. `world_03.gd` autosaves on any flag named in a World 3 level file, as `world_02.gd` does. Puzzle progress inside a room is not saved, except Door 060's finished stages.

**Player profiles.** No change: each player's one save holds all three worlds. The player card shows the current door, 41 to 60.

**Replay.** `data/replay.json` gets entries 41 to 60 with `"world": 3`, `entry`, `at`, `yaw` (degrees) and `items`. A replay already switches world by itself because the world comes from the flags. Replaying Door 040 or 060 shows no card and starts no new world.

**Doors screen.** A third tab, **World 3**, comes from the data. It shows locked and unnamed until the player has gone on. Check that three tabs fit across at the window's smallest size; if not, a tab shows "World 3" with its title under it.

**Cards and evidence.** Clues get `"world": 3`. The World 3 card says "World 3 is complete.", total time, this world's time, evidence for World 3, "World 4 is coming." and "40 doors left."

---

## Tests

New `tests/suites/world_03.gd`, run with `world=3` (and `world=3 only=47` for one door). It starts from canned flags and never walks Worlds 1 or 2.

- Per door: open it, check objectives and hints, play it by its rules using the puzzle script's `par()` or `solution()`, check the exit flag, the save, the replay entry and that the crosshair finds each use point.
- Every puzzle has a rule test that proves it can be solved.
- Scary rooms: the moment can repeat and the exit always works, with Calm scares on and off.

**Other changes to tests.** `run_tests.gd`: add `world_03` to `SUITES` and `ORDER`, and let `only=41` to `only=60` mean World 3. `shared`: run the yellow lint and the light and node budgets on the prison too, and check the replay entries for 41 to 60. `bridge`: three worlds instead of two; World 2 card to World 3 arrival; save and load on both sides; a World 1 and a World 2 door replayed from a World 3 save; three Doors tabs; a player profile carried through all three.

---

## Look and sound

- **The computer is a place, not a screen.** Walls are flat dark panels with thin light edges. Deleted things leave a grey block their own shape. Copies shimmer very slightly.
- **The Administrator** is never a face or a body. He is the lens, doors shutting, and a calm voice (`bm_george`, with a thin filter, so it is the tape voice made flat). He speaks rarely and only in short plain lines.
- **Ambient:** a low server hum (ring 1), dropouts and hiss (2), a doubled echo of the hum (3), heavy metal and slow pulse (4). Each room has its own quiet bed.

---

## Door by door

In each entry, E.V.A.'s line is followed by what she leaves out.

### Door 041: Switch On (story, 1-2 min)
- **Memory.** Mara, three, on his knee. She was allowed to press the big button, and the screen woke up.
- **Room.** A dark cell with one child's chair and a very big computer.
- **Do.** Press the button. The screen wakes, then the whole room does: walls, lamps, the ring outside.
- **Journal.** "Walk to the first cell door." "Press the big button."
- **E.V.A.** "You let her press it every time." *Leaves out:* that it was Voss.
- **Sounds.** A button clunk, a rising hum, a soft startup chime.
- **Clue.** `evidence_first_file`: "A picture saved on the computer. A sun with legs. Saved by: Mara, age 3."

### Door 041 as built
- The cell door slides into the floor when tapped. Behind it a short passage goes out and turns right, so the room is never seen first. All built cells work this way (`CellDoor`, `cell_room()` in `tools/prison_kit.gd`, `ROOMS` in `world_03.gd`).
- Coming within 3 m of the door counts as "Walk to the first cell door" (`door_041_near`). The third objective, "Go back out to the ring", finishes the door.
- The room is dark until the button is pressed. Then the screen wakes, then the lamps, then lines on the ring's floor. The picture is looked at by tapping the screen.
- Scripts `switch_room.gd`, `switch_button.gd`, `screen_picture.gd`. Sounds `cell_open`, `button_clunk`, `hum_rise`, `startup_chime`, `bed_switch`.

### Door 042: Copycat (puzzle, 3-4 min)
- **Memory.** She copied him: how he sat, how he held his cup.
- **Room.** Two floors side by side behind a glass wall. You work the left one; a plain white copy stands on the right.
- **Puzzle: two walkers, one mirrored.** Four big arrows move both walkers one square. Up and down are the same for both. Left and right are swapped for the copy. Walls differ on each floor, and a walker that hits a wall stays put. Get both onto their glowing squares at once.
- **Rules.** `twin_walk.gd`, `data/twin_walk.json`. A search gives a shortest answer of about 10 moves.
- **Journal.** "Get both walkers onto the lights." Hint: "Left and right are swapped on the other side." Hint: "Use a wall to hold one walker still while the other moves."
- **E.V.A.** "It does what you do. Not how you would do it." *Leaves out:* who else copies him.
- **Sounds.** A step tick, its echo, a two-note chord.

### Door 042 as built
- The floors are 5 by 5 with three blocks each, and the shortest answer is ten presses. Every position can still reach the answer, so it cannot be got stuck.
- The arrows and **Again** (start again) are five big buttons on a desk between the two floors. Up is away from the player. Your own walker and light are teal, the copy's are white.
- The layout is in `data/twin_walk.json`, the rules in `twin_walk.gd`. Scripts `twin_room.gd`, `twin_button.gd`. Sounds `step_tick`, `twin_chord`, `bed_copycat`.

### Door 043: Live Feed (scary, 2 min)
- **Memory.** The little light on his desk camera came on in the night. She thought the computer was looking at her.
- **Room.** A long dark passage with screens on both sides, each showing this passage from behind the player.
- **What happens.** As the player walks, later screens show a tall shape standing a few steps behind them. Turning round, there is nobody. On the last screen the shape lifts a hand and the screen goes dark.
- **Never fails.** Nothing is ever really there. The far door is always open.
- **Journal.** "Walk to the far door." Hint: "There is nobody behind you."
- **E.V.A.** "That light means somebody is watching. It is not me." *Leaves out:* who is.
- **Sounds.** Screens ticking on, a second set of footsteps that stops when you stop.

### Door 043 as built
- The passage is 26 m long with five pairs of screens and one big screen beside the far door. The first two pairs show only the player's back; the shape appears on the third and is taller on each pair after.
- The screens are flat unlit pictures, not a second camera. They come on as the player gets near.
- The steps behind are heard only while the player moves, and are quieter with Calm scares on.
- The far door is never locked. It comes out in the short passage by the cell door, so "Come back out to the ring" is a few steps.
- Scripts `feed_hall.gd`, `feed_door.gd`. Sounds `screen_tick`, `feed_step`, `screen_off`, `bed_feed`.

### Door 044: Tidy Up (puzzle, gentle, 1-2 min)
- **Memory.** Tidy-up time. She did not want anything put away for good.
- **Room.** A small square board on the floor, 4 by 4, with four of her toys standing on it, and an empty bin.
- **Puzzle: jump and remove.** Tap a toy, then tap an empty square two away, over another toy. The toy jumped over goes into the bin. Finish with one toy left. **Three jumps** do it, and the squares a chosen toy can jump to light up. **Undo** takes back one jump. **Start again** puts all four back.
- **Rules.** `jump_board.gd`, `data/jump_board.json`. The test proves three jumps win and that at least two different orders do.
- **Journal.** "Leave only one toy." Hint: "A toy can only jump over a neighbour into an empty square." Hint: "If you get stuck, press Undo."
- **E.V.A.** "Nothing in here is gone until the bin is emptied." *Leaves out:* that someone has been emptying it.
- **Sounds.** A wooden hop, a drop into a tin bin.

### Door 044 as built
- The board is on a low play table, not the floor, so a finger or the crosshair can reach every square from one side.
- Tap a toy, then a lit square. **Undo** and **Again** (start again) are two big buttons beside the table. The bin is on the other side.
- The toys start at the cells in `data/jump_board.json`. There is no first jump that leads to a dead end, and several orders win.
- Scripts `jump_board.gd`, `jump_room.gd`, `jump_square.gd`, `room_button.gd` (the big buttons, for any World 3 puzzle). Sounds `toy_hop`, `bin_drop`, `bed_tidy`.

### Door 045: Keep This One (story, 1-2 min)
- **Memory.** She sang into his recorder. He said, "I will keep that one."
- **Room.** A small cell with one grey block, the shape of a recorder, where something was deleted.
- **Do.** Press the block. It comes back. Press play. A child hums, and the lift to ring 2 starts.
- **Journal.** "Bring the recorder back." "Play it."
- **E.V.A.** "He said he would keep this." *Leaves out:* who deleted it.
- **Sounds.** A restore shimmer, a tape button, child's humming (`"child": true`).
- **Clue.** `evidence_recording`: "File: Mara singing. Deleted 11 times. Brought back 11 times."
- **Unlocks.** `door_046_open`.

### Door 045 as built
- Tap the grey block, then **Press play** on the recorder. The child hums for about six seconds, then her file comes up on a small card and the lift wakes. The objective is one line: "Bring the recorder back and play it".
- The humming is made as a sound in `audio.py`, not spoken by a voice.
- Scripts `recorder_room.gd`, `gated_readable.gd`. Sounds `restore_shimmer`, `tape_button`, `child_hum`, `lift_start`, `bed_recorder`.

### The lift and ring 2 as built
- The lift is a railed deck on an arm from the tower, between cells 045 and 046. Its button says "The lift is still" until `door_046_open`, then "Go up" or "Go down". The ride takes five seconds.
- The lift is always on the player's level, so loading or replaying on ring 2 needs nothing saved.
- Ring 2 can be walked on. An unseen rail runs along its inner edge and round the places where the floor is gone, so there is no falling.
- Scripts `lift.gd`, `lift_button.gd`. Sound `lift_ride`.

### Door 046: Spilt Paint (puzzle, gentle, 1-2 min)
- **Memory.** She knocked over her paint water and watched one colour run into the next.
- **Room.** A floor of 5 by 5 squares in blue, green and pink. Three big paint pots.
- **Puzzle: colour flood.** The spill starts in one corner. Tap a pot and the whole spill turns that colour, joining every touching square of the same colour. Make the whole floor one colour. **Three pours** do it. There is **no limit** on pours: a counter only shows how many were used. **Undo** takes back one pour. **Start again** puts the floor back.
- **Rules.** `colour_flood.gd`, `data/colour_flood.json`. A search proves the fewest is three.
- **Journal.** "Make the floor one colour." Hint: "The spill grows into squares that touch it and match the pot." Hint: "Pick the colour you see most along the edge of the spill."
- **E.V.A.** "It only takes one drop." *Leaves out:* what else spread this way.
- **Sounds.** A pour, a spreading ripple, a clean chime.

### Door 046 as built
- Three pots on low stands, the floor beyond them, and a white frame round the square the spill began on. **Undo** and **Again** (start again) are two big buttons beside the pots. A small board counts the pours.
- The floor and the start square are in `data/colour_flood.json`. Three pours is the fewest, and there is no limit.
- After a pour the colour runs outwards from the start square.
- Scripts `colour_flood.gd`, `paint_room.gd`. Sounds `paint_pour`, `paint_ripple`, `paint_chime`, `bed_paint`.

### Door 047: Birthdays (story, 1-2 min)
- **Memory.** A photograph on every birthday, standing by the door frame.
- **Room.** A narrow hall of large frames marked 1 to 8.
- **Do.** Walk along. Each frame fills as the player reaches it. Frame 8 stays empty. Press it.
- **Journal.** "Look at the photographs." "Press the empty frame."
- **E.V.A.** "There is no photograph for eight." *Leaves out:* why.
- **Sounds.** A soft camera shutter per frame, silence at the last.
- **Clue.** `evidence_frame_eight`: "An empty frame. The label says: Age 8. Under it, in pen: not yet."

### Door 047 as built
- Eight frames down a narrow hall, turn and turn about on the two walls. Each of the first seven comes up with a shutter as you reach it: the same door frame each year, her a little taller, one more pencil mark.
- Pressing the eighth opens its label. Scripts `frame_hall.gd`, `room_tap.gd` (anything to tap whose words change). Sounds `shutter`, `bed_frames`.

### Door 048: Keeping Watch (puzzle, 3-4 min)
- **Memory.** She sat three dolls round her room so nothing could sneak up.
- **Room.** A 7 by 7 floor with a few tall blocks on it, and three dolls with lamp eyes.
- **Puzzle: placing watchers.** Tap a doll, then a square. A doll lights its own row and column as far as the first block. Light every open square.
- **Rules.** `watch_lines.gd`, `data/watch_lines.json`. The test tries every placing.
- **Journal.** "Leave nowhere dark." Hint: "A doll sees straight lines until something is in the way." Hint: "Start with the most hidden corner."
- **E.V.A.** "Nobody can watch everything. Somebody tried." *Leaves out:* who.
- **Sounds.** A doll set down, a lamp click, a soft all-clear.

### Door 048 as built
- The floor is a tilted board at table height, so every square can be tapped from one spot. Lit squares glow, dark ones are black, tall blocks stand out of the board, and the three dolls wait on a shelf beside it. **Again** starts over.
- Tapping a doll on the board picks it up again. There is one way to light every square, and the test tries every placing.
- The tilted board and its tappable squares are `_slant()` and `_tile()` in the builder. Scripts `watch_lines.gd`, `watch_room.gd`. Sounds `doll_set`, `lamp_click`, `all_clear`, `bed_watch`.

### Door 049: Deleting (scary, 2 min)
- **Memory.** The dream where someone rubbed out the floor behind her.
- **Room.** A long walkway over the dark, with rails.
- **What happens.** As the player walks, the walkway behind them vanishes piece by piece with a dry click. Ahead, pieces flicker but hold. It only ever eats what is well behind.
- **Never fails.** It moves only as the player moves, stops three steps short, and the player cannot fall.
- **Journal.** "Walk to the far door." Hint: "It stops when you stop."
- **E.V.A.** "I would not go back for anything." *Leaves out:* what was on the part that is gone.
- **Sounds.** Dry clicks, a hollow drop, one long exhale at the door.

### Door 049 as built
- An 18 m walkway over a black floor, with rails. The metre pieces behind vanish with a click, never nearer than about three steps, and only as you walk. An unseen wall sits at the gap, so there is no going back into it and no falling.
- Pieces ahead fade and come back slowly (not at all with Calm scares). The far door is never locked and comes out in the passage by the cell door.
- Scripts `delete_walk.gd`, `feed_door.gd` (shared with Door 043). Sounds `delete_click`, `hollow_drop`, `bed_delete`, and `long_exhale` at the door.

### Door 050: That Never Happened (puzzle, 3 min)
- **Memory.** Her bedtime stories: the rain went up, the cat was bigger than the house. He pretended to believe her.
- **Room.** Four big screens, each looping a few seconds of a memory.
- **Puzzle: pick the fake.** In each round, three scenes could happen and one plainly could not. Round one: a cup falls up. Round two: the boy on the swing casts no shadow while everything else does. Round three: a girl's reflection waves when she does not. Tap the fake screen. A wrong tap shuffles the screens and the round starts again.
- **Rules.** `fake_scene.gd`, `data/fake_scenes.json` (rounds, which scene is false).
- **Journal.** "Find the one that did not happen." Hint: "Watch each screen to the end." Hint: "Look for something that cannot happen at all."
- **E.V.A.** "Not everything kept in here happened." *Leaves out:* who made the false ones.
- **Sounds.** A screen click, a wrong buzz (soft), a restore chime.
- **Unlocks.** `door_051_open`.

### Door 050 as built
- Four screens side by side. Each plays a few flat seconds over and over. Tap the one that could not happen. Three rounds, with a lamp lit for each. A wrong tap buzzes softly, moves the screens and starts that round again; finished rounds stay. **Again** shuffles the current round.
- The rounds are in `data/fake_scenes.json`, the drawings in `fake_screen.gd`. Scripts `fake_scene.gd`, `fake_room.gd`. Sounds `screen_click`, `soft_wrong`, `bed_fake`.

### The lift to ring 3 as built
- The lift now has two buttons, up and down, and goes to ring 3 once `door_051_open` is set. Ring 3 can be walked on, with the same unseen rail, and its chairs stand against the wall.

### Door 051: The Original (story, 1-2 min)
- **Memory.** He copied all her drawings, in case the paper ever got lost.
- **Room.** Hundreds of identical grey prints of one drawing. One has its yellow still in it.
- **Do.** Find the one with yellow and press it. The copies fade and one sheet of paper is left.
- **Journal.** "Find her real drawing." "Take it."
- **E.V.A.** "A copy is not the same as the thing." *Leaves out:* what else here is a copy.
- **Sounds.** A printer's whisper, paper lifting.
- **Clue.** `evidence_original`: "Her drawing of the two of you. On the back, in his writing: The copies lose the yellow."

### Door 051 as built
- About 250 grey prints on three walls (one mesh of paper and one of lines a wall). The real one hangs among them on the left wall, at head height. Tapping it fades the copies; tapping it again takes it and shows its back.
- Script `print_room.gd`. Sounds `copies_fade`, `bed_print`.

### Door 052: Copy and Paste (puzzle, 3-4 min)
- **Memory.** Her wooden train. When the block road broke, they made more of the same pieces.
- **Room.** A broken bridge: a hole 6 squares by 4. Two sample pieces on a stand, a straight one of three and a corner one of three.
- **Puzzle: fill the gap with copies.** Tap a sample, press **Turn** if wanted, tap the gap to paste. Tap a pasted piece to delete it. Fill the gap exactly, using the shapes allowed: four of each, eight in all (24 squares).
- **Rules.** `paste_fill.gd`, `data/paste_fill.json`. The test searches for a tiling.
- **Journal.** "Fill the gap in the bridge." Hint: "Turn a piece before you paste it." Hint: "Two corner pieces fit together to make a neat block."
- **E.V.A.** "You may copy as many as you are given." *Leaves out:* who decides how many.
- **Sounds.** Copy blip, block clack, the bridge settling.

### Door 052 as built
- The gap is a board of 24 big squares tilted at table height. Tap a piece to copy it, **TURN** turns the picked one, tap a square to paste (the dot on the sample lands on that square), tap a pasted piece to delete it. A number beside each piece shows how many copies are left. **AGAIN** empties the gap.
- Along the far wall the real block bridge is broken. When the gap is filled its middle settles in and her wooden train crosses.
- Rules `paste_fill.gd`, `data/paste_fill.json`; scripts `paste_room.gd`, `tap_board.gd`. Sounds `copy_blip`, `block_clack`, `bridge_settle`, `bed_paste`.

### Door 053: The Wrong Goodnight (scary, 2 min)
- **Memory.** One night he was so tired she thought a stranger had come home wearing his face.
- **Room.** A copy of the first bedroom from Door 001, with small things wrong: the clock runs backwards, the bed is too long. A man sits with his back to the player.
- **What happens.** He says "Goodnight, Mara." Each time the player moves, the room copies itself again, with one more thing wrong, and he says it a little more wrong. He never turns or stands. The door out is the one thing that stays right.
- **Never fails.** The door is always open. It changes three times, then stays.
- **Journal.** "Find the door that has not changed." Hint: "Walk out. He will not follow."
- **E.V.A.** "That is not how he said it." *Leaves out:* that she means you.
- **Sounds.** A flat, repeated goodnight (Administrator voice), a chair creak, a skipping clock.
- **Clue.** `evidence_wrong_room`: "A note on the bed: This is a copy. I made it to see if you would notice. You did not, the first four times."

### Door 053 as built
- A copy of a bedroom: a clock running backwards, a bed far too long, a man in a chair with his back to the door. The doorway is framed in light, and stays that way.
- After the first goodnight it changes three times, each when you have moved a good step and a few seconds have passed: a second pillow and a longer bed, a second bed on the ceiling, then clocks everywhere. Each goodnight comes out more wrong. Nothing blocks the way out.
- E.V.A. speaks after the first goodnight. Script `wrong_room.gd`. Sounds `chair_creak`, `clock_skip`, `bed_wrong`, `wrong_goodnight_1` to `_4`.

### Door 054: Bead Tray (puzzle, 3-4 min)
- **Memory.** Sorting beads: all the blue together, all the pink together.
- **Room.** A table with a 4 by 4 tray of big beads in four colours, with nine knobs where the beads meet.
- **Puzzle: turning blocks.** Tap a knob and the four beads round it move a quarter turn. Make each row one colour, matching the picture on the wall.
- **Rules.** `bead_turns.gd`, `data/bead_turns.json`. The start is made by about 5 turns back from the answer, so it can always be undone.
- **Journal.** "Put each colour in its own row." Hint: "A knob moves four beads at once." Hint: "Do the top row first, then leave it alone."
- **E.V.A.** "Everything in its place. He liked that more than she did." *Leaves out:* what he put away.
- **Sounds.** Bead rattle, a turn click, a settled chime.

### Door 054 as built
- A tray of sixteen big beads tilted at table height, with nine knobs where they meet; the picture of the finished rows is on the wall behind. **UNDO** and **AGAIN** beside the tray. The start is five turns from done.
- Rules `bead_turns.gd`, `data/bead_turns.json`; script `bead_room.gd`. Sounds `bead_rattle`, `settled_chime`, `bed_beads` (and `turn_click`).

### Door 055: The Boss Chair (story, 1-2 min)
- **Memory.** She sat in his big chair and said she was in charge of the computer. He had to ask her nicely for the secret word.
- **Room.** A copy of his office. The chair is far too big for the small cushion on it.
- **Do.** Sit. The screen shows a child's drawing of a lock and the words "ASK NICELY". Press the one button, "Please". The lock opens. Take the paper badge.
- **Journal.** "Sit in the big chair." "Take the badge."
- **E.V.A.** "She made you ask nicely." *Leaves out:* what the word was.
- **Sounds.** A chair creak, a child's giggle, a lock click.
- **Clue.** `evidence_boss_badge`: "A badge made of paper. In crayon: ADMINISTRATOR. Under it: Only Daddy knows my password."
- **Unlocks.** `door_056_open`.

### Door 055 as built
- A chair far too big, with a small pink cushion, before his desk. Sitting holds you low in it; the screen shows her lock and **ASK NICELY**. **PLEASE** opens the lock, a small giggle, and the paper badge is on the desk. Taking it stands you up.
- A game saved while sitting comes back sitting. Script `boss_room.gd`. Sounds `child_giggle`, `lock_click`, `bed_boss` (and `chair_creak`). The lift does not go to ring 4 until Door 056 is built.

### Door 056: Which Rabbit (puzzle, 2-3 min)
- **Memory.** The shop had hundreds of rabbits like hers. She always knew which one was hers.
- **Room.** A long table with boxes. Her rabbit, with a yellow ribbon, is shown going into one.
- **Puzzle: follow the real one.** The boxes swap places slowly, one pair at a time. When they stop, tap the box with her rabbit. Three rounds: 3 boxes, 4 boxes, 5 boxes. A **Show again** button replays the swaps. A wrong box restarts that round with new swaps. There is no hurry to answer.
- **Rules.** `box_swap.gd`, `data/box_swap.json`.
- **Journal.** "Find her rabbit, three times." Hint: "Keep your eyes on one box."
- **E.V.A.** "She always knew. By one ear." *Leaves out:* who bent it.
- **Sounds.** Box slide, a lid, a small happy squeak.

### Door 056 as built
- Boxes on a long table with teal lids. **SHOW** drops her rabbit (yellow ribbon, one bent ear) into one and swaps them two at a time, slowly; then tap a box. 3, 4 and 5 boxes, a lamp for each round. A wrong box opens empty and the round plays again with new swaps.
- Rules `box_swap.gd`, `data/box_swap.json`; script `box_room.gd`. Sounds `box_slide`, `box_lid`, `toy_squeak`, `bed_rabbit`.

### The lift to ring 4 as built
- Goes up once `door_056_open` is set. Ring 4 can be walked on; its bars of light stand against the wall.

### Door 057: Lockdown (scary, 2-3 min)
- **Memory.** Closing time at the lab. Doors shutting one after another, further off, then nearer.
- **Room.** A curved row of cells with screens on the walls.
- **What happens.** Cell doors slam ahead of and behind the player, one at a time, and the lamps go out with them. The red lens comes down the shaft, looks in for a few seconds, and moves on. One door at the end stays lit and open. As the player reaches it, one screen shows someone in a **yellow raincoat** walking away.
- **Never fails.** No door ever shuts on the player or blocks the way. The lens never does anything but look.
- **Journal.** "Walk to the lit door." Hint: "The lit door will not shut."
- **E.V.A.** "I can see him looking. Walk on." *Leaves out:* who he is.
- **Sounds.** Steel slams (soft with Calm scares), a motor whine, a held tone.
- **Clue.** `evidence_still`: "A camera picture from inside the computer. Someone in a yellow raincoat, walking away. The date on it is today."

### Door 057 as built
- A long straight passage (not curved) with five cells a side. The shutters come down one at a time, ahead and behind, each putting out its lamp; they are flat on the walls and never in the way. Calm scares makes the slam a soft thud. Halfway, a red lens drops from the roof, looks for three seconds and goes.
- At the end a doorway stays framed in light. The screen beside it shows the yellow raincoat walking away; tap it for the camera picture.
- Script `lockdown.gd`. Sounds `steel_slam`, `slam_soft`, `motor_whine`, `held_tone`, `bed_lockdown`.

### Door 058: End Over End (puzzle, 3-4 min)
- **Memory.** Her long wooden block would not be carried, only tipped end over end into the toy box.
- **Room.** A floor of squares over the dark, a tall block as long as two squares, and a square hole.
- **Puzzle: rolling block.** Four big arrows tip the block over. It lies flat over two squares or stands on one. Get it to drop into the hole standing up. Tipping off the edge puts it back at the start.
- **Rules.** `rolling_block.gd`, `data/rolling_block.json`. A search gives a shortest answer of about 10 tips.
- **Journal.** "Stand the block in the hole." Hint: "It only goes in standing up." Hint: "Watch which way it is lying before you tip it."
- **E.V.A.** "It will fit if it stands up." *Leaves out:* that she has watched you do this before.
- **Sounds.** Wood thump, a long drop, a lid.

### Door 058 as built
- A 7 by 5 floor with six squares missing, floating over a dark tray; a wooden block with two white bands. Four arrow keys and AGAIN on stands to the right. Ten tips at the least. Off the floor, it drops and is put back at the start.
- Rules `rolling_block.gd`, `data/rolling_block.json`; script `block_room.gd`. Sounds `wood_thump`, `long_drop`, `box_lid`, `bed_block`.

### Door 059: The Last File (story, 2 min)
- **Memory.** At bedtime she asked, "If I am gone a long time, will you remember me?"
- **Room.** A huge empty store, row after row of grey blocks. One small block is still solid.
- **Do.** Walk to it and press it. Her voice asks the question. Then the way up the tower opens.
- **Journal.** "Find the one file left." "Play it."
- **E.V.A.** "You do not have to go up. You always do." *Leaves out:* how many times.
- **Sounds.** A very quiet hum, the child's voice (`"child": true`), a lift.
- **Clue.** `evidence_delete_log`: "Delete list. Everything about Mara. Removed by: Administrator. Reason: you asked me to."

### Door 059 as built
- A store 20 m by 12 m: six rows of see-through outlines where files were, and one small solid block at the far end. **Play it** asks her question; then the way on opens, E.V.A. speaks, and a delete list appears beside it to be read (`evidence_delete_log`). It can be played again.
- Script `last_file.gd`. Sounds `bed_file`, `child_remember`, `lift_ride`.

### Door 060: The Administrator (final challenge, 6-10 min)
- **Memory.** Catch me. She ran round the kitchen at bedtime and he pushed chairs into her way until there was nowhere left to go.
- **Room.** The top of the tower: a bright white room. In the middle, a board of big square tiles floats over the dark, with a rail all round it. The player **walks round the outside** and never steps on the board. The Administrator is a white block on one tile, blinking like a text cursor (the one on the World 2 card). The red lens cannot see in here.
- **Puzzle: delete tiles to trap him.** Tap a tile to delete it (not his own tile, and not a way out). It drops away into the dark. Then he steps one tile (up, down, left or right) toward the nearest way out, which are small open doors at the edge of the board. Delete tiles until he has no path to any way out. If he reaches one, that stage starts again. **Undo** takes back one turn and **Start again** resets the stage. His next step is shown as a faint arrow, so nothing is hidden.
  - Stage 1: 5 by 5, two ways out, a few tiles already gone. Fewest deletes: 3.
  - Stage 2: 6 by 6, three ways out. Fewest: 4.
  - Stage 3: 7 by 7, four ways out. Fewest: 5.
- **Rules.** `tile_trap.gd`, `data/tile_trap.json`. His step is always the same for the same board (ties go up, right, down, left). Each layout is found by a search tool and stored with one winning answer; the test plays it, and a search checks there is no shorter one. A counter shows deletes used and the fewest possible, but any trap wins. Finished stages are saved.
- **The reveal (cannot be missed).**
  1. The cursor stops blinking. A login box fills the middle of the room: **"ADMINISTRATOR. PASSWORD?"**
  2. There is one button: **"Use my password"**. Pressing it types `MARA7`, one letter at a time, the word the player made at Door 001.
  3. The box says **"Welcome back, Administrator."** Outside the window, the lens turns away from the player for the first time.
  4. `evidence_administrator` opens as a document and must be closed to go on: "ADMINISTRATOR. Made by: Elias Voss. My job: keep you from remembering. Times I have done it: 11. You asked me every time."
  5. The Administrator: "I will stop if you tell me to. You never have." E.V.A.: "Now you know why I did not tell you."
  6. The player walks to the open door. `door_061_open` and `world3_complete` are set, it saves, and the card shows. A replay from Doors plays the reveal and skips the card.
- **Journal.** "Stop the Administrator (1 of 3)." "(2 of 3)." "(3 of 3)." "Sign in." "Walk to the open door." Hints: "Delete a tile and he takes one step." "Block the far end of his path, not the tile right in front of him." "Close the ways out one at a time, starting with the nearest."
- **Not Door 020 again.** Both rooms use a tiled floor and take turns, so everything else is turned round:

| | Door 020, camera hall | Door 060, the Administrator |
|---|---|---|
| Where the player is | On the floor, stepping plate to plate | Outside the board, never on it |
| What you are doing | Getting yourself across | Stopping someone else getting out |
| What you tap | The plate you will move to | The tile that will be gone |
| The danger | Being seen: cameras, cones, a buzzer, back to the start | None. No sight lines, nothing watching, no alarm |
| The floor | Never changes | Falls away, piece by piece |
| The look | A dark security hall | A bright white room, a blinking cursor |

  Do not use cameras, cones, floor-plate clicks, red warning lights or a monitor helper in this room.
- **E.V.A.** Before: "He was made to keep you out. He is very good at it." *Leaves out:* who made him.
- **Sounds.** A tile dropping away, his soft step, a lock releasing, keys typing, a long low power-down.

---

### Door 060 as built
- Behind cell 060's door on ring 4, not above it: the room is the top of the tower in name only.
- A white room, the board in the middle inside a rail; the player walks round it and can tap further than usual (3.6 m). Exit tiles are teal with small open doors. A faint arrow shows his next step. UNDO and AGAIN on the near rail; the far wall counts deletes and the fewest.
- Stages: 5 by 5 (two ways out, 3 deletes), 6 by 6 (three, 4), 7 by 7 (four, 5). Each has many winning answers; one is stored. The test checks there is nothing shorter.
- The reveal is as planned. The exit door opens only after both lines have been spoken. A new Administrator voice setting in `audio.py`.
- Rules `tile_trap.gd`, `data/tile_trap.json`; script `admin_room.gd`.

## Puzzle kinds

| New kind | Door | Closest old one, and why it differs |
|---|---|---|
| Two walkers, one mirrored | 042 | 020: no cameras; one press moves two pieces |
| Jump and remove | 044 | 023: pieces jump and disappear, nothing slides |
| Colour flood | 046 | 022: spreading colour, not flipping neighbours |
| Placing watchers | 048 | 040: nothing bounces; you cover a whole floor |
| Pick the fake moving scene | 050 | 038: one impossible scene, not details that differ between two pictures |
| Fill a gap with copied shapes | 052 | 026: identical shapes fitted by outline, no picture |
| Turning blocks | 054 | 002: beads travel; nothing is connected |
| Follow the real one | 056 | 012: watch it move, no pairs to remember |
| Rolling block | 058 | 030: you steer a block that changes shape on the floor |
| Delete tiles to trap him | 060 | 020: you are not on the floor and nothing watches; you remove tiles to hold him in (see Door 060) |

## Evidence

Nine pieces: 041, 045, 047, 051, 053, 055, 057, 059, 060. Only 060's is needed to go on. All count toward ending D.

## Build order

1. **The bridge:** `worlds.json`, the empty prison with its landing and Door 041's cell, the third Doors tab, `replay.json`, the World 3 card, the new test suite, `bridge` and `shared` updated. Run `bridge`, `shared`, then `world=1` and `world=2` once. Commit.
2. **Ring 1 shell and Doors 041-045**, one commit each with its sounds, voice line, pictures and `world=3 only=N`.
3. **Ring 2 (046-050)**, **ring 3 (051-055)**, then **ring 4 (056-059)**, the same way. Run `world=3` after each ring.
4. **Door 060** in two commits: the three stages, then the reveal and card. Run `world=3`, `bridge`, then everything.

After each door add an "as built" note here and update `CLAUDE.md`.

### Step 1 as built
- The prison has the tower with its lens, ring 1 to walk on, rings 2 to 4 to look at, all twenty cell doors shut, and the arrival square. Door 041's lamp is lit. There is no door, room or lift yet, so there is no objective.
- Rings 3 and 4 are cheap shells with no bodies. All rings are always drawn: they are light enough.
- The yellow and budget checks for the prison are in `tests/suites/world_03.gd`, not `shared`.
- (Until Door 041 was built, the Doors screen opened on World 2 and a player's card said "All doors done".)

## Decisions

| Question | Decision |
|---|---|
| Is the password typed by hand? | **No.** One button. No keyboard step, and the reveal cannot be got wrong. |
| Does the Administrator have a body? | **No.** A lens, a red light and a voice. |
| Is he destroyed? | **No.** He is part of Voss and stays running. Worlds 4 and 5 may use him. |
| Is there a story reason Mara's game uses the word "Administrator"? | It was her game (Door 055). The program took its name from it. |
| Can the player lose at Door 060? | **No.** A stage starts again, finished stages stay. |
| New save format? | **No.** Flags, items and clues are enough. |
