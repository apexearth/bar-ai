# Economy inputs for the army model: extraction validated, identity shown (11-29)

His ask, through Fable: retrain the army model with the economy as inputs. This page covers steps 1-3 of the plan at
the top of `todo/armynet-objectives.md`: the extraction, its check against the bridge, and the identity of the
widened model with G2. Training and the judge come later.

Reader memory setting: fix ON, `BARAI_ABSENT=1`. No games were judged here, so there is no loss-turn table.

## Extraction

- **No history in the demo files.** They hold only end-of-game team stats: one 80-byte record per team (checked
  on three headers). The 16-s history exists only inside the engine during playback. The bridge page
  (`2026-11-29-bridge-economy-line.md`) was wrong to say otherwise.
- **The recorder's eco mode.** `tools/replay_orders_widget.lua`, eco mode (`replay_orders.py eco-one` /
  `eco-batch`), writes `eco.txt.gz` beside each recording, header `E 2`:
  - `R frame team` + metal current, storage, pull, income, expense, then the same for energy (`GetTeamResources`,
    every second, every team);
  - `N frame uid def team x z progress`: every building under construction, every second;
  - `Q def factory energy-maker metal-storage energy-storage`: the def kinds.
- **Existing files untouched.** The existing `orders.txt.gz` and `.npz` files are unchanged, so G2's inputs are
  exactly as before.
- **Old game versions.** Old demos need `G:/bar-ai-archive/public-replays/data` for their game version. Without it
  every 2026.07.04 demo quit in 9 s on a missing archive; it is now passed for every eco playback.
- **The batch.** All 1,652 training recordings, every one with its demo on disk. The games in G2's set
  (recorded before 11-23 19:35) go first, 3 workers, the engine count capped at 4 on the machine, paused while his
  game runs. Eco-only playback costs about as much as a full one (121-130 s against 139 s on the Blitz smoke game):
  the playback is bound by the simulation.

## Replay-derived against the bridge (one of our own games, `matches/mvr-econval-s1`)

Battle Blitz, Comet Catcher, seed 1, current lane-blitz2 DLL, model (G2) on t1. The serve log's 105 economy lines
are compared with the replay's 10-s means at the same frames (`python tools/armynet/eco_replay.py validate`).

| field | bridge mean | replay mean | mean abs error | relative | corr |
|---|---|---|---|---|---|
| metal income | 238.1 | 236.3 | 5.41 | 0.023 | 0.995 |
| metal pull | 213.9 | 213.9 | 2.11 | 0.010 | 1.000 |
| metal stored | 2552.0 | 2530.9 | 101.81 | 0.040 | 0.995 |
| metal storage | 3512.9 | 3505.4 | 32.76 | 0.009 | 0.999 |
| energy income | 10233.2 | 10263.4 | 37.96 | 0.004 | 1.000 |
| energy pull | 8332.5 | 8323.3 | 26.51 | 0.003 | 1.000 |
| energy stored | 22757.2 | 22708.4 | 466.81 | 0.021 | 0.999 |
| army spend | 54.1 | 54.4 | 0.50 | 0.009 | 0.995 |

An earlier Blitz game (`mvr-econ-smoke-s1`, 128 lines) gave the same picture: 0.3-8.6% relative, correlations
0.987-1.000.

**Large builds in flight.** Of the bridge's 113 builds with progress over 0, the replay finds 110 (the same def
within 96 elmos), with share built off by 0.023 on average.
- **A fix along the way.** From the 10-s unit samples alone it found 56, off by 0.188. That is why the N lines were
  added.
- **Replay-only builds (278).** The bridge's L list misses many cheap builds under construction (in Blitz,
  converters at 1 metal). They are in the bridge's unit lines with the same ids and progress as the replay's N lines
  (checked at frame 19190).
- **Why that is safe.** The model reads builds from the unit lines live and from the N lines in training, never from
  L, so the two sides match.

## Model

- **The new inputs.** `BARAI_ECO=1` (`data.py`) adds 13 scalars and 2 map layers.
  - Scalars: known, log income, pull over income, stored over storage, log storage, energy income over 60x metal
    income, energy pull over income, energy stored in minutes, army spend over income, and the remaining cost of
    builds in flight by kind (lab, gantry, energy, other) in minutes of income.
  - Map layers: a build's remaining cost over income where it stands, and its share built.
  - Off, the inputs are exactly as before.
- **Separate zero layers.** The new inputs come in through their own layers (`model.py` `eco_map`, `eco_scal`),
  zero at the start and made last.
  - Widening the first convolution instead gave 1e-6 differences, from the order of the sums.
  - Making the new layers earlier shifted the random start of the `t_query` head.
- **Identity, model outputs** (`tools/armynet/eco_check.py`): G2 on the old inputs against G2 with the new inputs.
  Every head was bit-identical on 55 replay examples (two of his games) and on 64 examples from the validation game.
  The economy inputs were live (known in all of them).
- **Identity, orders** (`serve_guards.py` under `BARAI_ECO=1`, which hands the model the B line): 64 fed decisions
  from a bridge snapshot gave byte-identical orders with and without (640 order lines).

## Not in the first version

- Energy storage, and metal and energy expense: the bridge does not send them (the next needed DLL build).
- Builds ordered but not started.
- Pull stands in for spend on both sides.
