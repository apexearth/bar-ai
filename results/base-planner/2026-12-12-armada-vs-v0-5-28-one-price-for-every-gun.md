<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Armada vs v0.5.28: one price for every gun", "games": 12, "W": 5, "L": 1, "w": 5, "l": 1, "inc20": 2.85, "verdict": "9-3 decided, timeouts 2 ahead 10 behind (11 vs 13). Lone extractor clusters with no gun 74% (pn43 65%)."} -->
# Armada vs v0.5.28: one price for every gun

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Same build as pn44 vs v0.5.23 (lane plant).
- **Result:** 12 games: won 5, lost 1, timeouts ahead 5, behind 1; income at 20 min x2.85 ours/theirs
- **Verdict:** 9-3 decided, timeouts 2 ahead 10 behind (11 vs 13). Lone extractor clusters with no gun 74% (pn43 65%).
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexplant-lane-plant-standard = `7f1d6f0942+4fe19ed1d679` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-145911-pn44-oneprice-0528-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-145911-pn44-oneprice-0528-Armada\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-19604 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | w | 25.0 | x2.14 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 13.86 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | w | 25.0 | x2.82 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | w | 25.0 | x1.13 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | W | 22.05 | x17.89 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | w | 25.0 | x1.33 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | l | 25.0 | x0.84 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | w | 25.0 | x0.42 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 21.71 | x75.30 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | W | 18.97 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 11.87 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 16.82 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-145911-pn44-oneprice-0528-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.18 | 2.37 | - | worse, within noise (54% of resamples) |
| t2->4th moho (min) | 5.14 | 8.35 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.25 | 0.37 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.69 | 1.50 | n/a |
| near-done /10k built | 0.26 | 0.22 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 1.43 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 62.83 | 0.00 | ok |
| oldest plant order min | 1.76 | 2.01 | - | ok |
| no t2 by minute 20 | 0.75 | 0.38 | - | FAIL (worse than release, 97% of resamples) |
| frozen minutes | 0.17 | 1.17 | 0.00 | ok, short of aim |
| com minutes on their half | 2.54 | 3.17 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.92 | 1.58 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.40 | 0.29 | - | worse, within noise (60% of resamples) |
| economy metal with no gun reaching it | 0.15 | 0.28 | - | ok |
| gun metal guarding less than its cost | 0.41 | 0.53 | - | ok |
| raider repeat kills /10min | 8.93 | 7.67 | 0.00 | worse, within noise (69% of resamples) |
| their mex killed /10min (neg) | -8.51 | -11.22 | - | worse, within noise (70% of resamples) |
| their army / ours, 8-12 min | 0.50 | 5.29 | - | ok |
| lost per killed | 0.96 | 1.78 | - | ok |
| reclaimed / killed (neg) | -0.31 | -0.29 | - | ok |
| bare-hands minutes | 0.17 | 2.83 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -5.00 | - | FAIL (worse than release, 91% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.22 | 0.55 | - | ok |
| army joins fights late | 0.20 | 0.15 | - | worse, within noise (57% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.00 | 8.30 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.00 | 4.00 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.70 | 0.67 | - | ok |
| buildings killed unanswered | 0.08 | 0.24 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.25 | 0.28 | - | ok |
| minutes without a land lab | 0.48 | 2.91 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1552.50 | -1680.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.77 | -11.09 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.24 | 0.25 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 1.00 | 0.00 | ok |
| minutes without a converter | 1.16 | 1.67 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | 0.52 | 0.00 | ok |
| runs turned back | 0.20 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 16.23 | 13.21 | 0.00 | FAIL (worse than release, 99% of resamples) |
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
| air metal lost, share of air trade | 0.58 | 0.50 | - | worse, within noise (61% of resamples) |
| air kills worth less than the plane | 0.68 | 0.65 | - | ok |
| strike wing size at first contact (neg) | -1.75 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.24 | 0.09 | 0.00 | worse, within noise (87% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.08 | 0.15 | 0.00 | ok, short of aim |
| ground given up share | 0.27 | 0.16 | 0.00 | worse, within noise (86% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.11 | -1.23 | - | worse, within noise (57% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.08 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.72 | - | ok |
| army share (neg) | 0.55 | 0.42 | - | ok |
| share of the game stalled on energy | 0.23 | 0.37 | - | ok |
| share of the game stalled on metal | 0.13 | 0.29 | - | ok |
| -log income at 20 | -3.94 | -3.54 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.08 | 1.00 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.93 | 38.27 | - | ok |
| same costly building started again unpaid /10min | 0.40 | 0.48 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.47 | -2.11 | - | ok |
| largest unit type, share of army metal | 0.26 | 0.18 | - | FAIL (worse than release, 94% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 268.33 | 385.23 | 0.00 | ok, short of aim |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (4)** over 12 games (12 of our seats, 12 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
