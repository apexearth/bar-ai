<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "pn54 a generator's first move priced on one unit, vs v0.5.23", "games": 24, "W": 8, "L": 4, "w": 4, "l": 8, "inc20": 1.17, "verdict": "Decided 8-4, 13 won-or-ahead vs 11 lost-or-behind; pn53 on the same seeds had 8-1. Energy still empty 19-29% of samples from minute 6 (release 1-24%), metal bank full 36-53% from minute 12. Generators still rarely started by the planner. Kept as the correct comparison; the energy gap is still open."} -->
# pn54 a generator's first move priced on one unit, vs v0.5.23

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Revert pn48: the planner prices a generator's first move on one unit, as it does an extractor's, instead of a whole batch of 35-113 turbines that made a generator unable to come first. Built on pn53's spendable power.
- **Result:** 24 games: won 8, lost 4, timeouts ahead 4, behind 8; income at 20 min x1.17 ours/theirs
- **Verdict:** Decided 8-4, 13 won-or-ahead vs 11 lost-or-behind; pn53 on the same seeds had 8-1. Energy still empty 19-29% of samples from minute 6 (release 1-24%), metal bank full 36-53% from minute 12. Generators still rarely started by the planner. Kept as the correct comparison; the energy gap is still open.
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (24 games); Apexnano-lane-nano-standard = `7f1d6f0942+cd6ac70b0ef2` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-210244-pn54-onegen-0523-Cortex, tournaments\20261212-212244-pn54-onegen-0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-210244-pn54-onegen-0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-36108 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | W | 20.68 | x12.14 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | W | 0.08 | - | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | L | 0.08 | - | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | l | 25.0 | x0.69 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | W | 21.94 | x47.98 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 25.0 | x0.31 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | W | 16.8 | - | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | L | 23.55 | x0.19 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | l | 25.0 | x0.33 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | l | 25.0 | x0.11 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | l | 25.0 | x1.34 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | W | 15.67 | - | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-210244-pn54-onegen-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 911 | 0 | w | 25.0 | x5.18 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 911 | 1 | w | 25.0 | x1.92 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 912 | 0 | l | 25.0 | x0.60 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 912 | 1 | w | 25.0 | x7.19 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | l | 25.0 | x0.40 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | l | 25.0 | x0.13 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | w | 25.0 | x1.90 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | L | 22.32 | x0.14 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 19.73 | - | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 15.85 | - | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 24.5 | x21.20 | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | W | 6.66 | - | 7f1d6f0942+cd6ac70b0ef2, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-212244-pn54-onegen-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.57 | 2.88 | - | ok |
| t2->4th moho (min) | 7.39 | 6.57 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.50 | 0.00 | ok |
| adv plant frame x | - | 1.47 | 1.50 | n/a |
| near-done /10k built | 0.04 | 0.08 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 1.20 | 0.77 | 0.00 | ok, short of aim |
| base lost /covered min | 12.50 | 10.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.69 | 2.21 | - | ok |
| no t2 by minute 20 | 0.76 | 0.41 | - | worse, within noise (85% of resamples) |
| frozen minutes | 0.00 | 0.82 | 0.00 | ok |
| com minutes on their half | 2.89 | 2.25 | - | worse, within noise (53% of resamples) |
| com lost on their half | 0.00 | 0.05 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.41 | 0.36 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.42 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.24 | 0.21 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.51 | - | ok |
| raider repeat kills /10min | 12.25 | 8.03 | 0.00 | FAIL (worse than release, 96% of resamples) |
| their mex killed /10min (neg) | -8.60 | -12.16 | - | FAIL (worse than release, 92% of resamples) |
| their army / ours, 8-12 min | 0.66 | 2.30 | - | ok |
| lost per killed | 1.44 | 1.96 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.26 | - | ok |
| bare-hands minutes | 0.45 | 1.82 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.25 | 0.49 | - | ok |
| army joins fights late | 0.24 | 0.20 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.13 | 8.42 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.73 | 1.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.69 | 0.64 | - | ok |
| buildings killed unanswered | 0.12 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.22 | 0.22 | - | ok |
| minutes without a land lab | 0.45 | 1.01 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1725.00 | -685.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.90 | -9.48 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.34 | 0.27 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.36 | 0.00 | ok |
| minutes without a converter | 2.17 | 1.26 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.28 | 0.23 | 0.00 | ok, short of aim |
| runs turned back | 0.38 | 0.15 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 20.56 | 14.92 | 0.00 | worse, within noise (89% of resamples) |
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
| air metal lost, share of air trade | 0.49 | 0.40 | - | worse, within noise (63% of resamples) |
| air kills worth less than the plane | 0.75 | 0.48 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.28 | 0.06 | 0.00 | worse, within noise (84% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.10 | 0.20 | 0.00 | ok, short of aim |
| ground given up share | 0.22 | 0.18 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.99 | -1.25 | - | worse, within noise (87% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.21 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.05 | 0.05 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.65 | - | ok |
| army share (neg) | 0.51 | 0.42 | - | ok |
| share of the game stalled on energy | 0.27 | 0.44 | - | ok |
| share of the game stalled on metal | 0.16 | 0.32 | - | ok |
| -log income at 20 | -3.30 | -3.29 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.08 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.33 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.23 | 0.86 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.78 | 37.00 | - | ok |
| same costly building started again unpaid /10min | 0.17 | 0.61 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.38 | -2.90 | - | ok |
| largest unit type, share of army metal | 0.29 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 438.54 | 301.04 | 0.00 | ok, short of aim |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (6)** over 12 games (22 of our seats, 22 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
