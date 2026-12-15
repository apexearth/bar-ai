<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "Carrot cfix nano vs v0.5.23: split planner + whole-loss leave + handoff, 1v1 60 min", "games": 12, "W": 2, "L": 10, "w": 0, "l": 0, "inc20": 0.86, "verdict": ""} -->
# Carrot cfix nano vs v0.5.23: split planner + whole-loss leave + handoff, 1v1 60 min

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** The staged planner against v0.5.23. Dropped with its v0.5.28 half.
- **Result:** 12 games: won 2, lost 10, timeouts ahead 0, behind 0; income at 20 min x0.86 ours/theirs
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+23ebe07218b0` (12 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 60 min
- **Runs:** tournaments\20261213-163136-cfix-n-v0523-Cortex, tournaments\20261213-172148-cfix-n-v0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Carrot Mountains v2.0 --minutes 60 --seed 8311 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-163136-cfix-n-v0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-31604 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Cortex | 8311 | 0 | L | 22.6 | x0.54 | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-n-v0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Cortex | 8311 | 1 | L | 23.32 | x0.22 | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-n-v0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Cortex | 8312 | 0 | L | 30.33 | x0.70 | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-n-v0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Cortex | 8312 | 1 | L | 35.86 | x0.64 | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-n-v0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Cortex | 8313 | 0 | W | 31.57 | x2.67 | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-n-v0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Cortex | 8313 | 1 | L | 36.84 | x0.97 | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-n-v0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8311 | 0 | L | 47.35 | x1.52 | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-172148-cfix-n-v0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8311 | 1 | L | 41.81 | x1.14 | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-172148-cfix-n-v0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Carrot_Mountains_v2.0` |
| 8 | Carrot Mountains v2.0 | Armada | 8312 | 0 | W | 9.17 | - | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-172148-cfix-n-v0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 9 | Carrot Mountains v2.0 | Armada | 8312 | 1 | L | 16.88 | - | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-172148-cfix-n-v0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Carrot_Mountains_v2.0` |
| 10 | Carrot Mountains v2.0 | Armada | 8313 | 0 | L | 37.54 | x1.14 | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-172148-cfix-n-v0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 11 | Carrot Mountains v2.0 | Armada | 8313 | 1 | L | 29.21 | x0.83 | 7f1d6f0942+23ebe07218b0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-172148-cfix-n-v0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.87 | 2.73 | - | ok |
| t2->4th moho (min) | 4.59 | 5.55 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.54 | 0.43 | 0.00 | worse, within noise (68% of resamples) |
| adv plant frame x | 6.30 | 2.11 | 1.50 | FAIL (worse than release, 99% of resamples) |
| near-done /10k built | 0.00 | 0.52 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.73 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.18 | 0.00 | ok |
| base lost /covered min | 2301.15 | 68.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 2.92 | 3.55 | - | ok |
| no t2 by minute 20 | 0.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.12 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.25 | 2.58 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.71 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.29 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.53 | 0.44 | - | ok |
| raider repeat kills /10min | 28.94 | 14.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -19.18 | -38.85 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.45 | 0.80 | - | ok |
| lost per killed | 3.01 | 0.78 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.13 | -0.08 | - | ok |
| bare-hands minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -7.00 | - | worse, within noise (78% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.44 | - | ok |
| army joins fights late | 0.28 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 11.70 | 14.44 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 5.95 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.87 | 0.93 | - | ok |
| buildings killed unanswered | 0.35 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| costly building metal lost with the army away | 0.33 | 0.20 | 0.00 | worse, within noise (75% of resamples) |
| army off the line | 0.06 | 0.11 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1890.00 | -1400.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.49 | -6.70 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 29.08 | 19.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.19 | 0.06 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 11.50 | 7.00 | 0.00 | FAIL (worse than release, 95% of resamples) |
| advanced plants standing before the first gantry | 3.64 | 2.45 | - | worse, within noise (73% of resamples) |
| defence under half its target while buildings die | 0.29 | 0.16 | 0.00 | worse, within noise (74% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.66 | 0.00 | 0.00 | worse, within noise (87% of resamples) |
| wiped bomber runs | 0.39 | 0.07 | 0.00 | FAIL (worse than release, 95% of resamples) |
| runs turned back | 0.00 | 0.17 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.17 | 0.00 | ok |
| army stuck /10min/1k army | 5.24 | 2.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| nuke volleys that killed nothing | - | 0.03 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 2.50 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.71 | 0.62 | - | FAIL (worse than release, 99% of resamples) |
| air kills worth less than the plane | 0.54 | 0.70 | - | ok |
| strike wing size at first contact (neg) | -3.50 | -4.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.35 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.22 | 0.23 | 0.00 | ok, short of aim |
| ground given up share | 0.36 | 0.36 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.58 | -1.73 | - | worse, within noise (73% of resamples) |
| advanced lab copies before the gantry | 1.27 | 2.09 | 0.00 | ok, short of aim |
| first gantry order minute | 30.00 | 22.84 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.75 | 0.92 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.59 | - | ok |
| army share (neg) | 0.51 | 0.47 | - | ok |
| share of the game stalled on energy | 0.36 | 0.36 | - | ok |
| share of the game stalled on metal | 0.04 | 0.09 | - | ok |
| -log income at 20 | -5.58 | -5.70 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 10.73 | 4.33 | - | FAIL (worse than release, 100% of resamples) |
| heaviest units standing idle, longest min | - | 1.88 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.17 | 2.04 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.58 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | 0.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 6.55 | 42.09 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.79 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.17 | -8.44 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3748.24 | 5782.58 | 0.00 | ok, short of aim |
| games won or ahead | 0.17 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (20)** over 6 games (12 of our seats, 12 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
