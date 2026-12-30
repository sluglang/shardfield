# Papercuts

See BRIEF.md for what to record.

## 2026-12-27: no trigonometry in `slug.math` (Slug 0.11.4, slug-core 0.11.2)

- Tried: finding `sin`, `cos` and `atan2` for thrust, rotation and aiming.
- Happened: the module exports only `add`, `div`, `sqrt`, `abs`, `min`, `max`.
- Instead: nothing yet; a lookup table or our own functions.
- Would help: trig in `slug.math`.
- Resolved: Slug 0.12.0: `slug.math` has trigonometry; the pin is now slug-core 0.12.0.

## 2026-12-27: inferred state type rejects `{n: num}` callbacks

- Tried: `arcade.run` with `load` returning `{n: 0}` and `update`/`draw`
  annotated `state: {n: num}`.
- Happened: `expected {| n: num |}, got {n: num} (generic S was inferred as
  {| n: num |})`, code `type_mismatch`.
- Instead: `type State = {| n: num |}` on all three callbacks.
- Would help: the arcade docs showing a named state type with annotated callbacks.
- Resolved: Slug 0.12.0: a `load` returning a literal now serves with an `update` returning an open `type State = {n: num}`.

## 2026-12-27: `slug-lang/clutches.md` is out of date on the arcade

- Tried: looking up what `slug-arcade` does.
- Happened: it says "A 1-bit arcade display ... on macOS and Linux", but the
  pinned 0.12.0 is a 2D colour library that also runs on Windows.
- Instead: read `.slug/docs/slug-arcade/README.md`.
- Would help: regenerating the clutch index after a clutch release.
- Resolved: Slug 0.12.0: `slug init --sync` brought the index up to date.

## 2026-12-28: `??` cannot be followed by `throw` (Slug 0.12.0)

- Tried: `kinds[name] ?? throw Error(...)`.
- Happened: `expected expression` at the `throw`. In a module imported by a
  test, it first showed as ``sim.Rock` cannot be resolved: module `sim` ... has
  no types here, because it does not compile`, with the real cause at the end.
- Instead: `slug.std`'s `must`, or a function returning `never`.
- Would help: a message saying `throw` is not an expression.
- Resolved: Slug 0.13.0: `?? throw` works, and a module that does not compile now reports its own error and line.

## 2026-12-28: frame time at milestone 1 (Apple silicon, Slug 0.12.0)

- 300 rocks and 40 shots, every shot tested against every rock: `step` 4.4 ms
  (`slug bench/step.slug`), draw calls 1.2 ms (`slug bench/draw.slug`), so
  5.6 ms of the 8 ms budget, before particles. GPU time in `frame` not counted.
- Making nine rock textures pixel by pixel in `load`: 31 ms.
- Would help: a clock finer than a whole millisecond for timing.
- Resolved: Slug 0.13.0: `slug.time` has `monotonicNs`.

## 2026-12-28: worked well

- `slug.os.process` `env` lets `tests/all.slug` run the game headless in a
  child, so no test opens a window.
- Wrong argument order to `arcade.text` and a missing `fromBytes` import were
  each reported at compile time with the line, and the fix named for the import.

## 2026-12-28: `slug-os-process` example calls `fromBytes` without importing it

- Tried: following the example in `.slug/docs/slug-os-process/README.md`.
- Happened: ``unknown name `fromBytes`; `slug.string` exports it:
  `string.fromBytes` ``.
- Instead: `val {fromBytes} = import("slug.string")`.
- Would help: the import in the example.

## 2026-12-28: changing blend mode between draws is very slow (slug-arcade 0.12.0)

- Tried: a glow (`add: true`) under each ember rock, drawn just before the rock.
- Happened: with 300 rocks (100 ember) and 400 particles, draw calls took
  18.2 ms and whole frames 23.9 ms. No diagnostic; nothing says a change of
  blend mode is costly.
- Instead: draw in passes, all of one blending together: 2.5 ms and 17.1 ms
  (an empty window measured the same way takes 17.0 ms).
- Would help: a line in the arcade docs that `add` breaks the draw batch.

## 2026-12-28: milestone 2 timing (Apple silicon, Slug 0.12.0)

- Heavy scene: `step` 4.3 ms, effects step 0.05 ms, draw calls 2.5 ms.
- Making the eight sounds sample by sample in `load`: 31 ms.
- Worked well: `SLUG_ARCADE_SOUNDS=/dev/stderr` let one headless run give a
  test both the drawing calls and the sounds.

## 2026-12-28: tuning `step` with `slug profile` (Slug 0.12.0)

Heavy scene (300 rocks, 40 shots), `slug bench/step.slug`. Each row includes
the ones above it; typical of three runs.

| Change | ms a step |
|---|---|
| start | 4.5 |
| distance by compare and subtract instead of two `%` an axis; reject on `dy` | 3.1 |
| own index loop in place of `slug.std.find`, still calling a closure | 3.2 |
| the test written into the loop, no closure | 2.8 |
| radius by comparison instead of a map lookup | 2.5 |

So `find`'s matching of `[h, ...t]` cost nothing measurable; the closure call
per element did. With `SLUG_NATIVE=off` the tuned step takes 4.4 ms (measured
on the earlier scene).

The first benchmark scene kept every shot in a band with no rocks, so the new
`dy` test ruled out every pair at once and flattered the result. These figures
are from a scene that does not.

Worked well:
- No setup: `slug profile program.slug` worked first time, and its summary alone
  showed where to look. Own time by function and line was accurate enough that
  the first change paid off.
- `go tool pprof` reads the file; the `state` tag split is useful.
- Profiling barely slows the program: the first step took 4.41 ms profiled and
  4.34 ms plain, each measured once.

Would help:
- `arcade.frameRaw` waiting for the next frame counts as busy `host` time (63%
  of a windowed profile), which shrinks every other share. Counting it as idle
  would fix that.
- Closures show as `sim.<fn #21>`; the enclosing function's name, such as
  `sim.strike.<fn>`, would save looking up the line.
- `slug.std.each` showed as `[interpreted]` with no reason printed, though the
  documentation says reasons are listed.
- "13234 left early" and "calls to functions without native code" do not say
  whether to do anything about them.
- Searching the docs (`slug docs mcp`) for "profiler" found no page. The guide
  is only linked, on GitHub; `.slug/docs/` has one table row in `cli.md`.
- Resolved: in part, Slug 0.13.0: closures show as `q.work.<fn #0>`, and the profiling guide is in `.slug/docs/slug/reference/profiling.md`. The other points were not rechecked.

## 2026-12-28: piping output into `head` raises an error

- Tried: `slug bench/step.slug | head -1`.
- Happened: ``native `slug.builtin.println`: cannot write standard output:
  Broken pipe (os error 32)``, code `native`, with a source excerpt.
- Instead: read the whole output.
- Would help: ending quietly on a closed pipe, as command line tools do.
- Resolved: Slug 0.13.0: ends quietly with status 141.

## 2026-12-28: a line cannot start with `+` (Slug 0.12.0)

- Tried: a list built over several lines, each continuation starting `+ (...)`.
- Happened: `expected expression` at the `+`. A line starting `/>` continues.
- Instead: `+` at the end of each line.
- Would help: the continuation rule in `language.md`, or a message naming it.

## 2026-12-28: milestone 3 (Slug 0.12.0)

- Match alternatives written `"bump" | "block" =>`: the message said to use `,`,
  showed an example and counted both places. Worked well.
- Heavy scene with craft, bolts and pickups: `step` 2.9 ms, effects 0.06 ms,
  draw calls 2.6 ms, 5.5 ms of 8.

## 2026-12-28: `slug.math` has no `pow`, `exp` or `floor` (Slug 0.12.0)

- Tried: `math.pow(2, semitones / 12)` for a note's pitch.
- Happened: ``module `math` has no export `pow` ``. In a module imported by
  another, the first line shown is that `art.Art` cannot be resolved, with this
  cause at the end of a long line.
- Instead: multiplying by the twelfth root of two once per semitone.
- Would help: `pow`, `exp`, `log` and `floor` in `slug.math`, and the cause
  first in the message.
- Resolved: Slug 0.13.0: `pow`, `exp`, `log` and `floor` are there, and the cause comes first.

## 2026-12-28: `loop` has no volume (slug-arcade 0.12.0)

- Tried: background music as a looped sound.
- Happened: only `effect` takes `volume` and `pitch`; `loop` plays as made.
- Instead: music as short instrument samples played as notes from a pure
  sequencer, which also pauses with the game and shows in the headless log.
- Would help: a `Mix` on `loop`.
- Resolved: slug-arcade 0.12.1: `loop` takes `volume` and `pitch`.

## 2026-12-28: the arcade docs give no signatures (slug-arcade 0.12.0)

- Tried: looking up `loop`, `effect`, `textWidth` and `screenshot`.
- Happened: `.slug/docs/slug-arcade/README.md` describes them in prose, without
  parameters; `slug-io-fs`'s docs list every signature.
- Instead: unzipped the clutch from `~/.slug/repo` and read `arcade.slug`.
- Would help: a signature list in the arcade docs.
- Resolved: slug-arcade 0.12.1: the docs end with a list of signatures.

## 2026-12-28: `slug profile --help` (Slug 0.12.0)

- Tried: `slug profile --help`, for its options.
- Happened: `slug: cannot read --help: entity not found`, code `entry_read`.
- Instead: the table in `.slug/docs/slug/reference/cli.md`.
- Would help: printing the usage of `profile`.
- Resolved: Slug 0.13.0: prints the usage.

## 2026-12-29: moving to Slug 0.13.0

- Smooth: `slug init --sync`, then `slug remove` and `slug add` for each pin.
  No source changed; 101 tests passed on the old pins and the new.
- `step` speed did not change: fastest of 15 runs 3.45 ms before, 3.43 after.
- `slug-arcade` 0.12.1 still pins `slug-core` 0.12.0. `slug deps tree` says so
  and uses the project's 0.13.0; we saw no trouble from it.

## 2026-12-29: the 0.13.0 profiler

Run on `bench/step.slug`, `bench/soak.slug` and `bench/draw.slug` (windowed),
with the machine heavily loaded, so shares are more use than times.

Worked well:
- The native tier line (share of samples, hot functions compiled) answers
  "is it compiled?" at once.
- Own time names the function and the running line; closures carry the
  enclosing name (`sim.step.<fn #106>`).
- "Left interpreted" now lists a reason for each function.
- `go tool pprof -top` reads the file and agrees with the summary.

Would help:
- A reason such as `instruction 937, CallSelected(SelectedCallId(2)), is not
  compiled yet` names neither the call nor the source line.
- Waiting for the next frame still counts as busy: `slug.arcade.frameRaw` is
  19.9% of own time in the windowed run, and idle reads 0.000s.
- "14688 left early" and "10965 calls to functions without native code" still
  do not say whether to act.
- `slug.std.map` shows as `[interpreted]` in own time (4.6% in the soak) with
  no reason under "left interpreted".
- Docs search finds the guide for "profiling" but not for "profiler".

## 2026-12-29: packing a release and building a site (Slug 0.13.0, SSG 0.5.3)

- Worked well: `slug pack .` needed no setup, packed the same bytes twice, and
  the archive ran headless from an empty folder, options and all.
- Worked well: `slug run <address>#sha256=...` builds the site with no install.
- A `site.toml` in the shape Crawl uses (SSG 0.4.0) fails with
  `content.brand_mark: unknown property`; the message does not say the theme's
  settings now go in `data/theme.toml`.
- Setting `stylesheets` there replaced the `slug-docs` theme's own, leaving its
  header unstyled. We dropped the theme for a template of our own.

## 2026-12-30: no one call to read a text file (slug-io-fs 0.11.2)

- Tried: reading the website's page and the source files whole, in a test.
- Happened: there is `readLine` and a `read` of at most some bytes at a time,
  but nothing that returns a file's text.
- Instead: a `recur` over `readLine`, collecting the lines.
- Would help: `fs.readText(path)`.
