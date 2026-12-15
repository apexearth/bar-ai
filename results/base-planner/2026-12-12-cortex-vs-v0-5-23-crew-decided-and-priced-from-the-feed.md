<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Cortex vs v0.5.23: crew decided and priced from the feed", "games": 12, "W": 5, "L": 1, "w": 3, "l": 2, "inc20": 2.41, "verdict": "Best planner build so far vs v0.5.23 (both factions 13 won-or-ahead vs 10), but the decided crew was not delivered: the started T2 lab decided at 150-590 build power stood on 80-160."} -->
# Cortex vs v0.5.23: crew decided and priced from the feed

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Each planner project's crew decided from the bank and build income it can spend; its time in the plan lathed by that crew instead of the record of past builds; a help scores the project's full price until the crew is met.
- **Result:** 12 games: won 5, lost 1, timeouts ahead 3, behind 2; income at 20 min x2.41 ours/theirs
- **Verdict:** Best planner build so far vs v0.5.23 (both factions 13 won-or-ahead vs 10), but the decided crew was not delivered: the started T2 lab decided at 150-590 build power stood on 80-160.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+c2740ced48cc` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-124406-pn40-crew-0523-Cortex
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-124406-pn40-crew-0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-6168 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | w | 25.0 | x1.30 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | - | 0.0 | - | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | W | 19.17 | - | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | L | 17.31 | - | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | W | 22.49 | x10.86 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | w | 25.0 | x2.40 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | W | 13.43 | - | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | l | 25.0 | x1.50 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | l | 25.0 | x1.18 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | w | 25.0 | x3.31 | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | W | 17.83 | - | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | W | 12.94 | - | 7f1d6f0942+c2740ced48cc, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-124406-pn40-crew-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.78 | 4.34 | - | ok |
| t2->4th moho (min) | 3.76 | 7.78 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.25 | 0.00 | ok |
| adv plant frame x | - | 0.94 | 1.50 | n/a |
| near-done /10k built | 0.11 | 0.08 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 1.00 | 0.00 | ok |
| base lost /covered min | 20.00 | 531.86 | 0.00 | ok, short of aim |
| oldest plant order min | 2.31 | 2.04 | - | ok |
| no t2 by minute 20 | 0.67 | 0.33 | - | worse, within noise (78% of resamples) |
| frozen minutes | 0.00 | 0.18 | 0.00 | ok |
| com minutes on their half | 2.86 | 1.77 | - | worse, within noise (81% of resamples) |
| com lost on their half | 0.09 | 0.18 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.45 | 0.20 | - | FAIL (worse than release, 95% of resamples) |
| economy metal with no gun reaching it | 0.15 | 0.18 | - | ok |
| gun metal guarding less than its cost | 0.38 | 0.45 | - | ok |
| raider repeat kills /10min | 10.05 | 9.46 | 0.00 | worse, within noise (50% of resamples) |
| their mex killed /10min (neg) | -9.85 | -13.04 | - | worse, within noise (67% of resamples) |
| their army / ours, 8-12 min | 0.54 | 3.31 | - | ok |
| lost per killed | 1.40 | 1.86 | - | ok |
| reclaimed / killed (neg) | -0.25 | -0.26 | - | ok |
| bare-hands minutes | 0.00 | 0.91 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | worse, within noise (73% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.15 | 0.64 | - | ok |
| army joins fights late | 0.25 | 0.19 | - | worse, within noise (62% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.17 | 10.70 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.56 | - | FAIL (worse than release, 93% of resamples) |
| buildings killed unanswered | 0.14 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.20 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.26 | 0.21 | - | worse, within noise (50% of resamples) |
| minutes without a land lab | 0.00 | 2.04 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1120.00 | -210.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.73 | -7.35 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.28 | 0.28 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.36 | 0.00 | ok |
| minutes without a converter | 1.69 | 0.65 | 0.00 | worse, within noise (54% of resamples) |
| wiped bomber runs | 0.25 | 0.28 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.50 | 12.70 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.50 | 0.62 | - | ok |
| air kills worth less than the plane | 0.69 | 0.66 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.11 | 0.14 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.16 | 0.23 | 0.00 | ok, short of aim |
| ground given up share | 0.17 | 0.16 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.37 | -1.52 | - | worse, within noise (58% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.36 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.58 | 0.68 | - | worse, within noise (81% of resamples) |
| army share (neg) | 0.45 | 0.39 | - | ok |
| share of the game stalled on energy | 0.31 | 0.53 | - | ok |
| share of the game stalled on metal | 0.19 | 0.38 | - | ok |
| -log income at 20 | -4.25 | -3.56 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.18 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.27 | 1.27 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.85 | 44.21 | - | ok |
| same costly building started again unpaid /10min | 0.49 | 0.11 | 0.00 | worse, within noise (72% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.32 | -2.37 | - | ok |
| largest unit type, share of army metal | 0.34 | 0.31 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 477.78 | 490.91 | 0.00 | ok, short of aim |
| games won or ahead | 0.64 | 0.50 | - | ok |

Contract: **FAIL (2)** over 11 games (11 of our seats, 11 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
