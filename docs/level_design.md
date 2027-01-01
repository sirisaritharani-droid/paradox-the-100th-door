> [!WARNING]
> **SPOILERS.** This design document gives away the story and the puzzle solutions of PARADOX: The 100th Door. If you want to play the game, play it first.

# Level design: Doors 004 to 020

Planning only. No code yet. Read `story_bible.md` first. Nothing here may contradict it, and every clue below points at it without saying it aloud.

## Ground rules for this batch

- One memory of Mara's per door. Memory first, puzzle second.
- No two doors share a puzzle kind. That includes Doors 001-003: **lookup password** (001), **tile routing** (002) and **ordering + arithmetic** (003) are taken.
- Each puzzle's rules go in `scripts/puzzles/` with no drawing code. The view goes in `scripts/ui/` and extends `Overlay`.
- Yellow appears only inside the memory itself (Mara's coat, her chalk, her crayon). The facility around it stays grey, green and white.
- E.V.A. says something true and leaves something out. Each door lists her line and what she omits.
- Nobody explains. The player learns from objects, documents and contradictions.
- World 1's big reveal is at Door 020. These doors lay groundwork. They must not hand it over early.
- Standing pattern from Door 003: a door's `complete` flag is the next door's `door_XXX_open`. Door 010's exit flag is `door_011_open`, which Step 3 picks up.

## At a glance

| Door | Title | Memory (Mara) | Puzzle kind | Theme |
|---|---|---|---|---|
| 004 | The Night Light | Storm, power cut, afraid of the dark | Load balancing (numeric constraint) | Power |
| 005 | Low Tide | Rock pools with a bucket, "exactly enough" | Measuring with two containers (state search) | Water |
| 006 | Shadow Rabbit | Puppets on the bedroom wall | Shadow alignment (3D spatial) | Light |
| 007 | Who's There | Knock-knock game at the study door | Rhythm replication (timing and listening) | Sound |
| 008 | Counting to a Hundred | Hide and seek | Logic deduction (statements, elimination) | Reasoning |
| 009 | The Alphabet She Made | Birthday party, a card in her own made-up letters | Hidden-object search (three presents) | Language |
| 010 | The House in the Box | Dollhouse of the facility | Model-to-room matching (memory and layout) | Space |

Mara's age drifts upward across the batch, from about three to just seven. This is a loose arc, not a strict timeline. Door 003 already breaks strict order on purpose.

---

## Door 004: The Night Light

> **Built.** What was built differs from the plan below in the ways listed under "As built", at the end of this section. The plan text is kept so later doors can be compared against it.

**Memory.** A storm took the power. Mara, about three, would not sleep until her night light worked. Someone (the player, though he does not know it) sat on the floor and rationed the last of the electricity so that one small light stayed on.

**Room.** A child's bedroom built into the facility: bed too small for an adult, stars on the ceiling, a fuse cupboard where a wardrobe should be. The window shows rain that never lands.

**Puzzle: load balancing.** A breaker panel has three circuits, each with a limit. Appliances (heater, kettle, radio, fridge, night light, hall lamp) have fixed draws. Assign every appliance to a circuit so no circuit overloads, with the night light on the circuit that never trips. The rules are pure arithmetic with a few forbidden pairs, like the radio and the heater sharing a circuit. The capacities allow only one or two valid assignments, so guessing is slow and reasoning is fast.
- Puzzle script: `load_puzzle.gd` (capacities, draws, pair rules, `is_valid(assignment)`).
- View: a panel with draggable appliance tags and a live wattage bar per circuit.

**Clues.**
- Appliance draws are printed on the appliance labels (read in the room).
- Circuit limits are stamped on the panel.
- A child's note, "NIGHT LIGHT ALWAYS ON" in yellow crayon, tells the player which appliance is fixed. **Decided:** keep it. It is Mara's first mark, it sits inside the memory so it obeys the yellow rule, and nothing else in the room is yellow.

**Items and flags.** `fuse_card` (item, opens the cupboard), `breakers_solved` (flag), `door_005_open`.

**What the player learns.**
- This room is smaller, and softer, than the facility. The memories are not the facility's.
- Evidence: a child's drawing of a man sitting on the floor with a torch. The man's face is left blank. (Pays off the bible's "Dr. Voss is the player".)

**E.V.A.** "The light is for her. You never ask who." She omits that she knows who.

**Tests.** Unit: the solver finds exactly the valid assignments. Playthrough: solve, take the card, walk through.

**As built.**
- Limits are A 10 A, B 8 A, C 4 A. The night light (1 A) is fixed to C. Draws: heater 8, kettle 6, fridge 3, radio 2, hall lamp 1. Two pairs must not share a circuit: radio and heater, fridge and kettle. There are exactly two valid answers. The test checks that the count stays small.
- Draws are hidden in the panel (`? A`) until the player has read that appliance's label in the room. Each label is also filed in the journal as a clue. This keeps the room worth searching.
- The bedroom is west of the corridor, behind Door 004. Flow: take the fuse card from the pillow, open the cupboard (card slot), use the breaker panel inside, balance the circuits.
- **The prototype's ending moved.** Before this door, walking into Door 004 ended the prototype. Now Door 004 is the bedroom. Balancing the breakers powers the gate in the corridor ("SECTOR B"), which lifts. Door 005 is a real door just past it, and the old white room and ending now sit behind Door 005. Door 004's `complete` flag is `door_005_open`, as planned. When Door 005 is built properly, the white room and the `Exit` trigger are the only things to replace.
- The gate's old text ("Welded shut. From this side.") became "A motor housing on the post. The cable runs into the wall, and nothing is feeding it." The old text contradicted the gate lifting.
- E.V.A.'s line, "The light is for her. You never ask who.", has **no recording yet**, because the voice tool (Kokoro) is not installed here. It is shown as a subtitle only and is not in `voice_lines.json`, so the voice-file test still passes. Add it to `voice_lines.json` and generate the audio when the tool is available.
- New evidence: `evidence_torch` (the drawing of the man with the torch, no face). Evidence total is now 4. The yellow crayon note is a picture clue (`note_nightlight`), since yellow text on the plain paper sheet would not read.
- The ending card still says "97 doors left". It was not changed, and it probably needs to now that Door 004 and 005 are reachable.
- The room reuses the facility's wall style (dado and rail). It reads as a bedroom from the furniture, not from the walls. A softer wall finish is a good candidate for the "dull room" pass.

---

## Door 005: Low Tide

**Memory.** The sea, at the rock pools. Mara, about four, wants to carry water from one pool to another and keeps asking for "exactly enough" for a crab. Two buckets, no measuring cup.

**Room.** Wet stone and kelp inside a service tunnel. A tide table is bolted to the wall. The sea sound comes from a pipe.

**Puzzle: measuring with two containers.** Two buckets of different sizes and a drain, a tap and a crab pool that needs an exact amount. Moves are fill, empty and pour. The player works out the sequence. A tally counter shows moves so far, with a par target. This is state-space search, with no overlap with routing.
- Puzzle script: `jugs_puzzle.gd` (capacities, target, moves, `apply(move)`, `solved()`), designed so a small breadth-first search can prove the par.
- View: two bucket shapes with water levels, three buttons.

**Clues.**
- The target amount is written on the crab pool's tide marker, in the child's hand.
- The bucket sizes are painted on the buckets.

**Items and flags.** `tide_key` (item, comes out of the pool), `pools_solved`, `door_006_open`.

**What the player learns.**
- Door 003's sea picture was one of these. Memories connect sideways.
- A tape fragment (Tape 10, Dr. Voss): "She asked for exactly enough. I said there was no such thing."

**E.V.A.** "Take as much time as you need. The tide is not real." She omits whose tide it is.

**Tests.** Unit: the optimal solution length equals the par. Playthrough: pour sequence, take the key.

**As built.**
- Buckets hold 7 and 4 cups. The pool wants exactly 5 in one bucket. The shortest answer is 8 moves, proved by a search in `JugsPuzzle.par()` and checked by a second search in the test. The view shows moves so far and the fewest possible.
- No saved bucket levels: reopening the pool starts the buckets empty, so the save format and `SaveManager.VERSION` are unchanged.
- The numbers are hidden in the view (`? cups`) until the player has read them in the room: each bucket has its size painted on it (`label_bucket_7`, `label_bucket_4`) and the tide marker in the pool carries the 5 in Mara's yellow crayon (`tide_marker`). Same idea as the draws in Door 004.
- Every control is a large button with a label, with no hover, drag or keyboard step, so it works with touch.
- Solving it drains the pool (the water sinks into the floor) and uncovers `tide_key`. The key opens **Door 006**, the real door opposite Door 005. Door 005's `complete` flag is `door_006_open`.
- **The prototype's ending moved again.** The white room and the `Exit` trigger now sit behind Door 007's pale wall (see Door 006). When Door 007 is built, they are the only things to replace.
- New evidence: `tape_voss_10`, a transcript slip on a crate (a written fragment, not a recording). Evidence total is now 5. Other clues: `tide_table` (flavour), `tide_marker`, the two bucket labels.
- E.V.A.'s line, "Take as much time as you need. The tide is not real.", is the recording `eva_tide`, played when the player first walks into the tunnel.
- The sea (`sea.ogg`) loops from the TIDAL INTAKE pipe, louder near it and silent outside the tunnel (`sea_pipe.gd`).
- Walls reuse the dark wet-stone material. The yellow appears only on the tide marker.

---

## Door 006: Shadow Rabbit

**Memory.** Bedtime, about five. Her father made shadow animals on the wall with a torch. The rabbit was her favourite. He could never make the ears right, and she corrected him every night.

**Room.** A dark bedroom with one lamp on a stand, a wall with a pale square, and a row of loose wooden cut-outs on a shelf.

**Puzzle: shadow alignment.** Three cut-outs hang on rods. The player moves the lamp and rotates each cut-out so the combined shadow on the wall forms the rabbit. This is the light puzzle, done as 3D spatial reasoning, not mirrors, so it does not echo the tiles in Door 002.
- Puzzle script: `shadow_puzzle.gd` (checks each piece's yaw and lamp position against tolerances, returns match percentage).
- View: **decided, both.** The main way is in the room: the player walks around, moves the real lamp and turns the cut-outs, with a match meter on the wall. A small assist overlay (sliders for lamp position and each piece's angle) can be opened from the lamp for players who find 3D movement hard. Both drive the same `shadow_puzzle.gd` state, so the rules are written once.

**Clues.**
- A child's drawing of the rabbit shows the correct silhouette.
- A scratched mark on the floor gives the lamp's spot.

**Items and flags.** `rabbit_solved` (flag), the wall panel opens, `door_007_open`.

**What the player learns.**
- Photographs and drawings in this world never show the father's face. Every adult is a silhouette. The player may start to notice.
- This is the first door that makes the player a child's audience.

**E.V.A.** "You were better at this than the record says." She omits what the record says.

**Tests.** Unit: a correct pose passes, a near pose fails. Playthrough: set transforms directly in test, check the flag.
**Risk.** Needs good lighting in Forward+. Shoot pictures early. Building both views is the most work of any door in this batch. Build the in-room version first, then the overlay.

### Door 006 as built
- **Room.** A dim bedroom east of the corridor (x 1.8 to 7.4, z -27.6 to -21.6): child's bed, a shelf of loose shapes, a rug, a drawing pinned by the south wall, a lamp on a stand, three cut-outs on rods, and a pale square on the east wall with a MATCH meter beside it. One shadow-casting spotlight (the lamp) and one dim fill. Music box loop (`nursery.ogg`) inside the room only.
- **Puzzle.** `shadow_puzzle.gd` (rules) + `data/shadow_rabbit.json` (shapes). The lamp stands on one of 15 floor marks (5 along the wall, 3 distances). Each cut-out hangs at a different depth, so a lamp move shifts each shadow by a different amount. Each cut-out turns in 45 degree steps. Exactly one lamp spot with every cut-out turned the right way gives the rabbit (the unit test checks all 7,680 combinations). Shadows are real: the room's light casts them, and the rules use the same projection.
- **In the room.** Use a floor mark to slide the lamp there. Use a cut-out to turn it one step. Everything is a tap or click on a big target.
- **Assist view.** Use the lamp to open `shadow_view.gd`: Left / Right / Closer / Further, and Turn back / Turn per cut-out, with a small copy of the wall and the match. It goes through `ShadowRoom`, so both ways always agree. It does not draw the rabbit itself.
- **Clues.** The child's drawing (`evidence_rabbit`, evidence 6 of 6) shows the right shape, made from the same data as the cut-outs by `tools/asset_gen/door_006.py`. The right floor mark is scratched.
- **Flags.** `rabbit_solved`, then the pale wall sinks and `door_007_open`. Door 006's `complete` is `flag:door_007_open`. The prototype ending (white room, `Exit`) now needs `door_007_open`.
- **Sounds.** `lamp_slide`, `cutout_turn`, `panel_slide`, `ambient/nursery`, and E.V.A.'s `eva_rabbit` ("You were better at this than the record says."), all made with `audio.py`.

---

---

### Door 007 and 008 as built
Choices made without asking (written down so they can be changed):
- **Corridor.** Doors 007 (left) and 008 (right) sit at z -30.8, a row past Door 006, so their rooms do not overlap 005 and 006. The old placeholder shut doors in the row before are gone. Shut doors now start at 009 further down.
- **Unlocking.** Solving 006 sets `door_007_open`, which turns Door 007's lamp green. Using the door sets `door_007_entered`. Door 008 works the same way from `door_008_open` (set by the knocking puzzle) and `door_008_entered`.
- **Door 007 (rhythm).** `rhythm_puzzle.gd` + `data/knock_patterns.json`. Four rounds, one knock more each. Taps are judged on gaps, each within 40% of the right gap, so no clock is inside the rules. The `KnockView` ring pulses on every knock (works on mute); KNOCK is one big press target, also E or Space. A wrong round replays itself. Partial progress is not saved. Evidence: the note on the door (`evidence_knock`). The reply voice (`knock_reply`, bm_george, tape effect) says "Who's there?" after round one, and E.V.A. says "That is not my voice you hear."
- **Door 008 (deduction).** `deduction_puzzle.gd` + `data/hiding.json`. Six places with attributes, five notes each keeping places that match. The answer is derived (the piano). Without the note in the stairs cupboard two places remain. The notebook (`HidingView`) shows found notes and lets the player cross places off (not saved) and pick one. Finding her drops the shoe (`evidence_shoe`), E.V.A. says "You always find her. Eventually.", and the pale wall sinks. The counting voice (`count_hundred`) plays once on entering. Everything is a button. Evidence is now 8.
- **Ending.** The white room and `Exit` moved to Door 008's east wall and need `door_009_open`. Door 006's wall now opens on a small empty white alcove with no ending.
- **Sounds.** `knock_hit`, `bolt`, `scribble`, `shoe_drop`; voices `knock_reply`, `eva_knock`, `count_hundred`, `eva_found`.

---

### Door 009 and 010 as built
Choices made without asking (written down so they can be changed):
- **Corridor.** Doors 009 (left) and 010 (right) sit at z -37.0, one row past 007 and 008. Shut doors now start at 011. Unlocking follows the same pattern: `door_009_open` (set by Door 008's puzzle) opens Door 009, `door_010_open` (set when the card is read) opens Door 010, and using each sets `door_009_entered` or `door_010_entered`.
- **Door 009 (present hunt).** `present_hunt.gd` + `data/presents.json`. Three small presents are hidden low in the party room: under the balloons in the far corner, behind a chair against the west wall, and in the corner beside the door. Taking one (`hidden_present.gd`) sets `present_<id>`, shows the slip inside (FOR THE PERSON / WHO ALWAYS / COMES BACK) and says how many are left. The third sets `card_decoded`, which lights the candles, restarts the song and opens Door 010 four seconds later. The card (`party_card.gd`) will not open before that; after it, it reads as evidence (`evidence_card`). Her alphabet (`mara_script.gd` + `data/mara_script.json`, made by `tools/asset_gen/mara_script.py`, reusable in World 2) is now only the lettering on the banner, the present label and the cake. Her letters are yellow because the party is inside her memory. Everything is on the crosshair, so it works on touch, and the presents are on the floor with a 0.4 m target. The open door leaf blocks the south-east corner, so nothing is hidden there. This replaced a substitution cipher that was too hard; no cipher code is left.
- **Door 010 (layout).** `layout_puzzle.gd` + `data/dollhouse.json`. A 4 by 3 house on a table, six miniatures, two glued down (wardrobe, shelf). Moving a miniature moves its twin in the real room beyond the glass, and the real room is the model turned round. A floor plan on the wall shows the target. Pick up a piece, then set it on a cell: both are plain use presses, no dragging. When it matches, the real room lights, the figure in the yellow coat stands behind the glass and does not move, and E.V.A. says "Please step back from the glass." Five seconds later the pale wall in the north wall sinks onto the white alcove with the way out. `world1_midpoint` is set with `door_011_open`. Evidence: the tiny Door 001 with a figure in it (`evidence_miniature`), so evidence is now 10.
- **Ending.** The prototype ending now needs `door_011_open` and sits in Door 010's alcove. Door 008's alcove is empty, like Door 006's.
- **Layout fix.** An open corridor door swings a leaf into its room, so the dollhouse table sits far enough from the door to leave a gap to walk past.
- **Sounds.** `party_song`, `candle_light`, `piece_lift`, `piece_set`, `glass_chime`; voices `eva_card`, `eva_glass`.

---

## Door 007: Who's There

**Memory.** Mara, about five, at the study door. She knocks, he answers "who's there?", and she makes up a different answer every time. It is a game. Her knock has a pattern: two quick, one slow, then a pause. This is the same hand that will later knock on the first door.

**Room.** A corridor of study doors, all shut. One has a speaker in it, a brass knocker, and a note that says "Daddy is working. Knock first."

**Puzzle: rhythm replication.** The door answers with a pattern of knocks that grows by one each round (a listen-then-repeat sequence). The player taps E or the mouse in time. Rounds one to four unlock the bolt. A visual metronome on the knocker aids players who cannot hear well, so the puzzle works on mute.
- Puzzle script: `rhythm_puzzle.gd` (pattern list, timing tolerance, `submit(taps) -> ok`).
- View: knocker overlay with a pulse ring.

**Clues.**
- Her habitual pattern is on the "Daddy is working" note as dots and dashes.
- The facility's own door in Door 001 had three knocks. This door's pattern is deliberately not three. The player will compare later.

**Items and flags.** `study_key`, `knock_solved`, `door_008_open`.

**What the player learns.**
- Knocking has meaning in this world. The player carries that knowledge forward to Door 001's opening.
- Voice on the speaker is a child's. The reply, "Who's there?", is the player's own voice from the tapes.

**E.V.A.** "That is not my voice you hear." True. She omits that it is his.

**Tests.** Unit: accept an on-time pattern, reject an off-time one, tolerate a small error. Playthrough: submit the four patterns.
**Risk.** Timing in headless tests. Feed timestamps into the puzzle, not wall-clock input.

---

## Door 008: Counting to a Hundred

**Memory.** Hide and seek, about six. Mara hides. He counts to a hundred with his eyes shut and, as always, cheats by listening. She hid somewhere new each time and gave herself away by giggling.

**Room.** A big, quiet house floor: six rooms off a hall, each with a furniture-sized hiding place. A carpet of children's shoes. The counting voice drifts through the walls.

**Puzzle: logic deduction.** Six places to hide (wardrobe, curtain, stairs cupboard, piano, bath, under the bed). Five household "statements" from earlier rounds, such as "She never hid twice on the same floor" and "The piano was always the second guess." The player marks one place as the answer by elimination. A notebook lets them cross things off.
- Puzzle script: `deduction_puzzle.gd` (statements as data, the answer derived from them, so new riddles reuse it in later worlds).
- View: a notebook overlay with tick and cross boxes.

**Clues.** Statements are spread through the rooms as scribbled notes. One is missing until the player opens the stairs cupboard, which is itself the second-last guess.

**Items and flags.** `hiding_found`, `door_009_open`.

**What the player learns.**
- The count reaches a hundred and stops. A voice says "ready or not". It is the first time 100 appears inside one of Mara's memories, not in a message from the facility.
- Evidence: a child's shoe with a name tag cut out. It is the first object in this batch the player can pick up and carry to Door 020.

**E.V.A.** "You always find her. Eventually." She omits what eventually costs.

**Tests.** Unit: the statements give exactly one valid answer. Playthrough: mark the answer, walk through.

---

## Door 009: The Alphabet She Made

**Memory.** Mara's seventh birthday, the last one. She made her father a card in an alphabet she invented, and hid three presents for him to find. The writing is hers; the game is hers.

**Room.** A party room frozen mid-song. Paper hats, a cake with seven candles, the card on the table, big letters on a banner in the same invented script.

**Puzzle: three hidden presents.** Mara hid three small presents around the room, as a party game. Each is low on the floor, wrapped in plain paper with a ribbon, and holds a slip of her crayon: FOR THE PERSON, WHO ALWAYS, COMES BACK. The journal hint says where each one is, so it is a search, not a deduction (Door 008) or a decoding job. It takes two to four minutes, mostly walking.
- Rules: `present_hunt.gd` (the three ids, their slips, how many are left). Found presents are flags, so there is nothing else to save.
- World objects: `party_room.gd` (counts them, lights the candles), `hidden_present.gd` (one present), `party_card.gd` (the card on the table).
- No view: the player uses what is under the crosshair, the same as everywhere else, so it needs no hover and no keyboard-only step.

**Clues.**
- The journal hint names the three places: far corner under the balloons, behind a chair against the far wall, corner beside the door.
- The card says, in crayon, THEY ARE HIDING. FIND ALL THREE.
- The banner (HAPPY BIRTHDAY), the label (FOR DADDY) and the cake (SEVEN) are still in her letters; they are story, not clues to a puzzle.

**Items and flags.** `present_balloons`, `present_chair`, `present_door`, `card_decoded`, `door_010_open`.

**What the player learns.**
- The same symbols appear as faint scratches in the corridor and in the margin of the "MARA" drawing from Door 001 (to be added in the build). They are Mara's. (Plants World 2.)
- The three slips fit together as "For the person who always comes back." The player cannot yet say who.

**E.V.A.** "That is a child's handwriting. I can read it. I would rather you did." Every word is true. She omits what it says.

**Tests.** Unit: three presents, the slips read as the card's message, one found leaves two, all three solves it. Playthrough: the card is shut at first, then the three presents are taken one by one from where the hint says, the third lights the candles and opens Door 010.
**New assets.** None. Her letters were already made for the signs in this room.

---

## Door 010: The House in the Box

**Memory.** A dollhouse her father built her, with every room of the facility copied in miniature before the facility existed. Mara, about seven, liked to move the furniture and say "now it's real". This is the last memory of the batch, so it gets a little weight.

**Room.** A quiet hall with a big dollhouse on a table, tiny furniture scattered around it, and a real room on the other side of a glass wall that has the same layout.

**Puzzle: model-to-room matching.** The real room is rearranged each time the player moves a miniature piece. The reverse also works. Get the dollhouse to match the real room, or the real room to match the dollhouse, and the glass wall opens. A small number of pieces are locked in place, so the solution has to work around them. This reuses no earlier mechanic: it is spatial memory plus layout, not routing, not shadows.
- Puzzle script: `layout_puzzle.gd` (piece positions on a grid, locked pieces, `matches()`).
- View: in the world, so pieces are picked up and set down with the usual interact key.

**Clues.** A hand-drawn floor plan in the drawer, "what it looked like on the day".

**Items and flags.** `dollhouse_solved`, `door_011_open`, `world1_midpoint` (new, so Step 3 can open the security system).

**What the player learns.**
- Evidence: the miniature of Door 001 has a tiny figure standing inside it, on the wrong side of the door. The player will understand it much later.
- The Stranger appears on the far side of the glass, in the yellow coat, and does not move. This is the first time she is seen close.

**E.V.A.** "Please step back from the glass." She omits why.

**Tests.** Unit: matching logic, locked pieces. Full playthrough extended to run 004-010 end to end, which adds roughly a minute to the current two-minute suite.

---

## Evidence and clue ledger for this batch

| Door | New evidence (`evidence: true`) | Plants |
|---|---|---|
| 004 | Drawing of a man on the floor with a torch, face blank | The player is the man in the tapes |
| 005 | Tape 10 fragment | The tapes are a series |
| 006 | A photograph with every adult cut to a silhouette | Faces are being withheld |
| 007 | Knock pattern note | Ending knock |
| 008 | Shoe with the name tag cut out | World 4 |
| 009 | Birthday card, with the three slips from the presents | World 2 symbols |
| 010 | Miniature Door 001 with a figure inside | The final image |

Evidence totals go from four (current) to eleven. The Door 020 reveal should require six or more of them, so the player can miss a few.

## Build order and checks

1. Build one door at a time, in number order. Each door needs its JSON in `data/levels/`, its terminal or note texts in `data/`, its puzzle script, its view, and its test.
2. After each door: run the full test suite, then take pictures of the room and check yellow appears only inside the memory.
3. New flags and items are additive, so the save version does not need to change. If a puzzle needs saved partial state (for example the bucket levels in Door 005), decide that before building and bump `SaveManager.VERSION` if so.
4. Do not run `tools/build_world_01.gd` again once rooms are hand-edited. Rooms for these doors are built as separate scenes from `tools/build_kit.gd`, so they cannot be overwritten.

## Decisions

| Question | Answer |
|---|---|
| Door 006: in the world or an overlay? | Both. In the room first, with an assist overlay. |
| Door 004: yellow crayon note? | Yes, keep it. |
| Door 010: E.V.A. at the glass? | One short line only: "Please step back from the glass." No exchange, no silence. |

---
---

# Doors 011 to 020: the laboratory, and the end of World 1

Planning only. No code yet. Read `story_bible.md` first. The ground rules at the top of this file still apply.

## What this batch is for

Doors 004 to 010 were Mara's home. Doors 011 to 020 are the facility itself, back when it was new and she visited her father at work. The player keeps walking into places he half knows: the reception, the workshop, the sick bay with a bed like his own. Each door leaves one more thing that fits him and nobody else. Door 020 is the central security system. It knows his hand, and it prints the experiment record with his own name on it. That is the World 1 reveal from the bible, and it is the only one in this batch.

**Not revealed here** (save for later worlds): that Mara walked through the door and stayed in (only hinted), that the Stranger is Mara (World 4), what Door 100 costs (World 5), and the Administrator (World 3).

## Rules for this batch

- **Keep it simple.** Every puzzle takes 2 to 5 minutes and can be seen and understood as soon as it is on screen. No ciphers, no decoding, no long reading. Door 020 is the one harder room, at about 6 to 10 minutes.
- **A mix of rooms.** Five puzzle rooms (012, 014, 015, 018, 020), three story rooms with almost no puzzle (011, 016, 019) and two scary rooms (013, 017). Door 018 also ends on a scare.
- **No new puzzle copies an old one.** The kinds already used are the lookup password (001), tile routing (002), ordering and arithmetic (003), load balancing (004), measuring with two buckets (005), shadow alignment (006), rhythm (007), deduction (008), the hidden-object search (009) and layout matching (010).
- **Touch.** The player has no touch controls for walking yet (`player.gd` reads keys and the mouse only). These puzzles never depend on walking to an exact spot or on quick reactions. Every step is a tap on something under the crosshair or on a big button in an overlay. Touch controls for walking are separate work, and it is needed before the game can ship on touch.
- **Scary rooms never kill or fail the player.** They are scripted. The worst outcome is that the moment plays again. Nothing jumps at the camera with a loud sting in a story room.
- **Yellow** appears only inside the memory: her coat, her crayon, her marble, the smear in her handprint.
- **Unlocking** follows the pattern from Door 007. `door_0XX_open` turns the lamp green, using the door sets `door_0XX_entered`, and each door's `complete` flag is the next door's `door_0XX_open`. Door 010 already sets `door_011_open`.
- **Corridor.** Two doors per row, as now: 011 and 012 at the next row past 009 and 010, and so on. After 019 the corridor ends at the security wing, which is Door 020. The prototype ending (the white room and `Exit`) moves to the end of Door 020 and becomes the end of World 1.

## At a glance

| Door | Title | Kind of room | Memory (Mara) | Puzzle | Time |
|---|---|---|---|---|---|
| 011 | Visitor | Story | Opening day at the lab, age 6. A visitor badge | None: take the badge, sign the book | 1-2 min |
| 012 | Pairs | Puzzle | Lunchtime card games in the canteen. She always won | Memory pairs (12 cards) | 2-3 min |
| 013 | The Coat on the Hook | **Scary** | A night on a camp bed in his office. A tall shape in the doorway | None: hide and keep still | 2-3 min |
| 014 | Home for the Marble | Puzzle | A marble board he built her in the workshop | Tilt board, the marble slides until it hits something | 2-4 min |
| 015 | Planets in a Row | Puzzle | The brass orrery on his desk. "Put them in a row for me" | Linked dials (three rings, three cranks) | 3-4 min |
| 016 | Wet Concrete | Story | Hands pressed into the new wing's floor | None: put your hand in the print | 1-2 min |
| 017 | The Quiet Ward | **Scary** | A night in the sick bay with a broken arm. She was afraid of the mirror | None: cover the mirror | 2-3 min |
| 018 | Between Stations | Puzzle, ends with a scare | His radio in the listening room. She found the voices | Tuning by a signal meter (warmer, colder) | 3-4 min |
| 019 | The Last Ordinary Evening | Story | Toast in the empty canteen, the evening before | None: sit down and listen | 2 min |
| 020 | Security | Final challenge | The night she crossed the security hall alone | Turn-based camera route, then the hand scanner | 6-10 min |

Mara is six or seven in every door. Door 019 is the evening before she vanished and Door 020 is that night, so the batch ends where her childhood ends.

---

## Door 011: Visitor

**Kind.** Story room. Almost no puzzle.

**Memory.** The day the facility opened. Mara, six, came to see where her father worked. She got a VISITOR badge on a clip, pressed every lift button, and signed the visitor book in her own letters.

**Room.** The facility's reception, but new: fresh paint, potted plants, a cut ribbon on the floor, a desk with a visitor book and a box of badges. Sunlight through tall windows. It is the same layout as the grey corridor the player has been walking, seventeen years younger. A turnstile blocks the way on.

**What the player does.** Take a badge from the box. Use the visitor book to sign it (the book fills in by itself in a child's hand). The turnstile reads the badge and lets the player through.

**Clues.**
- The visitor book page (evidence). Her name is in her own letters, as on the banner in Door 009. In the column "HOST" someone has written "Dr. E. V". The rest of the line is a rain blot.
- The layout matches the corridor outside. The player can feel that this is the same building.

**Items and flags.** `visitor_badge` (item, needed again in Door 020), `turnstile_passed`, `door_012_open`.

**What the player learns.** The facility is older than seventeen years, and Mara has been in it before. Her father worked here.

**E.V.A.** "This is the day it opened. I was not here yet." True. She omits who switched her on later.

**Sounds.** `turnstile`, `badge_beep`, ambient `reception` (a lift chime and people far off, and then the people fade). Voice `eva_opening`.

**Tests.** Playthrough: take the badge, sign, pass the turnstile.

### Door 011 as built
Choices made without asking (written down so they can be changed):
- **Corridor.** Rows of built doors are now 6.2 m apart from z -45.0, one row further than before, so Door 012's room clears the white alcove behind Door 010. Door 011 is on the left at z -45.0. Door 012 will be on the right of the same row (a shut door for now) and Door 013 on the left at z -51.2. The shut placeholder doors start after the last built row.
- **Room.** The reception, x -7.4 to -1.8, z -47.5 to -42.5. Three tall bright windows in the north wall and one shadowed spotlight as the sun, a desk under WELCOME against the south wall, three plants, the cut ribbon by the turnstile, and the directory on the corridor wall south of the door ("LEVEL 1. LABORATORIES 001 TO 100." The DIRECTOR line has only screw holes). The ceiling is plain white because it is new; the walls are the facility's own finish, as in Door 004.
- **Flow.** Take a badge from the box (`visitor_badge`). Sign the book (`visitor_signed`): her name writes itself in her letters, in yellow, and after that the book reads as evidence (`evidence_visitor`, evidence 11). Show the badge to the turnstile in the glass barrier (`turnstile_passed`). Without a badge it says it wants one; without a signature it says VISITORS MUST SIGN IN. Each step is one press on something under the crosshair.
- **After the turnstile.** The arm swings away, the voices fade, the sun goes grey, and Door 012 opens 5 seconds later (`door_012_open`). E.V.A.'s line plays once when the player first walks in (`reception_seen`).
- **Ending.** The prototype ending (`Exit`) now needs `door_012_open` and is in a white alcove off the reception's west wall, past the turnstile (`EXIT_NEEDS` in `world_01.gd`). Door 010's alcove is empty now.
- **Sounds.** `turnstile`, `badge_beep`, ambient `reception` (voices, footsteps and a lift chime, only inside the room, fading when the turnstile turns), `scribble` for the pen. Voice `eva_opening`.

---

## Door 012: Pairs

**Kind.** Puzzle room.

**Memory.** Lunchtime in the canteen. Mara and her father played pairs with cards she had drawn herself. She remembered every card. She always won.

**Room.** A corner of the staff canteen. A table, two chairs (one with a cushion so she could reach), twelve cards face down on the table.

**Puzzle: memory pairs.** Twelve cards in a 3 by 4 grid, six pairs. Tap a card to turn it, tap a second. A pair stays face up. A wrong pair turns back after a second. No limit and no penalty. The pictures echo her earlier memories: the night light, the bucket, the rabbit, the shoe, the cake, and a man with no face.
- Rules: `pairs_puzzle.gd` (the layout, `flip(i)`, `matched`, `solved()`). The layout is shuffled from a fixed seed in `data/pairs.json`, so tests and hints stay stable.
- View: in the world. The cards are on the table, each about 0.3 m, so they are big targets under the crosshair. An overlay with the same grid can be opened from the table for players who prefer it. Both use the same rules.

**Clues.** None needed. It is the kind of game everyone knows.

**Items and flags.** `pairs_solved`, `door_013_open`.

**What the player learns.** The faceless man from the drawing in Door 004 is on her cards too. On the back of the last pair, in crayon: "DADDY NEVER FINDS HIMSELF." That card is evidence.

**E.V.A.** "She always won. Somebody made sure of it." True. She omits who.

**Sounds.** `card_flip`, `card_match`. Voice `eva_pairs`.

**Tests.** Unit: six pairs, a matched pair stays matched, a wrong pair turns back, solved after six. Playthrough: flip the pairs from the known layout.

### Door 012 as built
Choices made without asking (written down so they can be changed):
- **Room.** A corner of the canteen opposite Door 011, x 1.8 to 7.4, z -47.5 to -42.5: the card table in the middle, her chair (with a cushion) and his, two more tables with their chairs up, a menu board (SOUP, TOAST, JELLY, CHILDREN EAT FREE) and a tray rack.
- **Cards.** `pairs_puzzle.gd` + `data/pairs.json`. Twelve cards in 3 rows of 4, 0.24 by 0.30 m each. The layout is fixed in the data file rather than shuffled, so tests and hints never change. Pictures (`card_<name>.png`) and the back are made by `tools/asset_gen/door_012.py` in her crayon style: night light, bucket, rabbit, shoe, cake, and the man with no face. The night light's yellow is her crayon.
- **Play.** Use a card to turn it over. A pair stays up. A miss stays showing for 1.1 seconds, or until the next card is turned, then goes back. No limit, nothing to lose, nothing saved part-way. There is **no overlay**: every card is a large target under the crosshair, as in Door 010, so the overlay the plan mentioned was left out.
- **After.** When all six are up (`pairs_solved`), E.V.A. speaks, the man's two cards can be read (`evidence_pairs`, evidence 12, optional), and 4 seconds later the pale wall in the east wall sinks onto a white alcove (`door_013_open`).
- **Ending.** The prototype ending now needs `door_013_open` and sits in that alcove. Door 011's west alcove is empty.
- **Sounds.** `card_flip`, `card_match`, `panel_slide`. Voice `eva_pairs`.

---

## Door 013: The Coat on the Hook

**Kind.** Scary room. No puzzle.

**Memory.** Mara, six, slept on a camp bed in her father's office when he worked late. She woke in the dark and saw a tall man with no face standing in the doorway. She hid under the blanket and did not breathe. In the morning it was his lab coat, hanging on the back of the door.

**Room.** A small office at night. Desk, camp bed with a child's blanket, a door with a frosted glass panel, a hook on the back of the door. Only the light through the frosted glass.

**What happens.**
1. The player walks in. The door swings almost shut behind them. Footsteps in the corridor stop outside.
2. The light through the glass goes out. A tall shape stands in the doorway, the outline of a man, no face.
3. The objective says "Hide". Use the camp bed to hide under the blanket (one tap). The view drops low, and the screen darkens at the edges. The objective says "Keep still". Nothing needs pressing. The player just waits about eight seconds, hearing the shape breathe.
4. If the player does not hide, the shape stands there, and after a while the light flickers and it is there again. The moment repeats. Nothing hurts the player.
5. After the wait, the desk lamp comes on by itself. The shape is a long white lab coat on the hook. No one is there.

**Clues.**
- The coat (evidence). A DIRECTOR badge clipped to the pocket. The name on the badge has been scratched out with a key. Using the coat: "It is your size. Exactly."

**Items and flags.** `coat_seen`, `door_014_open`.

**What the player learns.** The faceless man she feared was her father's coat. The coat fits the player.

**E.V.A.** After the lamp comes on: "It is a coat. It was a coat then, too." True. She omits whose.

**Sounds.** `footsteps_stop`, `breath_door` (slow breathing from the shape), `lamp_click`, ambient `office_night`. Voice `eva_doorway`.

**Tests.** Playthrough: enter, hide, wait (fed as time in the test), check `coat_seen`, read the coat. Also check that not hiding repeats the moment and does not block the door for ever.

**Performance.** One light (the lamp). The shape is a flat cut-out with no shadow. Dark rooms are cheap.

### Door 013 as built
Choices made without asking (written down so they can be changed):
- **Room.** Her father's office on the left of the corridor, x -7.4 to -1.8, z -53.7 to -48.7, behind Door 013 at z -51.2. Desk with papers and a lamp, desk chair, camp bed with her blanket, a shelf and a clock. The inner door with the frosted glass is in the west wall. Behind it the white alcove holds the prototype ending, which now needs `door_014_open`. Door 012's east alcove is empty.
- **The moment.** `coat_room.gd` (`CoatRoom`). Stepping in makes the office go dark (the world's ambient light dims while the player is inside, until the lamp comes on). Footsteps stop behind the inner door, the glass goes dark, the door opens and the shape is standing there. The shape is a dark round figure, not a flat cut-out, with a faint cold haze behind it so it reads as a silhouette.
- **Hiding.** Use the camp bed ("Hide under the blanket", `camp_bed.gd`). The view drops to 0.5 m (a new `Player.eye_override`, the only change to the player), the torch goes off, and two bands of her blanket close in at the top and bottom of the view. Keep still for 8 seconds with nothing to press. The plan's separate "Keep still" objective was folded into the Hide hint.
- **Not hiding.** If the player waits 25 seconds or walks within 1.8 m of the shape, the light flickers, it is gone, the door is shut and the glass is lit, and the moment starts again a few seconds later. Nothing hurts the player.
- **After.** The lamp clicks on (`coat_seen`), the room lights up, and the coat hangs on the back of the inner door. Looking at it (`coat_on_hook.gd`, `evidence_coat`, evidence 13) opens the door onto the light (`door_014_open`). From then on the coat no longer blocks, so the swinging door cannot push the player into the corner.
- **Door.** The plan's "door swings almost shut behind them" was left out. The corridor door stays open.
- **Lights.** The cold light behind the inner door (one shadow) and the desk lamp, which never shine together at full strength.
- **Sounds.** `footsteps_stop`, `breath_door`, `door_creak`, `lamp_click`, ambient `office_night`. The voice is named `eva_coat` (not `eva_doorway`).

---

## Door 014: Home for the Marble

**Kind.** Puzzle room.

**Memory.** In the workshop, her father built Mara a wooden marble board with pegs on it. She tipped it with both hands to get the marble into the hole she called "home". The marble was yellow.

**Room.** The lab workshop: a bench with tools, offcuts, sawdust. On the bench stands the marble board on a frame that can tip.

**Puzzle: tilt board.** A 6 by 6 board with a few pegs and one hole. Tip the board one way (up, down, left or right), and the marble rolls until it hits a peg or the edge. Get it into the hole. The shortest answer is five tips. Wrong tips cost nothing. A reset button puts the marble back.
- Rules: `tilt_puzzle.gd` (board, pegs, hole, `tilt(dir)`, `solved()`, and `par()` proved by a small breadth-first search, as in Door 005). Board in `data/marble_board.json`.
- View: `tilt_view.gd`, four big arrow buttons and a Reset, with the board seen from above. The real board on the bench tips as well, so the room shows it.

**Clues.** None needed. The board is in plain sight. Her crayon arrow beside the hole says HOME.

**Items and flags.** `marble_home`, and the marble drops out of the board's drawer as a pickup (`yellow_marble`, story only). `door_015_open`.

**What the player learns.** Carved underneath the board: "FOR M. FROM HER FATHER." The father's name is carved and then sanded away.

**E.V.A.** "It took one afternoon to build. She timed it." True. She omits who built it.

**Sounds.** `marble_roll`, `marble_tap` (hitting a peg), `marble_home`. Voice `eva_marble`.

**Tests.** Unit: the par is five, a known sequence solves it, the search finds no shorter answer. Playthrough: press the five tips.

### Door 014 as built
Choices made without asking (written down so they can be changed):
- **Room.** The workshop on the right of the corridor, opposite Door 013: x 1.8 to 7.4, z -53.7 to -48.7. A long wooden bench with the marble board in the middle and a drawer in its front, a pegboard of tools, a shelf of jars, offcuts, sawdust, a stool.
- **Puzzle.** `tilt_puzzle.gd` + `data/marble_board.json`: six by six, eight pegs, one hole. The layout was found by a search for one with a shortest answer of exactly five tips and only one way to do it in five (`shortest_answers()` checks that). Tipping towards a peg or the edge it is already against changes nothing and costs nothing.
- **No overlay.** As in Doors 010 and 012, everything is in the room. Four big pads on the bench (a cone on each shows the way) tip the real board, and a red pad puts the marble back. Up is away from the player. The board leans and the marble rolls on it.
- **Clue.** Her crayon HOME lies on the board beside the hole, with a yellow ring round the hole.
- **After.** The marble drops in (`marble_home`), the drawer slides out with the yellow marble in it (a pickup, `yellow_marble`, story only), and 1.4 seconds later Door 015 opens (`door_015_open`). The carving on the bench's apron ("FOR M.", with the name sanded away) can be read from then on (`evidence_marble`, evidence 14, optional).
- **Way out.** The prototype ending now sits in the white alcove behind the pale wall in this room's east wall (`pale_wall.gd`, a small script that sinks a panel when a flag is set). Door 013's inner door still opens, but the light behind it is empty.
- **Sounds.** `marble_roll`, `marble_tap`, `marble_home`. Voice `eva_marble`.

---

## Door 015: Planets in a Row

**Kind.** Puzzle room.

**Memory.** A brass orrery on her father's desk, with three planets on rings. Mara, seven, wanted them "all in a row, like us". It never happens in real skies. He let it happen on the desk.

**Room.** The director's office by day. Bookshelves, a desk, the orrery under a lamp, and a child's drawing of three planets in a row, one big, one middle-sized, one small.

**Puzzle: linked dials.** Three rings, each with six positions, and a star mark on the base. Three cranks, each turning two rings one step: crank A turns the inner and middle rings, B the middle and outer, C the outer and inner. Get all three planets onto the star. The start is chosen so the shortest answer is four to six turns (proved by a search, as in Door 014). Turning on past the answer simply carries on round, so nothing can get stuck.
- Rules: `orrery_puzzle.gd` (positions, which rings each crank moves, `turn(crank)`, `solved()`, `par()`). Data in `data/orrery.json`.
- View: in the world (the three cranks are big handles under the crosshair), plus `orrery_view.gd` with three big buttons and a top view of the rings.

**Clues.** Her drawing shows where "in a row" is: all three at the star. A small brass plate on each crank shows which two rings it moves.

**Items and flags.** `orrery_aligned`. When the planets line up, the desk drawer clicks open. Inside it is the director's ID card with the photo cut out (evidence, `evidence_id_card`). `door_016_open`.

**What the player learns.** The director's card has a cut-out photo, a hand symbol for ACCESS: HAND, and level 5. It looks just like the one the player will need, but there is no name on it.

**E.V.A.** "The planets were never in a row. She did not mind." True.

**Sounds.** `crank_turn`, `ring_tick`, `drawer_click`. Voice `eva_planets`.

**Tests.** Unit: each crank moves the right rings, the par matches the search, the puzzle wraps round. Playthrough: turn the par sequence, take the card.

### Door 015 as built
Choices made without asking (written down so they can be changed):
- **Room.** The director's office on the left of the corridor, past Door 013: x -7.4 to -1.8, z -59.9 to -54.9. Wood floor, a rug, two bookshelves, his chair, and a desk with a brass plate that says DIRECTOR (and nothing else). On the west wall, her drawing: a small grey, a middle orange and a big green planet in a row, ending at a yellow star.
- **Puzzle.** `orrery_puzzle.gd` + `data/orrery.json`: three rings of six positions, three cranks (inner and middle, middle and outer, outer and inner), start at (2, 3, 3). The shortest answer is five turns. The order of the turns does not matter, which keeps it easy. A turn past the last position carries round to the first.
- **No overlay.** The orrery is in the room, with three big cranks on the desk. The brass plate in front of each says which two rings it turns, and the prompt says it too. The star mark on the base and a thin line out to it show where "in a row" is, on the side of the desk to the player's left.
- **After.** When all three planets stand at the star (`orrery_aligned`), the desk drawer clicks open after one second and Door 016 opens (`door_016_open`). The director's card lies in the drawer (`evidence_id_card`, evidence 15, optional).
- **Way out.** The prototype ending now sits behind the pale wall beside her drawing (a `PaleWall` on the west wall). The light behind Door 014's east wall is empty.
- **Corridor.** Door 015 is on the left at z -57.4. Door 016's place opposite is still a shut door. The shut doors after it (017 and 018) now stand together at z -60.5.
- **Sounds.** `crank_turn`, `ring_tick`, `drawer_click`. Voice `eva_planets`.

---

## Door 016: Wet Concrete

**Kind.** Story room. Almost no puzzle.

**Memory.** The new wing was being built. The floor had just been poured. Her father pressed his hand into the wet concrete and Mara pressed hers beside it. He wrote the date with a nail. She had yellow crayon on her fingers, and it stayed in the print.

**Room.** An unfinished wing. Bare concrete, scaffolding, plastic sheets moving in a draught, work lamps. In the middle of the floor, two handprints, one large and one small. A tall steel door frame stands at the far end under a sheet, with no door in it yet.

**What the player does.** Kneel at the prints and use the large one. The player's hand fits it exactly. The draught stops, and the sheets fall still. That is all.

**Clues.**
- The handprints (evidence, `evidence_handprints`). The small print has a smear of yellow. The date is seventeen years ago, a few weeks before the run log begins.
- Beside the large print there was writing, but it is under a square patch of concrete that is plainly much newer than the floor, smoothed by hand. Someone came back, long after, to cover it.
- The steel frame under the sheet. The player does not need to lift the sheet, and cannot.

**Items and flags.** `hand_matched`, `door_017_open`.

**What the player learns.** His hand and the father's hand are the same size. Someone covered the father's name on purpose.

**E.V.A.** "The concrete set by morning. The patch beside it is years newer." True. She omits who laid it.

**Sounds.** `plastic_flap`, `kneel`, ambient `building_site` (a draught, a far-off mixer). Voice `eva_concrete`.

**Tests.** Playthrough: use the print, check the flag, read the evidence.

### Door 016 as built
Choices made without asking (written down so they can be changed):
- **Room.** The unfinished wing on the right of the corridor, opposite Door 015: x 1.8 to 7.4, z -59.9 to -54.9. Bare concrete floor and ceiling, scaffolding and five plastic sheets along the north wall and the south side, two work lamps on stands, a bucket, cement sacks, a trowel. The sheets sway in a draught (`concrete_room.gd`), with the odd flap of plastic. The ambient sound is a draught and a far-off mixer.
- **Prints.** In the middle of the floor: a large print, a small print (with a smear of yellow crayon in the palm) and, beside the large one, a square of concrete plainly newer than the floor. The prints are real hand size, fingers pointing away from the door.
- **What the player does.** Use the large print: the player kneels (eye down to 0.7 m), the hand fits, the draught dies over 2.5 seconds, the sheets fall still, and the building site's sound drops to almost nothing (`hand_matched`). Then the handprints are written up (`evidence_handprints`, evidence 16) and, 2.5 seconds after that, the way on opens (`door_017_open`). The small print and the patch each give a thought. The player's thought is "Your hand fits. Every finger."
- **The frame.** The tall steel frame stands under a sheet against the east wall, taped down. It can be looked at, not opened.
- **Way out.** The prototype ending now sits behind the pale wall in this room's east wall. The light behind Door 015's west wall is empty. Past Door 016 the game ends as it did before.
- **Sounds.** `plastic_flap`, `kneel`, ambient `building_site`. Voice `eva_concrete`.

---

## Door 017: The Quiet Ward

**Kind.** Scary room. No puzzle.

**Memory.** Mara, six, fell on the lab stairs and broke her arm. She spent a night in the facility's sick bay. She was afraid of the mirror over the sink in the dark. Her father hung his coat over it, and then she slept.

**Room.** A small ward at night: four beds with curtains on rails, a sink and a mirror, one heart monitor beeping slowly, a night light. Bed 1 is the same bed as the one in the player's first room, with the same frame and the same number. A child's sling hangs on its rail.

**What happens.**
1. The player sees their reflection in the mirror. It moves a moment too late. Its face is a blur.
2. Each time the player looks away and back, the reflection is standing one step closer to the glass. This happens three times. It never comes out.
3. The objective says "Cover the mirror". The coat is draped on the chair by Bed 1, the same white lab coat as in Door 013. Take it and use the mirror to hang it over the glass.
4. The monitor's beeping slows and the night light comes on. On Bed 1's rail hangs her hospital band (evidence).

If the player never looks at the mirror, nothing frightening happens, and the room still finishes. The scare is there for players who look.

**Clues.**
- Her hospital band (evidence, `evidence_band_mara`): "VOSS, MARA. AGE 6. BED 1. RESPONSIBLE ADULT:" and a signature in the same hand as on the player's wristband from Door 001. The clasp is the same kind.
- Bed 1 is the player's bed.

**Items and flags.** `lab_coat` (item, used once here), `mirror_covered`, `door_018_open`.

**What the player learns.** Her surname. That the player woke up in the bed where she slept. That the same person signed both bands.

**E.V.A.** "I have no camera in this room. I would like one." True. She omits why.

**Sounds.** `monitor_beep` (loop, slows at the end), `curtain_rail`, `coat_hang`, ambient `ward_night`. Voice `eva_mirror`.

**Tests.** Playthrough: take the coat, cover the mirror, read the band. Unit for the mirror steps: the reflection moves only when it is out of view, and stops after three.

**Performance.** The mirror is a planar reflection of a small room, which is expensive. Use a cheap fake instead: a second, low-detail copy of the room behind the glass with a stand-in figure. No real reflection is needed.

### Door 017 as built
Choices made without asking (written down so they can be changed):
- **Corridor.** Doors 017 to 020 would have stood past the end of the corridor, so it now runs to z -80 (Door 100 moved to the new end, with more ceiling lights, pipes and hangers). Rows of doors are still 6.2 m apart: Doors 017 and 018 at z -63.6, 019 and 020 at -69.8. Shut doors for 021 and 022 stand at -76.0.
- **Room.** The ward on the left of the corridor, x -7.4 to -1.8, z -66.1 to -61.1: four beds (the first room's bed, turned to lie along the walls) with curtains on rails, BED 1 to BED 4 on the walls, a sink under a mirror on the west wall, a heart monitor, a night light, a chair by Bed 1 with the white coat over it, and her sling on Bed 1's rail. The room is dark while the player is inside, until the mirror is covered. The pale panel beside the mirror is the prototype's way out.
- **The mirror.** No real reflection. The glass shows a flat dark bust (the reflection) behind it, with a pale smear for a face. It copies the player's side-to-side movement a moment late. `mirror_watch.gd` decides when it steps: each time the player has really looked at the mirror (0.6 s) and then looks away (0.4 s), it stands one step nearer, three steps at most. It never moves in view. Each step also rattles a curtain rail and, when the player looks again, gives a thought ("It is standing against the glass.").
- **If the player never looks,** nothing frightening happens and the room still finishes.
- **Covering it.** Take the coat from the chair (item `lab_coat`, used up) and use the mirror. The reflection goes, the monitor slows (1.3 s to 2.8 s between beeps), the night light comes on and the ambient light returns (`mirror_covered`). Three seconds later Door 018 opens (`door_018_open`). Her band appears on Bed 1's rail (`evidence_band_mara`, evidence 17, optional).
- **Sounds.** `monitor_beep`, `curtain_rail`, `coat_hang`, ambient `ward_night`. Voice `eva_mirror`. `Inventory.remove` is new.

---

### Door 017 follow-up, Door 018 as built

Door 018 (Between Stations) is on the right at z -63.6. A listening room: a valve radio on a desk against the east wall, a wall of tape reels, one lamp. The dial runs 0-40 with four big buttons (two big steps, two small). The needle and the thinning hiss show how near a station is, so it works on mute. Stations are in `data/stations.json`; a station within one place snaps and stays found; each plays a piece of Tape 09. After the third, the speaker plays the room back, then there is knocking at the door behind the player, the lamp flickers, and E.V.A. speaks. Rules: `scripts/puzzles/tuning_puzzle.gd`. View: `scripts/interaction/listening_room.gd`, `radio_button.gd`. The way out is a pale wall in the east wall, with the white room behind it.

## Door 018: Between Stations

**Kind.** Puzzle room that ends with a scare.

**Memory.** Her father's old radio in the listening room. Mara, seven, liked turning the dial past the hiss, "looking for the people". She always found them before he did.

**Room.** A small listening room: a big valve radio on a desk, headphones, a wall of shelves with reels of tape, one lamp. A door behind the player.

**Puzzle: tuning by a signal meter.** The radio has one dial from 0 to 40, turned with four big buttons (one step and five steps each way). A needle shows how close the dial is to a station, and the hiss thins out as it gets close, so it works on mute too. Three stations are hidden on the dial. Each one plays a short part of Tape 09 in Dr. Voss's voice and is marked on the dial once found. No reading, no codes: just warmer and colder.
- Rules: `tuning_puzzle.gd` (station positions, `strength(pos)`, `found`, `solved()`). Data in `data/stations.json`.
- View: `tuning_view.gd`, the dial, the needle and the four buttons. The tape fragments show as subtitles.

**Clues.** The meter is the clue. A crayon star on the dial's glass marks the first station, so the player learns how it works at once.

**The scare at the end.** When the third station is found, the needle swings to a fourth place nobody tuned. The hiss clears. The speaker plays the room: the player's own button clicks from a minute ago, then their own footsteps, then three slow knocks on the door behind them. The lamp flickers. When the player turns, the door is open onto the corridor, and no one is there.

**Tape 09 (three fragments, evidence `tape_voss_09`).**
1. "Every lock in this building knows my hand now. Only mine."
2. "She can find a voice in the static faster than I can. I do not know where she learned to listen like that."
3. "If I forget, the building will remember for me. I have seen to that."

**Items and flags.** `stations_found`, `door_019_open`.

**What the player learns.** The locks answer to one hand. The building was made to remember for someone who would forget.

**E.V.A.** After the knocks: "That recording is from today." True. She omits who knocked.

**Sounds.** `dial_step`, `radio_hiss` (loop, thins by strength), `station_lock`, `knock_door` (three slow), `lamp_flicker`. Voices `voss_tape_09a`, `voss_tape_09b`, `voss_tape_09c` (the Tape 11 settings: `bm_george`, `en-gb`, 0.84, tape effect) and `eva_today`.

**Tests.** Unit: strength is highest at each station, found stations stay found, solved after three. Playthrough: step to each station, check the flag and the door.

---

### Door 019 as built

Door 019 (The Last Ordinary Evening) is on the left at z -69.8. A story room, no puzzle: the canteen at night, two plates (one small), a yellow raincoat on one chair, rain on dark windows, a radio playing low. One tap on the other chair sits the player down; the rain grows, the radio fades, and small wet footprints appear one by one to the back door. Her drawing on the table (evidence) opens the back door, a pale wall with the white room behind it. Script: `scripts/interaction/evening_room.gd`, `evening_chair.gd`.

## Door 019: The Last Ordinary Evening

**Kind.** Story room. No puzzle.

**Memory.** The evening before she vanished. Mara, seven, ate toast at the canteen table after everyone had gone home, while her father worked late. Rain on the windows. She asked if she could see the big door. He said "tomorrow".

**Room.** The same canteen as Door 012, at night, empty. Two plates, one small. A yellow raincoat hangs dripping on the back of her chair. Rain on the dark windows. A radio playing low.

**What the player does.** Sit in the other chair (one tap). The view settles. The rain gets louder. The radio stops between songs. After a short pause, one small wet footprint appears on the floor by her chair, then another, leading to the back door, as if someone small has just got up and gone. The player can follow them, or not. On the table, beside her plate, is a drawing.

**Clues.**
- Her drawing (evidence, `evidence_big_door`). A big steel door, a small figure in a yellow coat in front of it, and three crayon dots on the door. Under it: "TOMORROW."
- The wet footprints lead to the back door, which opens onto the security wing (Door 020).

**Items and flags.** `evening_seen`, `door_020_open`.

**What the player learns.** The door frame under the sheet in Door 016 is where she wanted to go. Three dots, like the three knocks at the start of the game. Nobody says what that means.

**E.V.A.** "I have no record of this evening. Only of the morning after." True. She omits what the morning held.

**Sounds.** `rain_window` (loop), `chair_scrape`, `radio_low` (fades out), `drip`. Voice `eva_evening`.

**Tests.** Playthrough: sit, wait for the footprints (fed as time), read the drawing, check the door opens.

---

### Door 020 as built

A hall of 7 x 5 floor plates with three turning cameras, three consoles and one low desk. The player steps plate by plate (or waits one click) from the west doorway to the east door. Cameras turn after every click; a plate in a watched cone is lit red the click before. The booth monitor beside the door shows the cones now or up to a few clicks ahead (touch-sized buttons), and a card on the booth explains the rules. Being seen sends the player back to the start. The shortest safe route needs two waits, and a child-sized route runs under the desk. Par is 14 clicks.

Past the hall: a heavy door, the round security core, a badge reader (refuses the visitor badge), a hand scanner (accepts), and a printer that prints the record of Subject 001. Reading it sets `record_read`, E.V.A. says one line, the feeds light up, and the end of World 1 card follows. The card shows time and evidence and says World 2 is coming. Rules: `data/security_hall.json`, `scripts/puzzles/camera_route.gd`. Text: `data/levels/door_020.json`, `data/record_matches.json`.

## Door 020: Security

**Kind.** The final challenge of World 1. Harder: about 6 to 10 minutes.

**Memory.** That night. Mara, seven, crossed the security hall alone, in her yellow coat, with wet boots. She knew how the cameras turned because she had watched them every morning, holding her father's hand while he went through. She was small enough to slip under the low desk where no camera could see.

**Room.** Two parts.
1. **The security hall.** A long dark room with a floor of 5 by 7 steel plates, three cameras on the walls, and low consoles that block their view. Her small wet footprints cross it. At the near end, a security booth with a monitor.
2. **The core.** A round room behind a heavy door: a badge reader, a hand scanner, a printer, and a wall of monitors.

### Part 1: the camera route

**Puzzle: turn-based route past cameras.** The cameras do not move on their own. They turn one notch each time the player steps onto a plate ("the floor clicks, the cameras turn"). The player taps a neighbouring plate to step to it (the plates they can step to glow), or taps the plate they stand on to wait one click. A camera sees the plates in its cone, and consoles block the cone. If a camera sees the player after a step, its light turns red, a buzzer sounds, and the player is back at the start plate. Nothing else is lost.
- Each camera turns through four positions. The cycles are fixed, so the hall can be worked out.
- Her footprints show a safe route for most of the way. Then they go under a low desk that a grown-up cannot fit under. Here the player has to leave her route and wait two clicks behind a console instead. That is the "harder" part, and the plan should make it the only real thinking step.
- The shortest route is about 12 to 14 steps, proved by a search over (position, click count) in the tests.
- Rules: `camera_route.gd` (grid, consoles, camera cycles and cones, `step(to)`, `wait()`, `seen()`, `solved()`, `par()`). Data in `data/security_hall.json`.
- View: in the world. The plates are 1 m wide, so they are big targets under the crosshair. The player is moved onto the plate, as the lamp moves in Door 006.
- **Assist.** The booth monitor at the near end shows the hall from above with each camera's cone. A button steps it forward one click at a time, so the player can plan the route before walking it. It uses the same rules, so it is always right.

**Clues.** The footprints, the monitor in the booth, and a laminated card on the booth wall: "CAMERAS ADVANCE ON FLOOR CONTACT."

### Part 2: the core

No puzzle, but three beats, each one tap:
1. **Badge reader.** The player tries the visitor badge from Door 011. "VISITOR. NO ACCESS BEYOND RECEPTION." It is turned away.
2. **Hand scanner.** The outline on the glass is the same as the large handprint from Door 016. The player puts their hand on it. "ACCESS LEVEL 5. IDENTITY CONFIRMED." No name is shown.
3. **Printer.** It prints the experiment record. The player reads it.

**The experiment record (evidence `evidence_record`).**

```
EXPERIMENT RECORD

SUBJECT 000    [SEALED]

SUBJECT 001    VOSS, ELIAS
ROLE           DIRECTOR
ADMITTED BY    VOSS, ELIAS
ADMITTED       17 YEARS AGO
SESSION        12
```

That is the World 1 reveal: the record carries the player's own name. Nobody says it. The player puts it together from the wristband ("ADMITTED BY: SUBJECT 001"), the coat, the hand, the band with the same signature, and this page. Subject 000 is sealed and stays sealed until later worlds.

**After the record.** The wall of monitors comes on, one feed per door, all grey corridors. The feed labelled 100 is black. The lights go down, and the World 1 ending card replaces the prototype ending ("97 doors left" becomes the World 1 card).

**Evidence.** The reveal does not depend on how much evidence the player has found: the record always prints the name, so every player learns it. If the player has six or more pieces of evidence, a second sheet prints with the record, listing their evidence beside the line each piece matches. This replaces the earlier idea that the reveal "requires six or more", because the reveal must not be missable.

**Items and flags.** `hall_crossed`, `badge_refused`, `hand_scanned`, `record_read`, `world1_complete`, `door_021_open`.

**E.V.A.** At the hand scanner: "It will say yes. It always has." After the record: "You always read it twice." Both true. She omits everything else.

**Sounds.** `plate_step`, `camera_turn`, `camera_alarm` (short buzzer, not loud), `badge_deny`, `hand_scan`, `printer`, `monitors_on`, ambient `security_hum`. Voices `eva_scanner`, `eva_twice`.

**Tests.** Unit: the route search finds the par, a step into a cone is seen, consoles block cones, waiting turns the cameras, her footprint route fails at the low desk for the player. Playthrough: walk the par route, refuse the badge, scan the hand, read the record, check `world1_complete`.

**Performance.** Camera cones are flat, unlit, see-through shapes, not spotlights. At most two real lights in the hall and two in the core.

---

## New facts this plan adds

Checked against the bible. Four changes were made so nothing contradicts it: Door 017 moved from age five to six (the facility opened when she was six), Tape 09 now says the locks were keyed to one hand afterwards, the patch in Door 016 is years newer than the floor, and E.V.A.'s line in Door 013 is now strictly true. The new facts are:
- The facility opened when Mara was about six, and she visited it often.
- Mara spent a night in the facility's sick bay, in Bed 1, the bed the player wakes in.
- She crossed the security hall alone on the night she vanished (Door 020). The plan does not show what happened at the door.
- After Mara vanished, the building's locks were keyed to Voss's hand only (Tape 09). Before that night they were not, or she could not have reached the door.
- Someone covered Voss's name in the concrete and scratched it from his badge, long after the concrete was poured. The game does not say who.
- The experiment record lists a sealed SUBJECT 000 above Subject 001. The bible does not number Mara, so this stays sealed and unexplained in World 1.

## Evidence and clue ledger for this batch

| Door | New evidence | Plants |
|---|---|---|
| 011 | Visitor book page, host "Dr. E. V" | Her father worked here |
| 012 | Pairs card: "DADDY NEVER FINDS HIMSELF" | Faces withheld; the player is looking for himself |
| 013 | The director's coat, name scratched off | It fits the player |
| 014 | (story only: the yellow marble) | The father's name sanded away |
| 015 | Director's ID card, photo cut out, ACCESS: HAND | Door 020's scanner |
| 016 | The handprints | The player's hand is the father's |
| 017 | Mara's hospital band, same signature | Bed 1 is the player's bed |
| 018 | Tape 09 (three fragments) | The locks know one hand; the building remembers |
| 019 | Drawing of the big steel door with three dots | The three knocks (Ending C) |
| 020 | The experiment record | **World 1 reveal** |

Evidence goes from 10 to 19.

## Build order and checks

Same as Doors 004 to 010: one door at a time in number order, JSON in `data/levels/`, texts in `data/`, rules in `scripts/puzzles/`, views in `scripts/ui/`, and the playthrough extended through each new door. Generate each door's sounds and voice lines one at a time with `tools/asset_gen/audio.py`. Take pictures of each room and check that yellow appears only inside the memory. No partial puzzle state is saved (card flips, ring positions, dial, camera clicks all reset when the player leaves), so `SaveManager.VERSION` does not change. The test suite will grow by about a minute.

## Open questions

| Question | Suggested answer |
|---|---|
| Touch controls for walking? | Separate work, needed before release on touch. These doors do not wait for it. |
| Door 020: should getting caught three times turn the footprints into a full route? | Yes, as an easy option. The objective's hint names the low desk. |
| Door 017: a setting to tone down scary rooms? | Leave it for the settings menu later. Both scares can already be skipped by not looking. |
