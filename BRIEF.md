# Shardfield: brief

`Shardfield` is a working title. Change it if you find a better one.

## What to build

A full arcade video game about a ship in a field of breaking things: thrust,
spin and shoot, but built as a modern game, not a remake of a 1970s one. The
name, ship, enemies, art, sounds and music are original. Do not copy any
existing game's.

This is also a test of the Slug language on something larger and faster than a
tutorial. The game matters, and so does the record of where Slug got in the way.

## Features

The core:

- A ship with thrust, rotation, inertia, screen wrap and shooting.
- Rocks that split, in several kinds with different behaviour.
- **Teleport**, with a cost or a risk.
- **Shields** that drain and recharge.
- **Power-ups**: several that change how the ship fires, moves or survives,
  and that combine in interesting ways.
- **UFOs** with distinct movement and attacks, up to ones that hunt.
- Waves that escalate, and boss fights.
- Score, combos, lives and a saved high-score table.
- Title screen, attract mode, pause and game over.

The feel is what makes it a real game: particles, explosions, screen shake, hit
flashes, a parallax starfield, animation, sound on every action and music.
Those are features, not polish to leave for the end. Add ideas of your own.

## Technical shape

- 320×240, 256 colours, 60 Hz.
- The simulation is a pure function of the state and the input, on a fixed
  step, with a seeded random source. Rendering reads the state and never
  changes it. This is what makes the game testable.
- Rendering produces a description of the frame (sprites, shapes, text) for
  `slug.arcade` to draw. Do not build pixel buffers in Slug: a whole frame of
  bytes is cheap to fill once, about 3 ms, but layering objects onto immutable
  bytes is not.
- Art and sound are original and made by code or small data files in the
  project.
- Measure frame time from the first milestone, with many objects on screen.
  Keep the simulation and rendering together under 8 ms.

## Graphics: not available yet

`slug.arcade` 0.11.2, which `project.toml` pins, is **1-bit**: black and white
with coloured rectangles. It cannot draw this game. A colour mode with sprites
and drawing calls has to be added to
[slug-arcade](https://github.com/sluglang/slug-arcade) first.

Until it exists, do the work that does not depend on it: the simulation, its
tests, the content, and a renderer that turns state into a list of things to
draw. Test that list; do not put a 1-bit stand-in on screen and build around it.

Do not edit `../slug-arcade` without asking. Say what you need from it, with
the calls you would like. A change there is tried here with
`slug --fork slug-arcade=../slug-arcade .`.

The arcade's other limits, which are fine to work within: keyboard only, and 32
sounds of 8-bit mono samples, each playing once or looping.

## Testing

- Rules are tested by stepping the simulation in Slug: collisions, splitting,
  power-up combinations, shield drain, teleport, wave progression.
- Whole runs are tested headless: a seed and an input script give the same
  result every time. `slug.arcade`'s documentation in `.slug/docs/` describes
  headless input and captures.
- `slug tests/all.slug` runs everything and returns a failing status on failure.

## Milestones

1. Ship, rocks, shooting and wrap, simulated and tested, with frame timing.
2. The graphics request to `slug-arcade`, with the calls the renderer needs.
3. Colour rendering, particles and sound. It should already be fun.
4. Teleport, shields, power-ups and UFOs.
5. Waves, bosses, menus, high scores and music.
6. Balance and feel.

Each milestone ends with tests passing and a commit. Show the game running
before going far past milestone 3.

## The papercut log

Keep `docs/papercuts.md` from the first day. For each place Slug, its
documentation, its tooling or `slug.arcade` cost you time, record: what you
tried, what happened (the exact diagnostic), what you did instead, and what
would have helped. Include slow code with its measurement, and things that
worked unexpectedly well. Record it when it happens, and do not work around a
language bug silently.
