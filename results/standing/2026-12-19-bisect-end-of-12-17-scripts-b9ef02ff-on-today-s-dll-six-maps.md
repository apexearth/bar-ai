<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Bisect: end of 12-17 scripts (b9ef02ff) on today's DLL, six maps", "games": 12, "W": 1, "L": 0, "w": 8, "l": 3, "inc20": 1.28, "verdict": "Good: 9 of 12 ahead (won 1), x1.28. The drop is after the last 12-17 commit."} -->
# Bisect: end of 12-17 scripts (b9ef02ff) on today's DLL, six maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Splitting the 9 commits between a283f17d (good) and f87fe74b (bad): the last 12-17 commit. 12-17 six maps, 25 min, +0.
- **Result:** 12 games: won 1, lost 0, timeouts ahead 8, behind 3; income at 20 min x1.28 ours/theirs
- **Verdict:** Good: 9 of 12 ahead (won 1), x1.28. The drop is after the last 12-17 commit.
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
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.70 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-222403-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x0.94 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-222533-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 12.85 | - | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-222703-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Glacier Pass 1.2 | Cortex | None | 0 | l | 25.0 | x0.03 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-222833-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x4.46 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223003-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x3.49 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223134-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.49 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223304-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x2.16 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223434-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 8 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 25.0 | x1.57 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223608-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Cortex | None | 0 | w | 25.0 | x24.72 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223735-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.10 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223905-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x1.64 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-224035-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.55 | 3.20 | - | FAIL (worse than release, 90% of resamples) |
| t2->4th moho (min) | 7.96 | 6.95 | 3.00 | worse, within noise (48% of resamples) |
| lab-job leaves/job | 0.00 | 0.50 | 0.00 | ok |
| -income at T2 start | -24.26 | -26.53 | - | ok |
| adv plant frame x | - | 1.61 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.20 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.55 | 0.00 | ok |
| lone t2 con minutes | 0.80 | 1.45 | 0.00 | ok, short of aim |
| base lost /covered min | 12.50 | 215.00 | 0.00 | ok, short of aim |
| oldest plant order min | 3.51 | 3.57 | - | ok |
| no t2 by minute 20 | 0.09 | 0.18 | - | ok |
| frozen minutes | 0.00 | 0.17 | 0.00 | ok |
| com minutes on their half | 1.08 | 1.96 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.08 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.00 | 3.83 | - | worse, within noise (60% of resamples) |
| -commander forward share, min 4-10 | 0.09 | 0.24 | - | FAIL (worse than release, 99% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.47 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.61 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.02 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 433.41 | 605.64 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.11 | 0.73 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.83 | 2.42 | - | ok |
| metal in ground guns at home by minute 5 | 91.67 | 320.83 | - | ok |
| radars and ground guns standing by minute 2 | 0.25 | 1.17 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -428.33 | -474.17 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.50 | 6.08 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 257.50 | 265.83 | - | ok |
| extractors short of the opponent at minute 5 | 0.83 | 0.42 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.17 | 0.00 | - | worse, within noise (62% of resamples) |
| walkers called back before reaching their site by minute 15 | 23.25 | 42.42 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.25 | 1.17 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.62 | 2.50 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -1.67 | -2.67 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.17 | -3.33 | - | worse, within noise (53% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 9.50 | 3.50 | - | FAIL (worse than release, 92% of resamples) |
| nano turrets started beside two open nano frames | 3.75 | 3.92 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.10 | 4.27 | - | ok |
| basic plants framed by minute 6 | 1.08 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.41 | 0.13 | 0.00 | FAIL (worse than release, 94% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 210.00 | 30.00 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.64 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.09 | 0.64 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 188.05 | 159.22 | - | ok |
| economy metal with no gun reaching it | 0.28 | 0.09 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.57 | 0.48 | - | ok |
| raider repeat kills /10min | 7.81 | 9.44 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.72 | -9.97 | - | ok |
| their army / ours, 8-12 min | 0.47 | 1.22 | - | ok |
| lost per killed | 1.20 | 2.01 | - | ok |
| reclaimed / killed (neg) | -0.28 | -0.31 | - | ok |
| bare-hands minutes | 0.00 | 0.50 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.28 | 0.47 | - | ok |
| army joins fights late | 0.25 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 3.02 | 15.31 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.63 | 1.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.75 | 0.66 | - | ok |
| building metal killed beside an idle escort | 0.27 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.08 | 0.52 | 0.00 | worse, within noise (86% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.81 | 0.83 | 0.00 | FAIL (worse than release, 96% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.90 | 0.53 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.20 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.58 | 0.00 | 0.00 | worse, within noise (48% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.10 | 0.13 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.12 | 2.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.42 | 0.08 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.17 | 0.20 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.73 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.97 | 4.39 | - | ok |
| advanced constructor elections to repair or reclaim | 0.57 | 0.10 | - | FAIL (worse than release, 99% of resamples) |
| buildings killed unanswered | 0.10 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.07 | - | ok |
| army idle in our base while their army is in it | 0.33 | 0.18 | - | worse, within noise (62% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.08 | 0.03 | - | ok |
| -scouts and radar planes built /10min | -0.97 | -3.54 | - | worse, within noise (64% of resamples) |
| -army share in attack groups, min 10-20 | 0.20 | 0.19 | - | ok |
| -fighters guarding per bomber sortie | -0.45 | -0.37 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 9.50 | 6.58 | - | FAIL (worse than release, 96% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 67.45 | 73.24 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.17 | -5.58 | - | ok |
| army when the advanced lab starts (neg) | -490.00 | -420.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.22 | -10.48 | - | worse, within noise (88% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.33 | 7.67 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.13 | 0.12 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 1.50 | 0.33 | 0.00 | worse, within noise (52% of resamples) |
| advanced plants standing before the first gantry | 1.36 | 1.25 | - | ok |
| defence under half its target while buildings die | 0.31 | 0.17 | 0.00 | worse, within noise (66% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.52 | 1.28 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.10 | 0.00 | 0.00 | ok, short of aim |
| runs turned back | 0.09 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.42 | 7.44 | 0.00 | worse, within noise (74% of resamples) |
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
| air metal lost, share of air trade | 0.58 | 0.67 | - | ok |
| air kills worth less than the plane | 0.63 | 0.81 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.16 | 0.26 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.12 | 0.10 | 0.00 | ok, short of aim |
| ground given up share | 0.18 | 0.18 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.42 | -1.13 | - | ok |
| advanced lab copies before the gantry | 0.18 | 0.00 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.33 | 0.08 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.65 | - | ok |
| army share (neg) | 0.44 | 0.40 | - | ok |
| share of the game stalled on energy | 0.45 | 0.54 | - | ok |
| share of the first 4 minutes stalled on energy | 0.11 | 0.19 | - | ok |
| share of the game stalled on metal | 0.34 | 0.38 | - | ok |
| -log income at 20 | -4.06 | -3.90 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.17 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.83 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.24 | 42.64 | - | ok |
| same costly building started again unpaid /10min | 0.10 | 0.62 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.50 | 0.50 | - | ok |
| enemy buildings on our half, min 5-20 | 1.10 | 1.90 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -6.25 | -1.35 | - | ok |
| largest unit type, share of army metal | 0.31 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 689.58 | 452.08 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (14)** over 12 games (12 of our seats, 12 release seats); 41 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
