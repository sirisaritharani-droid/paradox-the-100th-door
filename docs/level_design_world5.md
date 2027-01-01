> [!WARNING]
> **SPOILERS.** This design document gives away the story and the puzzle solutions of PARADOX: The 100th Door. If you want to play the game, play it first.
> This file holds all four endings.

# World 5: The Final Reality (Doors 081 to 100)

Read `story_bible.md` first. It wins over anything here. Planning only: no code yet.

## What World 5 is for

The bible says: **what the last door costs.** Behind Door 100 is Mara. She can leave only if someone stays inside in her place, and whoever stays is forgotten.

The player has had every other truth. He is Voss (World 1), Mara went through the door (World 2), part of him keeps making him forget (World 3), and the hooded figure is Mara, grown (World 4). World 5 puts them in one building, and then asks him what he will do.

- **Planted.** Things that belong to somebody who is being forgotten: a place with no cup, a photograph going blank, a drawing with a space where a person was.
- **Paid off.** Door 094 shows the price. Door 100 asks for it.
- **Nobody says the price aloud.** It is shown in Door 094 and seen again at Door 100, in a drawing.

## The shape of the world

One place: **the last corridor.** It is the lab corridor from World 1, the first thing the player ever walked down, with the other three worlds grown into it. Ten rows of two doors, and Door 100 alone at the far end. Doors 081 to 100 are behind them, in order.

Each room mixes two earlier worlds: concrete with ruin stone, a cell wall of screens in a child's bedroom, a "then" floor under a "now" ceiling. The corridor itself changes one row at a time, from the clean lab to all of it at once.

| Part | File |
|---|---|
| Scene | `scenes/worlds/world_05_final/final.tscn` |
| Root script | `scripts/worlds/world_05.gd` (a `ROOMS` dictionary, as World 4) |
| Builder | `tools/build_world_05.gd` with `tools/final_kit.gd` (uses the older kits for materials) |
| Test | `tests/suites/world_05.gd`, run with `world=5` |

Only the room the player is in is shown and lit: at most two real lights, no sun, no new heavy materials.

## Getting there, saving, replay, players, Doors

- **Go on.** `data/worlds.json` gets a world "5": `entry_flag` `world5_started`, `done_flag` `world5_complete`, `first_door` 81, `last_door` 100, an arrival spot at the near end of the corridor, and a `missing_hint`. The World 4 card then shows **Go on** by itself. Saves that already finished World 4 work unchanged: Door 080 already set `door_081_open`.
- **Unlocking.** As before: `door_0XX_open` turns the lamp green, using a door sets `door_0XX_entered`, each door's `complete` flag is the next door's `door_0XX_open`. Door 100's `complete` flag is `world5_complete`.
- **Saving.** Flags, items, clues, position. A half-done puzzle starts again after a quit, as in World 4.
- **Endings seen.** A replay puts the flags back, so endings cannot live in flags. Add `endings` (a list) and `last_ending` to the player's save, raise `SaveManager.VERSION`, and give old saves an empty list in `_upgrade()`. A replay keeps them, the same way it keeps evidence.
- **Players.** Profiles need no change. Each player has their own save, so their own endings.
- **Doors screen.** A fifth tab, 081-100. An entry in `data/replay.json` for every door.
- **Replaying Door 100.** It starts in front of the door with `door_100_open` set and nothing chosen. It does not use the automatic "finished, going back" of other replays: the ending plays out, then the real progress is put back, then the final card shows.

**As built:** the doors stand left and right in turn, 6 m apart, as in World 4, so that rooms never overlap.

## Rules for this batch

- Puzzles are simple, 2 to 5 minutes. 096, 098 and 099 may take 4 to 6.
- **082, 084, 089 and 097 are gentle:** small boards, a few moves, 1 to 2 minutes.
- No puzzle repeats one from Worlds 1 to 4. No reading, decoding or number codes.
- Every note is three short lines at most and clear on the first read.
- Every puzzle has **Undo** and **Again**, cannot be lost, and has a journal hint.
- Touch: taps only, big targets, no dragging, no timing, no walking to an exact spot.
- Scary rooms never fail or hurt. `calm_scares` softens them. No strobing.
- Yellow is Mara's and nothing else's.
- **Three knocks are never used** anywhere in World 5 except the last moment.
- One memory of Mara's behind every door.

## At a glance

| Door | Title | Kind | Memory (Mara) | Puzzle | Time |
|---|---|---|---|---|---|
| 081 | Goodnight, Doors | Story | She said goodnight to every door | None: touch each handle | 2 min |
| 082 | Cat's Cradle | Puzzle | String between her fingers, and his | Untangle: swap pins until no threads cross (gentle) | 1-2 min |
| 083 | One Thing Less | **Scary** | "Close your eyes. What did I take?" | None: the room loses things | 2-3 min |
| 084 | Hopscotch | Puzzle | Chalk squares on the path | Each square says how far you must jump (gentle) | 1-2 min |
| 085 | Marble Jars | Puzzle | One colour to a jar, or no tea | Sort marbles between jars | 3-4 min |
| 086 | The Tin | Story | Her tin of important things | None: put four things in | 2 min |
| 087 | Snowflakes | Puzzle | Folded paper and round scissors | Choose the snips that make the snowflake | 3-4 min |
| 088 | Who Is That | **Scary** | The day he came home with a beard and she hid | None: walk past the photographs | 2 min |
| 089 | Bath Islands | Puzzle | Flannels joined so the duck could walk | Join islands with the right number of bridges (gentle) | 1-2 min |
| 090 | Tea for Three | Story | A cup for him, one for her, one for the rabbit | None: lay the table | 2 min |
| 091 | The Kite | Puzzle | The windy day on the hill | Steer a kite while the wind pushes it | 3-4 min |
| 092 | Eleven Chairs | **Scary** | She counted the chairs to check he had not gone | None: walk the row | 2-3 min |
| 093 | Picture Dominoes | Puzzle | Dominoes with animals, all round the rug | Make a closed ring of matching ends | 3-4 min |
| 094 | Rubbed Out | Story | She rubbed him out, cried, and drew him back | None: move the paper figures | 2-3 min |
| 095 | The Last Time | **Scary** | "Don't say no again" | None: walk past your own voice | 3 min |
| 096 | Two Baskets | Puzzle, harder | The basket on a rope from the tree house | Raise and lower toys with two baskets | 4-5 min |
| 097 | Windows at Night | Puzzle, gentle | Counting lit windows on the drive home | Slide rows and columns round to match | 1-2 min |
| 098 | Up and Down | Puzzle, harder | The pedal bin she made into a drawbridge | Pedals raise some walls and lower others | 4-6 min |
| 099 | Do What I Did | Puzzle, hardest | "You go first. Then I'll be you." | Your earlier self walks your steps again | 5-6 min |
| 100 | The 100th Door | The end | All of them | None: choose | 3-5 min |

Eleven puzzles, five story rooms, four scary rooms. About 50 minutes.

## Door by door

### 081 Goodnight, Doors (story)

**Room:** the near end of the corridor, at night, lit teal from under each door.
**Do:** eight little doors in a child's room, one for each door she used to say goodnight to: the study, the shed, the lift. Tap each handle; its light goes out. The last one stays lit.
**Journal:** "Put the doors to bed."
**E.V.A.:** "You are very close now. I would like you to walk slowly."
**Clue (evidence):** a chalk tally on the last door. "Goodnight number 100. Not yet."
**Sounds:** soft latch, a light switching off.

**As built:** the eight doors stand round a small room; seven are tapped, and the eighth then reads as evidence.

### 082 Cat's Cradle (puzzle)

**Room:** ruin stone and a kitchen chair; glowing threads stretched between pins on a big frame.
**Puzzle (gentle):** tap two pins to swap their places. Solved when no two threads cross. Crossing threads show red-white, free ones pale teal. Two small frames: 5 pins (one swap) and 6 pins (two swaps). **Undo** and **Again**.
**Note:** "Swap the pins. No threads may cross."
**E.V.A.:** "You were better at this with her hands doing half."
**Sounds:** thread hum, pin click, a soft chord when a frame is free.

**As built:** two frames on one wall (5 pins, then 6); one swap, then two. Rules in `scripts/puzzles/thread_tangle.gd`, boards in `data/world5_puzzles.json`.

### 083 One Thing Less (scary)

**Room:** the bedroom from Door 004, complete. A game: one thing goes each time the player looks away.
**Do:** walk to the far door and back. The rabbit goes, then the lamp, then the bed, then the window. At the end the only thing left is the mark on the floor where each stood. The door out appears when the last thing is gone.
**Journal:** "Look around. Then look again."
**E.V.A.:** says nothing until the end: "I did not take them."
**Clue (evidence):** where the rabbit stood, a label: "This is what it is like."
**Sounds:** the room's hum thinning, one layer at a time.

**As built:** four things go in turn while unwatched; the label lies where the rabbit was. No sound but a soft one, so `calm_scares` changes nothing.

### 084 Hopscotch (puzzle)

**Room:** a chalk court on cracked concrete under a "then" sky.
**Puzzle (gentle):** a 4 by 4 court. Each square has one or two big dots: from there you jump exactly that far, up, down or sideways. Tap a lit square to jump. Get to the square marked with a house: four jumps. **Undo** and **Again**.
**Note:** "Jump as far as the dots say."
**Sounds:** chalk scuff, landing, a small cheer at home.

**As built:** one 4 by 4 court on the wall, four jumps to the house. Rules in `scripts/puzzles/hop_court.gd`.

### 085 Marble Jars (puzzle)

**Room:** a windowsill in a prison cell, screens behind showing rain.
**Puzzle:** six jars, four colours (teal, rose, white, slate; never yellow), four marbles each, two empty jars. Tap a jar, then another: the top marble moves if the other jar is empty or has the same colour on top. Each colour also carries its own mark, so colour is never the only clue.
**Note:** "One kind to a jar."
**Sounds:** glass on glass, a full jar ringing.

**As built:** six jars on a sill, four kinds of four. Rules in `scripts/puzzles/marble_jars.gd`.

### 086 The Tin (story)

**Room:** a small dark room, one biscuit tin on a table. Around it, one thing from each earlier world: the marble, the clay sun, the paper badge, the wooden rabbit.
**Do:** tap each to put it in. Each plays a one-second sound from its own world. Close the lid.
**Journal:** "Keep the important things."
**E.V.A.:** "She called it the tin of things that must not get lost."
**Clue (evidence):** inside the lid: "Daddy is too big for the tin."

**As built:** the marble, the clay sun, the paper badge and the wooden rabbit on four stands; the lid's writing can be read while it is open.

### 087 Snowflakes (puzzle)

**Room:** a paper-white room with snow falling inside a ruin.
**Puzzle:** a folded paper triangle on the table, a finished snowflake on the wall. Tap notches along the fold to cut or mend. A small unfolded preview changes at once. Three snowflakes: 2, 3 and 4 cuts.
**Note:** "Make yours look like hers."
**Sounds:** scissors, paper unfolding.

**As built:** three snowflakes (2, 3, 4 cuts). Left-edge cuts make diamonds, right-edge cuts make rounds, so the two are told apart. Rules in `scripts/puzzles/snow_cuts.gd`.

### 088 Who Is That (scary)

**Room:** a long hallway hung with photographs of the player and Mara.
**Do:** walk to the end. As each is passed, the man in it goes pale, then blank. The child in the pictures turns her head to look for him. At the end is a mirror: the player's reflection is a moment late, then arrives.
**Journal:** "Walk to the mirror."
**E.V.A.:** "I still know who you are."
**Clue (evidence):** the back of the last frame: "Who is that man? M."
**Sounds:** frames creaking, a child's "Daddy?" very quietly, once.

**As built:** four photographs, then the mirror. The child's "Daddy?" is the recording from Door 037.

### 089 Bath Islands (puzzle)

**Room:** a flooded ruin court with tiles like a bathroom.
**Puzzle (gentle):** two small boards, 4 islands then 5, each with one or two big dots (one island on the second board has three), five bridges at most. Tap two islands in a line to lay a bridge; tap again for a second; a third tap takes them up. Each island needs as many bridges as dots, none may cross, and all must join. An island turns calm teal when it is right. **Undo** and **Again**.
**Note:** "Every dot needs a bridge."
**Sounds:** a plank on water, a duck.

**As built:** two ponds (4 islands, then 5), each with one answer. A ring round an island means it has its number. Rules in `scripts/puzzles/duck_bridges.gd`.

### 090 Tea for Three (story)

**Room:** the kitchen, half then and half now, a line down the middle.
**Do:** set the table. Three cups are there: the big one, the small one, the rabbit's. Put them out. In the "now" half a grown woman's chair is pulled out; the big cup slides to it, then there is no cup for him.
**Journal:** "Lay the table."
**E.V.A.:** "There were always three."
**Clue (evidence):** under the saucer, in adult letters: "I still take it the way you made it. M."
**Sounds:** china, a kettle.

**As built:** the cups are on a tray by the wall. Once all are out the big one slides to the pulled-out chair; the saucer it left can then be read.

### 091 The Kite (puzzle)

**Room:** a hill inside a concrete hall, wind lines drawn in the air.
**Puzzle:** a 6 by 6 sky on a big board. Tap an arrow to move the kite one square; then the wind pushes it one square the way the flag points. The flag turns a quarter after every move, in a shown order, so the next three winds can be seen. Pass three ribbons and reach the post. Trees block; a blocked push does nothing.
**Note:** "You move, then the wind moves you."
**Sounds:** kite cloth, gusts.

**As built:** one sky on the far wall, an arrow on each side of it, and this wind with the next two beside it. Ribbons count when the kite passes them, pushed or flown. The shortest way is eleven moves. Rules in `scripts/puzzles/kite_sky.gd`.

### 092 Eleven Chairs (scary)

**Room:** a white corridor with eleven chairs in a row. On each, a lab coat sitting upright with no one in it.
**Do:** walk past. Each coat turns slightly to follow. The twelfth chair is empty and pulled out. Walking past it, not sitting, opens the door.
**Journal:** "Walk to the end. You need not sit."
**E.V.A.:** "You were faster than any of them."
**Clue (evidence):** a card on the eleventh chair: "Do not sit down and think about it. That is when you decide to forget."
**Sounds:** cloth, chair creaks.

**As built:** the chairs stand along the left wall, the twelfth pulled out into the way. The card stands on the floor against the eleventh. Coats turn up to 40 degrees, 18 with `calm_scares`, and the sounds are quieter.

### 093 Picture Dominoes (puzzle)

**Room:** a rug on a ruin floor under cell lights.
**Puzzle:** eight dominoes, each with two animals. Tap one, then a place on the ring; tap a placed one to turn it, tap it again to take it back. Touching ends must be the same animal all the way round.
**Note:** "Same animal meets same animal."
**Sounds:** wood clacks, a closing chime.

**As built:** the rug hangs on the far wall with the dominoes in two stacks beside it. Five animals, told apart by shape and colour; two dominoes are doubles, because eight different pairs cannot close a ring. A teal dot shows where two neighbours agree. Rules in `scripts/puzzles/domino_ring.gd`.

### 094 Rubbed Out (story: the price)

**Room:** her big drawing fills one wall: a steel door, a tall man, a girl in yellow. Two large paper figures stand in front, his and hers. The door in the drawing has room for one.
**Do:** move a figure into the doorway. The other one steps out into the daylight side of the drawing. The one inside is rubbed out, line by line, and the one outside looks around, finds the space, and does not know what it was. Move them back and try the other way: the same thing happens to whoever is in the door.
**Journal:** "Who goes in the door? Try both."
**E.V.A.:** "I left that part out. I am sorry."
**Clue (evidence):** on the corner: "One in, one out. The one in gets forgotten."
**Sounds:** eraser on paper.

**As built:** the drawing fills the far wall and the two paper figures stand in front of it. Tapping one walks it into the doorway; tapping either again puts both back. The corner can be read once somebody has been rubbed out. E.V.A. speaks after both have been tried.

### 095 The Last Time (scary)

**Room:** the end of a run: the corridor in red-grey emergency light, Door 100 drawn on the wall.
**Do:** walk its length. Speakers play the player's own voice from earlier runs: "No." "Not yet." "Shut it." "Let me forget." Screens show his back walking away. The last speaker is silent and waits. Walk past it.
**Journal:** "Keep going."
**E.V.A.:** "That is what happened. It is not what has to."
**Clue (evidence):** tape label: "Run 11. He said he would be braver next time."
**Sounds:** tape hiss, his voice (`bm_george`, as Tape 11).

**As built:** four speakers each with a screen beside it, then a fifth with no screen and a slow red lamp. The tape label is under it. With `calm_scares` the light is dimmer, the lamp holds still and the hiss is quieter.

### 096 Two Baskets (puzzle, harder)

**Room:** a two-floor ruin with a pulley, a basket at the top and one at the bottom.
**Puzzle:** get the rabbit (weight 7) down. With it at the top are three toys: a ball (1), a duck (2) and a block (3). Rope rule: the heavier basket goes down and the lighter one comes up, but only when the difference is exactly 1. Otherwise the lever does not budge. Put things in and take them out by tapping, then pull the lever. Seven pulls:

| Pull | Goes down | Comes up |
|---|---|---|
| 1 | ball | nothing |
| 2 | duck | ball |
| 3 | ball | nothing |
| 4 | block | duck |
| 5 | duck | ball |
| 6 | ball | nothing |
| 7 | rabbit | ball, duck and block |

**Note:** "Heavy goes down. Only by one."
Weights are shown as that many big dots. The journal hint walks through the pulls.

**As built:** the two floors are two ledges on the far wall, with the lever between the baskets and a count of pulls. Things move between a ledge and the basket on that floor with one tap each. The journal has a hint for the duck, the block and the rabbit, spelling out every pull from the start. Seven pulls is the fewest. Rules in `scripts/puzzles/two_baskets.gd`.

### 097 Windows at Night (puzzle, gentle)

**Room:** a dark car-window view of the facility, a 3 by 3 wall of windows.
**Puzzle (gentle):** a 3 by 3 wall of windows, some lit. Tap an arrow to slide a whole row or column round by one. Match the small picture of home. Two pictures: two slides, then three. **Undo** and **Again**.
**Note:** "Slide the lights until it looks like home."
**Clue (evidence):** in the last window: "That one is us. We are still up."

**As built:** the nine windows fill the middle of the far wall with an arrow at each end of every row and column, and the picture of home hangs beside them. The first picture stays done if you quit. The last window can be looked into once both are matched. Rules in `scripts/puzzles/window_slide.gd`.

### 098 Up and Down (puzzle, harder)

**Room:** a floor of blocks that stand up or lie flat, half ruin stone, half screen.
**Puzzle:** walk the rabbit on a 6 by 6 board with arrow buttons. Some squares hold a pedal with a shape (circle or square). Stepping on one raises all blocks of that shape and lowers the other. Reach the basket.
**Note:** "A pedal lifts one shape and drops the other."

**As built:** the floor is drawn on the far wall with an arrow on each side. Circles are rose and squares teal; a standing block fills its square, a flat one is an outline, and a pedal is a small button of its shape. The shortest way is 17 hops with three changes, and there is no state from which the basket cannot be reached. Rules in `scripts/puzzles/pedal_floor.gd`.

### 099 Do What I Did (puzzle, hardest)

**Room:** a floor grid with two doors held shut by two pressure plates, and the teal light of the Chrono Core.
**Puzzle:** walk with arrow buttons. Press **Remember** and you are back at the start, and your earlier self walks the same steps again, one step each time you take one, then stands where it ended. Use it to hold a plate while you walk on. Three rooms: one plate; a plate each way; and one where the earlier self must open the way, then stand on the far plate.
**Note:** "First you. Then you again, helping."
**E.V.A.:** "Twelve of you. I never saw one of you wait for another."
**After:** `door_100_open`.

**As built:** the three rooms are drawn in turn on the far wall, with arrows, a Remember button and a count of the room. Plates and gates share a shape and colour (circle rose, square teal). Room two needs you to be remembered twice. Finished rooms stay finished if you quit. Door 100 has no lamp and is still shut. Rules in `scripts/puzzles/echo_grid.gd`.

### 100 The 100th Door

See below.

## Door 100

### The threshold

A small bare room with Door 100 in a free-standing steel frame. Behind the player is the way out: the corridor, and at its far end daylight under the facility's front door.

Five small lamps sit by the frame, one for each world. A lamp is lit if all that world's evidence has been found. Tapping a dark lamp says that world's `missing_hint`. Nothing else is said about them. The player may leave by the menu, replay doors, and come back.

### Opening it a little

The player taps the handle. The door opens a hand's width. Yellow light. Mara's voice, grown:

> "You always stop here."

On the floor lies her drawing from Door 094, one figure in the doorway rubbed out. Nobody says what it means.

E.V.A.: "I was built to stop you here. I will not. This one is yours."

Now the player chooses. Nothing is timed and nothing is labelled with an ending's name. Each choice asks once more, with **Not yet** as the other answer.

| What the player does | The question | Ending |
|---|---|---|
| Walks back down the corridor to the front door | "Leave?" | **A. Freedom** |
| Taps the face of the door, to push it shut | "Close it?" | **B. Repetition** |
| Taps the handle again, to open it all the way | "Open it, and stay?" | **C. Truth** (the main ending) |
| Takes the second handle, on the frame | "Close it together?" | **D. Unknown** (only with all evidence) |

**C needs nothing.** Every player can reach it, and A and B too. The door cannot be failed, locked or missed.

**D** needs every piece of evidence in all five worlds. When it is all found, the fifth lamp's light runs round the frame after the door opens, a second handle shows on the near side, and Mara says: "You kept all of it. Then no. Not like that." The other three choices stay, so a player with everything can still see them.

No choice made before Door 100 changes which endings are offered. The evidence is what the earlier worlds count for.

### A. Freedom

The door stays a hand's width open behind him. He walks up the corridor; with each door passed its lamp goes out. The front door opens onto plain morning. E.V.A.: "You may go. I will keep the light on." Outside, he stops, as if he has left something on, cannot think what, and goes on. Fade to white.

### B. Repetition

He pushes it shut. The click. The frame goes dark and the lights of the corridor go out one by one toward him. Then the first room: the bed, the terminal, Door 001, from the first night. A tape starts on its own, in his voice: "Session twelve. If you are hearing this, then I have forgotten it again." Cut to black.

This is a picture of a reset, not a real one. **The save is not reset** and no progress is lost.

### C. Truth

1. He opens the door all the way. Far back in the dark behind it stands Door 001. In front of it is Mara, twenty-four, in the yellow coat. She holds the rabbit by one ear.
2. She steps out past him. At the way out she looks back at him politely, as at someone she does not know, and goes. **Mara leaves.**
3. **He stays.** He goes through, and Door 100 closes behind him. There is one thing left in the dark: **Door 001, seen from the other side** from the one he woke on.
4. Behind it, someone wakes up in the dark: a breath, the cot creaking, a small confused sound.
5. One prompt: **Knock.** Each tap is one knock. They are the three knocks of the game's first minute, the same recording (`knock`), split into its three hits.
6. After the third knock there is no word, no music, no line from E.V.A. Black. Four seconds of silence. Then the card.

The third knock is the last sound of the story. Nothing is added to explain it.

### D. Unknown

Mara refuses the trade: nobody takes anybody's place. She puts her hand on the handle inside. He puts his on the handle on the frame. "Together, Dad," she says, and the door shuts from both sides. The frame goes quiet and its light dies. He still knows her name. E.V.A.: "The machine is closed. I do not know the rest." Fade. What happens to the two of them is not shown.

### Door 100 as built

- The door stands in the far wall of a bare room at the end of the corridor, not free-standing, so that there can be a real dark behind it. The room, the front door and all four endings are in `scripts/interaction/threshold_room.gd`.
- The front door is locked until Door 100 has been opened a little, so nobody leaves without having been asked.
- The lamps along the corridor go out as he walks back towards the front door, and light again if he turns round.
- Her drawing is lying in the room from the start. It can be read, and is not evidence.
- The first room in B is World 1's own, loaded from `laboratory.tscn` with the power off. "TAPE 12" is on the bedside table.
- C: the door closes behind him, and the only thing he can use is Door 001. Quitting there comes back to the choice.
- D: "He still knows her name" is left out. The bible does not say it.
- A replay of Door 100 never sets `world5_complete`; the ending is noted in the save (`Endings.see`), then the real progress is put back, then the card shows.
- The card is `scripts/ui/final_card.gd`: straight after an ending it has only "Go on", to the credits (`data/credits.json`); after them "See another ending", "Credits" and "Back to the menu".

## The final card

Shown after any ending, and on Continue from a finished game.

- The ending's name, large: **Freedom**, **Repetition**, **Truth** or **Unknown**.
- **Time:** total time of the real game, up to the first ending. Replays add nothing.
- **Evidence:** x of y in all, with each world's x of y below it. A world with missing pieces shows its `missing_hint`.
- **Endings seen:** n of 4, with the names of those seen. Unseen ones are not named.
- **See another ending:** replays Door 100.
- **Back to the menu.** The Doors screen there replays any door, to find what was missed.

It replaces the "World n is complete" card for World 5 only. No "doors left", no "Go on".

## Puzzle kinds

| New kind | Door | Closest old one, and why it differs |
|---|---|---|
| Untangle threads | 082 | 034: you move pins, you draw no line |
| Jump-length maze | 084 | 044: nothing is removed; the square sets the distance |
| Sorting into jars | 085 | 054: single marbles move between stacks, no turning |
| Snowflake cuts | 087 | 074: you cut a folded shape, no order of covering |
| Bridges between islands | 089 | 002: you add links to counted islands, nothing turns |
| Kite in the wind | 091 | 014: a second push after every move, known ahead |
| Domino ring | 093 | 026: matching ends in a loop, no picture to rebuild |
| Two baskets on a rope | 096 | 032: you are moving things, not finding a heavy one |
| Sliding rows round | 097 | 023: whole rows wrap round, no gap |
| Pedals and blocks | 098 | 060: walls rise and fall as you step; nothing is chasing |
| Your earlier self | 099 | 042: the copy is your own past walk, not a mirror |

Each has its rules in `scripts/puzzles/` with no drawing code, its levels in `data/`, a view in `scripts/ui/`, and a solver test that finds a solution for every level.

## Evidence

Nine pieces: 081, 083, 086, 088, 090, 092, 094, 095, 097. All are optional for ending C and required for D, together with the earlier worlds' pieces. The `world=5` and `bridge` tests must check that **every** evidence clue in the game, from all five worlds, can be found again in a replay of some door, so ending D is never closed for good.

## Sounds and voices

Each door makes its own sounds and lines with `tools/asset_gen/audio.py`. E.V.A. as always (`bf_emma`, `en-gb`, 0.82). His tape voice as Tape 11 (`bm_george`). Grown Mara needs one new adult voice (`bf_isabella`), used in Doors 095 and 100 only; the child lines use the child recipe.

## Decisions

| Question | Decision |
|---|---|
| Which is the main ending? | **C, Truth.** It holds the bible's last image and needs nothing. |
| What if the player wants to choose before opening? | They can: A is walking away at any time. B and C need the door opened a little first. |
| Do earlier choices change the ending? | **No.** There were none. Door 100 is the choice; evidence unlocks D. |
| Does D replace C? | **No.** It adds a fourth choice. |
| Does B erase the save? | **No.** |
| Is Door 100 a puzzle? | **No.** The hardest puzzle is 099. |
| How many times must the last puzzle be done to see other endings? | Once. Replay starts at the threshold. |
| What if evidence was missed? | Replay the door from the Doors screen; it is kept. |
| Do the story bible's lines change? | **No.** |
| Can the player lose anywhere? | **No.** |

## Build order

1. **The bridge:** `worlds.json`, the empty corridor with Door 081's room, the fifth Doors tab, `replay.json`, the save change for endings, the new test suite, `bridge` and `shared` updated. Run all tests once. Commit.
2. **Doors 081-090**, one commit each, with sounds, voice line, journal hints, pictures and `world=5 only=N`.
3. **Doors 091-099** the same way. Run `world=5`.
4. **Door 100** in three commits: the threshold with A and B; ending C; ending D and the final card.
5. The test plays C through, then replays Door 100 for A, B and D (D with all evidence, and checks it is not offered with one piece missing). Then run everything.

After each door add an "as built" note here and update `CLAUDE.md`.
