# Raid answer: does the army meet enemy army at its extractors when it outweighs it there? (offline)

Plan: the Fable session 12-05, after the Blitz 0-16 page showed an army about twice the raiders' metal standing
1,100-1,800 away while extractors died. No new games. Two tools, both kept:

- `tools/armynet/raid_answer.py`: a **stretch** is the seconds in which enemy armed ground units are within 1,000 of one
  of the seat's live extractors and the seat's own army within 3,000 of their centre outweighs them in metal (gaps under
  5 s joined). **Answered**: our metal within 600 of the intruders at least matches theirs. Extractors counted are enemy
  kills only (Battle Blitz extractors also die when they level up or expire). Reported: share of raid time unanswered,
  share of stretches never answered, extractors killed during the stretch, and whether the commander came within 600.
  `--alliance` counts the whole side's army, `--max-seats`, `--until`, `--list`.
- `tools/armynet/raid_heads.py`: on those stretches (a sample every 5 s, first 8 min), the seat's force nearest the
  raiders: the model's click probability, its place mass within 600 of the raiders, the stand head's class, what the seat
  did with that force, the outcome labels, and for a model with an outcome head its reading of the raid cells.
- `outcome_eval.py` now prints the raid_heads line per group and seat (from arm A's 10k eval; `--no-raid` skips it).

Games: s1r523, the 32 held-out 1v1 games, lane hist's model army (s1-30k, its stand head) against v0.5.23's rules army,
Battle Blitz and Comet Catcher, 8 seeds in both seatings (`runtime/armynet/own-games-heldout/s1-vs-r523`). Human
reference: every 4th public duel with an npz (327 games, 654 seats); those npz predate the kills table, so they have no
extractor kills or outcome labels. The hosted human games are all team games and were left out (an ally answers; with
`--alliance` they still read 0.35 unanswered).

## (1) The measure, first 8 minutes

| set | seat | stretches | raid min | time unanswered | never answered | extractors killed (in unanswered) | commander went |
|---|---|---|---|---|---|---|---|
| Blitz | model | 54 | 91 | **0.36** | **0.46** | 447 (**136**) | 0.33 |
| Blitz | rules | 53 | 85 | 0.21 | 0.09 | 280 (2) | 0.34 |
| Comet | model | 62 | 59 | 0.23 | 0.23 | 47 (4) | 0.60 |
| Comet | rules | 76 | 49 | 0.30 | 0.18 | 40 (4) | 0.42 |
| public duels | human | 2,436 | 1,244 | 0.32 | 0.24 | - | 0.31 |

Whole game: Blitz model 0.42 unanswered, never 0.57, 316 extractors killed in unanswered stretches; rules 0.15, 0.17, 8.
Comet model 0.22, 0.30, 128; rules 0.19, 0.17, 27.

The fault is real and it is Blitz's: the model seat leaves raids alone about half the time and loses its extractors in
exactly those stretches; the rules seat almost never does. On Comet the model answers as often as the rules seat early
and only somewhat worse over the whole game. Human duel seats sit between the two seats on time unanswered, so the bar
is the rules seat's Blitz figure, not "humans".

## (2) The played model's heads on those states (first 8 minutes)

| states | n | click prob. | place mass on raiders | stand: none | seat ordered that force (onto the raid) |
|---|---|---|---|---|---|
| Blitz, model seat | 1,109 | 0.034 | 0.37 | 0.977 | 0.074 (0.020) |
| Blitz, rules seat | 1,040 | 0.089 | 0.34 | 0.950 | 0.252 (0.087) |
| Comet, model seat | 723 | 0.036 | 0.47 | 0.977 | 0.084 (0.035) |
| Comet, rules seat | 612 | 0.070 | 0.49 | 0.954 | 0.299 (0.101) |
| public duels, human | 15,828 | 0.170 | 0.47 | 0.879 | 0.162 (0.109) |

The place head puts as much mass on the raiders in the model's own states as in human states (0.37-0.47). The act and
stand heads are what differ: on its own states the click probability is a fifth of what the same model gives on human
duel states, and the stand head says none 98% of the time. So the repair is act/stand (and the states that lead there),
not a place head that cannot see the raiders. (Offline the stand block's seconds since the last order is unknown and read
as the cap.)

Outcome labels for that force (own games, both maps): model seat, stayed 1,726: trade +0.12, extractors -0.71;
clicked 106: +0.41, -0.55. Rules seat, stayed 1,209: +0.41, -0.29; clicked 443: +0.36, +0.03. Hosted humans, stayed
9,494: +0.14, -0.11; clicked 569: +0.34, +0.04. Staying while raided carries the worst extractor term in the model's
games, so the labels already point the right way; selection (which forces got clicked) is not removed.

Arm A at 5k on the Blitz s1 states: its outcome head rates the best raid cell over keep/none (trade +0.36, ahead in 84%;
extractors +0.51, ahead in 90%), but the best cell on the whole map lies on the raid in only 3-4% of states, and its
click probability is 0.019-0.025. The eval line tracks both from 10k on.

Not settled: why Blitz (the extractors level up and expire, so a raid there costs more; or the model's armies stand
elsewhere on that map); the 8-game barb control (lane hist with armynet=barb) will say whether the Blitz shortfall is
the model's or the lane's.
