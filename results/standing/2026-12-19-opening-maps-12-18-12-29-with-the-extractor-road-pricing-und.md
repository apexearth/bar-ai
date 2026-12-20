<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Opening maps: 12-18 12:29 with the extractor-road pricing undone", "games": 8, "W": 0, "L": 1, "w": 4, "l": 3, "inc20": 0.83, "verdict": "Not this part: income at 10 min 33.0 vs 45.8 (0.72), 4 of 8 ahead, 1 lost, x0.83."} -->
# Opening maps: 12-18 12:29 with the extractor-road pricing undone

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** 189e1083 with planner.as from c367a495 and the ramp removed (PnSeenRisk and PnComOutweighedAt undone). Four opening maps, 20 min, +0.
- **Result:** 8 games: won 0, lost 1, timeouts ahead 4, behind 3; income at 20 min x0.83 ours/theirs
- **Verdict:** Not this part: income at 10 min 33.0 vs 45.8 (0.72), 4 of 8 ahead, 1 lost, x0.83.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexunlock-lane-unlock-standard = `c32a4afbd9+98086d9a2d25` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.25 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-005001-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.61 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-005132-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 20.0 | x1.32 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-005302-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.30 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-005633-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 17.49 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-005803-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x10.29 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-010035-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.10 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-010204-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.68 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-010535-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.01 | 2.80 | - | ok |
| t2->4th moho (min) | 4.77 | 5.35 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -30.79 | -36.50 | - | worse, within noise (56% of resamples) |
| adv plant frame x | - | 1.68 | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.55 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.38 | 0.00 | ok |
| lone t2 con minutes | 0.40 | 0.25 | 0.00 | ok, short of aim |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 1.91 | 2.26 | - | ok |
| no t2 by minute 20 | 0.29 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.50 | 2.00 | - | ok |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (60% of resamples) |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| commander about-turns, minutes 0-10 | 3.62 | 3.75 | - | ok |
| -commander forward share, min 4-10 | 0.07 | 0.23 | - | worse, within noise (86% of resamples) |
| mex lost to ticks by 10 min | 0.75 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| extractors with no turret reaching them | 0.70 | 0.32 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.85 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.04 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 499.38 | 809.87 | - | ok |
| second advanced plant framed before the first stood | 0.14 | 0.00 | 0.00 | worse, within noise (63% of resamples) |
| no anti-air standing when enemy air came | 0.83 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 0.38 | 0.88 | - | ok |
| metal in ground guns at home by minute 5 | 33.75 | 118.12 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.50 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -318.75 | -346.25 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.75 | 4.38 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 253.75 | 231.25 | - | ok |
| extractors short of the opponent at minute 5 | 4.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.50 | 0.25 | - | ok |
| walkers called back before reaching their site by minute 15 | 31.00 | 60.25 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.88 | 0.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.29 | 2.74 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -2.50 | - | worse, within noise (71% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -2.50 | - | worse, within noise (72% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 6.38 | 4.00 | - | worse, within noise (60% of resamples) |
| nano turrets started beside two open nano frames | 3.50 | 2.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.62 | 3.91 | - | ok |
| basic plants framed by minute 6 | 1.12 | 1.12 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.66 | 0.14 | 0.00 | FAIL (worse than release, 99% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.25 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 627.50 | 207.50 | - | FAIL (worse than release, 91% of resamples) |
| constructors owed an escort that hold one (neg) | -0.47 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.57 | 0.00 | 0.00 | worse, within noise (56% of resamples) |
| seconds a fusion takes to build | 30.00 | 213.00 | - | ok |
| economy metal with no gun reaching it | 0.48 | 0.22 | - | FAIL (worse than release, 96% of resamples) |
| gun metal guarding less than its cost | 0.32 | 0.62 | - | ok |
| raider repeat kills /10min | 10.78 | 7.14 | 0.00 | FAIL (worse than release, 90% of resamples) |
| their mex killed /10min (neg) | -8.92 | -15.02 | - | FAIL (worse than release, 91% of resamples) |
| their army / ours, 8-12 min | 0.53 | 0.64 | - | ok |
| lost per killed | 2.30 | 0.95 | - | FAIL (worse than release, 97% of resamples) |
| reclaimed / killed (neg) | -0.26 | -0.26 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -6.00 | - | worse, within noise (63% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.22 | 0.55 | - | ok |
| army joins fights late | 0.22 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 1.91 | 18.56 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.20 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.72 | 0.74 | - | ok |
| building metal killed beside an idle escort | 0.29 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.81 | 0.56 | 0.00 | worse, within noise (53% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.83 | 1.05 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.96 | 0.70 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.17 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.50 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.67 | 3.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.38 | 0.75 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.30 | - | worse, within noise (90% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.73 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.50 | 2.85 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.11 | - | n/a |
| buildings killed unanswered | 0.12 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.08 | - | ok |
| army idle in our base while their army is in it | 0.22 | 0.55 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.24 | - | FAIL (worse than release, 97% of resamples) |
| -scouts and radar planes built /10min | -2.44 | -7.43 | - | worse, within noise (86% of resamples) |
| -army share in attack groups, min 10-20 | 0.07 | 0.23 | - | FAIL (worse than release, 94% of resamples) |
| -fighters guarding per bomber sortie | -0.19 | -0.08 | - | ok |
| minutes without a land lab | 0.00 | 0.18 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.88 | 8.88 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 102.42 | 114.64 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.50 | -9.75 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -560.00 | -1097.50 | - | worse, within noise (57% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.56 | -10.63 | - | worse, within noise (58% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.62 | 4.38 | 0.00 | worse, within noise (76% of resamples) |
| share of started buildings dropped | 0.19 | 0.07 | 0.00 | FAIL (worse than release, 94% of resamples) |
| minutes at 200+ metal income with no gantry | 0.50 | 0.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.20 | 1.25 | - | ok |
| defence under half its target while buildings die | 0.38 | 0.24 | 0.00 | worse, within noise (66% of resamples) |
| minutes 2-10 without a constructor | 0.75 | 0.00 | 0.00 | worse, within noise (56% of resamples) |
| minutes without a converter | 0.92 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.44 | 11.37 | 0.00 | worse, within noise (51% of resamples) |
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
| air metal lost, share of air trade | 0.74 | 0.33 | - | FAIL (worse than release, 94% of resamples) |
| air kills worth less than the plane | 0.53 | 0.46 | - | worse, within noise (63% of resamples) |
| strike wing size at first contact (neg) | -3.00 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.81 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.22 | 0.19 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.00 | -0.97 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.25 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 99% of resamples) |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.67 | - | ok |
| army share (neg) | 0.40 | 0.36 | - | ok |
| share of the game stalled on energy | 0.46 | 0.39 | - | worse, within noise (61% of resamples) |
| share of the first 4 minutes stalled on energy | 0.13 | 0.06 | - | worse, within noise (64% of resamples) |
| share of the game stalled on metal | 0.42 | 0.31 | - | FAIL (worse than release, 94% of resamples) |
| -log income at 20 | -4.65 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | 0.75 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.86 | 29.51 | - | ok |
| same costly building started again unpaid /10min | 0.31 | 0.30 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.42 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 3.74 | 1.80 | 0.00 | worse, within noise (66% of resamples) |
| their basic towers killed /10min (neg) | -2.89 | -0.96 | - | ok |
| largest unit type, share of army metal | 0.55 | 0.35 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 638.12 | 713.89 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (23)** over 8 games (8 of our seats, 8 release seats); 42 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
