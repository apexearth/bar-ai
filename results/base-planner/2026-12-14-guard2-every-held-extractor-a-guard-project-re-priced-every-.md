<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "guard2: every held extractor a guard project (re-priced every 4th round)", "games": 8, "W": 0, "L": 2, "w": 1, "l": 5, "inc20": 0.49, "verdict": "0-2, 6 undecided. REVERTED. Uncovered extractors 68% -> 56% (release 28%), outlying 85% -> 77%, but extractors lost by 20 min 350 -> 383 (release 177), repeats 245 -> 265; metal at 20 min x0.64 (was x0.90), energy x0.49. More guns did not stop the losses."} -->
# guard2: every held extractor a guard project (re-priced every 4th round)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14: extractors with no turret protection. Only 9 guns in 8 games stood for extractors; 245 extractors lost on spots already lost
- **Result:** 8 games: won 0, lost 2, timeouts ahead 1, behind 5; income at 20 min x0.49 ours/theirs
- **Verdict:** 0-2, 6 undecided. REVERTED. Uncovered extractors 68% -> 56% (release 28%), outlying 85% -> 77%, but extractors lost by 20 min 350 -> 383 (release 177), repeats 245 -> 265; metal at 20 min x0.64 (was x0.90), energy x0.49. More guns did not stop the losses.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+6f4070676c8c` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-170143-guard2
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-170143-guard2\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-41112 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.98 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+6f4070676c8c | `tournaments/20261214-170143-guard2/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.49 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+6f4070676c8c | `tournaments/20261214-170143-guard2/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | L | 21.72 | x0.24 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+6f4070676c8c | `tournaments/20261214-170143-guard2/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 21.73 | x0.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+6f4070676c8c | `tournaments/20261214-170143-guard2/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | w | 25.0 | x2.92 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+6f4070676c8c | `tournaments/20261214-170143-guard2/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.64 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+6f4070676c8c | `tournaments/20261214-170143-guard2/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x1.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+6f4070676c8c | `tournaments/20261214-170143-guard2/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.39 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+6f4070676c8c | `tournaments/20261214-170143-guard2/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.89 | 3.10 | - | ok |
| t2->4th moho (min) | 6.59 | 6.36 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.25 | 0.41 | 0.00 | ok, short of aim |
| -income at T2 start | -24.28 | -77.90 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 3.63 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.13 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.38 | 0.00 | ok |
| lone t2 con minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 95.00 | 51.28 | 0.00 | ok, short of aim |
| oldest plant order min | 3.03 | 1.66 | - | worse, within noise (67% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.38 | 0.38 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 3.62 | 1.50 | 0.00 | FAIL (worse than release, 91% of resamples) |
| extractors with no turret reaching them | 0.56 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.77 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.18 | 0.16 | - | ok |
| second advanced plant framed before the first stood | 0.62 | 0.62 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 3.00 | 2.62 | - | ok |
| anti-nukes short of their volley for a minute | - | 0.00 | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.00 | 0.38 | 0.00 | FAIL (worse than release, 94% of resamples) |
| fusions short of the opponent at minute 20 | 1.50 | 0.25 | 0.00 | worse, within noise (84% of resamples) |
| economy metal with no gun reaching it | 0.17 | 0.17 | - | ok |
| gun metal guarding less than its cost | 0.33 | 0.64 | - | ok |
| raider repeat kills /10min | 18.85 | 9.21 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -10.17 | -24.30 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.65 | 0.40 | - | ok |
| lost per killed | 1.60 | 1.12 | - | worse, within noise (70% of resamples) |
| reclaimed / killed (neg) | -0.12 | -0.10 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.37 | - | ok |
| army joins fights late | 0.24 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.84 | 10.95 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 0.60 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.86 | 0.89 | - | ok |
| buildings killed unanswered | 0.24 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.21 | 0.27 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -982.50 | -3880.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.18 | -10.59 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.12 | 11.00 | 0.00 | worse, within noise (78% of resamples) |
| share of started buildings dropped | 0.15 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 1.50 | 7.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.88 | 3.25 | - | ok |
| defence under half its target while buildings die | 0.24 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.42 | 0.41 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.50 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 4.77 | 5.88 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 1.00 | 1.00 | - | ok |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.38 | 0.51 | - | ok |
| air kills worth less than the plane | 0.85 | 0.51 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.50 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 1.00 | 0.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.34 | 0.26 | 0.00 | worse, within noise (74% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.58 | -1.57 | - | ok |
| advanced lab copies before the gantry | 0.00 | 2.62 | 0.00 | ok |
| first gantry order minute | 24.00 | 23.09 | - | ok |
| ground cleared then not built on | 0.62 | 1.38 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.76 | - | ok |
| army share (neg) | 0.44 | 0.52 | - | worse, within noise (84% of resamples) |
| share of the game stalled on energy | 0.31 | 0.20 | - | worse, within noise (86% of resamples) |
| share of the first 4 minutes stalled on energy | 0.26 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.15 | 0.07 | - | worse, within noise (70% of resamples) |
| -log income at 20 | -5.39 | -5.92 | - | worse, within noise (88% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.46 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.58 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.94 | 26.08 | - | ok |
| same costly building started again unpaid /10min | 0.84 | 0.42 | 0.00 | worse, within noise (69% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.83 | -2.43 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.17 | - | worse, within noise (84% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2964.12 | 1647.29 | 0.00 | FAIL (worse than release, 96% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 8 games (8 of our seats, 8 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
