<!-- meta {"date": "2026-12-02", "topic": "threat-setting", "title": "Threat multiplier attack 0.25-0.3, two 8v8 on Ditched against v0.5.23", "games": 2, "W": 0, "L": 0, "w": 0, "l": 2, "inc20": 1.21, "verdict": "No winner in either game at 30 minutes. Extractor share 0.49 v 0.49 and 0.48 v 0.51; lost per killed 2.34 v 1.60 and 3.63 v 1.53; their basic towers killed per 10 min per seat 3.2 v 5.3 and 2.8 v 4.9. In a mirror the setting takes more fights and loses more in them. Kept on his decision of 12-02 (judged against humans, not this mirror)."} -->
# Threat multiplier attack 0.25-0.3, two 8v8 on Ditched against v0.5.23

- **Date:** 2026-12-02
- **Topic:** threat-setting
- **Purpose:** Whether the low threat setting holds more ground and kills more basic towers in an 8v8 at his lobby settings (+60, seed 4, sides swapped).
- **Result:** 2 games: won 0, lost 0, timeouts ahead 0, behind 2; income at 20 min x1.21 ours/theirs
- **Verdict:** No winner in either game at 30 minutes. Extractor share 0.49 v 0.49 and 0.48 v 0.51; lost per killed 2.34 v 1.60 and 3.63 v 1.53; their basic towers killed per 10 min per seat 3.2 v 5.3 and 2.8 v 4.9. In a mirror the setting takes more fights and loses more in them. Kept on his decision of 12-02 (judged against humans, not this mirror).
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (2 games); Apexrel520-lane-rel520 = `ea68e61340+ae0e8fbf061d` (2 games)
- **Maps:** Ditched_V1
- **Sides:** Armada/Cortex, Cortex/Armada; **bonus:** [60, 60]; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.23 --per-side 8 --map Ditched_V1 --minutes 30 --seed 4 --speed 20 --handicap 60,60 --sides Armada,Cortex --ai-option armynet=0 --ai-option-b armynet=0 --out matches/thr-low-8v8-ditched-new-vs-0523 --modoption experimentalextraunits=1 --modoption scavunitsforplayers=1 --modoption assistdronesenabled=enabled --modoption assistdronescount=3 --modoption assistdronesair=1 --modoption commanderbuildersenabled=enabled --modoption commanderbuildersbuildpower=400 --modoption commanderbuildersrange=1000 --modoption quick_start=enabled --modoption override_quick_start_budget=1200 --modoption override_quick_start_range=600 --modoption multiplier_resourceincome=1.2`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Ditched_V1 | Armada/Cortex | 4 | 0 | l | 30.0 | x1.84 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `matches/thr-low-8v8-ditched-new-vs-0523` |
| 1 | Ditched_V1 | Cortex/Armada | 4 | 1 | l | 30.0 | x0.79 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `matches/thr-low-8v8-ditched-0523-vs-new` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.43 | 4.19 | - | ok |
| t2->4th moho (min) | 21.01 | 18.21 | 3.00 | worse, within noise (76% of resamples) |
| lab-job leaves/job | 0.71 | 0.66 | 0.00 | ok, short of aim |
| adv plant frame x | 0.88 | 0.96 | 1.50 | ok |
| near-done /10k built | 0.34 | 0.24 | 0.00 | ok, short of aim |
| t2 cons given early | 0.81 | 1.56 | 0.00 | ok, short of aim |
| supers before 4 moho | 5.00 | 4.69 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.00 | 0.25 | 0.00 | ok |
| base lost /covered min | 46.67 | 82.50 | 0.00 | ok, short of aim |
| oldest plant order min | 2.29 | 2.51 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.03 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.69 | 0.00 | ok |
| raider repeat kills /10min | 1.55 | 2.14 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.19 | -10.31 | - | ok |
| their army / ours, 8-12 min | 1.24 | 1.44 | - | ok |
| lost per killed | 2.50 | 1.53 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.07 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (76% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.52 | 0.63 | - | ok |
| army joins fights late | 0.27 | 0.26 | - | ok |
| buildings killed with the commander away | 0.91 | 0.97 | - | ok |
| buildings killed unanswered | 0.12 | 0.04 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.07 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1065.00 | -1095.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -4.16 | -4.65 | - | ok |
| own extractors reclaimed | 0.00 | 0.06 | 0.00 | ok |
| defence under half its target while buildings die | 0.24 | 0.16 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.05 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.65 | 0.46 | 0.00 | worse, within noise (75% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 3.84 | 2.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.09 | 0.06 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.74 | -1.66 | - | ok |
| army share (neg) | 0.37 | 0.46 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.32 | 0.40 | - | ok |
| share of the game stalled on metal | 0.15 | 0.14 | - | ok |
| -log income at 20 | -4.90 | -4.87 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| own advanced lab before min 8, team game | 1.00 | 1.00 | - | ok |
| long-range cannons after the first (neg) | -0.20 | -0.67 | - | ok |
| large sites open, seconds of income | 43.89 | 46.92 | - | ok |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.50 | - | ok |
| their basic towers killed /10min (neg) | -3.01 | -5.10 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (5)** over 2 games (16 of our seats, 16 release seats); 15 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
