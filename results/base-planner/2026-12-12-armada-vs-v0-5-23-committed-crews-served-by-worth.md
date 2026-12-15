<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Armada vs v0.5.23: committed crews served by worth", "games": 12, "W": 4, "L": 4, "w": 2, "l": 2, "inc20": 0.85, "verdict": "Both factions 11 won-or-ahead vs 13 (pn41 13 vs 9, pn40 13 vs 10): within noise. Guard coverage 42-55% (release 78-88%), advanced solars 0.1-0.4 at minute 12 (release 2.6-3.6)."} -->
# Armada vs v0.5.23: committed crews served by worth

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn41: crews decided best-worth first (the base's scale) instead of start order; free hands fill committed crews before any new start.
- **Result:** 12 games: won 4, lost 4, timeouts ahead 2, behind 2; income at 20 min x0.85 ours/theirs
- **Verdict:** Both factions 11 won-or-ahead vs 13 (pn41 13 vs 9, pn40 13 vs 10): within noise. Guard coverage 42-55% (release 78-88%), advanced solars 0.1-0.4 at minute 12 (release 2.6-3.6).
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+02e697e7c86c` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-140945-pn43-worth-0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-140945-pn43-worth-0523-Armada\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-50184 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | w | 25.0 | x2.81 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 5.97 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | L | 17.31 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | L | 19.58 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | l | 25.0 | x0.27 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | W | 19.49 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | w | 25.0 | x1.14 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | l | 25.0 | x0.60 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 10.34 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 15.58 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | L | 18.01 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | W | 17.49 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-140945-pn43-worth-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.93 | 4.24 | - | ok |
| t2->4th moho (min) | 2.92 | 8.12 | 3.00 | ok |
| lab-job leaves/job | 0.00 | 0.31 | 0.00 | ok |
| adv plant frame x | - | 1.92 | 1.50 | n/a |
| near-done /10k built | 0.13 | 0.28 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.20 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.40 | 0.00 | ok |
| base lost /covered min | 25.00 | 89.17 | 0.00 | ok, short of aim |
| oldest plant order min | 1.43 | 2.10 | - | ok |
| no t2 by minute 20 | 1.00 | 0.25 | - | FAIL (worse than release, 99% of resamples) |
| frozen minutes | 0.00 | 0.33 | 0.00 | ok |
| com minutes on their half | 3.75 | 1.38 | - | FAIL (worse than release, 99% of resamples) |
| com lost on their half | 0.00 | 0.08 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.75 | 1.08 | 0.00 | worse, within noise (64% of resamples) |
| extractors with no turret reaching them | 0.39 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.18 | 0.11 | - | ok |
| gun metal guarding less than its cost | 0.32 | 0.42 | - | ok |
| raider repeat kills /10min | 10.77 | 8.83 | 0.00 | worse, within noise (69% of resamples) |
| their mex killed /10min (neg) | -8.89 | -13.44 | - | worse, within noise (86% of resamples) |
| their army / ours, 8-12 min | 0.51 | 2.75 | - | ok |
| lost per killed | 1.08 | 1.64 | - | ok |
| reclaimed / killed (neg) | -0.27 | -0.35 | - | worse, within noise (81% of resamples) |
| bare-hands minutes | 0.17 | 0.67 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -6.00 | - | FAIL (worse than release, 96% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.06 | 0.02 | 0.00 | worse, within noise (85% of resamples) |
| army lost outgunned | 0.20 | 0.43 | - | ok |
| army joins fights late | 0.25 | 0.18 | - | worse, within noise (73% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.96 | 10.25 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.58 | - | worse, within noise (72% of resamples) |
| buildings killed unanswered | 0.08 | 0.31 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.27 | 0.00 | ok, short of aim |
| army off the line | 0.24 | 0.20 | - | ok |
| minutes without a land lab | 0.00 | 1.43 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2460.00 | -580.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -15.70 | -8.97 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.30 | 0.22 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.50 | 0.00 | ok |
| minutes without a converter | 0.64 | 0.36 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.67 | 0.47 | 0.00 | worse, within noise (64% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 19.25 | 17.74 | 0.00 | worse, within noise (69% of resamples) |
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
| air metal lost, share of air trade | 0.63 | 0.52 | - | worse, within noise (58% of resamples) |
| air kills worth less than the plane | 0.75 | 0.80 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.75 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.12 | 0.10 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.12 | 0.02 | 0.00 | worse, within noise (63% of resamples) |
| ground given up share | 0.22 | 0.16 | 0.00 | worse, within noise (55% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.86 | -1.04 | - | worse, within noise (67% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 18.00 | 18.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.66 | - | ok |
| army share (neg) | 0.62 | 0.48 | - | ok |
| share of the game stalled on energy | 0.22 | 0.44 | - | ok |
| share of the game stalled on metal | 0.10 | 0.32 | - | ok |
| -log income at 20 | -3.20 | -3.84 | - | worse, within noise (74% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.45 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | 0.33 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.53 | 52.75 | - | ok |
| same costly building started again unpaid /10min | 0.34 | 0.48 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.19 | -4.03 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 628.57 | 354.17 | 0.00 | worse, within noise (18% of resamples) |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (4)** over 12 games (12 of our seats, 12 release seats); 18 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
