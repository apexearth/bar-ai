<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn57a: current planner build vs v0.5.28 at +50, each map's own start boxes", "games": 24, "W": 5, "L": 15, "w": 0, "l": 4, "inc20": 0.38, "verdict": ""} -->
# pn57a: current planner build vs v0.5.28 at +50, each map's own start boxes

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Head-to-head at +50 both sides, 30 min, with Comet's narrow 0.2 boxes; build has the trimmers kept off planner jobs, per-hand retry, turret ring in help pricing. Result 5-15 with 4 timeouts; 0-8 on Comet; our T2 in 5 of 24 games vs theirs 19 (10-14 min). Trace of a Comet loss: no plant or T2 lab ever started (lab sv ~0.4 on the economy ladder), 1,044 extractor starts for 110 built (386 hands pulled by the reach guard, 595 let go at hot sites).
- **Result:** 24 games: won 5, lost 15, timeouts ahead 0, behind 4; income at 20 min x0.38 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+dfde2a548bcc` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-004635-pn57a-Cortex, tournaments\20261213-010645-pn57a-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-004635-pn57a-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-20148 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | l | 30.0 | x1.25 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | W | 10.08 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | W | 20.72 | x34.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | L | 9.34 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | L | 19.91 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | L | 22.73 | x0.06 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | W | 14.33 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | W | 26.47 | x1.60 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | L | 23.33 | x0.12 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | L | 13.67 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | L | 20.86 | x0.36 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 22.19 | x0.22 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-004635-pn57a-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 911 | 0 | L | 8.14 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 911 | 1 | L | 22.63 | x0.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 912 | 0 | l | 30.0 | x0.75 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 912 | 1 | W | 8.5 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | l | 30.0 | x0.28 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | l | 30.0 | x0.86 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | L | 23.44 | x0.81 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | L | 18.73 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | L | 26.41 | x0.45 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 22.98 | x0.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | L | 21.53 | x0.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 19.61 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+dfde2a548bcc | `tournaments/20261213-010645-pn57a-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.60 | 2.24 | - | ok |
| t2->4th moho (min) | 4.06 | 5.76 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.32 | 0.00 | ok |
| adv plant frame x | 1.92 | 2.24 | 1.50 | ok, short of aim |
| near-done /10k built | 0.02 | 0.16 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.16 | 0.00 | ok |
| lone t2 con minutes | 0.40 | 0.42 | 0.00 | ok, short of aim |
| base lost /covered min | 111.00 | 27.50 | 0.00 | ok, short of aim |
| oldest plant order min | 1.57 | 1.85 | - | ok |
| no t2 by minute 20 | 0.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.56 | 1.44 | - | ok |
| com lost on their half | 0.17 | 0.08 | 0.00 | worse, within noise (61% of resamples) |
| mex lost to ticks by 10 min | 1.17 | 0.79 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.38 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.17 | 0.08 | - | ok |
| gun metal guarding less than its cost | 0.41 | 0.44 | - | ok |
| raider repeat kills /10min | 17.78 | 7.86 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.74 | -17.73 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.59 | 1.03 | - | ok |
| lost per killed | 2.18 | 0.97 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.26 | - | worse, within noise (88% of resamples) |
| bare-hands minutes | 0.17 | 0.08 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (82% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.40 | - | ok |
| army joins fights late | 0.23 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.45 | 13.35 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.73 | 1.00 | 0.00 | worse, within noise (90% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.68 | 0.78 | - | ok |
| buildings killed unanswered | 0.12 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.09 | 0.00 | ok, short of aim |
| army off the line | 0.15 | 0.13 | - | ok |
| minutes without a land lab | 0.05 | 0.22 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1940.00 | -1670.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.11 | -9.24 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.08 | 7.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.32 | 0.20 | 0.00 | worse, within noise (63% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.03 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.53 | 0.41 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.06 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.56 | 7.88 | 0.00 | FAIL (worse than release, 97% of resamples) |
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
| air metal lost, share of air trade | 0.65 | 0.62 | - | ok |
| air kills worth less than the plane | 0.61 | 0.66 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.26 | 0.11 | 0.00 | FAIL (worse than release, 94% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.33 | 0.19 | 0.00 | worse, within noise (81% of resamples) |
| ground given up share | 0.28 | 0.19 | 0.00 | worse, within noise (78% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.27 | -1.33 | - | ok |
| advanced lab copies before the gantry | 0.11 | 1.44 | 0.00 | ok, short of aim |
| first gantry order minute | 22.00 | 22.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.25 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.67 | 0.67 | - | ok |
| army share (neg) | 0.54 | 0.45 | - | ok |
| share of the game stalled on energy | 0.27 | 0.36 | - | ok |
| share of the game stalled on metal | 0.05 | 0.18 | - | ok |
| -log income at 20 | -4.37 | -4.84 | - | FAIL (worse than release, 93% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 6.86 | 4.40 | - | worse, within noise (62% of resamples) |
| heaviest units standing idle, longest min | - | 1.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.17 | 0.12 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.04 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.29 | 0.71 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.35 | 33.29 | - | ok |
| same costly building started again unpaid /10min | 0.45 | 1.33 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.56 | -7.22 | - | FAIL (worse than release, 98% of resamples) |
| largest unit type, share of army metal | 0.29 | 0.20 | - | FAIL (worse than release, 95% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1315.65 | 1363.64 | 0.00 | ok, short of aim |
| games won or ahead | 0.17 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 12 games (24 of our seats, 24 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
