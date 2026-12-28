# Shardfield

An original arcade game written in Slug. See [BRIEF.md](BRIEF.md).

Arrows or WASD to turn and thrust, space to fire, Escape to quit. Hold Down
or S for the shield; tap Left Shift or E to teleport. Both spend the same charge.

Power-ups drop from broken rocks now and then, and always from a downed craft.
They stack: spread (three shots), rapid (twice the fire rate), pierce (shots go
through), boost (faster thrust and turning), dynamo (the shield lasts longer and
recharges faster). A crash loses them.

`slug . --shardfield.wave=3` starts at a later wave.

```sh
slug .                  # play
slug tests/all.slug     # test
```
