<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn57b: same build vs v0.5.23 at +50, each map's own start boxes", "games": 24, "W": 6, "L": 12, "w": 0, "l": 6, "inc20": 0.59, "verdict": ""} -->
# pn57b: same build vs v0.5.23 at +50, each map's own start boxes

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Same build and settings as pn57a against v0.5.23. Result 6-12 with 6 timeouts; Comet 0-6 (2 timeouts); Glacier 5-2. Same T2 gap: we tech late or never.
- **Result:** 24 games: won 6, lost 12, timeouts ahead 0, behind 6; income at 20 min x0.59 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+dfde2a548bcc` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-012303-pn57b-Cortex, tournaments\20261213-014102-pn57b-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-012303-pn57b-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-43376 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | l | 30.0 | x0.82 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | L | 26.18 | x0.34 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | W | 11.76 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | W | 22.24 | x9.02 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | L | 16.09 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | L | 19.14 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | L | 23.95 | x0.12 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | l | 30.0 | x0.54 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | l | 30.0 | x1.22 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | L | 15.2 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | L | 18.16 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 18.53 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-012303-pn57b-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 911 | 0 | W | 18.85 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 911 | 1 | L | 28.82 | x0.27 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 912 | 0 | W | 14.18 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 912 | 1 | W | 22.88 | x8.74 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | W | 5.35 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | l | 30.0 | x0.78 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | L | 11.07 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | l | 30.0 | x0.88 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | l | 30.0 | x0.58 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 22.48 | x0.22 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | L | 19.02 | - | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 21.75 | x0.02 | 7f1d6f0942+dfde2a548bcc, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-014102-pn57b-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.65 | 2.32 | - | ok |
| t2->4th moho (min) | 4.19 | 5.79 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.09 | 0.29 | 0.00 | ok, short of aim |
| adv plant frame x | 2.87 | 1.74 | 1.50 | FAIL (worse than release, 90% of resamples) |
| near-done /10k built | 0.01 | 0.25 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.65 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.20 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 25.00 | 0.00 | ok |
| oldest plant order min | 2.02 | 2.11 | - | ok |
| no t2 by minute 20 | 0.69 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.25 | 0.00 | ok |
| com minutes on their half | 1.48 | 0.88 | - | worse, within noise (57% of resamples) |
| com lost on their half | 0.04 | 0.08 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.25 | 0.75 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.38 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.18 | 0.12 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.48 | - | ok |
| raider repeat kills /10min | 18.72 | 8.92 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.64 | -18.71 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.57 | 1.25 | - | ok |
| lost per killed | 2.85 | 0.86 | - | FAIL (worse than release, 97% of resamples) |
| reclaimed / killed (neg) | -0.21 | -0.21 | - | ok |
| bare-hands minutes | 0.17 | 0.33 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.30 | 0.46 | - | ok |
| army joins fights late | 0.23 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.44 | 13.60 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.00 | 2.82 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.70 | - | ok |
| buildings killed unanswered | 0.11 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.16 | 0.12 | - | ok |
| minutes without a land lab | 0.03 | 0.40 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1910.00 | -1150.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.86 | -8.20 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 19.50 | 6.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.41 | 0.24 | 0.00 | worse, within noise (82% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.07 | 0.10 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.56 | 0.46 | 0.00 | ok, short of aim |
| runs turned back | 0.30 | 0.11 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.47 | 7.38 | 0.00 | FAIL (worse than release, 95% of resamples) |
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
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.21 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.63 | 0.59 | - | ok |
| air kills worth less than the plane | 0.51 | 0.59 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.21 | 0.06 | 0.00 | worse, within noise (90% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.27 | 0.17 | 0.00 | worse, within noise (72% of resamples) |
| ground given up share | 0.27 | 0.20 | 0.00 | worse, within noise (78% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.23 | -1.43 | - | worse, within noise (77% of resamples) |
| advanced lab copies before the gantry | 0.21 | 0.32 | 0.00 | ok, short of aim |
| first gantry order minute | 22.00 | 22.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.54 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.61 | 0.63 | - | ok |
| army share (neg) | 0.54 | 0.43 | - | ok |
| share of the game stalled on energy | 0.35 | 0.44 | - | ok |
| share of the game stalled on metal | 0.14 | 0.24 | - | ok |
| -log income at 20 | -3.77 | -4.39 | - | FAIL (worse than release, 92% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 7.47 | 4.63 | - | worse, within noise (76% of resamples) |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 0.18 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.39 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.38 | 1.04 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.09 | 47.98 | - | ok |
| same costly building started again unpaid /10min | 0.60 | 0.88 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.49 | -6.83 | - | FAIL (worse than release, 91% of resamples) |
| largest unit type, share of army metal | 0.27 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1532.14 | 750.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 12 games (24 of our seats, 24 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
