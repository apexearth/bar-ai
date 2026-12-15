<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "planner build vs v0.5.28 head-to-head, Armada, +0", "games": 6, "W": 2, "L": 2, "w": 2, "l": 0, "inc20": 3.33, "verdict": "Our extractors with no turret reaching them 36% vs the release's 16% (new contract check); advanced solars by minute 12 about a third of the release's."} -->
# planner build vs v0.5.28 head-to-head, Armada, +0

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** The lane (planner on, pn36 code plus speed weighted by uncovered ground) against the release, Glacier/Mithril/Comet, 25 min, both +0.
- **Result:** 6 games: won 2, lost 2, timeouts ahead 2, behind 0; income at 20 min x3.33 ours/theirs
- **Verdict:** Our extractors with no turret reaching them 36% vs the release's 16% (new contract check); advanced solars by minute 12 about a third of the release's.
- **Game build tested:** test-32189-2da8472 (6 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexnano-lane-nano-standard = `7f1d6f0942+16f4ef45aabf` (6 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-112119-pn37-h2h-0528-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-112119-pn37-h2h-0528-Armada\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-26644 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | w | 25.0 | x2.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-112119-pn37-h2h-0528-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | L | 17.16 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-112119-pn37-h2h-0528-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | L | 14.94 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-112119-pn37-h2h-0528-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 3 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | W | 11.99 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-112119-pn37-h2h-0528-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 4 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | w | 25.0 | x5.52 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-112119-pn37-h2h-0528-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | W | 10.71 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-112119-pn37-h2h-0528-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.40 | 3.41 | - | ok |
| t2->4th moho (min) | 0.96 | 5.34 | 3.00 | ok |
| lab-job leaves/job | 0.00 | 0.53 | 0.00 | ok |
| adv plant frame x | - | 1.16 | 1.50 | n/a |
| near-done /10k built | 0.03 | 0.18 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 1.00 | 0.00 | ok |
| base lost /covered min | 37.50 | 75.67 | 0.00 | ok, short of aim |
| oldest plant order min | 1.96 | 1.98 | - | ok |
| no t2 by minute 20 | 0.50 | 0.50 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.67 | 2.00 | - | ok |
| com lost on their half | 0.17 | 0.17 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.17 | 1.67 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.36 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 6.32 | 7.26 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.06 | -10.81 | - | ok |
| their army / ours, 8-12 min | 0.59 | 1.16 | - | ok |
| lost per killed | 0.91 | 1.44 | - | ok |
| reclaimed / killed (neg) | -0.20 | -0.27 | - | worse, within noise (70% of resamples) |
| bare-hands minutes | 0.00 | 0.33 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.11 | 0.37 | - | ok |
| army joins fights late | 0.22 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.16 | 10.72 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.71 | - | ok |
| buildings killed unanswered | 0.24 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.17 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.24 | 0.09 | - | FAIL (worse than release, 98% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1550.00 | -1430.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.80 | -11.46 | - | worse, within noise (61% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.25 | 0.16 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.02 | 1.02 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 18.12 | 19.50 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.55 | 0.59 | - | ok |
| air kills worth less than the plane | 0.71 | 1.00 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.05 | 0.64 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.53 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.12 | 0.15 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.22 | -1.12 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.33 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.65 | - | ok |
| army share (neg) | 0.50 | 0.48 | - | ok |
| share of the game stalled on energy | 0.34 | 0.44 | - | ok |
| share of the game stalled on metal | 0.23 | 0.31 | - | ok |
| -log income at 20 | -4.17 | -2.97 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.50 | 0.83 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 4.66 | 42.48 | - | ok |
| same costly building started again unpaid /10min | 0.66 | 0.50 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.33 | -2.41 | - | ok |
| largest unit type, share of army metal | 0.32 | 0.26 | - | worse, within noise (55% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 415.94 | 389.58 | 0.00 | ok, short of aim |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (3)** over 6 games (6 of our seats, 6 release seats); 18 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
