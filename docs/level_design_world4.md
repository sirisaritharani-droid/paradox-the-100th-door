> [!WARNING]
> **SPOILERS.** This design document gives away the story and the puzzle solutions of PARADOX: The 100th Door. If you want to play the game, play it first.
> Door 080 gives away World 4's reveal.

# Level design: World 4, Doors 061 to 080 (The Broken Timeline)

Read `story_bible.md` first. Nothing here may contradict it. The rules of the earlier level plans still hold (one memory per door, E.V.A. never lies, yellow is Mara's, scary rooms never fail the player).

## What World 4 is for

The bible says: **the Stranger and the child are the same person.** Mara went in at seven and has been inside for seventeen years. The player remembers only the child. World 4 puts "then" and "now" side by side, so the player can see that the hooded figure in the raincoat does the child's small habits.

- **Planted.** A yellow coat too big for a child and then not too big. Height marks that carry on past seven. The same way of holding her rabbit (by one ear). Two knocks, a wait, then one.
- **Paid off.** Door 080.
- **Not revealed here:** what Door 100 costs (World 5).

## The Chrono Core

A small glass core in a steel stand, lit teal and white. The player finds it in Door 061. In a room with a stand, **tapping the stand swaps the room between now and then** (seventeen years ago). The player stays where they stand.

- **Now** is slate grey, cracked, cold light. **Then** is sage green and pale rose, soft light. No yellow or orange in either, so it is always clear which one you are in and yellow stays hers.
- **What you do then is still there now.** A thing moved, planted or put away in the past shows the result in the present. Nothing done now changes then.
- A stand is always somewhere that is clear in both times, so a swap can never trap the player. A swap is never timed.
- Not every room has a stand.

## The shape of the world

`scenes/worlds/world_04_timeline/timeline.tscn`, root script `scripts/worlds/world_04.gd`, built by `tools/build_world_04.gd` with pieces in `tools/time_kit.gd`. **One long hallway**, the house hallway stretched until it is a street long, with twenty doors, odd numbers on the left, even on the right. A room lies straight behind each door. A door opens when its lamp is lit; solving the room and stepping back into the hall lights the next one. Only the room being stood in or entered is drawn. No sun light; at most two real lights in a room.

**Unlocking, saving, replay.** As World 3: `door_0XX_open`, `door_0XX_entered`, each door's `complete` flag is the next door's `door_0XX_open`. Door 080's is `door_081_open`, with `world4_complete`. No new save fields. Which time a room is in is not saved: a room is always "now" when it is loaded. Replay entries in `data/replay.json`.

## Rules for this batch

- **Simple.** 2 to 5 minutes each. The goal is a picture. No reading and no decoding.
- **Undo or Start again** wherever a move can go wrong. A wrong move never costs an earlier step.
- **Touch.** Only taps on big targets. No drag, hover, quick reaction or exact spot.
- **No puzzle copies one from Worlds 1 to 3.** See "Puzzle kinds".
- **Every note is clear on the first read.**
- Every door has its own sounds and one E.V.A. line (`bf_emma`, `en-gb`, speed 0.82).

## At a glance

| Door | Title | Kind | Memory (Mara) | Puzzle kind | Time |
|---|---|---|---|---|---|
| 061 | The Core | Story | "Do it again from the start" | None: take the core, try it | 2 min |
| 062 | Floor Is Water | Puzzle | Stepping across the kitchen on cushions | Cross by swapping times | 3 min |
| 063 | Bean Pots | Puzzle | Beans in cups on the sill | Plant then, climb now | 2-3 min |
| 064 | Someone Still | **Scary** | She stood very still in doorways | None: walk the room | 2 min |
| 065 | Safe Places | Puzzle | "Somewhere it will still be when I am big" | Hide then what must survive | 3-4 min |
| 066 | Taller | Story | A pencil line on the door frame each birthday | None: look at both frames | 1-2 min |
| 067 | The Little Engine | Puzzle | Her train always went in one order | Shunting with a siding | 3-4 min |
| 068 | Waiting Up | **Scary** | Listening for his key at night | None: answer the knock | 2 min |
| 069 | The Kitchen Clock | Puzzle | Holding the little wheels while he mended it | Gear train | 3-4 min |
| 070 | One Coat | Story | Both of them inside his raincoat | None: take the photograph | 2 min |
| 071 | Plate Stack | Puzzle | Stacking her toy plates biggest to smallest | Flip the top of a stack | 3 min |
| 072 | Mixing Blue | Puzzle | Making "the right sky" in a jar | Mix paints to a shown colour | 3 min |
| 073 | The Night Before | **Scary** | The dream where every clock ran backwards | None: walk against the clocks | 2 min |
| 074 | Potato Prints | Puzzle | Stamping shapes one over another | Choose the stamping order | 3-4 min |
| 075 | The Long Drawing | Story | A drawing added to every year | None: walk its length | 2 min |
| 076 | Last Button | Puzzle | The button game she always won | Take one to three, leave the last | 2-3 min |
| 077 | Both Doors | **Scary** | Calling for him from the other room | None: follow the voice | 2 min |
| 078 | Tidy the Shed | Puzzle | Pushing boxes to make her den | Push crates into place | 4-5 min |
| 079 | The Raincoat Hook | Story | "Leave it low so I can reach" | None: hang the coat | 1-2 min |
| 080 | The Timekeeper | Final challenge | "I don't want to get big if you won't know me" | Three stages: swap, plant, gears | 8-10 min |

## Door by door

Each door has three objectives: **Open Door 0XX**, the thing to do, and **Come back out to the hall**. Door 080 has one per step.

### Door 061: The Core (story, 2 min)
- **Room.** A small study. Now: a fallen beam and rubble across the middle, and nothing to do but the stand. Then: the study whole, his chair, her drawing on the desk.
- **Do.** Take the core from the shelf by the door, set it in the stand, tap the stand. Walk through, past where the beam was, and pick up her drawing. Its note is kept.
- **Journal.** "Put the core in the stand and go back." "Get her drawing from the desk." **E.V.A.** "That was a good evening. You should not stay long."
- **Clue** `evidence_two_of_us`: "A drawing of a man and a girl. She has written: Do it again from the start."
- **Sounds.** A core set in its cradle, the swap (a soft rush and a chime), a clock.

### Door 061 as built
- A study 7 m by 8 m. The core is on a ledge by the door. The stand then swaps the room; the beam is only in "now".
- Once the drawing is taken the room loads as "then", so nobody can be left behind the beam. A player found behind it unsolved is put back by the door.
- Scripts `time_room.gd` (all World 4 rooms), `time_group.gd`, `study_room.gd`. Sounds `time_shift`, `core_set`, `bed_study`.

### Door 062: Floor Is Water (puzzle, 3 min)
- **Room.** A long kitchen. The floor is broken into gaps, and the gaps are different in the two times. Three stands stand on islands that are safe in both.
- **Puzzle: cross by swapping times.** You cannot step into a gap (an unseen edge stops you). Swap at a stand, walk to the next stand by whichever floor is there, and reach the far side.
- **Journal.** "Get across the floor." Hints "Swap at a stand and look where the floor goes." **E.V.A.** "The floor was never water. You both agreed it was."
- **Sounds.** Splashless: a wooden creak, a cushion thump.

### Door 062 as built
- A kitchen 5.4 m by 12 m, floor in 1 m tiles, 5 across and 9 long. A stand works only from its own tile, so a swap never leaves the player over a gap.
- The way across needs all three stands and at least three swaps. Crossing mends the floor in both times.
- Rules `two_floors.gd`, script `floor_room.gd`. Sounds `plank_creak`, `cushion_thump`, `bed_floor`.

### Door 063: Bean Pots (puzzle, 2-3 min)
- **Room.** A sill garden below a high shelf that holds a key-shaped peg.
- **Puzzle: plant then, climb now.** Then: three empty pots in a row and three seeds marked with a picture of how tall they grow (one leaf, two, three). Tap a seed, tap a pot. Now: each seed has grown to its height. A vine is a step only if it rises one step above the one before it, so the stairs must go low, middle, high toward the shelf. Tap the peg once they do. **Start again** digs all three up.
- **Journal.** "Make a way up to the shelf." **E.V.A.** "You measured them every morning. Both of you."

### Door 063 as built
- A room 7 m by 7 m with four pots (not three: with three the answer was obvious), on crates 0, 1, 0 and 2 steps high. Seeds do not run out.
- Vine tops must be 1, 2, 3 and 4 steps high towards the shelf, so the answer is one, one, three and two leaves. The peg is then tapped from the floor.
- Rules `bean_pots.gd`, script `pot_room.gd`. Sounds `seed_pat`, `peg_lift`, `bed_garden`.

### Door 064: Someone Still (scary, 2 min)
- **Room.** A dim corridor room with two stands. Now: empty. Then: empty. Each swap back to now, a hooded figure in a yellow raincoat stands a little nearer, very still, in a doorway.
- **Do.** Swap, walk to the far stand, swap again. At the third "now" the figure is gone and the far door is open; a wooden rabbit sits where it stood.
- **Never fails.** The figure never moves while looked at, never touches. Calm scares: no sting.
- **Journal.** "Go to the far end." **E.V.A.** "She only wants to be seen." **Sounds.** Cloth, one low note.
- **Clue** `evidence_rabbit_ear`: "A wooden rabbit, left on the floor. One ear is worn smooth, as if somebody always carried it by that ear."

### Door 064 as built
- A corridor 6 m by 14 m with a shut door near the far end and two stands. The stand just used says to try the other one.
- The figure is at the far door the first time back and halfway down the second, and only moves during a swap. No sting; a cloth rustle and a low note.
- Script `still_room.gd`. Sounds `still_note`, `bed_still`.

### Door 065: Safe Places (puzzle, 3-4 min)
- **Room.** A bedroom. Now: ruined, and it shows what happened to each place (the shelf fell, the floor hole flooded, the window seat is fine, and so on).
- **Puzzle: hide what must survive.** Then: three treasures and six places. Tap a treasure, tap a place. Now: a treasure is still there only if its place is still standing and dry, and is big enough for it (shown by shape). Save all three. **Start again** takes them back.
- **Journal.** "Hide her three treasures so they are still here now." **E.V.A.** "She asked you to promise. You did."

### Door 065 as built
- A bedroom 7 m square. White pads show how big a place is. Pick a treasure up, tap a place; a place holds one thing, and a treasure can be picked up again.
- The window seat, wall nook and drawer last; the high shelf falls, the floorboard floods and the bed collapses. Only one way of hiding all three is safe.
- Rules `safe_places.gd`, script `hide_room.gd`. Sounds `toy_lift`, `toy_stow`, `bed_hide`.

### Door 066: Taller (story, 1-2 min)
- **Room.** A doorway with height marks. Then: seven marks, the last new. Now: the same frame, and above the seven, more marks in yellow crayon, up to a grown woman's height.
- **Do.** Swap, look at the marks in both times.
- **Journal.** "Look at the door frame, then and now." **E.V.A.** "I did not see who made the new ones."
- **Clue** `evidence_marks`: "Seven pencil marks in your handwriting. Above them, ten marks in yellow crayon."

### Door 066 as built
- A room 5 m by 6 m with a white door frame standing in it. The marks on the right post are tapped once in each time, in either order.
- Script `height_room.gd`. Sounds `pencil_tick`, `bed_marks`.

### Door 067: The Little Engine (puzzle, 3-4 min)
- **Room.** A toy railway on a low table with one siding. Now: the old train, faded, stands in the order she left it. Then: the cars are mixed.
- **Puzzle: shunting.** Tap **Pull in** to move the front car of the line into the siding, **Push out** to move the last car in the siding to the new line. Make the new line match the old train seen now. The siding holds three. **Undo** and **Start again**. Shortest is about 10 moves.
- **Journal.** "Put her train in the order it is in now." **E.V.A.** "The bell always went last."

### Door 067 as built
- A table 3.4 m wide: the waiting line nearest, the siding in the middle, the new train at the back, each read left to right. Four posts: Pull in, Push out, Undo, Again.
- Twelve moves at the shortest, and the siding is filled once. Any car may be pushed out; Undo takes it back.
- Rules `shunting.gd`, script `engine_room.gd`. Sounds `wagon_roll`, `toy_bell`, `bed_engine`.

### Door 068: Waiting Up (scary, 2 min)
- **Room.** A hall-end bedroom at night. Then: a child's bed with the covers thrown back, a lamp. Now: bare frame, dark.
- **Do.** Knocks come from the wardrobe: two, a wait. Knock back once. Swap. The wardrobe is now open in the other time. Look inside.
- **Never fails.** **Journal.** "Answer the knocking." **E.V.A.** "Two, and then you do one. That is how it goes."
- **Clue** `evidence_one_more`: "Scratched inside the wardrobe: I did two. You do one. I am still waiting."

### Door 068 as built
- A bedroom 7 m by 8 m. The knocks only come in "now", two and a pause, and stop for good once answered. The wardrobe is then open in "then". Calm scares makes the knocks soft.
- Script `waiting_room.gd`. Sounds `wardrobe_knock`, `bed_waiting`.

### Door 069: The Kitchen Clock (puzzle, 3-4 min)
- **Room.** The kitchen clock's works, opened out on the wall. Now: the clock is stopped and its gear pegs are bare. Then: four gears lie in the tray.
- **Puzzle: gear train.** Take gears then, fit them on pegs. A gear turns the next only if their edges touch. Join the winding wheel to the hand wheel. Two of the gears are needed in the right places; the sizes are plain to see. Tap a fitted gear to take it off. Swap to now and the clock runs.
- **Journal.** "Make the clock go." **E.V.A.** "You let her hold the small ones."

### Door 069 as built
- The clock's board is on the back wall with the red winding wheel, the blue hand wheel, four pins (two are spares) and the gears on a table at the left.
- The large gear on the upper left pin and the middle one on the next join the wheels. The clock starts when the room comes back to now. A gear cannot be put where it would overlap.
- Rules `gear_train.gd`, script `clock_room.gd`. Sounds `gear_click`, `clock_start`, `bed_clock`.

### Door 070: One Coat (story, 2 min)
- **Room.** A porch. Then: rain on the window, his yellow raincoat on a hook, a camera on a stool. Now: the hook is empty.
- **Do.** Press the camera then. Swap. Now, the photograph lies on the stool.
- **Journal.** "Take the picture, then find it." **E.V.A.** "There is one coat. I have only ever seen one."
- **Clue** `evidence_one_coat`: "A photograph. One yellow raincoat, two faces in the hood. On the back: Us, the last wet Sunday."

### Door 070 as built
- A porch 7 m by 6 m. The camera and the photograph share one stool. There is no photograph in "now" until the picture is taken.
- Script `porch_room.gd`. Sounds `camera_shutter`, `bed_porch`.

### Door 071: Plate Stack (puzzle, 3 min)
Toy plates of five sizes. Tap a plate and it and all above it flip over as one. Biggest at the bottom. Undo. Then/now: the picture of the finished stack is only on the wall then. **E.V.A.** "She never let you help with the last one."

### Door 071 as built
- A room 6 m square. Five plates on a low table, the picture of the finished stack on the wall in "then" only. Undo and Again posts.
- Five flips at the fewest. Rules `flip_stack.gd`, script `plate_room.gd`. Sounds `plate_clack`, `bed_plates`.

### Door 072: Mixing Blue (puzzle, 3 min)
Three jars (blue, white, green). Each tap pours one scoop. Match the sky painted then. Empty jar starts again. **E.V.A.** "Three blue, one white. You forgot once. She noticed."

### Door 072 as built
- A painting table. Her sky and your mixture hang side by side in "then", in flat colour so a match looks the same. The jar holds eight scoops; an Empty post starts over.
- The answer is three blue to one white, no green. E.V.A.'s line comes after it is solved, since it tells the answer.
- Rules `sky_mix.gd`, script `sky_room.gd`. Sounds `scoop_pour`, `jar_empty`, `bed_paint`.

### Door 073: The Night Before (scary, 2 min)
A passage of clocks running backwards. Walking forward swaps the room on its own, slowly, with a warning chime; nothing can hurt. **Clue** `evidence_backwards`: "All the clocks say the same minute. It is the minute the machine was switched on."

### Door 073 as built
- A passage 6 m by 16 m with twelve clocks and a big one at the end; no stand. A chime, then two seconds later the room swaps, at three marks.
- Tapping the last clock stops them all at 11:47 and keeps the note. Calm scares makes the chime soft.
- Script `night_room.gd`. Sounds `night_chime`, `clocks_stop`, `bed_night`.

### Door 074: Potato Prints (puzzle, 3-4 min)
Four stamps, each covering part of a paper. Later stamps cover earlier ones. Tap stamps in the order that makes the picture shown. Start again. **E.V.A.** "The one on top is the one you remember."

### Door 074 as built
- Four stamps (red, blue, green, purple), each with a card above it showing the squares it covers. Her picture hangs beside the paper in both times.
- Only one order makes it (purple, blue, red, green); the test checks this. Undo takes back the last print.
- Rules `potato_prints.gd`, room `potato_room.gd`. Sound `potato_stamp`.

### Door 075: The Long Drawing (story, 2 min)
A paper along the wall. Then: it ends at seven. Now: it goes on, the figures taller, the coat shorter on the girl. **Clue** `evidence_long_drawing`: "The last picture is of a tall person in a yellow coat, holding a rabbit by one ear."

### Door 075 as built
- A paper along the left wall of a long room: seven figures then, eleven now, each taller, the yellow coat shorter on her. The last one holds a rabbit by one ear.
- The note comes once the last picture has been tapped in both times, in either order.
- Script `drawing_room.gd`. Sound `pencil_line`.

### Door 076: Last Button (puzzle, 2-3 min)
Ten buttons. Take one, two or three; she does the same. Whoever takes the last one loses. She plays well but not perfectly the first time. Again at any time. **E.V.A.** "You let her win. Later you could not stop her."

### Door 076 as built
- Ten buttons on a table, only then. Posts take one, two or three; she moves a moment later. A line on the wall says what happened.
- You move first. In the first game she makes one mistake; after that she does not. The winning line is to leave her nine, five, then one (the journal hint says so).
- Rules `last_button.gd`, room `button_room.gd`. Sound `button_take`.

### Door 077: Both Doors (scary, 2 min)
A voice calls "Daddy?" from behind a door then, and a grown voice from the same door now. Follow both. **Clue** `evidence_same_call`: "A recording label: Two voices. The same word, the same way."

### Door 077 as built
- A short passage with one door. While it is shut, "Daddy?" comes from behind it: a child's voice then, a woman's now (new line `grown_daddy`). E.V.A. says "You have heard that word more times than you can count." Sound `door_creak`.
- Behind the door is a small recorder on a shelf. Opening it in both times keeps the label as evidence. Nothing can fail.
- Script `calling_door.gd`.

### Door 078: Tidy the Shed (puzzle, 4-5 min)
Crates on a small floor grid. Tap a crate, tap an arrow to push it one square. Put them on the marks. A wall that is broken now is whole then. Undo and Start again. **E.V.A.** "A den needs a door only one person can find."

### Door 078 as built
- A 5 by 5 floor with three crates, three marks and three fixed blocks, behind a low rail. Tap a crate, then LEFT, AWAY, NEAR or RIGHT. A push needs the square behind to be empty too.
- Eleven pushes at best; the test plays them. Undo and Again. The far crates can be tapped from the near side (longer reach inside the room, as in Door 060).
- The shed's back wall is whole then and broken now.
- Rules `crate_push.gd`, room `shed_room.gd`. Sound `crate_push`.

### Door 079: The Raincoat Hook (story, 1-2 min)
Then: a hook set low, with his coat. Now: a hook set high, at a grown person's shoulder, the coat wet. **Clue** `evidence_wet_coat`: "The coat is still wet. Somebody has just taken it off."

### Door 079 as built
- A chair, a low hook and a high one. Then: her little coat is on the chair and his dark coat on the high hook; carry hers to the low hook. Now: a grown-size yellow coat on the high hook, dripping.
- Touching it (after the little coat has been hung up) keeps the note.
- Script `hook_room.gd`. Sounds `coat_rustle`, `coat_drip`.

### Door 080: The Timekeeper (final challenge, 8-10 min)
- **Memory.** "I don't want to get big if you won't know me."
- **Room.** A round room with a great clock face for a floor and one long hand. The **Timekeeper** is the machine that keeps her seven in his head. It does not speak; it ticks, and turns the hand back.
- **Three stages**, each a new board of a kind already learnt: cross the face by swapping times (062); plant then to climb now (063); fit the gears that drive the hand forward (069). Each stage lets the hand move one third. Finished stages are saved. Each has Start again.
- **Journal** has a hint for every step.
- **The reveal (cannot be missed).** The hand reaches the hour. The stand lights on its own and both times are shown at once: the child, and the figure in the raincoat, in the same spot. Both hold the rabbit by one ear. Both knock twice and wait. The camera is turned to them. The figure lowers her hood; the child is gone, and the grown woman says, "You keep looking for me when I was seven." A document opens and must be closed: "Mara Voss. Age at entry: 7. Age today: 24." E.V.A.: "Now you have seen her."
- **Then** the player walks to the open door, `world4_complete` is set, and the card says World 5 is coming.

### Door 080 as built
- One long room, 9 m by 18 m. The great face is marked round the far half, with one long hand that moves on a third per stage and is turned back a little on every AGAIN.
- Stage 1: five rows of four tiles between low rails, a stand beyond each rail; a stand works only from its own tile. Two swaps, both stands needed. AGAIN returns to the door.
- Stage 2: three pots on 1, 0 and 2 crates; one leaf, three leaves, two leaves. The winding key on the high shelf opens the gate in the low fence.
- Stage 3: a new board of pegs; only the small, middle and biggest gears make the train, one way. Coming back to now drives it.
- Reveal as planned: nothing else can be touched, the camera is turned to them, two knocks, the hood comes down, the line, the page (must be closed), E.V.A., and only then the panel in the right wall sinks. A loaded save plays it again if it was interrupted.
- Walking out sets `world4_complete`; the card says World 5 is coming. Six journal steps, each with a hint.
- Rules `timekeeper.gd`, room `keeper_room.gd`. Sounds `keeper_step`, `keeper_back`, `keeper_hour`, `bed_keeper`; lines `eva_080`, `grown_seven`, `eva_080_after`. The test solves every board, checks each has its solution, and loads the card.

## Puzzle kinds

| New kind | Door | Closest old one, and why it differs |
|---|---|---|
| Cross by swapping times | 062 | 020: no turns, no watching; the floor itself is two floors |
| Plant then, climb now | 063 | 015: you sow for a result you see later, nothing is linked |
| Hide what must survive | 065 | 009: you choose hiding places, you do not search |
| Shunting | 067 | 035: a queue and a side track, any car may go anywhere in order |
| Gear train | 069 | 002: wheels join by size and distance, no turning tiles |
| Flip the top of a stack | 071 | 035: one stack, turned over, not moved between poles |
| Paint mixing | 072 | 046: making one colour in a jar, not spreading it |
| Stamping order | 074 | 026: order of covering, no places to find |
| Take-away game | 076 | 028: a game against someone |
| Crate pushing | 078 | 023: you push on an open floor, with walls in two times |

## Evidence

Nine pieces: 061, 064, 066, 068, 070, 073, 075, 077, 079. Door 080's document is part of the story and is also kept. All count toward ending D.

## Decisions

| Question | Decision |
|---|---|
| Does the player carry the core and swap anywhere? | **No.** A stand in the room. It is one big tap, and a swap can never trap anyone. |
| Is the time saved? | **No.** A room loads as "now". Results of what was done then are saved as flags. |
| Who is the Timekeeper? | The part of the machine that holds her at seven. A clock, not a person. |
| Can the player lose anywhere? | **No.** |

## Build order

1. The setup: the hall with twenty shut doors, the World 3 card's "Go on", `worlds.json`, the fourth Doors tab, the test suite.
2. Doors 061 to 070, one commit each.
3. Doors 071 to 080 later.
