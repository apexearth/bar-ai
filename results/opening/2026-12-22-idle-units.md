# Idle units, and two timing inputs (12-22)

## The finding

He watched a 58-minute game on BARLearned v11 (v12's first save): units and factories standing around most of
the game; units fight well once they meet the enemy. (The game crashed at 58 minutes; the infolog was overwritten
by the next game, so the crash is not read yet.)
Idle share of time, minutes 3-20 (scratchpad idle_share.py: a finished unit's current order none; a factory: its
build queue empty), 12 held-out 1v1 player games against four v11d test games (062541, 065540, 072448, 082526):

| | army | constructors | commander | factories |
|---|---|---|---|---|
| players, 24 sides | 21% | 11% | 9% | 7% |
| ours, 7 sides | 1-55% | 24-68% | 2-16% | 20-53% |

Players give about 30% of their orders to a unit that is idle, usually idle for 3-6 seconds (scratchpad
idle_cols_check.py, Feast of Hades). The model saw whether a unit was idle (its current order), not for how long.

## The change

Two token columns per own unit (examples.idle_cols, native/src/tokens.cpp O_IDLE; F 224 -> 226):
- slog(seconds since the unit's last order) / 5; never ordered: as if 600 s ago.
- slog(seconds it has been idle) / 5; 0 while busy. Idle: a finished unit that takes orders (speed or build
  power) with no current order and an empty build queue.
They come from two unit-row columns, 18 (last order frame) and 19 (idle since frame), kept the same way in
training (examples.since_and_idle) and live (native/ai/reader.cpp push_unit).

Checks:
- tools/native_parity.py --redo: PASS, 480 cases, tokens equal within 6e-08 (full and grown views).
- A live 7-minute duel (20261222-101304, version idletest) against its recording (native_live_check): the idle
  column identical. The last-order column differs by design: the recording logs our AI's orders about 30 frames
  after we send them, and it misses many of our move orders (162 of 208 in that game), which the units do carry
  out (98 seen executing in the next 4 s, scratchpad did_move.py). So our own games' recordings undercount our
  orders; the self_check counts of our moves are low.
- Review (agent): no leakage of the label into the inputs. One bug fixed: fit_old widened checkpoints from before
  the flies column wrongly (223 read as 62 stats + 28 tail); now it takes the tail that leaves the most stats,
  checked on every old layout (scratchpad fit_check.py: 133, 220, 223, 224, 226 all in place). Also from the
  review: a unit or building still being built no longer counts as idle (both sides).
- Known coarseness: buildings (factories) have a row every 10 s, so their idle time is up to 10 s stale.

## Training

v12 (pooled enemy read) at full step size from v11d's best got worse: 26.15 and 26.38 at 30 and 60 minutes against
25.87 at its start; stopped. v13b: from v11d's model.pt with both new parts at zero (the pooled enemy, the two
timing columns), step size 1e-4 (a third of before), thinned act-only moments and averaged weights as in v11d.
BARLearned v11 follows v13b's saves.
