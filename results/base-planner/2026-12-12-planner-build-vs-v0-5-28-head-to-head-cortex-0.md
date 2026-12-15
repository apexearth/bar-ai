<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "planner build vs v0.5.28 head-to-head, Cortex, +0", "games": 6, "W": 1, "L": 0, "w": 3, "l": 2, "inc20": 0.64, "verdict": "Our extractors with no turret reaching them 36% vs the release's 16% (new contract check); advanced solars by minute 12 about a third of the release's."} -->
# planner build vs v0.5.28 head-to-head, Cortex, +0

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** The lane (planner on, pn36 code plus speed weighted by uncovered ground) against the release, Glacier/Mithril/Comet, 25 min, both +0.
- **Result:** 6 games: won 1, lost 0, timeouts ahead 3, behind 2; income at 20 min x0.64 ours/theirs
- **Verdict:** Our extractors with no turret reaching them 36% vs the release's 16% (new contract check); advanced solars by minute 12 about a third of the release's.
- **Game build tested:** test-32189-2da8472 (6 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexnano-lane-nano-standard = `7f1d6f0942+16f4ef45aabf` (6 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-111529-pn37-h2h-0528-Cortex
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-111529-pn37-h2h-0528-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-32256 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | w | 25.0 | x1.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-111529-pn37-h2h-0528-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | w | 25.0 | x1.18 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-111529-pn37-h2h-0528-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | W | 16.31 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-111529-pn37-h2h-0528-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 3 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | w | 25.0 | x2.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-111529-pn37-h2h-0528-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 4 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | l | 25.0 | x0.23 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-111529-pn37-h2h-0528-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | l | 25.0 | x0.17 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+16f4ef45aabf | `tournaments/20261212-111529-pn37-h2h-0528-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.57 | 5.07 | - | ok |
| t2->4th moho (min) | 5.49 | 8.45 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.17 | 0.33 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.80 | 1.50 | n/a |
| near-done /10k built | 0.08 | 0.15 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 1.00 | 0.00 | ok |
| base lost /covered min | 2460.50 | 123.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 3.41 | 2.68 | - | ok |
| no t2 by minute 20 | 0.40 | 0.20 | - | worse, within noise (60% of resamples) |
| frozen minutes | 0.33 | 1.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.83 | 0.75 | - | worse, within noise (76% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.34 | 0.17 | - | worse, within noise (90% of resamples) |
| raider repeat kills /10min | 12.12 | 9.69 | 0.00 | worse, within noise (76% of resamples) |
| their mex killed /10min (neg) | -10.07 | -13.51 | - | worse, within noise (66% of resamples) |
| their army / ours, 8-12 min | 0.94 | 2.35 | - | ok |
| lost per killed | 0.99 | 2.07 | - | ok |
| reclaimed / killed (neg) | -0.24 | -0.20 | - | ok |
| bare-hands minutes | 0.00 | 1.33 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -4.50 | - | worse, within noise (75% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.20 | 0.51 | - | ok |
| army joins fights late | 0.25 | 0.19 | - | worse, within noise (48% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.90 | 8.33 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.72 | 0.63 | - | ok |
| buildings killed unanswered | 0.12 | 0.25 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.30 | 0.00 | ok, short of aim |
| army off the line | 0.21 | 0.19 | - | ok |
| minutes without a land lab | 0.00 | 1.18 | 0.00 | ok |
| army when the advanced lab starts (neg) | -700.00 | -280.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.07 | -12.78 | - | worse, within noise (71% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.22 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 3.07 | 0.00 | ok |
| wiped bomber runs | 0.17 | 0.50 | 0.00 | ok, short of aim |
| runs turned back | 0.20 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.40 | 8.74 | 0.00 | worse, within noise (72% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.17 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.46 | 0.57 | - | ok |
| air kills worth less than the plane | 0.50 | 0.69 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.06 | 0.00 | 0.00 | worse, within noise (53% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.37 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| ground given up share | 0.26 | 0.16 | 0.00 | FAIL (worse than release, 92% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.36 | -1.44 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.17 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.50 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.65 | 0.81 | - | FAIL (worse than release, 94% of resamples) |
| army share (neg) | 0.46 | 0.40 | - | ok |
| share of the game stalled on energy | 0.39 | 0.49 | - | ok |
| share of the game stalled on metal | 0.26 | 0.36 | - | ok |
| -log income at 20 | -3.40 | -3.84 | - | worse, within noise (59% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.67 | 0.33 | 0.00 | worse, within noise (61% of resamples) |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.01 | 37.18 | - | ok |
| same costly building started again unpaid /10min | 1.11 | 0.35 | 0.00 | FAIL (worse than release, 97% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.20 | -3.16 | - | ok |
| largest unit type, share of army metal | 0.27 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 205.21 | 575.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (5)** over 6 games (6 of our seats, 6 release seats); 20 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
