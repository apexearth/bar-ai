# To whole games (12-21)

Decided: train on whole games, every order, in one run, with the win guess beside the orders. No more
opening-only stage.

## What the data was missing

- Views held the first 10 minutes and only orders to units that can build. In players' recordings 75% of orders
  by minute 10 are army moves (tools/player_ref.py, 150 1v1 games), and after minute 8, 82% of orders go to units
  that cannot build (sel_cover, 80 whole games). The model had never seen an army order; in its games it gives a
  tenth of players' orders and never fights (player check: 0 units lost or killed by minute 10, players 9-80).
- New views: `game_view.py --minutes 0 --out G:/bar-ai-archive/views-full`: whole games, every order.

## How many units the model sees

Own units kept nearest the start, a fixed number (examples.CAP). Whole games, own units per player by minute:
median 23 (0-4), 70 (5-9), 130 (10-14), 164 (20-24), 201 (25-29); p90 at 25-29 is 553. Over 160 in half the
samples after minute 15.

Orders after minute 8 whose every unit is visible (20,558 orders, 80 games):

| own cap | 160 | 256 | 320 | 480 |
|---|---|---|---|---|
| all ordered units visible | 79.0% | 86.3% | 87.5% | 88.3% |

The rest (about 12%) are units too new to be in the unit rows. Set: own 256, enemy 192 (were 160, 128), Python and
C++ together. C++ input check on whole games (BAR_VIEWS=views-full PARITY_MINUTES=60, 10 games, 720 cases): PASS;
building the inputs median 0.58 ms, p95 2.4 ms.

## Win guess

A head on the scene summary guesses whether this side wins (label from the game result; every game has one).
Weight 0.2 in training and left out of the stop rule: one label per side per game, so it can memorise games (a
reviewer agent found its held-out loss rising while the orders improved). Not used in play yet.

## Review (agent, 12-21)

Four bugs found and fixed: the watcher exited when memory was short (SystemExit), the held-out check drew from
about 4 games (now 2,880 examples from all 229), the win loss counted in the stop rule, native_live_check called
game_view with the old arguments. Also: snapshots named by step (names collided across runs), a run refuses a
folder that already holds one, unfinished view files are skipped, the watcher stops if training crashes and plays
all four 1v1 maps.

Data: 2,065 whole-game views (1,834 train / 229 held out at the start of v5), incl. 14 of the 15 engine-2026.06.12
team games recorded on the desktop (one failed after 34 min).

## Run v5: whole games, from v4 (started 13:50, step size 2e-4)

| snapshot | held-out loss (whole games) | game | extractors by 10 min | orders | killed / lost | flags |
|---|---|---|---|---|---|---|
| 30 min (step 13,653) | 18.11 | 20261221-142312 Comet Catcher | 1 / 0 | 313 / 393 | 1 / 1 | 19 |

30 min: the first contact (one bot killed each way) and the first fight and patrol orders, side 1 moving its
fleas (239 moves). But the opening got worse than v4's: one extractor in ten minutes, solars and a metal maker
instead. Openings are a small share of whole-game examples; the next snapshots show whether it recovers or the
opening is being forgotten.
