# Roadmap

What is planned for Azenx Tower, roughly in order. This file is updated as items land.

## Done

- September 2024: the Godot Wild Jam 73 game. Arcade (10 floors and a boss) and Endless modes,
  generated floors, three enemies, axe, sword, fireball and bomb, teleport, levels, campfires,
  volume options, credits.

## Now

What's waiting on you, then the work queue, ranked in tiers A to E.

**Your decision (21 December 2026):** "A game to polish, the jam is over." So the work is tiers A and
B: fix and finish what is there. The two big code changes (N15, N16) wait in tier E.

**The order is still Claude's draft: nothing is being built until you say so.** Every item comes from a
survey on 21 December 2026: the code was read, and the game was run on Godot 4.8 in a scratch copy
by a script (nobody played it by hand).

Built items' notes will be kept in `docs/roadmap-built.md`, in this file's order: each leaves a
one-line stub here that links to them.

Size: **S** is up to a day, **M** a few days, **L** a week or more.

### Waiting on you
The questions for you are in [QUESTIONS.md](QUESTIONS.md). Answer there.

### Work queue (drafted 21 December 2026)
Work goes **top to bottom, one task at a time**. Claude's agents and Codex's tasks count
together. An item that touches the same systems as one in flight, or builds on one, waits for it.
Fixes and improvements come first; new features come last.

**Claiming.** Before starting an item, add `(being built: <name>)` to its line under **Open
items**, commit and push. Skip items already marked.

**The version** (project.godot's `application/config/version`, not set yet: N1 adds it) goes up
with every landing on main: a new feature raises the middle number and sets the last to 0
(0.1.48 → 0.2.0); a fix or a small change raises the last (0.2.0 → 0.2.1). Docs-only and
test-only changes don't bump.

**Effort follows size.**
- **Small changes get a low-effort build** (S items, or a change kept to one or two systems):
  make the change, run the tests that cover it, update the item here, commit, and report. No
  separate review, screenshots or multi-agent design. You test it by hand and say if it needs
  a review.
- **Bigger items** (L, or ones that reach across many systems) are reviewed before they're
  reported.
- **A fresh agent for each item,** briefed with the item's text, the files and systems it
  touches, the items it must not do or make harder, these rules, and what to report.

#### Open items
The queue at a glance, in its order. "after N..." items wait for that one to land first.

**Tier A**
- N1 (S) - move the project to Godot 4.8, with a clean log
- N2 (S) - a test runner and the first tests (after N1)
- N3 (S) - the boss gets stuck on one attack
- N4 (S) - the boss's bombs outlive the fight (after N3)
- N5 (M) - some floors wall off the exit
- N6 (S) - the same seed gives a different floor (after N5)
- N7 (S) - a new run keeps the last run's level and gear
- N8 (M) - play on a controller
- N9 (S) - no way to pause or leave a run (after N8)
- N10 (S) - the seed box traps the keyboard

**Tier B**
- N11 (S) - options and the Endless floor are forgotten on exit
- N12 (S) - the run timer shows wrong digits
- N13 (S) - a white glare beside small maps
- N14 (S) - a tidy repo with a CREDITS.md

**Tier C**

**Tier D**

**Tier E**
- N15 (M) - text ready for translation, typed code (after N8)
- N16 (L) - the turn rules in a model of their own (after N2, N15)

#### Added, by date

**Added 21 December 2026:** the first draft, 16 items as N1–N16, from the survey and not from
requests of yours. Bugs and controls are in A, small things in B, the two code changes in C.
Tiers D and E are empty on purpose: new features and where the game goes are yours to say
([QUESTIONS.md](QUESTIONS.md)).

**Your answer, 21 December 2026:** polish the game, don't grow it. N15 and N16 went from C to E.

#### A. Top priority: performance, bugs and broken controls
- <a id="n1"></a>N1. **Move the project to Godot 4.8, with a clean log (S).** Added 21 December 2026, from the survey.
  - The project is marked 4.3. In a scratch copy it imports on 4.8 with no error, and the menu,
    floors, campfire, boss, win and game over screens all open.
  - The first floor logs hundreds of "Cannot create tile" errors: the tileset scenes list tiles
    outside `tileset.png`, a 128×128 image holding 2×2 tiles. Remove those tiles.
  - The in-game HUD looks for a `tpSpell` node that isn't in its scene: one error per floor. Drop
    the line, unless you want a spell gauge.
  - The boss's animations point at nodes that don't exist, so being hit has parts that never show.
  - Set a version (`config/version`) and add `build/` to `.gitignore`.
  - **Done when:** the project is marked 4.8, and a run from the menu to the win screen logs no
    error.
- <a id="n2"></a>N2. **A test runner and the first tests (S, after N1).** Added 21 December 2026, from the survey.
  - The project has no tests. Install `wimi_test`.
  - First tests: every scene opens without an error; which scene each floor number leads to
    (normal, campfire, boss); levelling up.
  - **Done when:** `run_tests.sh` passes, and fails on a script error.
- <a id="n3"></a>N3. **The boss gets stuck on one attack (S).** Added 21 December 2026, from the survey.
  - Once the boss picks the rain of fire, it repeats it to the end of the fight: 40 turns in a row
    in the test run. Its bombs and its hundred swings are never seen again.
  - The cause: `cb_boss.gd` keeps `attacking` on after the rain, so no new attack is chosen.
  - **Done when:** a test plays 100 boss turns and sees all three attacks.
- <a id="n4"></a>N4. **The boss's bombs outlive the fight (S, after N3).** Added 21 December 2026, from the survey.
  - They are added outside the boss scene. After the boss fell, 7 were still in the game on the win
    screen, still counting turns, so they could go off on a later floor.
  - **Done when:** nothing from the fight is left after it is won or lost.
- <a id="n5"></a>N5. **Some floors wall off the exit (M).** Added 21 December 2026, from the survey.
  - In 200 generated floors, 15 (7.5%) had no walkable path from the player to the exit. Teleport
    may cross some of those walls; how many was not measured.
  - In 1 of the 200 the player started off the tile grid (`floorGenerated` uses a tile number as a
    pixel position).
  - **Done when:** a test finds a walkable exit and a player on the grid in every one of 1,000
    floors.
- <a id="n6"></a>N6. **The same seed gives a different floor (S, after N5).** Added 21 December 2026, from the survey.
  - The menu lets the player type a seed, but only the wall pattern follows it. The floor's size,
    the start, the exit, the enemies and the items are drawn at random each time: 25 visits to
    floor 0 with the seed "azenx" gave 25 sizes.
  - **Done when:** a test generates a floor twice from one seed and gets the same floor.
- <a id="n7"></a>N7. **A new run keeps the last run's level and gear (S).** Added 21 December 2026, from the survey.
  - Starting Arcade again after winning or dying only heals the player: a level 7 player with a
    sword starts floor 0 at level 7 with the sword.
  - If you meant it, this item goes: see the question in [QUESTIONS.md](QUESTIONS.md).
  - **Done when:** a new run starts at level 1, bare-handed, unless you say otherwise.
- <a id="n8"></a>N8. **Play on a controller (M).** Added 21 December 2026, from the survey.
  - The d-pad moves through the menu, but A does nothing: the project's own "accept" and "cancel"
    have keys only. No game action has a pad button.
  - Use `wimi_input` for rebinding and for prompts that follow the device in use. Today a pickup
    always shows both "Press numpad 8" and "Press V", and no screen lists the controls.
  - **Done when:** a run from the menu to the win screen can be played on a pad alone.
- <a id="n9"></a>N9. **No way to pause or leave a run (S, after N8).** Added 21 December 2026, from the survey.
  - Once a run starts, the only ways out are winning, dying or closing the window. The volume
    options open only from the main menu.
  - A pause menu: resume, options, main menu (`wimi_ui`). It stops the run timer.
  - P is set to both "pause" (a debug tool that no scene uses) and "spell": settle that here.
  - **Done when:** Esc or Start pauses, and the player can go back to the menu.
- <a id="n10"></a>N10. **The seed box traps the keyboard (S).** Added 21 December 2026, from the survey.
  - Moving down to the seed box in the main menu, up doesn't come back out, and Enter types a line
    break into the seed.
  - Make it a one-line box.
  - **Done when:** the keyboard can go in and out of it, and Enter never changes the seed.

#### B. Small improvements
- <a id="n11"></a>N11. **Options and the Endless floor are forgotten on exit (S).** Added 21 December 2026, from the survey.
  - The game saves nothing. The volumes and the floor Endless continues from last only until it
    closes.
  - Use `wimi_settings` for the volumes and `wimi_storage` for the floor.
  - Opening the options screen also plays the test sounds by itself.
  - **Done when:** both are still there after closing and opening the game.
- <a id="n12"></a>N12. **The run timer shows wrong digits (S).** Added 21 December 2026, from the survey.
  - The final time shows hundredths as if they were thousandths (`20.056` for 20.56 s), and an hour
    is counted only after 60.
  - On a loss it also counts the fade to the game over screen.
  - **Done when:** a test checks times under a minute, over a minute and over an hour.
- <a id="n13"></a>N13. **A white glare beside small maps (S).** Added 21 December 2026, from the survey.
  - On a floor narrower than the window, the fog picture behind the map shows as a bright white
    shape at the sides.
  - **Done when:** a screenshot of a 5×5 floor has a dark surround.
- <a id="n14"></a>N14. **A tidy repo with a CREDITS.md (S).** Added 21 December 2026, from the survey.
  - The credits screen names the authors, but no file lists the licences. The voice pack's readme
    states none: its page has to be checked. The `qubodup` pack (CC BY-SA 3.0) is not credited, and
    not used either.
  - Editor leftovers are committed: four `.tmp` files and a `.DS_Store`.
  - A 52 MB WAV of "Approaching the Tower" is never used; the game plays the MP3. Removing it makes
    a checkout smaller, not the history.
  - **Done when:** `CREDITS.md` lists every third-party asset with its licence, and the unused
    files are gone.

#### C. Bigger improvements
None for now: N15 and N16 moved to E with your answer.

#### D. New features (last)
None: the game is being polished, not grown. Any feature is yours to add.

#### E. Lower priority for now
- <a id="n15"></a>N15. **Text ready for translation, typed code (M, after N8).** Added 21 December 2026, from the survey.
  - The text built in code is fixed English. Pass it through `tr()`, in one file per language.
  - Type the scripts, and remove the code that is commented out or never reached.
  - Give the floor scene a name that isn't `debug`.
  - **Done when:** no player-facing text skips `tr()`, and the scripts compile with untyped code
    treated as an error.
- <a id="n16"></a>N16. **The turn rules in a model of their own (L, after N2, N15).** Added 21 December 2026, from the survey.
  - Turns run on physics overlaps and short waits, so what happens in a turn can depend on the
    frame rate and is hard to test. A model on the grid would decide moves, hits, spells and
    bombs, and the scenes would play the result.
  - Worth it only if the game grows; not needed to polish the jam version.
  - **Done when:** a test plays a whole floor with no scene, and the same seed and moves give the
    same result.

### Loose ends
Found in the survey, not ranked.

- A second hit in the same moment as the one that kills logs a script error (`player.gd`, `dead()`:
  the player is already out of the scene). The game over screen still opens. Forced by the test
  script, not seen in play.
- In Endless, the boss looks the same strength on floors 20, 30 and on: `cb_boss.gd` has a
  `levelScale()` that nothing calls. Read in the code, not played.
- Two directions held together aim diagonally but walk only sideways, and a fireball's picture
  points the wrong way on some diagonals. Read in the code, not played.
- The Web export was not tried on 4.8.

## Later
Ideas outside the queue, not to be started until you say so.
