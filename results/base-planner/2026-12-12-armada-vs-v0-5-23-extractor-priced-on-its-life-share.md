<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Armada vs v0.5.23: extractor priced on its life share", "games": 12, "W": 4, "L": 4, "w": 2, "l": 2, "inc20": 0.73, "verdict": "Measured loser: both factions 9 won-or-ahead vs 15 against pn41's 13 vs 9 on the same seeds; fewer extractors (about 10 vs 12-15 at minute 12), still about 31 lost by minute 20, guard coverage 49-65%. Removed."} -->
# Armada vs v0.5.23: extractor priced on its life share

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn41 (lane plant, run beside it): every extractor-spot price (planner new and upgrade, old election, the upgrade worth in the lab decision) carries the share of the stake horizon it lives, on the measured bare-extractor hazard where no gun reaches.
- **Result:** 12 games: won 4, lost 4, timeouts ahead 2, behind 2; income at 20 min x0.73 ours/theirs
- **Verdict:** Measured loser: both factions 9 won-or-ahead vs 15 against pn41's 13 vs 9 on the same seeds; fewer extractors (about 10 vs 12-15 at minute 12), still about 31 lost by minute 20, guard coverage 49-65%. Removed.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexplant-lane-plant-standard = `7f1d6f0942+ef4ebe9308e5` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-133404-pn42-mexlife-0523-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-133404-pn42-mexlife-0523-Armada\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-39900 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | L | 17.63 | - | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 19.69 | - | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | l | 25.0 | x0.31 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | W | 22.43 | x16.10 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | w | 25.0 | x1.85 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | L | 9.23 | - | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | W | 24.68 | x1.53 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | W | 8.28 | - | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | w | 25.0 | x1.54 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 21.32 | x0.06 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | l | 25.0 | x0.09 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 23.58 | x0.68 | 7f1d6f0942+ef4ebe9308e5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-133404-pn42-mexlife-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.91 | 2.92 | - | FAIL (worse than release, 99% of resamples) |
| t2->4th moho (min) | 7.03 | 6.31 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.33 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.12 | 1.50 | n/a |
| near-done /10k built | 0.12 | 0.19 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.11 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.22 | 0.00 | ok |
| base lost /covered min | 171.83 | 784.30 | 0.00 | ok, short of aim |
| oldest plant order min | 1.64 | 2.27 | - | ok |
| no t2 by minute 20 | 0.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.33 | 0.00 | ok |
| com minutes on their half | 2.46 | 1.04 | - | FAIL (worse than release, 94% of resamples) |
| com lost on their half | 0.17 | 0.08 | 0.00 | worse, within noise (64% of resamples) |
| mex lost to ticks by 10 min | 1.50 | 1.17 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.27 | 0.09 | - | FAIL (worse than release, 97% of resamples) |
| economy metal with no gun reaching it | 0.11 | 0.07 | - | ok |
| gun metal guarding less than its cost | 0.29 | 0.35 | - | ok |
| raider repeat kills /10min | 10.54 | 8.83 | 0.00 | worse, within noise (68% of resamples) |
| their mex killed /10min (neg) | -9.60 | -12.64 | - | worse, within noise (72% of resamples) |
| their army / ours, 8-12 min | 0.58 | 1.69 | - | ok |
| lost per killed | 0.82 | 1.19 | - | ok |
| reclaimed / killed (neg) | -0.19 | -0.24 | - | ok |
| bare-hands minutes | 0.17 | 0.33 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.15 | 0.56 | - | ok |
| army joins fights late | 0.26 | 0.19 | - | worse, within noise (68% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.20 | 8.82 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.75 | 0.72 | - | ok |
| buildings killed unanswered | 0.16 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.17 | 0.19 | - | ok |
| minutes without a land lab | 0.07 | 0.66 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1300.00 | -810.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.97 | -10.07 | - | worse, within noise (45% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.24 | 0.17 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.08 | 0.13 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.33 | 0.50 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 19.93 | 12.69 | 0.00 | FAIL (worse than release, 97% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.00 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.49 | 0.58 | - | ok |
| air kills worth less than the plane | 0.62 | 0.70 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.05 | 0.17 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.12 | 0.13 | 0.00 | ok, short of aim |
| ground given up share | 0.23 | 0.20 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.11 | -1.07 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.30 | 0.00 | ok |
| first gantry order minute | 23.00 | 23.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.42 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.76 | - | ok |
| army share (neg) | 0.63 | 0.40 | - | ok |
| share of the game stalled on energy | 0.38 | 0.53 | - | ok |
| share of the game stalled on metal | 0.27 | 0.43 | - | ok |
| -log income at 20 | -3.81 | -4.06 | - | worse, within noise (57% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.08 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.42 | 1.92 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.39 | 46.12 | - | ok |
| same costly building started again unpaid /10min | 0.49 | 1.37 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.15 | -4.70 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 511.62 | 449.60 | 0.00 | ok, short of aim |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (7)** over 12 games (12 of our seats, 12 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
