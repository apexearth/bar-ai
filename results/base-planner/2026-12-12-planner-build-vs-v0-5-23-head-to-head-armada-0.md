<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "planner build vs v0.5.23 head-to-head, Armada, +0", "games": 12, "W": 2, "L": 3, "w": 4, "l": 3, "inc20": 1.52, "verdict": "Our extractors with no turret reaching them 36% vs the release's 16% (new contract check); advanced solars by minute 12 about a third of the release's."} -->
# planner build vs v0.5.23 head-to-head, Armada, +0

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** The lane (planner on, pn36 code plus speed weighted by uncovered ground) against the release, Glacier/Mithril/Comet, 25 min, both +0.
- **Result:** 12 games: won 2, lost 3, timeouts ahead 4, behind 3; income at 20 min x1.52 ours/theirs
- **Verdict:** Our extractors with no turret reaching them 36% vs the release's 16% (new contract check); advanced solars by minute 12 about a third of the release's.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+16f4ef45aabf` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-113955-pn37-h2h-0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-113955-pn37-h2h-0523-Armada\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-8404 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | w | 25.0 | x2.20 | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 6.61 | - | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | w | 25.0 | x3.58 | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | w | 25.0 | x5.55 | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | W | 22.38 | x3.86 | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | w | 25.0 | x1.15 | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | l | 25.0 | x1.30 | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | L | 12.55 | - | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | L | 11.97 | - | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | l | 25.0 | x0.85 | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | L | 22.19 | x0.31 | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | l | 25.0 | x0.66 | 7f1d6f0942+16f4ef45aabf, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-113955-pn37-h2h-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.34 | 4.29 | - | ok |
| t2->4th moho (min) | 7.07 | 7.29 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.37 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.94 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.20 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.33 | 0.00 | ok |
| lone t2 con minutes | 1.00 | 1.33 | 0.00 | ok, short of aim |
| base lost /covered min | 4.17 | 50.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.69 | 2.12 | - | ok |
| no t2 by minute 20 | 0.33 | 0.11 | - | worse, within noise (72% of resamples) |
| frozen minutes | 0.00 | 0.17 | 0.00 | ok |
| com minutes on their half | 1.38 | 2.62 | - | ok |
| com lost on their half | 0.17 | 0.08 | 0.00 | worse, within noise (59% of resamples) |
| mex lost to ticks by 10 min | 2.42 | 1.83 | 0.00 | worse, within noise (50% of resamples) |
| extractors with no turret reaching them | 0.33 | 0.15 | - | FAIL (worse than release, 96% of resamples) |
| raider repeat kills /10min | 12.19 | 9.45 | 0.00 | worse, within noise (74% of resamples) |
| their mex killed /10min (neg) | -9.92 | -15.08 | - | FAIL (worse than release, 96% of resamples) |
| their army / ours, 8-12 min | 0.80 | 1.59 | - | ok |
| lost per killed | 1.13 | 1.56 | - | ok |
| reclaimed / killed (neg) | -0.17 | -0.33 | - | FAIL (worse than release, 93% of resamples) |
| bare-hands minutes | 0.00 | 0.17 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | FAIL (worse than release, 94% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.20 | 0.47 | - | ok |
| army joins fights late | 0.29 | 0.23 | - | worse, within noise (65% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.20 | 9.26 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.67 | 1.53 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.79 | 0.71 | - | ok |
| buildings killed unanswered | 0.22 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.18 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.17 | 0.14 | - | ok |
| minutes without a land lab | 0.00 | 0.36 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1675.00 | -1040.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.60 | -11.77 | - | worse, within noise (68% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.33 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.49 | 0.64 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.58 | 0.33 | 0.00 | worse, within noise (66% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 14.57 | 13.16 | 0.00 | worse, within noise (77% of resamples) |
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
| air metal lost, share of air trade | 0.47 | 0.59 | - | ok |
| air kills worth less than the plane | 0.73 | 0.59 | - | worse, within noise (71% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.14 | 0.07 | 0.00 | worse, within noise (50% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.16 | 0.11 | 0.00 | worse, within noise (51% of resamples) |
| ground given up share | 0.20 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.22 | -1.08 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.42 | 0.25 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.65 | - | ok |
| army share (neg) | 0.49 | 0.44 | - | ok |
| share of the game stalled on energy | 0.32 | 0.48 | - | ok |
| share of the game stalled on metal | 0.17 | 0.34 | - | ok |
| -log income at 20 | -3.90 | -3.26 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.33 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.09 | 0.18 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.33 | 1.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.03 | 38.17 | - | ok |
| same costly building started again unpaid /10min | 0.86 | 0.36 | 0.00 | worse, within noise (76% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.70 | -3.49 | - | ok |
| largest unit type, share of army metal | 0.21 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 364.58 | 376.29 | 0.00 | ok, short of aim |
| games won or ahead | 0.58 | 0.50 | - | ok |

Contract: **FAIL (5)** over 12 games (12 of our seats, 12 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
