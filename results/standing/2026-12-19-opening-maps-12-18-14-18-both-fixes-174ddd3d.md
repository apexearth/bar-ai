<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Opening maps: 12-18 14:18, both fixes (174ddd3d)", "games": 8, "W": 0, "L": 1, "w": 4, "l": 3, "inc20": 0.83, "verdict": "Income at 10 min 36.4 vs 40.5; 4 of 8 ahead, 1 lost, x0.83 at 20."} -->
# Opening maps: 12-18 14:18, both fixes (174ddd3d)

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** 174ddd3d with the ramp removed and constructors staked until replaced. Four opening maps, 20 min, +0.
- **Result:** 8 games: won 0, lost 1, timeouts ahead 4, behind 3; income at 20 min x0.83 ours/theirs
- **Verdict:** Income at 10 min 36.4 vs 40.5; 4 of 8 ahead, 1 lost, x0.83 at 20.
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
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.12 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-002713-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.41 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-002843-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 20.0 | x1.72 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003014-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.34 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003345-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 19.36 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003516-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x2.94 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003746-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.71 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003917-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.40 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-004047-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.99 | 3.53 | - | ok |
| t2->4th moho (min) | 5.10 | 3.55 | 3.00 | worse, within noise (48% of resamples) |
| lab-job leaves/job | 0.00 | 0.28 | 0.00 | ok |
| -income at T2 start | -38.75 | -51.74 | - | worse, within noise (75% of resamples) |
| adv plant frame x | - | 1.66 | 1.50 | n/a |
| near-done /10k built | 0.03 | 0.39 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.57 | 0.00 | ok |
| lone t2 con minutes | 0.57 | 0.29 | 0.00 | ok, short of aim |
| base lost /covered min | - | 25.00 | 0.00 | n/a |
| oldest plant order min | 1.84 | 2.29 | - | ok |
| no t2 by minute 20 | 0.14 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.12 | 1.44 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 3.75 | 3.50 | - | ok |
| -commander forward share, min 4-10 | 0.08 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 1.00 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| extractors with no turret reaching them | 0.63 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.76 | 0.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 435.32 | 571.79 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.12 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.75 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| ground guns at home by minute 5 | 0.25 | 1.88 | - | ok |
| metal in ground guns at home by minute 5 | 22.50 | 181.88 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.50 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -303.12 | -345.62 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.12 | 3.38 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 300.00 | 260.00 | - | ok |
| extractors short of the opponent at minute 5 | 2.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.12 | 0.12 | - | ok |
| walkers called back before reaching their site by minute 15 | 43.38 | 56.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 2.88 | 0.88 | - | worse, within noise (86% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.88 | 2.58 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.75 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.75 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 7.75 | 6.00 | - | worse, within noise (69% of resamples) |
| nano turrets started beside two open nano frames | 1.38 | 3.75 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.25 | 3.45 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.62 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.50 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 996.25 | 189.38 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.48 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.25 | 0.00 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 248.00 | 174.67 | - | worse, within noise (60% of resamples) |
| economy metal with no gun reaching it | 0.50 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.45 | 0.65 | - | ok |
| raider repeat kills /10min | 11.01 | 6.39 | 0.00 | FAIL (worse than release, 94% of resamples) |
| their mex killed /10min (neg) | -9.90 | -14.79 | - | worse, within noise (82% of resamples) |
| their army / ours, 8-12 min | 0.44 | 0.90 | - | ok |
| lost per killed | 1.92 | 0.82 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.29 | -0.14 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.33 | 0.47 | - | ok |
| army joins fights late | 0.27 | 0.21 | - | worse, within noise (60% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 2.67 | 21.74 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.81 | - | ok |
| building metal killed beside an idle escort | 0.28 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.62 | 0.49 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 1.01 | 1.25 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.92 | 0.65 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.23 | 0.18 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.38 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.04 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.50 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| plant frames started within 90 s of another | 0.62 | 0.25 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.04 | 0.24 | - | worse, within noise (82% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.65 | 0.37 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes until a lost extractor spot is retaken | 3.71 | 2.37 | - | worse, within noise (84% of resamples) |
| advanced constructor elections to repair or reclaim | 0.93 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.07 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.04 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.02 | - | ok |
| army idle in our base while their army is in it | 0.24 | 0.46 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.10 | - | ok |
| -scouts and radar planes built /10min | -2.81 | -3.54 | - | ok |
| -army share in attack groups, min 10-20 | 0.09 | 0.23 | - | FAIL (worse than release, 98% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | -0.06 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.75 | 7.25 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 98.99 | 118.80 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.12 | -7.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2830.00 | -1402.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.77 | -12.55 | - | worse, within noise (43% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.50 | 4.88 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.12 | 0.04 | 0.00 | worse, within noise (80% of resamples) |
| minutes at 200+ metal income with no gantry | 0.50 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.12 | 1.12 | - | ok |
| defence under half its target while buildings die | 0.41 | 0.24 | 0.00 | worse, within noise (75% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.59 | 16.83 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.65 | 0.34 | - | worse, within noise (82% of resamples) |
| air kills worth less than the plane | 0.67 | 0.56 | - | worse, within noise (65% of resamples) |
| strike wing size at first contact (neg) | - | -2.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.12 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.25 | 0.00 | 0.00 | worse, within noise (69% of resamples) |
| ground given up share | 0.23 | 0.20 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.12 | -0.98 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.12 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 98% of resamples) |
| ground cleared then not built on | 0.25 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.61 | - | ok |
| army share (neg) | 0.38 | 0.32 | - | ok |
| share of the game stalled on energy | 0.43 | 0.45 | - | ok |
| share of the first 4 minutes stalled on energy | 0.13 | 0.25 | - | ok |
| share of the game stalled on metal | 0.35 | 0.34 | - | ok |
| -log income at 20 | -4.86 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.00 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.25 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.23 | 30.98 | - | ok |
| same costly building started again unpaid /10min | 0.25 | 0.42 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.46 | 0.54 | - | worse, within noise (82% of resamples) |
| enemy buildings on our half, min 5-20 | 1.73 | 0.89 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.63 | -2.08 | - | ok |
| largest unit type, share of army metal | 0.50 | 0.34 | - | FAIL (worse than release, 91% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 515.00 | 869.44 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (17)** over 8 games (8 of our seats, 8 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
