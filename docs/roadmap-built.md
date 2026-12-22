# Built

The notes of every finished item of [the roadmap](../ROADMAP.md), word for word.

### N1. Move the project to Godot 4.8, with a clean log

- N1. **Move the project to Godot 4.8, with a clean log (S).** Added 21 December 2026, from the survey.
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
  - ✅ **Built (21 December 2026).** The project opens on Godot 4.8 with its log clean from the menu to the win and game over screens.
    - The 125 tiles outside their pictures are gone, and with them the 375 error lines a floor logged. No map used them.
    - The line that looked for the missing `tpSpell` gauge is gone. The boss's hit animation no longer plays on the blow that kills it.
    - **A correction:** the survey said the boss's animations point at nodes that don't exist. They do exist; the warnings came only from animating a boss that had just been removed.
    - **Tests:** a scripted run in a window (menu, options, credits, normal floors, campfire, boss, win, second run, game over) logged no error while playing. Quitting still logs a few "leaked at exit" lines, which the player never sees.
    - **Try by hand:** open the project in the 4.8 editor. A Web export was not tried.

### N2. A test runner and the first tests

- N2. **A test runner and the first tests (S, after N1).** Added 21 December 2026, from the survey.
  - The project has no tests. Install `wimi_test`.
  - First tests: every scene opens without an error; which scene each floor number leads to
    (normal, campfire, boss); levelling up.
  - **Done when:** `run_tests.sh` passes, and fails on a script error.
  - ✅ **Built (21 December 2026).** `wimi_test` 1.9.0 is installed, with the first suite.
    - `tests/floors_test.gd` checks which scene each floor number leads to, that every menu screen and each kind of floor opens, and what a level gives. `tests/play.gd` puts a player on a floor for the suites.
    - `Global.floorScene()` says where a floor number leads without going there.
    - The player is freed when the game closes, so quitting logs less.
    - **Tests:** 4 pass, 35 checks, in about 2 seconds (`--test=res://tests/`). `wimi_test` itself fails a run on a script error.

### N3. The boss gets stuck on one attack

- N3. **The boss gets stuck on one attack (S).** Added 21 December 2026, from the survey.
  - Once the boss picks the rain of fire, it repeats it to the end of the fight: 40 turns in a row
    in the test run. Its bombs and its hundred swings are never seen again.
  - The cause: `cb_boss.gd` keeps `attacking` on after the rain, so no new attack is chosen.
  - **Done when:** a test plays 100 boss turns and sees all three attacks.
  - ✅ **Built (21 December 2026).** After the rain of fire the boss picks a new attack, as it does after the others.
    - **Tests:** `tests/boss_test.gd` plays 100 boss turns and sees all three attacks, each more than 3 times.
    - **Try by hand:** the floor 10 fight; it is harder to predict now.

### N4. The boss's bombs outlive the fight

- N4. **The boss's bombs outlive the fight (S, after N3).** Added 21 December 2026, from the survey.
  - They are added outside the boss scene. After the boss fell, 7 were still in the game on the win
    screen, still counting turns, so they could go off on a later floor.
  - **Done when:** nothing from the fight is left after it is won or lost.
  - ✅ **Built (21 December 2026).** The boss's bombs lie in its room and go when the room does. An exploded bomb is removed; before, it stayed, unseen.
    - **Tests:** `tests/boss_test.gd` checks that nothing lands outside the room and that all bombs are gone once they went off.
    - **Try by hand:** beat the boss in Endless while bombs are on the floor, then climb on.

### N5. Some floors wall off the exit

- N5. **Some floors wall off the exit (M).** Added 21 December 2026, from the survey.
  - In 200 generated floors, 15 (7.5%) had no walkable path from the player to the exit. Teleport
    may cross some of those walls; how many was not measured.
  - In 1 of the 200 the player started off the tile grid (`floorGenerated` uses a tile number as a
    pixel position).
  - **Done when:** a test finds a walkable exit and a player on the grid in every one of 1,000
    floors.
  - ✅ **Built (21 December 2026).** The start and the exit are always in the floor's largest open area, never on the same tile, and the player always starts on the grid.
    - The top left corner, where the game puts a player who gets stuck, is joined to that area: walls in between are dug out.
    - Closed pockets still exist elsewhere; teleport reaches them.
    - **The numbers:** 0 of 1,000 generated floors are blocked (15 of 200 were), about 3 ms each.
    - **Tests:** `tests/generation_test.gd`.
    - **Try by hand:** a few small floors, to see that they still feel right.

### N6. The same seed gives a different floor

- N6. **The same seed gives a different floor (S, after N5).** Added 21 December 2026, from the survey.
  - The menu lets the player type a seed, but only the wall pattern follows it. The floor's size,
    the start, the exit, the enemies and the items are drawn at random each time: 25 visits to
    floor 0 with the seed "azenx" gave 25 sizes.
  - **Done when:** a test generates a floor twice from one seed and gets the same floor.
  - ✅ **Built (21 December 2026).** The same seed and floor number give the same floor: size, walls, start, exit, enemies, spikes and items. Fights still roll their own dice.
    - Floors of the seed "azenx" are not the ones of the jam version.
    - **Tests:** `tests/generation_test.gd` lays a floor twice and compares everything on it.
    - **For you to decide:** whether enemies and items should follow the seed too, as they do now, or only the map.

### N7. A new run keeps the last run's level and gear

- N7. **A new run keeps the last run's level and gear (S).** Added 21 December 2026, from the survey.
  - Starting Arcade again after winning or dying only heals the player: a level 7 player with a
    sword starts floor 0 at level 7 with the sword.
  - If you meant it, this item goes: see the question in [QUESTIONS.md](QUESTIONS.md).
  - **Done when:** a new run starts at level 1, bare-handed, unless you say otherwise.
  - ✅ **Built (21 December 2026).** Arcade always starts with a new climber: level 1, bare-handed, no spell, on floor 0.
    - Endless still goes on from the highest floor reached, and now with the level and gear of the climber who got there, whatever Arcade runs came after. A level 1 climber would have no chance on those floors.
    - **Tests:** `tests/run_test.gd`.
    - **Try by hand:** win or lose an Arcade run, start another; then start Endless.
    - **For you to decide:** whether Endless should start over too.
