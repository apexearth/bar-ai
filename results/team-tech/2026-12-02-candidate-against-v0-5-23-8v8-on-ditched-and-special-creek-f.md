<!-- meta {"date": "2026-12-02", "topic": "team-tech", "title": "Candidate against v0.5.23, 8v8 on Ditched and Special Creek, four games", "games": 4, "W": 0, "L": 0, "w": 1, "l": 3, "inc20": 1.05, "verdict": "The lab moved, the army did not. Own lab before minute 8 on 0.41 of seats against 1.00, lab start 8.7 against 4.6 minutes. No winner in any game. Army at minutes 8-12 is level or lower than the release side in three games of four, lost per killed 3.13 against 1.57, and by minute 20 the release side holds more army and far more defence. The metal not spent on labs went to economy and build power, not to army."} -->
# Candidate against v0.5.23, 8v8 on Ditched and Special Creek, four games

- **Date:** 2026-12-02
- **Topic:** team-tech
- **Purpose:** Whether seats that leave the advanced lab to the team seat hold more army and press harder: 8v8, his lobby options, +60, 30 minutes, both seatings on each map.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 1, behind 3; income at 20 min x1.05 ours/theirs
- **Verdict:** The lab moved, the army did not. Own lab before minute 8 on 0.41 of seats against 1.00, lab start 8.7 against 4.6 minutes. No winner in any game. Army at minutes 8-12 is level or lower than the release side in three games of four, lost per killed 3.13 against 1.57, and by minute 20 the release side holds more army and far more defence. The metal not spent on labs went to economy and build power, not to army.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (4 games); Apexrel520-lane-rel520 = `ea68e61340+ae0e8fbf061d` (4 games)
- **Maps:** Ditched_V1, Special Creek 1.0
- **Sides:** Armada/Cortex, Cortex/Armada; **bonus:** [60, 60]; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.23 --per-side 8 --map Ditched_V1 --minutes 30 --seed 2 --speed 20 --handicap 60,60 --sides Armada,Cortex --ai-option armynet=0 --ai-option-b armynet=0 --out matches/cand-8v8-ditched-new-vs-0523 --modoption experimentalextraunits=1 --modoption scavunitsforplayers=1 --modoption assistdronesenabled=enabled --modoption assistdronescount=3 --modoption assistdronesair=1 --modoption commanderbuildersenabled=enabled --modoption commanderbuildersbuildpower=400 --modoption commanderbuildersrange=1000 --modoption quick_start=enabled --modoption override_quick_start_budget=1200 --modoption override_quick_start_range=600 --modoption multiplier_resourceincome=1.2`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Ditched_V1 | Armada/Cortex | 2 | 0 | l | 30.0 | x1.35 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `matches/cand-8v8-ditched-new-vs-0523` |
| 1 | Ditched_V1 | Cortex/Armada | 2 | 1 | w | 30.0 | x1.27 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `matches/cand-8v8-ditched-0523-vs-new` |
| 2 | Special Creek 1.0 | Armada/Cortex | 2 | 0 | l | 30.0 | x0.88 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `matches/cand-8v8-special-new-vs-0523` |
| 3 | Special Creek 1.0 | Cortex/Armada | 2 | 1 | l | 30.0 | x0.81 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `matches/cand-8v8-special-0523-vs-new` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.97 | 4.95 | - | ok |
| t2->4th moho (min) | 16.90 | 19.09 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.55 | 0.56 | 0.00 | ok, short of aim |
| adv plant frame x | 1.39 | 1.22 | 1.50 | ok |
| near-done /10k built | 0.34 | 0.23 | 0.00 | worse, within noise (61% of resamples) |
| t2 cons given early | 4.97 | 2.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 3.94 | 4.34 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.56 | 0.19 | 0.00 | ok, short of aim |
| base lost /covered min | 185.00 | 8.55 | 0.00 | ok, short of aim |
| oldest plant order min | 1.95 | 2.52 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.19 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.11 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.19 | 1.91 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 4.37 | 1.74 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.88 | -10.46 | - | ok |
| their army / ours, 8-12 min | 1.23 | 0.90 | - | worse, within noise (68% of resamples) |
| lost per killed | 3.13 | 1.57 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.09 | -0.08 | - | ok |
| bare-hands minutes | 0.12 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -6.50 | -6.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.56 | 0.57 | - | ok |
| army joins fights late | 0.22 | 0.22 | - | ok |
| buildings killed with the commander away | 0.88 | 0.93 | - | ok |
| buildings killed unanswered | 0.21 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.23 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.07 | - | ok |
| minutes without a land lab | 0.13 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -2862.50 | -1212.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.72 | -4.63 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.28 | 0.15 | 0.00 | worse, within noise (75% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.37 | 0.36 | 0.00 | ok, short of aim |
| runs turned back | 0.11 | 0.15 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.03 | 0.21 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 3.92 | 1.82 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.22 | 0.13 | 0.00 | worse, within noise (76% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.71 | -1.86 | - | worse, within noise (63% of resamples) |
| army share (neg) | 0.47 | 0.49 | - | ok |
| share of the game stalled on energy | 0.28 | 0.36 | - | ok |
| share of the game stalled on metal | 0.11 | 0.13 | - | ok |
| -log income at 20 | -5.04 | -5.16 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.03 | 0.00 | ok |
| own advanced lab before min 8, team game | 0.41 | 1.00 | - | ok |
| long-range cannons after the first (neg) | 0.00 | -1.00 | - | FAIL (worse than release, 97% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (6)** over 4 games (32 of our seats, 32 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
