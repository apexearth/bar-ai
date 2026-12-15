<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Cortex vs v0.5.23: extractor priced on its life share", "games": 12, "W": 2, "L": 4, "w": 3, "l": 3, "inc20": 0.48, "verdict": "Measured loser: both factions 9 won-or-ahead vs 15 against pn41's 13 vs 9 on the same seeds; fewer extractors (about 10 vs 12-15 at minute 12), still about 31 lost by minute 20, guard coverage 49-65%. Removed."} -->
# Cortex vs v0.5.23: extractor priced on its life share

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn41 (lane plant, run beside it): every extractor-spot price (planner new and upgrade, old election, the upgrade worth in the lab decision) carries the share of the stake horizon it lives, on the measured bare-extractor hazard where no gun reaches.
- **Result:** 12 games: won 2, lost 4, timeouts ahead 3, behind 3; income at 20 min x0.48 ours/theirs
- **Verdict:** Measured loser: both factions 9 won-or-ahead vs 15 against pn41's 13 vs 9 on the same seeds; fewer extractors (about 10 vs 12-15 at minute 12), still about 31 lost by minute 20, guard coverage 49-65%. Removed.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexplant-lane-plant-standard = `7f1d6f0942+ef4ebe9308e5` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-131330-pn42-mexlife-0523-Cortex
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-131330-pn42-mexlife-0523-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-45420 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | w | 25.0 | x1.26 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | W | 0.08 | - | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | L | 5.96 | - | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | w | 25.0 | x4.44 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | L | 0.05 | - | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 25.0 | x0.26 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | l | 25.0 | x0.57 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | w | 25.0 | x1.29 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | l | 25.0 | x0.40 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | L | 18.3 | - | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | W | 16.6 | - | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 22.68 | x0.01 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-131330-pn42-mexlife-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.15 | 3.03 | - | ok |
| t2->4th moho (min) | 6.82 | 6.11 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.23 | 0.00 | worse, within noise (52% of resamples) |
| adv plant frame x | - | 1.74 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.25 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.57 | 0.00 | ok |
| lone t2 con minutes | 2.00 | 0.86 | 0.00 | worse, within noise (65% of resamples) |
| base lost /covered min | 0.00 | 136.60 | 0.00 | ok |
| oldest plant order min | 2.67 | 2.36 | - | ok |
| no t2 by minute 20 | 0.86 | 0.29 | - | FAIL (worse than release, 93% of resamples) |
| frozen minutes | 0.60 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.80 | 1.90 | - | ok |
| com lost on their half | 0.10 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.41 | 0.14 | - | FAIL (worse than release, 98% of resamples) |
| economy metal with no gun reaching it | 0.17 | 0.10 | - | ok |
| gun metal guarding less than its cost | 0.26 | 0.37 | - | ok |
| raider repeat kills /10min | 15.60 | 8.93 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -8.83 | -16.28 | - | FAIL (worse than release, 99% of resamples) |
| their army / ours, 8-12 min | 0.72 | 3.20 | - | ok |
| lost per killed | 1.83 | 0.76 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.24 | -0.34 | - | worse, within noise (78% of resamples) |
| bare-hands minutes | 0.80 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | worse, within noise (72% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.20 | 0.46 | - | ok |
| army joins fights late | 0.18 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.97 | 12.23 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 2.87 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.73 | - | ok |
| buildings killed unanswered | 0.18 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.19 | 0.18 | - | ok |
| minutes without a land lab | 0.49 | 0.49 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -2020.00 | -560.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.30 | -12.88 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.34 | 0.21 | 0.00 | worse, within noise (67% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.84 | 0.98 | 0.00 | worse, within noise (67% of resamples) |
| wiped bomber runs | 0.25 | 0.39 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.14 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.46 | 16.93 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.65 | 0.46 | - | worse, within noise (82% of resamples) |
| air kills worth less than the plane | 0.86 | 0.48 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.13 | 0.13 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.24 | 0.08 | 0.00 | worse, within noise (78% of resamples) |
| ground given up share | 0.24 | 0.17 | 0.00 | worse, within noise (80% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.03 | -1.08 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.11 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.50 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.48 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.53 | 0.42 | - | ok |
| share of the game stalled on energy | 0.36 | 0.46 | - | ok |
| share of the game stalled on metal | 0.19 | 0.29 | - | ok |
| -log income at 20 | -3.20 | -3.53 | - | worse, within noise (64% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.83 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.30 | 0.80 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.40 | 25.92 | - | ok |
| same costly building started again unpaid /10min | 0.21 | 0.59 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.16 | -3.75 | - | ok |
| largest unit type, share of army metal | 0.28 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 759.09 | 695.83 | 0.00 | ok, short of aim |
| games won or ahead | 0.40 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (8)** over 10 games (10 of our seats, 10 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
