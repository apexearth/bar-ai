<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Armada vs v0.5.23: a start commits its crew (start order)", "games": 12, "W": 3, "L": 2, "w": 4, "l": 1, "inc20": 2.06, "verdict": "Both factions 13 won-or-ahead vs 9, same as pn40. The lab, started behind a pile of cheap work, was decided at one hand (crew 85/85, 2,600-6,200 metal owed). Next: crews by worth, not start order."} -->
# Armada vs v0.5.23: a start commits its crew (start order)

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn40: free hands fill started projects short of their decided crew before any new start; crews decided in start order from the bank and income left, so the base never commits more hands than its income feeds.
- **Result:** 12 games: won 3, lost 2, timeouts ahead 4, behind 1; income at 20 min x2.06 ours/theirs
- **Verdict:** Both factions 13 won-or-ahead vs 9, same as pn40. The lab, started behind a pile of cheap work, was decided at one hand (crew 85/85, 2,600-6,200 metal owed). Next: crews by worth, not start order.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+6d2d6c3d7438` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-133553-pn41-commit-0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-133553-pn41-commit-0523-Armada\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-10736 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | w | 25.0 | x10.33 | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | - | 0.0 | - | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | w | 25.0 | x2.25 | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | w | 25.0 | x2.23 | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | - | 0.0 | - | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | l | 25.0 | x0.22 | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | w | 25.0 | x2.61 | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | W | 24.94 | x2.58 | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 15.4 | - | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 19.12 | - | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 19.52 | - | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 14.3 | - | 7f1d6f0942+6d2d6c3d7438, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133553-pn41-commit-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.12 | 3.49 | - | ok |
| t2->4th moho (min) | 5.65 | 5.67 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.29 | 0.42 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.10 | 1.50 | n/a |
| near-done /10k built | 0.18 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.33 | 0.00 | ok |
| base lost /covered min | 25.00 | 95.62 | 0.00 | ok, short of aim |
| oldest plant order min | 1.64 | 1.66 | - | ok |
| no t2 by minute 20 | 0.50 | 0.33 | - | worse, within noise (61% of resamples) |
| frozen minutes | 0.00 | 1.60 | 0.00 | ok |
| com minutes on their half | 3.05 | 1.40 | - | worse, within noise (89% of resamples) |
| com lost on their half | 0.10 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| mex lost to ticks by 10 min | 1.60 | 1.20 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.38 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.16 | 0.12 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.44 | - | ok |
| raider repeat kills /10min | 9.37 | 9.88 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.16 | -13.20 | - | worse, within noise (76% of resamples) |
| their army / ours, 8-12 min | 0.62 | 2.96 | - | ok |
| lost per killed | 1.15 | 2.14 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.27 | - | ok |
| bare-hands minutes | 0.00 | 2.60 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -5.50 | - | FAIL (worse than release, 96% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.06 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.14 | 0.60 | - | ok |
| army joins fights late | 0.26 | 0.20 | - | worse, within noise (59% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 4.93 | 7.49 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.85 | 0.65 | - | worse, within noise (89% of resamples) |
| buildings killed unanswered | 0.10 | 0.28 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.23 | 0.18 | - | worse, within noise (54% of resamples) |
| minutes without a land lab | 0.00 | 2.39 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2210.00 | -1730.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.30 | -13.30 | - | worse, within noise (48% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.26 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.20 | 0.00 | ok |
| minutes without a converter | 0.47 | 2.36 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.25 | 0.00 | n/a |
| runs turned back | 0.50 | 0.00 | 0.00 | worse, within noise (71% of resamples) |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 17.13 | 15.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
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
| air metal lost, share of air trade | 0.44 | 0.47 | - | ok |
| air kills worth less than the plane | 0.57 | 0.44 | - | worse, within noise (63% of resamples) |
| strike wing size at first contact (neg) | -2.75 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.07 | 0.18 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.03 | 0.39 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.18 | 0.00 | worse, within noise (62% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.05 | -1.08 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.30 | 0.20 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.66 | - | ok |
| army share (neg) | 0.56 | 0.50 | - | ok |
| share of the game stalled on energy | 0.21 | 0.45 | - | ok |
| share of the game stalled on metal | 0.12 | 0.32 | - | ok |
| -log income at 20 | -3.53 | -2.89 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 1.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.33 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.30 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.30 | 0.40 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.82 | 27.95 | - | ok |
| same costly building started again unpaid /10min | 0.32 | 0.21 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.87 | -2.20 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 386.90 | 437.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.70 | 0.50 | - | ok |

Contract: **FAIL (3)** over 10 games (10 of our seats, 10 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
