<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Armada vs v0.5.23: crew decided and priced from the feed", "games": 12, "W": 2, "L": 4, "w": 5, "l": 1, "inc20": 0.58, "verdict": "Best planner build so far vs v0.5.23 (both factions 13 won-or-ahead vs 10), but the decided crew was not delivered: the started T2 lab decided at 150-590 build power stood on 80-160."} -->
# Armada vs v0.5.23: crew decided and priced from the feed

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Each planner project's crew decided from the bank and build income it can spend; its time in the plan lathed by that crew instead of the record of past builds; a help scores the project's full price until the crew is met.
- **Result:** 12 games: won 2, lost 4, timeouts ahead 5, behind 1; income at 20 min x0.58 ours/theirs
- **Verdict:** Best planner build so far vs v0.5.23 (both factions 13 won-or-ahead vs 10), but the decided crew was not delivered: the started T2 lab decided at 150-590 build power stood on 80-160.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+c2740ced48cc` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-125635-pn40-crew-0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-125635-pn40-crew-0523-Armada\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-29936 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | w | 25.0 | x0.23 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 24.31 | x6.62 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | L | 20.15 | x0.02 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | w | 25.0 | x1.40 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | w | 25.0 | x2.47 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | l | 25.0 | x0.58 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | w | 25.0 | x3.95 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | w | 25.0 | x5.48 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 12.91 | - | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 21.57 | x0.01 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | L | 23.23 | x0.50 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 23.19 | x0.39 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-125635-pn40-crew-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.98 | 4.37 | - | ok |
| t2->4th moho (min) | 7.45 | 6.16 | 3.00 | worse, within noise (55% of resamples) |
| lab-job leaves/job | 0.29 | 0.38 | 0.00 | ok, short of aim |
| adv plant frame x | 2.87 | 1.43 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.08 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.44 | 0.00 | ok |
| lone t2 con minutes | 0.75 | 0.89 | 0.00 | ok, short of aim |
| base lost /covered min | 14.58 | 25.25 | 0.00 | ok, short of aim |
| oldest plant order min | 2.46 | 2.43 | - | ok |
| no t2 by minute 20 | 0.45 | 0.18 | - | worse, within noise (70% of resamples) |
| frozen minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 2.54 | 2.71 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.50 | 1.92 | 0.00 | worse, within noise (58% of resamples) |
| extractors with no turret reaching them | 0.36 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.16 | 0.09 | - | ok |
| gun metal guarding less than its cost | 0.36 | 0.44 | - | ok |
| raider repeat kills /10min | 12.72 | 8.52 | 0.00 | worse, within noise (86% of resamples) |
| their mex killed /10min (neg) | -9.25 | -15.42 | - | FAIL (worse than release, 94% of resamples) |
| their army / ours, 8-12 min | 1.11 | 1.65 | - | ok |
| lost per killed | 1.50 | 1.49 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.24 | - | ok |
| bare-hands minutes | 0.67 | 0.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -5.50 | - | FAIL (worse than release, 91% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.07 | 0.00 | ok, short of aim |
| army lost outgunned | 0.26 | 0.48 | - | ok |
| army joins fights late | 0.23 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.88 | 9.99 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.33 | 3.62 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.79 | 0.67 | - | worse, within noise (54% of resamples) |
| buildings killed unanswered | 0.12 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.19 | 0.17 | - | ok |
| minutes without a land lab | 0.41 | 0.21 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1670.00 | -1170.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.45 | -10.88 | - | worse, within noise (65% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.30 | 0.19 | 0.00 | worse, within noise (52% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.12 | 0.94 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.42 | 0.36 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.20 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 19.15 | 17.57 | 0.00 | worse, within noise (55% of resamples) |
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
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.64 | 0.43 | - | FAIL (worse than release, 98% of resamples) |
| air kills worth less than the plane | 0.67 | 0.67 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.19 | 0.13 | 0.00 | worse, within noise (50% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.23 | 0.11 | 0.00 | worse, within noise (76% of resamples) |
| ground given up share | 0.26 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.06 | -1.31 | - | worse, within noise (71% of resamples) |
| advanced lab copies before the gantry | 0.09 | 0.18 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.25 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.72 | - | ok |
| army share (neg) | 0.48 | 0.42 | - | ok |
| share of the game stalled on energy | 0.35 | 0.52 | - | ok |
| share of the game stalled on metal | 0.21 | 0.36 | - | ok |
| -log income at 20 | -3.92 | -4.47 | - | worse, within noise (62% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.17 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.17 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.75 | 0.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.09 | 46.47 | - | ok |
| same costly building started again unpaid /10min | 0.90 | 0.99 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.93 | -3.88 | - | ok |
| largest unit type, share of army metal | 0.22 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 621.67 | 308.33 | 0.00 | worse, within noise (73% of resamples) |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (5)** over 12 games (12 of our seats, 12 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
