# Acequias

A small, free, open-source, Argentine-themed game by Churrinche Games, made with Godot for Android (Google Play) and the web (itch.io).

**Start here:** read [docs/superpowers/specs/2026-12-22-acequias-design.md](docs/superpowers/specs/2026-12-22-acequias-design.md), the game's design. The portfolio's design (brand, art direction, release process) is in the kit: `~/src/game-kit/docs/superpowers/specs/2026-11-21-portfolio-design.md`.

## Repo

- Local git only, no remote. Pushing anywhere happens only when Juan says so. The future home is `github.com/churrinche-games/acequias` (public).
- Created from Churrinche kit `v0.8.1` (now on `v0.10.0`). The kit is vendored: `addons/churrinche_kit`, `addons/gut` and the skills listed in `.claude/skills/.kit-skills` are **never edited here**. Fix things in `~/src/game-kit`, tag a kit release, then run `~/src/game-kit/tools/sync-kit.sh <tag> .` here and commit.
- Android package: `com.churrinche.acequias`. It is permanent once the game is on Google Play.

## Environment

- Godot 4.7.2 at `/Applications/Godot.app/Contents/MacOS/Godot` (scripts read `$GODOT`).
- gdtoolkit (`gdlint`, `gdformat`), JDK 17 and the Android SDK are installed (see the kit's CLAUDE.md).

## Commands

```sh
tools/check.sh   # everything: import, GUT tests, shell tests, lint, format. Must pass before work is done.
tools/gut.sh tests/engine   # only some GUT tests (files or folders), four files at a time; no argument runs all
$GODOT --headless --path . -s tools/boards/build_boards.gd   # rebuild the shipped boards (12 s, the same on every run)
$GODOT --headless --path . -s tools/boards/measure.gd   # how hard random fields are: the basis of the grade limits
$GODOT --path . -s tools/shots/screenshots.gd -- <out>/es-419 es [WxH] --all   # every screen as PNG (opens a window)
~/src/payada-sound-engine/bin/payada.mjs listen   # hear, balance and approve the sounds (Node 26)
~/src/payada-sound-engine/bin/payada.mjs build    # rebuild the sounds into src/sound
tools/store.sh   # store graphics and screenshots into build/store (opens a window)
tools/clip.sh    # the gameplay clip, both languages (opens a window on top); after store.sh, which empties build/store
tools/export.sh web|apk|aab|aab-release   # builds into build/; releases go through the kit's publish tool (release-game skill)
```

GUT exits 0 when a test script fails to parse, so use `tools/check.sh`, not bare GUT, to call something done.

## Architecture

```
project.godot          portrait 720x1280, mobile renderer; main scene src/screen/app.tscn
src/engine/            pure logic: field.gd (pieces as bits, water), logic.gd (solves by explained steps: proof
                       of one solution, grades, hints), generator.gd, rng.gd (Mulberry32)
src/boards/            boards.json (generated, committed; published boards never change) and board_library.gd
src/play/              play_state.gd (turns, pins, undo, hints), hint.gd, game_store.gd (saves)
src/field/             field_view.gd (draws a field, taps and long presses), drawings.gd (EVERY drawing of the
                       game goes through here)
                       water_flow.gd (how water runs in and drains, only for show), condor_view.gd (it glides over the mountains and sweeps the solved field)
src/art/               the drawings as SVG (generated: node tools/art/build.mjs, "field" skips the slow ones)
tools/art/             condor.mjs, vine.mjs (traced from CC0 photos), field.mjs (channels, soil, mountains, by eye),
                       build.mjs, subjects_sheet.mjs (review sheet), render.sh (SVG to PNG)
sound/                 the sound recipes, volumes and credits, for Payada Sound Engine (`~/src/payada-sound-engine`)
src/sound/             effects (WAV) and music (OGG), generated from sound/
src/screen/            app.gd (the only one that writes the store: pages, sheets, Back) and its pages
src/i18n/strings.csv   the game's text, es and en; KIT_* strings come from the kit
src/brand/             the icon (all Android layers) and the mute button's speakers, by tools/art/brand.mjs
tools/boards/          build_boards.gd, measure.gd
tools/shots/           screenshots.gd: every screen, any size and language; motion.gd: frames of the condor
docs/store/            listings, itch.io page, clip texts; docs/release-checklist.md: Juan's steps to publish
tests/                 GUT tests mirroring src/
addons/churrinche_kit/ the kit (vendored, see Repo)
addons/gut/            GUT (vendored with the kit)
export_presets.cfg     Android (Gradle AAB for Play) and Web; tests, GUT, docs, tools and build are excluded
docs/superpowers/      specs/ and plans/
```

## Conventions

- Code, comments, commit messages and docs in English. Interface text in rioplatense Spanish (voseo) and English.
- **TDD is the rule:** write a failing test first, watch it fail, then write the minimal code to pass.
- Feature folders in `src/`; tests in `tests/` mirroring them. Pure logic in plain `RefCounted` scripts, out of nodes and scenes.
- Static typing in GDScript everywhere.
- Sound is made with Payada from real recordings (`game-sound` skill). Pages emit `sounded(name)`; `App.EFFECT_FILES` lists every effect and its files. Juan listened to it on 2026-12-22: "fine for now". Change the recipes in `sound/` and rebuild, never the outputs: `tests/tools/test_sound.sh` fails when they disagree.
- The rest of the screens come from Teros (`~/src/teros`), copied and adapted; a fix there may be needed here too.
- Art is made with the kit's art engine: subjects traced from CC0 or public domain photos, then engraved (reference `~/src/game-kit/tools/art/traced-study.html`). Before making or changing a drawing, read `~/src/game-kit/.claude/skills/game-art/SKILL.md`.
- Pin new dependencies to existing major versions; don't add a dependency when a few lines will do.
- Keystores and passwords never enter the repo.
- Never add co-author or AI attribution to commits or PRs.
- Commit to `main`; push only when asked.
