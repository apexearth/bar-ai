<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "cheaphand: an open extractor spot risks the cheapest hand that can start it", "games": 8, "W": 0, "L": 3, "w": 2, "l": 3, "inc20": 0.74, "verdict": "0-3, 5 undecided. Cloaked extractors 15-29 -> 0 per seat (decision moved). Metal at 20 min 261 vs 343 (x0.76, was x0.67), energy 4,101 vs 6,476 (x0.63). Still behind: advanced solars 6-29 vs 14-33, nano turrets 10-28 vs 17-50, lab metal by min 14 6.8k vs 4.6k."} -->
# cheaphand: an open extractor spot risks the cheapest hand that can start it

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Plain extractors carried the commander's 2,700 metal of trip risk (t 2,004 vs the cloaked one's 250); 15-29 cloaked extractors per seat by minute 20
- **Result:** 8 games: won 0, lost 3, timeouts ahead 2, behind 3; income at 20 min x0.74 ours/theirs
- **Verdict:** 0-3, 5 undecided. Cloaked extractors 15-29 -> 0 per seat (decision moved). Metal at 20 min 261 vs 343 (x0.76, was x0.67), energy 4,101 vs 6,476 (x0.63). Still behind: advanced solars 6-29 vs 14-33, nano turrets 10-28 vs 17-50, lab metal by min 14 6.8k vs 4.6k.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+4402b0ee2b39` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-162954-cheaphand
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-162954-cheaphand\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-53972 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.63 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4402b0ee2b39 | `tournaments/20261214-162954-cheaphand/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | L | 23.31 | x0.18 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4402b0ee2b39 | `tournaments/20261214-162954-cheaphand/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | L | 19.72 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4402b0ee2b39 | `tournaments/20261214-162954-cheaphand/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.53 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4402b0ee2b39 | `tournaments/20261214-162954-cheaphand/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x1.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4402b0ee2b39 | `tournaments/20261214-162954-cheaphand/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 18.43 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4402b0ee2b39 | `tournaments/20261214-162954-cheaphand/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x3.23 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4402b0ee2b39 | `tournaments/20261214-162954-cheaphand/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | w | 25.0 | x0.70 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4402b0ee2b39 | `tournaments/20261214-162954-cheaphand/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.32 | 2.53 | - | worse, within noise (82% of resamples) |
| t2->4th moho (min) | 5.27 | 4.71 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.67 | 0.44 | 0.00 | worse, within noise (63% of resamples) |
| -income at T2 start | -33.42 | -77.88 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | 3.77 | 3.26 | 1.50 | worse, within noise (69% of resamples) |
| near-done /10k built | 0.00 | 0.36 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.25 | 0.00 | ok |
| lone t2 con minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 127.00 | 32.84 | 0.00 | ok, short of aim |
| oldest plant order min | 2.39 | 2.02 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.38 | 0.00 | - | ok |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| mex lost to ticks by 10 min | 3.62 | 1.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.65 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.85 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.12 | 0.14 | - | ok |
| second advanced plant framed before the first stood | 0.50 | 0.50 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 2.75 | 1.75 | - | ok |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.15 | 0.16 | - | ok |
| gun metal guarding less than its cost | 0.29 | 0.55 | - | ok |
| raider repeat kills /10min | 15.48 | 7.16 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -12.02 | -22.89 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.54 | 0.40 | - | ok |
| lost per killed | 1.95 | 1.26 | - | FAIL (worse than release, 92% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.09 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -2.00 | -5.00 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.44 | - | ok |
| army joins fights late | 0.31 | 0.35 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.33 | 6.27 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.17 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.87 | 0.95 | - | ok |
| buildings killed unanswered | 0.20 | 0.24 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.38 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.08 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1375.00 | -3802.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.41 | -9.63 | - | FAIL (worse than release, 99% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 16.00 | 10.50 | 0.00 | FAIL (worse than release, 95% of resamples) |
| share of started buildings dropped | 0.18 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 1.75 | 7.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.00 | 3.25 | - | ok |
| defence under half its target while buildings die | 0.31 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.57 | -0.04 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.25 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.17 | 6.37 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.33 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.50 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 1.00 | 0.59 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | - | 0.69 | - | n/a |
| strike wing size at first contact (neg) | - | -2.50 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.03 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | - | 0.54 | 0.00 | n/a |
| ground given up share | 0.26 | 0.28 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.32 | -1.65 | - | worse, within noise (82% of resamples) |
| advanced lab copies before the gantry | 0.12 | 2.38 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 22.38 | - | worse, within noise (33% of resamples) |
| ground cleared then not built on | 0.12 | 0.25 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.67 | 0.76 | - | worse, within noise (77% of resamples) |
| army share (neg) | 0.39 | 0.49 | - | FAIL (worse than release, 97% of resamples) |
| share of the game stalled on energy | 0.34 | 0.14 | - | FAIL (worse than release, 96% of resamples) |
| share of the first 4 minutes stalled on energy | 0.22 | 0.07 | - | FAIL (worse than release, 91% of resamples) |
| share of the game stalled on metal | 0.20 | 0.06 | - | FAIL (worse than release, 94% of resamples) |
| -log income at 20 | -5.57 | -5.98 | - | worse, within noise (76% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.56 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 1.17 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.57 | 31.97 | - | ok |
| same costly building started again unpaid /10min | 1.66 | 0.70 | 0.00 | FAIL (worse than release, 94% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.22 | -2.44 | - | worse, within noise (82% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2114.93 | 1831.27 | 0.00 | worse, within noise (54% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (21)** over 8 games (8 of our seats, 8 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
