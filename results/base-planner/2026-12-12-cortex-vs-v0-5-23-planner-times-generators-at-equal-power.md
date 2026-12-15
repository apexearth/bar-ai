<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Cortex vs v0.5.23: planner times generators at equal power", "games": 12, "W": 0, "L": 2, "w": 5, "l": 5, "inc20": 1.23, "verdict": "Missed its aim: advanced solars 0.0 at minute 12 (release 2.2-3.8); the energy proposer itself still times a solar batch sooner. 6-3 decided, timeouts 7 ahead 8 behind: 13 won-or-ahead vs 11 (within noise)."} -->
# Cortex vs v0.5.23: planner times generators at equal power

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn46: the planner's own ranking timed one generator against one (a solar always arrived first); generators now timed in the same equal-power batch the energy proposer uses.
- **Result:** 12 games: won 0, lost 2, timeouts ahead 5, behind 5; income at 20 min x1.23 ours/theirs
- **Verdict:** Missed its aim: advanced solars 0.0 at minute 12 (release 2.2-3.8); the energy proposer itself still times a solar batch sooner. 6-3 decided, timeouts 7 ahead 8 behind: 13 won-or-ahead vs 11 (within noise).
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+4073bb1c9f55` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-164016-pn48-eqpower-0523-Cortex
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-164016-pn48-eqpower-0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-45244 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | L | 16.9 | - | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | w | 25.0 | x1.40 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | w | 25.0 | x9.04 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | w | 25.0 | x16.51 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | l | 25.0 | x0.94 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 25.0 | x1.04 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | w | 25.0 | x1.19 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | l | 25.0 | x1.18 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | l | 25.0 | x0.58 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | w | 25.0 | x0.84 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | l | 25.0 | x0.85 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 23.93 | x0.08 | 7f1d6f0942+4073bb1c9f55, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-164016-pn48-eqpower-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.18 | 3.69 | - | ok |
| t2->4th moho (min) | 3.78 | 6.47 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.17 | 0.44 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.70 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.34 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.20 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 1.20 | 0.00 | ok |
| base lost /covered min | 0.00 | 42.75 | 0.00 | ok |
| oldest plant order min | 3.00 | 2.93 | - | ok |
| no t2 by minute 20 | 0.91 | 0.36 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.33 | 0.00 | ok |
| com minutes on their half | 3.12 | 2.08 | - | worse, within noise (63% of resamples) |
| com lost on their half | 0.08 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.44 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.18 | 0.11 | - | ok |
| gun metal guarding less than its cost | 0.27 | 0.41 | - | ok |
| raider repeat kills /10min | 14.09 | 9.12 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -10.30 | -17.01 | - | FAIL (worse than release, 99% of resamples) |
| their army / ours, 8-12 min | 0.98 | 1.92 | - | ok |
| lost per killed | 1.72 | 1.09 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.30 | -0.26 | - | ok |
| bare-hands minutes | 0.00 | 0.50 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -4.50 | - | worse, within noise (59% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.06 | 0.07 | 0.00 | ok, short of aim |
| army lost outgunned | 0.19 | 0.49 | - | ok |
| army joins fights late | 0.24 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.92 | 10.86 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 2.13 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.74 | - | ok |
| buildings killed unanswered | 0.16 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.19 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.21 | 0.19 | - | ok |
| minutes without a land lab | 0.00 | 0.97 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2250.00 | -420.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -16.75 | -8.95 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.36 | 0.21 | 0.00 | worse, within noise (82% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.62 | 0.71 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.75 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 21.22 | 15.98 | 0.00 | worse, within noise (64% of resamples) |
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
| heavy bombers zeroed before a run | 0.00 | 0.17 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.74 | 0.54 | - | worse, within noise (84% of resamples) |
| air kills worth less than the plane | 0.71 | 0.33 | - | FAIL (worse than release, 96% of resamples) |
| strike wing size at first contact (neg) | -1.50 | -1.25 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.20 | 0.08 | 0.00 | worse, within noise (64% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.15 | 0.09 | 0.00 | worse, within noise (59% of resamples) |
| ground given up share | 0.22 | 0.13 | 0.00 | FAIL (worse than release, 91% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.17 | -1.08 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.08 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.60 | 0.62 | - | ok |
| army share (neg) | 0.53 | 0.39 | - | ok |
| share of the game stalled on energy | 0.35 | 0.54 | - | ok |
| share of the game stalled on metal | 0.19 | 0.40 | - | ok |
| -log income at 20 | -3.82 | -3.87 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 1.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.08 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.42 | 1.33 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.40 | 55.31 | - | ok |
| same costly building started again unpaid /10min | 0.70 | 0.56 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.98 | -3.56 | - | ok |
| largest unit type, share of army metal | 0.33 | 0.32 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 722.92 | 218.75 | 0.00 | worse, within noise (72% of resamples) |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (9)** over 12 games (12 of our seats, 12 release seats); 17 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
