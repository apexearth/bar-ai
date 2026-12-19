<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Standing vs v0.5.28 at +0 after the guard-tower and energy fixes", "games": 3, "W": 0, "L": 1, "w": 1, "l": 1, "inc20": 0.56, "verdict": "Red Comet lost at 21.6 min: our commander died at home to raiders at minute 10, then 6-8 extractors all on our ground against their 12-15 in the middle, income 13 vs 120 at 20. Supreme Isthmus ahead (193 vs 70 m/s, army 16.2k vs 13.7k). Tangerine even (58 vs 77 m/s, army 9.8k vs 7.1k). Ahead on extractors or army at minute 8 in all three."} -->
# Standing vs v0.5.28 at +0 after the guard-tower and energy fixes

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** Current brain (b9a22e65 + the unbuildable instrument) vs v0.5.28, both +0, 25 min, Cortex mirror: Red Comet, Supreme Isthmus, Tangerine.
- **Result:** 3 games: won 0, lost 1, timeouts ahead 1, behind 1; income at 20 min x0.56 ours/theirs
- **Verdict:** Red Comet lost at 21.6 min: our commander died at home to raiders at minute 10, then 6-8 extractors all on our ground against their 12-15 in the middle, income 13 vs 120 at 20. Supreme Isthmus ahead (193 vs 70 m/s, army 16.2k vs 13.7k). Tangerine even (58 vs 77 m/s, army 9.8k vs 7.1k). Ahead on extractors or army at minute 8 in all three.
- **Game build tested:** test-32279-1d0dc3b (3 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexplant-lane-plant-standard = `b9a22e655a+da3d0d35f0f6` (3 games)
- **Maps:** Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 21.58 | x0.06 | 3808f5663a+9d4856ba76ea, b9a22e655a+da3d0d35f0f6 | `matches/20261219-044412-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 25.0 | x3.03 | 3808f5663a+9d4856ba76ea, b9a22e655a+da3d0d35f0f6 | `matches/20261219-044543-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 25.0 | x1.02 | 3808f5663a+9d4856ba76ea, b9a22e655a+da3d0d35f0f6 | `matches/20261219-044713-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.41 | 4.73 | - | ok |
| t2->4th moho (min) | 6.02 | 9.62 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -35.12 | -33.42 | - | ok |
| adv plant frame x | - | 1.18 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.39 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.67 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.67 | 0.00 | ok |
| base lost /covered min | 243.00 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 3.63 | 2.91 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 4.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.67 | 3.67 | - | FAIL (worse than release, 96% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.45 | 0.27 | - | worse, within noise (72% of resamples) |
| outlying extractors with no turret | 0.79 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 276.09 | 409.77 | - | ok |
| second advanced plant framed before the first stood | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 1.67 | 1.33 | - | ok |
| metal in ground guns at home by minute 5 | 150.00 | 155.00 | - | ok |
| radars and ground guns standing by minute 2 | 1.00 | 0.33 | 0.00 | worse, within noise (74% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -541.67 | -343.33 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.67 | 3.00 | 0.00 | worse, within noise (62% of resamples) |
| advanced solar and nano metal started by minute 5 | 76.67 | 0.00 | - | worse, within noise (75% of resamples) |
| extractors short of the opponent at minute 5 | 6.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.67 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 17.67 | 64.67 | - | ok |
| radar and construction turrets placed before the fourth generator | 4.67 | 0.33 | - | FAIL (worse than release, 95% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.28 | 2.40 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 5.00 | 9.67 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 3.33 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.84 | 4.89 | - | worse, within noise (56% of resamples) |
| basic plants framed by minute 6 | 1.00 | 1.33 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.40 | 0.15 | 0.00 | worse, within noise (88% of resamples) |
| plants of ours sent for reclaim | 0.67 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 103.33 | 531.67 | - | ok |
| constructors owed an escort that hold one (neg) | -0.31 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.67 | 0.67 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 69.00 | 115.75 | - | ok |
| economy metal with no gun reaching it | 0.39 | 0.15 | - | FAIL (worse than release, 95% of resamples) |
| gun metal guarding less than its cost | 0.63 | 0.64 | - | ok |
| raider repeat kills /10min | 10.69 | 6.81 | 0.00 | worse, within noise (76% of resamples) |
| their mex killed /10min (neg) | -7.17 | -7.25 | - | ok |
| their army / ours, 8-12 min | 0.57 | 0.66 | - | ok |
| lost per killed | 3.42 | 0.72 | - | worse, within noise (72% of resamples) |
| reclaimed / killed (neg) | -0.28 | -0.14 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -6.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.21 | 0.28 | - | ok |
| army joins fights late | 0.28 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 268.94 | 14.44 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.50 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.75 | 0.71 | - | ok |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.14 | 0.58 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 1.00 | 2.11 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.95 | 0.71 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.10 | 0.11 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.04 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.67 | 3.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.67 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.10 | 0.24 | - | worse, within noise (65% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.77 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.22 | 4.51 | - | ok |
| advanced constructor elections to repair or reclaim | 0.78 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.13 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.09 | - | ok |
| army idle in our base while their army is in it | 0.36 | 0.27 | - | ok |
| planner offers of buildings we cannot build | 0.33 | 0.00 | 0.00 | ok, short of aim |
| minutes without a land lab | 0.00 | 0.79 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.00 | 7.67 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 108.87 | 118.39 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.33 | -10.33 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1060.00 | -610.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.25 | -8.71 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 8.00 | 7.33 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.17 | 0.11 | 0.00 | worse, within noise (67% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 2.33 | 2.00 | - | ok |
| defence under half its target while buildings die | 0.16 | 0.22 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.55 | 0.00 | ok |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.70 | 6.37 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.74 | 0.81 | - | ok |
| air kills worth less than the plane | 0.73 | 0.89 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.33 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.68 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.29 | 0.30 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.60 | -1.24 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 23.84 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.64 | - | ok |
| army share (neg) | 0.32 | 0.34 | - | ok |
| share of the game stalled on energy | 0.63 | 0.66 | - | ok |
| share of the first 4 minutes stalled on energy | 0.16 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.59 | 0.51 | - | worse, within noise (74% of resamples) |
| -log income at 20 | -4.47 | -4.46 | - | ok |
| water-only weapons share against a fleet (neg) | 0.00 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.17 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.33 | 1.33 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.74 | 49.48 | - | ok |
| same costly building started again unpaid /10min | 0.14 | 0.61 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.36 | 0.64 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 4.71 | 2.12 | 0.00 | worse, within noise (61% of resamples) |
| their basic towers killed /10min (neg) | -2.31 | -4.94 | - | worse, within noise (70% of resamples) |
| largest unit type, share of army metal | 0.29 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 179.17 | 275.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (20)** over 3 games (3 of our seats, 3 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
