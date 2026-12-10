<!-- meta {"date": "2026-12-02", "topic": "threat-setting", "title": "Threat multiplier attack 0.25-0.3 against v0.5.23: 12 games", "games": 12, "W": 10, "L": 2, "w": 0, "l": 0, "inc20": 1.5, "verdict": "10-2. First arm of the day above v0.5.23; replication on two maps, BARb hard and 8v8 follows before it counts."} -->
# Threat multiplier attack 0.25-0.3 against v0.5.23: 12 games

- **Date:** 2026-12-02
- **Topic:** threat-setting
- **Purpose:** v0.5.23 with quota.thr_mod attack 0.25-0.3, defence 0.3-0.5, mobile 1.0, static 1.0. Comet Catcher, +50, 40 minutes, speed 20, 6 Armada and 6 Cortex, rules army.
- **Result:** 12 games: won 10, lost 2, timeouts ahead 0, behind 0; income at 20 min x1.50 ours/theirs
- **Verdict:** 10-2. First arm of the day above v0.5.23; replication on two maps, BARb hard and 8v8 follows before it counts.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (12 games); Apexrel520-lane-rel520 = `ea68e61340+ae0e8fbf061d` (12 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** tournaments\20261202-104956-thr-low-arm, tournaments\20261202-105641-thr-low-cor
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.23 --map Comet Catcher Remake 1.8 --minutes 40 --seed 722116613 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261202-104956-thr-low-arm\matches\t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-30400 --per-side 1 --replay --boxes lr --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 722116613 | 0 | W | 18.33 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-104956-thr-low-arm/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 1 | Comet Catcher Remake 1.8 | Armada | 722116613 | 1 | L | 13.05 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-104956-thr-low-arm/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Armada | 722116614 | 0 | W | 9.35 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-104956-thr-low-arm/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 3 | Comet Catcher Remake 1.8 | Armada | 722116614 | 1 | L | 13.18 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-104956-thr-low-arm/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Armada | 722116615 | 0 | W | 31.29 | x1.31 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-104956-thr-low-arm/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Armada | 722116615 | 1 | W | 16.71 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-104956-thr-low-arm/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 998840281 | 0 | W | 27.66 | x0.89 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-105641-thr-low-cor/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 998840281 | 1 | W | 32.96 | x1.08 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-105641-thr-low-cor/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 998840282 | 0 | W | 13.16 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-105641-thr-low-cor/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 998840282 | 1 | W | 22.2 | x3.21 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-105641-thr-low-cor/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 998840283 | 0 | W | 26.7 | x1.88 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-105641-thr-low-cor/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 998840283 | 1 | W | 11.85 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-105641-thr-low-cor/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.60 | 2.64 | - | ok |
| t2->4th moho (min) | 5.77 | 5.53 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.26 | 0.31 | 0.00 | ok, short of aim |
| adv plant frame x | 2.39 | 3.95 | 1.50 | ok, short of aim |
| near-done /10k built | 0.62 | 0.47 | 0.00 | worse, within noise (57% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 2.38 | 1.86 | 0.00 | worse, within noise (48% of resamples) |
| lone t2 con minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 10.00 | 1816.33 | 0.00 | ok, short of aim |
| oldest plant order min | 1.72 | 1.70 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.50 | 0.00 | ok |
| com minutes on their half | 2.21 | 1.46 | - | worse, within noise (70% of resamples) |
| com lost on their half | 0.08 | 0.25 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.25 | 0.50 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 7.40 | 11.28 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -15.09 | -11.18 | - | ok |
| their army / ours, 8-12 min | 4.27 | 4.05 | - | ok |
| lost per killed | 0.86 | 2.30 | - | ok |
| reclaimed / killed (neg) | -0.13 | -0.12 | - | ok |
| bare-hands minutes | 0.00 | 0.67 | 0.00 | ok |
| mex done by 3 min (neg) | -6.00 | -5.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.27 | 0.35 | - | ok |
| army joins fights late | 0.32 | 0.31 | - | ok |
| buildings killed with the commander away | 0.77 | 0.76 | - | ok |
| buildings killed unanswered | 0.13 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.07 | 0.00 | ok, short of aim |
| army off the line | 0.12 | 0.15 | - | ok |
| minutes without a land lab | 0.24 | 0.08 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -815.00 | -850.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.68 | -10.79 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.12 | 0.16 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.25 | 0.04 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.65 | 0.00 | n/a |
| runs turned back | 0.10 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 6.45 | 11.92 | 0.00 | ok, short of aim |
| ground given up share | 0.16 | 0.28 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.53 | -1.64 | - | worse, within noise (52% of resamples) |
| army share (neg) | 0.40 | 0.42 | - | ok |
| share of the game stalled on energy | 0.39 | 0.42 | - | ok |
| share of the game stalled on metal | 0.08 | 0.04 | - | ok |
| -log income at 20 | -5.44 | -5.06 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | -1.00 | 0.00 | - | ok |
| large sites open, seconds of income | 38.28 | 22.44 | - | worse, within noise (87% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -10.80 | -3.55 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (1)** over 6 games (12 of our seats, 12 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
