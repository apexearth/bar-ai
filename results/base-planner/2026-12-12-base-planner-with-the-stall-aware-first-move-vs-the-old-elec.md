<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Base planner with the stall-aware first move vs the old election, two seed sets", "games": 24, "W": 1, "L": 2, "w": 8, "l": 13, "inc20": 0.74, "verdict": "Seeds 801: metal at min 24 planner 41.0k vs old 38.7k (pn11-old), mohos 3.1 vs 2.0. Seeds 901: planner 35.0k vs old 44.2k, mohos 2.8 vs 4.1, T2 labs 0.8 vs 1.4. Pooled the planner is ~8% behind the old election on economy; it lost 2 of 16 games, the old election 4 of 16. Not ready to replace the old election."} -->
# Base planner with the stall-aware first move vs the old election, two seed sets

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** pn19 = planner (stranded orders released, stall interrupt for the commander only) plus: in a hard stall the ETA ladder feeds the first move from the energy surplus (planner on only). pnold = apex_planner=0 on the same build. Seeds 801 and 901, Glacier Pass + Mithril, Cortex mirror, 25 min, BARb +0.
- **Result:** 24 games: won 1, lost 2, timeouts ahead 8, behind 13; income at 20 min x0.74 ours/theirs
- **Verdict:** Seeds 801: metal at min 24 planner 41.0k vs old 38.7k (pn11-old), mohos 3.1 vs 2.0. Seeds 901: planner 35.0k vs old 44.2k, mohos 2.8 vs 4.1, T2 labs 0.8 vs 1.4. Pooled the planner is ~8% behind the old election on economy; it lost 2 of 16 games, the old election 4 of 16. Not ready to replace the old election.
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+084a7891fe45` (24 games); BARb-stable-hard = `?` (24 games)
- **Maps:** Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-042659-pn19-801, tournaments\20261212-043912-pn19b-901, tournaments\20261212-044511-pnold-901
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Glacier Pass 1.2 --minutes 25 --seed 801 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-042659-pn19-801\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-54124 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 801 | 0 | l | 25.0 | x0.64 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-042659-pn19-801/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 1 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | L | 23.43 | x0.02 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-042659-pn19-801/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 2 | Glacier Pass 1.2 | Cortex | 801 | 1 | w | 25.0 | x6.18 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-042659-pn19-801/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 3 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | W | 24.18 | x1.71 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-042659-pn19-801/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 4 | Glacier Pass 1.2 | Cortex | 802 | 0 | w | 25.0 | x2.97 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-042659-pn19-801/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.29 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-042659-pn19-801/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 6 | Glacier Pass 1.2 | Cortex | 802 | 1 | l | 25.0 | x2.41 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-042659-pn19-801/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | l | 25.0 | x0.05 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-042659-pn19-801/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Glacier Pass 1.2 | Cortex | 901 | 0 | L | 24.96 | x3.57 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-043912-pn19b-901/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 9 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | l | 25.0 | x0.57 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-043912-pn19b-901/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 10 | Glacier Pass 1.2 | Cortex | 901 | 1 | l | 25.0 | x0.27 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-043912-pn19b-901/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 11 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | l | 25.0 | x0.85 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-043912-pn19b-901/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 12 | Glacier Pass 1.2 | Cortex | 902 | 0 | w | 25.0 | x0.44 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-043912-pn19b-901/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 13 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | l | 25.0 | x0.25 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-043912-pn19b-901/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 14 | Glacier Pass 1.2 | Cortex | 902 | 1 | w | 25.0 | x2.44 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-043912-pn19b-901/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 15 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | l | 25.0 | x0.09 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-043912-pn19b-901/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 16 | Glacier Pass 1.2 | Cortex | 901 | 0 | w | 25.0 | x1.11 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-044511-pnold-901/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 17 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | l | 25.0 | x2.84 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-044511-pnold-901/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 18 | Glacier Pass 1.2 | Cortex | 901 | 1 | l | 25.0 | x1.18 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-044511-pnold-901/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 19 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | w | 25.0 | x0.77 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-044511-pnold-901/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Glacier Pass 1.2 | Cortex | 902 | 0 | w | 25.0 | x3.38 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-044511-pnold-901/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 21 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | l | 25.0 | x0.55 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-044511-pnold-901/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 22 | Glacier Pass 1.2 | Cortex | 902 | 1 | l | 25.0 | x0.62 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-044511-pnold-901/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 23 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | w | 25.0 | x0.97 | 7f1d6f0942+084a7891fe45, ? | `tournaments/20261212-044511-pnold-901/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.43 | 7.26 | - | ok |
| t2->4th moho (min) | 8.08 | 7.26 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | - | 0.00 | n/a |
| adv plant frame x | 1.22 | - | 1.50 | n/a |
| near-done /10k built | 0.11 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 1.58 | 0.00 | 0.00 | FAIL (worse than release, 90% of resamples) |
| base lost /covered min | 25.00 | - | 0.00 | n/a |
| oldest plant order min | 3.11 | - | - | n/a |
| no t2 by minute 20 | 0.25 | 0.33 | - | ok |
| frozen minutes | 0.17 | 0.08 | 0.00 | ok, short of aim |
| com minutes on their half | 1.96 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.46 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 10.33 | 4.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.60 | -11.07 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.40 | - | - | n/a |
| lost per killed | 1.96 | 0.80 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.40 | -0.11 | - | ok |
| bare-hands minutes | 0.08 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.49 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.21 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.09 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.13 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.74 | - | - | n/a |
| buildings killed unanswered | 0.16 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.19 | 0.37 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -280.00 | -3515.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.16 | -13.63 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.27 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.78 | - | 0.00 | n/a |
| wiped bomber runs | 0.17 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 19.10 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.62 | - | - | n/a |
| air kills worth less than the plane | 0.84 | - | - | n/a |
| strike wing size at first contact (neg) | -1.25 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.11 | - | 0.00 | n/a |
| ground given up share | 0.20 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.30 | -1.19 | - | ok |
| advanced lab copies before the gantry | 0.04 | 0.00 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.08 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.73 | - | ok |
| army share (neg) | 0.43 | 0.37 | - | ok |
| share of the game stalled on energy | 0.57 | 0.54 | - | ok |
| share of the game stalled on metal | 0.48 | 0.44 | - | ok |
| -log income at 20 | -3.68 | -4.10 | - | worse, within noise (65% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.83 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 25.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 0.96 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.49 | -5.21 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.34 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 470.83 | 409.38 | 0.00 | ok, short of aim |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (13)** over 8 games (24 of our seats, 24 release seats); 14 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
