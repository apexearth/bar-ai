<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "vent8: geo vent shared by every geo; T2 hands grow with the lab's output", "games": 8, "W": 0, "L": 2, "w": 2, "l": 4, "inc20": 0.51, "verdict": "0-2, 6 undecided. Metal at 20 min 217 vs 352, energy 2,715 vs 5,813; advanced solars 9 vs 24, fusion 0 vs 2, T1 cons 36 vs 52. Advanced lab still framed twice in 7/8. Trace (vent, 2 games): lab-first now trails the plan without it by about the lab's own build at 4x; it wins at 16x from minute 7-10, at 8x from 11-12."} -->
# vent8: geo vent shared by every geo; T2 hands grow with the lab's output

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** The T2 plan lost the plain geo to the advanced one and held one T2 constructor for its whole length, so the lab never beat the plan without it
- **Result:** 8 games: won 0, lost 2, timeouts ahead 2, behind 4; income at 20 min x0.51 ours/theirs
- **Verdict:** 0-2, 6 undecided. Metal at 20 min 217 vs 352, energy 2,715 vs 5,813; advanced solars 9 vs 24, fusion 0 vs 2, T1 cons 36 vs 52. Advanced lab still framed twice in 7/8. Trace (vent, 2 games): lab-first now trails the plan without it by about the lab's own build at 4x; it wins at 16x from minute 7-10, at 8x from 11-12.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+5092ee250eb5` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-141355-vent8
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-141355-vent8\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-26548 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.80 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-141355-vent8/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x1.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-141355-vent8/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x0.63 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-141355-vent8/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-141355-vent8/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | w | 25.0 | x0.92 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-141355-vent8/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 22.6 | x0.11 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-141355-vent8/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x0.98 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-141355-vent8/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 23.94 | x0.19 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-141355-vent8/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.39 | 2.64 | - | FAIL (worse than release, 91% of resamples) |
| t2->4th moho (min) | 7.17 | 4.49 | 3.00 | FAIL (worse than release, 98% of resamples) |
| lab-job leaves/job | 0.50 | 0.37 | 0.00 | worse, within noise (48% of resamples) |
| -income at T2 start | -23.95 | -90.16 | - | FAIL (worse than release, 98% of resamples) |
| adv plant frame x | - | 2.54 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.30 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.75 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 479.14 | 37.66 | 0.00 | ok, short of aim |
| oldest plant order min | 3.06 | 1.65 | - | FAIL (worse than release, 95% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.25 | 1.12 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.57 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.80 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.15 | 0.16 | - | ok |
| second advanced plant framed before the first stood | 0.88 | 0.62 | 0.00 | FAIL (worse than release, 90% of resamples) |
| no anti-air standing when enemy air came | 0.14 | 0.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 3.00 | 1.50 | - | worse, within noise (70% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.12 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.18 | 0.16 | - | ok |
| gun metal guarding less than its cost | 0.26 | 0.53 | - | ok |
| raider repeat kills /10min | 13.70 | 8.97 | 0.00 | FAIL (worse than release, 92% of resamples) |
| their mex killed /10min (neg) | -11.45 | -18.73 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.55 | 0.44 | - | ok |
| lost per killed | 1.56 | 1.08 | - | FAIL (worse than release, 92% of resamples) |
| reclaimed / killed (neg) | -0.10 | -0.08 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -2.50 | -4.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.51 | 0.34 | - | FAIL (worse than release, 95% of resamples) |
| army joins fights late | 0.30 | 0.34 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.51 | 11.07 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.18 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.77 | 0.97 | - | ok |
| buildings killed unanswered | 0.14 | 0.31 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.44 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.05 | - | ok |
| minutes without a land lab | 0.11 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -955.00 | -3485.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.24 | -10.37 | - | FAIL (worse than release, 93% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 12.62 | 12.00 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.14 | 0.05 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes at 200+ metal income with no gantry | 0.25 | 8.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.38 | 3.25 | - | ok |
| defence under half its target while buildings die | 0.27 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.74 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.99 | 5.12 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.58 | 0.60 | - | ok |
| air kills worth less than the plane | 1.00 | 0.39 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.64 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.50 | 0.30 | 0.00 | worse, within noise (71% of resamples) |
| ground given up share | 0.30 | 0.24 | 0.00 | worse, within noise (60% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.61 | -1.36 | - | ok |
| advanced lab copies before the gantry | 0.00 | 2.62 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.50 | 0.62 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.68 | - | ok |
| army share (neg) | 0.40 | 0.49 | - | FAIL (worse than release, 98% of resamples) |
| share of the game stalled on energy | 0.37 | 0.20 | - | FAIL (worse than release, 92% of resamples) |
| share of the first 4 minutes stalled on energy | 0.37 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.19 | 0.08 | - | worse, within noise (80% of resamples) |
| -log income at 20 | -5.38 | -5.90 | - | FAIL (worse than release, 96% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.03 | 2.33 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | 0.47 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | 0.38 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.24 | 33.05 | - | ok |
| same costly building started again unpaid /10min | 1.28 | 0.99 | 0.00 | worse, within noise (55% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.19 | -3.69 | - | worse, within noise (75% of resamples) |
| largest unit type, share of army metal | 0.18 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2457.39 | 2064.39 | 0.00 | worse, within noise (49% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (25)** over 8 games (8 of our seats, 8 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
