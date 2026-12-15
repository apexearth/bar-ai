<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Base planner, 25-minute games vs BARb +0 (old election vs planner versions)", "games": 40, "W": 1, "L": 10, "w": 4, "l": 25, "inc20": 0.4, "verdict": "Planner lost 0-3 games per batch vs the old election's 2-4 (noise). Metal produced by min 24: old 38.7k; planner 30.1k / 30.6k / 32.0k / 31.1k. Mohos by 25: old 2.0, planner 0.1-1.1. Own-side losses by min 12 (8 games): old 5.0k; pn11 51.5k (abandoned T2 lab and mex frames), pn12 16.9k, pn13 13.2k, pn14 8.0k. Planner still ~20% behind the old election's late economy; not ready to replace it."} -->
# Base planner, 25-minute games vs BARb +0 (old election vs planner versions)

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** The central base planner (planner.as) picks what is built and pushes orders to constructors. Same 8 seeds (801), Glacier Pass + Mithril, Cortex mirror, 25 min, speed 5. pn11-old = apex_planner=0; pn11-planner = first frame release (hands left frames for starts); pn12 = a hand alone on its frame stays; pn13 = frames whose task died reopen; pn14 = new starts wait behind metal the running frames still owe.
- **Result:** 40 games: won 1, lost 10, timeouts ahead 4, behind 25; income at 20 min x0.40 ours/theirs
- **Verdict:** Planner lost 0-3 games per batch vs the old election's 2-4 (noise). Metal produced by min 24: old 38.7k; planner 30.1k / 30.6k / 32.0k / 31.1k. Mohos by 25: old 2.0, planner 0.1-1.1. Own-side losses by min 12 (8 games): old 5.0k; pn11 51.5k (abandoned T2 lab and mex frames), pn12 16.9k, pn13 13.2k, pn14 8.0k. Planner still ~20% behind the old election's late economy; not ready to replace it.
- **Game build tested:** test-32189-2da8472 (40 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+2e22aea691de` (8 games); Apexnano-lane-nano-standard = `7f1d6f0942+6b46e67dad7d` (16 games); Apexnano-lane-nano-standard = `7f1d6f0942+87d1a8948495` (8 games); Apexnano-lane-nano-standard = `7f1d6f0942+b04fc68c25b5` (8 games); BARb-stable-hard = `?` (40 games)
- **Maps:** Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-030834-pn11-planner, tournaments\20261212-031004-pn11-old, tournaments\20261212-032451-pn12-planner, tournaments\20261212-033131-pn13-planner, tournaments\20261212-033918-pn14-planner
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Glacier Pass 1.2 --minutes 25 --seed 801 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-031004-pn11-old\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-9220 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --ai-option apex_planner=0 --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 801 | 0 | w | 25.0 | x2.72 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-031004-pn11-old/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 1 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | L | 24.41 | x0.45 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-031004-pn11-old/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 2 | Glacier Pass 1.2 | Cortex | 801 | 1 | w | 25.0 | x2.35 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-031004-pn11-old/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 3 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | W | 24.26 | x1.01 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-031004-pn11-old/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 4 | Glacier Pass 1.2 | Cortex | 802 | 0 | L | 23.38 | x0.13 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-031004-pn11-old/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.41 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-031004-pn11-old/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 6 | Glacier Pass 1.2 | Cortex | 802 | 1 | L | 18.25 | - | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-031004-pn11-old/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | L | 24.23 | x0.14 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-031004-pn11-old/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Glacier Pass 1.2 | Cortex | 801 | 0 | L | 23.21 | x0.03 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-030834-pn11-planner/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 9 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | l | 25.0 | x0.43 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-030834-pn11-planner/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 10 | Glacier Pass 1.2 | Cortex | 801 | 1 | l | 25.0 | x0.26 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-030834-pn11-planner/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 11 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | l | 25.0 | x0.15 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-030834-pn11-planner/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 12 | Glacier Pass 1.2 | Cortex | 802 | 0 | L | 19.66 | - | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-030834-pn11-planner/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 13 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.14 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-030834-pn11-planner/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 14 | Glacier Pass 1.2 | Cortex | 802 | 1 | L | 14.77 | - | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-030834-pn11-planner/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 15 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | l | 25.0 | x0.24 | 7f1d6f0942+6b46e67dad7d, ? | `tournaments/20261212-030834-pn11-planner/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 16 | Glacier Pass 1.2 | Cortex | 801 | 0 | l | 25.0 | x0.48 | 7f1d6f0942+87d1a8948495, ? | `tournaments/20261212-032451-pn12-planner/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 17 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | l | 25.0 | x0.22 | 7f1d6f0942+87d1a8948495, ? | `tournaments/20261212-032451-pn12-planner/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 18 | Glacier Pass 1.2 | Cortex | 801 | 1 | l | 25.0 | x0.57 | 7f1d6f0942+87d1a8948495, ? | `tournaments/20261212-032451-pn12-planner/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 19 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | l | 25.0 | x1.17 | 7f1d6f0942+87d1a8948495, ? | `tournaments/20261212-032451-pn12-planner/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Glacier Pass 1.2 | Cortex | 802 | 0 | l | 25.0 | x0.23 | 7f1d6f0942+87d1a8948495, ? | `tournaments/20261212-032451-pn12-planner/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 21 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.23 | 7f1d6f0942+87d1a8948495, ? | `tournaments/20261212-032451-pn12-planner/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 22 | Glacier Pass 1.2 | Cortex | 802 | 1 | l | 25.0 | x0.32 | 7f1d6f0942+87d1a8948495, ? | `tournaments/20261212-032451-pn12-planner/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 23 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | l | 25.0 | x0.56 | 7f1d6f0942+87d1a8948495, ? | `tournaments/20261212-032451-pn12-planner/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 24 | Glacier Pass 1.2 | Cortex | 801 | 0 | l | 25.0 | x0.20 | 7f1d6f0942+2e22aea691de, ? | `tournaments/20261212-033131-pn13-planner/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 25 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | l | 25.0 | x0.71 | 7f1d6f0942+2e22aea691de, ? | `tournaments/20261212-033131-pn13-planner/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 26 | Glacier Pass 1.2 | Cortex | 801 | 1 | L | 15.33 | - | 7f1d6f0942+2e22aea691de, ? | `tournaments/20261212-033131-pn13-planner/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 27 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | l | 25.0 | x0.48 | 7f1d6f0942+2e22aea691de, ? | `tournaments/20261212-033131-pn13-planner/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 28 | Glacier Pass 1.2 | Cortex | 802 | 0 | l | 25.0 | x0.34 | 7f1d6f0942+2e22aea691de, ? | `tournaments/20261212-033131-pn13-planner/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 29 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.51 | 7f1d6f0942+2e22aea691de, ? | `tournaments/20261212-033131-pn13-planner/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 30 | Glacier Pass 1.2 | Cortex | 802 | 1 | L | 22.08 | x1.23 | 7f1d6f0942+2e22aea691de, ? | `tournaments/20261212-033131-pn13-planner/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 31 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | L | 12.91 | - | 7f1d6f0942+2e22aea691de, ? | `tournaments/20261212-033131-pn13-planner/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 32 | Glacier Pass 1.2 | Cortex | 801 | 0 | l | 25.0 | x0.27 | 7f1d6f0942+b04fc68c25b5, ? | `tournaments/20261212-033918-pn14-planner/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 33 | Mithril Mountain v2.0.1 | Cortex | 1801 | 0 | l | 25.0 | x0.42 | 7f1d6f0942+b04fc68c25b5, ? | `tournaments/20261212-033918-pn14-planner/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 34 | Glacier Pass 1.2 | Cortex | 801 | 1 | w | 25.0 | x0.82 | 7f1d6f0942+b04fc68c25b5, ? | `tournaments/20261212-033918-pn14-planner/matches/t002-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 35 | Mithril Mountain v2.0.1 | Cortex | 1801 | 1 | l | 25.0 | x0.32 | 7f1d6f0942+b04fc68c25b5, ? | `tournaments/20261212-033918-pn14-planner/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 36 | Glacier Pass 1.2 | Cortex | 802 | 0 | l | 25.0 | x0.36 | 7f1d6f0942+b04fc68c25b5, ? | `tournaments/20261212-033918-pn14-planner/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 37 | Mithril Mountain v2.0.1 | Cortex | 1802 | 0 | l | 25.0 | x0.55 | 7f1d6f0942+b04fc68c25b5, ? | `tournaments/20261212-033918-pn14-planner/matches/t005-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 38 | Glacier Pass 1.2 | Cortex | 802 | 1 | w | 25.0 | x1.79 | 7f1d6f0942+b04fc68c25b5, ? | `tournaments/20261212-033918-pn14-planner/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 39 | Mithril Mountain v2.0.1 | Cortex | 1802 | 1 | l | 25.0 | x0.44 | 7f1d6f0942+b04fc68c25b5, ? | `tournaments/20261212-033918-pn14-planner/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.78 | 8.06 | - | ok |
| t2->4th moho (min) | 6.22 | 8.06 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.46 | - | 0.00 | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.04 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.08 | 0.00 | 0.00 | ok, short of aim |
| lone t2 con minutes | 1.04 | 0.00 | 0.00 | worse, within noise (50% of resamples) |
| base lost /covered min | 71.00 | - | 0.00 | n/a |
| oldest plant order min | 2.72 | - | - | n/a |
| no t2 by minute 20 | 0.46 | 0.20 | - | worse, within noise (82% of resamples) |
| frozen minutes | 0.30 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.54 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.05 | 0.00 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.88 | 0.00 | 0.00 | worse, within noise (83% of resamples) |
| raider repeat kills /10min | 9.33 | 4.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.21 | -9.67 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.66 | - | - | n/a |
| lost per killed | 2.62 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.38 | -0.14 | - | ok |
| bare-hands minutes | 0.20 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.50 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.19 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 11.83 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.64 | - | - | n/a |
| buildings killed unanswered | 0.15 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.15 | 0.35 | - | ok |
| minutes without a land lab | 0.12 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -420.00 | -3845.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.21 | -13.15 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.25 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.88 | - | 0.00 | n/a |
| wiped bomber runs | 0.28 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 23.27 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.68 | - | - | n/a |
| air kills worth less than the plane | 0.84 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.19 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.82 | -1.11 | - | FAIL (worse than release, 92% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.05 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.62 | - | ok |
| army share (neg) | 0.48 | 0.36 | - | ok |
| share of the game stalled on energy | 0.60 | 0.56 | - | ok |
| share of the game stalled on metal | 0.54 | 0.48 | - | worse, within noise (48% of resamples) |
| -log income at 20 | -3.03 | -4.00 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.03 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.65 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 15.89 | 0.00 | - | worse, within noise (87% of resamples) |
| same costly building started again unpaid /10min | 0.68 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.44 | -5.20 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.37 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 450.00 | 460.42 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (13)** over 8 games (40 of our seats, 40 release seats); 16 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
