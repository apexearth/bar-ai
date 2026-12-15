<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: askHand", "games": 8, "W": 0, "L": 4, "w": 0, "l": 4, "inc20": 0.59, "verdict": "0-4, 4 undecided; outlying extractors bare 0.85 (was 0.89; release 0.27): did not move the decision; the defence row is clamped at x2 while at 0% of a 22% target, first tower at 10.7 min"} -->
# Carrot vs v0.5.28: askHand

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Tower, radar and anti-air sites asked from every constructor where it stands, not one per type (his 12-14 ruling: the hands that build outlying extractors guard them)
- **Result:** 8 games: won 0, lost 4, timeouts ahead 0, behind 4; income at 20 min x0.59 ours/theirs
- **Verdict:** 0-4, 4 undecided; outlying extractors bare 0.85 (was 0.89; release 0.27): did not move the decision; the defence row is clamped at x2 while at 0% of a 22% target, first tower at 10.7 min
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+63cff6027589` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-080311-askHand
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-080311-askHand\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-11540 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x1.20 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63cff6027589 | `tournaments/20261214-080311-askHand/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.50 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63cff6027589 | `tournaments/20261214-080311-askHand/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x1.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63cff6027589 | `tournaments/20261214-080311-askHand/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 20.52 | x0.17 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63cff6027589 | `tournaments/20261214-080311-askHand/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x1.09 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63cff6027589 | `tournaments/20261214-080311-askHand/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 21.93 | x0.32 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63cff6027589 | `tournaments/20261214-080311-askHand/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | L | 16.53 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63cff6027589 | `tournaments/20261214-080311-askHand/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 16.53 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63cff6027589 | `tournaments/20261214-080311-askHand/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.33 | 2.22 | - | worse, within noise (89% of resamples) |
| t2->4th moho (min) | 5.65 | 5.56 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.75 | 0.38 | 0.00 | worse, within noise (69% of resamples) |
| -income at T2 start | -86.54 | -71.23 | - | ok |
| adv plant frame x | - | 2.67 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.31 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.75 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 965.08 | 76.55 | 0.00 | worse, within noise (86% of resamples) |
| oldest plant order min | 3.00 | 2.31 | - | ok |
| no t2 by minute 20 | 0.17 | 0.00 | - | worse, within noise (66% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 4.50 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.25 | 0.00 | 0.00 | FAIL (worse than release, 91% of resamples) |
| mex lost to ticks by 10 min | 4.88 | 4.75 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.75 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.85 | 0.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.38 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.58 | 0.54 | - | ok |
| raider repeat kills /10min | 14.86 | 9.31 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -15.42 | -18.44 | - | worse, within noise (64% of resamples) |
| their army / ours, 8-12 min | 0.45 | 0.61 | - | ok |
| lost per killed | 2.50 | 0.83 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.15 | -0.17 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -7.00 | - | FAIL (worse than release, 96% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.47 | - | ok |
| army joins fights late | 0.28 | 0.35 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.96 | 10.81 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.92 | 0.91 | - | ok |
| buildings killed unanswered | 0.15 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.25 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -4035.00 | -3265.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.25 | -9.34 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.12 | 12.38 | 0.00 | worse, within noise (66% of resamples) |
| share of started buildings dropped | 0.26 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 5.00 | 5.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.57 | 2.38 | - | ok |
| defence under half its target while buildings die | 0.39 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.41 | 0.00 | 0.00 | worse, within noise (69% of resamples) |
| wiped bomber runs | 0.00 | 0.22 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.23 | 6.72 | 0.00 | worse, within noise (68% of resamples) |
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
| air metal lost, share of air trade | 0.81 | 0.39 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.81 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -3.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.35 | 0.24 | 0.00 | worse, within noise (62% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.07 | 0.23 | 0.00 | ok, short of aim |
| ground given up share | 0.23 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.49 | -1.20 | - | ok |
| advanced lab copies before the gantry | 0.00 | 1.50 | 0.00 | ok |
| first gantry order minute | 22.00 | 19.80 | - | worse, within noise (75% of resamples) |
| ground cleared then not built on | 0.12 | 0.38 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.72 | - | ok |
| army share (neg) | 0.59 | 0.49 | - | ok |
| share of the game stalled on energy | 0.26 | 0.20 | - | worse, within noise (54% of resamples) |
| share of the first 4 minutes stalled on energy | 0.09 | 0.06 | - | ok |
| share of the game stalled on metal | 0.12 | 0.04 | - | worse, within noise (70% of resamples) |
| -log income at 20 | -5.44 | -5.63 | - | worse, within noise (56% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.20 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.39 | 25.73 | - | ok |
| same costly building started again unpaid /10min | 0.05 | 0.39 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.25 | -2.83 | - | ok |
| largest unit type, share of army metal | 0.21 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3753.54 | 2146.38 | 0.00 | FAIL (worse than release, 96% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (14)** over 8 games (8 of our seats, 8 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
