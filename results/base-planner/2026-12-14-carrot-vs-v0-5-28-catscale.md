<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: catScale", "games": 8, "W": 0, "L": 3, "w": 1, "l": 4, "inc20": 0.54, "verdict": "0-3, 5 undecided; turrets standing 5.8/10.9/15.4 at min 8/12/20 (was 2.5/6.4/10.4; release 13.8/23.5/38.5); outlying extractors bare 0.86 (release 0.18); kept, not enough"} -->
# Carrot vs v0.5.28: catScale

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Non-ladder offers scored against the best of their own election category (towers vs towers, radar vs radar), on top of askHand + unclamp + stakeWave
- **Result:** 8 games: won 0, lost 3, timeouts ahead 1, behind 4; income at 20 min x0.54 ours/theirs
- **Verdict:** 0-3, 5 undecided; turrets standing 5.8/10.9/15.4 at min 8/12/20 (was 2.5/6.4/10.4; release 13.8/23.5/38.5); outlying extractors bare 0.86 (release 0.18); kept, not enough
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+5b9f35bcf405` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-085514-catScale
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-085514-catScale\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-38544 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.94 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5b9f35bcf405 | `tournaments/20261214-085514-catScale/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | L | 23.06 | x0.13 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5b9f35bcf405 | `tournaments/20261214-085514-catScale/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x0.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5b9f35bcf405 | `tournaments/20261214-085514-catScale/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.75 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5b9f35bcf405 | `tournaments/20261214-085514-catScale/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x1.03 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5b9f35bcf405 | `tournaments/20261214-085514-catScale/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 23.45 | x0.20 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5b9f35bcf405 | `tournaments/20261214-085514-catScale/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x1.98 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5b9f35bcf405 | `tournaments/20261214-085514-catScale/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 20.87 | x0.43 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5b9f35bcf405 | `tournaments/20261214-085514-catScale/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.29 | 2.69 | - | worse, within noise (88% of resamples) |
| t2->4th moho (min) | 7.15 | 5.03 | 3.00 | worse, within noise (58% of resamples) |
| lab-job leaves/job | 0.83 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -58.93 | -78.84 | - | worse, within noise (73% of resamples) |
| adv plant frame x | - | 8.28 | 1.50 | n/a |
| near-done /10k built | 0.05 | 0.32 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.75 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.25 | 0.00 | ok |
| base lost /covered min | 697.00 | 42.38 | 0.00 | worse, within noise (62% of resamples) |
| oldest plant order min | 1.79 | 1.76 | - | ok |
| no t2 by minute 20 | 0.38 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.75 | 0.31 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 3.25 | 3.50 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.72 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.86 | 0.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.33 | 0.11 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.50 | 0.57 | - | ok |
| raider repeat kills /10min | 15.98 | 8.20 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -12.12 | -21.00 | - | FAIL (worse than release, 96% of resamples) |
| their army / ours, 8-12 min | 0.58 | 0.49 | - | ok |
| lost per killed | 2.52 | 0.77 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.09 | -0.21 | - | worse, within noise (90% of resamples) |
| bare-hands minutes | 0.75 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -7.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.52 | 0.33 | - | worse, within noise (90% of resamples) |
| army joins fights late | 0.23 | 0.32 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.13 | 17.15 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 0.83 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.86 | 0.89 | - | ok |
| buildings killed unanswered | 0.19 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2700.00 | -3225.00 | - | worse, within noise (62% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.67 | -10.09 | - | worse, within noise (86% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 14.25 | 10.50 | 0.00 | FAIL (worse than release, 94% of resamples) |
| share of started buildings dropped | 0.25 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 2.00 | 5.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.57 | 2.25 | - | ok |
| defence under half its target while buildings die | 0.25 | 0.12 | 0.00 | worse, within noise (90% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.44 | 0.00 | ok |
| wiped bomber runs | 0.75 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.12 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.24 | 7.10 | 0.00 | worse, within noise (61% of resamples) |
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
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.70 | 0.39 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.92 | 0.45 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.35 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.29 | 0.17 | 0.00 | worse, within noise (87% of resamples) |
| ground given up share | 0.32 | 0.23 | 0.00 | worse, within noise (74% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.42 | -1.38 | - | ok |
| advanced lab copies before the gantry | 0.12 | 2.12 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 22.99 | - | worse, within noise (34% of resamples) |
| ground cleared then not built on | 1.12 | 0.75 | 0.00 | worse, within noise (57% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.81 | 0.76 | - | ok |
| army share (neg) | 0.64 | 0.50 | - | ok |
| share of the game stalled on energy | 0.27 | 0.21 | - | worse, within noise (57% of resamples) |
| share of the first 4 minutes stalled on energy | 0.15 | 0.06 | - | worse, within noise (84% of resamples) |
| share of the game stalled on metal | 0.12 | 0.06 | - | worse, within noise (65% of resamples) |
| -log income at 20 | -5.19 | -5.69 | - | worse, within noise (84% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 1.17 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.27 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.25 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.10 | 27.89 | - | ok |
| same costly building started again unpaid /10min | 0.06 | 1.37 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.85 | -4.76 | - | worse, within noise (60% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.19 | - | worse, within noise (62% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 4394.29 | 2159.38 | 0.00 | FAIL (worse than release, 98% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (17)** over 8 games (8 of our seats, 8 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
