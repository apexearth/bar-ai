<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: splitClaim", "games": 8, "W": 0, "L": 3, "w": 0, "l": 5, "inc20": 0.58, "verdict": "0-3, 5 undecided; turrets standing 6.5/11.6/22.0 at min 8/12/20 (release 14.9/26.9/35.3); outlying extractors bare 0.85 (release 0.23); outlying guards still read 1.5 raids per 1000 s against the wall model's 8-27"} -->
# Carrot vs v0.5.28: splitClaim

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** A defence site's two claims priced apart: what stands in its reach against the raid that stake invites, what it shields behind it against the wave that stake invites (replaces stakeWave's one threat sized by both); on top of askHand + unclamp + catScale
- **Result:** 8 games: won 0, lost 3, timeouts ahead 0, behind 5; income at 20 min x0.58 ours/theirs
- **Verdict:** 0-3, 5 undecided; turrets standing 6.5/11.6/22.0 at min 8/12/20 (release 14.9/26.9/35.3); outlying extractors bare 0.85 (release 0.23); outlying guards still read 1.5 raids per 1000 s against the wall model's 8-27
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+633c7d228ea3` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-091135-splitClaim
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-091135-splitClaim\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-33120 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.59 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+633c7d228ea3 | `tournaments/20261214-091135-splitClaim/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x1.26 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+633c7d228ea3 | `tournaments/20261214-091135-splitClaim/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x0.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+633c7d228ea3 | `tournaments/20261214-091135-splitClaim/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 24.1 | x0.28 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+633c7d228ea3 | `tournaments/20261214-091135-splitClaim/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x1.62 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+633c7d228ea3 | `tournaments/20261214-091135-splitClaim/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 19.31 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+633c7d228ea3 | `tournaments/20261214-091135-splitClaim/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | L | 20.75 | x0.42 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+633c7d228ea3 | `tournaments/20261214-091135-splitClaim/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.32 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+633c7d228ea3 | `tournaments/20261214-091135-splitClaim/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.56 | 2.04 | - | FAIL (worse than release, 95% of resamples) |
| t2->4th moho (min) | 9.22 | 6.42 | 3.00 | worse, within noise (82% of resamples) |
| lab-job leaves/job | 0.67 | 0.43 | 0.00 | FAIL (worse than release, 90% of resamples) |
| -income at T2 start | -47.16 | -84.56 | - | worse, within noise (89% of resamples) |
| adv plant frame x | - | 3.09 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.35 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.38 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 123.54 | 62.88 | 0.00 | ok, short of aim |
| oldest plant order min | 1.82 | 1.54 | - | ok |
| no t2 by minute 20 | 0.14 | 0.00 | - | worse, within noise (66% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.88 | 0.00 | - | worse, within noise (89% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 5.75 | 2.25 | 0.00 | FAIL (worse than release, 95% of resamples) |
| extractors with no turret reaching them | 0.70 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.85 | 0.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.28 | 0.11 | - | FAIL (worse than release, 96% of resamples) |
| gun metal guarding less than its cost | 0.47 | 0.58 | - | ok |
| raider repeat kills /10min | 17.99 | 8.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -12.60 | -21.45 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.50 | 0.54 | - | ok |
| lost per killed | 1.94 | 0.92 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.14 | -0.15 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -6.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.47 | 0.44 | - | ok |
| army joins fights late | 0.29 | 0.31 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.93 | 7.54 | - | worse, within noise (55% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 3.37 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.81 | 0.95 | - | ok |
| buildings killed unanswered | 0.16 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2367.50 | -4250.00 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.44 | -10.05 | - | worse, within noise (86% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 16.50 | 10.38 | 0.00 | FAIL (worse than release, 91% of resamples) |
| share of started buildings dropped | 0.22 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 3.25 | 8.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.38 | 3.38 | - | ok |
| defence under half its target while buildings die | 0.28 | 0.05 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.00 | 0.28 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.37 | 5.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| nuke volleys that killed nothing | - | 1.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.72 | 0.42 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.78 | 0.43 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -3.00 | - | FAIL (worse than release, 96% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.21 | 0.05 | 0.00 | FAIL (worse than release, 98% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.34 | 0.23 | 0.00 | worse, within noise (86% of resamples) |
| ground given up share | 0.31 | 0.18 | 0.00 | FAIL (worse than release, 95% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.25 | -1.42 | - | worse, within noise (65% of resamples) |
| advanced lab copies before the gantry | 0.38 | 7.00 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.62 | 0.75 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.75 | - | ok |
| army share (neg) | 0.57 | 0.54 | - | ok |
| share of the game stalled on energy | 0.27 | 0.15 | - | FAIL (worse than release, 92% of resamples) |
| share of the first 4 minutes stalled on energy | 0.27 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.10 | 0.04 | - | worse, within noise (64% of resamples) |
| -log income at 20 | -5.10 | -5.63 | - | worse, within noise (90% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.47 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.18 | 30.77 | - | ok |
| same costly building started again unpaid /10min | 0.06 | 0.28 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.64 | -4.53 | - | FAIL (worse than release, 96% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.18 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3518.75 | 3166.74 | 0.00 | worse, within noise (64% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (24)** over 8 games (8 of our seats, 8 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
