+++
title = "How it works"
description = "The architecture and code of Shardfield, for someone new to Slug."
order = 1
template = "guide"
+++

# How it works

This is a tour of [Shardfield's code](https://github.com/sluglang/shardfield) for someone who can program and is new to [Slug](https://sluglang.org/). The whole game is in `src/`, with no image or sound files.

## The idea

The game is one value. A function takes that value and the keys, and returns the next one. Another function draws it.

![One frame: keys become the next state, and the state is drawn](/assets/diagrams/loop.svg)

The arcade library calls three functions of ours: `load` once, then `update` and `draw` as the game runs. Here is `update`:

```slug from=src/app.slug
// src/app.slug
val update = fn(app:App):App|nil {
    match flow.step(app.flow, input.keys()) {
        nil => nil
        next:flow.Flow => {
            if (next.save && path != "none") { scores.save(path, next.table) }
            sound.play(next.sounds)
            app + {flow: next}
        }
    }
}
```

Some Slug to read it by:

- `App|nil` is a union. Returning `nil` ends the game.
- `match` takes the value apart. `nil =>` handles one case and `next:flow.Flow =>` the other.
- `app + {flow: next}` is a new record with one field replaced. Nothing is changed in place.
- A block's value is its last expression, so there is no `return` here.

## The modules

![The modules in three groups: the shell, the screens, and the rules](/assets/diagrams/modules.svg)

Use mostly flows downward. The exception is `sound`: `flow` and `music` in the middle use its pure half, the choice of which cues to play, and only `app` plays them.

The rules never call the arcade library. That is the line that matters: everything about how the game plays can run with no window.

| Module | What it does | Calls arcade |
|---|---|---|
| [`main`](https://github.com/sluglang/shardfield/blob/master/src/main.slug) | Picks the seed and starts |  |
| [`app`](https://github.com/sluglang/shardfield/blob/master/src/app.slug) | Joins the parts to the arcade library | yes |
| [`input`](https://github.com/sluglang/shardfield/blob/master/src/input.slug) | Turns keys into input | yes |
| [`screens`](https://github.com/sluglang/shardfield/blob/master/src/screens.slug) | The words over each screen | yes |
| [`render`](https://github.com/sluglang/shardfield/blob/master/src/render.slug) | Draws a state | yes |
| [`art`](https://github.com/sluglang/shardfield/blob/master/src/art.slug) | Pictures, made by code | yes |
| [`sound`](https://github.com/sluglang/shardfield/blob/master/src/sound.slug) | Sounds made by code, and which cues to play | yes |
| [`flow`](https://github.com/sluglang/shardfield/blob/master/src/flow.slug) | Title, demo, play, pause, game over, name entry |  |
| [`effects`](https://github.com/sluglang/shardfield/blob/master/src/effects.slug) | Particles, flashes and shake, only for show |  |
| [`music`](https://github.com/sluglang/shardfield/blob/master/src/music.slug) | The tunes, as notes |  |
| [`pilot`](https://github.com/sluglang/shardfield/blob/master/src/pilot.slug) | Plays the demo |  |
| [`scores`](https://github.com/sluglang/shardfield/blob/master/src/scores.slug) | The high-score table and its file |  |
| [`sim`](https://github.com/sluglang/shardfield/blob/master/src/sim.slug) | The state, and `step`, which advances it |  |
| [`space`](https://github.com/sluglang/shardfield/blob/master/src/space.slug) | The field that wraps at its edges |  |
| [`powers`](https://github.com/sluglang/shardfield/blob/master/src/powers.slug) | Power-up timers, and what they change |  |
| [`ufo`](https://github.com/sluglang/shardfield/blob/master/src/ufo.slug) | How each craft and boss flies and shoots |  |
| [`score`](https://github.com/sluglang/shardfield/blob/master/src/score.slug) | Points, combos and lives |  |

## The state

`sim.State` is a record. The `{| ... |}` form is a closed one, which lists every field it has.

```slug from=src/sim.slug
// src/sim.slug
export type State = {|
    tick: num, rng: num, nextId: num, wave: num, crashes: num,
    ship: Ship, shots: list<Shot>, rocks: list<Rock>,
    powers: powers.Powers, pickups: list<Pickup>, mines: list<Mine>,
    ufos: list<ufo.Ufo>, bolts: list<ufo.Bolt>, ufoTimer: num,
    score: num, lives: num, chain: num, chainTime: num, lull: num,
    events: list<Event>
|}
```

Even the random number generator is in there, as the number `rng`. `step` makes a generator from it, and stores where the generator got to:

```slug from=src/sim.slug
// src/sim.slug
val rng = random.generator(state.rng)
// ...
rng: rng.state(),
```

So the same seed and the same keys always give the same game. Tests rely on that.

## One step

`sim.step` is long, but it runs in a fixed order:

1. Count down the power-ups.
2. Steer the ship, raise the shield, teleport.
3. Fire, and move the shots.
4. Move the rocks and strike them, then the craft.
5. Lightning, dozer, nova and mines.
6. Let the craft shoot, and see what reaches the ship.
7. Pick up power-ups.
8. Start a new wave or bring a new craft, when it is time.
9. Add up the score, and return the new state.

## Follow one shot

![One shot, from the key to the explosion](/assets/diagrams/shot.svg)

Each step, every shot looks for the first rock it touches:

```slug from=src/sim.slug
// src/sim.slug
val firstHit = fn(rocks:list<Rock>, shot:Shot, i:num):Rock|nil {
    if (i == len(rocks)) {
        nil
    } else {
        val rock = rocks[i]
        if (rock.id != shot.last && touching(shot.x, shot.y, rock.x, rock.y, radiusOf(rock.size) + shotRadius)) {
            rock
        } else {
            recur(rocks, shot, i + 1)
        }
    }
}
```

Slug has no `for` or `while`. Usually you use `map`, `filter` or `reduce`. `recur` calls the function again without growing the stack. Here it is written out by hand: `find` would call a closure for every rock, which costs more, and this runs for every pair of shot and rock.

Then `strike` decides what becomes of the shot:

```slug from=src/sim.slug
// src/sim.slug
val struck = firstHit(hits.rocks, shot, 0)
match struck {
    nil => hits + {shots: hits.shots :+ shot}
    rock:Rock => {
        val after = damage(rng, hits, rock, force)
        if (shot.bounces > 0) {
            val off = ricochet(shot, rock.x, rock.y, rock.id)
            after + {shots: after.shots :+ off, events: after.events :+ bounceEvent(off)}
        } else if (shot.pierce) {
            after + {shots: after.shots :+ (shot + {last: rock.id})}
        } else {
            after
        }
    }
}
```

`:+` gives a new list with one more item. A shot that is used up is simply not added.

The whole field is folded this way, one shot after another. `/>` passes the value on its left as the first argument of the call on its right:

```slug from=src/sim.slug
// src/sim.slug
val hits = shots /> reduce(start, fn(acc, shot) { strike(rng, acc, shot, stats.damage) })
```

## Events

`sim` plays no sound and draws no sparks. It records what happened, as a list of events in the state: a `"fire"`, a `"break"`, a `"crash"`. After the step, `effects` turns them into particles and `sound` into cues:

```slug from=src/sound.slug
// src/sound.slug
match event.kind {
    "fire" => {name: "fire", volume: 0.35, pitch: pitch}
    "zap" => {name: "zap", volume: 0.4, pitch: pitch}
    "ricochet" => {name: "ricochet", volume: 0.3, pitch: pitch}
    "break" => {name: "break${event.size}", volume: 0.7, pitch: pitch}
// ...
}
```

A new noise or explosion needs no change to the rules.

## Pictures and sounds from code

Small pictures are written as rows of letters, with a colour for each:

```slug from=src/art.slug
// src/art.slug
shot: arcade.picture(
    [
        ".yy.",
        "ywwy",
        "ywwy",
        ".yy.",
    ],
    {y: 0xffe66d, w: 0xffffff},
),
```

Rocks are computed pixel by pixel. Sounds are functions of time, sampled into bytes when the game loads:

```slug from=src/sound.slug
// src/sound.slug
{name: "fire", make: fn() { synth(0.11, fn(t, i) { square(slide(t, 950, 260, 0.11)) * 0.35 }) }},
```

That is a square wave sliding from 950 Hz down to 260 Hz in about a tenth of a second.

## Testing without a window

Because `step` only needs a state and an input, a test builds a small field, steps it and looks:

```slug from=tests/sim_test.slug
// tests/sim_test.slug
@test
export val rotationTurnsBothWays = fn() {
    val start = world([bystander])
    val right = steps(start, sim.idle + {right: true}, 10)
    val left = steps(start, sim.idle + {left: true}, 10)
    test.assertNear(right.ship.angle - start.ship.angle, 10 * 0.08, 0.001)
    test.assertNear(start.ship.angle - left.ship.angle, 10 * 0.08, 0.001)
}
```

The same property pays off elsewhere:

- [`pilot`](https://github.com/sluglang/shardfield/blob/master/src/pilot.slug) plays the demo by looking at the state and returning an input, just as your keyboard does.
- [`bench/soak.slug`](https://github.com/sluglang/shardfield/blob/master/bench/soak.slug) flies long games with no window.
- One test runs the whole game headless twice from a script of key presses, and checks both runs drew and played the same.

## Things that bit us

- **Blend modes.** Switching between adding light and painting over is costly, so the world is drawn in passes. Fixing this took the draw calls in a heavy scene from 18.2 ms to 2.5 ms, measured on Slug and `slug-arcade` 0.12.0.
- **Calls in hot loops.** In the collision test, writing the check into the loop instead of passing a closure was one of the savings, again on 0.12.0.
- **`%` keeps the sign.** `-1 % 640` is `-1`, so `space.wrap` adds the width and takes `%` again.

The [papercut log](https://github.com/sluglang/shardfield/blob/master/docs/papercuts.md) has the rest.

## Try it

You need [Slug](https://github.com/sluglang/slug-rs/releases) 0.14.0 or later.

```sh
git clone https://github.com/sluglang/shardfield
cd shardfield
slug deps fetch                  # the libraries
slug .                           # play
slug test              # test
slug profile bench/step.slug     # where the time goes
```

A good first change: in `src/score.slug`, raise `startingLives` from 3 to 9 and run the tests. Three of them fail, because they count on three ships.
