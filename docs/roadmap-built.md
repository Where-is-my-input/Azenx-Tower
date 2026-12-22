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
