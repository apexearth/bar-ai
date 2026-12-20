<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Bisect: 12-18 12:29 scripts (189e1083) on today's DLL, six maps", "games": 12, "W": 1, "L": 2, "w": 4, "l": 4, "inc20": 1.05, "verdict": "As c367a495 or a little better: 5 of 12 ahead, 2 lost, x1.05. The second drop is after this."} -->
# Bisect: 12-18 12:29 scripts (189e1083) on today's DLL, six maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Second drop between c367a495 (5/12, x0.58) and f87fe74b (0/12, x0.31): the opening energy-bank commit. 12-17 six maps, 25 min, +0.
- **Result:** 12 games: won 1, lost 2, timeouts ahead 4, behind 4; income at 20 min x1.05 ours/theirs
- **Verdict:** As c367a495 or a little better: 5 of 12 ahead, 2 lost, x1.05. The second drop is after this.
- **Game build tested:** test-32279-1d0dc3b (12 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexunlock-lane-unlock-standard = `c32a4afbd9` (12 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | - | 25.0 | x0.17 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-225409-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x1.12 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-225539-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 24.56 | x5.06 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-225810-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Glacier Pass 1.2 | Cortex | None | 0 | w | 25.0 | x1.82 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-225940-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.66 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230111-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.82 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230242-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 15.88 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230413-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x2.63 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230547-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Altair_Crossing_V4.1 | Cortex | None | 0 | l | 25.0 | x0.37 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230818-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Cortex | None | 0 | l | 25.0 | x0.94 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230948-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 19.77 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-231119-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x1.81 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-231249-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.67 | 4.84 | - | worse, within noise (66% of resamples) |
| t2->4th moho (min) | 7.66 | 6.64 | 3.00 | worse, within noise (48% of resamples) |
| lab-job leaves/job | 0.00 | 0.41 | 0.00 | ok |
| -income at T2 start | -15.44 | -26.87 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.37 | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.26 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.75 | 0.60 | 0.00 | ok, short of aim |
| base lost /covered min | 124.33 | 51.27 | 0.00 | ok, short of aim |
| oldest plant order min | 2.89 | 3.04 | - | ok |
| no t2 by minute 20 | 0.20 | 0.10 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.25 | 1.42 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.08 | 0.08 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 5.08 | 3.50 | - | worse, within noise (79% of resamples) |
| -commander forward share, min 4-10 | 0.12 | 0.19 | - | worse, within noise (67% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.48 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.64 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.03 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 336.14 | 505.31 | - | ok |
| second advanced plant framed before the first stood | 0.20 | 0.00 | 0.00 | worse, within noise (73% of resamples) |
| no anti-air standing when enemy air came | 0.50 | 0.67 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.08 | 2.08 | - | ok |
| metal in ground guns at home by minute 5 | 7.50 | 274.17 | - | ok |
| radars and ground guns standing by minute 2 | 0.42 | 1.17 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -390.83 | -519.17 | - | worse, within noise (70% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.00 | 5.50 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 145.83 | 161.67 | - | ok |
| extractors short of the opponent at minute 5 | 1.92 | 0.42 | 0.00 | worse, within noise (73% of resamples) |
| extractor trips dropped by minute 5 | 1.33 | 0.33 | - | ok |
| walkers called back before reaching their site by minute 15 | 18.67 | 37.33 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.67 | 1.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.77 | 2.06 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -2.00 | -1.67 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.60 | -2.17 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 5.00 | 4.08 | - | ok |
| nano turrets started beside two open nano frames | 1.42 | 2.92 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.55 | 4.85 | - | ok |
| basic plants framed by minute 6 | 1.67 | 1.08 | - | FAIL (worse than release, 94% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.25 | 0.05 | 0.00 | worse, within noise (83% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 180.00 | 109.17 | - | worse, within noise (55% of resamples) |
| constructors owed an escort that hold one (neg) | -0.56 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.36 | 0.36 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 235.61 | 233.62 | - | ok |
| economy metal with no gun reaching it | 0.36 | 0.11 | - | FAIL (worse than release, 98% of resamples) |
| gun metal guarding less than its cost | 0.54 | 0.46 | - | ok |
| raider repeat kills /10min | 9.38 | 6.99 | 0.00 | worse, within noise (84% of resamples) |
| their mex killed /10min (neg) | -6.24 | -11.40 | - | FAIL (worse than release, 96% of resamples) |
| their army / ours, 8-12 min | 0.99 | 1.46 | - | ok |
| lost per killed | 1.65 | 1.43 | - | worse, within noise (61% of resamples) |
| reclaimed / killed (neg) | -0.23 | -0.29 | - | worse, within noise (56% of resamples) |
| bare-hands minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | FAIL (worse than release, 92% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.43 | - | ok |
| army joins fights late | 0.26 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 4.33 | 11.06 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 1.67 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.61 | - | ok |
| building metal killed beside an idle escort | 0.25 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.57 | 0.57 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.69 | 0.80 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.93 | 0.65 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.33 | 0.21 | 0.00 | worse, within noise (58% of resamples) |
| half-built frames left with nobody building | 0.83 | 0.00 | 0.00 | worse, within noise (81% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 2.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.09 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.43 | 2.33 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.00 | 0.58 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.19 | 0.15 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.84 | 0.45 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.52 | 4.02 | - | ok |
| advanced constructor elections to repair or reclaim | 0.71 | 0.07 | - | FAIL (worse than release, 99% of resamples) |
| buildings killed unanswered | 0.08 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.09 | - | ok |
| army idle in our base while their army is in it | 0.19 | 0.37 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.07 | 0.08 | - | ok |
| -scouts and radar planes built /10min | -0.83 | -0.15 | - | ok |
| -army share in attack groups, min 10-20 | 0.11 | 0.18 | - | worse, within noise (67% of resamples) |
| -fighters guarding per bomber sortie | -0.31 | -0.52 | - | worse, within noise (53% of resamples) |
| minutes without a land lab | 0.00 | 0.27 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.42 | 7.42 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 68.57 | 73.70 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.50 | -6.00 | - | worse, within noise (90% of resamples) |
| army when the advanced lab starts (neg) | -280.00 | -420.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.92 | -10.55 | - | FAIL (worse than release, 98% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 8.58 | 5.92 | 0.00 | worse, within noise (86% of resamples) |
| share of started buildings dropped | 0.21 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 1.00 | 1.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.10 | 1.50 | - | ok |
| defence under half its target while buildings die | 0.39 | 0.16 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes 2-10 without a constructor | 0.17 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 2.47 | 0.49 | 0.00 | worse, within noise (66% of resamples) |
| wiped bomber runs | 0.17 | 0.00 | 0.00 | worse, within noise (54% of resamples) |
| runs turned back | 0.00 | 0.12 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.34 | 12.31 | 0.00 | worse, within noise (44% of resamples) |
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
| air metal lost, share of air trade | 0.66 | 0.52 | - | worse, within noise (78% of resamples) |
| air kills worth less than the plane | 0.76 | 0.78 | - | ok |
| strike wing size at first contact (neg) | -1.25 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.13 | 0.28 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.29 | 0.28 | 0.00 | ok, short of aim |
| ground given up share | 0.19 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.21 | -1.24 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.45 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.08 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.68 | - | ok |
| army share (neg) | 0.47 | 0.39 | - | ok |
| share of the game stalled on energy | 0.44 | 0.50 | - | ok |
| share of the first 4 minutes stalled on energy | 0.24 | 0.18 | - | worse, within noise (63% of resamples) |
| share of the game stalled on metal | 0.34 | 0.39 | - | ok |
| -log income at 20 | -3.97 | -3.81 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.17 | 1.17 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.35 | 56.21 | - | ok |
| same costly building started again unpaid /10min | 0.35 | 1.21 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.56 | - | FAIL (worse than release, 99% of resamples) |
| enemy buildings on our half, min 5-20 | 1.34 | 0.62 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.88 | -2.31 | - | ok |
| largest unit type, share of army metal | 0.31 | 0.33 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 425.00 | 516.67 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (14)** over 12 games (12 of our seats, 12 release seats); 43 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
