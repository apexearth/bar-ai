<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Cortex vs v0.5.23: committed crews served by worth", "games": 12, "W": 5, "L": 4, "w": 0, "l": 3, "inc20": 0.78, "verdict": "Both factions 11 won-or-ahead vs 13 (pn41 13 vs 9, pn40 13 vs 10): within noise. Guard coverage 42-55% (release 78-88%), advanced solars 0.1-0.4 at minute 12 (release 2.6-3.6)."} -->
# Cortex vs v0.5.23: committed crews served by worth

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn41: crews decided best-worth first (the base's scale) instead of start order; free hands fill committed crews before any new start.
- **Result:** 12 games: won 5, lost 4, timeouts ahead 0, behind 3; income at 20 min x0.78 ours/theirs
- **Verdict:** Both factions 11 won-or-ahead vs 13 (pn41 13 vs 9, pn40 13 vs 10): within noise. Guard coverage 42-55% (release 78-88%), advanced solars 0.1-0.4 at minute 12 (release 2.6-3.6).
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+02e697e7c86c` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-135457-pn43-worth-0523-Cortex
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-135457-pn43-worth-0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-12980 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | L | 0.08 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | l | 25.0 | x0.23 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | L | 0.09 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | W | 21.54 | x7.94 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | L | 22.18 | x0.13 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | L | 24.45 | x0.09 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | W | 21.84 | x21.62 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | l | 25.0 | x0.60 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | W | 9.47 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | l | 25.0 | x0.65 | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | W | 4.74 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | W | 7.56 | - | 7f1d6f0942+02e697e7c86c, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-135457-pn43-worth-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 7.36 | 2.51 | - | FAIL (worse than release, 100% of resamples) |
| t2->4th moho (min) | 7.78 | 5.41 | 3.00 | worse, within noise (85% of resamples) |
| lab-job leaves/job | 0.00 | 0.28 | 0.00 | ok |
| adv plant frame x | - | 1.15 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.37 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 1.33 | 0.00 | ok |
| base lost /covered min | 0.00 | 38.91 | 0.00 | ok |
| oldest plant order min | 2.83 | 2.06 | - | ok |
| no t2 by minute 20 | 0.86 | 0.43 | - | FAIL (worse than release, 97% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.55 | 1.55 | - | ok |
| com lost on their half | 0.00 | 0.20 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.41 | 0.28 | - | worse, within noise (73% of resamples) |
| economy metal with no gun reaching it | 0.16 | 0.27 | - | ok |
| gun metal guarding less than its cost | 0.29 | 0.50 | - | ok |
| raider repeat kills /10min | 11.99 | 8.35 | 0.00 | worse, within noise (88% of resamples) |
| their mex killed /10min (neg) | -9.17 | -12.08 | - | worse, within noise (67% of resamples) |
| their army / ours, 8-12 min | 0.80 | 1.36 | - | ok |
| lost per killed | 1.53 | 0.93 | - | worse, within noise (62% of resamples) |
| reclaimed / killed (neg) | -0.26 | -0.22 | - | ok |
| bare-hands minutes | 0.20 | 0.40 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.26 | 0.33 | - | ok |
| army joins fights late | 0.25 | 0.17 | - | worse, within noise (70% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.25 | 9.56 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 6.53 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.60 | 0.67 | - | ok |
| buildings killed unanswered | 0.13 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.21 | 0.11 | - | FAIL (worse than release, 93% of resamples) |
| minutes without a land lab | 0.07 | 0.68 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -2180.00 | -490.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.86 | -10.71 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.35 | 0.20 | 0.00 | worse, within noise (72% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.42 | 1.37 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | 0.71 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 15.55 | 9.48 | 0.00 | worse, within noise (58% of resamples) |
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
| air metal lost, share of air trade | 0.11 | 0.53 | - | ok |
| air kills worth less than the plane | 0.60 | 0.44 | - | worse, within noise (79% of resamples) |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.08 | 0.00 | ok |
| ground given up share | 0.20 | 0.14 | 0.00 | worse, within noise (54% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -1.17 | - | worse, within noise (61% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.30 | 0.10 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.59 | 0.67 | - | worse, within noise (60% of resamples) |
| army share (neg) | 0.53 | 0.45 | - | ok |
| share of the game stalled on energy | 0.44 | 0.47 | - | ok |
| share of the game stalled on metal | 0.30 | 0.39 | - | ok |
| -log income at 20 | -3.50 | -4.08 | - | worse, within noise (80% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.25 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.80 | 0.40 | 0.00 | worse, within noise (56% of resamples) |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 7.19 | 56.11 | - | ok |
| same costly building started again unpaid /10min | 0.04 | 0.89 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.99 | -4.35 | - | worse, within noise (68% of resamples) |
| largest unit type, share of army metal | 0.29 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 450.00 | 325.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.60 | 0.50 | - | ok |

Contract: **FAIL (3)** over 10 games (10 of our seats, 10 release seats); 15 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
