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
