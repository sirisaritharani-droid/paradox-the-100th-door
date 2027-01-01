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
- Full test of all worlds: 5740 passed, 0 failed (about 45 min).

## World 5
- Setup: scene, "Go on" from the World 4 card, save (version 3, keeps endings seen), replay, players, Doors tab, `world=5` test.
- 081 Goodnight, Doors: built, its test passes. Committed and pushed.
- 082 Cat's Cradle: built, its test passes. Committed and pushed.
- 083 One Thing Less: built, its test passes. Committed and pushed.
- 084 Hopscotch: built, its test passes. Committed and pushed.
- 085 Marble Jars: built, its test passes. Committed and pushed.
- 086 The Tin: built, its test passes. Committed and pushed.
- 087 Snowflakes: built, its test passes. Committed and pushed.
- 088 Who Is That: built, its test passes. Committed and pushed.
- 089 Bath Islands: built, its test passes. Committed and pushed.
- 090 Tea for Three: built, its test passes. Committed and pushed.
- 091 The Kite: built, its test passes. Committed and pushed.
- 092 Eleven Chairs: built, its test passes. Committed and pushed.
- 093 Picture Dominoes: built, its test passes. Committed and pushed.
- 094 Rubbed Out: built, its test passes. Committed and pushed.
- 095 The Last Time: built, its test passes. Committed and pushed.
- 096 Two Baskets: built, its test passes. Committed and pushed.
- 097 Windows at Night: built, its test passes. Committed and pushed.
- 098 Up and Down: built, its test passes. Committed and pushed.
- 099 Do What I Did: built, its test passes. Committed and pushed.

- 100 The 100th Door: built with its four endings, the final card and the credits; its test plays every ending with real key presses. Committed and pushed.

- Full test of all worlds: 7459 passed, 1 failed (about 54 min). The one that failed was an old check in World 4 that expected its end card to say World 5 was still to come; the game was right, the check was corrected, and World 4 was run again: all passed. The full test was not run a second time.

## Left
Nothing. All 100 doors are built.

## Skipped
None.

## After Door 100
- Help for new players: a four-screen intro (once per player, with Skip), tips in Doors 1 to 3, a "Goal:" line that stays in the corner, a reminder of J when stuck (90 s without progress in Doors 1 to 3, 3 min later), How to play in both menus, and a Tips switch in Settings. The words are in `data/guide.json`.
- Vague goals were reworded in plain words in 11-19, 25, 28, 48, 50, 69, 70 and 81-100. Pages in the main menu now use the whole height, so nothing runs off the bottom.

## For the user to check
- **The start of the game, as a new player:** make a new player and see whether the intro and tips come at a good pace.
- **Door 100:** play it yourself; the pace, the new sounds, music and voices have only been checked by test and in still pictures.
- **Credits:** there is no name in them. Add yours in `data/credits.json`.
- World 5 (Doors 081-100) has not been played by hand, its new sounds and voice lines have not been listened to, and it has not been tried with touch or on the MacBook Air. The notes in 083, 088, 092 and 095 are enlarged for reading from across the room. Calm scares on and off in 095.
- World 4 (Doors 061-080) has not been played by hand. The test walks it; pictures are still frames, so moving things (clocks, the gears, the reveal in 080) have not been watched.
- **Door 080 most of all:** play it through once. Check it takes 6 to 10 minutes, the journal hints are enough, and the reveal plays at a good pace. The hints are written to give each answer in full.
- The new World 4 sounds and voice lines have not been listened to (E.V.A., and the woman's voice in 077 and 080).
- The people in 080 are simple shapes with blank faces. Say if you want them more detailed.
- The "now" rooms are deliberately dim. Check they are not too dark on your screen, and check touch and the Fast setting on the MacBook Air. 078 and 080 let you tap from further away.
- Scares (064, 068, 073, 077): check they feel right, with Calm scares on and off.
- A puzzle left half done starts fresh after quitting. Finished doors, and the finished stages of 080, are saved.
- Plan changes made while building are under "Door 0NN as built" in `docs/level_design_world4.md`.
- World 3: Door 060 has not been played by hand; new sounds (047-060) have not been listened to.
- The Door 060 test (`world=3 only=60`) hung once, for over 10 minutes, and then passed three times in a row in 73 s. Cause unknown.

## "Show me the next step" (added after Door 100)
- Every door has it: H, the pause menu, the journal page, and an offer after 3 fails or 2 minutes without progress. Settings has "Show next step help" (on).
- `-- help` finishes each door using only the helper. It moves the player straight to the lit thing, so it does not check that the walk there is easy.
- Also fixed: replaying Door 039 from the Doors tab took away the yellow stub the door needs (data/replay.json).
- Not tried by hand or with touch. On a touch screen, tap the offer, the pause menu entry or the journal button.

## Door 100: what differs from the plan (SPOILERS, do not read before playing)
The story bible and the plan agree on all four endings. One line of the plan that the bible does not have was left out: in
ending D, "He still knows her name". Smaller building choices are under "Door 100 as built" in `docs/level_design_world5.md`.

## Release 1.0: installers for Mac and Windows

- `tools/build_release.sh` builds everything into `builds/` (not committed).
- Mac: a `.dmg` with the game and an Applications shortcut. Universal, ad-hoc signed, not notarised.
- Windows: an NSIS `Setup.exe`, installed per user (no administrator password), with desktop and Start menu shortcuts and an uninstaller. Saves are left alone.
- New app icon (Door 100) and itch.io cover, made by `tools/store_art.gd`.
- Checked: the Mac app opens to the main menu. **Not yet tried: the Windows installer and game on a real Windows laptop.**
- With no players yet, "Who's playing?" is a welcome that asks for a name (Start or Quit).
- The packages were listed file by file: no saves, player list or settings are in them.
