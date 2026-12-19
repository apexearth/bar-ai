<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Bisect: the 12-17 evening scripts (a283f17d) on today's DLL, six maps", "games": 11, "W": 2, "L": 2, "w": 6, "l": 1, "inc20": 0.92, "verdict": "Good: 8 of 11 ahead (won 2, lost 2), x0.92 -- as on 12-17 (21 of 36). Today's DLL and the 12-17 game update are clear; the drop is in the scripts after a283f17d."} -->
# Bisect: the 12-17 evening scripts (a283f17d) on today's DLL, six maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Where did the drop since 12-17 come in? The scripts that measured 11 of 18 ahead on 12-17, run on today's DLL, the 12-17 six maps, 25 min, +0.
- **Result:** 11 games: won 2, lost 2, timeouts ahead 6, behind 1; income at 20 min x0.92 ours/theirs
- **Verdict:** Good: 8 of 11 ahead (won 2, lost 2), x0.92 -- as on 12-17 (21 of 36). Today's DLL and the 12-17 game update are clear; the drop is in the scripts after a283f17d.
- **Game build tested:** test-32279-1d0dc3b (11 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (11 games); Apexplant-lane-plant-standard = `9abdb6d391+ceb22375b604` (11 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.06 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215411-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x6.41 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215542-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 19.84 | - | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215712-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Glacier Pass 1.2 | Cortex | None | 0 | w | 25.0 | x1.63 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215842-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 22.55 | x0.03 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220012-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x2.27 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220143-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 20.93 | x0.07 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220313-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x1.07 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220443-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 8 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 19.98 | - | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220614-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Cortex | None | 0 | w | 25.0 | x9.21 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220744-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 10 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x1.03 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-221045-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.67 | 2.95 | - | worse, within noise (80% of resamples) |
| t2->4th moho (min) | 7.51 | 7.10 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.33 | 0.00 | ok |
| -income at T2 start | -23.94 | -22.34 | - | ok |
| adv plant frame x | 2.29 | 1.70 | 1.50 | worse, within noise (57% of resamples) |
| near-done /10k built | 0.00 | 0.20 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.44 | 0.00 | ok |
| lone t2 con minutes | 0.44 | 0.22 | 0.00 | ok, short of aim |
| base lost /covered min | 297.30 | 318.00 | 0.00 | ok, short of aim |
| oldest plant order min | 3.02 | 2.35 | - | ok |
| no t2 by minute 20 | 0.22 | 0.22 | - | ok |
| frozen minutes | 0.18 | 0.36 | 0.00 | ok, short of aim |
| com minutes on their half | 0.41 | 2.27 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.09 | 0.18 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 4.55 | 4.82 | - | ok |
| -commander forward share, min 4-10 | 0.11 | 0.24 | - | FAIL (worse than release, 99% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.47 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.60 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.06 | 0.01 | - | worse, within noise (52% of resamples) |
| mean metal banked, minutes 2 to 15 | 380.87 | 334.10 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.10 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.40 | 0.44 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.64 | 2.00 | - | ok |
| metal in ground guns at home by minute 5 | 66.82 | 272.73 | - | ok |
| radars and ground guns standing by minute 2 | 0.27 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -531.82 | -497.27 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.55 | 5.73 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 280.91 | 210.00 | - | worse, within noise (62% of resamples) |
| extractors short of the opponent at minute 5 | 0.73 | 0.73 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.18 | 0.18 | - | ok |
| walkers called back before reaching their site by minute 15 | 21.45 | 47.82 | - | ok |
| radar and construction turrets placed before the fourth generator | 2.09 | 1.18 | - | worse, within noise (65% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.53 | 1.38 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -2.50 | -3.50 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -3.25 | -4.50 | - | worse, within noise (57% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 7.00 | 2.55 | - | FAIL (worse than release, 92% of resamples) |
| nano turrets started beside two open nano frames | 1.00 | 1.64 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.64 | 4.78 | - | ok |
| basic plants framed by minute 6 | 1.09 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.39 | 0.09 | 0.00 | FAIL (worse than release, 96% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 337.27 | 65.45 | - | FAIL (worse than release, 97% of resamples) |
| constructors owed an escort that hold one (neg) | -0.65 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.73 | 0.55 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 180.81 | 200.00 | - | ok |
| economy metal with no gun reaching it | 0.37 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.48 | 0.38 | - | worse, within noise (52% of resamples) |
| raider repeat kills /10min | 8.11 | 8.41 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -7.44 | -10.44 | - | worse, within noise (68% of resamples) |
| their army / ours, 8-12 min | 0.41 | 2.01 | - | ok |
| lost per killed | 1.40 | 1.22 | - | worse, within noise (60% of resamples) |
| reclaimed / killed (neg) | -0.35 | -0.24 | - | ok |
| bare-hands minutes | 0.18 | 0.55 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.26 | 0.54 | - | ok |
| army joins fights late | 0.26 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 1.69 | 13.31 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.53 | 3.47 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.70 | 0.69 | - | ok |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.95 | 0.47 | 0.00 | worse, within noise (80% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.54 | 0.46 | 0.00 | FAIL (worse than release, 98% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.53 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.20 | 0.24 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.36 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.11 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.40 | 1.78 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.18 | 0.09 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.17 | 0.26 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.82 | 0.46 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.89 | 3.67 | - | ok |
| advanced constructor elections to repair or reclaim | 0.32 | 0.03 | - | worse, within noise (66% of resamples) |
| buildings killed unanswered | 0.09 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.11 | 0.09 | - | ok |
| army idle in our base while their army is in it | 0.28 | 0.20 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.02 | 0.17 | - | worse, within noise (69% of resamples) |
| -scouts and radar planes built /10min | -0.33 | -0.04 | - | ok |
| -army share in attack groups, min 10-20 | 0.14 | 0.17 | - | ok |
| -fighters guarding per bomber sortie | -0.29 | -0.49 | - | ok |
| minutes without a land lab | 0.12 | 0.70 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 11.91 | 8.73 | - | worse, within noise (82% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 67.03 | 76.05 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.73 | -4.73 | - | ok |
| army when the advanced lab starts (neg) | -560.00 | -420.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.92 | -10.64 | - | worse, within noise (68% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.55 | 7.45 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.13 | 0.09 | 0.00 | worse, within noise (56% of resamples) |
| minutes at 200+ metal income with no gantry | 1.64 | 0.36 | 0.00 | worse, within noise (62% of resamples) |
| advanced plants standing before the first gantry | 1.10 | 1.30 | - | ok |
| defence under half its target while buildings die | 0.30 | 0.15 | 0.00 | worse, within noise (81% of resamples) |
| minutes 2-10 without a constructor | 0.18 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.68 | 0.32 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.36 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 25.47 | 9.38 | 0.00 | FAIL (worse than release, 91% of resamples) |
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
| air metal lost, share of air trade | 0.43 | 0.67 | - | ok |
| air kills worth less than the plane | 0.61 | 0.73 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.08 | 0.12 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.26 | 0.08 | 0.00 | worse, within noise (81% of resamples) |
| ground given up share | 0.18 | 0.17 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.05 | -1.12 | - | ok |
| advanced lab copies before the gantry | 0.09 | 0.18 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.70 | - | ok |
| army share (neg) | 0.45 | 0.40 | - | ok |
| share of the game stalled on energy | 0.49 | 0.58 | - | ok |
| share of the first 4 minutes stalled on energy | 0.15 | 0.25 | - | ok |
| share of the game stalled on metal | 0.40 | 0.41 | - | ok |
| -log income at 20 | -4.09 | -4.04 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.82 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.06 | 55.98 | - | ok |
| same costly building started again unpaid /10min | 0.05 | 0.75 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.52 | 0.48 | - | ok |
| enemy buildings on our half, min 5-20 | 2.62 | 2.69 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.68 | -1.75 | - | ok |
| largest unit type, share of army metal | 0.34 | 0.31 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 550.00 | 427.78 | 0.00 | ok, short of aim |
| games won or ahead | 0.73 | 0.50 | - | ok |

Contract: **FAIL (12)** over 11 games (11 of our seats, 11 release seats); 45 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
