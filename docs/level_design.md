# Level design: Doors 004 to 010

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
