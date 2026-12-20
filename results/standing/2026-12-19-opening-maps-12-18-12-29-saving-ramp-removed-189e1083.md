<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Opening maps: 12-18 12:29, saving ramp removed (189e1083)", "games": 8, "W": 0, "L": 1, "w": 5, "l": 2, "inc20": 0.94, "verdict": "The opening loss is here: income at 10 min 31.2 vs 46.5 (bar 1.00-1.32 ours/theirs, this 0.67); 5 of 8 ahead, 1 lost, x0.94 at 20."} -->
# Opening maps: 12-18 12:29, saving ramp removed (189e1083)

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** 189e1083's scripts with the ramp removed (no constructor stake yet in this build). Four opening maps, 20 min, +0.
- **Result:** 8 games: won 0, lost 1, timeouts ahead 5, behind 2; income at 20 min x0.94 ours/theirs
- **Verdict:** The opening loss is here: income at 10 min 31.2 vs 46.5 (bar 1.00-1.32 ours/theirs, this 0.67); 5 of 8 ahead, 1 lost, x0.94 at 20.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `c32a4afbd9+98086d9a2d25` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.45 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-002713-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x2.47 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-002843-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 20.0 | x1.23 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003014-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.18 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003345-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 17.26 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003516-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.55 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003748-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 20.0 | x2.05 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003917-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.12 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-004048-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.91 | 3.32 | - | ok |
| t2->4th moho (min) | 5.23 | 5.91 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.16 | 0.00 | n/a |
| -income at T2 start | -33.84 | -33.12 | - | ok |
| adv plant frame x | - | 1.46 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.40 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.43 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 2.15 | 1.89 | - | ok |
| no t2 by minute 20 | 0.14 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 1.88 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.12 | 3.12 | - | FAIL (worse than release, 93% of resamples) |
| -commander forward share, min 4-10 | 0.11 | 0.25 | - | worse, within noise (86% of resamples) |
| mex lost to ticks by 10 min | 0.38 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.65 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.77 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.04 | - | ok |
| mean metal banked, minutes 2 to 15 | 391.25 | 681.27 | - | ok |
| second advanced plant framed before the first stood | 0.29 | 0.14 | 0.00 | worse, within noise (62% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 1.00 | 0.00 | ok |
| ground guns at home by minute 5 | 0.12 | 1.00 | - | ok |
| metal in ground guns at home by minute 5 | 11.25 | 213.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.50 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -335.62 | -466.25 | - | worse, within noise (70% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.00 | 3.50 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 207.50 | 185.00 | - | ok |
| extractors short of the opponent at minute 5 | 4.62 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.12 | 0.00 | - | worse, within noise (52% of resamples) |
| walkers called back before reaching their site by minute 15 | 35.50 | 50.50 | - | ok |
| radar and construction turrets placed before the fourth generator | 2.12 | 0.62 | - | worse, within noise (71% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.16 | 1.91 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -2.00 | -1.33 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.00 | -1.33 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 7.75 | 5.62 | - | worse, within noise (61% of resamples) |
| nano turrets started beside two open nano frames | 1.50 | 4.38 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.61 | 4.82 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.64 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.25 | 0.38 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 796.25 | 246.88 | - | FAIL (worse than release, 99% of resamples) |
| constructors owed an escort that hold one (neg) | -0.50 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.43 | 0.29 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 193.00 | 212.00 | - | ok |
| economy metal with no gun reaching it | 0.42 | 0.19 | - | FAIL (worse than release, 94% of resamples) |
| gun metal guarding less than its cost | 0.40 | 0.63 | - | ok |
| raider repeat kills /10min | 10.44 | 8.16 | 0.00 | worse, within noise (77% of resamples) |
| their mex killed /10min (neg) | -10.00 | -13.91 | - | worse, within noise (76% of resamples) |
| their army / ours, 8-12 min | 0.52 | 0.88 | - | ok |
| lost per killed | 2.12 | 0.97 | - | FAIL (worse than release, 92% of resamples) |
| reclaimed / killed (neg) | -0.29 | -0.15 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | worse, within noise (73% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.42 | - | ok |
| army joins fights late | 0.22 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 3.02 | 17.01 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.74 | - | ok |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.06 | 0.49 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.44 | 0.83 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.91 | 0.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.33 | 0.20 | 0.00 | worse, within noise (60% of resamples) |
| half-built frames left with nobody building | 0.88 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.09 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.50 | 0.38 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.03 | 0.26 | - | worse, within noise (90% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.70 | 0.35 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes until a lost extractor spot is retaken | 3.45 | 2.80 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.11 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.04 | - | ok |
| army idle in our base while their army is in it | 0.20 | 0.48 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.09 | 0.07 | - | ok |
| -scouts and radar planes built /10min | -1.69 | -6.46 | - | FAIL (worse than release, 90% of resamples) |
| -army share in attack groups, min 10-20 | 0.10 | 0.18 | - | worse, within noise (70% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | -0.30 | - | worse, within noise (62% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.00 | 7.75 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 98.16 | 121.74 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.25 | -9.62 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1210.00 | -910.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.22 | -8.36 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.62 | 3.50 | 0.00 | worse, within noise (55% of resamples) |
| share of started buildings dropped | 0.12 | 0.05 | 0.00 | worse, within noise (76% of resamples) |
| minutes at 200+ metal income with no gantry | 0.50 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.71 | 1.57 | - | ok |
| defence under half its target while buildings die | 0.38 | 0.14 | 0.00 | worse, within noise (87% of resamples) |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.61 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.85 | 12.63 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.46 | 0.33 | - | worse, within noise (48% of resamples) |
| air kills worth less than the plane | - | 0.43 | - | n/a |
| strike wing size at first contact (neg) | - | -1.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.00 | 0.00 | ok |
| ground given up share | 0.22 | 0.20 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -1.04 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 98% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.63 | 0.66 | - | ok |
| army share (neg) | 0.31 | 0.31 | - | ok |
| share of the game stalled on energy | 0.47 | 0.42 | - | ok |
| share of the first 4 minutes stalled on energy | 0.15 | 0.12 | - | ok |
| share of the game stalled on metal | 0.40 | 0.33 | - | worse, within noise (69% of resamples) |
| -log income at 20 | -4.64 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | 0.00 | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.31 | 39.54 | - | ok |
| same costly building started again unpaid /10min | 0.44 | 1.05 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.42 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 3.74 | 1.48 | 0.00 | worse, within noise (70% of resamples) |
| their basic towers killed /10min (neg) | -2.44 | -1.77 | - | ok |
| largest unit type, share of army metal | 0.55 | 0.35 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 406.25 | 813.89 | 0.00 | ok, short of aim |
| games won or ahead | 0.62 | 0.50 | - | ok |

Contract: **FAIL (17)** over 8 games (8 of our seats, 8 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
