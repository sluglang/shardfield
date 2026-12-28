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

- 640×360 logical pixels shown at twice the size, full colour, 60 Hz.
- The simulation is a pure function of the state and the input, on a fixed
  step, with a seeded random source. Rendering reads the state and never
  changes it. This is what makes the game testable.
- The game runs on `arcade.run(config, load, update, draw)`. `update` reads
  the keys, calls a pure `step(state, input)`, which is the simulation, and
  plays the sounds it asks for. `draw` only reads the state. Draw with
  `slug.arcade`'s textures, shapes and text; load textures once, in `load`. Do
  not build whole frames of pixels in Slug.
- Art and sound are original and made by code or small data files in the
  project.
- Measure frame time from the first milestone, with many objects on screen.
  Keep the simulation and rendering together under 8 ms.

## Graphics and sound

`slug.arcade` is a 2D library on raylib: textures, sprite sheets, render
targets, a camera, shapes, text, blend modes, mouse, WAV sounds and
overlapping effects. Its documentation is in `.slug/docs/`.

This project uses the
[0.12.0 release](https://github.com/sluglang/slug-arcade/releases/tag/v0.12.0),
pinned by hash in `project.toml`. Do not edit `../slug-arcade` without
asking: say what you need from it, with the calls you would like. It does not
have shaders, gamepad input, streamed music, TrueType fonts, tilemaps,
collision helpers or particles, so write what the game needs in Slug and
measure it. For scale, 3000 rotating sprites a frame cost about 4 ms.

## Testing

- Rules are tested by stepping the simulation in Slug: collisions, splitting,
  power-up combinations, shield drain, teleport, wave progression.
- Whole runs are tested headless: a seed and an input script repeat on one
  machine. The last digits of trigonometry can differ between platforms, so
  compare positions and angles with a small tolerance, not exactly.
  `arcade.drawn()` lists what a frame drew. `slug.arcade`'s documentation in
  `.slug/docs/` describes headless input and captures.
- `slug tests/all.slug` runs everything and returns a failing status on failure.

## Milestones

1. Ship, rocks, shooting and wrap, simulated, tested and drawn, with frame
   timing.
2. Particles, sound, glow and screen shake. It should already be fun.
3. Teleport, shields, power-ups and UFOs.
4. Waves, bosses, menus, high scores and music.
5. Balance and feel.

Each milestone ends with tests passing and a commit. Show the game running
before going far past milestone 2.

## The papercut log

Keep `docs/papercuts.md` from the first day. For each place Slug, its
documentation, its tooling or `slug.arcade` cost you time, record: what you
tried, what happened (the exact diagnostic), what you did instead, and what
would have helped. Include slow code with its measurement, and things that
worked unexpectedly well. Record it when it happens, and do not work around a
language bug silently.
