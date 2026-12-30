# Progress: World 4

A new session should read this file, then carry on with the first item under "Left".

## The task (given 2026-12-30)
1. Plan World 4 (Doors 061-080) in `docs/level_design_world4.md`. Commit and push.
2. World 4 setup: its own scene, "Go on" on the World 3 card, saving, replay, profiles, a World 4 Doors tab, a `world=4` test.
   Run `shared`, `bridge` and `world=4`. Commit and push.
3. Build Doors 061 to 070, one after the other: sounds, E.V.A. line, replay entry, test with `world=4 only=N`, pictures of
   room and notes, commit and push each. After three failed tries on a test, skip the door and write why.
After each step and door update this file. Do NOT run the full test of all worlds. At the end run `world=4` and `bridge`,
then give a short summary without spoiling the ending. Make every choice yourself, the simplest good one, and write it down.

## The second task (given 2026-12-30)
Build Doors 071 to 080 the same way as 061-070. 080 (the Timekeeper) takes 6-10 minutes, fair, with a journal hint for every
step and a reveal that cannot be missed; World 4 ends with a card saying World 5 is coming. At the end run the FULL test of
all worlds and give a short summary without spoiling anything.

## Done
- Step 1: the plan.
- Step 2: the World 4 setup (hallway, "Go on", saving, replay, profiles, Doors tab, tests). `shared` 790, `world=4` 39, `bridge` 131, all passed.
- 061 The Core: test 33/33. Committed and pushed.
- 062 Floor Is Water: test 53/53. Committed and pushed.
- 063 Bean Pots: test 87/87. Committed and pushed.
- 064 Someone Still: test 48/48. Committed and pushed.
- 065 Safe Places: test 69/69. Committed and pushed.
- 066 Taller: test 31/31. Committed and pushed.
- 067 The Little Engine: test 67/67. Committed and pushed.
- 068 Waiting Up: test 38/38. Committed and pushed.
- 069 The Kitchen Clock: test 53/53. Committed and pushed.
- 070 One Coat: test 34/34. Committed and pushed.
- Final runs: `world=4` 552 passed, 0 failed (about 4.5 min); `bridge` 131 passed, 0 failed.
- 071 Plate Stack: test 51/51. Committed and pushed.
- 072 Mixing Blue: test 46/46. Committed and pushed.
- 073 The Night Before: test 35/35. Committed and pushed.
- 074 Potato Prints: test 43/43. Committed and pushed.
- 075 The Long Drawing: test 34/34. Committed and pushed.
- 076 Last Button: test 37/37. Committed and pushed.
- 077 Both Doors: test 34/34. Committed and pushed.
- 078 Tidy the Shed: test 50/50. Committed and pushed.
- 079 The Raincoat Hook: test 37/37. Committed and pushed.
- 080 The Timekeeper: test 117/117, including the ending and its card. Committed and pushed.

## Left
080 (the Timekeeper), then the full test of all worlds.

## Skipped
None.

## For the user to check
- World 4 Doors 061-070 have not been played by hand. The test walks them; pictures are still frames, so the clock turning (069) has not been watched.
- The new World 4 sounds and E.V.A. lines have not been listened to.
- The "now" rooms are deliberately dim. Check they are not too dark on your screen, and check touch and the Fast setting on the MacBook Air.
- Scares (064, 068): check they feel right, with Calm scares on and off.
- A puzzle left half done (063 pots, 065 hiding places, 067 train, 069 gears) starts fresh after quitting. Finished doors are saved.
- After Door 070 the lamp of Door 071 lights, but it stays shut: it is not built yet, and there is no card saying so.
- Plan changes made while building are under "Door 0NN as built" in `docs/level_design_world4.md` (for example, 063 has four pots, not three).
- World 3: Door 060 has not been played by hand; new sounds (047-060) have not been listened to.
- The Door 060 test (`world=3 only=60`) hung once, for over 10 minutes, and then passed three times in a row in 73 s. Cause unknown.
