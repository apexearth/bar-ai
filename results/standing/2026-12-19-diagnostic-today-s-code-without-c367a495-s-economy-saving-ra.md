<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Diagnostic: today's code without c367a495's economy saving ramp, six maps", "games": 12, "W": 0, "L": 3, "w": 4, "l": 4, "inc20": 0.76, "verdict": "Part of it: 4 of 12 ahead, 3 lost, x0.76 (today x0.55). Ramp off lifts income but today's code carries a second drop from the 12-18 afternoon; one game crashed in the engine while loading (four engines at once), not in our code."} -->
# Diagnostic: today's code without c367a495's economy saving ramp, six maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Is the economy saving ramp (economy rows fall to zero as a build's saving falls below its own build seconds; plants keep the full ratio) the drop? Today's code with the ramp off, 12-17 six maps, 25 min, +0.
- **Result:** 12 games: won 0, lost 3, timeouts ahead 4, behind 4; income at 20 min x0.76 ours/theirs
- **Verdict:** Part of it: 4 of 12 ahead, 3 lost, x0.76 (today x0.55). Ramp off lifts income but today's code carries a second drop from the 12-18 afternoon; one game crashed in the engine while loading (four engines at once), not in our code.
- **Game build tested:** test-32279-1d0dc3b (12 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexplant-lane-plant-standard = `23ef664487` (12 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 19.53 | - | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-224734-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | L | 24.31 | x0.56 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-224904-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 25.0 | x1.98 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-225035-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Glacier Pass 1.2 | Cortex | None | 0 | w | 25.0 | x1.29 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-225205-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.37 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-225335-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Carrot Mountains v2.0 | Cortex | None | 0 | L | 24.97 | x0.23 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-225506-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.95 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-225837-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x1.44 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-230107-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 8 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 25.0 | x2.20 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-230239-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Cortex | None | 0 | - | 0.0 | - | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-230409-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.22 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-230540-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.78 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-230811-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.70 | 2.86 | - | ok |
| t2->4th moho (min) | 6.46 | 8.92 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.55 | 0.20 | 0.00 | worse, within noise (85% of resamples) |
| -income at T2 start | -21.17 | -23.95 | - | ok |
| adv plant frame x | - | 1.54 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.04 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.09 | 0.00 | ok |
| lone t2 con minutes | 0.89 | 0.36 | 0.00 | ok, short of aim |
| base lost /covered min | 822.00 | 61.36 | 0.00 | worse, within noise (53% of resamples) |
| oldest plant order min | 3.52 | 2.88 | - | ok |
| no t2 by minute 20 | 0.30 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| frozen minutes | 0.18 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.68 | 2.45 | - | ok |
| com lost on their half | 0.09 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| commander lost anywhere | 0.27 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| commander about-turns, minutes 0-10 | 7.00 | 2.91 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.03 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.36 | 0.12 | - | FAIL (worse than release, 98% of resamples) |
| outlying extractors with no turret | 0.44 | 0.14 | 0.00 | FAIL (worse than release, 98% of resamples) |
| metal spilled from a full bank | 0.05 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 289.84 | 383.80 | - | ok |
| second advanced plant framed before the first stood | 0.09 | 0.09 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.22 | 0.22 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.09 | 2.27 | - | ok |
| metal in ground guns at home by minute 5 | 98.18 | 259.09 | - | ok |
| radars and ground guns standing by minute 2 | 0.36 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -336.36 | -310.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.00 | 5.45 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 117.27 | 197.27 | - | ok |
| extractors short of the opponent at minute 5 | 3.27 | 0.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.45 | 0.18 | - | worse, within noise (68% of resamples) |
| walkers called back before reaching their site by minute 15 | 28.00 | 47.18 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.27 | 1.27 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.93 | 2.61 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -1.25 | - | worse, within noise (65% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -1.25 | - | worse, within noise (64% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 3.18 | 5.82 | - | ok |
| nano turrets started beside two open nano frames | 2.55 | 3.09 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.54 | 5.02 | - | ok |
| basic plants framed by minute 6 | 1.18 | 1.09 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.46 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.18 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 76.36 | 135.45 | - | ok |
| constructors owed an escort that hold one (neg) | -0.43 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.64 | 0.36 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 210.40 | 165.62 | - | worse, within noise (73% of resamples) |
| economy metal with no gun reaching it | 0.23 | 0.09 | - | worse, within noise (84% of resamples) |
| gun metal guarding less than its cost | 0.44 | 0.53 | - | ok |
| raider repeat kills /10min | 10.95 | 6.15 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -7.40 | -11.28 | - | worse, within noise (84% of resamples) |
| their army / ours, 8-12 min | 0.45 | 1.37 | - | ok |
| lost per killed | 1.53 | 1.16 | - | worse, within noise (64% of resamples) |
| reclaimed / killed (neg) | -0.33 | -0.25 | - | ok |
| bare-hands minutes | 0.36 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.43 | - | ok |
| army joins fights late | 0.26 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 148.95 | 15.74 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.00 | 3.47 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.76 | - | ok |
| building metal killed beside an idle escort | 0.19 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.22 | 0.68 | 0.00 | worse, within noise (79% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.55 | 1.11 | 0.00 | worse, within noise (65% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.82 | 0.54 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.19 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.18 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.10 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.00 | 0.14 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.09 | 0.64 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.21 | 0.29 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.75 | 0.43 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes until a lost extractor spot is retaken | 3.79 | 4.18 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.06 | - | n/a |
| buildings killed unanswered | 0.07 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.08 | - | ok |
| army idle in our base while their army is in it | 0.20 | 0.28 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.07 | 0.08 | - | ok |
| -scouts and radar planes built /10min | -0.27 | -4.92 | - | worse, within noise (88% of resamples) |
| -army share in attack groups, min 10-20 | 0.19 | 0.26 | - | worse, within noise (76% of resamples) |
| -fighters guarding per bomber sortie | -0.20 | -0.57 | - | worse, within noise (88% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 9.73 | 8.27 | - | worse, within noise (60% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 67.94 | 76.21 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.27 | -7.36 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -560.00 | -840.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.62 | -9.57 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.82 | 5.55 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.08 | 0.06 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 1.09 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.45 | 1.45 | - | ok |
| defence under half its target while buildings die | 0.34 | 0.17 | 0.00 | worse, within noise (88% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.86 | 0.07 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.30 | 0.23 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.11 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.09 | 0.00 | ok |
| army stuck /10min/1k army | 13.05 | 10.68 | 0.00 | worse, within noise (82% of resamples) |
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
| air metal lost, share of air trade | 0.56 | 0.71 | - | ok |
| air kills worth less than the plane | 0.64 | 0.73 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.41 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.22 | 0.19 | 0.00 | ok, short of aim |
| ground given up share | 0.27 | 0.16 | 0.00 | worse, within noise (80% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.85 | -1.25 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.45 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.73 | - | ok |
| army share (neg) | 0.43 | 0.40 | - | ok |
| share of the game stalled on energy | 0.61 | 0.57 | - | ok |
| share of the first 4 minutes stalled on energy | 0.28 | 0.19 | - | worse, within noise (79% of resamples) |
| share of the game stalled on metal | 0.51 | 0.44 | - | worse, within noise (66% of resamples) |
| -log income at 20 | -3.94 | -3.85 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.18 | 0.45 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.09 | 46.72 | - | ok |
| same costly building started again unpaid /10min | 0.04 | 0.47 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.43 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 2.35 | 0.68 | 0.00 | worse, within noise (71% of resamples) |
| their basic towers killed /10min (neg) | -3.19 | -4.52 | - | worse, within noise (79% of resamples) |
| largest unit type, share of army metal | 0.33 | 0.25 | - | FAIL (worse than release, 96% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 879.17 | 708.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.27 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (19)** over 11 games (11 of our seats, 11 release seats); 44 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
