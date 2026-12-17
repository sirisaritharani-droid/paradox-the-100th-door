# Roadmap

Each step ends with something you can play. Paste one prompt at a time into Claude Code, play the result, commit, then go on.

| Step | Result | Status |
|---|---|---|
| 1 | Core systems, Doors 001-003 | Done |
| 2 | Doors 004-010: power, water and light puzzles | Next |
| 3 | Doors 011-020, the security system, the first big reveal | |
| 4 | Chrono Core: past and present versions of one room | |
| 5 | Worlds 2 to 5, twenty doors each | |
| 6 | Four endings, achievements, Mac app | |

## Step 2 prompts

**Plan first**
> Read CLAUDE.md, docs/story_bible.md and the three files in data/levels. Plan Doors 004 to 010 in docs/level_design.md. For each door give the memory of Mara's it holds, the puzzle, the clues, and what the player learns. No two doors may use the same kind of puzzle. Do not write code yet.

**Then one door at a time**
> Build Door 004 from docs/level_design.md. Use the existing systems. Extend the playthrough test so it walks through the new door, run all tests, and show me pictures of the room.

**When something is wrong**
> [What you did, what you saw, what you expected.] Find the cause before changing anything, fix only that, and add a check to the tests so it cannot come back.

**When a room looks dull**
> Take pictures of this room. Tell me the three weakest things about how it looks, then fix those without moving anything the puzzle needs.
