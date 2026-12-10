<!-- meta {"date": "2026-12-02", "topic": "release-gate", "title": "Candidate without the pad pricing against v0.5.23 and BARb hard: 28 1v1 games", "games": 28, "W": 12, "L": 13, "w": 1, "l": 2, "inc20": 1.06, "verdict": "Not a release. Head-to-head 4-8 here, 10-13-1 with the earlier 12; BARb hard 4-4, the same as v0.5.23's 4-4; water 4-1 with 3 undecided. Nothing here shows the candidate above v0.5.23."} -->
# Candidate without the pad pricing against v0.5.23 and BARb hard: 28 1v1 games

- **Date:** 2026-12-02
- **Topic:** release-gate
- **Purpose:** The staged candidate (v0.5.23 script plus team tech, the lab ask, water and standout pricing, the cost-derived extractor crew; no pad pricing) on the gate maps: 12 more head-to-head games on Comet Catcher and Red Comet, 8 against BARb hard, 8 on two water maps, all +50, 40 minutes, speed 20.
- **Result:** 28 games: won 12, lost 13, timeouts ahead 1, behind 2; income at 20 min x1.06 ours/theirs
- **Verdict:** Not a release. Head-to-head 4-8 here, 10-13-1 with the earlier 12; BARb hard 4-4, the same as v0.5.23's 4-4; water 4-1 with 3 undecided. Nothing here shows the candidate above v0.5.23.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23, BARb-stable-hard
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (20 games); Apexrel520-lane-rel520 = `ea68e61340+ae0e8fbf061d` (28 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Shallow Straits v1.0.1, Tundra Continents v2.3.1
- **Sides:** Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** tournaments\20261202-061419-cand-water-h2h, tournaments\20261202-063320-cand-barb, tournaments\20261202-064345-cand-h2h-more
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.23 --map Comet Catcher Remake 1.8 --minutes 40 --seed 841349208 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261202-064345-cand-h2h-more\matches\t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-19328 --per-side 1 --replay --boxes lr --handicap 50 --sides Cortex,Cortex --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 841349208 | 0 | L | 8.01 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 1 | Red Comet Remake 1.8 | Cortex | 841350208 | 0 | L | 38.04 | x0.97 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t001-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 841349208 | 1 | L | 29.99 | x1.15 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t002-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 3 | Red Comet Remake 1.8 | Cortex | 841350208 | 1 | L | 11.81 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Cortex | 841349209 | 0 | W | 25.43 | x1.73 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 5 | Red Comet Remake 1.8 | Cortex | 841350209 | 0 | W | 23.48 | x2.13 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t005-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 841349209 | 1 | L | 32.3 | x2.73 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t006-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 7 | Red Comet Remake 1.8 | Cortex | 841350209 | 1 | L | 29.06 | x0.36 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t007-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 841349210 | 0 | L | 33.75 | x0.58 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t008-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 9 | Red Comet Remake 1.8 | Cortex | 841350210 | 0 | W | 32.31 | x1.82 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t009-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 841349210 | 1 | W | 33.1 | x1.65 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t010-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 11 | Red Comet Remake 1.8 | Cortex | 841350210 | 1 | L | 24.72 | x0.11 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-064345-cand-h2h-more/matches/t011-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 12 | Comet Catcher Remake 1.8 | Cortex | 790064120 | 0 | L | 18.23 | - | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-063320-cand-barb/matches/t000-Apexrel520_lane-rel520_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 13 | Red Comet Remake 1.8 | Cortex | 790065120 | 0 | W | 29.67 | x2.04 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-063320-cand-barb/matches/t001-Apexrel520_lane-rel520_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 14 | Comet Catcher Remake 1.8 | Cortex | 790064120 | 1 | L | 28.6 | x0.02 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-063320-cand-barb/matches/t002-BARb_stable_hard_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 15 | Red Comet Remake 1.8 | Cortex | 790065120 | 1 | W | 38.9 | x1.78 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-063320-cand-barb/matches/t003-BARb_stable_hard_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 16 | Comet Catcher Remake 1.8 | Cortex | 790064121 | 0 | W | 21.85 | x2.79 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-063320-cand-barb/matches/t004-Apexrel520_lane-rel520_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 17 | Red Comet Remake 1.8 | Cortex | 790065121 | 0 | L | 30.15 | x0.64 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-063320-cand-barb/matches/t005-Apexrel520_lane-rel520_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 18 | Comet Catcher Remake 1.8 | Cortex | 790064121 | 1 | W | 20.22 | x1.64 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-063320-cand-barb/matches/t006-BARb_stable_hard_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 19 | Red Comet Remake 1.8 | Cortex | 790065121 | 1 | L | 33.7 | x0.37 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-063320-cand-barb/matches/t007-BARb_stable_hard_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 20 | Tundra Continents v2.3.1 | Cortex | 1057455425 | 0 | W | 22.95 | x9.22 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-061419-cand-water-h2h/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Tundra_Continents` |
| 21 | Shallow Straits v1.0.1 | Cortex | 1057456425 | 0 | L | 39.38 | x0.27 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-061419-cand-water-h2h/matches/t001-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Shallow_Straits` |
| 22 | Tundra Continents v2.3.1 | Cortex | 1057455425 | 1 | W | 31.89 | x2.30 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-061419-cand-water-h2h/matches/t002-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Tundra_Continents` |
| 23 | Shallow Straits v1.0.1 | Cortex | 1057456425 | 1 | l | 40.0 | x0.89 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-061419-cand-water-h2h/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Shallow_Straits` |
| 24 | Tundra Continents v2.3.1 | Cortex | 1057455426 | 0 | w | 40.0 | x1.95 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-061419-cand-water-h2h/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Tundra_Continents` |
| 25 | Shallow Straits v1.0.1 | Cortex | 1057456426 | 0 | W | 39.4 | x2.36 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-061419-cand-water-h2h/matches/t005-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Shallow_Straits` |
| 26 | Tundra Continents v2.3.1 | Cortex | 1057455426 | 1 | W | 29.75 | x3.19 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-061419-cand-water-h2h/matches/t006-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Tundra_Continents` |
| 27 | Shallow Straits v1.0.1 | Cortex | 1057456426 | 1 | l | 40.0 | x0.73 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-061419-cand-water-h2h/matches/t007-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Shallow_Straits` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.75 | 3.20 | - | ok |
| t2->4th moho (min) | 7.17 | 7.15 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.39 | 0.46 | 0.00 | ok, short of aim |
| adv plant frame x | 1.81 | 1.96 | 1.50 | ok, short of aim |
| near-done /10k built | 0.17 | 0.10 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 1.54 | 1.00 | 0.00 | worse, within noise (57% of resamples) |
| lone t2 con minutes | 0.75 | 0.08 | 0.00 | ok, short of aim |
| base lost /covered min | 64.51 | 16.67 | 0.00 | ok, short of aim |
| oldest plant order min | 3.42 | 2.81 | - | ok |
| no t2 by minute 20 | 0.04 | 0.08 | - | ok |
| frozen minutes | 0.71 | 0.14 | 0.00 | ok, short of aim |
| com minutes on their half | 1.59 | 1.50 | - | ok |
| com lost on their half | 0.04 | 0.00 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.18 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 13.06 | 10.47 | 0.00 | worse, within noise (86% of resamples) |
| their mex killed /10min (neg) | -10.57 | -12.04 | - | ok |
| their army / ours, 8-12 min | 2.11 | 1.03 | - | FAIL (worse than release, 94% of resamples) |
| lost per killed | 1.62 | 1.01 | - | worse, within noise (71% of resamples) |
| reclaimed / killed (neg) | -0.20 | -0.09 | - | ok |
| bare-hands minutes | 1.29 | 0.50 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -5.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.33 | 0.32 | - | ok |
| army joins fights late | 0.26 | 0.26 | - | ok |
| buildings killed with the commander away | 0.72 | 0.74 | - | ok |
| buildings killed unanswered | 0.17 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.17 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.18 | 0.21 | - | ok |
| minutes without a land lab | 1.17 | 1.26 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -770.00 | -1680.00 | - | FAIL (worse than release, 97% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.27 | -9.80 | - | worse, within noise (86% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.25 | 0.25 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.07 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.76 | 0.26 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.43 | 0.48 | 0.00 | ok, short of aim |
| runs turned back | 0.22 | 0.14 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.05 | 0.00 | ok |
| army stuck /10min/1k army | 3.04 | 2.12 | 0.00 | ok, short of aim |
| ground given up share | 0.34 | 0.38 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.58 | -1.66 | - | ok |
| army share (neg) | 0.41 | 0.36 | - | ok |
| share of the game stalled on energy | 0.47 | 0.47 | - | ok |
| share of the game stalled on metal | 0.21 | 0.21 | - | ok |
| -log income at 20 | -5.13 | -4.72 | - | ok |
| water-only weapons share against a fleet (neg) | 0.04 | 0.02 | - | ok |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | -0.20 | -1.67 | - | FAIL (worse than release, 98% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.46 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (4)** over 28 games (28 of our seats, 28 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
