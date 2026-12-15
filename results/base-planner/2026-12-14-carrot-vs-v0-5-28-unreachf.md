<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: unreachF", "games": 8, "W": 0, "L": 8, "w": 0, "l": 0, "inc20": null, "verdict": "INVALID: compile error, our AI never ran"} -->
# Carrot vs v0.5.28: unreachF

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Tower not offered at ground the C++ reach veto refused when the probe finds no other
- **Result:** 8 games: won 0, lost 8, timeouts ahead 0, behind 0
- **Verdict:** INVALID. protect_want.as did not compile (const handle passed to ProbedSite), so our seat played without a script; the 0-8 measures nothing.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+4e20823acbbf` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-022541-unreachF
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-022541-unreachF\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-19652 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | L | 0.09 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4e20823acbbf | `tournaments/20261214-022541-unreachF/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | L | 12.54 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4e20823acbbf | `tournaments/20261214-022541-unreachF/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | L | 0.09 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4e20823acbbf | `tournaments/20261214-022541-unreachF/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 11.6 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4e20823acbbf | `tournaments/20261214-022541-unreachF/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | L | 0.08 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4e20823acbbf | `tournaments/20261214-022541-unreachF/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 14.06 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4e20823acbbf | `tournaments/20261214-022541-unreachF/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | L | 0.1 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4e20823acbbf | `tournaments/20261214-022541-unreachF/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 16.07 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4e20823acbbf | `tournaments/20261214-022541-unreachF/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | 2.17 | - | n/a |
| t2->4th moho (min) | - | 1.89 | 3.00 | n/a |
| lab-job leaves/job | - | 0.12 | 0.00 | n/a |
| -income at T2 start | - | -96.94 | - | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | - | 0.60 | 0.00 | n/a |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | 0.00 | 0.00 | n/a |
| lone t2 con minutes | - | 0.00 | 0.00 | n/a |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | - | 1.30 | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 7.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| com minutes on their half | 0.00 | 1.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | - | 0.87 | - | n/a |
| economy metal with no gun reaching it | - | 0.40 | - | n/a |
| gun metal guarding less than its cost | - | 0.13 | - | n/a |
| raider repeat kills /10min | 0.00 | 0.00 | 0.00 | ok |
| their mex killed /10min (neg) | 0.00 | 0.00 | - | ok |
| their army / ours, 8-12 min | - | 0.00 | - | n/a |
| lost per killed | 0.00 | 1.01 | - | ok |
| reclaimed / killed (neg) | - | 0.00 | - | n/a |
| bare-hands minutes | 7.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| mex done by 3 min (neg) | -0.00 | -7.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | - | - | 0.00 | n/a |
| army lost outgunned | - | - | - | n/a |
| army joins fights late | - | 0.03 | - | n/a |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 0.00 | 0.25 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 3.00 | 0.00 | n/a |
| one-way aircraft share of army metal | - | 0.00 | 0.00 | n/a |
| armed units priced with no power | - | 0.00 | 0.00 | n/a |
| buildings killed with the commander away | - | - | - | n/a |
| buildings killed unanswered | - | - | 0.00 | n/a |
| costly building metal lost with the army away | - | - | 0.00 | n/a |
| army off the line | - | 0.14 | - | n/a |
| minutes without a land lab | - | 0.00 | 0.00 | n/a |
| army when the advanced lab starts (neg) | - | -5240.00 | - | n/a |
| advanced lab start minute, non-economy seats (neg) | - | -8.72 | - | n/a |
| own extractors reclaimed | - | 0.00 | 0.00 | n/a |
| frames left unfinished to decay | 0.00 | 1.25 | 0.00 | ok |
| share of started buildings dropped | - | 0.02 | 0.00 | n/a |
| minutes at 200+ metal income with no gantry | - | 2.00 | 0.00 | n/a |
| advanced plants standing before the first gantry | - | 1.50 | - | n/a |
| defence under half its target while buildings die | - | 0.00 | 0.00 | n/a |
| minutes 2-10 without a constructor | 10.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes without a converter | - | 0.00 | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | - | 0.00 | 0.00 | n/a |
| army stuck /10min/1k army | - | 5.41 | 0.00 | n/a |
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
| heavy bombers zeroed before a run | - | 0.00 | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | - | 0.15 | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | - | -1.55 | - | n/a |
| advanced lab copies before the gantry | 0.00 | 3.00 | 0.00 | ok |
| first gantry order minute | 16.00 | 16.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | 0.88 | - | n/a |
| army share (neg) | 1.00 | 0.60 | - | ok |
| share of the game stalled on energy | 0.00 | 0.04 | - | ok |
| share of the first 4 minutes stalled on energy | 0.00 | 0.04 | - | ok |
| share of the game stalled on metal | 0.00 | 0.04 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.50 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | - | 0.00 | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 9.82 | - | ok |
| same costly building started again unpaid /10min | - | 0.00 | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | 0.00 | 0.00 | - | ok |
| largest unit type, share of army metal | - | 0.30 | - | n/a |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (5)** over 4 games (4 of our seats, 4 release seats); 3 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
