<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn58c: plants and the T2 lab priced on the army row (reverted)", "games": 8, "W": 1, "L": 7, "w": 0, "l": 0, "inc20": 0.19, "verdict": ""} -->
# pn58c: plants and the T2 lab priced on the army row (reverted)

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Plants moved to an army-spend row whose multiplier is the army's target over actual share; the T2 lab took the higher of its ladder and army scores; plus no sends to sites the safety code pulls hands off. vs v0.5.28 on Comet at +50: 1-7. T2 earlier (6.6-14.9 min in 6 of 8) but income at 10 min fell to 30-64 from 47-93 and labs were restarted up to 16 times. Army-row part reverted; the site-pull part kept for the next batch.
- **Result:** 8 games: won 1, lost 7, timeouts ahead 0, behind 0; income at 20 min x0.19 ours/theirs
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+7809c29296fb` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-020616-pn58c-Cortex, tournaments\20261213-021232-pn58c-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-020616-pn58c-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-27132 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 911 | 0 | L | 22.83 | x0.22 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7809c29296fb | `tournaments/20261213-020616-pn58c-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 1 | Comet Catcher Remake 1.8 | Cortex | 911 | 1 | L | 18.49 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7809c29296fb | `tournaments/20261213-020616-pn58c-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 912 | 0 | W | 27.07 | x2.25 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7809c29296fb | `tournaments/20261213-020616-pn58c-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 3 | Comet Catcher Remake 1.8 | Cortex | 912 | 1 | L | 14.98 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7809c29296fb | `tournaments/20261213-020616-pn58c-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Armada | 911 | 0 | L | 20.82 | x0.02 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7809c29296fb | `tournaments/20261213-021232-pn58c-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Armada | 911 | 1 | L | 18.31 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7809c29296fb | `tournaments/20261213-021232-pn58c-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Armada | 912 | 0 | L | 24.84 | x0.14 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7809c29296fb | `tournaments/20261213-021232-pn58c-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 7 | Comet Catcher Remake 1.8 | Armada | 912 | 1 | L | 13.76 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7809c29296fb | `tournaments/20261213-021232-pn58c-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.51 | 2.47 | - | ok |
| t2->4th moho (min) | 4.78 | 4.36 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.20 | 0.00 | worse, within noise (60% of resamples) |
| adv plant frame x | - | 2.35 | 1.50 | n/a |
| near-done /10k built | 0.04 | 0.35 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.38 | 0.00 | ok |
| lone t2 con minutes | 1.20 | 0.00 | 0.00 | worse, within noise (53% of resamples) |
| base lost /covered min | 0.00 | 8.33 | 0.00 | ok |
| oldest plant order min | 2.74 | 1.44 | - | worse, within noise (68% of resamples) |
| no t2 by minute 20 | 0.50 | 0.00 | - | worse, within noise (69% of resamples) |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.00 | 0.75 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.38 | 2.50 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.38 | 0.15 | - | FAIL (worse than release, 98% of resamples) |
| economy metal with no gun reaching it | 0.22 | 0.07 | - | worse, within noise (83% of resamples) |
| gun metal guarding less than its cost | 0.45 | 0.58 | - | ok |
| raider repeat kills /10min | 19.81 | 6.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -9.53 | -18.62 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.11 | 0.60 | - | worse, within noise (72% of resamples) |
| lost per killed | 7.28 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.22 | -0.22 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -7.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.45 | 0.25 | - | worse, within noise (90% of resamples) |
| army joins fights late | 0.30 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.67 | 15.21 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.58 | 0.92 | - | ok |
| buildings killed unanswered | 0.14 | 0.04 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.10 | 0.00 | ok, short of aim |
| army off the line | 0.01 | 0.01 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -335.00 | -2062.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -3.04 | -9.77 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 17.38 | 7.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.48 | 0.20 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.66 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | 0.50 | 0.00 | ok |
| runs turned back | 0.00 | 0.12 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.96 | 10.08 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.61 | 0.53 | - | worse, within noise (53% of resamples) |
| air kills worth less than the plane | 0.67 | 0.51 | - | worse, within noise (70% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.16 | 0.05 | 0.00 | worse, within noise (84% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.37 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.30 | 0.16 | 0.00 | FAIL (worse than release, 98% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.45 | -1.33 | - | ok |
| advanced lab copies before the gantry | 0.17 | 1.50 | 0.00 | ok, short of aim |
| first gantry order minute | 21.00 | 20.62 | - | ok |
| ground cleared then not built on | 0.50 | 0.12 | 0.00 | worse, within noise (60% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.52 | 0.74 | - | FAIL (worse than release, 99% of resamples) |
| army share (neg) | 0.50 | 0.44 | - | ok |
| share of the game stalled on energy | 0.51 | 0.22 | - | FAIL (worse than release, 97% of resamples) |
| share of the game stalled on metal | 0.31 | 0.08 | - | worse, within noise (88% of resamples) |
| -log income at 20 | -3.84 | -5.57 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 5.51 | 5.98 | - | ok |
| heaviest units standing idle, longest min | - | 0.50 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.08 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | 0.25 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.90 | 27.47 | - | ok |
| same costly building started again unpaid /10min | 0.43 | 0.33 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.64 | -6.30 | - | FAIL (worse than release, 92% of resamples) |
| largest unit type, share of army metal | 0.27 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1822.99 | 777.99 | 0.00 | FAIL (worse than release, 97% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 4 games (8 of our seats, 8 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
