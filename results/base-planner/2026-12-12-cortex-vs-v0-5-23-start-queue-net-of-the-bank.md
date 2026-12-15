<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Cortex vs v0.5.23: start queue net of the bank", "games": 12, "W": 3, "L": 2, "w": 3, "l": 4, "inc20": 1.03, "verdict": "Missed its aim: bank 90%+ full 24% of samples (was 14%), spend 0.81x income (releases 1.27-1.47x). 6-5 decided, timeouts 5 ahead 8 behind: 11 won-or-ahead vs 13. Kept as a correctness fix; the throttle was the crew (every hand on a banked bill), fixed next."} -->
# Cortex vs v0.5.23: start queue net of the bank

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn48: a new start waited behind every metal the running frames owed, even with the bank able to pay it; the wait is now only what the bank cannot cover.
- **Result:** 12 games: won 3, lost 2, timeouts ahead 3, behind 4; income at 20 min x1.03 ours/theirs
- **Verdict:** Missed its aim: bank 90%+ full 24% of samples (was 14%), spend 0.81x income (releases 1.27-1.47x). 6-5 decided, timeouts 5 ahead 8 behind: 11 won-or-ahead vs 13. Kept as a correctness fix; the throttle was the crew (every hand on a banked bill), fixed next.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+4c06924da225` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-180000-pn51-bank-0523-Cortex
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-180000-pn51-bank-0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-39552 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | w | 25.0 | x7.40 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | W | 21.7 | x22.51 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | w | 25.0 | x3.07 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | W | 15.3 | - | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | l | 25.0 | x0.36 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 25.0 | x1.17 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | L | 24.69 | x0.21 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | l | 25.0 | x0.24 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | w | 25.0 | x3.72 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | l | 25.0 | x1.02 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | W | 17.97 | - | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 22.05 | x0.03 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-180000-pn51-bank-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | 2.60 | - | n/a |
| t2->4th moho (min) | - | 7.13 | 3.00 | n/a |
| lab-job leaves/job | 0.33 | 0.50 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.79 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.18 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | 0.12 | 0.00 | n/a |
| lone t2 con minutes | - | 1.25 | 0.00 | n/a |
| base lost /covered min | 0.00 | 580.00 | 0.00 | ok |
| oldest plant order min | 2.68 | 2.60 | - | ok |
| no t2 by minute 20 | 1.00 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.33 | 1.33 | 0.00 | ok, short of aim |
| com minutes on their half | 2.67 | 1.42 | - | worse, within noise (83% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.47 | 0.26 | - | FAIL (worse than release, 97% of resamples) |
| economy metal with no gun reaching it | 0.25 | 0.23 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.33 | - | ok |
| raider repeat kills /10min | 13.13 | 9.57 | 0.00 | worse, within noise (90% of resamples) |
| their mex killed /10min (neg) | -8.52 | -12.43 | - | worse, within noise (84% of resamples) |
| their army / ours, 8-12 min | 0.38 | 3.66 | - | ok |
| lost per killed | 1.86 | 1.21 | - | worse, within noise (72% of resamples) |
| reclaimed / killed (neg) | -0.23 | -0.29 | - | worse, within noise (70% of resamples) |
| bare-hands minutes | 0.33 | 2.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (68% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.20 | 0.53 | - | ok |
| army joins fights late | 0.21 | 0.17 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.94 | 7.84 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 0.67 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.70 | 0.61 | - | ok |
| buildings killed unanswered | 0.15 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.17 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.21 | 0.26 | - | ok |
| minutes without a land lab | 0.28 | 2.23 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1120.00 | -420.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.94 | -11.62 | - | worse, within noise (48% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.36 | 0.25 | 0.00 | worse, within noise (54% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.83 | 0.00 | ok |
| minutes without a converter | 1.38 | 2.76 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | 0.25 | 0.00 | ok |
| runs turned back | 0.50 | 0.25 | 0.00 | ok, short of aim |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 23.67 | 17.38 | 0.00 | FAIL (worse than release, 92% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.47 | 0.44 | - | ok |
| air kills worth less than the plane | 0.74 | 0.45 | - | FAIL (worse than release, 93% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.11 | 0.12 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.21 | 0.16 | 0.00 | ok, short of aim |
| ground given up share | 0.33 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.13 | -1.19 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.09 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.61 | - | ok |
| army share (neg) | 0.55 | 0.39 | - | ok |
| share of the game stalled on energy | 0.30 | 0.43 | - | ok |
| share of the game stalled on metal | 0.18 | 0.35 | - | ok |
| -log income at 20 | -3.42 | -3.54 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.17 | 0.75 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.09 | 46.40 | - | ok |
| same costly building started again unpaid /10min | 0.10 | 0.21 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.60 | -3.11 | - | ok |
| largest unit type, share of army metal | 0.35 | 0.29 | - | worse, within noise (63% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 789.88 | 316.25 | 0.00 | worse, within noise (84% of resamples) |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (5)** over 12 games (12 of our seats, 12 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
