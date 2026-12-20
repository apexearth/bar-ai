<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Opening maps: 12-18 15:36 (f87fe74b) with both fixes", "games": 8, "W": 0, "L": 0, "w": 3, "l": 5, "inc20": 0.59, "verdict": "Below the bar: 3 of 8 ahead, x0.59, income at 10 min 33.0 vs 45.5."} -->
# Opening maps: 12-18 15:36 (f87fe74b) with both fixes

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Where the rest of the opening loss came in: f87fe74b's scripts with the saving ramp removed and constructors staked until replaced, four opening maps, 20 min, +0. Bar b9ef02ff: 4/8, x0.98, income at 10 min 39.5 vs 39.6.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 3, behind 5; income at 20 min x0.59 ours/theirs
- **Verdict:** Below the bar: 3 of 8 ahead, x0.59, income at 10 min 33.0 vs 45.5.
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
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.02 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-000622-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.01 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-000753-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.14 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-000923-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.28 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-001254-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.62 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-001425-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.74 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-001555-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.68 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-001726-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.50 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-002057-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.38 | 2.70 | - | worse, within noise (55% of resamples) |
| t2->4th moho (min) | 4.28 | 4.49 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.29 | 0.00 | n/a |
| -income at T2 start | -31.24 | -36.84 | - | worse, within noise (74% of resamples) |
| adv plant frame x | - | 1.79 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.43 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.88 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.25 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 1.47 | 2.41 | - | ok |
| no t2 by minute 20 | 0.25 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.19 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.00 | 3.25 | - | FAIL (worse than release, 99% of resamples) |
| -commander forward share, min 4-10 | 0.01 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.75 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| extractors with no turret reaching them | 0.70 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.92 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.03 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 260.08 | 718.39 | - | ok |
| second advanced plant framed before the first stood | 0.12 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| no anti-air standing when enemy air came | 0.60 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.00 | 2.00 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 206.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.50 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -396.25 | -315.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.88 | 4.12 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 75.00 | 213.75 | - | ok |
| extractors short of the opponent at minute 5 | 5.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.38 | 0.50 | - | ok |
| walkers called back before reaching their site by minute 15 | 37.75 | 52.50 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.00 | 0.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.29 | 3.45 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -1.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -1.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 2.62 | 6.50 | - | ok |
| nano turrets started beside two open nano frames | 1.00 | 4.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.88 | 4.65 | - | ok |
| basic plants framed by minute 6 | 1.12 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.51 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.75 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 398.12 | 346.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.48 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.50 | 0.12 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 175.00 | 177.20 | - | ok |
| economy metal with no gun reaching it | 0.48 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.43 | 0.64 | - | ok |
| raider repeat kills /10min | 12.62 | 7.15 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -9.12 | -17.36 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.59 | 0.72 | - | ok |
| lost per killed | 1.65 | 1.03 | - | worse, within noise (82% of resamples) |
| reclaimed / killed (neg) | -0.31 | -0.19 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.50 | - | FAIL (worse than release, 99% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.41 | 0.45 | - | ok |
| army joins fights late | 0.26 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 2.00 | 9.65 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.22 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.84 | - | ok |
| building metal killed beside an idle escort | 0.27 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.69 | 0.62 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.19 | 0.90 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.96 | 0.68 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.25 | 0.14 | 0.00 | worse, within noise (58% of resamples) |
| half-built frames left with nobody building | 0.25 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.83 | 2.75 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.50 | 0.25 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.16 | - | worse, within noise (80% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.73 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.32 | 2.44 | - | ok |
| advanced constructor elections to repair or reclaim | 0.91 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.10 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| army idle in our base while their army is in it | 0.35 | 0.40 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.14 | - | worse, within noise (65% of resamples) |
| -scouts and radar planes built /10min | -4.81 | -5.28 | - | ok |
| -army share in attack groups, min 10-20 | 0.12 | 0.19 | - | worse, within noise (66% of resamples) |
| -fighters guarding per bomber sortie | -0.38 | -0.08 | - | ok |
| minutes without a land lab | 0.20 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 5.75 | 6.62 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 104.51 | 117.91 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.38 | -8.38 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1150.00 | -1177.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.28 | -10.73 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.50 | 3.62 | 0.00 | worse, within noise (79% of resamples) |
| share of started buildings dropped | 0.13 | 0.04 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes at 200+ metal income with no gantry | 0.25 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.29 | 1.25 | - | ok |
| defence under half its target while buildings die | 0.39 | 0.18 | 0.00 | FAIL (worse than release, 94% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.40 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.17 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 16.25 | 12.07 | 0.00 | worse, within noise (83% of resamples) |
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
| air metal lost, share of air trade | 0.63 | 0.44 | - | worse, within noise (76% of resamples) |
| air kills worth less than the plane | 0.59 | 0.82 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.33 | 0.16 | 0.00 | worse, within noise (83% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.04 | 0.11 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.20 | 0.00 | worse, within noise (58% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.86 | -1.01 | - | worse, within noise (70% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.64 | - | ok |
| army share (neg) | 0.45 | 0.30 | - | ok |
| share of the game stalled on energy | 0.46 | 0.43 | - | ok |
| share of the first 4 minutes stalled on energy | 0.33 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.42 | 0.30 | - | worse, within noise (89% of resamples) |
| -log income at 20 | -3.98 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.25 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.36 | 36.75 | - | ok |
| same costly building started again unpaid /10min | 0.25 | 1.11 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.40 | 0.60 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.54 | 1.36 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.25 | -1.46 | - | ok |
| largest unit type, share of army metal | 0.50 | 0.34 | - | FAIL (worse than release, 96% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 152.50 | 883.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (21)** over 8 games (8 of our seats, 8 release seats); 36 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
