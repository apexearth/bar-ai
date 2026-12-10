<!-- meta {"date": "2026-12-04", "topic": "armynet", "title": "T3 bed again with the bridge fix: rc8 4M release flags against the stand head (arm B), Carrot 4v4 against v0.5.23", "games": 8, "W": 1, "L": 2, "w": 1, "l": 4, "inc20": 1.03, "verdict": "seat_check ok on every seat of all 8 games (cmd/own 0.67-0.88). Arm B's flips fall from 7.8 to 1.1 per unit-hour (top tier 14.0 to 1.4) and every seat now matches the seat that could see in the blind bed (0.6-1.2 against 0.9); lost per killed 1.78 (blind 6.00), contract FAIL 4 (blind 9), 1 won and 3 timeouts. The release flags (force-idle) still flip 6-14 per unit-hour on every seat, the seeing seat included, so that churn is force-idle's, not blindness; rel 0 won, 2 lost, 2 timeouts behind, FAIL 10"} -->
# T3 bed again with the bridge fix: rc8 4M release flags against the stand head (arm B), Carrot 4v4 against v0.5.23

- **Date:** 2026-12-04
- **Topic:** armynet
- **Purpose:** Fable 12-04: the same 8 games as the blind T3 bed, now with every seat reading its own units' current orders (the bridge fix, seat_check line), to separate the blind seats from the model's own churn; both arms run the armynet lane's library (rc8 + fix)
- **Result:** 8 games: won 1, lost 2, timeouts ahead 1, behind 4; income at 20 min x1.03 ours/theirs
- **Verdict:** seat_check ok on every seat of all 8 games (cmd/own 0.67-0.88). Arm B's flips fall from 7.8 to 1.1 per unit-hour (top tier 14.0 to 1.4) and every seat now matches the seat that could see in the blind bed (0.6-1.2 against 0.9); lost per killed 1.78 (blind 6.00), contract FAIL 4 (blind 9), 1 won and 3 timeouts. The release flags (force-idle) still flip 6-14 per unit-hour on every seat, the seeing seat included, so that churn is force-idle's, not blindness; rel 0 won, 2 lost, 2 timeouts behind, FAIL 10
- **Ours:** Apexgym3-lane-gym3, Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (8 games); Apexgym3-lane-gym3 = `ea68e61340+f03731d9429f` (4 games); Apexhist-lane-hist = `ea68e61340+f03731d9429f` (4 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 55 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --per-side 4 --map Carrot Mountains v2.0 --minutes 55 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --modoption apex_order_trace=1 --out matches/t3fix-rel-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 1 | 0 | l | 55.0 | x0.91 | d3bfae73d3+48ed861f3b3c, ea68e61340+f03731d9429f | `matches/t3fix-rel-s1` |
| 1 | Carrot Mountains v2.0 | Armada | 1 | 1 | l | 55.0 | x1.19 | d3bfae73d3+48ed861f3b3c, ea68e61340+f03731d9429f | `matches/t3fix-rel-s1swap` |
| 2 | Carrot Mountains v2.0 | Cortex | 2 | 0 | L | 53.8 | x1.03 | d3bfae73d3+48ed861f3b3c, ea68e61340+f03731d9429f | `matches/t3fix-rel-s2` |
| 3 | Carrot Mountains v2.0 | Cortex | 2 | 1 | L | 51.06 | x0.88 | d3bfae73d3+48ed861f3b3c, ea68e61340+f03731d9429f | `matches/t3fix-rel-s2swap` |
| 4 | Carrot Mountains v2.0 | Armada | 1 | 0 | W | 52.66 | x1.32 | d3bfae73d3+48ed861f3b3c, ea68e61340+f03731d9429f | `matches/t3fix-B-s1` |
| 5 | Carrot Mountains v2.0 | Armada | 1 | 1 | w | 55.0 | x1.24 | d3bfae73d3+48ed861f3b3c, ea68e61340+f03731d9429f | `matches/t3fix-B-s1swap` |
| 6 | Carrot Mountains v2.0 | Cortex | 2 | 0 | l | 55.0 | x0.79 | d3bfae73d3+48ed861f3b3c, ea68e61340+f03731d9429f | `matches/t3fix-B-s2` |
| 7 | Carrot Mountains v2.0 | Cortex | 2 | 1 | l | 55.0 | x1.00 | d3bfae73d3+48ed861f3b3c, ea68e61340+f03731d9429f | `matches/t3fix-B-s2swap` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.54 | 3.03 | - | ok |
| t2->4th moho (min) | 5.46 | 6.09 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.45 | 0.47 | 0.00 | ok, short of aim |
| adv plant frame x | 2.08 | 1.76 | 1.50 | ok, short of aim |
| near-done /10k built | 0.21 | 0.19 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.06 | 0.00 | ok |
| supers before 4 moho | 1.81 | 1.72 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.50 | 0.19 | 0.00 | ok, short of aim |
| base lost /covered min | 67.50 | 72.00 | 0.00 | ok, short of aim |
| oldest plant order min | 4.33 | 5.57 | - | ok |
| no t2 by minute 20 | 0.00 | 0.03 | - | ok |
| frozen minutes | 1.81 | 1.88 | 0.00 | ok, short of aim |
| com minutes on their half | 2.64 | 1.67 | - | worse, within noise (70% of resamples) |
| com lost on their half | 0.03 | 0.03 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.28 | 0.06 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 10.51 | 6.58 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -8.67 | -11.50 | - | worse, within noise (81% of resamples) |
| their army / ours, 8-12 min | 0.69 | 0.50 | - | ok |
| lost per killed | 2.50 | 1.05 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.14 | -0.09 | - | ok |
| bare-hands minutes | 2.00 | 1.12 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.06 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.55 | 0.38 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.26 | 0.24 | - | ok |
| buildings killed with the commander away | 0.86 | 0.89 | - | ok |
| buildings killed unanswered | 0.19 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.22 | 0.25 | 0.00 | ok, short of aim |
| army off the line | 0.19 | 0.20 | - | ok |
| minutes without a land lab | 0.23 | 0.02 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -580.00 | -627.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.82 | -6.67 | - | ok |
| own extractors reclaimed | 0.03 | 0.97 | 0.00 | ok, short of aim |
| defence under half its target while buildings die | 0.27 | 0.19 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.48 | 0.86 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.26 | 0.39 | 0.00 | ok, short of aim |
| runs turned back | 0.44 | 0.18 | 0.00 | worse, within noise (51% of resamples) |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.31 | 0.25 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 1.00 | 0.71 | 0.00 | ok, short of aim |
| ground given up share | 0.41 | 0.34 | 0.00 | worse, within noise (61% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.56 | -1.52 | - | ok |
| army share (neg) | 0.58 | 0.57 | - | ok |
| share of the game stalled on energy | 0.43 | 0.43 | - | ok |
| share of the game stalled on metal | 0.12 | 0.09 | - | ok |
| -log income at 20 | -5.14 | -4.99 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.03 | 0.00 | ok |
| air idle late, longest min | 19.82 | 17.34 | - | worse, within noise (59% of resamples) |
| heaviest units standing idle, longest min | 1.48 | 2.66 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.59 | 0.66 | - | ok |
| long-range cannons after the first (neg) | -0.81 | -0.95 | - | ok |
| large sites open, seconds of income | 48.45 | 48.96 | - | ok |
| extractor share, team game, min 8-20 (neg) | 0.50 | 0.49 | - | ok |
| their basic towers killed /10min (neg) | -5.34 | -7.95 | - | FAIL (worse than release, 95% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (5)** over 8 games (32 of our seats, 32 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## Order churn, blind bed against this one

`python tools/armynet/order_churn.py <s1> <s2> --seats 0,1,2,3` (side a; swap games with seats 4-7 agree). Held units,
replacing move/fight/attack orders; medians; flips per unit-hour.

| arm | bed | group | orders | gap s | reach | turn deg | speed | flips/u-h |
|---|---|---|---|---|---|---|---|---|
| rel | blind | all | 46,241 | 1.67 | 370 | 38 | 17.7 | 9.1 |
| rel | blind | top tier | 4,596 | 1.00 | 196 | 31 | 7.6 | 16.8 |
| rel | fixed | all | 28,269 | 1.00 | 697 | 18 | 30.0 | 7.2 |
| rel | fixed | top tier | 5,582 | 0.67 | 740 | 13 | 22.6 | 12.5 |
| B | blind | all | 18,811 | 2.33 | 898 | 31 | 31.9 | 7.8 |
| B | blind | top tier | 2,593 | 2.00 | 974 | 26 | 32.1 | 14.0 |
| B | fixed | all | 17,953 | 7.33 | 1,220 | 32 | 31.8 | 1.1 |
| B | fixed | top tier | 4,511 | 7.33 | 1,434 | 33 | 28.1 | 1.4 |

Per seat, all counted units, flips/u-h (gap s):

| arm | bed | t0 (authority seat) | t1 | t2 | t3 |
|---|---|---|---|---|---|
| rel | blind | 6.2 (2.00) | 7.4 (2.00) | 10.7 (1.67) | 13.3 (1.67) |
| rel | fixed | 13.9 (0.67) | 6.8 (1.33) | 8.1 (0.67) | 6.0 (1.00) |
| B | blind | 0.9 (8.00) | 11.4 (2.00) | 4.8 (3.67) | 7.3 (2.00) |
| B | fixed | 0.6 (8.00) | 1.2 (8.00) | 1.1 (6.33) | 1.2 (7.00) |

Per-arm contract, ours against v0.5.23 in the same games (blind -> fixed): rel FAIL 5 -> 10, lost per killed 2.89 ->
2.99, heaviest idle 1.83 -> 1.03 min; B FAIL 9 -> 4, lost per killed 6.00 -> 1.78, ground given up 0.47 -> 0.37,
heaviest idle 1.19 -> 2.04 min. Per-arm tables: `runtime/armynet/t3{bed,fix}-contract-{rel,B}.md`.

seat_check (60 s, every seat): 0 FAIL in 8 games, share of own mobile units with a command 0.67-0.88 per game.
