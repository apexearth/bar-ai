<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn56e: control, pn56 build vs v0.5.28 on Comet at +50, narrow boxes", "games": 8, "W": 0, "L": 5, "w": 1, "l": 2, "inc20": 0.33, "verdict": ""} -->
# pn56e: control, pn56 build vs v0.5.28 on Comet at +50, narrow boxes

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Was the 0-8 Comet result in pn57a from changes after pn56, or from the planner itself? The pn56 build also lost: 0-5, 3 timeouts, T2 late or never (theirs 10-13 min). The Comet loss is the planner's, not the later changes.
- **Result:** 8 games: won 0, lost 5, timeouts ahead 1, behind 2; income at 20 min x0.33 ours/theirs
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexnano-lane-nano-standard = `7f1d6f0942+0edba68b068f` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-013847-pn56e-Cortex, tournaments\20261213-015226-pn56e-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-013847-pn56e-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-16212 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 911 | 0 | l | 30.0 | x0.66 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261213-013847-pn56e-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 1 | Comet Catcher Remake 1.8 | Cortex | 911 | 1 | L | 19.99 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261213-013847-pn56e-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 912 | 0 | l | 30.0 | x0.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261213-013847-pn56e-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 3 | Comet Catcher Remake 1.8 | Cortex | 912 | 1 | w | 30.0 | x2.90 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261213-013847-pn56e-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Armada | 911 | 0 | L | 24.43 | x0.29 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261213-015226-pn56e-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Armada | 911 | 1 | L | 27.89 | x0.26 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261213-015226-pn56e-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Armada | 912 | 0 | L | 22.44 | x0.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261213-015226-pn56e-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 7 | Comet Catcher Remake 1.8 | Armada | 912 | 1 | L | 22.2 | x0.06 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261213-015226-pn56e-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.17 | 2.42 | - | ok |
| t2->4th moho (min) | 3.80 | 4.66 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.36 | 0.00 | worse, within noise (70% of resamples) |
| adv plant frame x | - | 2.63 | 1.50 | n/a |
| near-done /10k built | 0.05 | 0.18 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.38 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.75 | 0.00 | ok |
| base lost /covered min | 765.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 2.07 | 1.98 | - | ok |
| no t2 by minute 20 | 0.88 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.75 | 0.94 | - | worse, within noise (77% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.50 | 1.75 | 0.00 | worse, within noise (64% of resamples) |
| extractors with no turret reaching them | 0.48 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.12 | 0.04 | - | ok |
| gun metal guarding less than its cost | 0.44 | 0.50 | - | ok |
| raider repeat kills /10min | 26.73 | 12.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -13.88 | -26.87 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.56 | 0.82 | - | ok |
| lost per killed | 2.53 | 0.78 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.17 | -0.22 | - | worse, within noise (74% of resamples) |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -6.50 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.47 | 0.31 | - | FAIL (worse than release, 94% of resamples) |
| army joins fights late | 0.29 | 0.33 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 17.30 | 19.21 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 1.70 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.75 | 0.82 | - | ok |
| buildings killed unanswered | 0.17 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.03 | - | ok |
| minutes without a land lab | 0.09 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -3882.50 | -3280.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.62 | -10.03 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 18.50 | 9.88 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.51 | 0.33 | 0.00 | worse, within noise (71% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.07 | 0.00 | 0.00 | worse, within noise (58% of resamples) |
| wiped bomber runs | 0.62 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.96 | 7.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| nuke volleys that killed nothing | - | 0.33 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.82 | 0.59 | - | FAIL (worse than release, 97% of resamples) |
| air kills worth less than the plane | 0.79 | 0.65 | - | worse, within noise (74% of resamples) |
| strike wing size at first contact (neg) | -2.25 | -2.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.16 | 0.06 | 0.00 | worse, within noise (87% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.25 | 0.18 | 0.00 | worse, within noise (58% of resamples) |
| ground given up share | 0.46 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.11 | -1.58 | - | FAIL (worse than release, 96% of resamples) |
| advanced lab copies before the gantry | 0.38 | 1.75 | 0.00 | ok, short of aim |
| first gantry order minute | 25.00 | 23.88 | - | worse, within noise (79% of resamples) |
| ground cleared then not built on | 0.25 | 0.62 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.72 | - | ok |
| army share (neg) | 0.53 | 0.45 | - | ok |
| share of the game stalled on energy | 0.37 | 0.40 | - | ok |
| share of the game stalled on metal | 0.04 | 0.15 | - | ok |
| -log income at 20 | -4.35 | -5.52 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 9.87 | 6.12 | - | worse, within noise (65% of resamples) |
| heaviest units standing idle, longest min | - | 0.94 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.75 | 0.25 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.88 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.82 | 29.43 | - | ok |
| same costly building started again unpaid /10min | 0.81 | 1.90 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.97 | -11.86 | - | FAIL (worse than release, 96% of resamples) |
| largest unit type, share of army metal | 0.33 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2597.05 | 3184.09 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 4 games (8 of our seats, 8 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
