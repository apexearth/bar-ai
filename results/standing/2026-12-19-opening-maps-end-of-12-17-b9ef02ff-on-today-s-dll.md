<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Opening maps: end of 12-17 (b9ef02ff) on today's DLL", "games": 8, "W": 2, "L": 1, "w": 2, "l": 3, "inc20": 0.98, "verdict": "The bar: 4 of 8 ahead (won 2, lost 1), x0.98, income at 10 min 39.5 vs 39.6."} -->
# Opening maps: end of 12-17 (b9ef02ff) on today's DLL

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** The bar on the four opening maps, run beside the fix so the conditions match. 20 min, +0.
- **Result:** 8 games: won 2, lost 1, timeouts ahead 2, behind 3; income at 20 min x0.98 ours/theirs
- **Verdict:** The bar: 4 of 8 ahead (won 2, lost 1), x0.98, income at 10 min 39.5 vs 39.6.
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
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 20.0 | x4.14 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-234859-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.58 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-235029-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 20.0 | x2.46 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-235200-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.58 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-235330-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.26 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-235500-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | W | 19.49 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-235631-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | W | 17.07 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-235801-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 19.6 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-235931-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.57 | 2.56 | - | ok |
| t2->4th moho (min) | 3.87 | 5.51 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.40 | 0.00 | ok |
| -income at T2 start | -34.09 | -30.23 | - | ok |
| adv plant frame x | - | 2.26 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.28 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.43 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.29 | 0.00 | ok |
| base lost /covered min | 25.00 | 20.00 | 0.00 | ok, short of aim |
| oldest plant order min | 1.76 | 3.68 | - | ok |
| no t2 by minute 20 | 0.40 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.31 | 2.31 | - | ok |
| com lost on their half | 0.00 | 0.12 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.25 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 5.00 | 2.38 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.06 | 0.17 | - | worse, within noise (80% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.67 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.76 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.04 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 467.62 | 442.64 | - | ok |
| second advanced plant framed before the first stood | 0.12 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| no anti-air standing when enemy air came | 0.60 | 0.40 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.00 | 1.50 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 186.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.50 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -431.25 | -367.50 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.88 | 5.62 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 282.50 | 92.50 | - | FAIL (worse than release, 98% of resamples) |
| extractors short of the opponent at minute 5 | 4.38 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.62 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 38.50 | 56.88 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.88 | 0.75 | - | worse, within noise (70% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.32 | 2.84 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -5.80 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -6.20 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 7.38 | 3.00 | - | worse, within noise (72% of resamples) |
| nano turrets started beside two open nano frames | 1.25 | 2.62 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.64 | 4.95 | - | ok |
| basic plants framed by minute 6 | 1.12 | 1.50 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.53 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.25 | 0.12 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 650.00 | 84.38 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.50 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.29 | 0.29 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 137.17 | 233.00 | - | ok |
| economy metal with no gun reaching it | 0.46 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.50 | 0.53 | - | ok |
| raider repeat kills /10min | 8.59 | 9.00 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.43 | -13.41 | - | worse, within noise (77% of resamples) |
| their army / ours, 8-12 min | 0.52 | 0.63 | - | ok |
| lost per killed | 1.49 | 1.57 | - | ok |
| reclaimed / killed (neg) | -0.21 | -0.14 | - | ok |
| bare-hands minutes | 0.50 | 0.25 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -6.00 | - | worse, within noise (56% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.40 | - | ok |
| army joins fights late | 0.27 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 3.62 | 16.48 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.90 | 1.80 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.88 | 0.73 | - | worse, within noise (81% of resamples) |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.51 | 0.83 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.31 | 0.69 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.90 | 0.73 | 0.00 | worse, within noise (84% of resamples) |
| tower frames started and never finished | 0.25 | 0.17 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.12 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.06 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.60 | 2.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.88 | 0.00 | 0.00 | FAIL (worse than release, 93% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.14 | 0.22 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.42 | 0.00 | worse, within noise (88% of resamples) |
| minutes until a lost extractor spot is retaken | 3.48 | 3.02 | - | ok |
| advanced constructor elections to repair or reclaim | 0.45 | 0.00 | - | worse, within noise (72% of resamples) |
| buildings killed unanswered | 0.09 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.07 | - | ok |
| army idle in our base while their army is in it | 0.34 | 0.42 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.05 | 0.11 | - | ok |
| -scouts and radar planes built /10min | -2.52 | -4.46 | - | worse, within noise (75% of resamples) |
| -army share in attack groups, min 10-20 | 0.09 | 0.23 | - | FAIL (worse than release, 96% of resamples) |
| -fighters guarding per bomber sortie | -0.13 | -0.09 | - | ok |
| minutes without a land lab | 0.13 | 0.09 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 7.62 | 10.12 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 98.19 | 120.56 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.25 | -9.62 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1557.50 | -1107.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.22 | -9.13 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.38 | 5.62 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.13 | 0.11 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.50 | 0.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.83 | 1.12 | - | worse, within noise (71% of resamples) |
| defence under half its target while buildings die | 0.32 | 0.33 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.42 | 1.09 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.21 | 10.02 | 0.00 | worse, within noise (66% of resamples) |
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
| air metal lost, share of air trade | 0.51 | 0.59 | - | ok |
| air kills worth less than the plane | 0.70 | 0.79 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.02 | 0.25 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.17 | 0.02 | 0.00 | worse, within noise (76% of resamples) |
| ground given up share | 0.27 | 0.22 | 0.00 | worse, within noise (56% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.17 | -1.15 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | worse, within noise (64% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.68 | - | ok |
| army share (neg) | 0.41 | 0.37 | - | ok |
| share of the game stalled on energy | 0.37 | 0.54 | - | ok |
| share of the first 4 minutes stalled on energy | 0.15 | 0.05 | - | worse, within noise (82% of resamples) |
| share of the game stalled on metal | 0.31 | 0.42 | - | ok |
| -log income at 20 | -4.57 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 2.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.38 | 35.05 | - | ok |
| same costly building started again unpaid /10min | 0.54 | 0.42 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.56 | - | FAIL (worse than release, 99% of resamples) |
| enemy buildings on our half, min 5-20 | 0.96 | 2.16 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.92 | -1.56 | - | ok |
| largest unit type, share of army metal | 0.51 | 0.31 | - | FAIL (worse than release, 97% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 398.89 | 822.22 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (13)** over 8 games (8 of our seats, 8 release seats); 40 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
