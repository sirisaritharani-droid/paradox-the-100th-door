# Progress: World 3, Doors 047 to 055

A new session should read this file, then carry on with the first door under "Left".

## The task (given 2026-12-30)
Build Doors 047 to 055 from `docs/level_design_world3.md`, one after the other, without stopping to ask anything.
For each door: its sounds and E.V.A. recording, its replay entry, a test run with `world=3 only=N` (only that door),
fix what fails, check pictures of the room and its notes, commit and push it by itself. If a failing test cannot be
fixed after three tries, skip the door, write why here, and go on. A door on a higher ring: extend the lift.
After each door, update this file. At the end: run `world=3`, `bridge`, then the full test (about 25 min), and give a
short summary without spoiling the puzzles.

## Done
Doors 001-046 were finished before this task.
- 047 Birthdays: test 32/32, room and note checked. Committed and pushed.
- 048 Keeping Watch: test passed, board checked. Committed and pushed.
- 049 Deleting: test 32/32, checked. Committed and pushed.
- 050 That Never Happened: test 62/62; the lift now reaches ring 3. Committed and pushed.
- 051 The Original: test 33/33. Committed and pushed.
- 052 Copy and Paste: test 61/61. Committed and pushed.
- 053 The Wrong Goodnight: test 37/37. Committed and pushed.
- 054 Bead Tray: test 45/45. Committed and pushed.
- 055 The Boss Chair: test 37/37. Committed and pushed.

## Left
then the final tests and summary.

## Skipped
None.

## For the user to check
- Door 048: the floor puzzle is a tilted board at table height, not a floor. The blocks make a few big shapes, and there is only one solution: check it is not too hard.
- Door 052: play it by hand once; the eight pieces must use both shapes or one shape cleverly, check it feels fair.
- Door 053: listen to the four goodnights; each should sound more wrong than the last.
- Door 054: play it by hand once; it is five turns from done.

## How a door is added (what has worked)
`data/levels/door_XXX.json` (3 objectives), a line in `voice_lines.json`, an entry in `replay.json`, sound code in
`tools/asset_gen/audio.py` (then run it for just the new ids), a `_room_XXX()` in `tools/build_world_03.gd` and `BUILT`,
`ROOMS` in `world_03.gd`, a `_door_XXX` in `tests/suites/world_03.gd`, views in `tests/shots.gd`, an "as built" note in the
plan, and the door numbers in `CLAUDE.md`. Import, rebuild the scene, then test.
