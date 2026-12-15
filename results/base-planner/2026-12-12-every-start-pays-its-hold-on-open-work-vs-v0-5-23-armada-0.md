<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "every start pays its hold on open work, vs v0.5.23, Armada, +0", "games": 12, "W": 7, "L": 1, "w": 1, "l": 3, "inc20": 2.03, "verdict": "Missed its aim: our T2 lab still never finished in 7 of 12 Cortex games (6 of 12 before). Within noise overall. Reverted."} -->
# every start pays its hold on open work, vs v0.5.23, Armada, +0

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Non-ladder starts (towers etc.) priced by the plan's time to target stretched by the metal they take from open frames, so the T2 lab gets help. Head-to-head vs v0.5.23, Glacier/Mithril/Comet, 25 min, both +0.
- **Result:** 12 games: won 7, lost 1, timeouts ahead 1, behind 3; income at 20 min x2.03 ours/theirs
- **Verdict:** Missed its aim: our T2 lab still never finished in 7 of 12 Cortex games (6 of 12 before). Within noise overall. Reverted.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+a860c7556186` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-120431-pn38-hold-0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-120431-pn38-hold-0523-Armada\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-22792 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | l | 25.0 | x0.49 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | w | 25.0 | x2.33 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | W | 20.84 | x8.49 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | W | 24.04 | x2.62 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | W | 8.28 | - | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | l | 25.0 | x0.39 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | W | 20.32 | x51.73 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | l | 25.0 | x0.29 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 16.14 | - | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 19.58 | - | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 13.6 | - | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | W | 13.23 | - | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-120431-pn38-hold-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.43 | 2.40 | - | worse, within noise (76% of resamples) |
| t2->4th moho (min) | 6.36 | 4.46 | 3.00 | FAIL (worse than release, 90% of resamples) |
| lab-job leaves/job | 0.38 | 0.27 | 0.00 | worse, within noise (43% of resamples) |
| adv plant frame x | - | 1.16 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.10 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.33 | 0.00 | ok |
| lone t2 con minutes | 0.29 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 25.00 | 20.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.27 | 2.01 | - | ok |
| no t2 by minute 20 | 0.14 | 0.43 | - | ok |
| frozen minutes | 0.00 | 0.17 | 0.00 | ok |
| com minutes on their half | 2.67 | 1.62 | - | worse, within noise (76% of resamples) |
| com lost on their half | 0.00 | 0.08 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.83 | 0.50 | 0.00 | worse, within noise (84% of resamples) |
| extractors with no turret reaching them | 0.36 | 0.19 | - | worse, within noise (83% of resamples) |
| raider repeat kills /10min | 10.24 | 8.13 | 0.00 | worse, within noise (72% of resamples) |
| their mex killed /10min (neg) | -6.94 | -12.65 | - | FAIL (worse than release, 96% of resamples) |
| their army / ours, 8-12 min | 0.67 | 2.27 | - | ok |
| lost per killed | 1.50 | 1.52 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.22 | - | ok |
| bare-hands minutes | 0.00 | 0.83 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.21 | 0.38 | - | ok |
| army joins fights late | 0.26 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.08 | 7.85 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.81 | 0.63 | - | worse, within noise (89% of resamples) |
| buildings killed unanswered | 0.08 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.21 | 0.12 | - | FAIL (worse than release, 90% of resamples) |
| minutes without a land lab | 0.04 | 0.80 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1615.00 | -1642.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.60 | -12.70 | - | worse, within noise (87% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.30 | 0.23 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.37 | 2.04 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.58 | 0.39 | 0.00 | worse, within noise (55% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.92 | 17.33 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.47 | 0.58 | - | ok |
| air kills worth less than the plane | 0.63 | 0.72 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.33 | 0.15 | 0.00 | worse, within noise (72% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.11 | 0.20 | 0.00 | ok, short of aim |
| ground given up share | 0.21 | 0.16 | 0.00 | worse, within noise (46% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.19 | -1.19 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.11 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.61 | - | ok |
| army share (neg) | 0.48 | 0.44 | - | ok |
| share of the game stalled on energy | 0.29 | 0.54 | - | ok |
| share of the game stalled on metal | 0.21 | 0.45 | - | ok |
| -log income at 20 | -3.82 | -3.05 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.42 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.50 | 0.92 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.24 | 44.91 | - | ok |
| same costly building started again unpaid /10min | 0.40 | 0.82 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.14 | -3.56 | - | ok |
| largest unit type, share of army metal | 0.26 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 527.71 | 308.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (3)** over 12 games (12 of our seats, 12 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
