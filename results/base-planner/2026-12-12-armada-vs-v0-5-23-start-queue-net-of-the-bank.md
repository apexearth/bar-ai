<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Armada vs v0.5.23: start queue net of the bank", "games": 12, "W": 3, "L": 3, "w": 2, "l": 4, "inc20": 1.48, "verdict": "Missed its aim: bank 90%+ full 24% of samples (was 14%), spend 0.81x income (releases 1.27-1.47x). 6-5 decided, timeouts 5 ahead 8 behind: 11 won-or-ahead vs 13. Kept as a correctness fix; the throttle was the crew (every hand on a banked bill), fixed next."} -->
# Armada vs v0.5.23: start queue net of the bank

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn48: a new start waited behind every metal the running frames owed, even with the bank able to pay it; the wait is now only what the bank cannot cover.
- **Result:** 12 games: won 3, lost 3, timeouts ahead 2, behind 4; income at 20 min x1.48 ours/theirs
- **Verdict:** Missed its aim: bank 90%+ full 24% of samples (was 14%), spend 0.81x income (releases 1.27-1.47x). 6-5 decided, timeouts 5 ahead 8 behind: 11 won-or-ahead vs 13. Kept as a correctness fix; the throttle was the crew (every hand on a banked bill), fixed next.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+4c06924da225` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-183659-pn51-bank-0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-183659-pn51-bank-0523-Armada\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-39928 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | L | 9.55 | - | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | w | 25.0 | x1.27 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | l | 25.0 | x0.10 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | W | 24.52 | x18.21 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | w | 25.0 | x2.76 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | l | 25.0 | x1.53 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | l | 25.0 | x0.62 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | l | 25.0 | x2.29 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 15.47 | - | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 6.02 | - | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 14.97 | - | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 21.24 | x1.60 | 7f1d6f0942+4c06924da225, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-183659-pn51-bank-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.17 | 2.69 | - | ok |
| t2->4th moho (min) | 3.17 | 7.15 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.29 | 0.31 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.10 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.33 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.29 | 0.00 | ok |
| base lost /covered min | 42.50 | 16.67 | 0.00 | ok, short of aim |
| oldest plant order min | 1.59 | 1.96 | - | ok |
| no t2 by minute 20 | 0.88 | 0.38 | - | FAIL (worse than release, 95% of resamples) |
| frozen minutes | 0.17 | 0.50 | 0.00 | ok, short of aim |
| com minutes on their half | 3.00 | 2.42 | - | worse, within noise (52% of resamples) |
| com lost on their half | 0.17 | 0.00 | 0.00 | worse, within noise (90% of resamples) |
| mex lost to ticks by 10 min | 0.42 | 1.17 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.43 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.18 | 0.17 | - | ok |
| gun metal guarding less than its cost | 0.39 | 0.43 | - | ok |
| raider repeat kills /10min | 9.54 | 7.41 | 0.00 | worse, within noise (76% of resamples) |
| their mex killed /10min (neg) | -7.19 | -10.54 | - | worse, within noise (72% of resamples) |
| their army / ours, 8-12 min | 0.52 | 4.80 | - | ok |
| lost per killed | 1.62 | 1.01 | - | worse, within noise (86% of resamples) |
| reclaimed / killed (neg) | -0.21 | -0.24 | - | ok |
| bare-hands minutes | 0.17 | 1.33 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -6.00 | - | worse, within noise (79% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.15 | 0.52 | - | ok |
| army joins fights late | 0.25 | 0.17 | - | worse, within noise (70% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.83 | 8.05 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.40 | 7.80 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.81 | 0.54 | - | FAIL (worse than release, 98% of resamples) |
| buildings killed unanswered | 0.10 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.17 | 0.15 | - | ok |
| minutes without a land lab | 0.02 | 2.22 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -2455.00 | -1140.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.23 | -11.34 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.20 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.17 | 0.33 | 0.00 | ok, short of aim |
| minutes without a converter | 1.22 | 0.56 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.33 | 0.20 | 0.00 | ok, short of aim |
| runs turned back | 0.20 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 19.81 | 15.01 | 0.00 | worse, within noise (89% of resamples) |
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
| air metal lost, share of air trade | 0.60 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.72 | 0.54 | - | worse, within noise (89% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.28 | 0.14 | 0.00 | worse, within noise (64% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.13 | 0.14 | 0.00 | ok, short of aim |
| ground given up share | 0.23 | 0.18 | 0.00 | worse, within noise (55% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.17 | -1.01 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.63 | - | ok |
| army share (neg) | 0.65 | 0.45 | - | ok |
| share of the game stalled on energy | 0.26 | 0.48 | - | ok |
| share of the game stalled on metal | 0.14 | 0.36 | - | ok |
| -log income at 20 | -3.91 | -3.36 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.33 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.09 | 0.18 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.33 | 0.42 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.69 | 45.21 | - | ok |
| same costly building started again unpaid /10min | 0.34 | 0.35 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.19 | -2.80 | - | ok |
| largest unit type, share of army metal | 0.29 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 545.00 | 325.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (4)** over 12 games (12 of our seats, 12 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
