# Removes that were the game, not the player (12-21)

## What was seen

In the duel replays the network left buildings half built: it starts a frame, then the builder drops it and the
frame decays. game_read had counted these as losses in a fight; there was no fight (it now lists them apart).

| game | map | frames left to decay, side 0 / side 1 |
|---|---|---|
| 20261221-095835 | Supreme Isthmus (team map, wrong for a 1v1) | 11 / 14 |
| 20261221-113503 | Isidis crack 1.1 | 17 / 6 |
| 20261221-113633 | Comet Catcher Remake 1.8 | 18 / 12 |
| players, 60 held-out 1v1 games | | median 1 per player, p90 4 (1% of what they start) |

## Why

The builder's next order after the frame appeared (scratchpad why_abandoned.py), over the three duels: a remove of
the item in progress 37 times of 77, a new build without shift 3, the builder not found 16, the rest queued orders.

The network removes the build in progress because the players' recordings are full of it: 27% of their orders
in the first 8 minutes are removes, and 99.0% of those are not choices. 55% take the front build within 2 s of that
building finishing, 24% a later item within 2 s of its building finishing (a helper finished it), 20% take nothing.
It is a queue tidy-up as a build completes (sent by the player's client, see below), not a choice. The
network learned "remove the front build" as a common move and plays it in the middle of the build.

Of the network's removes in the duels, 94-98% took the front item; players' real removes are 189 in 70,601 orders
(0.27%).

## What changed

- `examples.tidy_removes`: drops a remove that took nothing, or took a build that finished within 2 s of it. Both
  the training examples and the C++ input check (`native_view.py`) use it, so the AI's inputs and the training's
  stay the same: `native_parity.py --redo` PASS, 1,440 cases. The AI never sent such removes, so its history
  never had them.
- v3 training restarted on the cleaned data (the 77-minute run on the old data kept as
  `models/v3/model-tidy-removes-kept.pt`). v2 is rescored on the same labels after it.
- `native_smoke.py --duel` refuses a map outside the common 1v1 maps unless `--any-map` is given.

## Still to see

A duel of the retrained model on Comet Catcher and Isidis: frames left to decay should be near the players' 1-4,
and removes near 0.3% of orders.

## Who sends these removes (one replay recorded again with each order's sender)

A scratch copy of the recorder also wrote each order's sender: the player number, and whether game code sent it.
Comet Catcher 2026-11-16_22-32-34, first 8 minutes, 3,823 orders:

- All 111 removes came from the players' own clients (player 0 or 1), none from game code. So these are not the
  engine's clean-up as written above: the player's client sends them on its own as a build completes (most likely
  a BAR interface widget). Either way not a choice made looking at the game, and an AI runs no such widget: the
  filter stands.
- Orders from game code (no player, from Lua) are few: 33, all but 4 on the frame the unit finished (moves,
  guards, states handed to a new unit). Those happen to the AI's units too, so they should not be learned either.
- The sender does not tell a click from a widget: both come as the player's.

Next for the recorder: write the sender on every order line, so orders from game code are dropped by their
source, not by timing. It needs every game recorded again; it goes with the next recording change.
