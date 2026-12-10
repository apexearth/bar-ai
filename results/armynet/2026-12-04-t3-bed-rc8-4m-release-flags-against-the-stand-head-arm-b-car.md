<!-- meta {"date": "2026-12-04", "topic": "armynet", "title": "T3 bed: rc8 4M release flags against the stand head (arm B), Carrot 4v4 against v0.5.23", "games": 8, "W": 1, "L": 6, "w": 0, "l": 1, "inc20": 0.93, "verdict": "Both arms lose to v0.5.23 (rel 1-3, B 0-3-1). B's held T3 units move (achieved 32 vs 7.6 elmo/s, order gap 2.0 vs 1.0 s, reach 974 vs 196) but trade worse (lost per killed 6.00 vs 2.89) and give up more ground (0.47 vs 0.45; FAIL vs release in B only). The two-cell flip is not removed: top tier 14.0 vs 16.8 per held unit-hour (side a seats). Heavy idle is short under both (1.2 vs 1.8 min). One helper-log rerun (t3why-B-s1b) traced every flip leg to the force's own act-draw at consecutive decisions; the stand-read rerun is next."} -->
# T3 bed: rc8 4M release flags against the stand head (arm B), Carrot 4v4 against v0.5.23

- **Date:** 2026-12-04
- **Topic:** armynet
- **Purpose:** Fable 12-04: a long team-game bed where T3 appears, to see whether the stand head (keep / adjust / new, no force-idle) removes the two-cell order alternation of heavy units, against the release flags; same model (4M), Carrot Mountains 4v4, +50 both, 55 min, seeds 1-2 both seatings, order trace on
- **Result:** 8 games: won 1, lost 6, timeouts ahead 0, behind 1; income at 20 min x0.93 ours/theirs
- **Verdict:** Both arms lose to v0.5.23 (rel 1-3, B 0-3-1). B's held T3 units move (achieved 32 vs 7.6 elmo/s, order gap 2.0 vs 1.0 s, reach 974 vs 196) but trade worse (lost per killed 6.00 vs 2.89) and give up more ground (0.47 vs 0.45; FAIL vs release in B only). The two-cell flip is not removed: top tier 14.0 vs 16.8 per held unit-hour (side a seats). Heavy idle is short under both (1.2 vs 1.8 min). One helper-log rerun (t3why-B-s1b) traced every flip leg to the force's own act-draw at consecutive decisions; the stand-read rerun is next.
- **Ours:** Apexgym3-lane-gym3, Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (8 games); Apexgym3-lane-gym3 = `ea68e61340+16d4b11d03d0` (4 games); Apexhist-lane-hist = `ea68e61340+16d4b11d03d0` (4 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 55 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --per-side 4 --map Carrot Mountains v2.0 --minutes 55 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --modoption apex_order_trace=1 --out matches/t3bed-rel-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 1 | 0 | L | 46.67 | x1.35 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/t3bed-rel-s1` |
| 1 | Carrot Mountains v2.0 | Armada | 1 | 1 | L | 49.42 | x0.75 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/t3bed-rel-s1swap` |
| 2 | Carrot Mountains v2.0 | Cortex | 2 | 0 | W | 45.2 | x1.31 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/t3bed-rel-s2` |
| 3 | Carrot Mountains v2.0 | Cortex | 2 | 1 | L | 47.02 | x0.86 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/t3bed-rel-s2swap` |
| 4 | Carrot Mountains v2.0 | Armada | 1 | 0 | L | 49.7 | x1.07 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/t3bed-B-s1` |
| 5 | Carrot Mountains v2.0 | Armada | 1 | 1 | L | 34.58 | x0.71 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/t3bed-B-s1swap` |
| 6 | Carrot Mountains v2.0 | Cortex | 2 | 0 | l | 55.0 | x0.74 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/t3bed-B-s2` |
| 7 | Carrot Mountains v2.0 | Cortex | 2 | 1 | L | 36.86 | x0.84 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/t3bed-B-s2swap` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.74 | 2.90 | - | ok |
| t2->4th moho (min) | 5.92 | 6.01 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.52 | 0.36 | 0.00 | worse, within noise (78% of resamples) |
| adv plant frame x | 2.71 | 2.21 | 1.50 | ok, short of aim |
| near-done /10k built | 0.25 | 0.26 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 1.81 | 2.97 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.19 | 0.19 | 0.00 | ok, short of aim |
| base lost /covered min | 112.22 | 42.98 | 0.00 | ok, short of aim |
| oldest plant order min | 4.30 | 4.28 | - | ok |
| no t2 by minute 20 | 0.03 | 0.09 | - | ok |
| frozen minutes | 2.75 | 0.25 | 0.00 | FAIL (worse than release, 95% of resamples) |
| com minutes on their half | 2.66 | 1.48 | - | worse, within noise (77% of resamples) |
| com lost on their half | 0.00 | 0.03 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.22 | 0.09 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 13.15 | 4.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.13 | -11.38 | - | worse, within noise (82% of resamples) |
| their army / ours, 8-12 min | 0.57 | 0.50 | - | ok |
| lost per killed | 4.67 | 0.87 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.10 | - | ok |
| bare-hands minutes | 2.69 | 0.50 | 0.00 | worse, within noise (85% of resamples) |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.06 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.51 | 0.41 | - | worse, within noise (86% of resamples) |
| army joins fights late | 0.25 | 0.27 | - | ok |
| buildings killed with the commander away | 0.81 | 0.83 | - | ok |
| buildings killed unanswered | 0.21 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.19 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.17 | 0.22 | - | ok |
| minutes without a land lab | 0.65 | 0.53 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -642.50 | -930.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.55 | -9.63 | - | worse, within noise (80% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.28 | 0.14 | 0.00 | worse, within noise (83% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.24 | 0.16 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.39 | 0.43 | 0.00 | ok, short of aim |
| runs turned back | 0.12 | 0.10 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.12 | 0.31 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 2.31 | 1.41 | 0.00 | ok, short of aim |
| ground given up share | 0.46 | 0.23 | 0.00 | FAIL (worse than release, 97% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.51 | -1.51 | - | ok |
| army share (neg) | 0.52 | 0.53 | - | ok |
| share of the game stalled on energy | 0.45 | 0.39 | - | worse, within noise (79% of resamples) |
| share of the game stalled on metal | 0.13 | 0.11 | - | ok |
| -log income at 20 | -5.05 | -4.93 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.03 | 0.03 | 0.00 | ok, short of aim |
| air idle late, longest min | 17.43 | 12.30 | - | FAIL (worse than release, 98% of resamples) |
| heaviest units standing idle, longest min | 1.55 | 2.24 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.53 | 0.44 | - | ok |
| long-range cannons after the first (neg) | -0.53 | -0.76 | - | ok |
| large sites open, seconds of income | 48.92 | 48.85 | - | ok |
| extractor share, team game, min 8-20 (neg) | 0.50 | 0.49 | - | ok |
| their basic towers killed /10min (neg) | -3.86 | -8.60 | - | FAIL (worse than release, 99% of resamples) |
| largest unit type, share of army metal | 0.20 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (7)** over 8 games (32 of our seats, 32 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
