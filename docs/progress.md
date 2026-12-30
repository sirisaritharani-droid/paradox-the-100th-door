# Progress: World 3

A new session should read this file, then carry on with the first door under "Left".

## The task (given 2026-12-30)
Build Doors 056 to 060 from `docs/level_design_world3.md`, one after the other, without stopping to ask anything.
For each door: its sounds and E.V.A. recording, its replay entry, a test run with `world=3 only=N` (only that door),
fix what fails, check pictures of the room and its notes, commit and push it by itself. If a failing test cannot be
fixed after three tries, skip the door, write why here, and go on. Extend the lift to every ring that needs it.
Door 060 is the final challenge of World 3: extra care, 6 to 10 minutes, fair, a clear journal hint for every step,
a reveal that cannot be missed, and an end card like Worlds 1 and 2 that says World 4 is coming.
After each door, update this file. At the end: run the full test (about 32 min) and give a short summary without
spoiling anything.

## Done
Doors 001-055 were finished before this task.
- 056 Which Rabbit: test 50/50; the lift now reaches ring 4 (Doors 045, 050, 055 re-tested). Committed and pushed.
- 057 Lockdown: test 35/35. Committed and pushed.
- 058 End Over End: test 60/60. Committed and pushed.
- 059 The Last File: test 34/34. Committed and pushed.
- 060 The Administrator: test 110/110. Committed and pushed.

## Left
Nothing. World 3 is complete. The full test of all worlds passed: 4476 checks, 0 failed.

## Skipped
None.

## For the user to check
- Doors 047-055: no new sound has been listened to, and no new door has been played by hand: only the tests and pictures.
- Door 048: the floor puzzle is a tilted board at table height, and it has one solution: check it is not too hard.
- Doors 052 and 054: play them by hand once and check they feel fair.
- Door 053: listen to the four goodnights; each should sound more wrong than the last.
- Door 020 (fixed): stepping back out of the camera hall used to leave the player stuck outside it.
- Door 057: walk it once with sound, and once with Calm scares on. The passage is straight, not curved as planned.
- Door 060: play it by hand. Are the three boards fair, and is it 6 to 10 minutes? Listen to the Administrator voice, which is new.

## How a door is added (what has worked)
`data/levels/door_XXX.json` (3 objectives), a line in `voice_lines.json`, an entry in `replay.json`, sound code in
`tools/asset_gen/audio.py` (then run it for just the new ids), a `_room_XXX()` in `tools/build_world_03.gd` and `BUILT`,
`ROOMS` in `world_03.gd`, a `_door_XXX` in `tests/suites/world_03.gd`, views in `tests/shots.gd`, an "as built" note in the
plan, and the door numbers in `CLAUDE.md`. Import, rebuild the scene, then test.
