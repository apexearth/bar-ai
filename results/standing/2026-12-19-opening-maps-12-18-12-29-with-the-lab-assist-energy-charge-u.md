<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Opening maps: 12-18 12:29 with the lab-assist energy charge undone", "games": 8, "W": 0, "L": 0, "w": 3, "l": 5, "inc20": 0.93, "verdict": "The culprit: income at 10 min 40.6 vs 42.4 (0.96, the bar 1.00-1.32; 189e1083 0.67). The cap charged the assist's energy a second time (its draw already runs at eInc/ePull) and read zero whenever builds use all the income."} -->
# Opening maps: 12-18 12:29 with the lab-assist energy charge undone

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** 189e1083 with the ramp removed and want_assist.as from c367a495. Four opening maps, 20 min, +0.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 3, behind 5; income at 20 min x0.93 ours/theirs
- **Verdict:** The culprit: income at 10 min 40.6 vs 42.4 (0.96, the bar 1.00-1.32; 189e1083 0.67). The cap charged the assist's energy a second time (its draw already runs at eInc/ePull) and read zero whenever builds use all the income.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexperf-lane-perf-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexperf-lane-perf-standard = `c32a4afbd9+98086d9a2d25` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.02 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-005001-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.91 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-005132-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.72 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-005302-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.98 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-005633-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 20.0 | x7.03 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-005804-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x3.25 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-010035-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.83 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-010204-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.86 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-010535-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.73 | 2.49 | - | ok |
| t2->4th moho (min) | 5.10 | 5.29 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.20 | 0.00 | ok |
| -income at T2 start | -38.72 | -31.80 | - | ok |
| adv plant frame x | - | 1.43 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.38 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.29 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.29 | 0.00 | ok |
| base lost /covered min | - | 50.00 | 0.00 | n/a |
| oldest plant order min | 2.09 | 2.20 | - | ok |
| no t2 by minute 20 | 0.12 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.19 | 1.56 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.12 | 3.88 | - | ok |
| -commander forward share, min 4-10 | 0.11 | 0.24 | - | FAIL (worse than release, 99% of resamples) |
| mex lost to ticks by 10 min | 0.50 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.71 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.84 | 0.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 452.67 | 425.69 | - | ok |
| second advanced plant framed before the first stood | 0.12 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| no anti-air standing when enemy air came | 0.50 | 0.67 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.12 | 1.75 | - | ok |
| metal in ground guns at home by minute 5 | 36.25 | 195.62 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.62 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -357.50 | -356.88 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.50 | 3.75 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 178.75 | 231.25 | - | ok |
| extractors short of the opponent at minute 5 | 3.12 | 0.62 | 0.00 | worse, within noise (86% of resamples) |
| extractor trips dropped by minute 5 | 0.62 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 38.75 | 70.50 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.50 | 0.88 | - | worse, within noise (49% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.53 | 1.88 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -1.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 7.12 | 3.75 | - | worse, within noise (90% of resamples) |
| nano turrets started beside two open nano frames | 2.38 | 4.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.12 | 2.40 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.25 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.60 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 585.00 | 277.50 | - | worse, within noise (86% of resamples) |
| constructors owed an escort that hold one (neg) | -0.50 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.75 | 0.25 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 177.75 | 140.70 | - | worse, within noise (47% of resamples) |
| economy metal with no gun reaching it | 0.45 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.38 | 0.51 | - | ok |
| raider repeat kills /10min | 10.50 | 6.74 | 0.00 | FAIL (worse than release, 92% of resamples) |
| their mex killed /10min (neg) | -8.69 | -14.10 | - | FAIL (worse than release, 92% of resamples) |
| their army / ours, 8-12 min | 0.42 | 0.99 | - | ok |
| lost per killed | 1.44 | 1.20 | - | worse, within noise (61% of resamples) |
| reclaimed / killed (neg) | -0.23 | -0.17 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.23 | 0.56 | - | ok |
| army joins fights late | 0.31 | 0.25 | - | worse, within noise (60% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 1.56 | 17.15 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 0.00 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | 0.75 | - | ok |
| building metal killed beside an idle escort | 0.27 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.75 | 0.21 | 0.00 | worse, within noise (84% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.44 | 0.83 | 0.00 | worse, within noise (66% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.96 | 0.69 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.21 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.25 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.05 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.75 | 1.33 | 0.00 | worse, within noise (61% of resamples) |
| plant frames started within 90 s of another | 0.75 | 0.00 | 0.00 | worse, within noise (78% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.18 | - | worse, within noise (53% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.64 | 0.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.16 | 2.52 | - | worse, within noise (89% of resamples) |
| advanced constructor elections to repair or reclaim | 0.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.06 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.05 | - | ok |
| army idle in our base while their army is in it | 0.30 | 0.29 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.03 | 0.03 | - | ok |
| -scouts and radar planes built /10min | -6.25 | -11.11 | - | worse, within noise (80% of resamples) |
| -army share in attack groups, min 10-20 | 0.10 | 0.17 | - | worse, within noise (55% of resamples) |
| -fighters guarding per bomber sortie | -0.38 | -0.22 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 9.88 | 8.25 | - | worse, within noise (58% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 102.40 | 108.42 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.25 | -7.75 | - | FAIL (worse than release, 91% of resamples) |
| army when the advanced lab starts (neg) | -827.50 | -700.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.17 | -10.52 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.50 | 4.50 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.10 | 0.05 | 0.00 | worse, within noise (68% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.38 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.34 | 0.20 | 0.00 | worse, within noise (62% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.17 | 0.41 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.60 | 12.99 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.42 | 0.33 | - | worse, within noise (57% of resamples) |
| air kills worth less than the plane | 0.72 | 0.55 | - | worse, within noise (80% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -2.75 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.25 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.12 | 0.00 | worse, within noise (54% of resamples) |
| ground given up share | 0.29 | 0.21 | 0.00 | worse, within noise (90% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.00 | -1.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.73 | - | ok |
| army share (neg) | 0.36 | 0.34 | - | ok |
| share of the game stalled on energy | 0.40 | 0.47 | - | ok |
| share of the first 4 minutes stalled on energy | 0.11 | 0.17 | - | ok |
| share of the game stalled on metal | 0.32 | 0.37 | - | ok |
| -log income at 20 | -4.72 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.13 | 29.42 | - | ok |
| same costly building started again unpaid /10min | 0.06 | 0.76 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.53 | - | worse, within noise (76% of resamples) |
| enemy buildings on our half, min 5-20 | 1.34 | 2.05 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.38 | -1.25 | - | ok |
| largest unit type, share of army metal | 0.53 | 0.32 | - | FAIL (worse than release, 97% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 141.25 | 765.28 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (14)** over 8 games (8 of our seats, 8 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
