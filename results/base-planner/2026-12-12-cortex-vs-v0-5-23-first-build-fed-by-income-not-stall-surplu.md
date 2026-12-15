<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Cortex vs v0.5.23: first build fed by income, not stall surplus", "games": 12, "W": 4, "L": 4, "w": 2, "l": 2, "inc20": 1.34, "verdict": "Missed its aim: advanced solars 0.1 at minute 12 (release 3.0-4.3). 15 won-or-ahead vs 9, best vs v0.5.23 yet but the aim did not move, so treat as noise. Cause found after: the planner ranks one generator against one, not equal power."} -->
# Cortex vs v0.5.23: first build fed by income, not stall surplus

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn45: in a hard energy stall the ladder's first move was fed only by the energy surplus, so an advanced solar's 5,000 E bill read as minutes; the decided crew already carries the feed. The first move now reads the same income as every rung.
- **Result:** 12 games: won 4, lost 4, timeouts ahead 2, behind 2; income at 20 min x1.34 ours/theirs
- **Verdict:** Missed its aim: advanced solars 0.1 at minute 12 (release 3.0-4.3). 15 won-or-ahead vs 9, best vs v0.5.23 yet but the aim did not move, so treat as noise. Cause found after: the planner ranks one generator against one, not equal power.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+35ffa5c89782` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-160122-pn46-advsol-0523-Cortex
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-160122-pn46-advsol-0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-12028 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | W | 20.79 | x0.21 | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | W | 20.69 | x49.36 | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | w | 25.0 | x8.55 | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | l | 25.0 | x3.28 | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | l | 25.0 | x0.61 | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | L | 23.01 | x0.10 | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | w | 25.0 | x1.87 | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | W | 22.55 | x11.30 | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | L | 13.85 | - | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | L | 22.01 | x0.04 | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | W | 11.42 | - | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 20.04 | - | 7f1d6f0942+35ffa5c89782, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-160122-pn46-advsol-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.96 | 3.08 | - | worse, within noise (71% of resamples) |
| t2->4th moho (min) | 3.17 | 4.96 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.45 | 0.00 | ok |
| adv plant frame x | - | 1.54 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.31 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.50 | 0.00 | ok |
| base lost /covered min | - | 156.00 | 0.00 | n/a |
| oldest plant order min | 2.49 | 2.22 | - | ok |
| no t2 by minute 20 | 1.00 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.17 | 0.17 | 0.00 | ok, short of aim |
| com minutes on their half | 4.04 | 1.12 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.08 | 0.17 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.40 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.16 | 0.14 | - | ok |
| gun metal guarding less than its cost | 0.35 | 0.35 | - | ok |
| raider repeat kills /10min | 13.24 | 8.70 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -8.64 | -14.60 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.65 | 2.25 | - | ok |
| lost per killed | 1.57 | 1.66 | - | ok |
| reclaimed / killed (neg) | -0.20 | -0.26 | - | worse, within noise (45% of resamples) |
| bare-hands minutes | 0.50 | 0.67 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -5.00 | - | FAIL (worse than release, 97% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.18 | 0.47 | - | ok |
| army joins fights late | 0.28 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.78 | 11.63 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.00 | 2.60 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.69 | 0.70 | - | ok |
| buildings killed unanswered | 0.16 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.17 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.21 | 0.17 | - | ok |
| minutes without a land lab | 0.20 | 0.65 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -980.00 | -420.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.99 | -10.65 | - | worse, within noise (46% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.40 | 0.26 | 0.00 | worse, within noise (67% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | -0.00 | 1.24 | 0.00 | ok |
| wiped bomber runs | 0.00 | 0.36 | 0.00 | ok |
| runs turned back | 0.25 | 0.29 | 0.00 | ok, short of aim |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 26.75 | 20.19 | 0.00 | worse, within noise (77% of resamples) |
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
| air metal lost, share of air trade | 0.30 | 0.40 | - | ok |
| air kills worth less than the plane | 0.56 | 0.42 | - | worse, within noise (79% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.14 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.03 | 0.02 | 0.00 | ok, short of aim |
| ground given up share | 0.20 | 0.17 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -0.93 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 22.00 | 22.00 | - | ok |
| ground cleared then not built on | 0.33 | 0.00 | 0.00 | worse, within noise (54% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.59 | 0.64 | - | worse, within noise (52% of resamples) |
| army share (neg) | 0.52 | 0.39 | - | ok |
| share of the game stalled on energy | 0.32 | 0.46 | - | ok |
| share of the game stalled on metal | 0.19 | 0.33 | - | ok |
| -log income at 20 | -3.37 | -3.53 | - | worse, within noise (53% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.17 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.17 | 0.92 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 5.10 | 47.03 | - | ok |
| same costly building started again unpaid /10min | 0.70 | 0.31 | 0.00 | worse, within noise (71% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.87 | -2.43 | - | ok |
| largest unit type, share of army metal | 0.34 | 0.32 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 472.16 | 375.45 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (6)** over 12 games (12 of our seats, 12 release seats); 20 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
