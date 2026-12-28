# The next model (planned 12-21, after his watch games)

What the watch games showed, and what changes. v8 (frozen code and build in G:/bar-ai-archive/models/v8/frozen) keeps
training and feeding his BARLearned 0.1 until this is ready.

## Why

- Too small: 1.3 M weights, training and held-out loss equal (no room to learn situations), "what to build" loss flat
  for 3 hours.
- Sees too few units: caps of 256 own, 192 allied, 192 enemy, nearest the start kept. 150 player games: one player
  peaked at 3,020 units, a whole game at 5,846; allies over the cap in 17% of moments. The front is what drops first.
- Missing what a player sees: each unit's fire and move state (players put raiders, fighters and turrets on hold fire,
  then give attack orders; the model set hold fire and never knew), health lost in the last seconds.
- Decisive moments (a commander or army under fire) are rare in the data and weigh like any other moment.
- In the game it looks less often as unit counts grow (3 a second early, 2.2 by minute 20), and each missed look is a
  missed action. Players: median 47-76 actions a minute by phase, at most ~3 a second.

## What

1. Caps: own 2,000, allied 10,000, enemy in sight 10,000, remembered enemies, wrecks and spots raised to match.
   Over a cap: the cheapest units are left out (to revisit later).
2. A model whose cost grows with the unit count, not its square: a fixed set of latent tokens reads every unit
   (cross-attention), thinks among themselves, and every unit reads back from them for selection and targets.
   Wider and deeper than now (5x the weights or more).
3. Inputs: fire state and move state of own and allied units (last state order given, else the factory's, else the
   type's default; the same in recordings and live); health lost in the last few seconds; time since the last look.
4. Training: moments with damage taken or units lost shown 5-10x more; a held-out score for "a commander or army
   under fire pulls back", reported at every check; training continues while it improves.
5. In the game: thinking on several threads, a new look every third of a second however long one takes.

Each piece is checked Python against C++ (native_parity, net_parity, native_live_check) before training.

## Where it stands (12-21 night, his game running: nothing built or played yet)

- 1. Done (examples.py, tokens.cpp): own 2,000, allied 10,000, enemy in sight 10,000, remembered 5,000, wrecks 4,000,
  spots 1,000, queue 1,024; past a cap the cheapest go (enemies not identified count as worth nothing).
- 2. Done (opening_net.py, arch "latent"): width 256 (was 128), 256 latent slots read the tokens and think in 6 rounds,
  every token reads back in 2: 12.9 M weights (10x). A checkpoint saves its shape. Batches hold up to 96,000 tokens and
  64 examples, so a big team moment goes in a small batch. The C++ runner takes the width from the model.
  Checks: a forward and backward pass on four moments of a 17-player game (1,530-2,521 tokens), finite; exported to
  ONNX, worst logit difference to torch 7.6e-6; one decision on one CPU core 187 ms median (977 tokens).
- 3. Fire state, move state, health lost in the last 5 s: done, in recordings (unit_rows) and live (Reader). The
  last look's age is left out: with a look every step it is always the same.
- 4. Done: moments with the player's commander hurt in the last 10 s shown 5x, a fight that cost 500 metal 2x
  (20 games: 24% of order moments are one or the other; the training stream grows 1.3x). A held-out set of
  commander-under-fire moments scored at every check; a gain there also counts as progress.
- 5. Done in code: 3 thinking threads per seat (lobby option think_threads), each with its own copy of the network.
- Test games report actions per minute by phase next to players' (game_read.apm, in train_watch's games.jsonl).

Left for after his game: build the DLL and tests, native_parity and net_parity, a live-check game, a GPU speed test
of training, then the run from scratch (the old weights do not fit the new shape).

## Commanders (12-21 night)

How much a commander's life matters depends on how many its side has left: BAR's default end is a side losing all
its commanders. A 1v1 commander and a side's last are everything; one of eight much less. So: a commander stat (the
game's flag), enemy decoys shown as what they imitate, the side's commander count in the scene, a learned attention
prior on commander tokens, and commander-under-fire moments shown 5 / (side's commanders) times (at least 2).
Results: results/opening/2026-12-21-v9-start.md.
