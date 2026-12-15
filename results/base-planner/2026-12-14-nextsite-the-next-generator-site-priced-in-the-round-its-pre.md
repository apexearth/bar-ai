<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "nextsite: the next generator site priced in the round its predecessor started; starts charge their energy", "games": 8, "W": 0, "L": 1, "w": 2, "l": 5, "inc20": 0.74, "verdict": "0-1, 7 undecided. Metal at 20 min 280 vs 346 (x0.81, was x0.62), energy 3,637 vs 6,460 (x0.56, was x0.47); advanced solars 13-23 (was ~10), nano turrets 11-25 (was ~12). Cloaked extractors still 12-39, towers 1-6 vs 7-24. Advanced-solar starts within 5 s of the previous: still 0 in every game, so the change did not do what it was meant to; instrumenting."} -->
# nextsite: the next generator site priced in the round its predecessor started; starts charge their energy

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Fable diagnosis: one generator start per kind per planner round (8-22 s), so other free hands took far extractors
- **Result:** 8 games: won 0, lost 1, timeouts ahead 2, behind 5; income at 20 min x0.74 ours/theirs
- **Verdict:** 0-1, 7 undecided. Metal at 20 min 280 vs 346 (x0.81, was x0.62), energy 3,637 vs 6,460 (x0.56, was x0.47); advanced solars 13-23 (was ~10), nano turrets 11-25 (was ~12). Cloaked extractors still 12-39, towers 1-6 vs 7-24. Advanced-solar starts within 5 s of the previous: still 0 in every game, so the change did not do what it was meant to; instrumenting.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+9516603d0da3` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-154929-nextsite
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-154929-nextsite\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-21232 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.62 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+9516603d0da3 | `tournaments/20261214-154929-nextsite/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+9516603d0da3 | `tournaments/20261214-154929-nextsite/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x1.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+9516603d0da3 | `tournaments/20261214-154929-nextsite/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x1.03 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+9516603d0da3 | `tournaments/20261214-154929-nextsite/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | w | 25.0 | x1.07 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+9516603d0da3 | `tournaments/20261214-154929-nextsite/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.30 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+9516603d0da3 | `tournaments/20261214-154929-nextsite/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | L | 17.84 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+9516603d0da3 | `tournaments/20261214-154929-nextsite/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.98 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+9516603d0da3 | `tournaments/20261214-154929-nextsite/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.23 | 3.41 | - | FAIL (worse than release, 95% of resamples) |
| t2->4th moho (min) | 5.86 | 4.68 | 3.00 | worse, within noise (41% of resamples) |
| lab-job leaves/job | 1.00 | 0.56 | 0.00 | worse, within noise (77% of resamples) |
| -income at T2 start | -51.22 | -56.30 | - | worse, within noise (66% of resamples) |
| adv plant frame x | - | 2.72 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.28 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.62 | 0.00 | ok |
| lone t2 con minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 380.68 | 78.18 | 0.00 | ok, short of aim |
| oldest plant order min | 2.30 | 2.15 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.31 | 0.31 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.38 | 3.25 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.67 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.83 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.17 | 0.12 | - | worse, within noise (51% of resamples) |
| second advanced plant framed before the first stood | 0.88 | 0.62 | 0.00 | worse, within noise (80% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.50 | 0.00 | ok |
| ground guns at home by minute 5 | 2.62 | 0.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 5.00 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.26 | 0.13 | - | worse, within noise (88% of resamples) |
| gun metal guarding less than its cost | 0.30 | 0.60 | - | ok |
| raider repeat kills /10min | 14.45 | 8.62 | 0.00 | FAIL (worse than release, 94% of resamples) |
| their mex killed /10min (neg) | -13.75 | -19.19 | - | worse, within noise (74% of resamples) |
| their army / ours, 8-12 min | 0.53 | 0.43 | - | ok |
| lost per killed | 2.12 | 0.93 | - | worse, within noise (82% of resamples) |
| reclaimed / killed (neg) | -0.11 | -0.09 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -4.50 | - | FAIL (worse than release, 95% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.46 | 0.35 | - | worse, within noise (85% of resamples) |
| army joins fights late | 0.23 | 0.31 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.33 | 7.27 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | 0.83 | 0.00 | ok |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.89 | 0.96 | - | ok |
| buildings killed unanswered | 0.19 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.21 | 0.34 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1170.00 | -2555.00 | - | FAIL (worse than release, 92% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.58 | -9.99 | - | worse, within noise (89% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 14.50 | 12.25 | 0.00 | worse, within noise (72% of resamples) |
| share of started buildings dropped | 0.17 | 0.05 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 2.75 | 8.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.12 | 3.50 | - | ok |
| defence under half its target while buildings die | 0.16 | 0.12 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.74 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 6.72 | 5.48 | 0.00 | worse, within noise (61% of resamples) |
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
| nuke volleys that killed nothing | 1.00 | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.83 | 0.59 | - | FAIL (worse than release, 93% of resamples) |
| air kills worth less than the plane | 1.00 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.05 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.43 | 0.00 | ok |
| ground given up share | 0.34 | 0.24 | 0.00 | worse, within noise (82% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.56 | -1.44 | - | ok |
| advanced lab copies before the gantry | 0.12 | 13.50 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.75 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.71 | - | ok |
| army share (neg) | 0.44 | 0.46 | - | ok |
| share of the game stalled on energy | 0.27 | 0.18 | - | worse, within noise (66% of resamples) |
| share of the first 4 minutes stalled on energy | 0.27 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.13 | 0.06 | - | worse, within noise (57% of resamples) |
| -log income at 20 | -5.68 | -5.82 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.92 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.17 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.86 | 31.39 | - | ok |
| same costly building started again unpaid /10min | 0.89 | 0.86 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.43 | -2.32 | - | worse, within noise (65% of resamples) |
| largest unit type, share of army metal | 0.17 | 0.18 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3888.54 | 2224.38 | 0.00 | FAIL (worse than release, 96% of resamples) |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (14)** over 8 games (8 of our seats, 8 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
