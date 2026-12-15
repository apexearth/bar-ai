<!-- meta {"date": "2026-12-11", "topic": "energy-pricing", "title": "Energy stall pick counts the metal feed, vs BARb at +0, small maps", "games": 32, "W": 4, "L": 20, "w": 3, "l": 5, "inc20": 0.49, "verdict": "4-20-8 (v0.5.28 1-13-2 in 16; army price 4-22-6). Winds now picked (92, by the draw) and eco metal by minute 8 1,885 vs 2,073 for about the same energy, but metal produced by minute 8 5,004 vs 5,355 and losses by minute 8 unchanged (779 vs 783). Within noise; not kept yet."} -->
# Energy stall pick counts the metal feed, vs BARb at +0, small maps

- **Date:** 2026-12-11
- **Topic:** energy-pricing
- **Purpose:** His 12-11: when poor, mind what the money buys. v0.5.28's stall rule picked by build time alone: 316 of 490 small-map energy picks, no wind, solars at 4x the metal per energy; BARb stood 12-24 winds. apex_stall_metal=1 alone, seeds 601, 32 games.
- **Result:** 32 games: won 4, lost 20, timeouts ahead 3, behind 5; income at 20 min x0.49 ours/theirs
- **Verdict:** 4-20-8 (v0.5.28 1-13-2 in 16; army price 4-22-6). Winds now picked (92, by the draw) and eco metal by minute 8 1,885 vs 2,073 for about the same energy, but metal produced by minute 8 5,004 vs 5,355 and losses by minute 8 unchanged (779 vs 783). Within noise; not kept yet.
- **Game build tested:** test-32189-2da8472 (32 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+98b70b74ce0d` (32 games); BARb-stable-hard = `?` (32 games)
- **Maps:** Geyser Plains BAR v1.2.1, Glacier Pass 1.2, Mithril Mountain v2.0.1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 0; **time cap:** 40 min
- **Runs:** tournaments\20261211-134140-stallmetal-barb-plus0-small-Armada, tournaments\20261211-140308-stallmetal-barb-plus0-small-Cortex
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Geyser Plains BAR v1.2.1 --minutes 40 --seed 601 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261211-134140-stallmetal-barb-plus0-small-Armada\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-6872 --per-side 1 --replay --boxes lr --sides Armada,Armada --ai-option apex_stall_metal=1 --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Geyser Plains BAR v1.2.1 | Armada | 601 | 0 | L | 28.76 | x0.33 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 1 | Red Comet Remake 1.8 | Armada | 1601 | 0 | L | 34.93 | x0.36 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 2 | Glacier Pass 1.2 | Armada | 2601 | 0 | L | 36.87 | x0.28 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 3 | Mithril Mountain v2.0.1 | Armada | 3601 | 0 | w | 40.0 | x0.72 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t003-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 4 | Geyser Plains BAR v1.2.1 | Armada | 601 | 1 | W | 27.28 | x9.24 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t004-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 5 | Red Comet Remake 1.8 | Armada | 1601 | 1 | L | 16.73 | - | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 6 | Glacier Pass 1.2 | Armada | 2601 | 1 | L | 14.76 | - | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 7 | Mithril Mountain v2.0.1 | Armada | 3601 | 1 | L | 17.02 | - | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Geyser Plains BAR v1.2.1 | Armada | 602 | 0 | L | 25.77 | x0.08 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t008-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 9 | Red Comet Remake 1.8 | Armada | 1602 | 0 | L | 17.18 | - | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t009-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 10 | Glacier Pass 1.2 | Armada | 2602 | 0 | W | 25.76 | x8.23 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t010-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 11 | Mithril Mountain v2.0.1 | Armada | 3602 | 0 | L | 31.19 | x0.14 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t011-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 12 | Geyser Plains BAR v1.2.1 | Armada | 602 | 1 | l | 40.0 | x0.76 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t012-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 13 | Red Comet Remake 1.8 | Armada | 1602 | 1 | l | 40.0 | x0.86 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t013-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 14 | Glacier Pass 1.2 | Armada | 2602 | 1 | l | 40.0 | x0.39 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t014-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 15 | Mithril Mountain v2.0.1 | Armada | 3602 | 1 | L | 24.06 | x0.14 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-134140-stallmetal-barb-plus0-small-Armada/matches/t015-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 16 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 0 | W | 35.84 | x1.08 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 17 | Red Comet Remake 1.8 | Cortex | 1601 | 0 | L | 32.72 | x0.34 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 18 | Glacier Pass 1.2 | Cortex | 2601 | 0 | l | 40.0 | x0.27 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 19 | Mithril Mountain v2.0.1 | Cortex | 3601 | 0 | w | 40.0 | x1.40 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t003-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 20 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 1 | w | 40.0 | x0.74 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t004-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 21 | Red Comet Remake 1.8 | Cortex | 1601 | 1 | L | 24.07 | x0.13 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 22 | Glacier Pass 1.2 | Cortex | 2601 | 1 | L | 19.93 | - | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 23 | Mithril Mountain v2.0.1 | Cortex | 3601 | 1 | L | 29.12 | x2.02 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 24 | Geyser Plains BAR v1.2.1 | Cortex | 602 | 0 | W | 30.9 | x2.56 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 25 | Red Comet Remake 1.8 | Cortex | 1602 | 0 | L | 39.81 | x0.44 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t009-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 26 | Glacier Pass 1.2 | Cortex | 2602 | 0 | L | 24.71 | x0.14 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 27 | Mithril Mountain v2.0.1 | Cortex | 3602 | 0 | L | 34.58 | x0.43 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t011-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 28 | Geyser Plains BAR v1.2.1 | Cortex | 602 | 1 | L | 18.23 | - | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t012-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 29 | Red Comet Remake 1.8 | Cortex | 1602 | 1 | L | 36.35 | x0.43 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t013-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 30 | Glacier Pass 1.2 | Cortex | 2602 | 1 | l | 40.0 | x0.10 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t014-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 31 | Mithril Mountain v2.0.1 | Cortex | 3602 | 1 | L | 28.08 | x0.17 | 7f1d6f0942+98b70b74ce0d, ? | `tournaments/20261211-140308-stallmetal-barb-plus0-small-Cortex/matches/t015-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.83 | 14.47 | - | ok |
| t2->4th moho (min) | 8.21 | 14.47 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.53 | - | 0.00 | n/a |
| adv plant frame x | 1.76 | - | 1.50 | n/a |
| near-done /10k built | 0.13 | 0.00 | 0.00 | worse, within noise (82% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.19 | 0.00 | 0.00 | ok, short of aim |
| lone t2 con minutes | 1.54 | 0.00 | 0.00 | worse, within noise (88% of resamples) |
| base lost /covered min | 166.15 | - | 0.00 | n/a |
| oldest plant order min | 3.60 | - | - | n/a |
| no t2 by minute 20 | 0.27 | 0.35 | - | ok |
| frozen minutes | 1.06 | 0.00 | 0.00 | worse, within noise (54% of resamples) |
| com minutes on their half | 1.86 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| mex lost to ticks by 10 min | 1.78 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 10.22 | 2.57 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.18 | -10.03 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 2.13 | - | - | n/a |
| lost per killed | 2.89 | 0.53 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.36 | -0.08 | - | ok |
| bare-hands minutes | 1.25 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.44 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.20 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 13.60 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.51 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.64 | - | - | n/a |
| buildings killed unanswered | 0.16 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.17 | 0.27 | - | ok |
| minutes without a land lab | 1.39 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -670.00 | -2150.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.26 | -13.07 | - | FAIL (worse than release, 97% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.24 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.42 | - | 0.00 | n/a |
| wiped bomber runs | 0.53 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 9.01 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.33 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.75 | - | - | n/a |
| air kills worth less than the plane | 0.71 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.18 | - | 0.00 | n/a |
| ground given up share | 0.22 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.11 | -1.49 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab copies before the gantry | 0.06 | 0.00 | 0.00 | ok, short of aim |
| first gantry order minute | 30.00 | 30.00 | - | ok |
| ground cleared then not built on | 0.16 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.74 | - | ok |
| army share (neg) | 0.46 | 0.37 | - | ok |
| share of the game stalled on energy | 0.61 | 0.49 | - | FAIL (worse than release, 98% of resamples) |
| share of the game stalled on metal | 0.51 | 0.40 | - | FAIL (worse than release, 96% of resamples) |
| -log income at 20 | -3.27 | -4.11 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 10.09 | - | - | n/a |
| heaviest units standing idle, longest min | 2.17 | 0.50 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 2.81 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | -0.50 | - | n/a |
| large sites open, seconds of income | 48.49 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 0.83 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.37 | -7.36 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.28 | 0.32 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 591.07 | 737.35 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (17)** over 16 games (32 of our seats, 32 release seats); 17 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
