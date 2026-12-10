<!-- meta {"date": "2026-12-02", "topic": "release-gate", "title": "Gate attempt: development copy against v0.5.23 and BARb hard", "games": 20, "W": 8, "L": 10, "w": 2, "l": 0, "inc20": 0.98, "verdict": "Fails the gate. Head-to-head on Comet Catcher: 3 of 12 (Armada 2-4, Cortex 1-5); three of the nine losses are our commander dying to a turret near the middle at minutes 6.5-10, six are long games lost at home. Against BARb hard the development copy went 5-1 with 2 capped, v0.5.23 4-4. Not a release candidate; bisect by file follows."} -->
# Gate attempt: development copy against v0.5.23 and BARb hard

- **Date:** 2026-12-02
- **Topic:** release-gate
- **Purpose:** Does the development copy (water fix, standout threshold, team-lab change and the other uncommitted work) beat v0.5.23 head-to-head at +50, both factions, and how does each do against BARb hard
- **Result:** 20 games: won 8, lost 10, timeouts ahead 2, behind 0; income at 20 min x0.98 ours/theirs
- **Verdict:** Fails the gate. Head-to-head on Comet Catcher: 3 of 12 (Armada 2-4, Cortex 1-5); three of the nine losses are our commander dying to a turret near the middle at minutes 6.5-10, six are long games lost at home. Against BARb hard the development copy went 5-1 with 2 capped, v0.5.23 4-4. Not a release candidate; bisect by file follows.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23, BARb-stable-hard
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (12 games); Apexrel520-lane-rel520 = `ea68e61340+ae0e8fbf061d` (20 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** tournaments\20261202-021241-gate-h2h-arm, tournaments\20261202-021816-gate-h2h-cor, tournaments\20261202-022528-gate-new-barb
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.23 --map Comet Catcher Remake 1.8 --minutes 40 --seed 1367494 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261202-021241-gate-h2h-arm\matches\t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-29052 --per-side 1 --replay --boxes lr --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1367494 | 0 | L | 10.44 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021241-gate-h2h-arm/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 1 | Comet Catcher Remake 1.8 | Armada | 1367494 | 1 | L | 20.7 | x0.10 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021241-gate-h2h-arm/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Armada | 1367495 | 0 | W | 15.54 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021241-gate-h2h-arm/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 3 | Comet Catcher Remake 1.8 | Armada | 1367495 | 1 | L | 18.59 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021241-gate-h2h-arm/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1367496 | 0 | W | 5.32 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021241-gate-h2h-arm/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Armada | 1367496 | 1 | L | 19.02 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021241-gate-h2h-arm/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 626196733 | 0 | W | 7.75 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021816-gate-h2h-cor/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 626196733 | 1 | L | 30.31 | x0.46 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021816-gate-h2h-cor/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 626196734 | 0 | L | 6.57 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021816-gate-h2h-cor/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 626196734 | 1 | L | 18.99 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021816-gate-h2h-cor/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 626196735 | 0 | L | 8.19 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021816-gate-h2h-cor/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 626196735 | 1 | L | 31.11 | x0.67 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-021816-gate-h2h-cor/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 12 | Comet Catcher Remake 1.8 | Cortex | 551699219 | 0 | W | 22.71 | x2.18 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-022528-gate-new-barb/matches/t000-Apexrel520_lane-rel520_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 13 | Red Comet Remake 1.8 | Cortex | 551700219 | 0 | W | 24.72 | x7.52 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-022528-gate-new-barb/matches/t001-Apexrel520_lane-rel520_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 14 | Comet Catcher Remake 1.8 | Cortex | 551699219 | 1 | w | 40.0 | x0.69 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-022528-gate-new-barb/matches/t002-BARb_stable_hard_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 15 | Red Comet Remake 1.8 | Cortex | 551700219 | 1 | W | 33.98 | x3.68 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-022528-gate-new-barb/matches/t003-BARb_stable_hard_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 16 | Comet Catcher Remake 1.8 | Cortex | 551699220 | 0 | W | 17.13 | - | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-022528-gate-new-barb/matches/t004-Apexrel520_lane-rel520_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 17 | Red Comet Remake 1.8 | Cortex | 551700220 | 0 | W | 33.26 | x1.58 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-022528-gate-new-barb/matches/t005-Apexrel520_lane-rel520_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 18 | Comet Catcher Remake 1.8 | Cortex | 551699220 | 1 | L | 28.88 | x0.40 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-022528-gate-new-barb/matches/t006-BARb_stable_hard_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 19 | Red Comet Remake 1.8 | Cortex | 551700220 | 1 | w | 40.0 | x1.01 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-022528-gate-new-barb/matches/t007-BARb_stable_hard_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.55 | 6.10 | - | ok |
| t2->4th moho (min) | 6.86 | 6.58 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.30 | 0.16 | 0.00 | worse, within noise (68% of resamples) |
| adv plant frame x | 2.14 | 2.57 | 1.50 | ok, short of aim |
| near-done /10k built | 0.23 | 0.08 | 0.00 | worse, within noise (79% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.92 | 1.00 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 616.75 | 60.83 | 0.00 | worse, within noise (61% of resamples) |
| oldest plant order min | 3.04 | 1.15 | - | FAIL (worse than release, 95% of resamples) |
| no t2 by minute 20 | 0.10 | 0.10 | - | ok |
| frozen minutes | 0.10 | 0.10 | 0.00 | ok, short of aim |
| com minutes on their half | 1.52 | 0.60 | - | worse, within noise (82% of resamples) |
| com lost on their half | 0.15 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| mex lost to ticks by 10 min | 0.65 | 0.40 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 13.22 | 7.14 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -10.79 | -14.96 | - | worse, within noise (86% of resamples) |
| their army / ours, 8-12 min | 1.94 | 3.36 | - | ok |
| lost per killed | 1.35 | 1.17 | - | worse, within noise (52% of resamples) |
| reclaimed / killed (neg) | -0.20 | -0.14 | - | ok |
| bare-hands minutes | 0.30 | 0.30 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -3.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.28 | - | worse, within noise (56% of resamples) |
| army joins fights late | 0.24 | 0.25 | - | ok |
| buildings killed with the commander away | 0.68 | 0.67 | - | ok |
| buildings killed unanswered | 0.15 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.16 | 0.17 | - | ok |
| minutes without a land lab | 0.00 | 0.50 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1260.00 | -1030.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.99 | -9.25 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.22 | 0.19 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.10 | 0.00 | ok |
| minutes without a converter | 0.20 | 0.90 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.50 | 0.25 | 0.00 | worse, within noise (80% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.10 | 0.00 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 9.92 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.28 | 0.17 | 0.00 | worse, within noise (90% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.49 | -1.59 | - | worse, within noise (54% of resamples) |
| army share (neg) | 0.45 | 0.42 | - | ok |
| share of the game stalled on energy | 0.47 | 0.44 | - | ok |
| share of the game stalled on metal | 0.15 | 0.14 | - | ok |
| -log income at 20 | -4.84 | -4.99 | - | worse, within noise (50% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | -2.00 | - | - | n/a |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.57 | 0.50 | - | ok |

Contract: **FAIL (4)** over 14 games (20 of our seats, 20 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
