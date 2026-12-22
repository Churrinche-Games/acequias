# Acequias, playable version: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans. Native execution (Juan doesn't review plans).

**Goal:** the whole game playable, with plain shapes and no sound: 100 trail boards, 728 daily boards, home, calendar, settings, hints, saves, both languages.

**Architecture:** pure engine (`src/engine`) shared by the game and the board builder; boards shipped as JSON; `PlayState` holds a board being played; pages and the store are adapted from `~/src/teros` (copied, not shared). Everything drawn goes through `src/field/drawings.gd`, so the final art replaces one file.

**Tech Stack:** Godot 4.7.2, GDScript, GUT, kit v0.8.1.

**Spec:** [2026-12-22-acequias-design.md](../specs/2026-12-22-acequias-design.md)

## Global constraints

- Static typing; tests first; `tools/check.sh` passes before a task is done.
- Directions are bits: up 1, right 2, down 4, left 8. A clockwise turn is `(m << 1 | m >> 3) & 15`. 0 is a rock. 15 never appears.
- Trail 4×4:6, 5×5:14, 6×6:20, 7×7:25, 8×8:20, 9×9:15. Daily sizes Mon–Sun 5, 6, 6, 7, 7, 8, 9; Sunday hard. 728 days from Monday 2027-01-04.
- Hard only from 7×7; an easy board follows each hard one. Rocks only from 6×6. Toma in the top row. At least two thirds of the pieces start wrong.
- No final art, no synth sounds; sounds are named signals.
- Win facts are left out until each is checked against a source.

## Review focus

1. A long press must pin and not also turn the piece on release (task 3).
2. A pinned piece must not turn by tap, key or hint without being freed; a wrong pin is the first hint (tasks 2, 3).
3. A saved board with impossible pieces (edited or from another version) opens clean (task 2).
4. A press that slides off the piece does nothing (task 3).
5. Leaving while the vines are greening keeps the win (task 4).

### Task 1: engine and shipped boards

**Files:** `src/engine/{rng,field,logic,generator}.gd`, `tools/boards/build_boards.gd`, `src/boards/{boards.json,board_library.gd}`; tests mirror them.

**Produces:**
- `Field.make(n: int, solution: PackedByteArray, start: PackedByteArray, toma: int) -> Field`; `Field.parse(solution: String, start: String, toma: int) -> Field` (hex digits, rows split by `/`); `text()`, `start_text()`, `neighbour(cell, k) -> int` (-1 outside or rock), `wet(masks) -> PackedByteArray`, `is_vine(cell)`, `vines()`, `pieces()`; static `turn(mask, times)`.
- `Logic.explain(f: Field, settled: PackedInt32Array) -> Array[LogicStep]`; `Logic.measure(f) -> {solved, technique, seconds, rounds, opening}`; `Logic.grade(measure) -> StringName` (`&""` if it needs guessing).
- `Generator.generate(n, rocks, rng) -> Field`.

- [ ] Tests: wet spreads only through matching ends; `Logic` agrees with brute force on 4×4 and 5×5 boards; every step of `explain` matches the solution; generated boards are trees with no crosses, two thirds wrong; library counts, sizes, grades, day numbers, no repeats.
- [ ] Measure the grade limits on random boards, then write them down as constants.
- [ ] Build `boards.json` twice; both files must be identical. Commit.

### Task 2: playing

**Files:** `src/play/{play_state,hint,game_store}.gd`.

**Produces:** `PlayState.start(f)`, `.turn(cell) -> bool`, `.toggle_pin(cell)`, `.undo()`, `.can_undo()`, `.restart()`, `.is_solved()`, `.is_untouched()`, `.wet()`, `.watered_vines()`, `.hint() -> Hint`, `.apply(h)`, `.to_dict()`, `.from_dict(f, d)`, `hints_used`. `Hint`: `kind` (`&"turn"`, `&"free"`), `cell`, `because`, `text_key`. `GameStore` as in Teros, with `GRAPES` for the flower.

- [ ] Tests first for each rule in the spec, plus review focus 2 and 3. Commit.

### Task 3: the field on screen

**Files:** `src/field/{field_view,drawings}.gd`. Signals `tapped(cell)`, `held(cell)`, `greened`; `HOLD_TIME := 0.4`; `advance(dt)` moves time in tests.

- [ ] Tests: tap, hold, slide off, locked, greening order by distance from the toma, skip by tap. Commit.

### Task 4: pages and app

**Files:** `src/screen/*` adapted from Teros, `src/i18n/strings.csv`, `project.godot`, `tools/shots/screenshots.gd`, `CLAUDE.md`.

- [ ] Port Teros' screen tests with Acequias' texts; layout checked at 720×1280, 1080×2400, 4:3 and 16:9; review focus 5. Look at screenshots of every screen. Web build made. Commit.
