<!-- meta {"date": "2026-12-02", "topic": "threat-setting", "title": "Threat multiplier attack 0.25-0.3, replication against v0.5.23 and BARb hard", "games": 44, "W": 14, "L": 24, "w": 1, "l": 3, "inc20": 0.59, "verdict": "Did not repeat. Against v0.5.23: 2-6 (first set, 4 games killed by mistake), 4-8, 5-7 (Cortex); with the first 12 games 21-23 over 44. Against BARb hard 3-3 with 2 at the time limit. The setting is not a candidate on this evidence."} -->
# Threat multiplier attack 0.25-0.3, replication against v0.5.23 and BARb hard

- **Date:** 2026-12-02
- **Topic:** threat-setting
- **Purpose:** Repeat the 10-2 result of the low threat setting on Comet Catcher and Red Comet, both factions, and against BARb hard.
- **Result:** 44 games: won 14, lost 24, timeouts ahead 1, behind 3; income at 20 min x0.59 ours/theirs
- **Verdict:** Did not repeat. Against v0.5.23: 2-6 (first set, 4 games killed by mistake), 4-8, 5-7 (Cortex); with the first 12 games 21-23 over 44. Against BARb hard 3-3 with 2 at the time limit. The setting is not a candidate on this evidence.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23, BARb-stable-hard
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (36 games); Apexrel520-lane-rel520 = `ea68e61340+ae0e8fbf061d` (44 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** tournaments\20261202-110439-thr-low-h2h2, tournaments\20261202-111659-thr-low-h2h2, tournaments\20261202-113349-thr-low-barb, tournaments\20261202-114559-thr-low-h2h3
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.23 --map Comet Catcher Remake 1.8 --minutes 40 --seed 1017542130 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261202-110439-thr-low-h2h2\matches\t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-47472 --per-side 1 --replay --boxes lr --handicap 50 --sides Cortex,Cortex --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 1017542130 | 0 | W | 9.94 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 1 | Red Comet Remake 1.8 | Cortex | 1017543130 | 0 | L | 23.72 | x0.19 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t001-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 1017542130 | 1 | L | 22.3 | x0.23 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t002-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 3 | Red Comet Remake 1.8 | Cortex | 1017543130 | 1 | L | 34.01 | x0.79 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Cortex | 1017542131 | 0 | L | 9.66 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 5 | Red Comet Remake 1.8 | Cortex | 1017543131 | 0 | l | 36.92 | x1.66 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t005-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 1017542131 | 1 | L | 18.44 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t006-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 7 | Red Comet Remake 1.8 | Cortex | 1017543131 | 1 | - | 0.0 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t007-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 1017542132 | 0 | l | 4.97 | x0.57 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t008-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 9 | Red Comet Remake 1.8 | Cortex | 1017543132 | 0 | - | 0.0 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t009-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 1017542132 | 1 | W | 12.38 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t010-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 11 | Red Comet Remake 1.8 | Cortex | 1017543132 | 1 | L | 31.16 | x0.68 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-110439-thr-low-h2h2/matches/t011-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 12 | Comet Catcher Remake 1.8 | Cortex | 424516489 | 0 | W | 7.65 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 13 | Red Comet Remake 1.8 | Cortex | 424517489 | 0 | L | 31.76 | x0.79 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t001-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 14 | Comet Catcher Remake 1.8 | Cortex | 424516489 | 1 | W | 7.43 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t002-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 15 | Red Comet Remake 1.8 | Cortex | 424517489 | 1 | L | 34.06 | x0.36 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 16 | Comet Catcher Remake 1.8 | Cortex | 424516490 | 0 | L | 25.9 | x0.65 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 17 | Red Comet Remake 1.8 | Cortex | 424517490 | 0 | L | 28.5 | x0.53 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t005-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 18 | Comet Catcher Remake 1.8 | Cortex | 424516490 | 1 | L | 21.54 | x0.25 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t006-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 19 | Red Comet Remake 1.8 | Cortex | 424517490 | 1 | W | 21.29 | x4.05 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t007-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 20 | Comet Catcher Remake 1.8 | Cortex | 424516491 | 0 | L | 23.07 | x0.58 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t008-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 21 | Red Comet Remake 1.8 | Cortex | 424517491 | 0 | W | 31.82 | x2.48 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t009-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Cortex | 424516491 | 1 | L | 14.7 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t010-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 23 | Red Comet Remake 1.8 | Cortex | 424517491 | 1 | L | 24.97 | x0.51 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-111659-thr-low-h2h2/matches/t011-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 24 | Comet Catcher Remake 1.8 | Cortex | 385985012 | 0 | W | 27.07 | x0.68 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-113349-thr-low-barb/matches/t000-Apexrel520_lane-rel520_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 25 | Red Comet Remake 1.8 | Cortex | 385986012 | 0 | w | 40.0 | x0.83 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-113349-thr-low-barb/matches/t001-Apexrel520_lane-rel520_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 26 | Comet Catcher Remake 1.8 | Cortex | 385985012 | 1 | L | 22.77 | x0.03 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-113349-thr-low-barb/matches/t002-BARb_stable_hard_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 27 | Red Comet Remake 1.8 | Cortex | 385986012 | 1 | W | 34.15 | x1.25 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-113349-thr-low-barb/matches/t003-BARb_stable_hard_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 28 | Comet Catcher Remake 1.8 | Cortex | 385985013 | 0 | W | 25.87 | x2.20 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-113349-thr-low-barb/matches/t004-Apexrel520_lane-rel520_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 29 | Red Comet Remake 1.8 | Cortex | 385986013 | 0 | l | 40.0 | x0.59 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-113349-thr-low-barb/matches/t005-Apexrel520_lane-rel520_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 30 | Comet Catcher Remake 1.8 | Cortex | 385985013 | 1 | L | 25.86 | x0.11 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-113349-thr-low-barb/matches/t006-BARb_stable_hard_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 31 | Red Comet Remake 1.8 | Cortex | 385986013 | 1 | L | 30.98 | x0.63 | ?, ea68e61340+ae0e8fbf061d | `tournaments/20261202-113349-thr-low-barb/matches/t007-BARb_stable_hard_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 32 | Comet Catcher Remake 1.8 | Cortex | 329458818 | 0 | L | 23.01 | x0.26 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 33 | Red Comet Remake 1.8 | Cortex | 329459818 | 0 | L | 23.63 | x0.18 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t001-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 34 | Comet Catcher Remake 1.8 | Cortex | 329458818 | 1 | L | 37.5 | x1.04 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t002-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 35 | Red Comet Remake 1.8 | Cortex | 329459818 | 1 | L | 23.52 | x1.17 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 36 | Comet Catcher Remake 1.8 | Cortex | 329458819 | 0 | W | 23.14 | x1.06 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 37 | Red Comet Remake 1.8 | Cortex | 329459819 | 0 | W | 30.66 | x0.93 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t005-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 38 | Comet Catcher Remake 1.8 | Cortex | 329458819 | 1 | W | 37.17 | x0.78 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t006-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 39 | Red Comet Remake 1.8 | Cortex | 329459819 | 1 | L | 21.71 | x0.29 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t007-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |
| 40 | Comet Catcher Remake 1.8 | Cortex | 329458820 | 0 | W | 30.53 | x0.32 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t008-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 41 | Red Comet Remake 1.8 | Cortex | 329459820 | 0 | L | 29.04 | x0.55 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t009-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 42 | Comet Catcher Remake 1.8 | Cortex | 329458820 | 1 | W | 27.96 | x2.22 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t010-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 43 | Red Comet Remake 1.8 | Cortex | 329459820 | 1 | L | 34.22 | x0.71 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-114559-thr-low-h2h3/matches/t011-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Red_Comet_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.00 | 3.73 | - | ok |
| t2->4th moho (min) | 6.48 | 6.35 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.28 | 0.00 | ok, short of aim |
| adv plant frame x | 2.06 | 2.06 | 1.50 | ok, short of aim |
| near-done /10k built | 0.21 | 0.21 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 1.03 | 1.36 | 0.00 | ok, short of aim |
| lone t2 con minutes | 1.12 | 0.17 | 0.00 | ok, short of aim |
| base lost /covered min | 167.84 | 96.67 | 0.00 | ok, short of aim |
| oldest plant order min | 2.58 | 2.18 | - | ok |
| no t2 by minute 20 | 0.09 | 0.03 | - | ok |
| frozen minutes | 0.05 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.94 | 1.39 | - | worse, within noise (54% of resamples) |
| com lost on their half | 0.02 | 0.10 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.10 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 17.17 | 8.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -11.44 | -15.55 | - | FAIL (worse than release, 99% of resamples) |
| their army / ours, 8-12 min | 2.24 | 1.66 | - | worse, within noise (65% of resamples) |
| lost per killed | 1.98 | 0.79 | - | FAIL (worse than release, 97% of resamples) |
| reclaimed / killed (neg) | -0.20 | -0.13 | - | ok |
| bare-hands minutes | 0.33 | 0.10 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.40 | 0.28 | - | worse, within noise (84% of resamples) |
| army joins fights late | 0.27 | 0.27 | - | ok |
| buildings killed with the commander away | 0.72 | 0.72 | - | ok |
| buildings killed unanswered | 0.17 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.12 | 0.12 | - | ok |
| minutes without a land lab | 0.58 | 0.12 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -420.00 | -850.00 | - | worse, within noise (73% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.69 | -9.20 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.24 | 0.15 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.17 | 0.27 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.55 | 0.46 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.04 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.13 | 2.93 | 0.00 | worse, within noise (86% of resamples) |
| ground given up share | 0.28 | 0.21 | 0.00 | worse, within noise (88% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.61 | -1.71 | - | worse, within noise (55% of resamples) |
| army share (neg) | 0.42 | 0.40 | - | ok |
| share of the game stalled on energy | 0.57 | 0.52 | - | ok |
| share of the game stalled on metal | 0.23 | 0.18 | - | worse, within noise (52% of resamples) |
| -log income at 20 | -4.90 | -5.21 | - | FAIL (worse than release, 99% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | -0.67 | 0.00 | - | ok |
| large sites open, seconds of income | 37.24 | 31.77 | - | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.77 | -10.97 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.45 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (6)** over 20 games (42 of our seats, 42 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
