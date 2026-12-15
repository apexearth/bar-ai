<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Base planner: releasing stranded orders, and the energy-stall rule vs planner hands", "games": 40, "W": 1, "L": 10, "w": 8, "l": 21, "inc20": 0.69, "verdict": "Releasing stranded orders: metal at min 24 31.1k -> 36.3k (old election 38.7k), running projects 2-15 instead of up to 95. Stall interrupt off entirely: commander killed at min 5/10/14 (it had been bringing the commander home). Commander-only vs all constructors over 16 games: metal at min 12 ~10.8k vs ~11.9k, games lost 2 vs 5, own-side losses lower. Kept commander-only; the planner still has no answer of its own to an energy stall."} -->
# Base planner: releasing stranded orders, and the energy-stall rule vs planner hands

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** pn16 = the planner aborts a started order with no frame and no hand and reopens it (stall interrupt still pulls any constructor). pn17 = stall interrupt off entirely under the planner. pn18 = stall interrupt for the commander only. 801 = seeds 801, b = seeds 901. Same maps/sides/25 min/BARb +0.
- **Result:** 40 games: won 1, lost 10, timeouts ahead 8, behind 21; income at 20 min x0.69 ours/theirs
- **Verdict:** Releasing stranded orders: metal at min 24 31.1k -> 36.3k (old election 38.7k), running projects 2-15 instead of up to 95. Stall interrupt off entirely: commander killed at min 5/10/14 (it had been bringing the commander home). Commander-only vs all constructors over 16 games: metal at min 12 ~10.8k vs ~11.9k, games lost 2 vs 5, own-side losses lower. Kept commander-only; the planner still has no answer of its own to an energy stall.
- **Game build tested:** test-32189-2da8472 (40 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+21ee703ea25d` (16 games); Apexnano-lane-nano-standard = `7f1d6f0942+3b92d04969ec` (8 games); Apexnano-lane-nano-standard = `7f1d6f0942+7500c3d68523` (8 games); Apexnano-lane-nano-standard = `7f1d6f0942+b568400c69c8` (8 games); BARb-stable-hard = `?` (40 games)
- **Maps:** Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-035248-pn16-planner, tournaments\20261212-035925-pn17-planner, tournaments\20261212-040638-pn18-planner, tournaments\20261212-041245-pn18b-planner, tournaments\20261212-041837-pn16b-planner
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Glacier Pass 1.2 --minutes 25 --seed 801 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-035248-pn16-planner\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-29748 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 801 | 0 | l | 25.0 | x0.46 | 7f1d6f0942+b568400c69c8, ? | `tournaments/20261212-035248-pn16-planner/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 1 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | l | 25.0 | x1.09 | 7f1d6f0942+b568400c69c8, ? | `tournaments/20261212-035248-pn16-planner/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 2 | Glacier Pass 1.2 | Cortex | 801 | 1 | w | 25.0 | x1.02 | 7f1d6f0942+b568400c69c8, ? | `tournaments/20261212-035248-pn16-planner/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 3 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | L | 21.44 | x1.09 | 7f1d6f0942+b568400c69c8, ? | `tournaments/20261212-035248-pn16-planner/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 4 | Glacier Pass 1.2 | Cortex | 802 | 0 | l | 25.0 | x0.35 | 7f1d6f0942+b568400c69c8, ? | `tournaments/20261212-035248-pn16-planner/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.25 | 7f1d6f0942+b568400c69c8, ? | `tournaments/20261212-035248-pn16-planner/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 6 | Glacier Pass 1.2 | Cortex | 802 | 1 | l | 25.0 | x1.62 | 7f1d6f0942+b568400c69c8, ? | `tournaments/20261212-035248-pn16-planner/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | l | 25.0 | x1.24 | 7f1d6f0942+b568400c69c8, ? | `tournaments/20261212-035248-pn16-planner/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Glacier Pass 1.2 | Cortex | 801 | 0 | L | 5.43 | - | 7f1d6f0942+7500c3d68523, ? | `tournaments/20261212-035925-pn17-planner/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 9 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | w | 25.0 | x1.07 | 7f1d6f0942+7500c3d68523, ? | `tournaments/20261212-035925-pn17-planner/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 10 | Glacier Pass 1.2 | Cortex | 801 | 1 | L | 10.47 | - | 7f1d6f0942+7500c3d68523, ? | `tournaments/20261212-035925-pn17-planner/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 11 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | l | 25.0 | x0.60 | 7f1d6f0942+7500c3d68523, ? | `tournaments/20261212-035925-pn17-planner/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 12 | Glacier Pass 1.2 | Cortex | 802 | 0 | L | 14.39 | - | 7f1d6f0942+7500c3d68523, ? | `tournaments/20261212-035925-pn17-planner/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 13 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.55 | 7f1d6f0942+7500c3d68523, ? | `tournaments/20261212-035925-pn17-planner/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 14 | Glacier Pass 1.2 | Cortex | 802 | 1 | l | 25.0 | x0.24 | 7f1d6f0942+7500c3d68523, ? | `tournaments/20261212-035925-pn17-planner/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 15 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | w | 25.0 | x1.20 | 7f1d6f0942+7500c3d68523, ? | `tournaments/20261212-035925-pn17-planner/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 16 | Glacier Pass 1.2 | Cortex | 801 | 0 | L | 12.76 | - | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-040638-pn18-planner/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 17 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | l | 25.0 | x0.53 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-040638-pn18-planner/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 18 | Glacier Pass 1.2 | Cortex | 801 | 1 | l | 25.0 | x0.05 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-040638-pn18-planner/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 19 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | l | 25.0 | x0.26 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-040638-pn18-planner/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Glacier Pass 1.2 | Cortex | 802 | 0 | l | 25.0 | x0.16 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-040638-pn18-planner/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 21 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.31 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-040638-pn18-planner/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 22 | Glacier Pass 1.2 | Cortex | 802 | 1 | w | 25.0 | x1.89 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-040638-pn18-planner/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 23 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | l | 25.0 | x1.05 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-040638-pn18-planner/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 24 | Glacier Pass 1.2 | Cortex | 901 | 0 | l | 25.0 | x0.32 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-041245-pn18b-planner/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 25 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | w | 25.0 | x0.85 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-041245-pn18b-planner/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 26 | Glacier Pass 1.2 | Cortex | 901 | 1 | l | 25.0 | x0.58 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-041245-pn18b-planner/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 27 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | l | 25.0 | x0.88 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-041245-pn18b-planner/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 28 | Glacier Pass 1.2 | Cortex | 902 | 0 | l | 25.0 | x1.76 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-041245-pn18b-planner/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 29 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | L | 9.47 | - | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-041245-pn18b-planner/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 30 | Glacier Pass 1.2 | Cortex | 902 | 1 | l | 25.0 | x0.39 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-041245-pn18b-planner/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 31 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | w | 25.0 | x0.87 | 7f1d6f0942+21ee703ea25d, ? | `tournaments/20261212-041245-pn18b-planner/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 32 | Glacier Pass 1.2 | Cortex | 901 | 0 | l | 25.0 | x1.36 | 7f1d6f0942+3b92d04969ec, ? | `tournaments/20261212-041837-pn16b-planner/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 33 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | L | 11.22 | - | 7f1d6f0942+3b92d04969ec, ? | `tournaments/20261212-041837-pn16b-planner/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 34 | Glacier Pass 1.2 | Cortex | 901 | 1 | w | 25.0 | x2.78 | 7f1d6f0942+3b92d04969ec, ? | `tournaments/20261212-041837-pn16b-planner/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 35 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | L | 17.93 | - | 7f1d6f0942+3b92d04969ec, ? | `tournaments/20261212-041837-pn16b-planner/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 36 | Glacier Pass 1.2 | Cortex | 902 | 0 | w | 25.0 | x8.26 | 7f1d6f0942+3b92d04969ec, ? | `tournaments/20261212-041837-pn16b-planner/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 37 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | L | 15.97 | - | 7f1d6f0942+3b92d04969ec, ? | `tournaments/20261212-041837-pn16b-planner/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 38 | Glacier Pass 1.2 | Cortex | 902 | 1 | L | 15.55 | - | 7f1d6f0942+3b92d04969ec, ? | `tournaments/20261212-041837-pn16b-planner/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 39 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | W | 18.71 | - | 7f1d6f0942+3b92d04969ec, ? | `tournaments/20261212-041837-pn16b-planner/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.78 | 7.71 | - | ok |
| t2->4th moho (min) | 7.78 | 7.71 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.03 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 1.33 | 0.00 | 0.00 | worse, within noise (82% of resamples) |
| base lost /covered min | 33.33 | - | 0.00 | n/a |
| oldest plant order min | 2.68 | - | - | n/a |
| no t2 by minute 20 | 0.47 | 0.27 | - | worse, within noise (71% of resamples) |
| frozen minutes | 0.10 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 3.27 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.15 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| mex lost to ticks by 10 min | 0.33 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 10.77 | 4.46 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.38 | -13.80 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.42 | - | - | n/a |
| lost per killed | 2.00 | 0.79 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.42 | -0.20 | - | ok |
| bare-hands minutes | 0.05 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.40 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.21 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.97 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.69 | - | - | n/a |
| buildings killed unanswered | 0.16 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.09 | 0.00 | ok, short of aim |
| army off the line | 0.21 | 0.37 | - | ok |
| minutes without a land lab | 0.08 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -490.00 | -2850.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.24 | -13.52 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.27 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.38 | - | 0.00 | n/a |
| wiped bomber runs | 0.17 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 24.61 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.70 | - | - | n/a |
| air kills worth less than the plane | 0.82 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.07 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.07 | -1.05 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.70 | - | ok |
| army share (neg) | 0.51 | 0.42 | - | ok |
| share of the game stalled on energy | 0.55 | 0.56 | - | ok |
| share of the game stalled on metal | 0.46 | 0.47 | - | ok |
| -log income at 20 | -3.66 | -3.74 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.23 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.88 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.99 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.87 | -4.54 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.37 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 566.67 | 439.58 | 0.00 | ok, short of aim |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 8 games (40 of our seats, 40 release seats); 13 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
