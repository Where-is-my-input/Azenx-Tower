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
