# Shardfield

An original arcade game written in Slug. See the
[website](https://sluglang.github.io/shardfield/) for pictures, or
[BRIEF.md](BRIEF.md) for what it set out to be.

With Slug 0.13.0 or later, play the newest release:

```sh
slug run https://github.com/sluglang/shardfield/releases/latest/download/shardfield.clutch
```

Space starts a game. Arrows or WASD to turn and thrust, space to fire. Hold
Down or S for the shield; tap Left Shift or E to teleport. Both spend the same
charge. P or Tab pauses. Escape pauses too, goes back to the title from there,
and quits at the title.

You have three ships, and another every 40,000 points. Quick kills in a row
multiply the score. Every fifth wave brings a boss: the Bastion, the Stalker, the Hive Queen
and the Maw, in turn. The best eight scores are
kept in `scores.json`; wait on the title to watch the game play itself.

From wave 4 there are guests too: a wing of fighters in a V, a block of
marchers, a winding serpent (from wave 6) and a saucer that makes off with
power-ups (shoot it to get them back). A squad leaves one drop, when the last of
it goes. `--shardfield.craft=darts` (or `marchers`, `serpent`, `thief`) starts
with one in the field.

Power-ups drop from broken rocks now and then, and always from a downed craft.
They stack: spread (three shots), rapid (twice the fire rate), pierce (shots go
through), boost (faster thrust and turning), dynamo (the shield lasts longer and
recharges faster), lightning (a short beam in place of shots), bounce (shots
ricochet, lightning leaps on), dozer (a front blade that destroys what it
touches), homing (shots curve toward what is ahead, lightning leans to it), double (shots and lightning hit twice as hard), nova (a blast all round, once,
that also clears enemy fire), stasis (rocks, craft and their fire at half speed), drone
(a companion that fires at whatever is nearest), magnet (pickups come to you),
rear (a gun behind too) and mines (laid behind you).
A crash loses them.

`slug . --shardfield.wave=3` starts at a later wave, and
`slug . --shardfield.power=lightning,bounce` keeps those power-ups on.
`slug . --shardfield.unlimited=true` gives unlimited lives. Games started with
any of these are not scored in the table.

```sh
slug .                  # play
slug tests/all.slug     # test
```
