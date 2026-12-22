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

**Your decision (21 December 2026):** "browser only", as in the jam. No Windows or Steam version.

**You said to start (21 December 2026),** so the queue is worked in the drafted order. N1 to N14 were built the same day. Every item comes from a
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

**The version** (project.godot's `application/config/version`) goes up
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

**Tier B**
- N19 (S) - a smaller browser build (needs an export, so not while the PC is busy)

**Tier C**
- N20 (M) - the tower is made of stone (being built: Claude)
- N21 (M) - fights that read at a glance
- N22 (M) - a HUD of one piece
- N23 (M) - menus and screens in the same look (after N22)
- N24 (M) - characters and items in one style (waits on your answer)

**Tier D**

**Tier E**
- N16 (L) - the turn rules in a model of their own

#### Added, by date

**Added 21 December 2026:** the first draft, 16 items as N1–N16, from the survey and not from
requests of yours. Bugs and controls are in A, small things in B, the two code changes in C.
Tiers D and E are empty on purpose: new features and where the game goes are yours to say
([QUESTIONS.md](QUESTIONS.md)).

**Your answer, 21 December 2026:** polish the game, don't grow it. N15 and N16 went from C to E.

#### A. Top priority: performance, bugs and broken controls
- <a id="n1"></a>N1. Move the project to Godot 4.8, with a clean log. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n1-move-the-project-to-godot-48-with-a-clean-log)).
- <a id="n2"></a>N2. A test runner and the first tests. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n2-a-test-runner-and-the-first-tests)).
- <a id="n3"></a>N3. The boss gets stuck on one attack. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n3-the-boss-gets-stuck-on-one-attack)).
- <a id="n4"></a>N4. The boss's bombs outlive the fight. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n4-the-bosss-bombs-outlive-the-fight)).
- <a id="n5"></a>N5. Some floors wall off the exit. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n5-some-floors-wall-off-the-exit)).
- <a id="n6"></a>N6. The same seed gives a different floor. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n6-the-same-seed-gives-a-different-floor)).
- <a id="n7"></a>N7. A new run keeps the last run's level and gear. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n7-a-new-run-keeps-the-last-runs-level-and-gear)).
- <a id="n7a"></a>N7a. **Endless starts over too.** ✅ Built (21 December 2026), [notes](docs/roadmap-built.md#n7a-endless-starts-over-too).
- <a id="n8"></a>N8. Play on a controller. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n8-play-on-a-controller)).
- <a id="n9"></a>N9. No way to pause or leave a run. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n9-no-way-to-pause-or-leave-a-run)).
- <a id="n10"></a>N10. The seed box traps the keyboard. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n10-the-seed-box-traps-the-keyboard)).

#### B. Small improvements
- <a id="n11"></a>N11. Options and the Endless floor are forgotten on exit. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n11-options-and-the-endless-floor-are-forgotten-on-exit)).
- <a id="n12"></a>N12. The run timer shows wrong digits. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n12-the-run-timer-shows-wrong-digits)).
- <a id="n13"></a>N13. A white glare beside small maps. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n13-a-white-glare-beside-small-maps)).
- <a id="n14"></a>N14. A tidy repo with a CREDITS.md. ✅ Built 21 December 2026 ([notes](docs/roadmap-built.md#n14-a-tidy-repo-with-a-creditsmd)).

- <a id="n14a"></a>N14a. **Delete the unused files.** ✅ Built (21 December 2026), [notes](docs/roadmap-built.md#n14a-delete-the-unused-files).

- <a id="n17"></a>N17. **The Endless boss grows with the floors.** ✅ Built (21 December 2026), [notes](docs/roadmap-built.md#n17-the-endless-boss-grows-with-the-floors).

- <a id="n18"></a>N18. What the review found. ✅ Built 22 December 2026 ([notes](docs/roadmap-built.md#n18-what-the-review-found)).
- <a id="n19"></a>N19. **A smaller browser build (S).** Added 22 December 2026, from the review.
  - The export ships everything: the tests, the modules' tests and demos, and 9 MB of voices the game never plays.
  - Leave those out in `export_presets.cfg`, then export and play a floor in the browser.
  - **Done when:** the exported game runs without them.

#### C. Bigger improvements
The five below split one request: **"Rework all the visuals, make them release ready"**
(22 December 2026, 14:36). Each can be played and judged alone. No downloaded art: only what is
in the repo, or drawn by the game.

- <a id="n20"></a>N20. **The tower is made of stone (M).** Added 22 December 2026.
  - Normal floors, campfires and the boss room get paved floors, brick walls and torches, instead of flat
    blue on black. The tiles are the ones already in `assets/tilesets/dungeon_tiles.png` (CC0).
  - What is wall and what is floor stays exactly as it is.
  - **Done when:** the three kinds of floor look like one place, in screenshots before and after.
- <a id="n21"></a>N21. **Fights that read at a glance (M, after N20).** Added 22 December 2026.
  - A clear mark for where a teleport lands, in place of the red square; tiles about to be hit are marked;
    hits flash; health bars only on hurt enemies; swords that no longer float faintly over the player.
  - **Done when:** every danger is seen a turn before it hurts, in a screenshot of the boss.
- <a id="n22"></a>N22. **A HUD of one piece (M, after N20).** Added 22 December 2026.
  - Health, mana, XP, weapon, spell and floor in stone panels with icons; the messages in a tidy log.
  - **Done when:** nothing overlaps the edges, at 1152x648 and in a wide window.
- <a id="n23"></a>N23. **Menus and screens in the same look (M, after N22).** Added 22 December 2026.
  - Main menu, options, pause, credits, win and game over share one theme.
  - **Done when:** each has a screenshot beside its old one.
- <a id="n24"></a>N24. **Characters and items in one style (M, waits on your answer).** Added 22 December 2026.
  - The climber and the boss are pixel art, the wolf and the zombie are painted, and the items are both.
  - Your answer decides it: which ones to redraw, and who draws them.
  - **Done when:** they look drawn by one hand.


#### D. New features (last)
None: the game is being polished, not grown. Any feature is yours to add.

#### E. Lower priority for now
- <a id="n15"></a>N15. Text ready for translation, typed code. ✅ Built 22 December 2026 ([notes](docs/roadmap-built.md#n15-text-ready-for-translation-typed-code)).
- <a id="n16"></a>N16. **The turn rules in a model of their own (L, after N2, N15).** Added 21 December 2026, from the survey.
  - Turns run on physics overlaps and short waits, so what happens in a turn can depend on the
    frame rate and is hard to test. A model on the grid would decide moves, hits, spells and
    bombs, and the scenes would play the result.
  - Worth it only if the game grows; not needed to polish the jam version.
  - **Done when:** a test plays a whole floor with no scene, and the same seed and moves give the
    same result.

### Loose ends
Found in the survey, not ranked.

- Two directions held together aim diagonally but walk only sideways. Read in the code, not played.
- The Web export was not tried on 4.8.

## Later
Ideas outside the queue, not to be started until you say so.
