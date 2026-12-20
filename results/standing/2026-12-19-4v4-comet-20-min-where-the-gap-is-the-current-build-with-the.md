<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "4v4 Comet 20 min: where the gap is -- the current build with the planner off, beside v0.5.28", "games": 4, "W": 0, "L": 0, "w": 3, "l": 1, "inc20": 1.36, "verdict": "The planner: with it off the current build out-earns BARb 2.82 and 1.39 at 20 min (v0.5.28 0.57, 1.29, 1.59, 2.62; planner on 0.43-0.84), army front 0.36-0.46, Punishers and bombers return, buildings lost 12-21k (planner on 23-49k)."} -->
# 4v4 Comet 20 min: where the gap is -- the current build with the planner off, beside v0.5.28

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Diagnostic, not a proposal: the uncapped build with apex_planner=0 (2 games) and two more v0.5.28 games, to tell whether the 4v4 deficit is the planner or the rest of the AI.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 3, behind 1; income at 20 min x1.36 ours/theirs
- **Verdict:** The planner: with it off the current build out-earns BARb 2.82 and 1.39 at 20 min (v0.5.28 0.57, 1.29, 1.59, 2.62; planner on 0.43-0.84), army front 0.36-0.46, Punishers and bombers return, buildings lost 12-21k (planner on 23-49k).
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apex-v0.5.28-standard, Apexperf-lane-perf-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (2 games); Apexperf-lane-perf-standard = `c2d17c8a00+6ad00ea0ce92` (1 games); Apexplant-lane-plant-standard = `c2d17c8a00+6ad00ea0ce92` (1 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 20 --speed 20 --modoption apex_planner=0`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x2.48 | ?, c2d17c8a00+6ad00ea0ce92 | `matches/20261220-043809-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.22 | ?, c2d17c8a00+6ad00ea0ce92 | `matches/20261220-043817-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.51 | 3808f5663a+9d4856ba76ea, ? | `matches/20261220-043825-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x2.21 | 3808f5663a+9d4856ba76ea, ? | `matches/20261220-043834-Apex-v0.5.28-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.77 | 5.07 | - | ok |
| t2->4th moho (min) | 2.97 | 5.50 | 3.00 | ok |
| lab-job leaves/job | 0.18 | 0.43 | 0.00 | ok, short of aim |
| -income at T2 start | -40.84 | -39.54 | - | ok |
| adv plant frame x | 2.17 | 1.83 | 1.50 | ok, short of aim |
| near-done /10k built | 0.80 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 0.00 | 0.12 | 0.00 | ok |
| supers before 4 moho | 0.43 | 0.20 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 0.00 | 23.33 | 0.00 | ok |
| oldest plant order min | 1.87 | 2.19 | - | ok |
| no t2 by minute 20 | 0.00 | 0.50 | - | ok |
| frozen minutes | 0.00 | 0.25 | 0.00 | ok |
| com minutes on their half | 0.88 | 0.31 | - | worse, within noise (63% of resamples) |
| com lost on their half | 0.00 | 0.04 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.04 | 0.00 | worse, within noise (65% of resamples) |
| commander about-turns, minutes 0-10 | 6.62 | 4.17 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.09 | 0.08 | - | ok |
| constructor trips over a minute, min 0-10 | - | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.04 | 0.00 | ok |
| extractors with no turret reaching them | 0.15 | 0.14 | - | ok |
| outlying extractors with no turret | 0.38 | 0.27 | 0.00 | worse, within noise (63% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 277.82 | 505.58 | - | ok |
| second advanced plant framed before the first stood | 0.12 | 0.00 | 0.00 | worse, within noise (61% of resamples) |
| no anti-air standing when enemy air came | 0.62 | 0.83 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 2.25 | 3.00 | - | ok |
| metal in ground guns at home by minute 5 | 241.88 | 313.75 | - | ok |
| radars and ground guns standing by minute 2 | 1.00 | 0.71 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -243.75 | -384.79 | - | worse, within noise (76% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.50 | 5.25 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 381.25 | 257.50 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 1.12 | 1.75 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.88 | 0.25 | - | ok |
| walkers called back before reaching their site by minute 15 | 22.00 | 31.04 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.00 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 7.19 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -6.00 | -2.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -7.33 | -2.33 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 2.25 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 10.62 | 1.08 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.95 | 1.12 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.38 | 0.33 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.05 | 0.17 | 0.00 | ok, short of aim |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 375.00 | 181.88 | - | FAIL (worse than release, 97% of resamples) |
| constructors owed an escort that hold one (neg) | -0.55 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.88 | 1.75 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 152.17 | 135.56 | - | ok |
| economy metal with no gun reaching it | 0.08 | 0.08 | - | ok |
| gun metal guarding less than its cost | 0.27 | 0.41 | - | ok |
| raider repeat kills /10min | 3.17 | 2.16 | 0.00 | worse, within noise (79% of resamples) |
| their mex killed /10min (neg) | -6.31 | -10.39 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.02 | 1.76 | - | ok |
| lost per killed | 2.18 | 1.31 | - | FAIL (worse than release, 95% of resamples) |
| reclaimed / killed (neg) | -0.34 | -0.20 | - | ok |
| bare-hands minutes | 0.00 | 0.50 | 0.00 | ok |
| mex done by 3 min (neg) | -5.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.06 | 0.04 | 0.00 | worse, within noise (49% of resamples) |
| army lost outgunned | 0.64 | 0.57 | - | worse, within noise (64% of resamples) |
| army joins fights late | 0.27 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.42 | 3.74 | - | worse, within noise (87% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.07 | 2.90 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.72 | 0.74 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.14 | 0.09 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 1.59 | 0.61 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.74 | 0.49 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.16 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.02 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.12 | 3.12 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.38 | 0.21 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.27 | 0.18 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.14 | 0.21 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 3.08 | 3.61 | - | ok |
| advanced constructor elections to repair or reclaim | 0.02 | 0.05 | - | ok |
| buildings killed unanswered | 0.06 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.20 | 0.22 | - | ok |
| army idle in our base while their army is in it | 0.34 | 0.24 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.09 | 0.00 | - | ok |
| -scouts and radar planes built /10min | -0.81 | -0.88 | - | ok |
| -army share in attack groups, min 10-20 | 0.02 | 0.02 | - | ok |
| -fighters guarding per bomber sortie | -0.11 | -0.10 | - | ok |
| minutes without a land lab | 0.00 | 0.49 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 9.25 | 11.75 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 73.24 | 100.46 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.88 | -4.88 | - | ok |
| army when the advanced lab starts (neg) | -822.50 | -1785.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.96 | -10.70 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 3.75 | 3.21 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.05 | 0.05 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.50 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.38 | 1.16 | - | ok |
| defence under half its target while buildings die | 0.20 | 0.23 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.10 | 0.00 | ok |
| wiped bomber runs | 0.63 | 0.42 | 0.00 | worse, within noise (58% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 32.83 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.75 | 0.86 | - | ok |
| air kills worth less than the plane | 0.43 | 0.81 | - | ok |
| strike wing size at first contact (neg) | -2.25 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.29 | 0.22 | 0.00 | worse, within noise (60% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.13 | 0.23 | 0.00 | ok, short of aim |
| ground given up share | 0.05 | 0.06 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.23 | -1.26 | - | ok |
| advanced lab copies before the gantry | 0.25 | 0.00 | 0.00 | ok, short of aim |
| first gantry order minute | 18.00 | 18.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.71 | - | ok |
| army share (neg) | 0.41 | 0.42 | - | ok |
| share of the game stalled on energy | 0.58 | 0.42 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.03 | 0.13 | - | ok |
| share of the game stalled on metal | 0.52 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.35 | -3.94 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.33 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.08 | 0.33 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.25 | 0.08 | - | worse, within noise (70% of resamples) |
| air plant before min 8, no enemy air seen | 0.50 | 0.08 | 0.00 | worse, within noise (88% of resamples) |
| factories ordered with no metal for them, per seat | 0.12 | 0.25 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 36.11 | 11.01 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 0.53 | 1.83 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.56 | 0.47 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.54 | 0.48 | - | ok |
| enemy buildings on our half, min 5-20 | 0.45 | 1.21 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.79 | -3.57 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.31 | 0.33 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 123.61 | 369.44 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (21)** over 4 games (8 of our seats, 24 release seats); 42 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
