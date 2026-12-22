# Azenx Tower: notes for working in this repo

A 2D top-down, turn-based tower climber: every step, attack, spell or teleport
is a turn, then the enemies act. Made in September 2024 for Godot Wild Jam 73
(theme: Tower). Keyboard and pad, GL
Compatibility, one export preset (Web). The jam is over and the owner wants the
game polished, not grown (21 December 2026): the queue is
[ROADMAP.md](ROADMAP.md), the open questions [QUESTIONS.md](QUESTIONS.md).

## How the game is put together

- `code/system/global.gd` (autoload `Global`): the signal bus, game mode, seed,
  floor number, run timer, and the one player instance, which is moved from
  scene to scene.
- `code/world/floor.tscn` is the normal floor: it spawns the player, enemies, items, spikes
  and the exit.
  `code/tile_set/autotile.gd` generates the map from noise.
- `Global.changeFloor()` picks the next scene: every 10th floor is the boss
  (`code/boss/`), odd prime floors (and floor 1) are a campfire that heals, the
  rest are normal. Arcade starts at floor 0 and is won by beating the floor 10
  boss; Endless has no end. Every run starts with a new climber on floor 0.
- A turn: the player emits `Global.nextTurn`; `debug.gd`, the boss or the
  campfire plays the enemies and emits `Global.enemyTurn`, which unblocks the
  player.
- Tiles are 64 px, and actors stand at tile centres (32 px in).
- Controls (`project.godot`, changed by the player through `Settings`): move WASD/arrows; attack Z/I/numpad 4; teleport
  X/O/numpad 5, its range Q/E; spell C/P/numpad 6; pick up V/numpad 8.
- `code/system/settings.gd` (autoload `Settings`, a `WimiSettings`): volumes, window, controls,
  and `prompt(action)` for the key or button to show.
- Nothing may leave the tree inside a collision signal: use `call_deferred`, as the
  doors do. Set the player's position, call `enterFloor()`, then `add_child`.
- The look: `code/tile_set/stone.gd` draws the floors over the hidden tile maps, `code/hazards/danger.gd` marks
  tiles that hurt next turn (every new boss attack shows its own), and `code/HUD/stone.tres` is the project theme.
- The pictures: Codex drew the sheets in `art/`, `tools/sprites.gd` cuts them into `assets/` (its head says how; `art/old/` is the
  first art). Change a sheet, not a cut picture. They are pixel art: `texture_filter = 1` on their nodes in menus, scale 0.5 on sprites.
- Text: everything the player reads goes through `tr()` or is a scene's text, and is listed in
  `translations/azenx.pot`. After changing any, run `tools/strings.gd` (its head says how);
  `tests/strings_test.gd` fails until then. A language is a `<language>.po` made from that file.
- Untyped code is a compile error (`untyped_declaration` in `project.godot`).

## Running Godot

- Godot 4.8 (Steam build), not on PATH:
  `G:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe`.
  From Git Bash, use `"/g/SteamLibrary/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe"`.
- The project is on 4.8 since 21 December 2026.
- **Run Godot from bash only.** Godot started from PowerShell can pop
  blocking "Entry Point Not Found" dialogs on the desktop when a
  GDExtension's DLL fails to load.
- **Always pass `--log-file <path under build/ or the scratchpad>`.** Without
  it, runs push the developer's own logs out of user://logs.
- Run `--headless --import` after adding or renaming a `class_name`.
- A script error inside a `--script` coroutine never quits the process, so
  always run with a timeout.
- Other sessions may be running Godot. Never kill Godot processes you didn't
  start.
- Visual work is checked by a windowed screenshot that you then look at. A
  clean log is not proof.

## Tests

`wimi_test` runs them. For the game's own suites only (seconds, not minutes), use
`--test=res://tests/`; without it the installed modules' own suites run too. `tests/play.gd`
puts a new player on a floor and takes it off again.

```
bash addons/wimi_test/run_tests.sh                 # import + compile check + every suite
bash addons/wimi_test/run_tests.sh --test=<name>   # one suite
```

- Suites are `tests/*_test.gd` extending `WimiTestCase`.
- `tests/export_test.gd` fails when the game uses a file that `export_presets.cfg` leaves out: take it off the filter there.
- A SCRIPT ERROR or timeout fails the test.
- Tests never read or write the player's real saves or settings.

## Shared modules

`addons/wimi_*` come from the shared library at
`J:\GitHub Repositories\wimi-components`:

```
bash ../wimi-components/tools/wimi.sh status "../Azenx-Tower"
bash ../wimi-components/tools/wimi.sh install "../Azenx-Tower" wimi_x
```

Reusable work goes back to the library (the `share-back` skill).

## Rules

- No Python, including throwaway scripts. Use GDScript, bash, awk, sed or
  PowerShell.
- Every third-party asset or addon is listed with its licence in `CREDITS.md`
  and on the in-game credits screen.
  Packs whose licence forbids redistribution never go into a public repo.
- Git: commit and push finished, tested work to `main` without asking; ask
  first for experimental changes. Work on `main` unless told otherwise.
