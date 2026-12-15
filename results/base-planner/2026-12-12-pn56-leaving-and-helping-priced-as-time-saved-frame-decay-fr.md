<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "pn56: leaving and helping priced as time saved, frame decay from the game's rules", "games": 24, "W": 14, "L": 4, "w": 3, "l": 3, "inc20": 5.04, "verdict": ""} -->
# pn56: leaving and helping priced as time saved, frame decay from the game's rules

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** The planner measured what it expected against what happened in eco games: walks were priced right, but hands left half-built frames for other work 400-800 times a game and helpers walked to jobs that finished before they arrived. Leaving is now priced as how much sooner the other job gets done (not its whole worth), a frame left alone decays by the game's own rate and is restarted only by a hand that can raise it, a help is worth the time it takes off the job, and the forced 'fill the crew first' case is gone. Head-to-head vs v0.5.28, 1v1, three maps, both factions.
- **Result:** 24 games: won 14, lost 4, timeouts ahead 3, behind 3; income at 20 min x5.04 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexnano-lane-nano-standard = `7f1d6f0942+0edba68b068f` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-230334-pn56-Cortex, tournaments\20261212-232521-pn56-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-230334-pn56-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-49240 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | W | 18.49 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | W | 15.75 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | W | 23.42 | x30.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | W | 21.73 | x48.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | W | 18.7 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 25.0 | x0.72 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | w | 25.0 | x4.37 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | l | 25.0 | x0.39 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | W | 19.51 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | W | 10.0 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | W | 5.29 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 18.06 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-230334-pn56-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 911 | 0 | W | 22.9 | x18.21 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 18.78 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 912 | 0 | W | 16.75 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 912 | 1 | W | 21.77 | x54.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | W | 23.75 | x9.75 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | w | 25.0 | x1.46 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | l | 25.0 | x1.17 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | w | 25.0 | x7.55 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 16.7 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 23.14 | x1.22 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | L | 4.55 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 19.56 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0edba68b068f | `tournaments/20261212-232521-pn56-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.78 | 4.08 | - | ok |
| t2->4th moho (min) | 4.57 | 6.61 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.30 | 0.00 | ok |
| adv plant frame x | 5.39 | 1.49 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.16 | 0.33 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.08 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 1.00 | 0.00 | ok |
| base lost /covered min | 0.00 | 80.83 | 0.00 | ok |
| oldest plant order min | 1.89 | 1.96 | - | ok |
| no t2 by minute 20 | 0.83 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.42 | 0.75 | 0.00 | ok, short of aim |
| com minutes on their half | 2.21 | 1.67 | - | worse, within noise (53% of resamples) |
| com lost on their half | 0.04 | 0.04 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.54 | 0.88 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.45 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.23 | 0.24 | - | ok |
| gun metal guarding less than its cost | 0.39 | 0.40 | - | ok |
| raider repeat kills /10min | 9.62 | 9.62 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -8.31 | -10.25 | - | ok |
| their army / ours, 8-12 min | 0.99 | 4.03 | - | ok |
| lost per killed | 1.42 | 2.48 | - | ok |
| reclaimed / killed (neg) | -0.19 | -0.28 | - | worse, within noise (69% of resamples) |
| bare-hands minutes | 0.58 | 1.50 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (68% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.13 | 0.52 | - | ok |
| army joins fights late | 0.22 | 0.20 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.33 | 10.67 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.59 | - | worse, within noise (87% of resamples) |
| buildings killed unanswered | 0.18 | 0.22 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.23 | 0.21 | - | ok |
| minutes without a land lab | 0.72 | 1.17 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1800.00 | -560.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.02 | -10.90 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 10.38 | 7.29 | 0.00 | FAIL (worse than release, 97% of resamples) |
| defence under half its target while buildings die | 0.25 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.25 | 0.42 | 0.00 | ok, short of aim |
| minutes without a converter | 0.09 | 1.30 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.08 | 0.33 | 0.00 | ok, short of aim |
| runs turned back | 0.20 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 18.88 | 19.06 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.42 | 0.46 | - | ok |
| air kills worth less than the plane | 0.64 | 0.92 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.07 | 0.40 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.04 | 0.08 | 0.00 | ok, short of aim |
| ground given up share | 0.21 | 0.19 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.12 | -1.01 | - | ok |
| advanced lab copies before the gantry | 0.05 | 0.25 | 0.00 | ok, short of aim |
| first gantry order minute | 21.00 | 21.00 | - | ok |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.70 | - | ok |
| army share (neg) | 0.52 | 0.44 | - | ok |
| share of the game stalled on energy | 0.19 | 0.46 | - | ok |
| share of the game stalled on metal | 0.11 | 0.36 | - | ok |
| -log income at 20 | -4.21 | -2.78 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.29 | 0.25 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.82 | 33.40 | - | ok |
| same costly building started again unpaid /10min | 0.56 | 0.45 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.15 | -1.64 | - | ok |
| largest unit type, share of army metal | 0.31 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 357.35 | 391.94 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (4)** over 12 games (24 of our seats, 24 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
