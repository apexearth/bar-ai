<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Bisect: the 12-18 opening scripts (f87fe74b) on today's DLL, six maps", "games": 12, "W": 0, "L": 5, "w": 0, "l": 7, "inc20": 0.31, "verdict": "Bad: 0 of 12 ahead, 5 lost, x0.31. The drop came in between a283f17d and f87fe74b (9 script commits, 12-17 14:46 to 12-18 15:36); today's code (5 of 12, x0.55) won part of it back. Next: b9ef02ff and c367a495."} -->
# Bisect: the 12-18 opening scripts (f87fe74b) on today's DLL, six maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Midpoint of the 28 commits since 12-17: the 12-18 Full Metal Plate opening commit, on today's DLL, the 12-17 six maps, 25 min, +0.
- **Result:** 12 games: won 0, lost 5, timeouts ahead 0, behind 7; income at 20 min x0.31 ours/theirs
- **Verdict:** Bad: 0 of 12 ahead, 5 lost, x0.31. The drop came in between a283f17d and f87fe74b (9 script commits, 12-17 14:46 to 12-18 15:36); today's code (5 of 12, x0.55) won part of it back. Next: b9ef02ff and c367a495.
- **Game build tested:** test-32279-1d0dc3b (12 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexnano-lane-nano-standard = `9abdb6d391+ceb22375b604` (12 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 18.61 | - | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215411-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | l | 25.0 | x0.45 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215542-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Altair_Crossing_V4.1 | Cortex | None | 0 | l | 25.0 | x0.74 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215712-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Glacier Pass 1.2 | Cortex | None | 0 | L | 18.41 | - | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215842-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.31 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220012-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.15 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220143-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 14.73 | - | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220313-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Great Divide V1 | Cortex | None | 0 | L | 16.35 | - | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220443-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Altair_Crossing_V4.1 | Cortex | None | 0 | L | 22.4 | x0.07 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220613-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Cortex | None | 0 | l | 25.0 | x0.83 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220744-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.68 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220916-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.13 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-221045-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.65 | 3.02 | - | worse, within noise (77% of resamples) |
| t2->4th moho (min) | 7.48 | 5.86 | 3.00 | worse, within noise (63% of resamples) |
| lab-job leaves/job | 1.00 | 0.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -14.79 | -29.46 | - | FAIL (worse than release, 98% of resamples) |
| adv plant frame x | - | 1.68 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.35 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.25 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 1.17 | 0.00 | ok, short of aim |
| base lost /covered min | 636.50 | 5.56 | 0.00 | FAIL (worse than release, 99% of resamples) |
| oldest plant order min | 2.31 | 2.82 | - | ok |
| no t2 by minute 20 | 0.25 | 0.00 | - | worse, within noise (84% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.79 | 2.25 | - | ok |
| com lost on their half | 0.08 | 0.00 | 0.00 | worse, within noise (59% of resamples) |
| commander lost anywhere | 0.33 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| commander about-turns, minutes 0-10 | 5.92 | 3.33 | - | FAIL (worse than release, 98% of resamples) |
| -commander forward share, min 4-10 | 0.06 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.48 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.80 | 0.26 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.07 | 0.01 | - | worse, within noise (60% of resamples) |
| mean metal banked, minutes 2 to 15 | 205.50 | 449.12 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.33 | 0.60 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.08 | 1.83 | - | ok |
| metal in ground guns at home by minute 5 | 7.50 | 242.92 | - | ok |
| radars and ground guns standing by minute 2 | 0.50 | 1.08 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -424.17 | -386.67 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.92 | 4.33 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 19.17 | 223.33 | - | ok |
| extractors short of the opponent at minute 5 | 3.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.25 | 0.25 | - | ok |
| walkers called back before reaching their site by minute 15 | 18.92 | 44.75 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.92 | 1.42 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.71 | 3.41 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -1.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -1.17 | - | worse, within noise (53% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 0.92 | 6.58 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 10.33 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.56 | 5.12 | - | ok |
| basic plants framed by minute 6 | 1.25 | 1.08 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.33 | 0.06 | 0.00 | FAIL (worse than release, 96% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.17 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 40.00 | 180.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.48 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.56 | 0.11 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 218.67 | 138.62 | - | FAIL (worse than release, 94% of resamples) |
| economy metal with no gun reaching it | 0.39 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.47 | 0.48 | - | ok |
| raider repeat kills /10min | 10.29 | 4.85 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -5.49 | -10.71 | - | FAIL (worse than release, 97% of resamples) |
| their army / ours, 8-12 min | 1.00 | 0.70 | - | worse, within noise (57% of resamples) |
| lost per killed | 1.85 | 1.27 | - | worse, within noise (60% of resamples) |
| reclaimed / killed (neg) | -0.35 | -0.39 | - | ok |
| bare-hands minutes | 0.83 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -2.50 | -4.50 | - | worse, within noise (84% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.41 | 0.30 | - | worse, within noise (67% of resamples) |
| army joins fights late | 0.17 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 2.57 | 15.22 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.38 | 2.57 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.56 | 0.76 | - | ok |
| building metal killed beside an idle escort | 0.31 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.54 | 0.81 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.40 | 0.81 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.89 | 0.66 | 0.00 | FAIL (worse than release, 98% of resamples) |
| tower frames started and never finished | 0.30 | 0.19 | 0.00 | worse, within noise (53% of resamples) |
| half-built frames left with nobody building | 0.42 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.11 | 0.06 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.22 | 0.80 | 0.00 | worse, within noise (61% of resamples) |
| plant frames started within 90 s of another | 0.17 | 0.58 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.74 | 0.43 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.27 | 3.86 | - | worse, within noise (82% of resamples) |
| advanced constructor elections to repair or reclaim | 0.46 | 0.04 | - | worse, within noise (88% of resamples) |
| buildings killed unanswered | 0.15 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.09 | - | ok |
| army idle in our base while their army is in it | 0.12 | 0.32 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.15 | - | worse, within noise (76% of resamples) |
| -scouts and radar planes built /10min | 0.00 | -3.02 | - | worse, within noise (76% of resamples) |
| -army share in attack groups, min 10-20 | 0.09 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | -0.27 | -0.45 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.92 | 8.17 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 65.23 | 79.44 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.33 | -7.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -420.00 | -700.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.23 | -10.25 | - | worse, within noise (44% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.67 | 6.42 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.15 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 1.83 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.67 | - | ok |
| defence under half its target while buildings die | 0.42 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.33 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.76 | 0.24 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.36 | 0.33 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.20 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 19.56 | 14.42 | 0.00 | worse, within noise (84% of resamples) |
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
| air metal lost, share of air trade | 0.48 | 0.48 | - | ok |
| air kills worth less than the plane | 0.65 | 0.77 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.27 | 0.15 | 0.00 | worse, within noise (73% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.26 | 0.17 | 0.00 | worse, within noise (62% of resamples) |
| ground given up share | 0.21 | 0.15 | 0.00 | worse, within noise (54% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.75 | -0.87 | - | worse, within noise (55% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.91 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.08 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.68 | - | ok |
| army share (neg) | 0.48 | 0.38 | - | ok |
| share of the game stalled on energy | 0.59 | 0.46 | - | FAIL (worse than release, 94% of resamples) |
| share of the first 4 minutes stalled on energy | 0.40 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.52 | 0.38 | - | FAIL (worse than release, 95% of resamples) |
| -log income at 20 | -3.35 | -4.75 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 3.17 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.67 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.26 | 42.50 | - | ok |
| same costly building started again unpaid /10min | 0.25 | 0.59 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.36 | 0.64 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 4.03 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -1.78 | -2.88 | - | worse, within noise (81% of resamples) |
| largest unit type, share of army metal | 0.36 | 0.29 | - | worse, within noise (75% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 267.68 | 331.25 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (28)** over 12 games (12 of our seats, 12 release seats); 41 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
