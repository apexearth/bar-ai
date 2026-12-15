<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "helpshare: a help is a share of the same building; past the crew it moves the income share from the running work", "games": 8, "W": 0, "L": 2, "w": 2, "l": 4, "inc20": 1.08, "verdict": "0-2, 6 undecided. Metal at 20 min 307 vs 290 (x1.06, first time ahead; was x0.90), energy 4,696 vs 5,685 (x0.83, was x0.94). Contract: fusions short of the opponent 1.43 (was 0.57), seconds a fusion takes 147 vs 104 (was 141 vs 127)."} -->
# helpshare: a help is a share of the same building; past the crew it moves the income share from the running work

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14: make the T1 constructors help the fusion instead of raising solars
- **Result:** 8 games: won 0, lost 2, timeouts ahead 2, behind 4; income at 20 min x1.08 ours/theirs
- **Verdict:** 0-2, 6 undecided. Metal at 20 min 307 vs 290 (x1.06, first time ahead; was x0.90), energy 4,696 vs 5,685 (x0.83, was x0.94). Contract: fusions short of the opponent 1.43 (was 0.57), seconds a fusion takes 147 vs 104 (was 141 vs 127).
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+366766945e68` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-171650-helpshare
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-171650-helpshare\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-32480 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | w | 25.0 | x1.63 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+366766945e68 | `tournaments/20261214-171650-helpshare/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x1.00 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+366766945e68 | `tournaments/20261214-171650-helpshare/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x0.92 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+366766945e68 | `tournaments/20261214-171650-helpshare/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.93 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+366766945e68 | `tournaments/20261214-171650-helpshare/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x1.31 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+366766945e68 | `tournaments/20261214-171650-helpshare/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 13.7 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+366766945e68 | `tournaments/20261214-171650-helpshare/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x0.86 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+366766945e68 | `tournaments/20261214-171650-helpshare/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 19.4 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+366766945e68 | `tournaments/20261214-171650-helpshare/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.86 | 2.36 | - | worse, within noise (34% of resamples) |
| t2->4th moho (min) | 4.30 | 5.46 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -51.47 | -77.79 | - | FAIL (worse than release, 94% of resamples) |
| adv plant frame x | - | 3.39 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.19 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.71 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 81.19 | 68.99 | 0.00 | ok, short of aim |
| oldest plant order min | 3.44 | 1.43 | - | FAIL (worse than release, 99% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.88 | 0.06 | - | worse, within noise (64% of resamples) |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| mex lost to ticks by 10 min | 3.12 | 1.50 | 0.00 | worse, within noise (75% of resamples) |
| extractors with no turret reaching them | 0.60 | 0.21 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.73 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.16 | 0.11 | - | worse, within noise (56% of resamples) |
| second advanced plant framed before the first stood | 0.75 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.00 | - | 0.00 | n/a |
| ground guns at home by minute 5 | 2.38 | 1.88 | - | ok |
| anti-nukes short of their volley for a minute | - | 0.25 | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.88 | 0.25 | 0.00 | FAIL (worse than release, 93% of resamples) |
| fusions short of the opponent at minute 20 | 1.43 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 147.19 | 103.77 | - | worse, within noise (68% of resamples) |
| economy metal with no gun reaching it | 0.20 | 0.11 | - | ok |
| gun metal guarding less than its cost | 0.29 | 0.53 | - | ok |
| raider repeat kills /10min | 15.54 | 12.31 | 0.00 | worse, within noise (82% of resamples) |
| their mex killed /10min (neg) | -15.68 | -25.19 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.53 | 0.37 | - | ok |
| lost per killed | 1.69 | 1.25 | - | worse, within noise (63% of resamples) |
| reclaimed / killed (neg) | -0.10 | -0.17 | - | worse, within noise (80% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.34 | - | worse, within noise (68% of resamples) |
| army joins fights late | 0.28 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.11 | 10.09 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.92 | 0.95 | - | ok |
| buildings killed unanswered | 0.25 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.24 | 0.26 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.08 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1725.00 | -3510.00 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.81 | -11.17 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.88 | 10.38 | 0.00 | worse, within noise (88% of resamples) |
| share of started buildings dropped | 0.15 | 0.04 | 0.00 | FAIL (worse than release, 94% of resamples) |
| minutes at 200+ metal income with no gantry | 1.25 | 5.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.88 | 2.75 | - | ok |
| defence under half its target while buildings die | 0.17 | 0.08 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.79 | 0.39 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.50 | 0.00 | n/a |
| runs turned back | - | 0.00 | 0.00 | n/a |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 3.64 | 5.07 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.00 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.25 | 1.00 | - | ok |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | - | 0.55 | - | n/a |
| air kills worth less than the plane | - | 0.69 | - | n/a |
| strike wing size at first contact (neg) | - | -2.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.53 | 0.00 | n/a |
| ground given up share | 0.36 | 0.26 | 0.00 | FAIL (worse than release, 99% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.59 | -1.34 | - | ok |
| advanced lab copies before the gantry | 0.00 | 2.14 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.25 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.67 | - | ok |
| army share (neg) | 0.44 | 0.47 | - | worse, within noise (45% of resamples) |
| share of the game stalled on energy | 0.23 | 0.13 | - | FAIL (worse than release, 98% of resamples) |
| share of the first 4 minutes stalled on energy | 0.19 | 0.06 | - | FAIL (worse than release, 94% of resamples) |
| share of the game stalled on metal | 0.07 | 0.02 | - | worse, within noise (55% of resamples) |
| -log income at 20 | -5.77 | -5.62 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.89 | 0.25 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.21 | 28.61 | - | ok |
| same costly building started again unpaid /10min | 0.62 | 0.16 | 0.00 | worse, within noise (82% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.12 | -1.58 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2591.46 | 2397.22 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (15)** over 8 games (8 of our seats, 8 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
