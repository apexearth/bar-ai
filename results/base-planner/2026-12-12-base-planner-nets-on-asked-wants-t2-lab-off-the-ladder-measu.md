<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Base planner: nets on asked wants, T2 lab off the ladder (measured loser)", "games": 16, "W": 1, "L": 1, "w": 4, "l": 10, "inc20": 0.86, "verdict": "T2 lab not earlier (801: 12-23 min, 2 never; 901: 17-18 min, 5 never); mohos 1.4 / 0.9 vs pn19 3.1 / 2.8; metal at 24 min 37.3k / 37.4k vs 41.0k / 35.0k. Even with the nets the lab scored 0.00-0.16 against the old election's draw values; the old election starts labs because its category draw gives every category a share, which the planner's argmax does not. Reverted."} -->
# Base planner: nets on asked wants, T2 lab off the ladder (measured loser)

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** pn22 = pn19 plus each builder type's asked wants run through NnScore (the nets a constructor's own election uses) and the tech plant ranked by value instead of the ETA ladder. Aim: the planner's first T2 lab came 2-3 min later than the old election's. Seeds 801 and 901.
- **Result:** 16 games: won 1, lost 1, timeouts ahead 4, behind 10; income at 20 min x0.86 ours/theirs
- **Verdict:** T2 lab not earlier (801: 12-23 min, 2 never; 901: 17-18 min, 5 never); mohos 1.4 / 0.9 vs pn19 3.1 / 2.8; metal at 24 min 37.3k / 37.4k vs 41.0k / 35.0k. Even with the nets the lab scored 0.00-0.16 against the old election's draw values; the old election starts labs because its category draw gives every category a share, which the planner's argmax does not. Reverted.
- **Game build tested:** test-32189-2da8472 (16 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+4e9d4f6386b2` (16 games); BARb-stable-hard = `?` (16 games)
- **Maps:** Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-051339-pn22-801, tournaments\20261212-051923-pn22-901
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Glacier Pass 1.2 --minutes 25 --seed 801 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-051339-pn22-801\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-19940 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 801 | 0 | w | 25.0 | x1.15 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051339-pn22-801/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 1 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | w | 25.0 | x1.05 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051339-pn22-801/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 2 | Glacier Pass 1.2 | Cortex | 801 | 1 | l | 25.0 | x0.95 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051339-pn22-801/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 3 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | l | 25.0 | x1.02 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051339-pn22-801/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 4 | Glacier Pass 1.2 | Cortex | 802 | 0 | L | 12.02 | - | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051339-pn22-801/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.49 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051339-pn22-801/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 6 | Glacier Pass 1.2 | Cortex | 802 | 1 | l | 25.0 | x0.67 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051339-pn22-801/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | l | 25.0 | x0.42 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051339-pn22-801/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Glacier Pass 1.2 | Cortex | 901 | 0 | l | 25.0 | x0.36 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051923-pn22-901/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 9 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | W | 13.24 | - | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051923-pn22-901/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 10 | Glacier Pass 1.2 | Cortex | 901 | 1 | w | 25.0 | x1.88 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051923-pn22-901/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 11 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | w | 25.0 | x0.99 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051923-pn22-901/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 12 | Glacier Pass 1.2 | Cortex | 902 | 0 | l | 25.0 | x0.94 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051923-pn22-901/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 13 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | l | 25.0 | x0.21 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051923-pn22-901/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 14 | Glacier Pass 1.2 | Cortex | 902 | 1 | l | 25.0 | x2.94 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051923-pn22-901/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 15 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | l | 25.0 | x2.06 | 7f1d6f0942+4e9d4f6386b2, ? | `tournaments/20261212-051923-pn22-901/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.89 | 7.71 | - | ok |
| t2->4th moho (min) | 5.42 | 7.71 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.11 | 0.00 | 0.00 | worse, within noise (53% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.89 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.79 | - | - | n/a |
| no t2 by minute 20 | 0.50 | 0.14 | - | worse, within noise (90% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 3.16 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| mex lost to ticks by 10 min | 0.50 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 11.64 | 4.69 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.42 | -15.68 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.19 | - | - | n/a |
| lost per killed | 1.56 | 0.97 | - | worse, within noise (84% of resamples) |
| reclaimed / killed (neg) | -0.41 | -0.18 | - | ok |
| bare-hands minutes | 0.12 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.39 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.25 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.47 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.43 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.78 | - | - | n/a |
| buildings killed unanswered | 0.23 | 0.07 | 0.00 | FAIL (worse than release, 95% of resamples) |
| costly building metal lost with the army away | 0.20 | 0.06 | 0.00 | worse, within noise (77% of resamples) |
| army off the line | 0.18 | 0.34 | - | ok |
| minutes without a land lab | 0.04 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -840.00 | -1750.00 | - | FAIL (worse than release, 96% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -13.11 | -12.88 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.30 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.33 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 24.53 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.69 | - | - | n/a |
| air kills worth less than the plane | 0.81 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.15 | - | 0.00 | n/a |
| ground given up share | 0.19 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.91 | -1.22 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.19 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.68 | - | ok |
| army share (neg) | 0.52 | 0.38 | - | ok |
| share of the game stalled on energy | 0.49 | 0.55 | - | ok |
| share of the game stalled on metal | 0.40 | 0.46 | - | ok |
| -log income at 20 | -3.59 | -3.68 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.50 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.04 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.31 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.02 | -4.58 | - | FAIL (worse than release, 96% of resamples) |
| largest unit type, share of army metal | 0.35 | 0.32 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 785.42 | 533.33 | 0.00 | worse, within noise (32% of resamples) |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (11)** over 8 games (16 of our seats, 16 release seats); 13 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
