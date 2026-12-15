<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn65b: plant reclaim for the T2 bill, on lane nano (confounded)", "games": 24, "W": 3, "L": 9, "w": 4, "l": 8, "inc20": 0.75, "verdict": ""} -->
# pn65b: plant reclaim for the T2 bill, on lane nano (confounded)

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** The planner's new reclaim project (a plant's metal toward the T2 lab's bill, less the line output it gives up) vs v0.5.23 at +50. Ran on lane nano, whose DLL lacks the per-hand retry fix of lane plant, so it is not comparable with pn64b. No reclaim started in any game: the only plant offered was the single working lab, priced as a net loss. Rerun on lane plant as pn65c.
- **Result:** 24 games: won 3, lost 9, timeouts ahead 4, behind 8; income at 20 min x0.75 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (24 games); Apexnano-lane-nano-standard = `7f1d6f0942+21fe1fe26cd0` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-075312-pn65b-Cortex, tournaments\20261213-082501-pn65b-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-082501-pn65b-Armada\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-36684 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | l | 30.0 | x0.46 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 20.03 | - | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | l | 30.0 | x1.39 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | L | 10.63 | - | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | w | 30.0 | x1.06 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | L | 16.37 | - | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | l | 30.0 | x0.91 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | W | 28.47 | x3.83 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | L | 22.17 | x0.24 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 20.9 | x0.28 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | l | 30.0 | x0.78 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 27.81 | x0.79 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-082501-pn65b-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Cortex | 911 | 0 | L | 19.92 | - | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Cortex | 911 | 1 | l | 30.0 | x0.81 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Cortex | 912 | 0 | L | 26.78 | x0.26 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Cortex | 912 | 1 | l | 30.0 | x0.47 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | W | 11.05 | - | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | w | 30.0 | x0.67 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | w | 30.0 | x2.03 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | L | 29.09 | x1.92 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | l | 30.0 | x0.54 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | L | 29.36 | x0.39 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | w | 30.0 | x1.04 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | l | 30.0 | x0.81 | 7f1d6f0942+21fe1fe26cd0, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-075312-pn65b-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.25 | 2.53 | - | ok |
| t2->4th moho (min) | 3.93 | 6.37 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.23 | 0.28 | 0.00 | ok, short of aim |
| adv plant frame x | 5.63 | 1.63 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.30 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.67 | 0.00 | ok |
| lone t2 con minutes | 0.53 | 0.50 | 0.00 | ok, short of aim |
| base lost /covered min | 860.00 | 121.25 | 0.00 | worse, within noise (58% of resamples) |
| oldest plant order min | 2.34 | 2.44 | - | ok |
| no t2 by minute 20 | 0.55 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.25 | 0.00 | ok |
| com minutes on their half | 1.08 | 1.29 | - | ok |
| com lost on their half | 0.12 | 0.04 | 0.00 | worse, within noise (61% of resamples) |
| mex lost to ticks by 10 min | 1.58 | 0.92 | 0.00 | worse, within noise (68% of resamples) |
| extractors with no turret reaching them | 0.37 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.15 | 0.03 | - | worse, within noise (83% of resamples) |
| gun metal guarding less than its cost | 0.45 | 0.39 | - | ok |
| raider repeat kills /10min | 18.71 | 10.80 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -11.16 | -19.18 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.50 | 1.25 | - | ok |
| lost per killed | 3.00 | 1.05 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.22 | - | ok |
| bare-hands minutes | 0.17 | 0.42 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.30 | 0.48 | - | ok |
| army joins fights late | 0.27 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.53 | 15.43 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.47 | 3.96 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | 0.81 | - | ok |
| buildings killed unanswered | 0.12 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.14 | 0.12 | - | ok |
| minutes without a land lab | 0.01 | 0.05 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1095.00 | -935.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.49 | -9.24 | - | FAIL (worse than release, 95% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 22.25 | 9.96 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.37 | 0.24 | 0.00 | FAIL (worse than release, 90% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.82 | 0.47 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.59 | 0.51 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.05 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.94 | 5.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.00 | 0.37 | 0.00 | ok |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.12 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.71 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.77 | 0.66 | - | worse, within noise (85% of resamples) |
| air kills worth less than the plane | 0.77 | 0.69 | - | worse, within noise (77% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.41 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.30 | 0.19 | 0.00 | worse, within noise (76% of resamples) |
| ground given up share | 0.25 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.38 | -1.32 | - | ok |
| advanced lab copies before the gantry | 0.23 | 0.50 | 0.00 | ok, short of aim |
| first gantry order minute | 28.00 | 26.00 | - | worse, within noise (72% of resamples) |
| ground cleared then not built on | 0.50 | 0.21 | 0.00 | worse, within noise (52% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.55 | - | ok |
| army share (neg) | 0.53 | 0.41 | - | ok |
| share of the game stalled on energy | 0.36 | 0.51 | - | ok |
| share of the game stalled on metal | 0.12 | 0.28 | - | ok |
| -log income at 20 | -4.58 | -4.74 | - | worse, within noise (48% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 7.21 | 6.43 | - | ok |
| heaviest units standing idle, longest min | 0.00 | 1.03 | 0.00 | ok |
| armed aircraft held at home, longest min | 0.22 | 0.90 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.08 | 0.29 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.54 | 0.96 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 5.03 | 50.28 | - | ok |
| same costly building started again unpaid /10min | 0.97 | 1.34 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.86 | -6.72 | - | worse, within noise (67% of resamples) |
| largest unit type, share of army metal | 0.23 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1652.50 | 2066.79 | 0.00 | ok, short of aim |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 12 games (24 of our seats, 24 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
