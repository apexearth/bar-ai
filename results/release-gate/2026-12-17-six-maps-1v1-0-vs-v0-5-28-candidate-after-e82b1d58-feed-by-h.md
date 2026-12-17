<!-- meta {"date": "2026-12-17", "topic": "release-gate", "title": "Six maps 1v1 +0 vs v0.5.28: candidate after e82b1d58 (feed by hands, shields, anti-nuke)", "games": 18, "W": 7, "L": 3, "w": 4, "l": 4, "inc20": 1.38, "verdict": "ahead of v0.5.28 (11 ahead, 7 behind counting timeouts); 2.5 extractors short at minute 5 (contract FAIL), the anti-nuke priced but unbuilt in the one game their silo stood"} -->
# Six maps 1v1 +0 vs v0.5.28: candidate after e82b1d58 (feed by hands, shields, anti-nuke)

- **Date:** 2026-12-17
- **Topic:** release-gate
- **Purpose:** Candidate after checkpoint e82b1d58: open frames book feed only for the hands left to them (energy spoken for by crewless frames had read as none spare), shields read on the guns' scale, anti-nuke priced against an assumed silo past the half of apex_nuke_assume_from and over every building a missile takes, seat-local threat (inert in 1v1). Old DLL. 1v1 +0, 3 games each on six maps, factions rotating.
- **Result:** 18 games: won 7, lost 3, timeouts ahead 4, behind 4; income at 20 min x1.38 ours/theirs
- **Verdict:** ahead of v0.5.28 (11 ahead, 7 behind counting timeouts); 2.5 extractors short at minute 5 (contract FAIL), the anti-nuke priced but unbuilt in the one game their silo stood
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexnano-lane-nano-standard = `e82b1d5846+fba5ec66904a` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | W | 13.3 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-100707-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | L | 8.61 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-100826-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | W | 24.99 | x1.72 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-100929-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x2.25 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-101154-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x1.50 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-101438-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.16 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-101809-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 21.83 | x2.07 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-102106-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x1.14 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-102404-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | l | 35.0 | x0.90 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-103131-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Great Divide V1 | Cortex | None | 0 | W | 20.23 | x27.54 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-103808-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 10 | Great Divide V1 | Legion | None | 0 | L | 31.88 | x0.79 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-104000-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 11 | Great Divide V1 | Armada | None | 0 | L | 26.64 | x0.84 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-104254-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 25.91 | x2.42 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-104511-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 15.55 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-104735-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | w | 30.0 | x1.98 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-104910-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | l | 30.0 | x0.49 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-105204-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | w | 30.0 | x1.02 | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-105447-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | W | 13.23 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+fba5ec66904a | `matches/20261217-105711-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.26 | 3.94 | - | ok |
| t2->4th moho (min) | 6.74 | 7.38 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.20 | 0.39 | 0.00 | ok, short of aim |
| -income at T2 start | -27.27 | -22.68 | - | ok |
| adv plant frame x | 1.57 | 1.31 | 1.50 | ok, short of aim |
| near-done /10k built | 0.00 | 0.14 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.62 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.46 | 0.00 | ok, short of aim |
| base lost /covered min | 17.86 | 468.65 | 0.00 | ok, short of aim |
| oldest plant order min | 2.98 | 2.29 | - | ok |
| no t2 by minute 20 | 0.36 | 0.14 | - | worse, within noise (71% of resamples) |
| frozen minutes | 0.00 | 0.11 | 0.00 | ok |
| com minutes on their half | 1.14 | 1.14 | - | ok |
| com lost on their half | 0.06 | 0.11 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.17 | 0.17 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 4.39 | 3.78 | - | ok |
| mex lost to ticks by 10 min | 0.22 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.57 | 0.41 | - | FAIL (worse than release, 92% of resamples) |
| outlying extractors with no turret | 0.63 | 0.50 | 0.00 | worse, within noise (68% of resamples) |
| metal spilled from a full bank | 0.03 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 381.93 | 471.35 | - | ok |
| second advanced plant framed before the first stood | 0.06 | 0.06 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.25 | 0.33 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.06 | 1.61 | - | ok |
| metal in ground guns at home by minute 5 | 96.39 | 198.61 | - | ok |
| radars and ground guns standing by minute 2 | 0.44 | 1.11 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -403.33 | -252.78 | - | ok |
| anti-nukes short of their volley for a minute | 1.00 | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.56 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.94 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 53.72 | 55.28 | - | ok |
| radar and construction turrets placed before the fourth generator | 2.22 | 1.39 | - | worse, within noise (62% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.46 | 2.35 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.78 | -1.88 | - | worse, within noise (51% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.00 | -2.62 | - | worse, within noise (70% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 4.22 | 4.33 | - | ok |
| nano turrets started beside two open nano frames | 2.50 | 8.39 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.09 | 6.12 | - | ok |
| basic plants framed by minute 6 | 1.22 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.35 | 0.04 | 0.00 | FAIL (worse than release, 99% of resamples) |
| plants of ours sent for reclaim | 0.33 | 0.11 | - | ok |
| constructors owed an escort that hold one (neg) | -0.64 | -0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.64 | 0.50 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 221.95 | 193.79 | - | ok |
| economy metal with no gun reaching it | 0.48 | 0.41 | - | ok |
| gun metal guarding less than its cost | 0.44 | 0.42 | - | ok |
| raider repeat kills /10min | 9.60 | 9.49 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.08 | -10.20 | - | ok |
| their army / ours, 8-12 min | 0.47 | 1.47 | - | ok |
| lost per killed | 1.38 | 1.29 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.25 | - | ok |
| bare-hands minutes | 0.00 | 0.33 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (88% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.24 | 0.52 | - | ok |
| army joins fights late | 0.31 | 0.26 | - | worse, within noise (48% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 80.99 | 15.73 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.01 | 3.27 | 0.00 | worse, within noise (62% of resamples) |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | 0.06 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.81 | 0.67 | - | worse, within noise (80% of resamples) |
| building metal killed beside an idle escort | 0.21 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.67 | 0.59 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.79 | 0.55 | 0.00 | worse, within noise (55% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.71 | 0.00 | worse, within noise (78% of resamples) |
| tower frames started and never finished | 0.11 | 0.22 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.61 | 0.00 | 0.00 | worse, within noise (71% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 12.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.09 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.18 | 0.16 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.74 | 0.47 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.95 | 3.74 | - | ok |
| advanced constructor elections to repair or reclaim | 0.73 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.12 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.07 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 13.44 | 7.44 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 81.59 | 96.33 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.83 | -7.33 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1887.50 | -895.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.73 | -9.59 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.06 | 9.61 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.15 | 0.11 | 0.00 | worse, within noise (62% of resamples) |
| minutes at 200+ metal income with no gantry | 0.78 | 1.44 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.53 | 1.69 | - | ok |
| defence under half its target while buildings die | 0.21 | 0.19 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.15 | 0.11 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.32 | 0.36 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.74 | 7.65 | 0.00 | FAIL (worse than release, 96% of resamples) |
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
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.43 | 0.75 | - | ok |
| air kills worth less than the plane | 0.58 | 0.73 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.18 | 0.35 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.28 | 0.23 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.22 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.05 | -1.08 | - | ok |
| advanced lab copies before the gantry | 0.14 | 1.00 | 0.00 | ok, short of aim |
| first gantry order minute | 25.00 | 25.00 | - | ok |
| ground cleared then not built on | 0.44 | 0.11 | 0.00 | worse, within noise (60% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.74 | - | ok |
| army share (neg) | 0.56 | 0.44 | - | ok |
| share of the game stalled on energy | 0.30 | 0.51 | - | ok |
| share of the first 4 minutes stalled on energy | 0.21 | 0.16 | - | ok |
| share of the game stalled on metal | 0.20 | 0.37 | - | ok |
| -log income at 20 | -4.14 | -3.81 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 9.61 | 3.97 | - | FAIL (worse than release, 100% of resamples) |
| heaviest units standing idle, longest min | 0.22 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 1.33 | 2.00 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.11 | 0.33 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.71 | 42.74 | - | ok |
| same costly building started again unpaid /10min | 0.09 | 0.81 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -7.14 | -4.37 | - | ok |
| largest unit type, share of army metal | 0.26 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 330.83 | 296.67 | 0.00 | ok, short of aim |
| games won or ahead | 0.56 | 0.50 | - | ok |

Contract: **FAIL (11)** over 18 games (18 of our seats, 18 release seats); 47 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
