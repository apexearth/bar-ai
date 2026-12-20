<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Opening maps: end of 12-17, rerun (b9ef02ff)", "games": 8, "W": 0, "L": 0, "w": 4, "l": 4, "inc20": 1.04, "verdict": "The bar again: 4 of 8 ahead, x1.04, income at 10 min 54.1 vs 41.1 (first run 39.5 vs 39.6)."} -->
# Opening maps: end of 12-17, rerun (b9ef02ff)

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** The bar again on the same maps and DLL, to size the noise between two batches of one build. Four opening maps, 20 min, +0.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 4, behind 4; income at 20 min x1.04 ours/theirs
- **Verdict:** The bar again: 4 of 8 ahead, x1.04, income at 10 min 54.1 vs 41.1 (first run 39.5 vs 39.6).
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
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.75 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-002713-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.28 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-002844-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.73 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003014-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x2.24 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003345-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.21 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003516-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.50 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003746-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 20.0 | x1.58 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-003917-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x5.44 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261220-004047-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.83 | 2.78 | - | worse, within noise (64% of resamples) |
| t2->4th moho (min) | 6.24 | 4.80 | 3.00 | worse, within noise (64% of resamples) |
| lab-job leaves/job | - | 0.23 | 0.00 | n/a |
| -income at T2 start | -34.48 | -34.25 | - | ok |
| adv plant frame x | - | 1.42 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.31 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.12 | 0.00 | ok |
| lone t2 con minutes | 0.25 | 0.75 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 25.00 | 0.00 | ok |
| oldest plant order min | 2.42 | 2.78 | - | ok |
| no t2 by minute 20 | 0.00 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.25 | 1.56 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.75 | 3.62 | - | worse, within noise (58% of resamples) |
| -commander forward share, min 4-10 | 0.05 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 1.12 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| extractors with no turret reaching them | 0.62 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.67 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 517.40 | 509.10 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 0.25 | 1.75 | - | ok |
| metal in ground guns at home by minute 5 | 22.50 | 196.88 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.62 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -438.12 | -288.75 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.38 | 4.88 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 218.75 | 138.75 | - | worse, within noise (66% of resamples) |
| extractors short of the opponent at minute 5 | 2.50 | 0.12 | 0.00 | worse, within noise (88% of resamples) |
| extractor trips dropped by minute 5 | 0.50 | 0.38 | - | ok |
| walkers called back before reaching their site by minute 15 | 23.25 | 86.62 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.88 | 0.62 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.72 | 2.16 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 10.75 | 7.88 | - | worse, within noise (69% of resamples) |
| nano turrets started beside two open nano frames | 2.50 | 2.75 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.70 | 3.70 | - | ok |
| basic plants framed by minute 6 | 1.38 | 1.00 | - | worse, within noise (60% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.36 | 0.04 | 0.00 | FAIL (worse than release, 98% of resamples) |
| plants of ours sent for reclaim | 0.25 | 0.62 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 763.12 | 363.75 | - | worse, within noise (88% of resamples) |
| constructors owed an escort that hold one (neg) | -0.51 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.12 | 0.62 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 168.47 | 205.00 | - | ok |
| economy metal with no gun reaching it | 0.46 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.55 | 0.54 | - | ok |
| raider repeat kills /10min | 8.19 | 8.89 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.50 | -10.28 | - | ok |
| their army / ours, 8-12 min | 0.58 | 1.30 | - | ok |
| lost per killed | 1.01 | 1.24 | - | ok |
| reclaimed / killed (neg) | -0.29 | -0.14 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -5.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.29 | 0.47 | - | ok |
| army joins fights late | 0.31 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 1.75 | 18.33 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 2.33 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.83 | 0.90 | - | ok |
| building metal killed beside an idle escort | 0.39 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.94 | 0.42 | 0.00 | worse, within noise (56% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.62 | 1.46 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.93 | 0.69 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.24 | 0.22 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.38 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.13 | 0.03 | 0.00 | worse, within noise (70% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.33 | 0.00 | 0.00 | worse, within noise (46% of resamples) |
| plant frames started within 90 s of another | 0.12 | 0.12 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.13 | 0.18 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.67 | 0.52 | 0.00 | worse, within noise (71% of resamples) |
| minutes until a lost extractor spot is retaken | 4.51 | 2.53 | - | FAIL (worse than release, 90% of resamples) |
| advanced constructor elections to repair or reclaim | 0.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.02 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.03 | - | ok |
| army idle in our base while their army is in it | 0.16 | 0.45 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.13 | 0.21 | - | ok |
| -scouts and radar planes built /10min | -4.00 | -15.21 | - | FAIL (worse than release, 99% of resamples) |
| -army share in attack groups, min 10-20 | 0.14 | 0.11 | - | ok |
| -fighters guarding per bomber sortie | 0.00 | -0.25 | - | worse, within noise (46% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.88 | 7.12 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 94.35 | 124.67 | - | ok |
| basic extractors standing at minute 4 (neg) | -6.62 | -9.00 | - | FAIL (worse than release, 94% of resamples) |
| army when the advanced lab starts (neg) | -1370.00 | -965.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.97 | -9.70 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.75 | 4.38 | 0.00 | worse, within noise (56% of resamples) |
| share of started buildings dropped | 0.09 | 0.04 | 0.00 | worse, within noise (59% of resamples) |
| minutes at 200+ metal income with no gantry | 1.00 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.50 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.25 | 0.18 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.45 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.52 | 10.54 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.75 | 0.60 | - | worse, within noise (85% of resamples) |
| air kills worth less than the plane | 1.00 | 0.53 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -2.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.05 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.23 | 0.18 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.96 | -1.09 | - | worse, within noise (56% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.12 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.72 | - | worse, within noise (62% of resamples) |
| army share (neg) | 0.29 | 0.30 | - | ok |
| share of the game stalled on energy | 0.45 | 0.50 | - | ok |
| share of the first 4 minutes stalled on energy | 0.08 | 0.12 | - | ok |
| share of the game stalled on metal | 0.36 | 0.39 | - | ok |
| -log income at 20 | -4.64 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.00 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.75 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.13 | 42.19 | - | ok |
| same costly building started again unpaid /10min | 0.56 | 1.18 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.53 | - | worse, within noise (69% of resamples) |
| enemy buildings on our half, min 5-20 | 0.43 | 2.48 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.12 | -0.90 | - | ok |
| largest unit type, share of army metal | 0.32 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 353.25 | 573.61 | 0.00 | ok, short of aim |
| games won or ahead | 0.62 | 0.50 | - | ok |

Contract: **FAIL (13)** over 8 games (8 of our seats, 8 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
