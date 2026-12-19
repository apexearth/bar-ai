<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Full Metal Plate check of the rebuy keep and the pace-lift fix", "games": 9, "W": 0, "L": 0, "w": 2, "l": 7, "inc20": 0.72, "verdict": "Minute 20, both fixes, 6 games: metal mean ~650 (one game 330), army vs theirs 0.92, metal ratio 0.86; rebuy alone 642, 0.81. Before (gf+dr, 6 games): ~712, 1.00. Within the game-to-game spread (530-930); field extractors near home keep 0.83-0.96, a spot ~3,000 out 0.61 from the walk home and back. Kept; a rebuild walk from the nearest hand instead of home is the next refinement if FMP stays behind."} -->
# Full Metal Plate check of the rebuy keep and the pace-lift fix

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** Do the two opening fixes (80ac72dd rebuy keep, a2a49da6 pace lift fed by income) hurt the metal field? FMP vs v0.5.28 at +50, 20 min, Armada/Cortex/Legion. rk, rm = both fixes (6 games); rb = rebuy keep alone (unlock lane). Compare gf (guard-tower fix) and dr (energy fix).
- **Result:** 9 games: won 0, lost 0, timeouts ahead 2, behind 7; income at 20 min x0.72 ours/theirs
- **Verdict:** Minute 20, both fixes, 6 games: metal mean ~650 (one game 330), army vs theirs 0.92, metal ratio 0.86; rebuy alone 642, 0.81. Before (gf+dr, 6 games): ~712, 1.00. Within the game-to-game spread (530-930); field extractors near home keep 0.83-0.96, a spot ~3,000 out 0.61 from the walk home and back. Kept; a rebuild walk from the nearest hand instead of home is the next refinement if FMP stays behind.
- **Game build tested:** test-32279-1d0dc3b (9 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (9 games); Apexplant-lane-plant-standard = `80ac72ddca+ef0afd2a1cf7` (6 games); Apexunlock-lane-unlock-standard = `a2a49da6e3+9e0f08c5ed92` (3 games)
- **Maps:** Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Full Metal Plate 1.7 --minutes 20 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Full Metal Plate 1.7 | Armada | None | 0 | l | 20.0 | x0.80 | 3808f5663a+9d4856ba76ea, 80ac72ddca+ef0afd2a1cf7 | `matches/20261219-052148-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 20.0 | x0.22 | 3808f5663a+9d4856ba76ea, 80ac72ddca+ef0afd2a1cf7 | `matches/20261219-052234-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Full Metal Plate 1.7 | Legion | None | 0 | l | 20.0 | x0.80 | 3808f5663a+9d4856ba76ea, 80ac72ddca+ef0afd2a1cf7 | `matches/20261219-052319-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Full Metal Plate 1.7 | Armada | None | 0 | w | 20.0 | x1.47 | 3808f5663a+9d4856ba76ea, 80ac72ddca+ef0afd2a1cf7 | `matches/20261219-053624-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 20.0 | x0.75 | 3808f5663a+9d4856ba76ea, 80ac72ddca+ef0afd2a1cf7 | `matches/20261219-053709-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Full Metal Plate 1.7 | Legion | None | 0 | l | 20.0 | x0.72 | 3808f5663a+9d4856ba76ea, 80ac72ddca+ef0afd2a1cf7 | `matches/20261219-053754-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Full Metal Plate 1.7 | Armada | None | 0 | w | 20.0 | x1.03 | 3808f5663a+9d4856ba76ea, a2a49da6e3+9e0f08c5ed92 | `matches/20261219-052859-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 20.0 | x0.71 | 3808f5663a+9d4856ba76ea, a2a49da6e3+9e0f08c5ed92 | `matches/20261219-052944-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Full Metal Plate 1.7 | Legion | None | 0 | l | 20.0 | x0.67 | 3808f5663a+9d4856ba76ea, a2a49da6e3+9e0f08c5ed92 | `matches/20261219-053029-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.36 | 3.99 | - | ok |
| t2->4th moho (min) | 8.83 | 6.51 | 3.00 | FAIL (worse than release, 90% of resamples) |
| lab-job leaves/job | - | 0.68 | 0.00 | n/a |
| -income at T2 start | -63.44 | -208.36 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 4.68 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.33 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 3.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 1.94 | 2.57 | - | ok |
| no t2 by minute 20 | 0.00 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.89 | 5.89 | - | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.65 | 0.63 | - | ok |
| outlying extractors with no turret | 0.72 | 0.18 | 0.00 | FAIL (worse than release, 97% of resamples) |
| metal spilled from a full bank | 0.09 | 0.20 | - | ok |
| mean metal banked, minutes 2 to 15 | 3149.86 | 4460.28 | - | ok |
| second advanced plant framed before the first stood | 0.89 | 0.56 | 0.00 | FAIL (worse than release, 98% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 0.00 | 0.11 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 10.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.11 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -240.00 | -173.33 | - | ok |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 1.11 | 3.89 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 793.89 | 620.00 | - | worse, within noise (77% of resamples) |
| extractors short of the opponent at minute 5 | 5.11 | 0.78 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractor trips dropped by minute 5 | 0.00 | 9.11 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.44 | 3.89 | - | ok |
| radar and construction turrets placed before the fourth generator | 7.11 | 6.22 | - | worse, within noise (57% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 3.12 | 12.18 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.11 | -0.11 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.22 | -0.11 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.67 | 1.67 | - | ok |
| nano turrets started beside two open nano frames | 24.56 | 61.44 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 7.62 | 15.71 | - | ok |
| basic plants framed by minute 6 | 4.67 | 3.22 | - | FAIL (worse than release, 98% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.31 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.33 | 1.33 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 57.78 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.52 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.00 | 2.67 | 0.00 | ok |
| seconds a fusion takes to build | 87.44 | 84.90 | - | ok |
| economy metal with no gun reaching it | 0.63 | 0.60 | - | ok |
| gun metal guarding less than its cost | 0.30 | 0.08 | - | worse, within noise (83% of resamples) |
| raider repeat kills /10min | 1.50 | 0.80 | 0.00 | worse, within noise (59% of resamples) |
| their mex killed /10min (neg) | -0.67 | -5.93 | - | worse, within noise (63% of resamples) |
| their army / ours, 8-12 min | 0.34 | 0.13 | - | ok |
| lost per killed | 1.24 | 1.16 | - | ok |
| reclaimed / killed (neg) | -0.12 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -12.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.53 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.28 | 0.39 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 67.83 | 7.41 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.67 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.33 | 0.00 | 0.00 | worse, within noise (62% of resamples) |
| buildings killed with the commander away | 1.00 | 0.94 | - | ok |
| building metal killed beside an idle escort | 0.04 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.44 | 0.99 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.89 | 0.99 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.90 | 0.92 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.34 | 0.19 | 0.00 | worse, within noise (79% of resamples) |
| half-built frames left with nobody building | 6.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | 4.00 | 2.00 | 0.00 | worse, within noise (79% of resamples) |
| share of energy spilled after minute 10 | 0.05 | 0.02 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.50 | 0.33 | 0.00 | worse, within noise (54% of resamples) |
| plant frames started within 90 s of another | 11.56 | 17.33 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.00 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.82 | 0.75 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 1.75 | 0.60 | - | worse, within noise (71% of resamples) |
| advanced constructor elections to repair or reclaim | 0.43 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| buildings killed unanswered | 0.09 | 0.01 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.00 | 0.00 | worse, within noise (44% of resamples) |
| army off the line | 0.11 | 0.19 | - | ok |
| army idle in our base while their army is in it | 0.45 | 0.32 | - | worse, within noise (67% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 24.00 | 19.56 | - | worse, within noise (72% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 114.59 | 140.16 | - | ok |
| basic extractors standing at minute 4 (neg) | -11.33 | -15.67 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2160.00 | -7460.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -5.96 | -9.58 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 14.56 | 18.33 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.06 | 0.05 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 8.67 | 10.44 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 3.44 | 4.56 | - | ok |
| defence under half its target while buildings die | 0.02 | 0.02 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 3.67 | 5.58 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.74 | 0.91 | - | ok |
| air kills worth less than the plane | 0.75 | 0.86 | - | ok |
| strike wing size at first contact (neg) | -2.50 | -2.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.19 | 0.47 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.94 | 0.94 | 0.00 | ok, short of aim |
| ground given up share | 0.40 | 0.34 | 0.00 | worse, within noise (57% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.22 | -1.64 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 4.22 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 1.00 | 0.89 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.91 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.61 | 0.71 | - | FAIL (worse than release, 99% of resamples) |
| share of the game stalled on energy | 0.33 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.04 | 0.05 | - | ok |
| share of the game stalled on metal | 0.04 | 0.03 | - | ok |
| -log income at 20 | -6.55 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.92 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.50 | 1.75 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.10 | 12.25 | - | ok |
| same costly building started again unpaid /10min | 0.17 | 0.00 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.00 | 0.14 | 0.00 | ok |
| their basic towers killed /10min (neg) | -0.17 | -0.56 | - | ok |
| largest unit type, share of army metal | 0.18 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 11475.00 | 7336.11 | 0.00 | worse, within noise (64% of resamples) |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (21)** over 9 games (9 of our seats, 9 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
