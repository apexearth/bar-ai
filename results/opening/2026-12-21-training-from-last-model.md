# Training from the last model, checked every 30 minutes (12-21)

## Why

Every run had started from nothing and run a fixed 10 hours. The overnight run (v2) learned most of what it knows
in the first 2-3 hours (its training loss: cell 4.72 at the start, 1.24 at 1 h, 0.94 at 3 h, 0.72 at 9 h). A data
fix such as the remove filter (2026-12-21-tidy-removes.md) needs the model to unlearn one habit, not relearn the game.

## What changed

- `opening_net.py train --init <model.pt>` starts from that model's weights; parts it lacks start new.
- Every 30 minutes: the loss on 60 fixed held-out batches (~2,900 examples from games it never trains on), a
  snapshot `snap-<minutes>.pt`, a line in `snaps.jsonl`. `model.pt` is the best snapshot.
- A check that does not beat the best by 0.5% halves the step size; three in a row end the run. 12 hours at most.
- `train_watch.py` plays every new snapshot in a 10-minute duel against itself on a 1v1 map (Comet Catcher and
  Isidis in turn), records the replay, and writes per side: orders taken/refused, buildings finished, frames left
  to decay, units killed by the enemy (`games.jsonl`).

## Run v4 (started 12:12)

From v2 (10 h, before the remove filter), on the filtered data, with the map-context layout and the group head
(new: the context layer and the group head). Step size 1e-4.

First 2 minutes, training loss against the run from nothing at the same point: unit choice 0.48 vs 1.22, kind
0.43 vs 0.79, what 0.62 vs 1.10, cell 2.28 vs 2.91 (cell is relearning: the context layout changes how the map is
read).

| snapshot | held-out loss | duel | map | frames left to decay (side 0 / 1) | refused |
|---|---|---|---|---|---|
| 30 min | 10.488 | 20261221-124422 | Comet Catcher | 1 / 0 | 8 of 311 |

Players: 1-4 frames left to decay per player in 10 minutes (median 1).

30-minute game (20261221-124422): no removes at all (before the filter, 31-44 a side) and one building left to
decay. But a thin economy: two and four extractors finished by minute 10 (the duels before: 20 and 10), half the
orders (303 against 568). The map part is still relearning under the new layout (cell loss 1.9 against v2's 0.7);
the next snapshots show whether it comes back.
