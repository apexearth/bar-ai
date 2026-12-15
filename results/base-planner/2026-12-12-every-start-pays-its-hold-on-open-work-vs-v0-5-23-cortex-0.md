<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "every start pays its hold on open work, vs v0.5.23, Cortex, +0", "games": 12, "W": 3, "L": 4, "w": 1, "l": 4, "inc20": 1.01, "verdict": "Missed its aim: our T2 lab still never finished in 7 of 12 Cortex games (6 of 12 before). Within noise overall. Reverted."} -->
# every start pays its hold on open work, vs v0.5.23, Cortex, +0

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Non-ladder starts (towers etc.) priced by the plan's time to target stretched by the metal they take from open frames, so the T2 lab gets help. Head-to-head vs v0.5.23, Glacier/Mithril/Comet, 25 min, both +0.
- **Result:** 12 games: won 3, lost 4, timeouts ahead 1, behind 4; income at 20 min x1.01 ours/theirs
- **Verdict:** Missed its aim: our T2 lab still never finished in 7 of 12 Cortex games (6 of 12 before). Within noise overall. Reverted.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+a860c7556186` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-115326-pn38-hold-0523-Cortex
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-115326-pn38-hold-0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-32012 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | l | 25.0 | x0.54 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | w | 25.0 | x1.89 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | l | 25.0 | x0.74 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | l | 25.0 | x2.04 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | W | 16.13 | - | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 25.0 | x0.44 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | W | 21.25 | x37.75 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | W | 11.46 | - | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | L | 8.48 | - | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | L | 21.97 | x0.11 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | L | 18.83 | - | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 21.78 | x0.39 | 7f1d6f0942+a860c7556186, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-115326-pn38-hold-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.44 | 2.70 | - | ok |
| t2->4th moho (min) | 2.13 | 6.79 | 3.00 | ok |
| lab-job leaves/job | 0.00 | 0.36 | 0.00 | ok |
| adv plant frame x | - | 1.83 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.16 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.17 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 1.67 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 124.00 | 0.00 | ok |
| oldest plant order min | 3.26 | 2.31 | - | ok |
| no t2 by minute 20 | 0.88 | 0.38 | - | FAIL (worse than release, 95% of resamples) |
| frozen minutes | 0.00 | 0.33 | 0.00 | ok |
| com minutes on their half | 1.54 | 2.17 | - | ok |
| com lost on their half | 0.08 | 0.08 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.41 | 0.20 | - | FAIL (worse than release, 93% of resamples) |
| raider repeat kills /10min | 14.49 | 8.33 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -9.06 | -15.41 | - | FAIL (worse than release, 94% of resamples) |
| their army / ours, 8-12 min | 0.74 | 1.75 | - | ok |
| lost per killed | 1.52 | 1.20 | - | worse, within noise (60% of resamples) |
| reclaimed / killed (neg) | -0.30 | -0.25 | - | ok |
| bare-hands minutes | 0.00 | 0.17 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.25 | 0.40 | - | ok |
| army joins fights late | 0.23 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.77 | 10.11 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 2.54 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.75 | - | ok |
| buildings killed unanswered | 0.14 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.20 | 0.18 | - | ok |
| minutes without a land lab | 0.00 | 0.87 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1407.50 | -350.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.86 | -9.36 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.32 | 0.19 | 0.00 | worse, within noise (60% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.42 | 0.35 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.19 | 0.28 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 17.65 | 17.18 | 0.00 | ok, short of aim |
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
| heavy bombers zeroed before a run | 0.00 | 0.09 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.40 | 0.44 | - | ok |
| air kills worth less than the plane | 0.57 | 0.50 | - | worse, within noise (65% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.13 | 0.10 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.07 | 0.13 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.16 | 0.00 | worse, within noise (76% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.04 | -1.37 | - | worse, within noise (89% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 22.00 | 22.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.25 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.58 | 0.69 | - | FAIL (worse than release, 98% of resamples) |
| army share (neg) | 0.47 | 0.39 | - | ok |
| share of the game stalled on energy | 0.43 | 0.49 | - | ok |
| share of the game stalled on metal | 0.32 | 0.38 | - | ok |
| -log income at 20 | -3.26 | -3.02 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.08 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.83 | 0.67 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.83 | 48.88 | - | ok |
| same costly building started again unpaid /10min | 0.55 | 0.31 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.35 | -4.10 | - | worse, within noise (57% of resamples) |
| largest unit type, share of army metal | 0.29 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 357.92 | 267.08 | 0.00 | ok, short of aim |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (6)** over 12 games (12 of our seats, 12 release seats); 16 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
