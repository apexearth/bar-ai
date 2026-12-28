# Why it does nothing; training saw the same few games; the step size starved (12-22)

## How often it chooses to act
The act head gives the chance a player would give an order in the next 10 frames. The game AI draws against that
chance every 10 frames; there is no threshold of ours. Script: scratchpad `act_check.py`, model v13c save-0009192,
40 random frames per side in minutes 3-20.

| | real order next 10 frames | model's chance | history taken out |
|---|---|---|---|
| players, 10 sides of 12 held-out games | 28% | 29% | |
| ours, v13c game 20261222-121402, side 0 | | 15% | 10% |
| ours, same game, side 1 | | 10% | 5% |

- On players' moments the chance is right. In our own states it halves.
- A slow history is not what keeps it slow: taking the history out lowers the chance further.
- Players give 78 gestures a minute, about 1.5 per 10-frame window when they act at all. Ours gives at most one per
  window: a cap of about a third even with perfect choices.
- In the same game, the side with a factory and 37 units acted on 38% of ticks. The side with no factory and 1 unit
  acted on 20%. Pace follows the state.

## The training stream (found by a Fable review, checked here)
- Each worker kept 4 games open and drained every moment of one before closing it.
- Opening the largest views takes 17-19 s and gives 130,000-170,000 moments. A typical 1v1 takes 0.1-0.4 s and gives
  3,000-6,000 moments.
- So one big team game fed a quarter of a worker's stream for hours.
- Proof: v13c's train "won" loss fell 0.534 -> 0.066 in 8 minutes and to 0.033 at 10. One label per side per game can
  only be learned that fast when the same few games repeat.
- The step size halved at each check that missed a 0.5% gain. v11d ended at x0.0156 while still improving at most
  checks; the halving was set by noise.

## Change (v14)
- Stream: 12 games open per worker; each visit to a game takes at most 600 random moments (`VISIT`), and every game
  comes once per pass. Training streams only (`thin=True`); held-out sets pick as before.
- Schedule: warmup, then a cosine over the run's hours down to 0.1 of the step size; no halving; stop after 6 checks
  (3 hours) without progress.
- Each check prints the decision parts (act, sel, kind, mode, what, cell, won) beside the sum, which is dominated by
  placement spread.

## Run
- v13c stopped at about 1 hour (one check: 25.89 against 25.77 at its start).
- v14: from v11d, v13c's inputs (idle timers, building memory, last-seen movement), lr 1e-4, 12 hours.
- Expected if the stream was the problem: train "won" stays near 0.6, and the checks move steadily.
