# Application instructions

This project is written in Slug. Before writing Slug, read
`slug-lang/README.md`, `slug-lang/getting-started.md`, and
`slug-lang/language.md`. Find the clutch for what you need in
`slug-lang/clutches.md`, and read the documentation of each one the project
pins under `.slug/docs/`; if that folder is missing, run `slug deps fetch`.
Look unfamiliar APIs up there rather than guessing.
Use `slug-lang/troubleshooting.md` to diagnose setup, source, runtime, and test
failures before changing the environment.

## Project details

- Purpose and expected behavior: an original arcade game, and a test of the
  language. Read `BRIEF.md` before doing anything.
- Supported Slug revision and runner path: release 0.13.0, `slug` on `PATH`
  (`~/bin/slug/bin/slug`).
- Required clutches and platform dependencies: `slug-core`, `slug-arcade`,
  `slug-io-fs` (high scores), and for tests `slug-os-process`; see
  `project.toml`. Add others with `slug add`.
- Source modules and their responsibilities: keep simulation, rendering,
  input and sound in separate modules under `src/`; record them here.
  - `sim`: state and the pure `step`; never imports `slug.arcade`.
  - `space`: the wrapping field. `powers`: power-up timers and what they do.
    `ufo`: how each craft and boss flies and shoots. `score`: points, combos
    and lives. All pure.
  - `flow`: which screen is up (title, attract, play, pause, game over, name
    entry) above `sim`; pure. `pilot` flies the attract mode. `scores`: the
    high-score table and its file. `music`: which notes sound on a step.
  - `input`: keys to `sim.Input` and `flow.Keys`.
  - `screens`: the words over each screen. `render`: draws a state. `art`: textures made by code, loaded once.
  - `effects`: particles, flashes, shake and star drift; a pure step after
    `sim`'s, with its own random numbers. `render` draws in passes by blend
    mode, which matters for speed (see `docs/papercuts.md`).
  - `sound`: sounds made by code, and which of them a step calls for.
  - `app`: joins them to `arcade.run`; `main` picks the seed.
- Run command: `slug .` (opens a window).
- Test command: `slug tests/all.slug`, from the project root. Tests run
  headless, never in a window: `tests/run_test.slug` starts the whole game in a
  child process with the headless variables set (macOS and Linux only, as it
  reads `/dev/stdout`).
- Timing: `slug bench/step.slug` (headless) and `slug bench/draw.slug` (opens a
  window for a few seconds). `slug bench/soak.slug` flies long games headless;
  `slug bench/shots.slug --shardfield.shots=DIR` writes a picture of each
  screen.
- Release: `sh scripts/prepare-release.sh` writes the archives and checksums to
  `dist/release/`. Raise `version` in `project.toml` first.
- Website: `website/`, built with SSG 0.5.3 run by address (never `slug add`ed,
  or players would fetch it with the game); `.github/workflows/website.yml`
  has the command and publishes it. Its pictures come from `bench/shots.slug`
  with `--shardfield.scale=2`. `content/how-it-works.md` explains the code and
  quotes it: `tests/page_test.slug` fails when a quoted block no longer matches
  the file named on its first line. Change the page when the modules change.
- Required configuration and sample values: none. `--shardfield.wave=N` starts
  at a later wave, and `--shardfield.power=a,b` keeps power-ups on,
  `--shardfield.unlimited=true` never runs out of lives, `--shardfield.craft=NAME`
  starts with a squad in the field, for trying things; such games are not ranked. `--shardfield.scores=PATH` keeps the
  table elsewhere (default `scores.json`), or `none` for no table; headless
  runs must use `none`.
- Language and tooling problems go in `docs/papercuts.md`.

## Working rules

- Use the runner recorded above for all Slug commands; `slug` in
  `slug-lang/` means that runner. Do not download,
  clone, install, build, rebuild, or substitute a Slug runtime or stage native
  clutches without explicit user confirmation. If the configured installation
  is missing or unusable, report the issue and ask how to proceed; do not fall
  back to a different `slug` on `PATH` or a debug build.
- Inspect existing modules and tests before making changes.
- Use supported Slug syntax and verified library signatures. Check the
  implementation support matrix linked from `slug-lang/README.md` before
  depending on an unfamiliar language feature.
- Keep application logic in importable modules under `src/`. Export the
  intended public surface and keep entrypoint input/output small.
- Prefer `val`; use `var` for deliberate reassignment. Collection operations
  produce new values, so retain their results.
- Use `each`, collection transformations, or tail-position `recur` for
  repetition. Use `defer` for resource cleanup and rethrow errors that a
  handler only observes.
- Give public functions useful type annotations; narrow nilable or union
  values before using them. An annotation does not convert a value.
- Add focused tests for changed behavior and run the project's documented
  checks. Use `@test` for ordinary zero-argument test functions and
  `@testWith(...)` for input/result examples beside functions; ensure the
  test entry uses the installed `slug.test.runner` and returns its status.
  Report the exact commands and any checks
  you could not run.
- If a required capability is unavailable, explain the gap and choose an
  explicit alternative within the task's scope. Do not invent APIs.
- Keep project-specific guidance here or in project docs outside `slug-lang/`.
  Update `slug-lang/` as an upstream package.
