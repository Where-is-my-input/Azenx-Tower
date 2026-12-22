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
    - **Your answer (21 December 2026):** the seed fixes the enemies and items too: "Fine."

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
    - **Your answer (21 December 2026):** Arcade at level 1, bare-handed: "Fine." Endless: "start over", built as N7a below.

### N7a. Endless starts over too

- **Endless starts over too (S).** Added 21 December 2026, from your answer on N7.
  - **Your answer (21 December 2026):** "start over"
  - **Done when:** a new Endless run starts on floor 0 with a level 1, bare-handed climber.
  - ✅ **Built (21 December 2026).** Every run, Arcade or Endless, starts with a new climber on floor 0. This replaces the Endless part of N7 and N11: the game no longer keeps the highest floor or its climber, only the options.
    - **Tests:** `tests/run_test.gd`, both modes.

### N8. Play on a controller

- N8. **Play on a controller (M).** Added 21 December 2026, from the survey.
  - The d-pad moves through the menu, but A does nothing: the project's own "accept" and "cancel"
    have keys only. No game action has a pad button.
  - Use `wimi_input` for rebinding and for prompts that follow the device in use. Today a pickup
    always shows both "Press numpad 8" and "Press V", and no screen lists the controls.
  - **Done when:** a run from the menu to the win screen can be played on a pad alone.
  - ✅ **Built (21 December 2026).** The whole game plays on a pad: d-pad or left stick to walk, A attack, X spell, B teleport, LB/RB its range, Y pick up, Start pause; A and B in the menus.
    - The Controls page of the options lists every key and button, and each can be changed (`wimi_settings` 1.7.1 with `wimi_input` 1.2.0).
    - A pickup says "Press V" or "Press Y", after the device used last.
    - A stick walks in four directions; keys still aim diagonally.
    - **Tests:** `tests/controls_test.gd` plays with sent pad events: menu, attack, spell, teleport range, pause, options, leaving, credits, doors.
    - **Not verified:** a real pad in hand, and a whole run from floor 0 to the win on one.
    - **Your answer (21 December 2026):** the button layout: "Fine."

### N9. No way to pause or leave a run

- N9. **No way to pause or leave a run (S, after N8).** Added 21 December 2026, from the survey.
  - Once a run starts, the only ways out are winning, dying or closing the window. The volume
    options open only from the main menu.
  - A pause menu: resume, options, main menu (`wimi_ui`). It stops the run timer.
  - P is set to both "pause" (a debug tool that no scene uses) and "spell": settle that here.
  - **Done when:** Esc or Start pauses, and the player can go back to the menu.
  - ✅ **Built (21 December 2026).** Esc or Start pauses: Resume, Options, Main Menu. The run timer waits; the music goes on.
    - Leaving a run keeps the highest floor for Endless. P is now only the spell key.
    - **Tests:** `tests/controls_test.gd`; a screenshot of the menu was looked at.

### N10. The seed box traps the keyboard

- N10. **The seed box traps the keyboard (S).** Added 21 December 2026, from the survey.
  - Moving down to the seed box in the main menu, up doesn't come back out, and Enter types a line
    break into the seed.
  - Make it a one-line box.
  - **Done when:** the keyboard can go in and out of it, and Enter never changes the seed.
  - ✅ **Built (21 December 2026).** The seed is a one-line box: up and down leave it, also while typing, and Enter never changes it.
    - On a pad the box can be reached but not typed in.
    - **Tests:** `tests/controls_test.gd`.

### N11. Options and the Endless floor are forgotten on exit

- N11. **Options and the Endless floor are forgotten on exit (S).** Added 21 December 2026, from the survey.
  - The game saves nothing. The volumes and the floor Endless continues from last only until it
    closes.
  - Use `wimi_settings` for the volumes and `wimi_storage` for the floor.
  - Opening the options screen also plays the test sounds by itself.
  - **Done when:** both are still there after closing and opening the game.
  - ✅ **Built (21 December 2026).** Volumes, window options and changed controls are kept (`user://settings.cfg`), and so are the highest floor and the climber who got there (`user://climb.json`, `wimi_storage` 1.8.0). A broken file starts over.
    - The climb is saved at every new highest floor, not only when the run ends.
    - Opening the options is silent; changing a volume plays its sound.
    - The music's 100% is the level the jam version started with.
    - **Tests:** `tests/saves_test.gd`.
    - **Try by hand:** close and open the game in the browser version, which was not tried.

### N12. The run timer shows wrong digits

- N12. **The run timer shows wrong digits (S).** Added 21 December 2026, from the survey.
  - The final time shows hundredths as if they were thousandths (`20.056` for 20.56 s), and an hour
    is counted only after 60.
  - On a loss it also counts the fade to the game over screen.
  - **Done when:** a test checks times under a minute, over a minute and over an hour.
  - ✅ **Built (21 December 2026).** The time reads hours:minutes:seconds.thousandths and counts only play: it stops at the death, at the Arcade win and while paused.
    - **Tests:** `tests/saves_test.gd`, from 7 ms to over an hour.

### N13. A white glare beside small maps

- N13. **A white glare beside small maps (S).** Added 21 December 2026, from the survey.
  - On a floor narrower than the window, the fog picture behind the map shows as a bright white
    shape at the sides.
  - **Done when:** a screenshot of a 5×5 floor has a dark surround.
  - ✅ **Built (21 December 2026).** The fog behind the map is a dark blue instead of white.
    - **Checked:** a screenshot of a 6×5 floor.

### N14a. Delete the unused files

- **Delete the unused files (S).** Added 21 December 2026, split from N14.
  - ✅ **Built (21 December 2026).** You said to delete them: the 52 MB WAV of "Approaching the Tower" (the game plays the MP3), the `qubodup` sounds and the jam cards.
    - Nothing in the game used them. They stay in the git history, so a clone is no smaller.

### N17. The Endless boss grows with the floors

- **The Endless boss grows with the floors (S).** Added 21 December 2026, from a loose end.
  - **Your answer (21 December 2026):** "it should grow stronger"
  - **Done when:** the boss on floor 20 is stronger than on floor 10, and the one on 30 stronger still.
  - ✅ **Built (21 December 2026).** Its attack, health and XP grow by the other enemies' formula, counted from floor 10, so the Arcade boss is unchanged.
    - Attack / health / XP: floor 10: 5 / 50 / 50, floor 20: 12 / 64 / 99, floor 30: 20 / 80 / 156.
    - **Tests:** `tests/boss_test.gd`, floors 10, 20, 30 and 50.
    - **Not verified:** how hard it feels; nobody has played to floor 20 with it.

### Found on the way, 21 December 2026

Fixed with N8, since a run could not be played through without them:

- **A new floor could be skipped, or hurt, on arrival.** For one step the physics still had the player where they stood on the last floor. A door there opened, a spike there hit. In the test, 3 of 3 such floors were skipped before the fix, none after.
- **The boss room after a very small floor** could put the player in the corner instead of before the boss.
- **Every door and every death logged an engine error on 4.8.** N1's check had not walked through a door, so its "clean log" was too early.
- A second hit in the same moment as the killing one no longer logs a script error.

### N14. A tidy repo with a CREDITS.md

- N14. **A tidy repo with a CREDITS.md (S).** Added 21 December 2026, from the survey.
  - The credits screen names the authors, but no file lists the licences. The voice pack's readme
    states none: its page has to be checked. The `qubodup` pack (CC BY-SA 3.0) is not credited, and
    not used either.
  - Editor leftovers are committed: four `.tmp` files and a `.DS_Store`.
  - A 52 MB WAV of "Approaching the Tower" is never used; the game plays the MP3. Removing it makes
    a checkout smaller, not the history.
  - **Done when:** `CREDITS.md` lists every third-party asset with its licence, and the unused
    files are gone.
  - ✅ **Built (21 December 2026).** `CREDITS.md` lists every third-party asset, its author, page and licence. The four `.tmp` files and the `.DS_Store` are gone and ignored.
    - The voice pack is CC0. "Approaching the Tower" and "Spell 4 (fire)" need the credit the game already gives.
    - **Not verified:** OpenGameArt's pages could not be opened, so its licences come from search results about them. The boss music's licence was not found.
  - **Your answer (21 December 2026):** keep the boss music, "Highly Volcanic Stakes".
    - The unused files wait for your answer: N14a.

### N15. Text ready for translation, typed code

- N15. **Text ready for translation, typed code (M, after N8).** Added 21 December 2026, from the survey.
  - The text built in code is fixed English. Pass it through `tr()`, in one file per language.
  - Type the scripts, and remove the code that is commented out or never reached.
  - Give the floor scene a name that isn't `debug`.
  - **Done when:** no player-facing text skips `tr()`, and the scripts compile with untyped code
    treated as an error.
  - ✅ **Built (22 December 2026).** Every script is typed, and untyped code is now a compile error. Everything the player reads goes through `tr()` or is a scene's text.
    - `translations/azenx.pot` lists every text; `tools/strings.gd` makes it. A language is a `<language>.po` made from it.
    - The normal floor is `code/world/floor.tscn`. The leftover debug scenes and keys are gone, and so is the hidden door label.
    - Shared modules updated: `wimi_input` 1.6.0, `wimi_settings` 1.10.0, `wimi_test` 1.11.1.
    - Changed on the way: fireballs point where they fly, also diagonally, and the boss music repeats until the fight ends.
    - **Tests:** `tests/strings_test.gd` (the list is up to date; the game's messages come out translated).
    - **Built by** Opus 5.6.
    - **For you to decide:** which languages, if any.

### N18. What the review found

- **What the review found (M).** Added 22 December 2026: a second agent read all of the code, and each finding was checked before it was fixed.
  - ✅ **Built (22 December 2026).** For the player:
    - Picking up a weapon during a swing no longer freezes the game.
    - Nobody can teleport out of the map. On small floors, or in a wide browser window, a long teleport went over the walls.
    - The shortest teleport always works, with whatever mana is left, so a walled-in climber can get out.
    - The boss's hundred swings now hit a player who attacks that turn. They only hit those who moved or cast.
    - The boss's bombs burst in eight directions. The diagonal blasts used to go sideways, so three hit at once left and right.
    - A bomb pays an enemy's XP once, and beating the boss with a bomb climbs one floor, not up to three.
    - A climber who dies as they win or reach the door is dead, instead of climbing on with 0 health that nothing could take.
    - A diagonal fireball that touches two things is one turn, not two.
    - Any seed can be typed: X and Backspace closed the box.
    - Numbers float in the boss room and at campfires too. The level-up sound follows the effects volume. The health number no longer passes the maximum.
    - The credits close with a click, and name the CC BY 3.0 licence where it's owed.
    - Enemies stop with the pause, and goblins face the right way.
  - **Tests:** `tests/rules_test.gd`, `tests/controls_test.gd`.
  - **Not tested:** the pause in the middle of the enemies' turn, the swing cut short by the boss's death, and the goblin's facing.
  - **Reviewed and built by** Opus 5.6.

### N20. The tower is made of stone

- N20. **The tower is made of stone (M).** Added 22 December 2026.
  - Normal floors, campfires and the boss room get paved floors, brick walls and torches, instead of flat
    blue on black. The tiles are the ones already in `assets/tilesets/dungeon_tiles.png` (CC0).
  - What is wall and what is floor stays exactly as it is.
  - **Done when:** the three kinds of floor look like one place, in screenshots before and after.
  - **Built (22 December 2026, Claude Opus 5.6):** `code/tile_set/stone.gd` draws every floor: paving with joints
    that show the steps, brick walls, lit rims, and torches with a flickering light that stays out of the walls.
    It only draws: the tile maps still decide what is wall, and are hidden. The flat fog picture behind the
    normal floors and the boss is gone from the scenes.
  - The same seed gives the same floor, stones and torches (`tests/stone_test.gd`).
  - Checked: 42 game tests pass; the three kinds of floor looked at in windowed screenshots, before and after in
    `docs/references/n20/`. Not checked in a browser.

### N21. Fights that read at a glance

- N21. **Fights that read at a glance (M, after N20).** Added 22 December 2026.
  - A clear mark for where a teleport lands, in place of the red square; tiles about to be hit are marked;
    hits flash; health bars only on hurt enemies; swords that no longer float faintly over the player.
  - **Done when:** every danger is seen a turn before it hurts, in a screenshot of the boss.
  - **Built (22 December 2026, Claude Opus 5.6):** red tiles (`code/hazards/danger.gd`) show where the boss's
    swings, fire and bombs hit next turn; the boss now picks its fire columns one turn earlier, at the same odds.
    A red ! stands over an enemy in reach of the player. The teleport has its own marker (`code/player/aim.gd`):
    blue lands, red is blocked, grey is recharging. Whoever is hit blinks, enemies show their health only once hurt, and
    the faint swords are now pale tiles showing the weapon's reach.
  - Not covered: an enemy that comes into reach and strikes in the same turn has no ! before that blow.
  - Checked: 47 game tests pass (`tests/danger_test.gd` is new); looked at in windowed screenshots, before and
    after in `docs/references/n21/fights.png`. Not checked in a browser, nor played by hand.

### N22. A HUD of one piece

- N22. **A HUD of one piece (M, after N20).** Added 22 December 2026.
  - Health, mana, XP, weapon, spell and floor in stone panels with icons; the messages in a tidy log.
  - **Done when:** nothing overlaps the edges, at 1152x648 and in a wide window.
  - **Built (22 December 2026, Claude Opus 5.6):** stone panels from one theme, `code/HUD/stone.tres`: level, attack,
    health, mana and XP together at the top left, the floor at the bottom left, weapon, spell and teleport as slots
    with pictures at the bottom right, and at most 12 lines of messages. Health is red everywhere, enemies included.
  - Checked: 49 game tests pass (`tests/hud_test.gd`: true numbers, nothing off the edges or overlapping, with very long names and
    numbers); looked at in windowed screenshots at 1152x648 and 1600x648, where the picture keeps its shape. Before and after in
    `docs/references/n22/hud.png`. Not checked in a browser.

### N23. Menus and screens in the same look

- N23. **Menus and screens in the same look (M, after N22).** Added 22 December 2026.
  - Main menu, options, pause, credits, win and game over share one theme.
  - **Done when:** each has a screenshot beside its old one.
  - **Built (22 December 2026, Claude Opus 5.6):** `code/HUD/stone.tres` is now the whole project's theme, so the main
    menu, the options (the shared `wimi_settings` menu, unchanged), pause, credits and end screens share it. The
    credits are sorted in columns, the end screens have a panel, and game over is darker than the win.
    The background, the logo and the portrait are as they were.
  - Checked: 50 game tests pass, among them that every screen fits the window; each screen looked at in a windowed screenshot,
    before and after in `docs/references/n23/`. Not checked in a browser.

### N24. Characters and items in one style

- N24. **Characters and items in one style (L).** Added 22 December 2026.
  - **Your answer (22 December 2026):** "All assets should be redrawn, you redraw them or use codex to draw them."
  - Climber, boss, enemies, items, spells, spikes, door, bonfire and the teleport icon as one pixel art, drawn by
    Codex from the old pictures, so everyone stays who they are.
  - **Done when:** they look drawn by one hand, in screenshots before and after.
  - **Built (22 December 2026, drawn by Codex, cut and placed by Claude on Opus):** every sprite is redrawn as one
    pixel art from the old pictures: climber, boss, zombie, wolf, goblin, axe, sword, heart, scroll, three bombs,
    fireball, claws, swing, spikes, door, bonfire and a winged boot for the teleport.
    - Codex's sheets are in `art/`; `tools/sprites.gd` cuts them onto a true pixel grid and writes `assets/sprites/`.
      The old pictures are in `art/old/`, out of the game.
    - `tests/sprites_test.gd`: no figure is taller or wider than its frame.
    - [Before and after](references/n24/characters.png), [every sprite at its size](references/n24/every_sprite.png).
    - Checked by the game's 51 tests and windowed screenshots, not in a browser nor by hand.

### N25. Backgrounds, logo and portrait redrawn

- N25. **Backgrounds, logo and portrait redrawn (M, after N24).** Added 22 December 2026, from the same answer.
  - **Done when:** the menus and the end screens match the game, before and after.
  - **Built (22 December 2026, drawn by Codex, cut and placed by Claude on Opus):** the menu's room, the forge behind
    the settings, the logo and the climber's portrait, in the same pixel art. The game's icon is the logo's tower.
    The studio card (`wimiProductions.png`) is not part of this.
    - [Before and after](references/n25/menus.png).

### N26. Our own stone tiles

- N26. **Our own stone tiles (M, after N24).** Added 22 December 2026, from the same answer.
  - The floors, walls and torches still come from the CC0 dungeon tileset.
  - **Done when:** no floor uses it, and the walls and floors read as well as now.
  - **Built (22 December 2026, drawn by Codex, cut and placed by Claude on Opus):** floors, brick walls, their lit
    edges and the torches come from our own `assets/tilesets/stone.png`. The CC0 tileset is left only in the hidden
    collision maps, so it stays in the credits.
    - [Before and after](references/n26/stone.png).

### N19. A smaller browser build

- N19. **A smaller browser build (S).** Added 22 December 2026, from the review.
  - The export ships everything: the tests, the modules' tests and demos, and 9 MB of voices the game never plays.
  - Leave those out in `export_presets.cfg`, then export and play a floor in the browser.
  - **Done when:** the exported game runs without them.
  - **Built (22 December 2026, Claude Opus 5.6):** the browser build leaves out the tests, the tools, the docs, the
    modules' tests and demos, and every voice the game never plays (`exclude_filter` in `export_presets.cfg`).
    - The game's data went from 25.9 MB to 21.0 MB. The engine adds 32 MB either way. The boss music is 9.9 MB of what is left.
    - `tests/export_test.gd` follows every file the game names and fails if one is left out: a new voice from the
      pack must come off the filter.
    - Checked: 53 game tests pass; the exported build ran in a browser on this PC (menu, a floor, walking, the
      teleport, enemies' turns), with no errors. Its sound was not listened to, nor the boss reached.
    - **Your answer (22 December 2026):** the boss music stays at its quality and size ("Leave it").
