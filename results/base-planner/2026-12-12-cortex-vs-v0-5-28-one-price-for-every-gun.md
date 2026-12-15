<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Cortex vs v0.5.28: one price for every gun", "games": 12, "W": 4, "L": 2, "w": 1, "l": 5, "inc20": 0.67, "verdict": "9-3 decided, timeouts 2 ahead 10 behind (11 vs 13). Lone extractor clusters with no gun 74% (pn43 65%)."} -->
# Cortex vs v0.5.28: one price for every gun

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Same build as pn44 vs v0.5.23 (lane plant).
- **Result:** 12 games: won 4, lost 2, timeouts ahead 1, behind 5; income at 20 min x0.67 ours/theirs
- **Verdict:** 9-3 decided, timeouts 2 ahead 10 behind (11 vs 13). Lone extractor clusters with no gun 74% (pn43 65%).
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexplant-lane-plant-standard = `7f1d6f0942+4fe19ed1d679` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-143941-pn44-oneprice-0528-Cortex
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-143941-pn44-oneprice-0528-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-51484 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | W | 18.14 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | w | 25.0 | x0.20 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | W | 15.0 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | W | 22.3 | x3.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | l | 25.0 | x0.17 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 25.0 | x0.89 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | L | 22.93 | x0.60 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | L | 22.1 | x2.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | W | 7.39 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | l | 25.0 | x0.82 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | l | 25.0 | x0.45 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | l | 25.0 | x0.58 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4fe19ed1d679 | `tournaments/20261212-143941-pn44-oneprice-0528-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.06 | 4.41 | - | worse, within noise (79% of resamples) |
| t2->4th moho (min) | 5.06 | 6.68 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.18 | 0.00 | worse, within noise (87% of resamples) |
| adv plant frame x | - | 1.44 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.10 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.33 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.33 | 0.00 | ok |
| base lost /covered min | 50.00 | 60.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.38 | 2.27 | - | ok |
| no t2 by minute 20 | 0.89 | 0.44 | - | FAIL (worse than release, 97% of resamples) |
| frozen minutes | 0.00 | 0.33 | 0.00 | ok |
| com minutes on their half | 2.04 | 1.88 | - | ok |
| com lost on their half | 0.00 | 0.08 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.46 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.21 | 0.20 | - | ok |
| gun metal guarding less than its cost | 0.34 | 0.47 | - | ok |
| raider repeat kills /10min | 15.14 | 9.08 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -9.83 | -16.14 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.58 | 2.94 | - | ok |
| lost per killed | 1.52 | 1.37 | - | worse, within noise (48% of resamples) |
| reclaimed / killed (neg) | -0.21 | -0.28 | - | worse, within noise (58% of resamples) |
| bare-hands minutes | 0.17 | 1.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.20 | 0.39 | - | ok |
| army joins fights late | 0.24 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.25 | 11.04 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.66 | 0.61 | - | ok |
| buildings killed unanswered | 0.18 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.19 | 0.20 | - | ok |
| minutes without a land lab | 0.15 | 0.90 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1150.00 | -1050.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.84 | -14.23 | - | worse, within noise (70% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.35 | 0.23 | 0.00 | worse, within noise (58% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.33 | 0.00 | ok |
| minutes without a converter | 0.41 | 0.45 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.33 | 0.00 | 0.00 | worse, within noise (53% of resamples) |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 17.55 | 17.45 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.45 | 0.38 | - | worse, within noise (48% of resamples) |
| air kills worth less than the plane | 0.46 | 0.52 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.75 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.08 | 0.11 | 0.00 | ok, short of aim |
| ground given up share | 0.27 | 0.15 | 0.00 | FAIL (worse than release, 92% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.10 | -1.29 | - | worse, within noise (65% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.30 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.83 | 0.08 | 0.00 | FAIL (worse than release, 93% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.59 | 0.68 | - | worse, within noise (69% of resamples) |
| army share (neg) | 0.56 | 0.43 | - | ok |
| share of the game stalled on energy | 0.31 | 0.48 | - | ok |
| share of the game stalled on metal | 0.16 | 0.38 | - | ok |
| -log income at 20 | -3.70 | -4.26 | - | FAIL (worse than release, 97% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.33 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.58 | 0.08 | 0.00 | worse, within noise (69% of resamples) |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 4.33 | 33.90 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.25 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.53 | -3.13 | - | ok |
| largest unit type, share of army metal | 0.27 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 481.06 | 418.18 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (7)** over 12 games (12 of our seats, 12 release seats); 18 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
