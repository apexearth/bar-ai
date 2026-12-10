<!-- meta {"date": "2026-12-04", "topic": "threat-setting", "title": "v0.5.24 rc8 (4M army model by default) against v0.5.23, 12 games", "games": 12, "W": 2, "L": 8, "w": 1, "l": 1, "inc20": 0.91, "verdict": "rc8 lost 2-8 with 2 draws (games won or ahead 0.25 vs 0.50); contract FAIL on 10 checks, not recorded. Worse than v0.5.23 on lost per killed (2.68 vs 0.93), ground given up (0.46 vs 0.26), raider repeat kills, metal and energy stalls. By seating: model at team 0 2-4, at team 1 0-4-2. Not releasable on this batch."} -->
# v0.5.24 rc8 (4M army model by default) against v0.5.23, 12 games

- **Date:** 2026-12-04
- **Topic:** threat-setting
- **Purpose:** The stamped record batch for the release candidate with 4M as the default army: rc8 tree c800c56d, rc5 DLL a18a57e2, release package rc8, no armynet option set so the default plays; stock Comet Catcher 1v1, +50 both, seeds 1-6 both seatings, odd Armada even Cortex, against Apex v0.5.23 as played (rules army). BARAI_ABSENT=1. Contract run with --us lane- --them v0.5.23 --record --tree v0.5.24.
- **Result:** 12 games: won 2, lost 8, timeouts ahead 1, behind 1; income at 20 min x0.91 ours/theirs
- **Verdict:** rc8 lost 2-8 with 2 draws (games won or ahead 0.25 vs 0.50); contract FAIL on 10 checks, not recorded. Worse than v0.5.23 on lost per killed (2.68 vs 0.93), ground given up (0.46 vs 0.26), raider repeat kills, metal and energy stalls. By seating: model at team 0 2-4, at team 1 0-4-2. Not releasable on this batch.
- **Ours:** Apexarmynet-lane-armynet, Apexblitz2-lane-blitz2, Apexgym3-lane-gym3, Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (12 games); Apexarmynet-lane-armynet = `ea68e61340+16d4b11d03d0` (3 games); Apexblitz2-lane-blitz2 = `ea68e61340+16d4b11d03d0` (3 games); Apexgym3-lane-gym3 = `ea68e61340+16d4b11d03d0` (3 games); Apexhist-lane-hist = `ea68e61340+16d4b11d03d0` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --per-side 1 --map Comet Catcher Remake 1.8 --minutes 40 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --out matches/rec8-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 32.95 | x0.69 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s1` |
| 1 | Comet Catcher Remake 1.8 | Armada | 1 | 1 | L | 29.87 | x1.28 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s1swap` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | W | 37.45 | x1.01 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s2` |
| 3 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | L | 28.53 | x1.14 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s2swap` |
| 4 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | W | 37.53 | x1.18 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s3` |
| 5 | Comet Catcher Remake 1.8 | Armada | 3 | 1 | w | 40.0 | x2.04 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s3swap` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | L | 20.58 | x0.24 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s4` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | L | 36.99 | x0.68 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s4swap` |
| 8 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | L | 33.9 | x1.07 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s5` |
| 9 | Comet Catcher Remake 1.8 | Armada | 5 | 1 | L | 25.19 | x0.41 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s5swap` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 6 | 0 | L | 34.89 | x1.29 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s6` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 6 | 1 | l | 40.0 | x1.47 | d3bfae73d3+48ed861f3b3c, ea68e61340+16d4b11d03d0 | `matches/rec8-s6swap` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.74 | 2.65 | - | ok |
| t2->4th moho (min) | 4.95 | 6.22 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.46 | 0.30 | 0.00 | worse, within noise (65% of resamples) |
| adv plant frame x | 1.78 | 3.03 | 1.50 | ok, short of aim |
| near-done /10k built | 0.32 | 0.34 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.58 | 1.67 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.33 | 0.33 | 0.00 | ok, short of aim |
| base lost /covered min | 172.50 | 142.03 | 0.00 | ok, short of aim |
| oldest plant order min | 3.01 | 2.79 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.62 | 0.54 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.92 | 0.75 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 21.98 | 9.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -15.20 | -21.74 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.74 | 0.61 | - | ok |
| lost per killed | 2.68 | 0.93 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.23 | -0.12 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.48 | 0.28 | - | FAIL (worse than release, 92% of resamples) |
| army joins fights late | 0.31 | 0.27 | - | ok |
| buildings killed with the commander away | 0.83 | 0.83 | - | ok |
| buildings killed unanswered | 0.14 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1070.00 | -1480.00 | - | worse, within noise (59% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.26 | -10.17 | - | worse, within noise (76% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.36 | 0.16 | 0.00 | FAIL (worse than release, 95% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.51 | 0.38 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.17 | 0.08 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 2.87 | 1.90 | 0.00 | ok, short of aim |
| ground given up share | 0.46 | 0.26 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.54 | -1.92 | - | worse, within noise (89% of resamples) |
| army share (neg) | 0.46 | 0.46 | - | ok |
| share of the game stalled on energy | 0.59 | 0.45 | - | FAIL (worse than release, 93% of resamples) |
| share of the game stalled on metal | 0.19 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -5.26 | -5.35 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 5.94 | 6.40 | - | ok |
| heaviest units standing idle, longest min | 2.21 | 1.53 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | - | 0.00 | - | n/a |
| large sites open, seconds of income | 41.22 | 42.97 | - | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.80 | -13.66 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.18 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (10)** over 12 games (12 of our seats, 12 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
