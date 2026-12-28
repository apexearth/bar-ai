# Enemy buildings remembered until seen gone; last-seen movement; where the time goes (12-22)

## The change
- Before: every remembered enemy was forgotten five minutes after it was last seen, buildings included.
- Now a remembered enemy building stays until either:
  - it is seen dying; or
  - at a 10-second tick after it was last seen, a finished unit of ours had its spot within 0.6 of that unit's sight
    range, and it was not seen there. This matches the game's own ghosts of seen buildings.
- Mobile units still last five minutes.
- A remembered enemy now keeps the velocity it had when last in sight. Health and build progress still show only
  while it is in sight now.
- No new input columns, so the model's shape is unchanged.
- Code:
  - `tools/examples.py`: `enemies`, `uncovered`, `gone_ticks`, `GONE_SIGHT`;
  - `native/src/tokens.cpp`: `gone_upto`, `uncovered`, kept incrementally as the game runs.

## Checks
- **One game:** remembered buildings at 20 min were 24 and 23 per side. Under the old rule 16 and 18 of those would
  have been forgotten (older than five minutes).
- **Is a "gone" call right?** Gone calls on 20 held-out games, checked against whether the building was in fact dead:

  | sight share | gone calls | dead by then | seen again later (wrong) | neither |
  |---|---|---|---|---|
  | 0.8 | 2,178 | 88% | 8% | 4% |
  | 0.6 (kept) | 1,892 | 92% | 5% | 3% |
  | 0.4 | 1,555 | 95% | 4% | 2% |

  A wrong forget is undone the next time the building is seen.
- **C++ vs Python** (`native_parity.py --redo`): 480 cases full and grown, identical within 6e-08. **PASS.**
- **Timing in the game:** the live reader writes rows on the recorder's schedule (every unit at each 300th frame), so
  ticks see the same units in the game as in training.

## Where the time goes (asked for, to judge a bigger model)
- **Training:**
  - GPU busy about 90% across a 60-second sample at 0.2 s resolution during v13b; no long waits for data.
  - An earlier 1-second sample showed short drops to 4% about every 8 s.
  - So training speed is set by the network: a model k times bigger gets about k times fewer steps per hour.
- **In the game, per decision:**
  - building the inputs: 0.1 ms median, about 1 ms worst on the parity cases;
  - the network: 75-180 ms on one core (docs/opening-in-game.md).
  - The network is about 99% of the decision time, so a bigger model slows every decision about in proportion.

## Run
- v13b (idle timers only) was stopped after 41 minutes: the 30-minute check was 25.99, against 25.77 at its start.
- v13c starts from v11d: idle timers, building memory and last-seen movement; lr 1e-4. Deployer (single v11) and
  watcher restarted on it.
