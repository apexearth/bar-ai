<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Base planner: the owed-metal wait as one common factor (measured loser)", "games": 16, "W": 0, "L": 3, "w": 1, "l": 12, "inc20": 0.54, "verdict": "Worse: metal at min 24 seeds 801 32.3k vs pn19 41.0k, mohos 0.9 vs 3.1; seeds 901 3 games lost vs 1. T2 lab timing unchanged (often never). Reverted."} -->
# Base planner: the owed-metal wait as one common factor (measured loser)

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** pn20 = pn19 with the wait behind owed metal applied as one factor EtaMin/(EtaMin+wait) on every start instead of inside each price (it hit ladder projects harder than defence). Seeds 801 and 901, same settings.
- **Result:** 16 games: won 0, lost 3, timeouts ahead 1, behind 12; income at 20 min x0.54 ours/theirs
- **Verdict:** Worse: metal at min 24 seeds 801 32.3k vs pn19 41.0k, mohos 0.9 vs 3.1; seeds 901 3 games lost vs 1. T2 lab timing unchanged (often never). Reverted.
- **Game build tested:** test-32189-2da8472 (16 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+08dc13d109ac` (16 games); BARb-stable-hard = `?` (16 games)
- **Maps:** Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-045350-pn20-801, tournaments\20261212-045935-pn20-901
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Glacier Pass 1.2 --minutes 25 --seed 801 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-045350-pn20-801\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-30364 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 801 | 0 | l | 25.0 | x0.29 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045350-pn20-801/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 1 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | l | 25.0 | x0.63 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045350-pn20-801/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 2 | Glacier Pass 1.2 | Cortex | 801 | 1 | l | 25.0 | x0.50 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045350-pn20-801/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 3 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | l | 25.0 | x0.27 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045350-pn20-801/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 4 | Glacier Pass 1.2 | Cortex | 802 | 0 | l | 25.0 | x0.29 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045350-pn20-801/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.16 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045350-pn20-801/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 6 | Glacier Pass 1.2 | Cortex | 802 | 1 | l | 25.0 | x1.40 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045350-pn20-801/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | l | 25.0 | x1.65 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045350-pn20-801/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Glacier Pass 1.2 | Cortex | 901 | 0 | l | 25.0 | x0.46 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045935-pn20-901/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 9 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | l | 25.0 | x0.61 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045935-pn20-901/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 10 | Glacier Pass 1.2 | Cortex | 901 | 1 | w | 25.0 | x0.49 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045935-pn20-901/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 11 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | l | 25.0 | x0.70 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045935-pn20-901/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 12 | Glacier Pass 1.2 | Cortex | 902 | 0 | L | 18.6 | - | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045935-pn20-901/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 13 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | L | 21.25 | x0.99 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045935-pn20-901/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 14 | Glacier Pass 1.2 | Cortex | 902 | 1 | l | 25.0 | x0.65 | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045935-pn20-901/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 15 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | L | 14.02 | - | 7f1d6f0942+08dc13d109ac, ? | `tournaments/20261212-045935-pn20-901/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.22 | 3.03 | - | ok |
| t2->4th moho (min) | 5.31 | 3.03 | 3.00 | FAIL (worse than release, 92% of resamples) |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 63.21 | - | 0.00 | n/a |
| oldest plant order min | 2.49 | - | - | n/a |
| no t2 by minute 20 | 0.50 | 0.71 | - | ok |
| frozen minutes | 0.12 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 2.31 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.06 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 9.66 | 3.78 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.48 | -13.54 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.60 | - | - | n/a |
| lost per killed | 2.09 | 0.69 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.38 | -0.22 | - | ok |
| bare-hands minutes | 0.12 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.52 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.17 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.77 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.36 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.69 | - | - | n/a |
| buildings killed unanswered | 0.18 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.19 | 0.39 | - | ok |
| minutes without a land lab | 0.44 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -420.00 | -2520.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.14 | -15.43 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.27 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.18 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 27.53 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.67 | 0.73 | - | ok |
| air kills worth less than the plane | 0.76 | 0.67 | - | worse, within noise (48% of resamples) |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | 1.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.03 | 0.67 | 0.00 | ok, short of aim |
| ground given up share | 0.17 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.08 | -0.73 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.06 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.68 | - | ok |
| army share (neg) | 0.50 | 0.42 | - | ok |
| share of the game stalled on energy | 0.52 | 0.53 | - | ok |
| share of the game stalled on metal | 0.42 | 0.43 | - | ok |
| -log income at 20 | -3.31 | -3.91 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.06 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.25 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.18 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.54 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.52 | -4.95 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.38 | 0.40 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 633.33 | 647.92 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (13)** over 8 games (16 of our seats, 16 release seats); 13 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
