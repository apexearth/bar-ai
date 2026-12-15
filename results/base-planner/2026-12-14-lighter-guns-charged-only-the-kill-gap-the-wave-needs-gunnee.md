<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Lighter guns charged only the kill gap the wave needs (gunneed)", "games": 8, "W": 0, "L": 1, "w": 6, "l": 1, "inc20": 1.2, "verdict": "Pending second seeds. 0-1, 7 to time; metal income at 20 367 vs 323 (x1.14, ecobase same seeds x0.85); extractors by 5 8.0 vs 11.8 (7.4); home guns by 5: 2.38 at 320 metal (was 1.75 at 333), so cheaper guns but more of them; army at 12 7,862 vs 8,020"} -->
# Lighter guns charged only the kill gap the wave needs (gunneed)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14: the base builds Beamers right away; the light tower would save the early economy
- **Result:** 8 games: won 0, lost 1, timeouts ahead 6, behind 1; income at 20 min x1.20 ours/theirs
- **Verdict:** Pending second seeds. 0-1, 7 to time; metal income at 20 367 vs 323 (x1.14, ecobase same seeds x0.85); extractors by 5 8.0 vs 11.8 (7.4); home guns by 5: 2.38 at 320 metal (was 1.75 at 333), so cheaper guns but more of them; army at 12 7,862 vs 8,020
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+a1f1b470c23e` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-214250-gunneed
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-214250-gunneed\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-19044 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | w | 25.0 | x1.08 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1f1b470c23e | `tournaments/20261214-214250-gunneed/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.93 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1f1b470c23e | `tournaments/20261214-214250-gunneed/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x0.74 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1f1b470c23e | `tournaments/20261214-214250-gunneed/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 24.67 | x0.57 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1f1b470c23e | `tournaments/20261214-214250-gunneed/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | w | 25.0 | x3.43 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1f1b470c23e | `tournaments/20261214-214250-gunneed/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | w | 25.0 | x1.22 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1f1b470c23e | `tournaments/20261214-214250-gunneed/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x2.63 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1f1b470c23e | `tournaments/20261214-214250-gunneed/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | w | 25.0 | x0.95 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1f1b470c23e | `tournaments/20261214-214250-gunneed/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.87 | 2.78 | - | ok |
| t2->4th moho (min) | 4.97 | 5.52 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.45 | 0.00 | ok, short of aim |
| -income at T2 start | -41.70 | -75.47 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 2.93 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.17 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.75 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 152.60 | 118.67 | 0.00 | ok, short of aim |
| oldest plant order min | 4.30 | 1.97 | - | FAIL (worse than release, 99% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.75 | 0.25 | - | FAIL (worse than release, 97% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.75 | 2.12 | 0.00 | worse, within noise (56% of resamples) |
| extractors with no turret reaching them | 0.59 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.70 | 0.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.15 | 0.12 | - | ok |
| second advanced plant framed before the first stood | 0.50 | 0.38 | 0.00 | worse, within noise (63% of resamples) |
| no anti-air standing when enemy air came | 0.17 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 2.38 | 0.88 | - | worse, within noise (76% of resamples) |
| metal in ground guns at home by minute 5 | 320.00 | 131.88 | - | FAIL (worse than release, 94% of resamples) |
| anti-nukes short of their volley for a minute | - | 0.33 | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.00 | 0.88 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.12 | 0.03 | 0.00 | ok, short of aim |
| plants of ours sent for reclaim | 0.25 | 0.88 | - | ok |
| constructors owed an escort that hold one (neg) | 0.00 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.62 | 0.62 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 113.00 | 108.70 | - | ok |
| economy metal with no gun reaching it | 0.19 | 0.18 | - | ok |
| gun metal guarding less than its cost | 0.33 | 0.60 | - | ok |
| raider repeat kills /10min | 15.26 | 12.71 | 0.00 | worse, within noise (78% of resamples) |
| their mex killed /10min (neg) | -19.32 | -25.42 | - | worse, within noise (86% of resamples) |
| their army / ours, 8-12 min | 0.47 | 0.48 | - | ok |
| lost per killed | 1.15 | 1.66 | - | ok |
| reclaimed / killed (neg) | -0.12 | -0.14 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.40 | - | ok |
| army joins fights late | 0.26 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.52 | 10.89 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | 5.53 | 0.00 | ok |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.90 | 0.96 | - | ok |
| buildings killed unanswered | 0.19 | 0.29 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.28 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1295.00 | -4447.50 | - | FAIL (worse than release, 90% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.08 | -11.65 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.00 | 12.00 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.05 | 0.00 | worse, within noise (78% of resamples) |
| minutes at 200+ metal income with no gantry | 2.50 | 7.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.88 | 3.12 | - | ok |
| defence under half its target while buildings die | 0.32 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.05 | 0.00 | 0.00 | worse, within noise (53% of resamples) |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 4.41 | 5.59 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.30 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.82 | 0.71 | - | worse, within noise (68% of resamples) |
| air kills worth less than the plane | 0.89 | 0.61 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -3.50 | - | FAIL (worse than release, 98% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.05 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.23 | 0.00 | ok |
| ground given up share | 0.30 | 0.31 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.34 | -1.53 | - | worse, within noise (67% of resamples) |
| advanced lab copies before the gantry | 0.25 | 4.12 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.12 | 0.75 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.67 | 0.73 | - | worse, within noise (54% of resamples) |
| army share (neg) | 0.40 | 0.52 | - | worse, within noise (88% of resamples) |
| share of the game stalled on energy | 0.23 | 0.25 | - | ok |
| share of the first 4 minutes stalled on energy | 0.36 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.05 | 0.10 | - | ok |
| -log income at 20 | -5.91 | -5.77 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.10 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.33 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.99 | 26.39 | - | ok |
| same costly building started again unpaid /10min | 0.16 | 0.62 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.07 | -1.51 | - | ok |
| largest unit type, share of army metal | 0.29 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2721.67 | 2172.29 | 0.00 | worse, within noise (58% of resamples) |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (15)** over 8 games (8 of our seats, 8 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
